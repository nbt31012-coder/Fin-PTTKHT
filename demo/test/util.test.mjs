import test from 'node:test';
import assert from 'node:assert/strict';
import {id,int,date,verify} from '../src/util.mjs';
import {pbkdf2Sync} from 'node:crypto';
import {active} from '../src/business.mjs';
test('Campaign date and state are both required',()=>{const t='2026-12-16 18:00:00',p={trangThai:'DANG_HOAT_DONG',ngayBatDau:'2026-12-01 00:00:00',ngayKetThuc:'2026-12-31 23:59:59'};assert.equal(active(p,t),true);assert.equal(active({...p,trangThai:'TAM_DUNG'},t),false);assert.equal(active(p,'2027-01-01 00:00:00'),false)});
test('Input validation',()=>{assert.throws(()=>int(-1));assert.throws(()=>int(2.1));assert.throws(()=>date('invalid'));assert.equal(date('2026-12-16T18:00'),'2026-12-16 18:00:00');assert.ok(id('CT').length<=40)});
test('Password hash verification',async()=>{const salt='12345678',hex=pbkdf2Sync('test',salt,100000,32,'sha256').toString('hex'),hash='pbkdf2:sha256:100000$'+salt+'$'+hex;assert.equal(await verify('test',hash),true);assert.equal(await verify('wrong',hash),false)});
