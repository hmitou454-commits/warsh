const $ = s => document.querySelector(s);
const menuBtn = $("#menuBtn"), nav = $("#mainNav");
if (menuBtn && nav) menuBtn.addEventListener("click", () => nav.classList.toggle("open"));
function card(item, type) {
  const el = document.createElement("article"); el.className = "content-card";
  const title = document.createElement("h2"); title.textContent = item.title || "بدون عنوان"; el.appendChild(title);
  if (item.location) { const meta = document.createElement("div"); meta.className="meta"; meta.textContent=item.location; el.appendChild(meta); }
  if (item.body || item.description) { const p=document.createElement("p"); p.textContent=item.body || item.description; el.appendChild(p); }
  if (type === "audio" && item.file) { const a=document.createElement("audio"); a.controls=true; a.preload="none"; a.src=item.file; el.appendChild(a); }
  return el;
}
function render(id, items, type) { const host=$("#"+id); if(!host) return; (items||[]).forEach(x=>host.appendChild(card(x,type))); if(!items || !items.length) host.textContent="لا توجد منشورات بعد. أضف محتواك في ملف content.js."; }
if (typeof siteContent !== "undefined") {
  render("wordsList",siteContent.words,"words"); render("audioList",siteContent.audio,"audio");
  render("lessonsList",siteContent.lessons,"lessons"); render("similarList",siteContent.similar,"similar");
}
const filter=$("#filterInput");
if(filter) filter.addEventListener("input",()=>{ const q=filter.value.trim().toLowerCase(); document.querySelectorAll("#wordsList .content-card").forEach(c=>c.hidden=!c.textContent.toLowerCase().includes(q)); });
const clear=$("#clearFilter"); if(clear && filter) clear.addEventListener("click",()=>{filter.value="";filter.dispatchEvent(new Event("input"));});
const params=new URLSearchParams(location.search); if(filter && params.get("q")){filter.value=params.get("q");filter.dispatchEvent(new Event("input"));}
