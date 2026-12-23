/* Service worker do Caixa mensal.
   Para publicar uma atualização, troque o número de VERSION: os aparelhos baixam a versão nova na próxima abertura. */
const VERSION='caixa-v10';
const FONTS='caixa-fontes';
const SHELL=['./','./index.html','./manifest.webmanifest','./config.js','./icons/icon-192.png','./icons/icon-512.png','./icons/icon-maskable-512.png','./icons/apple-touch-icon.png','./icons/logo.svg'];

self.addEventListener('install',e=>{
  e.waitUntil(caches.open(VERSION).then(c=>c.addAll(SHELL)).then(()=>self.skipWaiting()));
});
self.addEventListener('activate',e=>{
  e.waitUntil(caches.keys().then(ks=>Promise.all(ks.filter(k=>k!==VERSION&&k!==FONTS).map(k=>caches.delete(k)))).then(()=>self.clients.claim()));
});

async function navigation(req){
  const c=await caches.open(VERSION);
  try{
    const r=await Promise.race([fetch(req),new Promise((_,no)=>setTimeout(no,4000))]);
    if(r&&r.ok)c.put('./index.html',r.clone());
    return r;
  }catch(err){
    return (await c.match('./index.html'))||(await c.match('./'))||Response.error();
  }
}
async function revalidate(req,name){
  const c=await caches.open(name);
  const hit=await c.match(req);
  const net=fetch(req).then(r=>{if(r&&(r.ok||r.type==='opaque'))c.put(req,r.clone());return r;}).catch(()=>null);
  return hit||(await net)||Response.error();
}
self.addEventListener('fetch',e=>{
  const req=e.request;
  if(req.method!=='GET')return;
  const url=new URL(req.url);
  if(req.mode==='navigate'&&url.origin===location.origin){e.respondWith(navigation(req));return;}
  if(url.origin===location.origin){e.respondWith(revalidate(req,VERSION));return;}
  if(url.hostname==='fonts.googleapis.com'||url.hostname==='fonts.gstatic.com'||url.hostname==='cdn.jsdelivr.net'){e.respondWith(revalidate(req,FONTS));}
});

self.addEventListener('notificationclick',e=>{
  e.notification.close();
  e.waitUntil(self.clients.matchAll({type:'window'}).then(cs=>cs.length?cs[0].focus():self.clients.openWindow('./')));
});
