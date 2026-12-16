import {randomUUID,pbkdf2,timingSafeEqual} from 'node:crypto';
import {promisify} from 'node:util';
export const id=(prefix)=>prefix+randomUUID().replaceAll('-','');
export const now=()=>new Date(Date.now()+7*3600000).toISOString().slice(0,19).replace('T',' ');
export const fail=(message,status=400)=>{throw Object.assign(new Error(message),{status})};
export const need=(condition,message)=>{if(!condition)fail(message)};
export function str(v,n=150){need(typeof v==='string'&&v.trim()&&v.trim().length<=n,'Thông tin bắt buộc hoặc vượt độ dài cho phép');return v.trim()}
export function num(v,min=0,max=1e12){const n=Number(v);need(v!==''&&v!==null&&v!==undefined&&Number.isFinite(n)&&n>=min&&n<=max,'Giá trị số không hợp lệ');return n}
export function int(v,min=0,max=2147483647){const n=num(v,min,max);need(Number.isInteger(n),'Yêu cầu số nguyên');return n}
export function date(v){const s=str(v,25).replace('T',' ');need(/^\d{4}-\d{2}-\d{2} \d{2}:\d{2}(:\d{2})?$/.test(s)&&!isNaN(Date.parse(s.replace(' ','T')+'+07:00')),'Ngày giờ không hợp lệ');return s.length===16?s+':00':s}
export async function verify(password,hash){try{const [method,salt,hex]=hash.split('$');const [p,algo,rounds]=method.split(':');if(p!=='pbkdf2'||algo!=='sha256'||+rounds<100000||+rounds>1000000||hex.length!==64)return false;const got=await promisify(pbkdf2)(password,salt,+rounds,32,'sha256');return timingSafeEqual(got,Buffer.from(hex,'hex'))}catch{return false}}
