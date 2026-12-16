# Voucher — MySQL dùng chung HTTT QLy

## Cài đặt trên máy Windows

1. Mở thư mục voucher_mysql bằng VS Code. Bật MySQL Server (Local instance MySQL80). File SQL đã chạy thành công thì KHÔNG chạy lại.
2. Trong Workbench mở SQL tab và chạy: `SELECT DATABASE(); SHOW DATABASES;`
   File SQL đi kèm khai báo `USE httt_ql_uu_dai_demo;`.
3. Sao chép `.env.example` thành `.env`:
   ```powershell
   Copy-Item .env.example .env
   ```
   Mở .env, nhập mật khẩu MySQL tại DB_PASSWORD, tên user (mặc định root), port (mặc định 3306). Không chia sẻ file .env.
4. Trong Terminal:
   ```powershell
   py -m venv .venv
   .\.venv\Scripts\python.exe -m pip install -r requirements.txt
   .\.venv\Scripts\python.exe run.py
   ```
5. Mở http://127.0.0.1:5000. Nếu không kết nối, kiểm tra .env, MySQL Server và tên schema. Không thay đổi cấu trúc DB.

## Ánh xạ

TaiKhoan/ThanhVien/HangThanhVien/TaiKhoanXu → thành viên, hạng, số dư; Voucher/ChuongTrinhKhuyenMai → ưu đãi và hạn mức; VoucherThanhVien/GiaoDichDoiVoucher → kho và lịch sử; DonHang → danh sách đơn hàng đang mở.
Không CREATE/DROP/seed/reset bảng khi chạy. Không dùng SQLite hay localStorage thay cho MySQL. Đổi Xu cập nhật nguyên tử số dư, tồn kho, cấp voucher, chương trình và giao dịch. Khóa các bảng nghiệp vụ liên quan theo thứ tự hàng, giữ transaction ngắn; phù hợp quy mô demo 350 dòng, chưa tối ưu tải lớn.

## Phạm vi

- UI vẫn theo thiết kế đã thống nhất (cam/ trắng). Đây là demo localhost, chọn tài khoản để kiểm thử chứ không phải xác thực đăng nhập production; không mở ra Internet. Dữ liệu không bị reset.
- Thời hạn dựa trên timestamp hiện tại (GMT+7), không tự gia hạn voucher. Hạng và điều kiện dạng chữ trong SQL được ánh xạ theo dữ liệu mẫu. Không tự đặt trần giảm hay giới hạn lượt/TV khi CSDL không có cột.
- Cấp quyền lợi kích hoạt từ màn hình Tích hợp MySQL, không tự ghi khi mở trang hoặc chuyển tài khoản. Không trừ Xu cho voucher theo hạng; chương trình đã liên kết vẫn phải tôn trọng hạn mức phân bổ của CHECK trong MySQL.
- Với sử dụng voucher, chỉ chọn đơn đang mở thuộc thành viên; xác nhận OMS là mô phỏng, ghi nhận VoucherThanhVien, không đổi giá trị/trạng thái DonHang; phí vận chuyển không có trong schema nên là dữ liệu nhập mô phỏng, hoàn Xu xử lý riêng.
- Tra soát đang chờ do phân hệ quản trị phụ trách; không cung cấp reset/đổi hạng/xác nhận đối soát ở phân hệ khách hàng.
- Không có thông tin mật khẩu hoặc quyền truy cập máy chủ MySQL của bạn trong môi trường ChatGPT. Kiểm thử tích hợp trên dữ liệu SQL mẫu bằng adapter SQLite chỉ để đối chiếu, MySQL thật cần kiểm tra trên máy bạn.

## Kiểm thử không ảnh hưởng dữ liệu chung

`python tests/test_integration.py "đường dẫn tới file SQL gốc"` sẽ dựng fixture SQLite tạm trong thư mục tạm và kiểm tra dữ liệu, đổi Xu, idempotency, rollback, hết suất, cấp theo hạng, chặn reset. Đây không phải CSDL runtime hay kiểm thử hệ quản trị MySQL thực tế.
