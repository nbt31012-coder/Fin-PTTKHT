CREATE TABLE IF NOT EXISTS QuyTacPhanBo (
 maChuongTrinh VARCHAR(40) PRIMARY KEY,
 hangToiThieu INT NOT NULL DEFAULT 1,
 soDonToiThieu INT NOT NULL DEFAULT 0,
 chiTieuToiThieu DECIMAL(18,2) NOT NULL DEFAULT 0,
 xuToiThieu DECIMAL(18,2) NOT NULL DEFAULT 0,
 kyCap VARCHAR(20) NOT NULL DEFAULT 'CHUONG_TRINH',
 tuDong BOOLEAN NOT NULL DEFAULT TRUE,
 FOREIGN KEY (maChuongTrinh) REFERENCES ChuongTrinhKhuyenMai(maChuongTrinh)
);
CREATE TABLE IF NOT EXISTS NhatKyHeThong (
 maNhatKy VARCHAR(40) PRIMARY KEY, maTaiKhoan VARCHAR(40), hanhDong VARCHAR(100) NOT NULL,
 doiTuong VARCHAR(100), chiTiet TEXT, thoiDiem DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP
);
CREATE TABLE IF NOT EXISTS ThuHoiXu (
 maDonHang VARCHAR(40) PRIMARY KEY, maTaiKhoanXu VARCHAR(40) NOT NULL,
 soXu INT NOT NULL, thoiDiem DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
 FOREIGN KEY (maDonHang) REFERENCES DonHang(maDonHang),
 FOREIGN KEY (maTaiKhoanXu) REFERENCES TaiKhoanXu(maTaiKhoanXu)
);
-- Quy tắc cho CT01 có sẵn trong bộ dữ liệu gốc: Bạc trở lên, mỗi tháng.
INSERT IGNORE INTO QuyTacPhanBo (maChuongTrinh,hangToiThieu,soDonToiThieu,chiTieuToiThieu,xuToiThieu,kyCap,tuDong)
SELECT p.maChuongTrinh,2,0,0,0,'THANG',1 FROM ChuongTrinhKhuyenMai p
WHERE p.maChuongTrinh='CT01' AND p.maVoucher='VC01';
