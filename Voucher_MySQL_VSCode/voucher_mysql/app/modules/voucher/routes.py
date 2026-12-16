from flask import Blueprint,jsonify,request,session,current_app
from app.extensions import db
from . import repositories as repo, services as svc
from .validators import result,get_voucher,member
bp=Blueprint("voucher_mysql",__name__,url_prefix="/api")

@bp.errorhandler(Exception)
def error_handler(e):
    db.session.rollback()
    current_app.logger.error("MySQL voucher: %s",type(e).__name__)
    return jsonify(error="Không thể kết nối hoặc xử lý MySQL. Kiểm tra DB_HOST, DB_NAME, DB_USER, DB_PASSWORD và cấu trúc 22 bảng."),503
@bp.get("/state")
def state():return jsonify(repo.state())
@bp.get("/vouchers")
def catalog():return jsonify(repo.state()["vouchers"])
@bp.get("/vouchers/<vid>")
def detail(vid):
    s=repo.state();v=get_voucher(s,vid)
    return jsonify(voucher=v,conditions=svc.conditions(s,v)) if v else (jsonify(error="Không tìm thấy voucher"),404)
@bp.get("/wallet")
def wallet():
    s=repo.state()
    if not member(s)["active"]:return jsonify(error="Tài khoản bị khóa"),403
    return jsonify([o for o in s["owned"] if o["member"]==s["active"]])
@bp.get("/history")
def history():
    s=repo.state()
    if not member(s)["active"]:return jsonify(error="Tài khoản bị khóa"),403
    return jsonify(owned=[o for o in s["owned"] if o["member"]==s["active"]],exchanges=[x for x in s["exchanges"] if x["member"]==s["active"]])
@bp.post("/check-order")
def check_order():
    a=request.get_json(silent=True) or {};o=a.get("order")
    if not isinstance(o,dict):return jsonify(error="Dữ liệu không hợp lệ"),400
    return jsonify(svc.order_check(repo.state(),a.get("id"),o))
@bp.post("/action")
def action():
    a=request.get_json(silent=True) or {};t=a.get("type")
    try:
        # Chỉ lock khi có ghi, không reset hay thay đổi phân hệ thành viên.
        if t in ("grant","exchange","use"):repo.lock()
        s=repo.state()
        if t=="select":
            if a.get("id") not in {m["id"] for m in s["members"]}:res=result(False,"Không tìm thấy tài khoản")
            else:session["member"]=a["id"];res=result(True,"Đã chuyển tài khoản mô phỏng.")
        elif t=="grant":res=svc.grant(s)
        elif t=="exchange":res=svc.exchange(s,a)
        elif t=="use":res=svc.use(s,a)
        else:res=result(False,"Thao tác mô phỏng này bị tắt để bảo vệ CSDL chung.")
        db.session.commit()
        return jsonify(state=repo.state(),result=res)
    except Exception as e:
        db.session.rollback()
        current_app.logger.error("Giao dịch rollback: %s",type(e).__name__)
        return jsonify(error="Không thể hoàn thành giao dịch. Đã rollback; kiểm tra MySQL và điều kiện dữ liệu."),409
