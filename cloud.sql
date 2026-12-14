-- Run once in the SQL Editor of your own Supabase project.
-- Private, immutable snapshots. Only the signed-in owner can read them.
begin;
create table if not exists public.dragonfy_backups (
  id bigint generated always as identity primary key,
  owner uuid not null references auth.users(id) on delete cascade,
  created_at timestamptz not null default now(),
  training_count integer not null,
  weight_count integer not null,
  digest text not null,
  payload text not null
);
create index if not exists dragonfy_owner_version on public.dragonfy_backups(owner,id desc);
alter table public.dragonfy_backups enable row level security;
revoke all on public.dragonfy_backups from public, anon, authenticated;
grant select on public.dragonfy_backups to authenticated;
drop policy if exists dragonfy_owner_read on public.dragonfy_backups;
create policy dragonfy_owner_read on public.dragonfy_backups for select to authenticated
  using (owner = (select auth.uid()));

-- Serialize uploads per account and reject stale writers, even across devices.
create or replace function public.dragonfy_upload(p_expected bigint,p_data text)
returns bigint language plpgsql security definer set search_path = '' as $$
declare
  account uuid := auth.uid();
  head bigint;
  old_hash text;
  new_hash text;
  data jsonb;
begin
  if account is null then raise exception 'login_required'; end if;
  if p_data is null or octet_length(p_data)>10485760 then raise exception 'size_limit'; end if;
  data := p_data::jsonb;
  if (data->>'version') is distinct from '1'
     or jsonb_typeof(data->'sessions') is distinct from 'array'
     or jsonb_typeof(data->'lib') is distinct from 'array'
     or jsonb_typeof(data->'selection') is distinct from 'object'
     then raise exception 'invalid_backup'; end if;
  perform pg_advisory_xact_lock(hashtextextended(account::text,0));
  select id,digest into head,old_hash from public.dragonfy_backups
    where owner=account order by id desc limit 1;
  new_hash := encode(sha256(convert_to(p_data,'UTF8')),'hex');
  if old_hash = new_hash then return head; end if;
  if coalesce(head,0) is distinct from p_expected then raise exception 'newer_backup'; end if;
  insert into public.dragonfy_backups(owner,training_count,weight_count,digest,payload)
    values(account,jsonb_array_length(data->'sessions'),coalesce(jsonb_array_length(data->'bodyWeights'),0),new_hash,p_data)
    returning id into head;
  -- Keep the latest 12 changes plus the last snapshot per Taipei day for 30 days.
  delete from public.dragonfy_backups where owner=account and id not in (
    (select id from public.dragonfy_backups where owner=account order by id desc limit 12)
    union
    (select max(id) from public.dragonfy_backups
       where owner=account and created_at >= now()-interval '30 days'
       group by (created_at at time zone 'Asia/Taipei')::date)
  );
  return head;
end $$;
revoke all on function public.dragonfy_upload(bigint,text) from public, anon, authenticated;
grant execute on function public.dragonfy_upload(bigint,text) to authenticated;
notify pgrst, 'reload schema';
commit;
