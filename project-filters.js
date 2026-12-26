(function(){
"use strict";
const buttons=Array.from(document.querySelectorAll(".project-categories [data-filter]"));
const cards=Array.from(document.querySelectorAll("#project-grid .subject-card[data-category]"));
const status=document.getElementById("filter-status");
if(!buttons.length||!cards.length)return;
const valid=new Set(buttons.map(button=>button.dataset.filter));
const reduced=window.matchMedia("(prefers-reduced-motion: reduce)");
const running=new Map();
let selected=null,revision=0;

function fromUrl(){
 const url=new URL(location.href);
 const choice=url.searchParams.get("category");
 if(valid.has(choice))return choice;
 const legacy=url.hash.slice(1);
 return valid.has(legacy)?legacy:null;
}
function writeUrl(choice){
 const url=new URL(location.href);
 if(choice)url.searchParams.set("category",choice);
 else url.searchParams.delete("category");
 if(valid.has(url.hash.slice(1)))url.hash="";
 history.replaceState(history.state,"",url.toString());
}
function cancelCurrent(){
 for(const card of cards){
   if(!card.hidden)card.style.opacity=getComputedStyle(card).opacity;
   const current=running.get(card);
   if(current)current.cancel();
 }
 running.clear();
}
function settle(card){
 card.style.removeProperty("opacity");
}
function fade(card,to,duration,delay,token){
 const from=Number.parseFloat(card.style.opacity||getComputedStyle(card).opacity);
 const anim=card.animate([{opacity:Number.isFinite(from)?from:1},{opacity:to}],{duration,delay,easing:"ease-in-out",fill:"both"});
 running.set(card,anim);
 return anim.finished.catch(()=>{}).then(()=>{
   if(token!==revision||running.get(card)!==anim)return;
   card.style.opacity=String(to);
   running.delete(card);
   anim.cancel();
 });
}
async function render(choice,{animate=true,updateUrl=true}={}){
 const token=++revision;
 selected=valid.has(choice)?choice:null;
 const matches=card=>selected===null||card.dataset.category===selected;
 for(const button of buttons)button.setAttribute("aria-pressed",String(button.dataset.filter===selected));
 if(updateUrl)writeUrl(selected);
 cancelCurrent();
 const visible=cards.filter(card=>!card.hidden);
 const incoming=cards.filter(matches);
 for(const card of cards)card.inert=!matches(card);
 if(!animate||reduced.matches||typeof cards[0].animate!=="function"){
   for(const card of cards){card.hidden=!matches(card);settle(card);}
 }else{
   await Promise.all(visible.map(card=>fade(card,matches(card)?0.25:0,145,0,token)));
   if(token!==revision)return;
   for(const card of cards){
     if(!matches(card)){card.hidden=true;settle(card);}
     else if(card.hidden){card.style.opacity="0";card.hidden=false;}
   }
   await Promise.all(incoming.map((card,index)=>fade(card,1,230,index*45,token)));
   if(token!==revision)return;
   for(const card of incoming)settle(card);
 }
 if(status)status.textContent=selected?"Showing "+incoming.length+" "+selected+" project"+(incoming.length===1?"":"s")+".":"Showing all "+cards.length+" projects.";
}
for(const button of buttons){
 button.addEventListener("click",()=>render(selected===button.dataset.filter?null:button.dataset.filter));
}
for(const link of document.querySelectorAll("a[data-project-filter]")){
 link.addEventListener("click",event=>{
  if(event.button!==0||event.metaKey||event.ctrlKey||event.shiftKey||event.altKey)return;
  event.preventDefault();
  const category=link.dataset.projectFilter;
  if(selected!==category)render(category);
 });
}
window.addEventListener("popstate",()=>render(fromUrl(),{animate:false,updateUrl:false}));
render(fromUrl(),{animate:false,updateUrl:false});
})();