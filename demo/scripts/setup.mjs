import mysql from 'mysql2/promise';
import {config,pool} from '../src/db.mjs';
import fs from 'node:fs';
import {randomBytes,pbkdf2Sync} from 'node:crypto';
const args=process.argv.slice(2);const c=await mysql.createConnection({...config,database:undefined,multipleStatements:true});
try{
 if(args.includes('--import')) {
  if(config.database!=='httt_ql_uu_dai_demo')throw Error('File SQL gốc dùng schema httt_ql_uu_dai_demo');
  await c.query(fs.readFileSync('sql/01-database.sql','utf8'));
 }
 await c.query('USE '+c.escapeId(config.database));
 await c.query(fs.readFileSync('sql/02-extension.sql','utf8'));
 if(args.includes('--demo-passwords')){
  const password=process.env.DEMO_PASSWORD||'Demo@123456';
  const [accounts]=await c.execute("SELECT maTaiKhoan FROM TaiKhoan WHERE tenDangNhap REGEXP '^(tv[0-9]{3}|admin[0-9]{2})$'");
  for(const a of accounts){const salt=randomBytes(16).toString('hex');const hash=pbkdf2Sync(password,salt,600000,32,'sha256').toString('hex');await c.execute('UPDATE TaiKhoan SET matKhauHash=? WHERE maTaiKhoan=?',[`pbkdf2:sha256:600000$${salt}$${hash}`,a.maTaiKhoan]);}
  console.log('Đã đặt mật khẩu cho các tài khoản demo.');
 }
 console.log('Thiết lập hoàn tất.');
}finally{await c.end();await pool.end()}
