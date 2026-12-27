"use strict";
window.loadAppointmentCsv=async function(kind){
  const filename=kind==="cleaned"?"MANS_Cleaned_Sorted.csv":"MANS_Raw.csv";
  const parts=await Promise.all(Array.from({length:5},async (_,i)=>{
    const response=await fetch("case-studies/patient-access/data/"+filename+".gz.part"+String(i).padStart(2,"0"));
    if(!response.ok)throw Error("Could not load CSV");
    return response.arrayBuffer();
  }));
  const blob=await new Response(new Blob(parts).stream().pipeThrough(new DecompressionStream("gzip"))).blob();
  const size=kind==="cleaned"?12609651:10739535;
  if(blob.size!==size)throw Error("Unexpected CSV size");
  return {blob,filename};
};
window.downloadAppointmentCsv=function(blob,filename){
  const url=URL.createObjectURL(new Blob([blob],{type:"text/csv;charset=utf-8"}));
  const a=document.createElement("a");a.href=url;a.download=filename;
  document.body.appendChild(a);a.click();a.remove();setTimeout(()=>URL.revokeObjectURL(url),60000);
};
document.addEventListener("DOMContentLoaded",()=>{
  document.querySelectorAll("[data-download-appointments]").forEach(link=>{
    link.addEventListener("click",async e=>{
      if(!window.DecompressionStream)return;
      e.preventDefault();
      if(link.dataset.busy)return;
      link.dataset.busy="true";const label=link.textContent;link.textContent="Preparing CSV…";link.setAttribute("aria-busy","true");
      try{const {blob,filename}=await loadAppointmentCsv(link.dataset.downloadAppointments);downloadAppointmentCsv(blob,filename);}
      catch(error){location.href=link.href;}
      finally{delete link.dataset.busy;link.textContent=label;link.removeAttribute("aria-busy");}
    });
  });
});
