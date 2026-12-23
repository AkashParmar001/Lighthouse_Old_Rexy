import {assets} from './assets.mjs';
const models=await assets();
console.log('PASS: map, chapters, endings, avatars and '+models.length+' GLB files');
