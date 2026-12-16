# Ưu Đãi Hub – Hệ thống quản lý tích lũy, hoàn Xu và Voucher

Ứng dụng web tiếng Việt chạy thực tế trên Node.js và MySQL 8, xây dựng từ báo cáo **Nhóm 1 HTTT QLy(4)** và dữ liệu **HTTT_QL_Uu_Dai_350(3).sql**. Giao diện cam–trắng, thương hiệu riêng. Không sử dụng localStorage để giả lập dữ liệu.

## 1. Chạy trên Windows (VS Code + MySQL)

Yêu cầu Node.js 20+ và MySQL Server 8.0.16 trở lên (không chỉ MySQL Workbench). Giải nén ZIP, mở thư mục UuDaiHub trong VS Code. Mở Terminal PowerShell:

```powershell
npm install
Copy-Item .env.example .env
```

Mở `.env`, điền mật khẩu MySQL của bạn (DB_PASSWORD), máy chủ, cổng và tài khoản nếu khác mặc định. Không đưa .env lên GitHub. Nếu chưa có cơ sở dữ liệu, chạy:

```powershell
npm run setup -- --import --demo-passwords
```

Lệnh này nhập file SQL gốc 22 bảng, sau đó thêm các bảng nghiệp vụ mở rộng và đặt mật khẩu thử nghiệm. Chỉ chạy --import khi schema chưa có bảng (SQL không xóa database cũ).

**Nếu đã nhập file SQL gốc bằng MySQL Workbench**, thay bằng lệnh sau (giữ dữ liệu cũ, chỉ bổ sung bảng và thay mật khẩu các tài khoản demo):
```powershell
npm run setup -- --demo-passwords
```

Nếu cần giữ nguyên mật khẩu cũ thì bỏ cờ --demo-passwords. Mật khẩu demo mặc định: `Demo@123456`, có thể đặt DEMO_PASSWORD trong .env trước khi chạy setup. Các tài khoản demo:

| Vai trò | Username | Password sau setup --demo-passwords |
|---|---|---|
| Quản trị | admin01, admin02, admin03 | Demo@123456 |
| Thành viên | tv001 ... tv014 (tv009 bị khóa) | Demo@123456 |

```powershell
npm start
```

Mở **http://localhost:3000**. Giữ Terminal chạy. Nếu báo lỗi ECONNREFUSED 3306, kiểm tra dịch vụ MySQL80 trong Windows Services. Nếu Access denied, kiểm tra tài khoản/mật khẩu .env. Nếu báo thiếu bảng, chạy setup phù hợp như trên. Nếu nhận lỗi cổng 3000 đã dùng, thay PORT trong .env rồi khởi động lại.

## 2. Luồng kiểm thử chính (quản lý chương trình)

1. Đăng nhập admin01 → Chương trình khuyến mại → Tạo chương trình.
2. Chọn Voucher, tên, thời gian, kích hoạt. Chọn loại giảm tiền/phần trăm/freeship/hoàn Xu, giá trị, đơn tối thiểu.
3. Chọn số lượng, cách nhận "Tự động phân bổ", hạng tối thiểu, số đơn/chi tiêu trong chu kỳ, số dư Xu, kỳ cấp. Các điều kiện có cấu trúc được thực thi phía backend; ô điều kiện bổ sung là mô tả, không phải ngôn ngữ lập trình quy tắc.
4. Khi chương trình kích hoạt và có hiệu lực, hệ thống khóa hàng chương trình, tìm tài khoản hoạt động đủ mọi điều kiện, ưu tiên hạng cao rồi ngày tham gia sớm và cấp đến giới hạn. Một bản ghi VoucherThanhVien cho mỗi người/kỳ. Không trừ Xu, không giảm số lượng kho đổi Xu. Bộ xử lý nền kiểm tra mỗi 60 giây khi server chạy; cũng cấp ngay khi tạo/kích hoạt và sau xử lý đơn hàng. Có nút phân bổ ngay trong quản lý.
5. Xem chi tiết chương trình để kiểm tra người nhận và tiến độ. Tạm dừng hoặc kết thúc để ngừng cấp mới; quyền lợi đã cấp giữ nguyên hiệu lực của voucher. Tăng số lượng có thể cấp thêm cho người chưa nhận.
6. Đăng xuất, đăng nhập tài khoản thành viên tương ứng (xem danh sách người nhận). Mở Kho voucher. Đổi Xu từ danh mục và dùng voucher cho đơn tham chiếu đủ điều kiện. Mỗi đơn được áp dụng một voucher.
7. Tạo chương trình loại Đổi bằng Xu để kiểm tra giới hạn. Giao dịch đổi trừ Xu + cấp voucher + ghi lịch sử + cập nhật số lượng trong cùng transaction, chống xử lý lặp bằng mã yêu cầu.

