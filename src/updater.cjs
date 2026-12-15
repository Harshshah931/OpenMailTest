'use strict';
const {verify,createHash,createPublicKey}=require('node:crypto');
const {open,unlink}=require('node:fs/promises');
const {pipeline}=require('node:stream/promises');
const {Readable,Transform}=require('node:stream');
const path=require('node:path');
const MAX=500*1024*1024;
function version(v){if(typeof v!=='string'||!/^(?:0|[1-9]\d{0,5})\.(?:0|[1-9]\d{0,5})\.(?:0|[1-9]\d{0,5})$/.test(v))throw new Error('Invalid stable release version');return v.split('.').map(Number)}
function newer(a,b){const x=version(a),y=version(b);for(let i=0;i<3;i++){if(x[i]!==y[i])return x[i]>y[i]}return false}
function repoOk(repo){return typeof repo==='string'&&/^[A-Za-z0-9_.-]+\/[A-Za-z0-9_.-]+$/.test(repo)}
function validateManifest(raw,sig,key,repo,current){if(!repoOk(repo))throw new Error('Release repository is not configured');if(!Buffer.isBuffer(raw)||raw.length>64*1024||typeof sig!=='string'||sig.length>200)throw new Error('Invalid release metadata');const pub=createPublicKey(key);if(pub.asymmetricKeyType!=='ed25519'||!verify(null,raw,pub,Buffer.from(sig.trim(),'base64')))throw new Error('Release signature verification failed');const m=JSON.parse(raw);if(m.schema!==1||m.repository!==repo||m.channel!=='stable'||m.platform!=='win32-x64'||typeof m.notes!=='string'||m.notes.length>10000)throw new Error('Unsupported release manifest');version(m.version);if(m.asset!==`OpenMailTest-${m.version}-win-x64.exe`||!Number.isSafeInteger(m.size)||m.size<1||m.size>MAX||!/^[a-f0-9]{64}$/.test(m.sha256))throw new Error('Invalid release asset');return newer(m.version,current)?m:null}
async function request(url,{signal=AbortSignal.timeout(30000),fetcher=fetch}={}){for(let i=0;i<6;i++){const u=new URL(url);if(u.protocol!=='https:'||u.username||u.password||u.port||!['api.github.com','github.com','release-assets.githubusercontent.com','objects.githubusercontent.com'].includes(u.hostname))throw new Error('Untrusted download host');const r=await fetcher(u,{redirect:'manual',signal,headers:{'User-Agent':'OpenMailTest-Updater','Accept':'application/octet-stream'}});if([301,302,303,307,308].includes(r.status)){const loc=r.headers.get('location');await r.body?.cancel();if(!loc)throw new Error('Missing redirect');url=new URL(loc,u).href;continue}if(!r.ok){await r.body?.cancel();throw Object.assign(new Error(`GitHub returned HTTP ${r.status}`),{status:r.status})}return r}throw new Error('Too many redirects')}
async function bounded(r,max){const chunks=[];let total=0;for await(const chunk of r.body){total+=chunk.length;if(total>max)throw new Error('Response too large');chunks.push(Buffer.from(chunk))}return Buffer.concat(chunks)}
async function check(config,current,{fetcher=fetch}={}){if(!repoOk(config.repository)||!config.publicKey)return {status:'unconfigured',message:'Release signing and GitHub repository must be configured by the maintainer.'};const base=`https://github.com/${config.repository}/releases/latest/download/`;let raw,sig;try{[raw,sig]=await Promise.all([request(base+'update-manifest.json',{fetcher}).then(r=>bounded(r,65536)),request(base+'update-manifest.sig',{fetcher}).then(r=>bounded(r,200))])}catch(e){if(e.status===404)return {status:'unavailable',message:'No complete public signed release is available. The repository may be unpublished or the release files may be missing. Your installed version is unchanged.'};throw e}const m=validateManifest(raw,sig.toString('utf8'),config.publicKey,config.repository,current);return m?{status:'available',manifest:m}:{status:'current'}}
async function download(m,repo,dir,{fetcher=fetch}={}){
  if(!repoOk(repo)||!m||m.repository!==repo)throw new Error('Invalid release repository');
  version(m.version);
  if(m.asset!==`OpenMailTest-${m.version}-win-x64.exe`||!Number.isSafeInteger(m.size)||m.size<1||m.size>MAX||typeof m.sha256!=='string'||!/^[a-f0-9]{64}$/.test(m.sha256))throw new Error('Invalid release asset');
  const target=path.join(dir,m.asset);
  let count=0,handle,owned=false;const h=createHash('sha256');
  try{
    handle=await open(target,'wx',0o600);owned=true;
    const r=await request(`https://github.com/${repo}/releases/download/v${m.version}/${m.asset}`,{signal:AbortSignal.timeout(300000),fetcher});
    if(!r.body)throw new Error('Missing installer response body');
    await pipeline(Readable.fromWeb(r.body),new Transform({transform(chunk,enc,cb){count+=chunk.length;if(count>m.size||count>MAX)return cb(new Error('Installer exceeds signed size'));h.update(chunk);cb(null,chunk)}}),handle.createWriteStream({flush:true}));
    if(count!==m.size||h.digest('hex')!==m.sha256)throw new Error('Installer integrity check failed');
    handle=null;return target;
  }catch(e){if(handle)await handle.close().catch(()=>{});if(owned)await unlink(target).catch(()=>{});throw e}
}
module.exports={newer,validateManifest,check,download};
