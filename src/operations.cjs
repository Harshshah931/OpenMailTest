'use strict';
const METHODS=['list','get','create','save','view','rename','duplicate','remove','revision','readRevision','restoreRevision','message','report','capture','settings','setting','export','restore'];
function dispatch(store,method,args){if(!METHODS.includes(method)||!Array.isArray(args)||args.length>4)throw new Error('Unknown operation');return store[method](...args)}
module.exports={dispatch,METHODS};
