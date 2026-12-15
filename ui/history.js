/* Session-only exact source history. Persisted named versions remain independent. */
export class DraftHistory {
 constructor({limit=50,maxUnits=6*1024*1024,mergeMs=650}={}){this.limit=limit;this.maxUnits=maxUnits;this.mergeMs=mergeMs;this.clear()}
 clear(){this.past=[];this.future=[];this.group=null;this.at=0}
 get canUndo(){return this.past.length>0}
 get canRedo(){return this.future.length>0}
 trim(stack){while(stack.length>this.limit||stack.reduce((n,s)=>n+s.length,0)>this.maxUnits)stack.shift()}
 record(before,after,{group=null,now=Date.now()}={}){if(before===after)return;const merge=group!==null&&group===this.group&&now>=this.at&&now-this.at<=this.mergeMs&&this.future.length===0&&this.past.length>0;if(!merge){this.past.push(before);this.trim(this.past)}this.future=[];this.group=group;this.at=now}
 undo(current){if(!this.canUndo)return null;this.group=null;this.future.push(current);this.trim(this.future);return this.past.pop()}
 redo(current){if(!this.canRedo)return null;this.group=null;this.past.push(current);this.trim(this.past);return this.future.pop()}
}
