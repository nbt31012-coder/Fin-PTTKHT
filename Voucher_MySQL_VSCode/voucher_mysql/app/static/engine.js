const KEY='voucher-httt-v3';
const RANKS=['Thường','Bạc','Vàng','Kim Cương'];
const uid=()=>globalThis.crypto?.randomUUID?.()||Date.now().toString(36)+'-'+Math.random().toString(36).slice(2);
const now=()=>new Date().toISOString();
const currentPeriod=()=>new Date().toISOString().slice(0,7);
const dateOffset=n=>new Date(Date.now()+n*86400000).toISOString();
const member=s=>s.members.find(m=>m.id===s.active);
const getV=(s,id)=>s.vouchers.find(v=>v.id===id);
const effective=v=>v.state==='DANG_HOAT_DONG'&&new Date(v.start)<=new Date()&&new Date(v.end)>=new Date();
const ownedStatus=(o,v)=>o.status==='DA_SU_DUNG'?'Đã sử dụng':new Date(v.end)<new Date()||o.status==='HET_HAN'?'Hết hạn':new Date(v.start)>new Date()?'Chưa có hiệu lực':'Khả dụng';
const methodName=m=>m==='THEO_HANG'?'Theo hạng':'Đổi bằng Xu';
function checks(s,v,m=member(s)){
 if(!v)return [{ok:false,label:'Voucher không tồn tại'}];
 let a=[{ok:!!m?.active,label:'Tài khoản thành viên hợp lệ'}, {ok:effective(v),label:'Voucher và chương trình đang có hiệu lực'}];
 if(v.method==='THEO_HANG'){
  if(s.mysql)a.push({ok:v.allocationAvailable===null||v.allocationAvailable>0,label:'Còn hạn mức phân bổ nếu có'});
  a.push({ok:!!m&&!!v.rank&&(v.rankMin?RANKS.indexOf(m.rank)>=RANKS.indexOf(v.rank):m.rank===v.rank)&&m.rank!=='Thường',label:'Hạng yêu cầu: '+v.rank+(v.rankMin?' trở lên':'')});
  a.push({ok:!s.owned.some(o=>o.member===m?.id&&o.voucher===v.id&&o.method==='THEO_HANG'&&o.period===s.period),label:'Chưa được cấp trong kỳ '+s.period});
 }else{
  if(s.mysql)a.push({ok:!!m.walletActive,label:'Ví Xu đang hoạt động'});
  a.push({ok:Number.isInteger(v.cost)&&v.cost>0,label:'Mức quy đổi hợp lệ'});
  a.push({ok:!!m&&m.balance>=v.cost,label:'Có đủ '+v.cost.toLocaleString('vi-VN')+' Xu khả dụng'});
  a.push({ok:v.stock===null||v.stock>0,label:'Voucher còn lượt đổi'});
  if(v.limit!==null)a.push({ok:s.exchanges.filter(x=>x.member===m?.id&&x.voucher===v.id&&['HOAN_THANH','CHO_DOI_SOAT','CHO_XU_LY'].includes(x.status)).length<v.limit,label:'Chưa vượt giới hạn '+v.limit+' lượt/thành viên'});
 }return a;
}
const result=(ok,message,extra={})=>({ok,message,...extra});

const backend=true;
async function api(path,options={}){
 const r=await fetch(path,options);
 if(!r.ok){const e=await r.json().catch(()=>({}));throw Error(e.error||'Không thể kết nối MySQL.');}
 return r.json();
}
async function loadState(){return api('/api/state');}
async function doAction(a){return api('/api/action',{method:'POST',headers:{'Content-Type':'application/json'},body:JSON.stringify(a)});}
