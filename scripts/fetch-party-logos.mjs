import fs from 'node:fs/promises'
const FILE='public/party-logos.generated.json'
const SOURCE='https://party.moi.gov.tw/PartyMain.aspx?PageSize=100&gs=P01&n=16100&page=1&sms=13073'
const allowed=new Set(['party.moi.gov.tw','ws.moi.gov.tw'])
const decode=s=>String(s||'').replace(/&amp;/gi,'&').replace(/&quot;/gi,'"').replace(/&#39;/g,"'").replace(/&nbsp;/gi,' ').replace(/<[^>]*>/g,'').trim()
function safe(raw,base,kind){try{const u=new URL(decode(raw),base);if(u.protocol!=='https:'||!allowed.has(u.hostname)||u.username||u.password)return null;if(kind==='logo'&&!/\/Upload\/(?:OldFile_PARTY\/|FileUpload\/|)/i.test(u.pathname))return null;return u.href}catch{return null}}
const attr=(tag,key)=>{const m=tag.match(new RegExp('\\b'+key+'\\s*=\\s*["\\\']([^"\\\']*)["\\\']','i'));return m?decode(m[1]):''}
async function get(u){const r=await fetch(u,{signal:AbortSignal.timeout(6500),redirect:'error',headers:{'User-Agent':'CivicRecord-SourceSync/1.0'}});if(!r.ok)throw Error('HTTP '+r.status);return r.text()}
let known={};try{known=JSON.parse(await fs.readFile(FILE,'utf8'))}catch{}
if(process.env.PARTY_LOGO_SYNC_ENABLED==='true')try{
 const html=await get(SOURCE),entries=[];
 for(const m of html.matchAll(/<a\b([^>]+)>([\s\S]*?)<\/a>/gi)){const url=safe(attr(m[1],'href'),SOURCE,'page');if(!url||!new URL(url).pathname.endsWith('PartyMainContent.aspx'))continue;const name=decode(m[2]).split('（')[0].trim();if(name&&name.length<60&&!entries.some(e=>e.name===name))entries.push({name,url})}
 const started=Date.now();let next=0,found=0;
 await Promise.all(Array.from({length:4},async()=>{while(next<entries.length&&Date.now()-started<85000){const e=entries[next++];try{const h=await get(e.url);const imgs=[...h.matchAll(/<img\b[^>]*>/gi)].map(m=>m[0]);const img=imgs.find(t=>{const alt=attr(t,'alt')+' '+attr(t,'title');return alt.includes(e.name)&&safe(attr(t,'src'),e.url,'logo')});if(img){known[e.name]=safe(attr(img,'src'),e.url,'logo');found++}}catch{}}}));
 console.log('Official party logo sync: registry links='+entries.length+' matched logos='+found+' total='+Object.keys(known).length);
}catch(e){console.log('Official party logo sync unavailable; retaining verified fallback.')}
await fs.writeFile(FILE,JSON.stringify(known,null,2)+'\n')
