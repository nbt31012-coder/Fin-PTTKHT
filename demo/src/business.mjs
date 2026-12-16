import {pool,query as q,tx} from './db.mjs';
import {id,now,need,fail,str,int,num,date} from './util.mjs';
export async function audit(c,actor,action,target,detail=''){await q(c,'INSERT INTO NhatKyHeThong (maNhatKy,maTaiKhoan,hanhDong,doiTuong,chiTiet,thoiDiem) VALUES (?,?,?,?,?,?)',[id('NK'),actor?.maTaiKhoan||null,action,target,typeof detail==='string'?detail:JSON.stringify(detail),now()])}
export const active=(x,t=now())=>x&&x.trangThai==='DANG_HOAT_DONG'&&x.ngayBatDau<=t&&x.ngayKetThuc>t;
const inDate=(v,t=now())=>v&&v.ngayBatDau<=t&&v.ngayKetThuc>t;
export async function allocate(c,campaignId,actor=null){
 const [p]=await q(c,'SELECT * FROM ChuongTrinhKhuyenMai WHERE maChuongTrinh=? FOR UPDATE',[campaignId]);
 if(!active(p)||p.loaiUuDai!=='VOUCHER'||!p.maVoucher)return 0;
 const [r]=await q(c,'SELECT * FROM QuyTacPhanBo WHERE maChuongTrinh=?',[campaignId]);
 if(!r||!r.tuDong)return 0;
 const [v]=await q(c,'SELECT * FROM Voucher WHERE maVoucher=? FOR UPDATE',[p.maVoucher]);
 if(!inDate(v)||v.xuCanDoi!==null)return 0;
 const t=now(), period=r.kyCap==='THANG'?t.slice(0,7):r.kyCap==='CHU_KY'?t.slice(0,4)+(Number(t.slice(5,7))<=6?'H1':'H2'):'CT-'+p.maChuongTrinh.slice(-16);
 let slots=p.soLuongPhanBo-p.soLuongDaCap;
 if(slots<=0)return 0;
 const rows=await q(c,`SELECT tv.maThanhVien FROM ThanhVien tv JOIN TaiKhoan tk ON tk.maTaiKhoan=tv.maTaiKhoan JOIN HangThanhVien h ON h.maHang=tv.maHang LEFT JOIN TaiKhoanXu x ON x.maThanhVien=tv.maThanhVien
 LEFT JOIN ThanhTichChuKy tt ON tt.maThanhVien=tv.maThanhVien AND tt.maChuKy=(SELECT maChuKy FROM ChuKyTichLuy WHERE ngayBatDau<=? AND ngayKetThuc>=? ORDER BY ngayBatDau DESC LIMIT 1)
 WHERE tk.trangThai='HOAT_DONG' AND h.trangThai='HOAT_DONG' AND h.thuTuHang>=? AND COALESCE(tt.tongSoDon,0)>=? AND COALESCE(tt.tongChiTieu,0)>=? AND COALESCE(x.soDuXuHienTai,0)>=?
 AND NOT EXISTS(SELECT 1 FROM VoucherThanhVien a WHERE a.maThanhVien=tv.maThanhVien AND a.maVoucher=? AND a.kyQuyenLoi=?) ORDER BY h.thuTuHang DESC,tv.ngayThamGia,tv.maThanhVien`,[t.slice(0,10),t.slice(0,10),r.hangToiThieu,r.soDonToiThieu,r.chiTieuToiThieu,r.xuToiThieu,v.maVoucher,period]);
 let count=0;for(const m of rows.slice(0,slots)){await q(c,"INSERT INTO VoucherThanhVien VALUES (?,?,?,?, 'THEO_HANG','CHUA_SU_DUNG',NULL,?,NULL,?)",[id('VT'),v.maVoucher,m.maThanhVien,t,period,campaignId]);count++}
 if(count){await q(c,'UPDATE ChuongTrinhKhuyenMai SET soLuongDaCap=?,trangThaiPhanBo=? WHERE maChuongTrinh=?',[p.soLuongDaCap+count,count===slots?'HET_SUAT':'DANG_PHAN_BO',campaignId]);await audit(c,actor,'PHAN_BO_VOUCHER',campaignId,{count,period})}return count;
}
export async function runAllocation(){const t=now();const today=t.slice(0,10);
 await tx(async c=>{await q(c,"UPDATE ChuKyTichLuy SET trangThai=CASE WHEN ngayBatDau>? THEN 'CHUA_BAT_DAU' WHEN ngayKetThuc<? THEN 'DA_KET_THUC' ELSE 'DANG_AP_DUNG' END WHERE trangThai<>CASE WHEN ngayBatDau>? THEN 'CHUA_BAT_DAU' WHEN ngayKetThuc<? THEN 'DA_KET_THUC' ELSE 'DANG_AP_DUNG' END",[today,today,today,today]);const [cy]=await q(c,"SELECT * FROM ChuKyTichLuy WHERE ngayBatDau<=? AND ngayKetThuc>=? LIMIT 1 FOR UPDATE",[today,today]);if(cy){const missing=await q(c,"SELECT tv.maThanhVien,tv.maHang FROM ThanhVien tv JOIN TaiKhoan tk ON tk.maTaiKhoan=tv.maTaiKhoan WHERE tk.trangThai='HOAT_DONG' AND NOT EXISTS(SELECT 1 FROM ThanhTichChuKy x WHERE x.maThanhVien=tv.maThanhVien AND x.maChuKy=?)",[cy.maChuKy]);for(const m of missing)await q(c,"INSERT IGNORE INTO ThanhTichChuKy VALUES (?,?,?,?,?,0,0,?)",[id('TT'),m.maThanhVien,cy.maChuKy,m.maHang,m.maHang,t]);}});
 await q(pool,"UPDATE ChuongTrinhKhuyenMai SET trangThai='KET_THUC',trangThaiPhanBo=IF(maVoucher IS NULL,NULL,'NGUNG_PHAN_BO') WHERE trangThai IN ('DANG_HOAT_DONG','TAM_DUNG') AND ngayKetThuc<=?",[t]);await q(pool,"UPDATE VoucherThanhVien a JOIN Voucher v ON v.maVoucher=a.maVoucher SET a.trangThaiSuDung='HET_HAN' WHERE a.trangThaiSuDung='CHUA_SU_DUNG' AND v.ngayKetThuc<=?",[t]);const rows=await q(pool,"SELECT p.maChuongTrinh FROM ChuongTrinhKhuyenMai p JOIN QuyTacPhanBo r ON r.maChuongTrinh=p.maChuongTrinh WHERE p.trangThai='DANG_HOAT_DONG' AND r.tuDong=1 AND p.ngayBatDau<=? AND p.ngayKetThuc>? AND p.soLuongDaCap<p.soLuongPhanBo",[t,t]);for(const p of rows)await tx(c=>allocate(c,p.maChuongTrinh))}
