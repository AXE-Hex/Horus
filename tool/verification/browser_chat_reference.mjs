// Real isolated Auth/API and Flutter browser regression; no production fixtures.
import fs from 'node:fs/promises';
import {randomUUID} from 'node:crypto';
const settings=JSON.parse(await fs.readFile(process.env.HORUS_LOCAL_STATUS_FILE,'utf8'));
const fixtures=JSON.parse(await fs.readFile(process.env.HORUS_LOCAL_CREDENTIALS_FILE,'utf8'));
if(settings.API_URL!=='http://127.0.0.1:57321')throw Error('Isolated local API required');
const origin=process.env.HORUS_BROWSER_ORIGIN;
const cdpOrigin=process.env.HORUS_CDP_ORIGIN;
const evidence=process.env.HORUS_BROWSER_EVIDENCE;
for (const endpoint of [origin, cdpOrigin]) if(new URL(endpoint).hostname!=='127.0.0.1') throw Error('Loopback browser endpoints required');
await fs.mkdir(evidence,{recursive:true});
async function api(path,{token=settings.SERVICE_ROLE_KEY,method='GET',body}={}){
 const response=await fetch(settings.API_URL+path,{method,headers:{apikey:settings.ANON_KEY,Authorization:`Bearer ${token}`,'content-type':'application/json'},body:body===undefined?undefined:JSON.stringify(body)});
 if(!response.ok)throw Error(`Local API ${method}: ${response.status}`);
 const text=await response.text();return text?JSON.parse(text):null;
}
const login=role=>api('/auth/v1/token?grant_type=password',{method:'POST',token:settings.ANON_KEY,body:fixtures[role]});
class CDP{
 constructor(socket){this.socket=socket;this.id=0;this.pending=new Map();this.exceptions=0;this.events=[];socket.onclose=()=>{for(const h of this.pending.values())h.reject(Error('Browser connection closed'));this.pending.clear();};socket.onmessage=e=>{const p=JSON.parse(e.data);if(p.id){const h=this.pending.get(p.id);this.pending.delete(p.id);p.error?h?.reject(Error(p.error.message)):h?.resolve(p.result);}else {this.events.push(p);if(this.events.length>1000)this.events.shift();if(p.method==='Runtime.exceptionThrown')this.exceptions++;}};}
 static async connect(url){const s=new WebSocket(url);await new Promise((r,j)=>{s.onopen=r;s.onerror=j;});return new CDP(s);}
 send(method,params={}){return new Promise((resolve,reject)=>{const id=++this.id;const timer=setTimeout(()=>{this.pending.delete(id);reject(Error('Browser command timed out: '+method));},15000);this.pending.set(id,{resolve:r=>{clearTimeout(timer);resolve(r);},reject:e=>{clearTimeout(timer);reject(e);}});this.socket.send(JSON.stringify({id,method,params}));});}
 async evaluate(expression){const r=await this.send('Runtime.evaluate',{expression,returnByValue:true});if(r.exceptionDetails)throw Error('Browser evaluation failed');return r.result.value;}
 async clickText(text,{exact=false}={}){
  let previous;
  await waitFor(async()=>{
   const next=await this.evaluate(`(()=>{const els=[...document.querySelectorAll('[role="button"],[role="menuitem"],[role="tab"],[role="checkbox"]')].filter(e=>e.getAttribute('aria-disabled')!=='true');const e=els.find(e=>(e.getAttribute('aria-label')||e.innerText||'').trim()===${JSON.stringify(text)})||(!${exact}&&els.find(e=>(e.getAttribute('aria-label')||e.innerText||'').includes(${JSON.stringify(text)})));if(!e)return null;const r=e.getBoundingClientRect();const x=r.x+r.width/2,y=r.y+r.height/2;return r.width>0&&r.height>0&&x>0&&x<innerWidth&&y>0&&y<innerHeight?{x,y}:null;})()`);
   const stable=next&&previous&&Math.abs(next.x-previous.x)<1&&Math.abs(next.y-previous.y)<1;
   previous=next; return !!stable;
  },'stable enabled control '+text);
  await this.clickPoint(previous);
 }

