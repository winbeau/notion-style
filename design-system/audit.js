function parseColor(s){
  if(!s) return null;
  let m=s.match(/^rgba?\(([^)]+)\)$/);
  if(m){const p=m[1].split(/[\s,\/]+/).filter(Boolean).map(parseFloat);return [p[0],p[1],p[2],p[3]===undefined?1:p[3]];}
  m=s.match(/^color\(srgb ([^)]+)\)$/);
  if(m){const p=m[1].split(/[\s\/]+/).filter(Boolean).map(parseFloat);return [p[0]*255,p[1]*255,p[2]*255,p[3]===undefined?1:p[3]];}
  return null;
}
function over(fg,bg){const a=fg[3];return [fg[0]*a+bg[0]*(1-a),fg[1]*a+bg[1]*(1-a),fg[2]*a+bg[2]*(1-a),1];}
function lum(c){const f=v=>{v/=255;return v<=0.04045?v/12.92:Math.pow((v+0.055)/1.055,2.4)};return 0.2126*f(c[0])+0.7152*f(c[1])+0.0722*f(c[2]);}
function ratio(a,b){const l1=lum(a),l2=lum(b);return (Math.max(l1,l2)+0.05)/(Math.min(l1,l2)+0.05);}
function hex(c){return '#'+c.slice(0,3).map(v=>Math.round(v).toString(16).padStart(2,'0')).join('');}
function bgOf(el,win){
  const chain=[];let e=el;
  while(e&&e.nodeType===1){chain.push(e);e=e.parentElement;}
  let bg=[255,255,255,1];
  for(let i=chain.length-1;i>=0;i--){
    const cs=win.getComputedStyle(chain[i]);
    const c=parseColor(cs.backgroundColor);
    if(c&&c[3]>0) bg=over(c,bg);
  }
  return bg;
}
function opacityOf(el,win){let o=1,e=el;while(e&&e.nodeType===1){o*=parseFloat(win.getComputedStyle(e).opacity);e=e.parentElement;}return o;}
function auditFrame(f){
  const doc=f.contentDocument,win=f.contentWindow,out={name:f.dataset.name,height:doc.documentElement.scrollHeight,overflowX:doc.documentElement.scrollWidth>doc.documentElement.clientWidth,clipped:[],low:[]};
  const seen=new Set();
  doc.querySelectorAll('.ns-pane').forEach(pane=>{
    const theme=pane.dataset.theme,pr=pane.getBoundingClientRect();
    pane.querySelectorAll('*').forEach(el=>{
      const r=el.getBoundingClientRect();
      if(r.width>0&&(r.right>pr.right+0.5||r.left<pr.left-0.5)&&!el.closest('.ns-sr')) out.clipped.push(theme+' '+(el.className&&el.className.baseVal!==undefined?el.className.baseVal:el.className)+' '+Math.round(r.right-pr.right));
      let own='';el.childNodes.forEach(n=>{if(n.nodeType===3) own+=n.textContent;});
      own=own.trim(); if(!own) return;
      if(el.closest('.ns-sr')||el.closest('svg title')) return;
      const cs=win.getComputedStyle(el);
      if(cs.visibility==='hidden'||cs.display==='none') return;
      let fg=parseColor(cs.color); if(!fg) return;
      const isSvg=el instanceof win.SVGElement;
      if(isSvg){const fc=parseColor(cs.fill); if(fc) fg=fc;}
      const op=opacityOf(el,win); if(op===0) return;
      const bg=bgOf(el,win);
      let c=over([fg[0],fg[1],fg[2],fg[3]*op],bg);
      const rt=ratio(c,bg),size=parseFloat(cs.fontSize),bold=parseInt(cs.fontWeight)>=700;
      const need=(size>=24||(size>=18.66&&bold))?3:4.5;
      if(rt<need){
        const cls=(el.className&&el.className.baseVal!==undefined?el.className.baseVal:el.className)||el.tagName.toLowerCase();
        const key=theme+'|'+cls+'|'+hex(c)+'|'+hex(bg);
        if(seen.has(key)) return; seen.add(key);
        out.low.push({theme,cls:String(cls).slice(0,60),parent:String(el.parentElement.className).slice(0,40),text:own.slice(0,14),fg:hex(c),bg:hex(bg),ratio:+rt.toFixed(2),size,op:+op.toFixed(2)});
      }
    });
  });
  return out;
}
window.runAudit=()=>[...document.querySelectorAll('iframe')].map(auditFrame);
