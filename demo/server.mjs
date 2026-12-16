import http from 'node:http';
import fs from 'node:fs/promises';
import {randomBytes} from 'node:crypto';
import {pool,query as q,tx} from './src/db.mjs';
import {now,id,verify,need,fail,str,int,num,date} from './src/util.mjs';
import {createCampaign,updateCampaign,exchange,useVoucher,runAllocation,processOrder,createDispute,decideDispute,audit} from './src/business.mjs';
const sessions=new Map(), attempts=new Map();
const send=(res,status,data)=>{res.writeHead(status,{'Content-Type':'application/json; charset=utf-8','Cache-Control':'no-store','X-Content-Type-Options':'nosniff'});res.end(JSON.stringify(data))};
async function body(req){let s='';for await(const c of req){s+=c;if(s.length>100000)fail('Dữ liệu quá lớn',413)}try{return JSON.parse(s||'{}')}catch{fail('JSON không hợp lệ')}}
const sid=req=>req.headers.cookie?.match(/(?:^|;\s*)session=([a-f0-9]+)/)?.[1];
async function user(req){const session=sessions.get(sid(req));if(!session||session.until<Date.now())fail('Vui lòng đăng nhập lại',401);const [a]=await q(pool,`SELECT tk.maTaiKhoan,tk.tenDangNhap,tk.vaiTro,tk.trangThai,tv.maThanhVien,tv.hoTen AS memberName,qt.maQuanTriVien,qt.hoTen AS adminName FROM TaiKhoan tk LEFT JOIN ThanhVien tv ON tv.maTaiKhoan=tk.maTaiKhoan LEFT JOIN QuanTriVien qt ON qt.maTaiKhoan=tk.maTaiKhoan WHERE tk.maTaiKhoan=?`,[session.account]);if(!a||a.trangThai!=='HOAT_DONG')fail('Tài khoản bị khóa',401);return {...a,hoTen:a.memberName||a.adminName}}
const admin=a=>{if(a.vaiTro!=='QUAN_TRI_VIEN')fail('Không có quyền quản trị',403)};
const member=a=>{if(a.vaiTro!=='THANH_VIEN')fail('Chức năng dành cho thành viên',403)};
const tables={
 members:'SELECT tv.*,h.tenHang,tk.tenDangNhap,tk.trangThai,x.soDuXuHienTai FROM ThanhVien tv JOIN HangThanhVien h ON h.maHang=tv.maHang JOIN TaiKhoan tk ON tk.maTaiKhoan=tv.maTaiKhoan LEFT JOIN TaiKhoanXu x ON x.maThanhVien=tv.maThanhVien ORDER BY tv.maThanhVien',
 campaigns:'SELECT p.*,v.tenVoucher,v.loaiVoucher,v.giaTriGiam,v.xuCanDoi,v.donHangToiThieu,r.hangToiThieu,r.soDonToiThieu,r.chiTieuToiThieu,r.xuToiThieu,r.kyCap,r.tuDong FROM ChuongTrinhKhuyenMai p LEFT JOIN Voucher v ON v.maVoucher=p.maVoucher LEFT JOIN QuyTacPhanBo r ON r.maChuongTrinh=p.maChuongTrinh ORDER BY p.ngayTao DESC',
 vouchers:'SELECT * FROM Voucher ORDER BY ngayBatDau DESC',
 issued:'SELECT a.*,tv.hoTen,v.tenVoucher FROM VoucherThanhVien a JOIN ThanhVien tv ON tv.maThanhVien=a.maThanhVien JOIN Voucher v ON v.maVoucher=a.maVoucher ORDER BY ngayNhan DESC',
 orders:'SELECT o.*,tv.hoTen FROM DonHang o JOIN ThanhVien tv ON tv.maThanhVien=o.maThanhVien ORDER BY o.maDonHang DESC',
 exchanges:'SELECT g.*,tv.hoTen,v.tenVoucher FROM GiaoDichDoiVoucher g JOIN ThanhVien tv ON tv.maThanhVien=g.maThanhVien JOIN Voucher v ON v.maVoucher=g.maVoucher ORDER BY thoiGianDoi DESC',
 cashback:'SELECT g.*,tv.hoTen FROM GiaoDichHoanXu g JOIN TaiKhoanXu x ON x.maTaiKhoanXu=g.maTaiKhoanXu JOIN ThanhVien tv ON tv.maThanhVien=x.maThanhVien ORDER BY thoiGianGiaoDich DESC',
 accrual:'SELECT g.*,tv.hoTen,t.maChuKy FROM GiaoDichTichLuy g JOIN ThanhTichChuKy t ON t.maThanhTich=g.maThanhTich JOIN ThanhVien tv ON tv.maThanhVien=t.maThanhVien ORDER BY g.thoiDiem DESC',
 achievement:'SELECT t.*,tv.hoTen,h.tenHang FROM ThanhTichChuKy t JOIN ThanhVien tv ON tv.maThanhVien=t.maThanhVien JOIN HangThanhVien h ON h.maHang=t.maHangHienTai ORDER BY maChuKy DESC',
 disputes:'SELECT y.*,tv.hoTen FROM YeuCauTraSoat y JOIN ThanhVien tv ON tv.maThanhVien=y.maThanhVien ORDER BY ngayGui DESC',
 policies:'SELECT p.*,h.tenHang FROM QuyDinhHoanXu p JOIN HangThanhVien h ON h.maHang=p.maHang ORDER BY ngayBatDau DESC',
 cycles:'SELECT * FROM ChuKyTichLuy ORDER BY ngayBatDau DESC',
 ranks:'SELECT * FROM HangThanhVien ORDER BY thuTuHang',
 thresholds:'SELECT n.*,h.tenHang,p.ngayHieuLuc,p.ngayHetHieuLuc FROM NguongXetHang n JOIN HangThanhVien h ON h.maHang=n.maHang JOIN QuyDinhTichLuy p ON p.maQuyDinh=n.maQuyDinh ORDER BY p.ngayHieuLuc DESC,h.thuTuHang',
 exclusions:'SELECT * FROM QuyDinhLoaiTru',
 rankhistory:'SELECT l.*,tv.hoTen FROM LichSuXetHang l JOIN ThanhTichChuKy t ON t.maThanhTich=l.maThanhTich JOIN ThanhVien tv ON tv.maThanhVien=t.maThanhVien ORDER BY thoiDiem DESC',
 audit:'SELECT * FROM NhatKyHeThong ORDER BY thoiDiem DESC LIMIT 500',
 recovery:'SELECT * FROM ThuHoiXu ORDER BY thoiDiem DESC'
};
async function memberData(a){const m=a.maThanhVien,t=now();const jobs={
 profile:['SELECT tv.*,h.tenHang,h.thuTuHang,x.soDuXuHienTai,x.trangThai AS viTrangThai FROM ThanhVien tv JOIN HangThanhVien h ON h.maHang=tv.maHang LEFT JOIN TaiKhoanXu x ON x.maThanhVien=tv.maThanhVien WHERE tv.maThanhVien=?',[m]],
 benefits:["SELECT q.* FROM QuyenLoiThanhVien q JOIN HangQuyenLoi hq ON hq.maQuyenLoi=q.maQuyenLoi JOIN ThanhVien t ON t.maHang=hq.maHang WHERE t.maThanhVien=? AND q.trangThai='DANG_AP_DUNG' AND q.ngayBatDau<=? AND (q.ngayKetThuc IS NULL OR q.ngayKetThuc>?)",[m,t,t]],
 vouchers:["SELECT v.*,p.trangThai AS chuongTrinhStatus,p.soLuongPhanBo,p.soLuongDaCap,p.ngayBatDau AS ctStart,p.ngayKetThuc AS ctEnd,r.hangToiThieu,r.soDonToiThieu,r.chiTieuToiThieu,r.xuToiThieu FROM Voucher v LEFT JOIN ChuongTrinhKhuyenMai p ON p.maVoucher=v.maVoucher LEFT JOIN QuyTacPhanBo r ON r.maChuongTrinh=p.maChuongTrinh WHERE v.xuCanDoi IS NOT NULL ORDER BY v.ngayBatDau DESC",[]],
 wallet:['SELECT a.*,v.tenVoucher,v.giaTriGiam,v.loaiVoucher,v.donHangToiThieu,v.ngayBatDau,v.ngayKetThuc,v.dieuKienApDung FROM VoucherThanhVien a JOIN Voucher v ON v.maVoucher=a.maVoucher WHERE a.maThanhVien=? ORDER BY a.ngayNhan DESC',[m]],
 orders:['SELECT * FROM DonHang WHERE maThanhVien=? ORDER BY maDonHang DESC',[m]],
 cashback:['SELECT g.* FROM GiaoDichHoanXu g JOIN TaiKhoanXu x ON x.maTaiKhoanXu=g.maTaiKhoanXu WHERE x.maThanhVien=? ORDER BY thoiGianGiaoDich DESC',[m]],
 recovery:['SELECT g.* FROM ThuHoiXu g JOIN TaiKhoanXu x ON x.maTaiKhoanXu=g.maTaiKhoanXu WHERE x.maThanhVien=? ORDER BY thoiDiem DESC',[m]],
 exchanges:['SELECT g.*,v.tenVoucher FROM GiaoDichDoiVoucher g JOIN Voucher v ON v.maVoucher=g.maVoucher WHERE maThanhVien=? ORDER BY thoiGianDoi DESC',[m]],
 achievement:['SELECT t.*,h.tenHang,c.ngayBatDau,c.ngayKetThuc FROM ThanhTichChuKy t JOIN HangThanhVien h ON h.maHang=t.maHangHienTai JOIN ChuKyTichLuy c ON c.maChuKy=t.maChuKy WHERE t.maThanhVien=? ORDER BY c.ngayBatDau DESC',[m]],
 accrual:['SELECT g.*,t.maChuKy FROM GiaoDichTichLuy g JOIN ThanhTichChuKy t ON g.maThanhTich=t.maThanhTich WHERE t.maThanhVien=? ORDER BY thoiDiem DESC',[m]],
 rankhistory:['SELECT l.*,t.maChuKy FROM LichSuXetHang l JOIN ThanhTichChuKy t ON t.maThanhTich=l.maThanhTich WHERE t.maThanhVien=? ORDER BY thoiDiem DESC',[m]],
 disputes:['SELECT * FROM YeuCauTraSoat WHERE maThanhVien=? ORDER BY ngayGui DESC',[m]],
 thresholds:[tables.thresholds,[]],ranks:[tables.ranks,[]],cycles:[tables.cycles,[]],
 campaigns:["SELECT maChuongTrinh,tenChuongTrinh,loaiUuDai,moTa,ngayBatDau,ngayKetThuc,phamViApDung FROM ChuongTrinhKhuyenMai WHERE trangThai='DANG_HOAT_DONG' AND ngayBatDau<=? AND ngayKetThuc>?",[t,t]]
};return Object.fromEntries(await Promise.all(Object.entries(jobs).map(async([k,[s,v]])=>[k,await q(pool,s,v)])))}
async function adminData(){return Object.fromEntries(await Promise.all(Object.entries(tables).map(async([k,s])=>[k,await q(pool,s)])))}
async function settings(a,b){return tx(async c=>{
 if(b.action==='cashback'){
 const start=date(b.start),end=b.end?date(b.end):null;need(!end||end>start,'Thời hạn không hợp lệ');need(start>=now(),'Chính sách mới không được hồi tố');const rank=str(b.rank,40);
 const prior=await q(c,'SELECT * FROM QuyDinhHoanXu WHERE maHang=? AND (ngayKetThuc IS NULL OR ngayKetThuc>?) AND ngayBatDau<? FOR UPDATE',[rank,start,end||'9999-12-31 23:59:59']);
 for(const r of prior){need(r.ngayBatDau<start,'Chính sách chồng lấn');await q(c,'UPDATE QuyDinhHoanXu SET ngayKetThuc=? WHERE maQuyDinh=?',[start,r.maQuyDinh])}
 await q(c,"INSERT INTO QuyDinhHoanXu VALUES (?,?,?,?,?,?,?,?,'DANG_AP_DUNG',?)",[id('HX'),str(b.name,100),rank,num(b.rate,0,100),int(b.cap),num(b.min),start,end,a.maQuanTriVien]);
 }else if(b.action==='cycle'){
 const start=str(b.start,10),end=str(b.end,10);need(/^\d{4}-(01-01|07-01)$/.test(start)&&end===start.slice(0,4)+(start.endsWith('01-01')?'-06-30':'-12-31'),'Chu kỳ phải là 6 tháng theo năm');const [over]=await q(c,'SELECT * FROM ChuKyTichLuy WHERE ngayBatDau<=? AND ngayKetThuc>=? FOR UPDATE',[end,start]);need(!over,'Chu kỳ đã tồn tại hoặc chồng lấn');await q(c,'INSERT INTO ChuKyTichLuy VALUES (?,?,?,?)',[id('CK'),start,end,start>now().slice(0,10)?'CHUA_BAT_DAU':end<now().slice(0,10)?'DA_KET_THUC':'DANG_AP_DUNG']);
 }else if(b.action==='threshold'){
 const start=date(b.start);need(start>=now(),'Không được hồi tố quy định');const [old]=await q(c,'SELECT * FROM QuyDinhTichLuy WHERE ngayHetHieuLuc IS NULL ORDER BY ngayHieuLuc DESC LIMIT 1 FOR UPDATE');need(!old||old.ngayHieuLuc<start,'Thời gian quy định chồng lấn');
 if(old)await q(c,'UPDATE QuyDinhTichLuy SET ngayHetHieuLuc=? WHERE maQuyDinh=?',[start,old.maQuyDinh]);const code=id('TL');await q(c,'INSERT INTO QuyDinhTichLuy VALUES (?,?,NULL,?)',[code,start,a.maQuanTriVien]);let prevO=-1,prevS=-1;for(const r of b.thresholds){const orders=int(r.orders),spend=num(r.spend);need(orders>=prevO&&spend>=prevS,'Ngưỡng phải tăng dần');await q(c,'INSERT INTO NguongXetHang VALUES (?,?,?,?)',[code,r.rank,orders,spend]);prevO=orders;prevS=spend}for(const type of [...new Set(String(b.exclusions||'').split(',').map(s=>s.trim()).filter(Boolean))])await q(c,'INSERT INTO QuyDinhLoaiTru VALUES (?,?)',[code,str(type,40)]);
 }else fail('Thao tác không hợp lệ');await audit(c,a,'CAP_NHAT_CAU_HINH',b.action);return {}
})}
async function route(req,res,path){
 if(req.method==='POST'&&path==='/api/login'){
 const b=await body(req),key=req.socket.remoteAddress;const record=attempts.get(key)||{n:0,until:Date.now()+60000};if(record.until<Date.now()){record.n=0;record.until=Date.now()+60000}if(++record.n>15)fail('Thử lại sau một phút',429);attempts.set(key,record);
 const [a]=await q(pool,'SELECT * FROM TaiKhoan WHERE tenDangNhap=?',[str(b.username,100)]);if(!a||a.trangThai!=='HOAT_DONG'||!(await verify(String(b.password||'').slice(0,200),a.matKhauHash)))fail('Tên đăng nhập, mật khẩu không đúng hoặc tài khoản bị khóa',401);
 const token=randomBytes(32).toString('hex');sessions.set(token,{account:a.maTaiKhoan,until:Date.now()+8*3600000});res.setHeader('Set-Cookie','session='+token+'; Path=/; HttpOnly; SameSite=Strict; Max-Age=28800'+(process.env.COOKIE_SECURE==='1'?'; Secure':''));await q(pool,'UPDATE TaiKhoan SET lanDangNhapCuoi=? WHERE maTaiKhoan=?',[now(),a.maTaiKhoan]);return {role:a.vaiTro};
 }
 if(path==='/api/integration/order'&&req.method==='POST'){need(process.env.INTEGRATION_KEY&&req.headers.authorization==='Bearer '+process.env.INTEGRATION_KEY,'Nguồn tích hợp chưa xác thực');const r=await processOrder(null,await body(req));await runAllocation();return r}
 const a=await user(req);
 if(path==='/api/me')return a;
 if(path==='/api/logout'&&req.method==='POST'){sessions.delete(sid(req));res.setHeader('Set-Cookie','session=; Path=/; HttpOnly; SameSite=Strict; Max-Age=0');return {}}
 if(path==='/api/data'&&req.method==='GET')return {user:a,now:now(),data:a.vaiTro==='QUAN_TRI_VIEN'?await adminData():await memberData(a)};
 if(req.method!=='POST')fail('Không tìm thấy',404);
 const b=await body(req);
 if(path==='/api/profile'){member(a);const email=String(b.email||'').slice(0,100),phone=String(b.phone||'').slice(0,15);need(!email||/^[^\s@]+@[^\s@]+\.[^\s@]+$/.test(email),'Email sai định dạng');need(!phone||/^\+?[0-9]{9,14}$/.test(phone),'Số điện thoại không hợp lệ');await q(pool,'UPDATE ThanhVien SET hoTen=?,email=?,soDienThoai=?,ngaySinh=? WHERE maThanhVien=?',[str(b.name,100),email||null,phone||null,b.dob||null,a.maThanhVien]);return {}}
 if(path==='/api/exchange'){member(a);return exchange(a,b)}
 if(path==='/api/use'){member(a);return useVoucher(a,b)}
 if(path==='/api/dispute'){member(a);return createDispute(a,b)}
 admin(a);
 if(path==='/api/campaign/create')return createCampaign(a,b);
 if(path==='/api/campaign/update')return updateCampaign(a,b);
 if(path==='/api/member/lock')return tx(async c=>{const [m]=await q(c,'SELECT * FROM ThanhVien WHERE maThanhVien=?',[b.code]);need(m,'Không có thành viên');need(['HOAT_DONG','BI_KHOA'].includes(b.status),'Trạng thái không hợp lệ');await q(c,'UPDATE TaiKhoan SET trangThai=? WHERE maTaiKhoan=?',[b.status,m.maTaiKhoan]);await audit(c,a,'TRANG_THAI_TAI_KHOAN',b.code,b.status);return {}});
 if(path==='/api/order/process'){const r=await processOrder(a,b);await runAllocation();return r}
 if(path==='/api/dispute/decide')return decideDispute(a,b);
 if(path==='/api/settings')return settings(a,b);
 fail('Không tìm thấy chức năng',404)
}
const files={'/':'index.html','/app.js':'app.js','/style.css':'style.css'};
const types={'.html':'text/html; charset=utf-8','.js':'text/javascript; charset=utf-8','.css':'text/css; charset=utf-8'};
http.createServer(async(req,res)=>{try{const path=new URL(req.url,'http://localhost').pathname;if(path.startsWith('/api/')){if(req.method==='POST'&&req.headers['sec-fetch-site']==='cross-site')fail('Yêu cầu không hợp lệ',403);send(res,200,await route(req,res,path));}else if(files[path]){const f=files[path];res.writeHead(200,{'Content-Type':types[f.slice(f.lastIndexOf('.'))],'X-Content-Type-Options':'nosniff','Content-Security-Policy':"default-src 'self'; script-src 'self'; style-src 'self' 'unsafe-inline'; img-src 'self' data:; frame-ancestors 'none'"});res.end(await fs.readFile(new URL('./public/'+f,import.meta.url)))}else send(res,404,{error:'Không tìm thấy'})}catch(e){if(!e.status)console.error(e.message);send(res,e.status|| (e.code==='ER_DUP_ENTRY'?409:500),{error:e.status?e.message:e.code==='ER_DUP_ENTRY'?'Dữ liệu đã tồn tại hoặc giao dịch đã gửi':'Không thể xử lý. Kiểm tra dữ liệu và kết nối máy chủ.'})}}).listen(Number(process.env.PORT||3000),()=>console.log('http://localhost:'+ (process.env.PORT||3000)));
let running=false;async function worker(){if(running)return;running=true;try{await runAllocation()}catch(e){console.error('Phân bổ:',e.message)}finally{running=false}}setInterval(worker,60000).unref();worker();