 async clickPoint(p){for(const type of ['mousePressed','mouseReleased'])await this.send('Input.dispatchMouseEvent',{type,...p,button:'left',buttons:type==='mousePressed'?1:0,clickCount:1,pointerType:'mouse'});}
 async init(session,url){await this.send('Page.enable');await this.send('Runtime.enable');await this.send('Page.addScriptToEvaluateOnNewDocument',{source:`if(location.origin===${JSON.stringify(origin)}){localStorage.setItem('sb-127-auth-token',${JSON.stringify(JSON.stringify(session))});localStorage.setItem('flutter.theme_mode',${JSON.stringify(JSON.stringify('dark'))});localStorage.setItem('flutter.app_locale',${JSON.stringify(JSON.stringify('en'))});}`});await this.send('Page.navigate',{url});try {await waitFor(async()=>{await this.evaluate("document.querySelector('flt-semantics-placeholder')?.click()");return await this.evaluate("!!document.querySelector('flt-semantics')");},'Flutter semantics ready');}catch(error){await this.capture('startup-diagnostic');console.log('Startup diagnostic',await this.evaluate("JSON.stringify({url:location.href,ready:document.readyState,flutter:!!document.querySelector('flutter-view'),placeholder:!!document.querySelector('flt-semantics-placeholder'),text:document.body.innerText.slice(0,180)})"));throw error;}}
 async waitText(text){await waitFor(async()=>await this.evaluate(`document.body.innerText.includes(${JSON.stringify(text)})||[...document.querySelectorAll('[aria-label]')].some(e=>(e.getAttribute('aria-label')||'').includes(${JSON.stringify(text)}))`),text);}
 async capture(name){const r=await this.send('Page.captureScreenshot',{format:'png'});await fs.writeFile(`${evidence}/${name}.png`,Buffer.from(r.data,'base64'));}
 close(){this.socket.close();}
}
const sleep=ms=>new Promise(r=>setTimeout(r,ms));
async function waitFor(check,label){for(let i=0;i<120;i++){if(await check())return;await sleep(400);}throw Error('Timed out: '+label);}
const studentSession=await login('student');
const professorSession=await login('professor');
const professorName=(await api('/rest/v1/profiles?select=full_name&id=eq.'+professorSession.user.id))[0].full_name;
if(!(await api('/rest/v1/rpc/can_message_college_member',{method:'POST',token:studentSession.access_token,body:{p_peer_id:professorSession.user.id}})))throw Error('Fixture relationship not authorized');
const version=await(await fetch(cdpOrigin+'/json/version')).json();
const browser=await CDP.connect(version.webSocketDebuggerUrl);
const conversationId=randomUUID();
const message='Receipt browser verification '+randomUUID();
const mediaPaths=[];
let created=false;let context;let page;let exceptions=0;
async function closePage(){if(page){exceptions+=page.exceptions;page.close();page=undefined;}if(context){await browser.send('Target.disposeBrowserContext',{browserContextId:context});context=undefined;}}
async function open(session,width,height){
 await closePage();
 context=(await browser.send('Target.createBrowserContext')).browserContextId;
 const {targetId}=await browser.send('Target.createTarget',{url:'about:blank',browserContextId:context});
 const tabs=await(await fetch(cdpOrigin+'/json/list')).json();
 page=await CDP.connect(tabs.find(t=>t.id===targetId).webSocketDebuggerUrl);
 await page.send('Emulation.setDeviceMetricsOverride',{width,height,deviceScaleFactor:1,mobile:false});
 await page.init(session,origin+'/?locale=en#/conversations/'+conversationId);
 await page.send('Page.bringToFront');
 return page;
}
try{
 await fs.writeFile(`${evidence}/browser-run-ledger.json`,JSON.stringify({conversationId,createdBy:studentSession.user.id,marker:message}));
 created=true;await api('/rest/v1/conversations',{method:'POST',body:{id:conversationId,created_by:studentSession.user.id,is_group:false,created_at:new Date(Date.now()-3*86400000).toISOString()}});
 await api('/rest/v1/conversation_members',{method:'POST',body:[studentSession.user.id,professorSession.user.id].map(user_id=>({conversation_id:conversationId,user_id,joined_at:new Date(Date.now()-3*86400000).toISOString()}))});
 await api('/rest/v1/messages',{method:'POST',body:[
  {content:'Hi professor, can we review the project plan?',sender_id:studentSession.user.id,minutes:1500},
  {content:'Yes. Share your questions here so we can discuss them.',sender_id:professorSession.user.id,minutes:1490},
  {content:'The first milestone covers research and a working prototype.',sender_id:professorSession.user.id,minutes:1480},
  {content:'Thank you. I will prepare the prototype before our next session.',sender_id:studentSession.user.id,minutes:60},
  {content:'Great. Please include accessibility and privacy in the design.',sender_id:professorSession.user.id,minutes:50},
 ].map(row=>({conversation_id:conversationId,sender_id:row.sender_id,content:row.content,created_at:new Date(Date.now()-row.minutes*60000).toISOString()}))});
 let sender=await open(studentSession,390,844);console.log('Sender browser restored isolated Auth');
 await waitFor(async()=>await sender.evaluate("!!document.querySelector('textarea,input[aria-label*=\"message\" i]')"),'sender composer');
 const input=await sender.evaluate(`(()=>{const e=[...document.querySelectorAll('input,textarea')].find(e=>(e.getAttribute('aria-label')||'').toLowerCase().includes('message'));if(!e)return null;const r=e.getBoundingClientRect();return{x:r.x+r.width/2,y:r.y+r.height/2};})()`);
 if(!input)throw Error('Composer missing');
 await sender.clickPoint(input);await sender.send('Input.insertText',{text:message});await sender.clickText('Send');await sender.waitText(message);
 const persisted=(await api('/rest/v1/messages?select=id,content,created_at&conversation_id=eq.'+conversationId,{token:studentSession.access_token})).find(m=>m.content===message);
 if(!persisted)throw Error('UI send not persisted');console.log('UI send persisted');
 let recipient=await open(professorSession,390,844);await recipient.waitText(message);console.log('Recipient browser rendered protected message');
 const info=()=>api('/rest/v1/rpc/chat_message_receipt_info',{method:'POST',token:studentSession.access_token,body:{p_id:persisted.id,p_created_at:persisted.created_at}});
 await waitFor(async()=>{const row=await info();return row.tracked&&row.recipients.length===1&&row.recipients[0].delivered_at&&row.recipients[0].read_at;},'real delivery and visible read receipts');
 await recipient.capture('chat-mobile-390');
 await recipient.send('Emulation.setDeviceMetricsOverride',{width:768,height:1024,deviceScaleFactor:1,mobile:false});await sleep(700);await recipient.capture('chat-tablet-768');
 sender=await open(studentSession,1672,940);await sender.waitText(message);
 await waitFor(async()=>await sender.evaluate(`Array.from(document.querySelectorAll('[role="button"]')).some(e=>(e.getAttribute('aria-label')||e.innerText||'').trim()==='Message actions')`),'thread message controls ready');
 await sender.capture('chat-reference-desktop-1672');
 const target=await sender.evaluate(`(()=>{const candidates=[...document.querySelectorAll('flt-semantics')].filter(e=>(e.getAttribute('aria-label')||e.innerText||'').includes(${JSON.stringify(message)})).map(e=>e.getBoundingClientRect()).filter(r=>r.width>0&&r.height>0&&r.x>600).sort((a,b)=>a.width*a.height-b.width*b.height);const r=candidates[0];return r?{x:r.x+r.width/2,y:r.y+r.height/2}:null;})()`);
 if(!target)throw Error('Owned message bounds unavailable');
 const actionPoint=await sender.evaluate(`(()=>{const matches=[...document.querySelectorAll('[role="button"]')].filter(e=>(e.getAttribute('aria-label')||e.innerText||'').trim()==='Message actions').map(e=>e.getBoundingClientRect()).filter(r=>r.x>600&&r.width>0&&r.height>0).sort((a,b)=>Math.abs(a.y-${target.y})-Math.abs(b.y-${target.y}));const r=matches[0];return r?{x:r.x+r.width/2,y:r.y+r.height/2}:null;})()`);
 if(!actionPoint)throw Error('Owned message action unavailable');await sender.clickPoint(actionPoint);await sender.waitText('Message information');await sender.clickText('Message information');
 await sender.waitText(professorName);await sender.capture('chat-info-desktop-1672');
 await sender.clickText('Close');
 await sender.clickText('Attach media');
 await sender.waitText('Attachment preview');
 await sender.send('Page.setInterceptFileChooserDialog',{enabled:true});
 sender.events=[];
 await sender.clickText('Images');
 let chooser;
 await waitFor(async()=>{chooser=sender.events.find(e=>e.method==='Page.fileChooserOpened');return !!chooser;},'actual media picker');
 await sender.send('DOM.setFileInputFiles',{files:[process.env.HORUS_BROWSER_MEDIA_FILE],backendNodeId:chooser.params.backendNodeId});
 await sender.waitText('browser-fixture.png');
 await sender.capture('chat-image-preview-desktop');
 await sender.clickText('Send Message');
 let mediaMessage;
 await waitFor(async()=>{mediaMessage=(await api('/rest/v1/messages?select=id,created_at,content&conversation_id=eq.'+conversationId,{token:studentSession.access_token})).find(m=>m.content==='Attachment');return !!mediaMessage;},'UI image upload and message delivery');
 const assets=await api('/rest/v1/rpc/get_chat_message_attachments',{method:'POST',token:studentSession.access_token,body:{p_message_id:mediaMessage.id,p_created_at:mediaMessage.created_at}});
 if(assets.length!==1||assets[0].mime_type!=='image/png')throw Error('Image message metadata mismatch');
 mediaPaths.push(conversationId+'/'+studentSession.user.id+'/'+assets[0].id);
 await sender.capture('chat-image-sent-desktop');
 const mediaRecipient=await open(professorSession,390,844);
 await mediaRecipient.waitText('Attachment');
 await mediaRecipient.capture('chat-image-received-mobile');
 console.log('Actual image picker → preview → private upload/finalization → message → recipient: PASS');
 await mediaRecipient.clickText('Attach media');
 await mediaRecipient.clickText('Voice message');
 await mediaRecipient.clickText('Start recording');
 await mediaRecipient.waitText('Pause');
 await sleep(1200);
 await mediaRecipient.clickText('Pause');
 await mediaRecipient.waitText('Resume');
 await sleep(300);
 await mediaRecipient.clickText('Resume');
 await sleep(1200);
 await mediaRecipient.clickText('Stop');
 await mediaRecipient.waitText('Save');
 await mediaRecipient.capture('chat-virtual-voice-preview-mobile');
 await mediaRecipient.clickText('Save');
 await mediaRecipient.clickText('Send Message');
 let voiceAssets;
 await waitFor(async()=>{
   const messages=await api('/rest/v1/messages?select=id,created_at,sender_id&conversation_id=eq.'+conversationId,{token:professorSession.access_token});
   const metadata=await api('/rest/v1/rpc/get_chat_attachment_batch',{method:'POST',token:professorSession.access_token,body:{p_message_ids:messages.map(m=>m.id)}});
   voiceAssets=metadata.filter(a=>a.mime_type==='audio/wav');return voiceAssets.length===1;
 },'virtual-device voice recording → private delivery');
 if(!(voiceAssets[0].duration_ms>0))throw Error('Voice duration was not verified server-side');
 mediaPaths.push(conversationId+'/'+professorSession.user.id+'/'+voiceAssets[0].id);
 await mediaRecipient.capture('chat-virtual-voice-sent-mobile');
 console.log('Virtual microphone record → pause/resume → stop/preview → private send: PASS (not a physical device)');
 await mediaRecipient.clickText('Attach media');
 await mediaRecipient.waitText('Attachment preview');
 await mediaRecipient.send('Page.setInterceptFileChooserDialog',{enabled:true});
 mediaRecipient.events=[];
 await mediaRecipient.clickText('Video',{exact:true});
 let videoChooser;
 await waitFor(async()=>{videoChooser=mediaRecipient.events.find(e=>e.method==='Page.fileChooserOpened');return !!videoChooser;},'actual video picker');
 await mediaRecipient.send('DOM.setFileInputFiles',{files:[process.env.HORUS_BROWSER_VIDEO_FILE],backendNodeId:videoChooser.params.backendNodeId});
 await mediaRecipient.waitText('synthetic_video.mp4');
 await mediaRecipient.clickText('Play');
 await waitFor(async()=>await mediaRecipient.evaluate("[...document.querySelectorAll('video')].some(v=>v.readyState>=2 && Number.isFinite(v.duration) && v.duration>0)"),'actual selected-video metadata and playback');
 await mediaRecipient.capture('chat-video-preview-mobile');
 await mediaRecipient.clickText('Send Message');
 let videoAssets;
 await waitFor(async()=>{
   const messages=await api('/rest/v1/messages?select=id&conversation_id=eq.'+conversationId,{token:professorSession.access_token});
   const metadata=await api('/rest/v1/rpc/get_chat_attachment_batch',{method:'POST',token:professorSession.access_token,body:{p_message_ids:messages.map(m=>m.id)}});
   videoAssets=metadata.filter(a=>a.mime_type==='video/mp4');return videoAssets.length===1;
 },'video upload/finalization and delivery');
 mediaPaths.push(conversationId+'/'+professorSession.user.id+'/'+videoAssets[0].id);
 console.log('Actual video picker → playable preview → private upload and send: PASS');



 console.log('UI send → persistence → later recipient browser render → server receipts → sender info: PASS');
 await closePage();if(exceptions!==0)throw Error('Browser runtime exception');console.log('Browser runtime exceptions: 0');
 await fs.writeFile(`${evidence}/browser-result.json`,JSON.stringify({passed:true,exceptions,viewports:[390,768,1672],receiptTracking:true,imagePickerUpload:true,virtualMicrophone:true,videoPickerPlayback:true,concurrentBrowsers:false}));
}catch(error){if(page){await page.capture('receipt-browser-failure');console.log('Visible control labels:',await page.evaluate("JSON.stringify([...document.querySelectorAll('[role=button],[role=menuitem]')].map(e=>e.getAttribute('aria-label')||e.innerText||'').filter(Boolean))"));}throw error;}finally{
 await closePage();browser.close();
 if(created){
  for(const bucket of ['chat_uploads','chat_attachments']) if(mediaPaths.length) await api('/storage/v1/object/'+bucket,{method:'DELETE',body:{prefixes:mediaPaths}});
  await api('/rest/v1/conversations?id=eq.'+conversationId+'&created_by=eq.'+studentSession.user.id,{method:'DELETE'});

 }
 console.log('Only this run’s synthetic conversation removed');
}
