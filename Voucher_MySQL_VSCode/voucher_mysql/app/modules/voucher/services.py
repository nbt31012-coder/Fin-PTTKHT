"""Nghiệp vụ voucher dùng dữ liệu chung, giao dịch nguyên tử."""
from . import repositories as r
from .validators import effective, owned_status, result, check, errors, member, get_voucher

def conditions(s,v,m=None):
    m=m or member(s)
    if not v:return [check(False,"Voucher không tồn tại")]
    c=[check(m["active"],"Tài khoản thành viên hợp lệ"),check(effective(v),"Voucher và chương trình có hiệu lực")]
    if v["method"]=="THEO_HANG":
        rank={"Bạc":2,"Vàng":3,"Kim Cương":4}.get(v["rank"],99)
        c += [check((m["rankOrder"]>=rank if v["rankMin"] else m["rankOrder"]==rank),"Đáp ứng hạng yêu cầu"),check(not any(o["member"]==m["id"] and o["voucher"]==v["id"] and o["period"]==s["period"] for o in s["owned"]),"Chưa cấp trong kỳ "+s["period"]),check(v["allocationAvailable"] is None or v["allocationAvailable"]>0,"Còn hạn mức chương trình nếu được phân bổ")]
    else:
        c += [check(m["walletActive"],"Ví Xu hoạt động"),check(v["cost"]>0,"Mức Xu hợp lệ"),check(m["balance"]>=v["cost"],"Đủ Xu khả dụng"),check(v["stock"] is None or v["stock"]>0,"Còn số lượng quy đổi")]
    return c

def grant(s):
    m=member(s);n=0
    for v in s["vouchers"]:
        if v["method"]=="THEO_HANG" and not errors(conditions(s,v,m)):
            r.issue(s,v,m,"THEO_HANG",s["period"]);n+=1
    return result(True,f"Đã tự động cấp {n} voucher theo hạng hiện tại, không trừ Xu." if n else "Không có quyền lợi mới đủ điều kiện trong kỳ.")

def exchange(s,a):
    m=member(s);v=get_voucher(s,a.get("id"));tx=a.get("tx")
    if not isinstance(tx,str) or not tx or len(tx)>40:return result(False,"Mã giao dịch không hợp lệ.")
    prior=next((x for x in s["exchanges"] if x["id"]==tx),None)
    if prior:return result(prior["member"]==m["id"] and prior["voucher"]==a.get("id") and prior["status"]=="HOAN_THANH","Mã giao dịch đã tồn tại; không trừ Xu lần nữa.")
    if not v or v["method"]!="DOI_XU":return result(False,"Voucher không đổi bằng Xu.")
    err=errors(conditions(s,v,m))
    if err:return result(False,err)
    # Trừ đúng ví gắn với thành viên; điều kiện SQL chống số dư âm.
    rr=r.run("UPDATE TaiKhoanXu SET soDuXuHienTai=soDuXuHienTai-:cost,ngayCapNhatCuoi=:ts WHERE maTaiKhoanXu=:wid AND trangThai='HOAT_DONG' AND soDuXuHienTai>=:cost",cost=v["cost"],ts=r.now(),wid=m["walletId"])
    if rr.rowcount!=1:raise ValueError("Ví Xu không đủ điều kiện.")
    rr=r.run("UPDATE Voucher SET soLuongConLai=soLuongConLai-1 WHERE maVoucher=:vid AND soLuongConLai>0",vid=v["id"])
    # NULL là không giới hạn; nếu tồn kho hữu hạn, bắt buộc cập nhật được.
    raw=r.one("SELECT soLuongConLai FROM Voucher WHERE maVoucher=:vid",vid=v["id"])
    if raw["soLuongConLai"] is not None and rr.rowcount!=1:raise ValueError("Voucher hết số lượng.")
    oid=r.issue(s,v,m,"DOI_XU")
    r.run("""INSERT INTO GiaoDichDoiVoucher (maGiaoDichDoi,maThanhVien,maVoucher,maTaiKhoanXu,maVoucherThanhVien,soXuQuyDoi,thoiGianDoi,trangThaiGiaoDich,ketQuaTruXu)
      VALUES (:tx,:mid,:vid,:wid,:oid,:cost,:ts,'HOAN_THANH','THANH_CONG')""",tx=tx,mid=m["id"],vid=v["id"],wid=m["walletId"],oid=oid,cost=v["cost"],ts=r.now())
    return result(True,"Đổi thành công; đã cập nhật Ví Xu, tồn kho, phân bổ và kho voucher trong MySQL.")

def order_check(s,oid,order):
    o=next((o for o in s["owned"] if o["id"]==oid),None)
    v=get_voucher(s,o["voucher"]) if o else None
    m=member(s)
    d=next((x for x in s["dbOrders"] if x["id"]==order.get("id")),None)
    amount=d["amount"] if d else 0
    shipping=order.get("shipping",0)
    c=[check(m["active"],"Tài khoản thành viên hợp lệ"),check(o and o["member"]==m["id"],"Voucher thuộc thành viên"),check(v and owned_status(o,v)=="Khả dụng" and effective(v),"Voucher chưa dùng, còn hiệu lực"),check(d and d["status"] in ("CHO_XAC_NHAN","CHO_GIAO","DANG_GIAO"),"Đơn hàng đang mở thuộc thành viên trong MySQL"),check(d and d["kind"]=="HANG_HOA","Đơn hàng hàng hóa"),check(v and d and amount>=v["minimum"],"Đạt giá trị đơn tối thiểu"),check(d and not any(x["id"]==d["id"] for x in s["orders"]),"Đơn chưa áp dụng voucher"),check(type(shipping) is int and shipping>=0,"Phí vận chuyển mô phỏng hợp lệ")]
    if errors(c):return {"ok":False,"checks":c,"discount":0,"amount":amount}
    discount=0 if v["kind"]=="Hoàn Xu" else min(v["value"],shipping) if v["kind"]=="Vận chuyển" else min(amount,amount*v["value"]//100) if v["unit"]=="percent" else min(amount,v["value"])
    return {"ok":True,"checks":c,"discount":discount,"amount":amount}

def use(s,a):
    order=a.get("order")
    if not isinstance(order,dict) or a.get("outcome") not in ("success","fail","pending"):return result(False,"Dữ liệu không hợp lệ")
    c=order_check(s,a.get("id"),order)
    if not c["ok"]:return result(False,errors(c["checks"]))
    if a["outcome"]!="success":return result(False,"Đơn hàng chưa được xác nhận thành công; voucher chưa sử dụng.")
    rr=r.run("UPDATE VoucherThanhVien SET trangThaiSuDung='DA_SU_DUNG',ngaySuDung=:ts,maDonHang=:dh WHERE maVoucherThanhVien=:oid AND maThanhVien=:mid AND trangThaiSuDung='CHUA_SU_DUNG'",ts=r.now(),dh=order["id"],oid=a["id"],mid=s["active"])
    if rr.rowcount!=1:raise ValueError("Voucher đã được sử dụng.")
    return result(True,"Đã lưu xác nhận mô phỏng sử dụng voucher vào MySQL. Không sửa trạng thái hoặc giá trị đơn hàng.")