export async function createCampaign(a,b){return tx(async c=>{
 const name=str(b.name),type=str(b.type,20),start=date(b.start),end=date(b.end);
 need(['VOUCHER','TICH_LUY','HOAN_XU'].includes(type)&&start<end&&end>now(),'Loại hoặc thời gian chương trình không hợp lệ');
 const code=b.code?str(b.code,40):id('CT');if(b.draft){const [draft]=await q(c,'SELECT * FROM ChuongTrinhKhuyenMai WHERE maChuongTrinh=? FOR UPDATE',[code]);need(draft&&draft.loaiUuDai==='VOUCHER'&&draft.trangThai==='CHUA_KICH_HOAT'&&!draft.maVoucher&&type==='VOUCHER','Chỉ bổ sung voucher vào chương trình nháp chưa có voucher')}const status=b.activate?'DANG_HOAT_DONG':'CHUA_KICH_HOAT';let vc=null,total=null,alloc=null;
 if(type==='VOUCHER'){
  const vtype=str(b.vtype,30);need(['GIAM_TIEN','GIAM_PHAN_TRAM','MIEN_PHI_VAN_CHUYEN','HOAN_XU'].includes(vtype),'Loại voucher không hợp lệ');
  const value=int(b.value,1,['GIAM_PHAN_TRAM','HOAN_XU'].includes(vtype)?100:2147483647),minOrder=int(b.minOrder),mode=b.mode||'auto';need(['auto','exchange'].includes(mode),'Hình thức không hợp lệ');total=int(b.quantity,1);const rank=int(b.rank??1,1,4),orders=int(b.orders??0),spend=num(b.spend??0),coins=num(b.coins??0);const period=b.period||'CHUONG_TRINH';need(['CHUONG_TRINH','THANG','CHU_KY'].includes(period),'Kỳ cấp không hợp lệ');
  vc=id('VC');alloc=b.activate?'DANG_PHAN_BO':'CHUA_PHAN_BO';
  await q(c,'INSERT INTO Voucher VALUES (?,?,?,?,?,?,?,?,?,?)',[vc,str(b.vname||name),vtype,value,mode==='exchange'?int(b.cost,1):null,minOrder,start,end,mode==='exchange'?total:null,`Hạng tối thiểu: ${rank}; ${mode==='auto'?'Tự động cấp':'Đổi Xu'}; ${b.conditions||''}`]);
  if(b.draft)await q(c,'UPDATE ChuongTrinhKhuyenMai SET tenChuongTrinh=?,moTa=?,ngayBatDau=?,ngayKetThuc=?,phamViApDung=?,trangThai=?,maVoucher=?,soLuongPhanBo=?,soLuongDaCap=0,trangThaiPhanBo=? WHERE maChuongTrinh=?',[name,String(b.description||'').slice(0,1000),start,end,String(b.scope||'Thành viên đủ điều kiện').slice(0,255),status,vc,total,alloc,code]);else await q(c,'INSERT INTO ChuongTrinhKhuyenMai VALUES (?,?,?,?,?,?,?,?,?,?,?,?,?,?)',[code,name,type,String(b.description||'').slice(0,1000),start,end,String(b.scope||'Thành viên đủ điều kiện').slice(0,255),status,now(),vc,total,0,alloc,a.maQuanTriVien]);
  await q(c,'INSERT INTO QuyTacPhanBo VALUES (?,?,?,?,?,?,?)',[code,rank,orders,spend,coins,period,mode==='auto']);
 }else await q(c,'INSERT INTO ChuongTrinhKhuyenMai VALUES (?,?,?,?,?,?,?,?,?,NULL,NULL,NULL,NULL,?)',[code,name,type,String(b.description||'').slice(0,1000),start,end,String(b.scope||'Toàn hệ thống').slice(0,255),status,now(),a.maQuanTriVien]);
 await audit(c,a,'TAO_CHUONG_TRINH',code);return {code,allocated:await allocate(c,code,a)};
})}
export async function updateCampaign(a,b){return tx(async c=>{
 const [p]=await q(c,'SELECT * FROM ChuongTrinhKhuyenMai WHERE maChuongTrinh=? FOR UPDATE',[b.code]);need(p&&p.trangThai!=='KET_THUC','Chương trình không tồn tại hoặc đã kết thúc');
 if(b.action==='allocate')return {allocated:await allocate(c,p.maChuongTrinh,a)};
 if(b.action==='edit'){
  const name=str(b.name);let quantity=p.soLuongPhanBo;
  if(p.maVoucher){quantity=int(b.quantity,p.soLuongPhanBo);need(quantity>=p.soLuongDaCap,'Không được giảm dưới số đã cấp');const [v]=await q(c,'SELECT * FROM Voucher WHERE maVoucher=? FOR UPDATE',[p.maVoucher]);if(v.xuCanDoi!==null&&v.soLuongConLai!==null)await q(c,'UPDATE Voucher SET soLuongConLai=soLuongConLai+? WHERE maVoucher=?',[quantity-p.soLuongPhanBo,p.maVoucher]);}
  await q(c,'UPDATE ChuongTrinhKhuyenMai SET tenChuongTrinh=?,moTa=?,soLuongPhanBo=? WHERE maChuongTrinh=?',[name,String(b.description||'').slice(0,1000),quantity,p.maChuongTrinh]);await audit(c,a,'SUA_CHUONG_TRINH',p.maChuongTrinh,b);return {allocated:await allocate(c,p.maChuongTrinh,a)}
 }
 const next=b.status;const allowed={CHUA_KICH_HOAT:['DANG_HOAT_DONG','KET_THUC'],DANG_HOAT_DONG:['TAM_DUNG','KET_THUC'],TAM_DUNG:['DANG_HOAT_DONG','KET_THUC']};need(allowed[p.trangThai]?.includes(next),'Chuyển trạng thái không hợp lệ');if(next==='DANG_HOAT_DONG'){need(p.ngayKetThuc>now(),'Chương trình đã hết hạn');need(p.loaiUuDai!=='VOUCHER'||p.maVoucher,'Cần tạo voucher trước khi kích hoạt')}
 await q(c,'UPDATE ChuongTrinhKhuyenMai SET trangThai=?,trangThaiPhanBo=? WHERE maChuongTrinh=?',[next,p.maVoucher?(next==='DANG_HOAT_DONG'?(p.soLuongDaCap>=p.soLuongPhanBo?'HET_SUAT':'DANG_PHAN_BO'):'NGUNG_PHAN_BO'):null,p.maChuongTrinh]);await audit(c,a,'TRANG_THAI_CHUONG_TRINH',p.maChuongTrinh,next);return {allocated:await allocate(c,p.maChuongTrinh,a)}
})}
export async function exchange(a,b){return tx(async c=>{
 const token=str(b.token,40);const gid='D'+token.slice(0,39);
 const [p]=await q(c,'SELECT * FROM ChuongTrinhKhuyenMai WHERE maVoucher=? ORDER BY ngayBatDau DESC LIMIT 1 FOR UPDATE',[b.voucher]);
 const [v]=await q(c,'SELECT * FROM Voucher WHERE maVoucher=? FOR UPDATE',[b.voucher]);need(inDate(v)&&v.xuCanDoi!==null,'Voucher không thể đổi hoặc đã hết hiệu lực');
 const [old]=await q(c,'SELECT * FROM GiaoDichDoiVoucher WHERE maGiaoDichDoi=?',[gid]);if(old){need(old.maThanhVien===a.maThanhVien&&old.maVoucher===v.maVoucher,'Mã yêu cầu đã sử dụng');return {id:old.maVoucherThanhVien}}
 need(!p||active(p),'Chương trình không hoạt động');need(!p||p.soLuongDaCap<p.soLuongPhanBo,'Hết suất chương trình');need(v.soLuongConLai===null||v.soLuongConLai>0,'Voucher đã hết');
 const [x]=await q(c,'SELECT * FROM TaiKhoanXu WHERE maThanhVien=? FOR UPDATE',[a.maThanhVien]);need(x&&x.trangThai==='HOAT_DONG'&&x.soDuXuHienTai>=v.xuCanDoi,'Ví Xu bị khóa hoặc không đủ Xu');
 if(p){const [r]=await q(c,'SELECT * FROM QuyTacPhanBo WHERE maChuongTrinh=?',[p.maChuongTrinh]);if(r){const [h]=await q(c,`SELECT h.thuTuHang, COALESCE(tt.tongSoDon,0) AS orders,COALESCE(tt.tongChiTieu,0) AS spend FROM ThanhVien tv JOIN HangThanhVien h ON tv.maHang=h.maHang LEFT JOIN ThanhTichChuKy tt ON tt.maThanhVien=tv.maThanhVien AND tt.maChuKy=(SELECT maChuKy FROM ChuKyTichLuy WHERE ngayBatDau<=? AND ngayKetThuc>=? LIMIT 1) WHERE tv.maThanhVien=?`,[now().slice(0,10),now().slice(0,10),a.maThanhVien]);need(h.thuTuHang>=r.hangToiThieu&&h.orders>=r.soDonToiThieu&&h.spend>=r.chiTieuToiThieu&&x.soDuXuHienTai>=r.xuToiThieu,'Chưa đạt điều kiện chương trình')}}
 const vt=id('VT'),t=now();await q(c,'UPDATE TaiKhoanXu SET soDuXuHienTai=soDuXuHienTai-?,ngayCapNhatCuoi=? WHERE maTaiKhoanXu=?',[v.xuCanDoi,t,x.maTaiKhoanXu]);
 await q(c,'UPDATE Voucher SET soLuongConLai=soLuongConLai-1 WHERE maVoucher=? AND soLuongConLai IS NOT NULL',[v.maVoucher]);
 await q(c,"INSERT INTO VoucherThanhVien VALUES (?,?,?,?,'DOI_XU','CHUA_SU_DUNG',NULL,NULL,NULL,?)",[vt,v.maVoucher,a.maThanhVien,t,p?.maChuongTrinh||null]);
 await q(c,"INSERT INTO GiaoDichDoiVoucher VALUES (?,?,?,?,?,?,?,'HOAN_THANH','THANH_CONG')",[gid,a.maThanhVien,v.maVoucher,x.maTaiKhoanXu,vt,v.xuCanDoi,t]);
 if(p)await q(c,'UPDATE ChuongTrinhKhuyenMai SET soLuongDaCap=?,trangThaiPhanBo=? WHERE maChuongTrinh=?',[p.soLuongDaCap+1,p.soLuongDaCap+1===p.soLuongPhanBo?'HET_SUAT':'DANG_PHAN_BO',p.maChuongTrinh]);return {id:vt}
})}
export async function useVoucher(a,b){return tx(async c=>{
 const [v]=await q(c,'SELECT a.*,v.ngayBatDau,v.ngayKetThuc,v.donHangToiThieu,v.giaTriGiam,v.loaiVoucher FROM VoucherThanhVien a JOIN Voucher v ON v.maVoucher=a.maVoucher WHERE a.maVoucherThanhVien=? AND a.maThanhVien=? FOR UPDATE',[b.voucher,a.maThanhVien]);need(v&&inDate(v)&&v.trangThaiSuDung==='CHUA_SU_DUNG','Voucher không khả dụng');
 const [o]=await q(c,'SELECT * FROM DonHang WHERE maDonHang=? AND maThanhVien=? FOR UPDATE',[b.order,a.maThanhVien]);need(o&&['CHO_XAC_NHAN','CHO_GIAO','DANG_GIAO'].includes(o.trangThai)&&o.giaTriDuocTinh>=v.donHangToiThieu,'Đơn hàng không đáp ứng điều kiện');const [existing]=await q(c,'SELECT maVoucherThanhVien FROM VoucherThanhVien WHERE maDonHang=? AND trangThaiSuDung=\'DA_SU_DUNG\'',[o.maDonHang]);need(!existing,'Đơn hàng đã dùng voucher');await q(c,"UPDATE VoucherThanhVien SET trangThaiSuDung='DA_SU_DUNG',ngaySuDung=?,maDonHang=? WHERE maVoucherThanhVien=?",[now(),o.maDonHang,v.maVoucherThanhVien]);return {discount:v.loaiVoucher==='GIAM_PHAN_TRAM'?Math.floor(o.giaTriDuocTinh*v.giaTriGiam/100):v.loaiVoucher==='HOAN_XU'?0:Math.min(v.giaTriGiam,o.giaTriDuocTinh)}
})}
export async function processOrder(a,b){return tx(async c=>{
 const [o]=await q(c,'SELECT * FROM DonHang WHERE maDonHang=? FOR UPDATE',[b.order]);need(o,'Không tìm thấy đơn hàng');need(['HOAN_TAT','TRA_HANG_HOAN_TIEN'].includes(o.trangThai),'Đơn hàng chưa hoàn tất hoặc hoàn trả');
 const [m]=await q(c,'SELECT tv.*,tk.trangThai FROM ThanhVien tv JOIN TaiKhoan tk ON tk.maTaiKhoan=tv.maTaiKhoan WHERE tv.maThanhVien=? FOR UPDATE',[o.maThanhVien]);need(m.trangThai==='HOAT_DONG','Tài khoản bị khóa');
 const t=now(),when=o.thoiDiemHoanTat;let result=[];
 const [x]=await q(c,'SELECT * FROM TaiKhoanXu WHERE maThanhVien=? FOR UPDATE',[m.maThanhVien]);
 const [original]=await q(c,"SELECT * FROM GiaoDichTichLuy WHERE maDonHang=? AND loaiGiaoDich='CONG'",[o.maDonHang]);
 const [refund]=await q(c,"SELECT * FROM GiaoDichHoanXu WHERE maDonHang=? AND loaiGiaoDich='CONG_HOAN_TAT' AND trangThaiGiaoDich='THANH_CONG'",[o.maDonHang]);
 let tt=null,rule=null;
 if(o.trangThai==='HOAN_TAT'){
  const [cy]=await q(c,'SELECT * FROM ChuKyTichLuy WHERE ngayBatDau<=? AND ngayKetThuc>=? LIMIT 1',[when.slice(0,10),when.slice(0,10)]);
  [rule]=await q(c,'SELECT * FROM QuyDinhTichLuy WHERE ngayHieuLuc<=? AND (ngayHetHieuLuc IS NULL OR ngayHetHieuLuc>?) ORDER BY ngayHieuLuc DESC LIMIT 1',[when,when]);
  if(!original&&cy&&rule){const [excluded]=await q(c,'SELECT * FROM QuyDinhLoaiTru WHERE maQuyDinh=? AND loaiDon=?',[rule.maQuyDinh,o.loaiDon]);
   if(!excluded){[tt]=await q(c,'SELECT * FROM ThanhTichChuKy WHERE maThanhVien=? AND maChuKy=? FOR UPDATE',[m.maThanhVien,cy.maChuKy]);
    if(!tt){const key=id('TT');await q(c,'INSERT INTO ThanhTichChuKy VALUES (?,?,?,?,?,0,0,?)',[key,m.maThanhVien,cy.maChuKy,m.maHang,m.maHang,t]);[tt]=await q(c,'SELECT * FROM ThanhTichChuKy WHERE maThanhTich=?',[key]);}
    await q(c,"INSERT INTO GiaoDichTichLuy VALUES (?,?,?,?,?,'CONG',1,?,?)",[id('TL'),tt.maThanhTich,o.maDonHang,rule.maQuyDinh,'CONG-'+o.maDonHang,o.giaTriDuocTinh,t]);tt.tongSoDon++;tt.tongChiTieu=Number(tt.tongChiTieu)+Number(o.giaTriDuocTinh);result.push('Đã ghi nhận tích lũy');
   }else result.push('Đơn thuộc loại trừ');
  }
  if(!refund&&x?.trangThai==='HOAT_DONG'){
   const [policy]=await q(c,'SELECT * FROM QuyDinhHoanXu WHERE maHang=? AND ngayBatDau<=? AND (ngayKetThuc IS NULL OR ngayKetThuc>?) AND giaTriDonToiThieu<=? ORDER BY ngayBatDau DESC LIMIT 1',[m.maHang,when,when,o.giaTriDuocTinh]);
   if(policy&&o.loaiDon==='HANG_HOA'){const amount=Math.min(policy.hanMucToiDa,Math.floor(o.giaTriDuocTinh*policy.tyLeHoan/100));await q(c,"INSERT INTO GiaoDichHoanXu VALUES (?,?,?,?,?,'CONG_HOAN_TAT',?,'THANH_CONG',?,NULL)",[id('HX'),x.maTaiKhoanXu,o.maDonHang,policy.maQuyDinh,amount,t,'Hoàn Xu tự động']);await q(c,'UPDATE TaiKhoanXu SET soDuXuHienTai=soDuXuHienTai+?,ngayCapNhatCuoi=? WHERE maTaiKhoanXu=?',[amount,t,x.maTaiKhoanXu]);result.push('Hoàn '+amount+' Xu')}
  }
 }else{
  if(original){const [sum]=await q(c,'SELECT SUM(soDonThayDoi) AS orders,SUM(chiTieuThayDoi) AS spend FROM GiaoDichTichLuy WHERE maDonHang=?',[o.maDonHang]);if(sum.orders>0||sum.spend>0){
   [tt]=await q(c,'SELECT * FROM ThanhTichChuKy WHERE maThanhTich=? FOR UPDATE',[original.maThanhTich]);rule={maQuyDinh:original.maQuyDinh};
   need(tt.tongSoDon>=sum.orders&&tt.tongChiTieu>=sum.spend,'Thành tích không đủ để thu hồi, cần tra soát');
   await q(c,"INSERT INTO GiaoDichTichLuy VALUES (?,?,?,?,?,'DIEU_CHINH',?,?,?)",[id('TL'),tt.maThanhTich,o.maDonHang,rule.maQuyDinh,'THUHOI-'+o.maDonHang,-sum.orders,-sum.spend,t]);tt.tongSoDon-=sum.orders;tt.tongChiTieu-=sum.spend;result.push('Đã thu hồi tích lũy');
  }}
  const [taken]=await q(c,'SELECT * FROM ThuHoiXu WHERE maDonHang=?',[o.maDonHang]);
  if(!taken){const [sum]=await q(c,"SELECT COALESCE(SUM(soXuHoan),0) AS amount FROM GiaoDichHoanXu WHERE maDonHang=? AND trangThaiGiaoDich='THANH_CONG'",[o.maDonHang]);if(sum.amount>0){need(x&&x.trangThai==='HOAT_DONG'&&x.soDuXuHienTai>=sum.amount,'Không đủ Xu thu hồi; cần tra soát trước khi xử lý');await q(c,'INSERT INTO ThuHoiXu VALUES (?,?,?,?)',[o.maDonHang,x.maTaiKhoanXu,sum.amount,t]);await q(c,'UPDATE TaiKhoanXu SET soDuXuHienTai=soDuXuHienTai-?,ngayCapNhatCuoi=? WHERE maTaiKhoanXu=?',[sum.amount,t,x.maTaiKhoanXu]);result.push('Thu hồi '+sum.amount+' Xu')}}
 }
 if(tt&&rule){
  const [rank]=await q(c,'SELECT n.maHang FROM NguongXetHang n JOIN HangThanhVien h ON h.maHang=n.maHang WHERE n.maQuyDinh=? AND n.nguongSoDon<=? AND n.nguongChiTieu<=? AND h.trangThai=\'HOAT_DONG\' ORDER BY h.thuTuHang DESC LIMIT 1',[rule.maQuyDinh,tt.tongSoDon,tt.tongChiTieu]);const target=rank?.maHang||tt.hangKhoiDiem;
  if(target!==tt.maHangHienTai){await q(c,'INSERT INTO LichSuXetHang VALUES (?,?,?,?,?,?,?)',[id('LS'),tt.maThanhTich,rule.maQuyDinh,tt.maHangHienTai,target,t,'Xét hạng từ biến động đơn hàng']);const [cy]=await q(c,'SELECT * FROM ChuKyTichLuy WHERE maChuKy=?',[tt.maChuKy]);if(cy.ngayBatDau<=t.slice(0,10)&&cy.ngayKetThuc>=t.slice(0,10))await q(c,'UPDATE ThanhVien SET maHang=? WHERE maThanhVien=?',[target,m.maThanhVien]);}
  await q(c,'UPDATE ThanhTichChuKy SET tongSoDon=?,tongChiTieu=?,maHangHienTai=?,ngayCapNhat=? WHERE maThanhTich=?',[tt.tongSoDon,tt.tongChiTieu,target,t,tt.maThanhTich]);
 }
 await audit(c,a,'XU_LY_DON_HANG',o.maDonHang,result);return {message:result.join(' • ')||'Không có biến động mới hoặc không đủ điều kiện'}
})}
export async function createDispute(a,b){return tx(async c=>{
 const type=str(b.type,20);need(['HOAN_XU','TICH_LUY','VOUCHER'].includes(type),'Loại nghiệp vụ không hợp lệ');const order=b.order||null,source=b.source||null;
 if(order){const [o]=await q(c,'SELECT * FROM DonHang WHERE maDonHang=? AND maThanhVien=?',[order,a.maThanhVien]);need(o,'Đơn không thuộc tài khoản');if(type==='HOAN_XU')need(o.trangThai==='HOAN_TAT'&&o.thoiDiemHoanTat&&Date.parse(now().replace(' ','T')+'+07:00')-Date.parse(o.thoiDiemHoanTat.replace(' ','T')+'+07:00')<=14*86400000,'Tra soát hoàn Xu trong vòng 14 ngày sau hoàn tất');}
 if(type==='HOAN_XU')need(order,'Cần mã đơn hàng');if(type==='VOUCHER'){need(source,'Cần mã giao dịch đổi voucher');const [v]=await q(c,'SELECT * FROM GiaoDichDoiVoucher WHERE maGiaoDichDoi=? AND maThanhVien=?',[source,a.maThanhVien]);need(v,'Giao dịch không thuộc tài khoản')}
 await q(c,'INSERT INTO YeuCauTraSoat VALUES (?,?,?,?,?,?,?,?,?,\'CHO_XU_LY\',NULL,NULL,NULL)',[id('TS'),a.maThanhVien,order,type,source,str(b.reason,255),null,type==='HOAN_XU'?int(b.amount):null,now()]);return {message:'Đã gửi yêu cầu'}
})}
export async function decideDispute(a,b){return tx(async c=>{
 const [r]=await q(c,'SELECT * FROM YeuCauTraSoat WHERE maTraSoat=? FOR UPDATE',[b.code]);need(r&&r.trangThaiXuLy==='CHO_XU_LY','Yêu cầu đã xử lý');need(['DA_CHAP_THUAN','TU_CHOI'].includes(b.status),'Quyết định không hợp lệ');const note=str(b.note,255),t=now();
 if(b.status==='DA_CHAP_THUAN'&&r.loaiNghiepVu==='HOAN_XU'){
 const amount=int(b.amount,1,r.soXuYeuCau);const [o]=await q(c,'SELECT * FROM DonHang WHERE maDonHang=? AND maThanhVien=? FOR UPDATE',[r.maDonHang,r.maThanhVien]);need(o?.trangThai==='HOAN_TAT','Đơn không đủ điều kiện cộng bù');const [x]=await q(c,'SELECT * FROM TaiKhoanXu WHERE maThanhVien=? FOR UPDATE',[r.maThanhVien]);need(x?.trangThai==='HOAT_DONG','Ví Xu không hoạt động');
 await q(c,"INSERT INTO GiaoDichHoanXu VALUES (?,?,?,NULL,?,'CONG_BU_TRA_SOAT',?,'THANH_CONG',?,?)",[id('HX'),x.maTaiKhoanXu,o.maDonHang,amount,t,note,r.maTraSoat]);await q(c,'UPDATE TaiKhoanXu SET soDuXuHienTai=soDuXuHienTai+?,ngayCapNhatCuoi=? WHERE maTaiKhoanXu=?',[amount,t,x.maTaiKhoanXu]);
 }
 await q(c,'UPDATE YeuCauTraSoat SET trangThaiXuLy=?,ngayXuLy=?,ghiChuXuLy=?,maQuanTriVien=? WHERE maTraSoat=?',[b.status,t,note,a.maQuanTriVien,r.maTraSoat]);await audit(c,a,'XU_LY_TRA_SOAT',r.maTraSoat,b.status);return {};
})}