## 3. Phạm vi nghiệp vụ

- TV01–TV07: đăng nhập, đăng xuất, hồ sơ, ví Xu, quyền lợi hạng và khóa/mở khóa.
- V01–V08: danh mục, xem điều kiện/chi tiết, cấp tự động, đổi Xu, kho, dùng voucher, tra cứu lịch sử.
- HT01–HT06: tính hoàn Xu theo chính sách, ghi nhận từ đơn hoàn tất, thu hồi khi trả hàng nếu đủ số dư, tra cứu, cấu hình chính sách, gửi tra soát và cộng bù khi chấp thuận.
- TD01–TD04: thành tích và bút toán, xử lý hoàn tất/hoàn trả, xét hạng theo ngưỡng kép, cấu hình chu kỳ + phiên bản ngưỡng; hạng khởi điểm chu kỳ mới giữ hạng hiện tại.
- CT01–CT02: tạo nháp/kích hoạt/tạm dừng/kết thúc, tạo voucher cùng chương trình, quản lý phân bổ tự động, tăng số lượng và đổi tên/mô tả.
- BC01–BC02: tra cứu giao dịch theo nghiệp vụ, xử lý tra soát, báo cáo theo ngày, tìm kiếm, CSV, nhật ký thao tác.

## 4. Kiến trúc và dữ liệu

```
public/            HTML, CSS, JS giao diện
server.mjs         HTTP, xác thực phiên, phân quyền, API
src/business.mjs   Transaction nghiệp vụ
src/db.mjs         Pool MySQL, truy vấn có tham số
sql/01-database.sql  File SQL nguyên bản 22 bảng / 350 bản ghi
sql/02-extension.sql QuyTacPhanBo, NhatKyHeThong, ThuHoiXu
scripts/setup.mjs   Nhập dữ liệu, migration, đặt mật khẩu demo
test/               Kiểm thử đơn vị
```

Bảng mở rộng tách khỏi mô hình 22 bảng vì dữ liệu gốc không có trường cấu trúc cho tiêu chí cấp tự động, nhật ký hay thu hồi Xu. CT01 có quy tắc Bạc trở lên theo tháng theo seed; các chương trình mới khai báo trực tiếp khi tạo. Chính sách cấp chương trình giới hạn tổng số lượng theo yêu cầu bổ sung; đây là điểm mở rộng so với cấp quyền lợi hạng thông thường trong đặc tả.

## 5. Tích hợp và giới hạn

Dự án dùng bảng DonHang có sẵn làm nguồn tham chiếu; không kết nối Shopee thật, thanh toán thật hoặc hệ thống bên thứ ba. Quản trị có thể chọn "Xử lý nghiệp vụ" để đối chiếu các đơn đã ghi nhận. API POST /api/integration/order dùng header Authorization: Bearer <INTEGRATION_KEY>, body {"order":"DH..."}, xử lý theo trạng thái đang tồn tại trong DonHang; cần adapter nhập/cập nhật đơn từ hệ thống ngoài khi triển khai sản xuất. Voucher dùng được ghi liên kết đơn trong hệ thống này, không thay đổi giá trên sàn bên ngoài. Chương trình loại tích lũy/hoàn Xu lưu vòng đời và mô tả; quy tắc tính được cấu hình ở các phân hệ chuyên trách.

Tra soát hoàn Xu theo thời hạn 14 ngày, quản trị xác nhận số cộng bù; nếu thu hồi Xu nhưng ví không đủ, giao dịch rollback và yêu cầu tra soát. Tra soát tích lũy/voucher ghi nhận kết quả và xử lý nghiệp vụ thông qua màn hình tương ứng; không tự ý thay đổi lịch sử giao dịch. Tài khoản/phiên dùng PBKDF2, cookie HttpOnly, kiểm tra quyền trên server. Phiên lưu trong RAM, hết sau 8 giờ hoặc khởi động lại. Triển khai thật cần HTTPS, cấu hình tài khoản MySQL tối thiểu quyền, sao lưu, giám sát và kiểm thử tích hợp.

Kiểm thử: `npm test`. Đã kiểm tra cú pháp và 3 kiểm thử đơn vị. Chưa kiểm thử giao dịch trên MySQL thực vì môi trường xây dựng không có MySQL Server đang chạy. Cần chạy luồng ở mục 2 sau kết nối máy của bạn. Dữ liệu gốc có mốc ngày 16/12/2026; website dùng ngày thực tế, nên voucher cũ sẽ hết hạn nếu mở sau kỳ hiệu lực.

Kiểm thử giao diện bổ sung: đã thực hiện smoke test DOM với dữ liệu trích từ SQL (đi qua các màn hình của hai vai trò và gửi payload tạo chương trình). Không thay thế kiểm thử trình duyệt thật hoặc kết nối MySQL; fixture không được đưa vào ứng dụng chạy.
