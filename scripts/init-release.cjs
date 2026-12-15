'use strict';
// Generate the real release identity ONLY on the trusted maintainer's machine.
const fs=require('node:fs'),path=require('node:path'),crypto=require('node:crypto');
function initialize(repo,keyDir,configPath,root){
 if(!/^[A-Za-z0-9_.-]+\/[A-Za-z0-9_.-]+$/.test(repo)||!keyDir)throw Error('Usage: npm run release:init -- OWNER/OpenMailTest ABSOLUTE_PRIVATE_KEY_DIRECTORY');
 if(!path.isAbsolute(keyDir))throw Error('Use an absolute key directory outside the repository');
 root=fs.realpathSync(root);const relative=path.relative(root,path.resolve(keyDir));
 if(relative===''||(!relative.startsWith('..'+path.sep)&&relative!=='..'&&!path.isAbsolute(relative)))throw Error('Key directory cannot be inside source tree');
 fs.mkdirSync(keyDir,{recursive:true,mode:0o700});keyDir=fs.realpathSync(keyDir);const realRelative=path.relative(root,keyDir);
 if(realRelative===''||(!realRelative.startsWith('..'+path.sep)&&realRelative!=='..'&&!path.isAbsolute(realRelative)))throw Error('Resolved key directory cannot be inside source tree');
 const privatePath=path.join(keyDir,'private.pem'),publicPath=path.join(keyDir,'public.pem');
 const old=JSON.parse(fs.readFileSync(configPath,'utf8').replace(/^\uFEFF/,''));
 if(old.repository&&old.repository!==repo)throw Error('Existing release repository differs; no identity change performed');
 if(old.publicKey&&!fs.existsSync(privatePath))throw Error('Release already configured; recover the existing private key instead of rotating it');
 let publicKey;
 if(fs.existsSync(privatePath)){
  const key=crypto.createPrivateKey(fs.readFileSync(privatePath));if(key.asymmetricKeyType!=='ed25519')throw Error('Existing key is not Ed25519');
  publicKey=crypto.createPublicKey(key).export({type:'spki',format:'pem'});
  if(old.publicKey&&old.publicKey!==publicKey)throw Error('Existing private key does not match configured trust identity');
  if(fs.existsSync(publicPath)&&fs.readFileSync(publicPath,'utf8')!==publicKey)throw Error('Public key file does not match private key');
  if(!fs.existsSync(publicPath))fs.writeFileSync(publicPath,publicKey,{flag:'wx',mode:0o644});
 }else{
  if(fs.existsSync(publicPath))throw Error('Public key exists but private key is missing; recover private key');
  const pair=crypto.generateKeyPairSync('ed25519');publicKey=pair.publicKey.export({type:'spki',format:'pem'});
  fs.writeFileSync(privatePath,pair.privateKey.export({type:'pkcs8',format:'pem'}),{flag:'wx',mode:0o600});
  fs.writeFileSync(publicPath,publicKey,{flag:'wx',mode:0o644});
 }
 const config={repository:repo,publicKey,channel:'stable'};const temp=configPath+'.'+crypto.randomUUID()+'.tmp';
 fs.writeFileSync(temp,JSON.stringify(config,null,2)+'\n',{flag:'wx'});try{fs.renameSync(temp,configPath)}finally{if(fs.existsSync(temp))fs.unlinkSync(temp)}
 return {privatePath,publicPath,configPath};
}
if(require.main===module){const [repo,dir]=process.argv.slice(2),root=path.resolve(__dirname,'..');const r=initialize(repo,dir,path.join(root,'src','release-config.json'),root);console.log('Release identity configured. Keep private key outside Git: '+r.privatePath);console.log('Only the public configuration belongs in Git: '+r.configPath)}
module.exports={initialize};
