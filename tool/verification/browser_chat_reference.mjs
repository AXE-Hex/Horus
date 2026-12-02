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
let created=false;let originalPresence;let context;let page;let exceptions=0;
async function closePage(){if(page){exceptions+=page.exceptions;page.close();page=undefined;}if(context){await browser.send('Target.disposeBrowserContext',{browserContextId:context});context=undefined;}}
async function open(session,width,height){
 await closePage();
 context=(await browser.send('Target.createBrowserContext')).browserContextId;
 const {targetId}=await browser.send('Target.createTarget',{url:'about:blank',browserContextId:context});
 const tabs=await(await fetch(cdpOrigin+'/json/list')).json();
 page=await CDP.connect(tabs.find(t=>t.id===targetId).webSocketDebuggerUrl);
 await page.send('Emulation.setDeviceMetricsOverride',{width,height,deviceScaleFactor:1,mobile:false});
 await page.init(session,origin+'/?locale=en#/conversations/'+conversationId);
 // Wait for real authorized navigation before retrying a startup deep link.
 // The existing guard may initially send an asynchronously restored session home.
 await waitFor(async()=>await page.evaluate("document.body.innerText.includes('Messages')||[...document.querySelectorAll('[role=button],[aria-label]')].some(e=>/Chats|Messages|Welcome Back|Hold to record|Go to a page/.test(e.getAttribute('aria-label')||e.innerText||''))"),'authorized navigation after session restoration');
 if(!await page.evaluate(`location.hash.includes(${JSON.stringify(conversationId)})`)) {
  console.log('Startup route restored after existing auth-guard redirect');
  await page.evaluate(`location.hash=${JSON.stringify('/conversations/'+conversationId)}`);
 }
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
 await sender.clickText('Video call · Coming Soon');
 await sender.waitText('Search college members');
 await sender.capture('chat-authorized-call-picker-desktop');
 await sender.clickText('Back');
 await sender.clickText('Emoji');
 await sender.waitText('Stickers');
 await sender.clickText('GIFs');
 await sender.waitText('Coming Soon');
 await sender.capture('chat-emoji-gif-panel-desktop');
 await sender.clickText('Close');
 await sender.clickText('Conversation menu');
 await sender.waitText('Select messages');
 await sender.capture('chat-conversation-menu-desktop');
 await sender.clickText('Create poll');
 await sender.waitText('Local preview');
 await sender.capture('chat-poll-preview-desktop');
 await sender.clickText('Back');
 await sender.clickText('Conversation menu');
 await sender.clickText('Select messages');
 await sender.waitText('Selected messages: 0');
 const selectionBox=await sender.evaluate(`(()=>{const e=[...document.querySelectorAll('[role=checkbox],input[type=checkbox]')].filter(e=>e.getAttribute('aria-checked')!=='true'&&!e.checked).filter(e=>{const r=e.getBoundingClientRect();return r.width>0&&r.height>0&&r.y>200&&r.bottom<innerHeight;}).at(-1);const r=e?.getBoundingClientRect();return r?{x:r.x+r.width/2,y:r.y+r.height/2}:null;})()`);
 if(!selectionBox)throw Error('Visible message-selection checkbox missing');
 await sender.evaluate(`(()=>{const e=[...document.querySelectorAll('[role=checkbox],input[type=checkbox]')].filter(e=>{const r=e.getBoundingClientRect();return r.width>0&&r.height>0&&r.y>200&&r.bottom<innerHeight;}).at(-1);if(!e)throw Error('Visible selection control lost');e.focus();})()`);
 await sender.send('Input.dispatchKeyEvent',{type:'keyDown',key:' ',code:'Space',windowsVirtualKeyCode:32});
 await sender.send('Input.dispatchKeyEvent',{type:'keyUp',key:' ',code:'Space',windowsVirtualKeyCode:32});
 await sender.waitText('Selected messages: 1');
 await sender.capture('chat-selected-message-desktop');
 await sender.clickText('Close');

 await sender.waitText('Hold to record a voice message');
 console.log('Empty composer exposes inline microphone: PASS');

 let target;
 await waitFor(async()=>{target=await sender.evaluate(`(()=>{const candidates=[...document.querySelectorAll('flt-semantics')].filter(e=>(e.getAttribute('aria-label')||e.innerText||'').includes(${JSON.stringify(message)})).map(e=>e.getBoundingClientRect()).filter(r=>r.width>0&&r.height>0&&r.x>600).sort((a,b)=>a.width*a.height-b.width*b.height);const r=candidates[0];return r?{x:r.x+r.width/2,y:r.y+r.height/2}:null;})()`);return !!target;},'owned message semantics restored after recorder closes');
 if(!target)throw Error('Owned message bounds unavailable');
 const actionPoint=await sender.evaluate(`(()=>{const matches=[...document.querySelectorAll('[role="button"]')].filter(e=>(e.getAttribute('aria-label')||e.innerText||'').trim()==='Message actions').map(e=>e.getBoundingClientRect()).filter(r=>r.x>600&&r.width>0&&r.height>0).sort((a,b)=>Math.abs(a.y-${target.y})-Math.abs(b.y-${target.y}));const r=matches[0];return r?{x:r.x+r.width/2,y:r.y+r.height/2}:null;})()`);
 if(!actionPoint)throw Error('Owned message action unavailable');
 await sender.send('Input.dispatchMouseEvent',{type:'mousePressed',...target,button:'right',buttons:2,clickCount:1});
 await sender.send('Input.dispatchMouseEvent',{type:'mouseReleased',...target,button:'right',buttons:0,clickCount:1});
 await sender.waitText('Message information');await sender.capture('chat-right-click-reactions-desktop');await sender.clickText('Message information');
 await sender.waitText(professorName);await sender.capture('chat-info-desktop-1672');
 await sender.clickText('Close');
 await sender.clickText('Attach media');
 await sender.waitText('Photos & Videos');
 await sender.send('Page.setInterceptFileChooserDialog',{enabled:true});
 sender.events=[];
 await sender.clickText('Photos & Videos');
 let chooser;
 await waitFor(async()=>{chooser=sender.events.find(e=>e.method==='Page.fileChooserOpened');return !!chooser;},'actual media picker');
 await sender.send('DOM.setFileInputFiles',{files:Array(5).fill(process.env.HORUS_BROWSER_MEDIA_FILE),backendNodeId:chooser.params.backendNodeId});
 await sender.waitText('browser-fixture.png');
 await sender.capture('chat-image-preview-desktop');
 await sender.clickText('Send Message');
 let mediaMessage;
 await waitFor(async()=>{mediaMessage=(await api('/rest/v1/messages?select=id,created_at,content&conversation_id=eq.'+conversationId,{token:studentSession.access_token})).find(m=>m.content==='Attachment');return !!mediaMessage;},'UI image upload and message delivery');
 const assets=await api('/rest/v1/rpc/get_chat_message_attachments',{method:'POST',token:studentSession.access_token,body:{p_message_id:mediaMessage.id,p_created_at:mediaMessage.created_at}});
 if(assets.length!==5||assets.some(a=>a.mime_type!=='image/png'))throw Error('Image message metadata mismatch');
 for(const asset of assets)mediaPaths.push(conversationId+'/'+studentSession.user.id+'/'+asset.id);
 await sender.waitText('browser-fixture.png');
 await sleep(500);
 await sender.capture('chat-image-sent-desktop');
 const beforeForward=await api('/rest/v1/messages?select=id&conversation_id=eq.'+conversationId,{token:studentSession.access_token});
 await sender.waitText('browser-fixture.png');
 let mediaAction;
 await waitFor(async()=>{
  mediaAction=await sender.evaluate(`(()=>{const nodes=[...document.querySelectorAll('flt-semantics')].filter(e=>(e.getAttribute('aria-label')||e.innerText||'').includes('browser-fixture.png')).map(e=>e.getBoundingClientRect()).filter(r=>r.width>0&&r.height>0&&r.x>600&&r.y>160&&r.y+r.height/2<innerHeight-60).sort((a,b)=>a.width*a.height-b.width*b.height);const r=nodes[0];return r?{x:r.x+r.width/2,y:r.y+r.height/2}:null;})()`);
  return !!mediaAction;
 },'specific finalized attachment caption');
 await sender.send('Input.dispatchMouseEvent',{type:'mousePressed',...mediaAction,button:'right',buttons:2,clickCount:1});
 await sender.send('Input.dispatchMouseEvent',{type:'mouseReleased',...mediaAction,button:'right',buttons:0,clickCount:1});
 await sender.clickText('Forward message');
 await sender.waitText(professorName);
 let destination;await waitFor(async()=>{destination=await sender.evaluate(`(()=>{const root=[...document.querySelectorAll('[role=dialog]')].at(-1)||document;const e=[...root.querySelectorAll('[role=button]')].find(e=>(e.getAttribute('aria-label')||e.innerText||'').includes(${JSON.stringify(professorName)}));const r=e?.getBoundingClientRect();return r?{x:r.x+r.width/2,y:r.y+r.height/2}:null;})()`);
 return !!destination;},'authorized destination in forward dialog');
 await sender.clickPoint(destination);
 await waitFor(async()=>await sender.evaluate("[...document.querySelectorAll('[role=dialog],[role=alertdialog]')].some(e=>(e.getAttribute('aria-label')||e.innerText||'').includes('Coming Soon')||[...e.querySelectorAll('[aria-label]')].some(n=>(n.getAttribute('aria-label')||'').includes('Coming Soon')))"),'private-forward Coming Soon dialog');
 const afterForward=await api('/rest/v1/messages?select=id&conversation_id=eq.'+conversationId,{token:studentSession.access_token});
 if(afterForward.length!==beforeForward.length)throw Error('UI-only private media forwarding performed a write');
 await sender.capture('chat-private-forward-gate-desktop');
 await sender.clickText('Close');

 const mediaRecipient=await open(professorSession,390,844);
 await mediaRecipient.waitText('browser-fixture.png');
 await mediaRecipient.capture('chat-image-received-mobile');
 if(process.env.HORUS_MEDIA_V3_VISUALS==='1'){await mediaRecipient.send('Emulation.setDeviceMetricsOverride',{width:1440,height:1000,deviceScaleFactor:1,mobile:false});await sleep(500);await mediaRecipient.capture('chat-image-received-desktop-v3');await mediaRecipient.send('Emulation.setDeviceMetricsOverride',{width:390,height:844,deviceScaleFactor:1,mobile:true});await sleep(300);}
 console.log('Actual image picker → preview → private upload/finalization → message → recipient: PASS');
 let microphone=await mediaRecipient.evaluate(`(()=>{const e=[...document.querySelectorAll('[role=button]')].find(e=>(e.getAttribute('aria-label')||e.innerText||'').includes('Hold to record'));const r=e?.getBoundingClientRect();return r?{x:r.x+r.width/2,y:r.y+r.height/2}:null;})()`);
 if(!microphone)throw Error('Inline microphone unavailable');
 await mediaRecipient.send('Emulation.setTouchEmulationEnabled',{enabled:true,maxTouchPoints:1});
 const beforeCancel=await api('/rest/v1/messages?select=id&conversation_id=eq.'+conversationId,{token:professorSession.access_token});
 await mediaRecipient.send('Input.dispatchTouchEvent',{type:'touchStart',touchPoints:[{...microphone,id:1}]});
 await mediaRecipient.waitText('Recording');
 await sleep(800);
 await mediaRecipient.send('Input.dispatchTouchEvent',{type:'touchMove',touchPoints:[{x:microphone.x-110,y:microphone.y,id:1}]});
 await mediaRecipient.send('Input.dispatchTouchEvent',{type:'touchEnd',touchPoints:[]});
 await mediaRecipient.waitText('Hold to record a voice message');
 const afterCancel=await api('/rest/v1/messages?select=id&conversation_id=eq.'+conversationId,{token:professorSession.access_token});
 if(afterCancel.length!==beforeCancel.length)throw Error('Cancelled recording was sent');
 await sleep(500);
 microphone=await mediaRecipient.evaluate(`(()=>{const e=[...document.querySelectorAll('[role=button]')].find(e=>(e.getAttribute('aria-label')||e.innerText||'').includes('Hold to record'));const r=e?.getBoundingClientRect();return r?{x:r.x+r.width/2,y:r.y+r.height/2}:null;})()`);
 console.log('Held microphone → swipe left → cancellation without message creation: PASS');

 await mediaRecipient.send('Input.dispatchTouchEvent',{type:'touchStart',touchPoints:[{...microphone,id:1}]});
 await mediaRecipient.waitText('Recording');
 if(process.env.HORUS_MEDIA_V3_VISUALS==='1')await mediaRecipient.capture('chat-recording-active-mobile-v3');
 await sleep(1500);
 await mediaRecipient.send('Input.dispatchTouchEvent',{type:'touchMove',touchPoints:[{x:microphone.x,y:microphone.y-100,id:1}]});
 await mediaRecipient.send('Input.dispatchTouchEvent',{type:'touchEnd',touchPoints:[]});
 await mediaRecipient.waitText('Recording locked');
 await mediaRecipient.capture('chat-recording-locked-mobile');
 if(process.env.HORUS_MEDIA_V3_VISUALS==='1'){await mediaRecipient.send('Emulation.setDeviceMetricsOverride',{width:1440,height:1000,deviceScaleFactor:1,mobile:false});await sleep(500);await mediaRecipient.capture('chat-recording-locked-desktop-v3');await mediaRecipient.send('Emulation.setDeviceMetricsOverride',{width:390,height:844,deviceScaleFactor:1,mobile:true});await sleep(300);}
 await mediaRecipient.clickText('Pause');
 await mediaRecipient.waitText('Recording paused');
 await mediaRecipient.capture('chat-recording-paused-mobile');
 if(process.env.HORUS_MEDIA_V3_VISUALS==='1'){await mediaRecipient.send('Emulation.setDeviceMetricsOverride',{width:1440,height:1000,deviceScaleFactor:1,mobile:false});await sleep(500);await mediaRecipient.capture('chat-recording-paused-desktop-v3');await mediaRecipient.send('Emulation.setDeviceMetricsOverride',{width:390,height:844,deviceScaleFactor:1,mobile:true});await sleep(300);}
 await mediaRecipient.clickText('Resume recording');
 await mediaRecipient.waitText('Recording locked');
 await sleep(1500);
 await mediaRecipient.clickText('Stop');
 await mediaRecipient.waitText('Play');
 await mediaRecipient.capture('chat-virtual-voice-preview-mobile');
 if(process.env.HORUS_MEDIA_V3_VISUALS==='1'){await mediaRecipient.send('Emulation.setDeviceMetricsOverride',{width:1440,height:1000,deviceScaleFactor:1,mobile:false});await sleep(500);await mediaRecipient.capture('chat-virtual-voice-preview-desktop-v3');await mediaRecipient.send('Emulation.setDeviceMetricsOverride',{width:390,height:844,deviceScaleFactor:1,mobile:true});await sleep(300);}
 await mediaRecipient.clickText('View once');
 await mediaRecipient.waitText('Protected one-time access');
 await mediaRecipient.clickText('Close');
 await mediaRecipient.clickText('Send');
 let voiceAssets;
 await waitFor(async()=>{
   const messages=await api('/rest/v1/messages?select=id,created_at,sender_id&conversation_id=eq.'+conversationId,{token:professorSession.access_token});
   const metadata=await api('/rest/v1/rpc/get_chat_attachment_batch',{method:'POST',token:professorSession.access_token,body:{p_message_ids:messages.map(m=>m.id)}});
   voiceAssets=metadata.filter(a=>a.mime_type==='audio/wav');return voiceAssets.length===1;
 },'virtual-device voice recording → private delivery');
 if(!(voiceAssets[0].duration_ms>0))throw Error('Voice duration was not verified server-side');
 if(!voiceAssets[0].filename.endsWith('.wav'))throw Error('Recorded voice must retain a playable download extension');
 mediaPaths.push(conversationId+'/'+professorSession.user.id+'/'+voiceAssets[0].id);
 await mediaRecipient.capture('chat-virtual-voice-sent-mobile');
 if(process.env.HORUS_MEDIA_V3_VISUALS==='1'){await mediaRecipient.send('Emulation.setDeviceMetricsOverride',{width:1440,height:1000,deviceScaleFactor:1,mobile:false});await sleep(500);await mediaRecipient.capture('chat-virtual-voice-sent-desktop-v3');await mediaRecipient.send('Emulation.setDeviceMetricsOverride',{width:390,height:844,deviceScaleFactor:1,mobile:true});await sleep(300);}
 await mediaRecipient.clickText('Play');
 // Audio-only players do not mount a DOM video element. Verify actual elapsed
 // playback through the visible accessible clock instead of a nonexistent node.
 await waitFor(async()=>await mediaRecipient.evaluate("[...document.querySelectorAll('flt-semantics')].some(e=>new RegExp('0:0[1-9] / 0:0[1-9]').test(e.getAttribute('aria-label')||e.innerText||''))"),'actual protected voice playback');
 await mediaRecipient.capture('chat-virtual-voice-playback-mobile');
 if(process.env.HORUS_MEDIA_V3_VISUALS==='1'){
   await mediaRecipient.clickText('Pause');
   const clock=()=>mediaRecipient.evaluate("[...document.querySelectorAll('flt-semantics')].map(e=>e.getAttribute('aria-label')||e.innerText||'').map(t=>t.match(new RegExp('0:0[0-9] / 0:0[0-9]'))?.[0]).find(Boolean)");
   const paused=await clock();if(!paused)throw Error('Paused voice clock unavailable');await sleep(500);if(await clock()!==paused)throw Error('Paused voice position changed');
   const seek=await mediaRecipient.evaluate("(()=>{const e=document.querySelector('[role=slider]');const r=e?.getBoundingClientRect();return r?{x:r.x+r.width*.8,y:r.y+r.height/2}:null})()");
   if(!seek)throw Error('Voice seek hit target unavailable');await mediaRecipient.clickPoint(seek);
   await waitFor(async()=>{const value=await clock();return !!value && value!==paused;},'actual paused voice seeking');
   await mediaRecipient.capture('chat-voice-seek-mobile-v3');
   console.log('Paused voice seeking through actual pointer interaction: PASS');

 }
 async function speedClick(){
  const point=await mediaRecipient.evaluate("(()=>{const e=[...document.querySelectorAll('[role=button]')].find(e=>(e.getAttribute('aria-label')||e.innerText||'').includes('Playback speed:'));const r=e?.getBoundingClientRect();return r?{x:r.x+r.width/2,y:r.y+r.height/2}:null})()");
  if(!point)throw Error('Playback speed hit target missing');await mediaRecipient.clickPoint(point);
 }

 await speedClick();
 await mediaRecipient.waitText('1.5×');
 await speedClick();
 await mediaRecipient.waitText('2×');
 await speedClick();
 await mediaRecipient.waitText('Playback speed: 1×');
 console.log('Protected voice playback and actual 1.5× speed control: PASS');
 if(process.env.HORUS_MEDIA_V3_VISUALS==='1'){
   // Shell breakpoints remount the existing thread/player. Verify controls in
   // one mounted player before capturing the independently initialized desktop.
   await mediaRecipient.send('Emulation.setDeviceMetricsOverride',{width:1440,height:1000,deviceScaleFactor:1,mobile:false});await sleep(500);
   await mediaRecipient.clickText('Play');
   await waitFor(async()=>await mediaRecipient.evaluate("[...document.querySelectorAll('flt-semantics')].some(e=>new RegExp('0:0[1-9] / 0:0[1-9]').test(e.getAttribute('aria-label')||e.innerText||''))"),'desktop voice playback');
   await mediaRecipient.clickText('Pause');await mediaRecipient.capture('chat-voice-player-final-desktop-v3');
   await mediaRecipient.send('Emulation.setDeviceMetricsOverride',{width:390,height:844,deviceScaleFactor:1,mobile:true});await sleep(300);
 }


 console.log((process.env.HORUS_REAL_MICROPHONE==='1'?'Physical-device':'Synthetic CI-device')+' microphone hold → swipe lock → release → stop/preview → private send: PASS');
 await mediaRecipient.clickText('Attach media');
 await mediaRecipient.send('Page.setInterceptFileChooserDialog',{enabled:true});
 mediaRecipient.events=[];
 await mediaRecipient.clickText('Photos & Videos',{exact:true});
 let videoChooser;
 await waitFor(async()=>{videoChooser=mediaRecipient.events.find(e=>e.method==='Page.fileChooserOpened');return !!videoChooser;},'actual video picker');
 await mediaRecipient.send('DOM.setFileInputFiles',{files:[process.env.HORUS_BROWSER_VIDEO_FILE],backendNodeId:videoChooser.params.backendNodeId});
 await mediaRecipient.waitText('synthetic_video.mp4');
 await mediaRecipient.clickText('Play');
 await waitFor(async()=>await mediaRecipient.evaluate("[...document.querySelectorAll('video')].some(v=>v.readyState>=2 && Number.isFinite(v.duration) && v.duration>0)"),'actual selected-video metadata and playback');
 await mediaRecipient.capture('chat-video-preview-mobile');
 if(process.env.HORUS_MEDIA_V3_VISUALS==='1'){await mediaRecipient.send('Emulation.setDeviceMetricsOverride',{width:1440,height:1000,deviceScaleFactor:1,mobile:false});await sleep(500);await mediaRecipient.capture('chat-video-preview-desktop-v3');await mediaRecipient.send('Emulation.setDeviceMetricsOverride',{width:390,height:844,deviceScaleFactor:1,mobile:true});await sleep(300);}
 await mediaRecipient.clickText('Send Message');
 let videoAssets;
 await waitFor(async()=>{
   const messages=await api('/rest/v1/messages?select=id&conversation_id=eq.'+conversationId,{token:professorSession.access_token});
   const metadata=await api('/rest/v1/rpc/get_chat_attachment_batch',{method:'POST',token:professorSession.access_token,body:{p_message_ids:messages.map(m=>m.id)}});
   videoAssets=metadata.filter(a=>a.mime_type==='video/mp4');return videoAssets.length===1;
 },'video upload/finalization and delivery');
 mediaPaths.push(conversationId+'/'+professorSession.user.id+'/'+videoAssets[0].id);
 console.log('Actual video picker → playable preview → private upload and send: PASS');
 for(const [option,file,mime] of [['Document',process.env.HORUS_BROWSER_DOCUMENT_FILE,'application/pdf'],['Audio',process.env.HORUS_BROWSER_AUDIO_FILE,'audio/wav']]){
  if(!file)throw Error('Required attachment fixture missing: '+option);
  const before=await api('/rest/v1/messages?select=id&conversation_id=eq.'+conversationId,{token:professorSession.access_token});
  await mediaRecipient.clickText('Attach media');
  mediaRecipient.events=[];
  await mediaRecipient.clickText(option);
  let picked;
  await waitFor(async()=>{picked=mediaRecipient.events.find(e=>e.method==='Page.fileChooserOpened');return !!picked;},option+' file picker');
  await mediaRecipient.send('DOM.setFileInputFiles',{files:[file],backendNodeId:picked.params.backendNodeId});
  await mediaRecipient.waitText(file.split('/').at(-1));
  await mediaRecipient.clickText('Send Message');
  let uploaded;
  await waitFor(async()=>{
   const after=await api('/rest/v1/messages?select=id,created_at&conversation_id=eq.'+conversationId,{token:professorSession.access_token});
   const added=after.filter(m=>!before.some(old=>old.id===m.id));
   if(!added.length)return false;
   const rows=await api('/rest/v1/rpc/get_chat_attachment_batch',{method:'POST',token:professorSession.access_token,body:{p_message_ids:added.map(m=>m.id)}});
   uploaded=rows.find(a=>a.mime_type===mime);return !!uploaded;
  },option+' private attachment finalization');
  mediaPaths.push(conversationId+'/'+professorSession.user.id+'/'+uploaded.id);
  console.log(option+' picker → preview → private message: PASS');
 }




 if(process.env.HORUS_MEDIA_V3_EXTRA_VIDEOS){
  for(const file of JSON.parse(process.env.HORUS_MEDIA_V3_EXTRA_VIDEOS)){
   const before=await api('/rest/v1/messages?select=id&conversation_id=eq.'+conversationId,{token:professorSession.access_token});
   await mediaRecipient.clickText('Attach media'); mediaRecipient.events=[];
   await mediaRecipient.clickText('Photos & Videos',{exact:true});let chooser;
   await waitFor(async()=>{chooser=mediaRecipient.events.find(e=>e.method==='Page.fileChooserOpened');return !!chooser;},'V3 video picker');
   await mediaRecipient.send('DOM.setFileInputFiles',{files:[file],backendNodeId:chooser.params.backendNodeId});
   await mediaRecipient.waitText(file.split('/').at(-1));await mediaRecipient.clickText('Play');
   await waitFor(async()=>await mediaRecipient.evaluate("[...document.querySelectorAll('video')].some(v=>v.readyState>=2 && v.videoWidth===160 && v.videoHeight==="+(file.includes('portrait')?'240':'160')+")"),'V3 actual video dimensions');
   await mediaRecipient.capture(file.includes('portrait')?'chat-portrait-video-preview-v3':'chat-square-video-preview-v3');
   await mediaRecipient.clickText('Send Message');let added,metadata;
   await waitFor(async()=>{
    const after=await api('/rest/v1/messages?select=id,created_at&conversation_id=eq.'+conversationId,{token:professorSession.access_token});added=after.filter(m=>!before.some(old=>old.id===m.id));if(!added.length)return false;
    metadata=await api('/rest/v1/rpc/get_chat_attachment_batch',{method:'POST',token:professorSession.access_token,body:{p_message_ids:added.map(m=>m.id)}});return metadata.some(a=>a.mime_type==='video/mp4');
   },'V3 private video delivery');
   for(const a of metadata)mediaPaths.push(conversationId+'/'+professorSession.user.id+'/'+a.id);
   await sleep(1000);await mediaRecipient.send('Input.dispatchMouseEvent',{type:'mouseWheel',x:320,y:500,deltaX:0,deltaY:2000});await sleep(800);
   await mediaRecipient.capture(file.includes('portrait')?'chat-portrait-video-poster-v3':'chat-square-video-poster-v3');
  }
  console.log('Portrait and square video native metadata, preview and private delivery: PASS');
 }

 // Mutate only this isolated fixture's preferences and restore them in finally.
 originalPresence=await api('/rest/v1/rpc/chat_presence_preferences',{method:'POST',token:professorSession.access_token,body:{}});
 const preferences=()=>api('/rest/v1/rpc/chat_presence_preferences',{method:'POST',token:professorSession.access_token,body:{}});
 const presencePage=mediaRecipient;
 await presencePage.send('Emulation.setDeviceMetricsOverride',{width:1672,height:940,deviceScaleFactor:1,mobile:false});
 await presencePage.clickText('Presence and privacy');
 await presencePage.waitText('Do Not Disturb');
 async function enablePresence(label){
  let control;let previous;
  await waitFor(async()=>{
   const next=await presencePage.evaluate(`(()=>{const e=[...document.querySelectorAll('[role=switch]')].find(e=>(e.getAttribute('aria-label')||e.innerText||'').includes(${JSON.stringify(label)}));if(!e)return null;const r=e.getBoundingClientRect();const x=r.x+r.width/2,y=r.y+r.height/2;return r.width>0&&r.height>0&&x>0&&x<innerWidth&&y>0&&y<innerHeight?{checked:e.getAttribute('aria-checked')==='true',x,y}:null;})()`);
   const stable=next&&previous&&Math.abs(next.x-previous.x)<1&&Math.abs(next.y-previous.y)<1;
   previous=next;control=next;return !!stable;
  },'stable presence switch '+label);
  if(!control.checked) await presencePage.clickPoint({x:control.x,y:control.y});
  await waitFor(async()=>await presencePage.evaluate(`(()=>{const e=[...document.querySelectorAll('[role=switch]')].find(e=>(e.getAttribute('aria-label')||e.innerText||'').includes(${JSON.stringify(label)}));return e?.getAttribute('aria-checked')==='true';})()`),'enabled presence switch '+label);
 }
 await enablePresence('Do Not Disturb');
 await presencePage.clickText('Save');
 await waitFor(async()=>{const p=await preferences();return p.dnd_enabled===true;},'DND UI saved to protected preferences');
 let invisible;let previousInvisible;
 await waitFor(async()=>{
  const next=await presencePage.evaluate(`(()=>{const e=[...document.querySelectorAll('[role=button]')].find(e=>(e.getAttribute('aria-label')||e.innerText||'').trim()==='Invisible');const r=e?.getBoundingClientRect();return r&&r.width>0&&r.height>0?{x:r.x+r.width/2,y:r.y+r.height/2}:null;})()`);
  const stable=next&&previousInvisible&&Math.abs(next.x-previousInvisible.x)<1&&Math.abs(next.y-previousInvisible.y)<1;
  previousInvisible=next;invisible=next;return !!stable;
 },'direct Invisible control after settings close');
 await presencePage.clickPoint(invisible);
 await waitFor(async()=>{const p=await preferences();return p.invisible===true;},'Invisible UI saved to protected preferences');
 const peer=await api('/rest/v1/rpc/get_chat_presence',{method:'POST',token:studentSession.access_token,body:{p_peer_ids:[professorSession.user.id]}});
 if(peer[0]?.status!=='offline'||peer[0]?.last_seen_at!=null)throw Error('Invisible browser preference leaked presence');
 await presencePage.capture('chat-presence-privacy-desktop');
 console.log('Presence settings → DND/Invisible persistence → peer privacy: PASS');

 console.log('UI send → persistence → later recipient browser render → server receipts → sender info: PASS');
 await closePage();if(exceptions!==0)throw Error('Browser runtime exception');console.log('Browser runtime exceptions: 0');
 await fs.writeFile(`${evidence}/browser-result.json`,JSON.stringify({passed:true,exceptions,viewports:[390,768,1672],receiptTracking:true,imagePickerUpload:true,groupedImages:true,swipeCancellation:true,documentUpload:true,audioFileUpload:true,virtualMicrophone:process.env.HORUS_REAL_MICROPHONE!=='1',physicalMicrophone:process.env.HORUS_REAL_MICROPHONE==='1',voicePlayback:true,voiceSeek:process.env.HORUS_MEDIA_V3_VISUALS==='1',physicalSpeedHitTesting:true,portraitSquareVideo:!!process.env.HORUS_MEDIA_V3_EXTRA_VIDEOS,videoPickerPlayback:true,presenceDndPrivacy:true,concurrentBrowsers:false}));
}catch(error){if(page){await page.capture('receipt-browser-failure');console.log('Presence switches:',await page.evaluate("JSON.stringify([...document.querySelectorAll('[role=switch]')].map(e=>({label:e.getAttribute('aria-label'),checked:e.getAttribute('aria-checked')})))"));console.log('Visible control labels:',await page.evaluate("JSON.stringify([...document.querySelectorAll('[role=button],[role=menuitem]')].map(e=>e.getAttribute('aria-label')||e.innerText||'').filter(Boolean))"));}throw error;}finally{
 await closePage();browser.close();
 if(originalPresence){await api('/rest/v1/rpc/set_chat_presence_preferences',{method:'POST',token:professorSession.access_token,body:{p_expected_actor:professorSession.user.id,...Object.fromEntries(Object.entries(originalPresence).filter(([k])=>['show_online','show_last_seen','invisible','dnd_enabled','dnd_until','dnd_start','dnd_end','dnd_zone'].includes(k)).map(([k,v])=>['p_'+k,v]))}});}
 if(created){
  for(const bucket of ['chat_uploads','chat_attachments']) if(mediaPaths.length) await api('/storage/v1/object/'+bucket,{method:'DELETE',body:{prefixes:mediaPaths}});
  await api('/rest/v1/conversations?id=eq.'+conversationId+'&created_by=eq.'+studentSession.user.id,{method:'DELETE'});

 }
 for(const session of [studentSession,professorSession]) await api('/auth/v1/logout?scope=local',{method:'POST',token:session.access_token});
 console.log('Only this run’s synthetic conversation removed');
}
