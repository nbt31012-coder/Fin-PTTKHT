"""Adapter đọc/ghi đúng schema HTTT_QL_Uu_Dai_350(2).sql, không tạo lại bảng."""
from datetime import datetime, timezone, timedelta
from decimal import Decimal
from sqlalchemy import text
from flask import session
from app.extensions import db
from uuid import uuid4

VN=timezone(timedelta(hours=7))
def now():return datetime.now(VN).replace(tzinfo=None)
def iso(dt):
    if dt is None:return None
    if isinstance(dt,str):dt=datetime.fromisoformat(dt)
    return dt.replace(tzinfo=VN).isoformat()
def uid(prefix):return prefix+uuid4().hex
def run(sql,**params):return db.session.execute(text(sql),params)
def rows(sql,**params):return [dict(r) for r in run(sql,**params).mappings().all()]
def one(sql,**params):
    arr=rows(sql,**params);return arr[0] if arr else None
def number(x):return int(x) if x is not None and x==int(x) else float(x) if x is not None else None
def lock():
    # Giữ thứ tự khóa nhất quán. Chỉ giữ khóa trong giao dịch POST.
    if db.engine.dialect.name=="mysql":
        for tab,pk in [("ThanhVien","maThanhVien"),("TaiKhoan","maTaiKhoan"),("TaiKhoanXu","maTaiKhoanXu"),("Voucher","maVoucher"),("ChuongTrinhKhuyenMai","maChuongTrinh"),("DonHang","maDonHang"),("VoucherThanhVien","maVoucherThanhVien"),("GiaoDichDoiVoucher","maGiaoDichDoi")]:
            run(f"SELECT {pk} FROM {tab} ORDER BY {pk} FOR UPDATE").all()
