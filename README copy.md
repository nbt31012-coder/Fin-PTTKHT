# Shopee Rewards System — PTIT
Khung dự án học tập, không liên kết Shopee thật.
## Chạy thử
Cài JDK 17+, Maven 3.9+, Git, VS Code và Java Extension Pack.
```bash
mvn spring-boot:run
```
Mở http://localhost:8080. Profile mặc định H2 in-memory chỉ để khởi động khung; chưa có dữ liệu nghiệp vụ.
## MySQL
Sau khi hoàn thiện ERD và schema.sql, tạo database, thiết lập DB_URL, DB_USER, DB_PASSWORD trong môi trường và chạy `mvn spring-boot:run -Dspring-boot.run.profiles=mysql`. Không commit mật khẩu.
## Phân hệ
- `auth`: Xác thực và phân quyền
- `member`: Thành viên
- `wallet`: Số dư và giao dịch Xu
- `loyalty`: Tích điểm và xét hạng
- `cashback`: Hoàn Xu
- `voucher`: Đổi voucher
- `promotion`: Khuyến mại
- `admin`: Quản trị, thống kê và tra soát
- `integration`: Mô phỏng đơn hàng và thanh toán
## Git
main: bản ổn định; develop: tích hợp; feature/*: từng thành viên.
## Trạng thái
Chỉ có cấu trúc package, trang điều hướng và trang placeholder, cấu hình Maven, H2/MySQL, CI và test khởi động. Chưa có entity nghiệp vụ, xác thực, phân quyền, logic giao dịch hoặc schema hoàn chỉnh. Chưa chạy build trong môi trường tạo file. Không triển khai công khai khi chưa có bảo mật.
