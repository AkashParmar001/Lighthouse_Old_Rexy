import {fileURLToPath} from 'node:url';
import {readFileSync} from 'node:fs';
import {getLlama,LlamaCompletion} from 'node-llama-cpp';

const llama=await getLlama({gpu:false,build:'never',download:false,maxThreads:1,progressLogs:false});
const model=await llama.loadModel({modelPath:fileURLToPath(new URL('./echo.gguf',import.meta.url)),useMmap:true});
const context=await model.createContext({contextSize:512,threads:1,batchSize:64});
const grammar=await llama.createGrammar({grammar:'root ::= " route" | " love" | " bridge" | " past"'});
const sequence=context.getSequence();
const session=new LlamaCompletion({contextSequence:sequence});
async function infer(question){
await sequence.clearHistory();
const label=await session.generateCompletion(`Match each question to a topic.
Where should I swim? => route
Why did the city sink? => past
Who did Sol love? => love
How can we get the hidden ending? => bridge
What is the next clue? => route
What happened here? => past
Who is Inez? => love
How do I unlock the secret ending? => bridge
${question.trim()} =>`,{grammar,temperature:0,maxTokens:6});

return label.trim();
}
if(process.send){
 process.on('disconnect',()=>process.exit(0));
 process.on('message',async q=>{
  try{process.send(await infer(q))}catch{process.exit(1)}
 });
}else{
 console.log(await infer(readFileSync(0,'utf8')));

await llama.dispose();
}
