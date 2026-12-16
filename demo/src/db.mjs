import mysql from 'mysql2/promise';
import fs from 'node:fs';
if(fs.existsSync('.env')) for(const line of fs.readFileSync('.env','utf8').split(/\r?\n/)){const m=line.match(/^([A-Z_]+)=(.*)$/);if(m&&process.env[m[1]]===undefined)process.env[m[1]]=m[2].trim();}
export const config={host:process.env.DB_HOST||'127.0.0.1',port:Number(process.env.DB_PORT||3306),user:process.env.DB_USER||'root',password:process.env.DB_PASSWORD||'',database:process.env.DB_NAME||'httt_ql_uu_dai_demo',dateStrings:true,timezone:'+07:00',decimalNumbers:true};
export const pool=mysql.createPool({...config,connectionLimit:10});
export async function query(db,sql,args=[]){return (await db.execute(sql,args))[0]}
export async function tx(fn){const c=await pool.getConnection();try{await c.query("SET time_zone = '+07:00'");await c.beginTransaction();const x=await fn(c);await c.commit();return x}catch(e){await c.rollback();throw e}finally{c.release()}}
