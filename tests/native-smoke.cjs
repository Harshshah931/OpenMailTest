'use strict';
// Development-only integration test, launched in a fresh temporary Electron profile.
const assert=require('node:assert/strict');
const html='<html><body><h1>Native smoke fixture</h1><img src="https://example.invalid/tracker.png"><script>alert(1)</script></body></html>';
const edited='<html><body><h1>Saved during native close</h1></body></html>';
async function exercise(win,app,stage){
 const wc=win.webContents,run=js=>wc.executeJavaScript(js),wait=async(fn,label)=>{for(let i=0;i<120;i++){if(await fn())return;await new Promise(r=>setTimeout(r,100))}throw Error('Timed out: '+label)};
 const timer=setTimeout(()=>{console.error('Native smoke timeout');app.exit(1)},45000);timer.unref();
 try{
  await wait(()=>run('Boolean(window.omt && document.querySelector("#emptyNew"))'),'preload and document');
  const info=await run('window.omt.info()');assert.equal(info.dataDirectory,process.env.OMT_SMOKE_DIR);assert.equal(await run('typeof require'), 'undefined');
  assert.equal(await run('window.omt.call("constructor").then(()=>false,()=>true)'),true);
  if(stage==='write'){
   await wait(()=>run('!document.querySelector("#empty").hidden'),'empty workspace');
   await run('document.querySelector("#emptyNew").click()');
   await wait(()=>run('document.querySelector("#modal").open'),'new email dialog');
   await run(`(()=>{document.querySelector('#modal input').value='Native smoke email';document.querySelector('#newMode').value='developer';[...document.querySelectorAll('#modalActions button')].find(b=>b.textContent==='Save').click()})()`);
   await wait(()=>run('document.querySelector("#title").textContent==="Native smoke email"&&!document.querySelector("#workspace").hidden'),'project creation');
   await run(`(()=>{let e=document.querySelector('#source');e.value=${JSON.stringify(html)};e.dispatchEvent(new Event('input',{bubbles:true}))})()`);
   await wait(()=>run('document.querySelector("#saved").textContent==="Saved on device"&&document.querySelector("#previewFrame").srcdoc.includes("Native smoke fixture")'),'autosave and preview');
   await wait(()=>wc.mainFrame.frames.some(f=>f.url==='about:srcdoc'),'native sandboxed iframe navigation');
   assert.equal(await run('document.querySelector("#previewFrame").hasAttribute("sandbox")'),true);
   assert.equal(await run('document.querySelector("#previewFrame").srcdoc.includes("example.invalid/tracker.png")'),false);
   await run(`(async()=>{const p=(await window.omt.call('list'))[0];await window.omt.call('message',p.id,'note','Native smoke note');await window.omt.call('revision',p.id,'Before close');await window.omt.backup()})()`);
   await run(`document.querySelector('#new').click()`);await wait(()=>run('document.querySelector("#modal").open'),'composer creation dialog');
   await run(`(()=>{document.querySelector('#modal input').value='Native composer';document.querySelector('#newMode').value='plain';[...document.querySelectorAll('#modalActions button')].find(b=>b.textContent==='Save').click()})()`);
   await wait(()=>run('document.querySelector("#editorTitle").textContent==="Email composer"'),'composer editor');
   await run(`(()=>{const e=document.querySelector('#authoring textarea');e.value='Hello native composer';e.dispatchEvent(new Event('input',{bubbles:true}))})()`);
   await wait(()=>run('document.querySelector("#saved").textContent==="Saved on device"&&document.querySelector("#previewFrame").srcdoc.includes("Hello native composer")'),'composer autosave');
   await run(`Array.from(document.querySelectorAll('#history button')).find(b=>b.textContent.includes('Native smoke email')).click()`);await wait(()=>run('document.querySelector("#title").textContent==="Native smoke email"'),'return to developer project');
   await run(`(()=>{let e=document.querySelector('#source');e.value=${JSON.stringify(edited)};e.dispatchEvent(new Event('input',{bubbles:true}))})()`);
  }else if(stage==='read'){
   await wait(()=>run('document.querySelector("#title").textContent==="Native smoke email"&&!document.querySelector("#workspace").hidden'),'restart history');
   assert.equal(await run('document.querySelector("#source").value'),edited);
   const p=await run(`(async()=>window.omt.call('get',(await window.omt.call('list'))[0].id))()`);
   assert.equal(p.messages[0].body,'Native smoke note');assert.ok(p.revisions.some(r=>r.label==='Before close'));const plain=await run(`(async()=>{const p=(await window.omt.call('list')).find(p=>p.title==='Native composer');return window.omt.call('get',p.id)})()`);assert.ok(plain.html.includes('Hello native composer'));assert.ok(plain.html.includes('omt-author-v1:'));
  }else throw Error('Unknown smoke stage');
  console.log('Native smoke stage passed: '+stage);win.close();
 }catch(e){console.error(e);app.exit(1)}
}
module.exports={exercise};
