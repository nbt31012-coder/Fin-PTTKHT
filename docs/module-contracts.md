# Quy ước tích hợp (đề xuất)
- wallet là nơi duy nhất thay đổi số dư Xu; ghi lịch sử giao dịch và mã duy nhất.
- voucher gọi wallet service; trừ Xu và cấp voucher trong cùng transaction.
- cashback gọi wallet service; chống hoàn trùng.
- loyalty nhận đơn hợp lệ từ integration.
- admin gọi service của các module, không sửa trực tiếp repository module khác.
- Chốt entity, kiểu ID, chữ ký service, ERD trước khi viết logic.
- TODO: xác thực, phân quyền, khóa đồng thời, rollback, kiểm thử.
