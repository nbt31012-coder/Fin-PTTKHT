from datetime import datetime, timezone
from uuid import uuid4

RANKS=["Thường","Bạc","Vàng","Kim Cương"]
def now():
    return datetime.now(timezone.utc).isoformat().replace("+00:00","Z")
def as_date(s):
    return datetime.fromisoformat(s.replace("Z","+00:00"))
def uid(prefix):
    return prefix+str(uuid4())
def member(s):
    return next(m for m in s["members"] if m["id"]==s["active"])
def get_voucher(s,vid):
    return next((v for v in s["vouchers"] if v["id"]==vid),None)
def effective(v):
    return v["state"]=="DANG_HOAT_DONG" and as_date(v["start"])<=as_date(now())<=as_date(v["end"])
def owned_status(o,v):
    if o["status"]=="DA_SU_DUNG": return "Đã sử dụng"
    if o["status"]=="HET_HAN" or as_date(v["end"])<as_date(now()): return "Hết hạn"
    if as_date(v["start"])>as_date(now()): return "Chưa có hiệu lực"
    return "Khả dụng"
def check(ok,label): return {"ok":bool(ok),"label":label}
def checks(s,v,m=None):
    if not v: return [check(False,"Voucher không tồn tại")]
    m=m or member(s)
    c=[check(m["active"],"Tài khoản thành viên hợp lệ"),check(effective(v),"Voucher và chương trình đang có hiệu lực")]
    if v["method"]=="THEO_HANG":
        c += [check(m["rank"]!="Thường" and RANKS.index(m["rank"])>=RANKS.index(v["rank"]),"Hạng yêu cầu: "+v["rank"]+" trở lên"),check(not any(o["member"]==m["id"] and o["voucher"]==v["id"] and o["method"]=="THEO_HANG" and o["period"]==s["period"] for o in s["owned"]),"Chưa được cấp trong kỳ "+s["period"])]
    else:
        c += [check(type(v["cost"]) is int and v["cost"]>0,"Mức quy đổi hợp lệ"),check(m["balance"]>=v["cost"],f'Cần đủ {v["cost"]} Xu khả dụng'),check(v["stock"] is None or v["stock"]>0,"Voucher còn lượt đổi"),check(sum(x["member"]==m["id"] and x["voucher"]==v["id"] and x["status"] in ("HOAN_THANH","CHO_DOI_SOAT","CHO_XU_LY") for x in s["exchanges"])<v["limit"],f'Chưa vượt giới hạn {v["limit"]} lượt/thành viên')]
    return c
def errors(c): return "; ".join(x["label"] for x in c if not x["ok"])
def result(ok,message): return {"ok":ok,"message":message}
