'use strict';
const fs=require('node:fs'),os=require('node:os'),path=require('node:path'),{spawnSync}=require('node:child_process');
const root=path.resolve(__dirname,'..'),electron=require('electron'),dir=fs.mkdtempSync(path.join(os.tmpdir(),'omt-native-smoke-'));
try{
 for(const stage of ['early-close','write','read']){
  const r=spawnSync(electron,[root,'--omt-native-smoke'],{cwd:root,env:{...process.env,OMT_SMOKE_DIR:dir,OMT_SMOKE_STAGE:stage},encoding:'utf8',timeout:60000,windowsHide:true});
  process.stdout.write(r.stdout||'');process.stderr.write(r.stderr||'');
  if(r.error||r.status!==0||!r.stdout?.includes('Native smoke stage passed: '+stage))throw Error(`Native smoke ${stage} failed: ${r.error||r.status}`);
 }
 console.log('Native smoke passed: early startup close, two workspace launches, preview navigation, IPC, autosave, backup, restart and history.');
}finally{fs.rmSync(dir,{recursive:true,force:true,maxRetries:5,retryDelay:200})}