def state():
    m=rows("""SELECT tv.maThanhVien id,tv.hoTen name,h.tenHang rankName,h.thuTuHang rankOrder,
      t.trangThai accountStatus,tx.maTaiKhoanXu walletId,tx.soDuXuHienTai balance,tx.trangThai walletStatus
      FROM ThanhVien tv JOIN TaiKhoan t ON t.maTaiKhoan=tv.maTaiKhoan JOIN HangThanhVien h ON h.maHang=tv.maHang
      LEFT JOIN TaiKhoanXu tx ON tx.maThanhVien=tv.maThanhVien ORDER BY tv.maThanhVien""")
    if not m:raise ValueError("Không có thành viên trong MySQL.")
    for x in m:
        x["rank"]="Thường" if x["rankOrder"]==1 else x["rankName"]
        x["active"]=x["accountStatus"]=="HOAT_DONG"
        x["walletActive"]=x["walletStatus"]=="HOAT_DONG" and x["walletId"] is not None
        x["balance"]=number(x["balance"]) or 0
    active=session.get("member")
    if active not in {x["id"] for x in m}:active=m[0]["id"];session["member"]=active
    vs=rows("SELECT * FROM Voucher ORDER BY maVoucher")
    programs=rows("SELECT * FROM ChuongTrinhKhuyenMai WHERE loaiUuDai='VOUCHER' AND maVoucher IS NOT NULL ORDER BY maChuongTrinh")
    vouchers=[]
    for v in vs:
        pts=[p for p in programs if p["maVoucher"]==v["maVoucher"]]
        # Ưu tiên chương trình đang hiệu lực, rồi theo mã; schema mẫu có tối đa một CT/voucher.
        def active_program(p):return p["trangThai"]=="DANG_HOAT_DONG" and datetime.fromisoformat(str(p["ngayBatDau"]))<=now()<=datetime.fromisoformat(str(p["ngayKetThuc"]))
        p=next((p for p in pts if active_program(p)),pts[0] if pts else None)
        start=datetime.fromisoformat(str(v["ngayBatDau"]));end=datetime.fromisoformat(str(v["ngayKetThuc"]))
        if p:start=max(start,datetime.fromisoformat(str(p["ngayBatDau"])));end=min(end,datetime.fromisoformat(str(p["ngayKetThuc"])))
        raw=v["dieuKienApDung"] or "";rank=next((r for r in ("Kim Cương","Vàng","Bạc") if r.casefold() in raw.casefold()),None)
        method="THEO_HANG" if v["xuCanDoi"] is None else "DOI_XU"
        # Không tự đặt hạn mức lượt/TV, trần giảm hoặc ngành hàng khi schema không có.
        kind={"HOAN_XU":"Hoàn Xu","MIEN_PHI_VAN_CHUYEN":"Vận chuyển"}.get(v["loaiVoucher"],"Giảm giá")
        stock=v["soLuongConLai"]
        if method=="DOI_XU" and p:
            remaining=p["soLuongPhanBo"]-p["soLuongDaCap"]
            stock=remaining if stock is None else min(stock,remaining)
        state_value=p["trangThai"] if p else ("DANG_HOAT_DONG" if method=="THEO_HANG" and rank else "CHUA_KICH_HOAT")
        if p and method=="DOI_XU" and p["trangThaiPhanBo"]=="NGUNG_PHAN_BO":state_value="TAM_DUNG"
        vouchers.append(dict(id=v["maVoucher"],name=v["tenVoucher"],kind=kind,value=v["giaTriGiam"],unit="percent" if v["loaiVoucher"] in ("HOAN_XU","GIAM_PHAN_TRAM") else "money",cap=None,cost=v["xuCanDoi"] or 0,minimum=v["donHangToiThieu"],stock=stock,limit=None,method=method,rank=rank,rankMin="trở lên" in raw.casefold(),category="Tất cả",start=iso(start),end=iso(end),program=p["tenChuongTrinh"] if p else "Quyền lợi theo hạng" if method=="THEO_HANG" else "Chưa liên kết chương trình",programId=p["maChuongTrinh"] if p else None,state=state_value,condition=raw,allocationAvailable=(p["soLuongPhanBo"]-p["soLuongDaCap"]) if p else None))
    owned=rows("""SELECT maVoucherThanhVien id,maThanhVien `member`,maVoucher voucher,hinhThucNhan method,trangThaiSuDung status,ngayNhan received,kyQuyenLoi period,maDonHang `order`,ngaySuDung used,maChuongTrinh program FROM VoucherThanhVien ORDER BY ngayNhan,maVoucherThanhVien""")
    for o in owned:o["received"]=iso(o["received"]);o["used"]=iso(o["used"])
    exchanges=rows("""SELECT maGiaoDichDoi id,maThanhVien `member`,maVoucher voucher,maVoucherThanhVien owned,soXuQuyDoi cost,thoiGianDoi `time`,trangThaiGiaoDich status,ketQuaTruXu debit FROM GiaoDichDoiVoucher ORDER BY thoiGianDoi,maGiaoDichDoi""")
    for x in exchanges:x["time"]=iso(x["time"])
    # Đơn mua đang mở của thành viên: lấy giá trị từ MySQL, không cho tự bịa mã/giá trị.
    orderRows=rows("SELECT maDonHang id,maThanhVien `member`,loaiDon kind,trangThai status,giaTriDuocTinh amount FROM DonHang WHERE maThanhVien=:mid ORDER BY maDonHang",mid=active)
    for o in orderRows:o["amount"]=number(o["amount"])
    orders=[{"id":o["order"]} for o in owned if o["order"]]
    return dict(members=m,active=active,vouchers=vouchers,owned=owned,exchanges=exchanges,orders=orders,dbOrders=orderRows,period=now().strftime("%Y-%m"),mode="success",mysql=True)

def issue(s,v,m,method,period=None):
    oid=uid("VT-")
    run("""INSERT INTO VoucherThanhVien (maVoucherThanhVien,maVoucher,maThanhVien,ngayNhan,hinhThucNhan,trangThaiSuDung,kyQuyenLoi,maChuongTrinh) VALUES (:oid,:v,:mid,:ts,:method,'CHUA_SU_DUNG',:period,:ct)""",oid=oid,v=v["id"],mid=m["id"],ts=now(),method=method,period=period,ct=v["programId"])
    if v["programId"]:
        # CT có số lượng phân bổ hữu hạn theo CHECK của database chung.
        r=run("""UPDATE ChuongTrinhKhuyenMai SET trangThaiPhanBo=CASE WHEN soLuongDaCap+1>=soLuongPhanBo THEN 'HET_SUAT' ELSE 'DANG_PHAN_BO' END,soLuongDaCap=soLuongDaCap+1 WHERE maChuongTrinh=:ct AND soLuongDaCap<soLuongPhanBo""",ct=v["programId"])
        if r.rowcount!=1:raise ValueError("Chương trình hết hạn mức phân bổ.")
    return oid
