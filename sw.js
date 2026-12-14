const CACHE='training-log-1.2.1';
const PAGE='./index.html';
const FILES=['./',PAGE,'./cloud.sql','./manifest.webmanifest','./icon-192.png','./icon-512.png',...['chest','back','shoulders','abs','arms','legs','cardio'].map(name=>`./icons/muscle-${name}.png`)];

self.addEventListener('install',event=>{
  event.waitUntil((async()=>{
    const cache=await caches.open(CACHE);
    await cache.addAll(FILES.map(file=>new Request(file,{cache:'reload'})));
    await self.skipWaiting();
  })());
});
self.addEventListener('activate',event=>{
  event.waitUntil((async()=>{
    const keys=await caches.keys();
    await Promise.all(keys.filter(key=>key.startsWith('training-log-')&&key!==CACHE).map(key=>caches.delete(key)));
    await self.clients.claim();
  })());
});
self.addEventListener('fetch',event=>{
  const request=event.request;
  if(request.method!=='GET'||new URL(request.url).origin!==location.origin)return;
  const navigation=request.mode==='navigate';
  event.respondWith((async()=>{
    try{
      const response=await fetch(request,navigation?{cache:'reload'}:undefined);
      if(response.ok){
        const copy=response.clone();
        await caches.open(CACHE).then(cache=>cache.put(navigation?PAGE:request,copy)).catch(()=>{});
      }
      return response;
    }catch{
      const cache=await caches.open(CACHE);
      return (await cache.match(request))||(navigation&&await cache.match(PAGE))||Response.error();
    }
  })());
});
