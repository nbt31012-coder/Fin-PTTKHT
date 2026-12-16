-- DỮ LIỆU DEMO HTTT QUẢN LÝ TÍCH ĐIỂM, HOÀN XU VÀ VOUCHER THÀNH VIÊN
-- Thiết kế: báo cáo Nhóm 1 HTTT QLy, mục 4.2.1–4.2.5, chương 5.
-- MySQL 8.0.16+; tiếng Việt UTF-8; 22 bảng, 350 bản ghi.
-- Mốc dữ liệu: 2026-12-16 15:00:00 (giờ VN); dữ liệu hoàn toàn giả lập.
-- Chạy trên schema mới. Không DROP database hoặc bảng đã tồn tại.
CREATE DATABASE IF NOT EXISTS httt_ql_uu_dai_demo CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
USE httt_ql_uu_dai_demo;
SET NAMES utf8mb4;
CREATE TABLE `TaiKhoan` (
  `maTaiKhoan` VARCHAR(40) NOT NULL,
  `tenDangNhap` VARCHAR(100) NOT NULL UNIQUE,
  `matKhauHash` VARCHAR(255) NOT NULL,
  `vaiTro` VARCHAR(30) NOT NULL,
  `trangThai` VARCHAR(20) NOT NULL,
  `ngayTao` DATETIME NOT NULL,
  `lanDangNhapCuoi` DATETIME NULL,
  PRIMARY KEY (maTaiKhoan),
  CONSTRAINT ck_TaiKhoan_1 CHECK (vaiTro IN ('THANH_VIEN','QUAN_TRI_VIEN')),
  CONSTRAINT ck_TaiKhoan_2 CHECK (trangThai IN ('HOAT_DONG','BI_KHOA')),
  CONSTRAINT ck_TaiKhoan_3 CHECK (lanDangNhapCuoi IS NULL OR lanDangNhapCuoi >= ngayTao)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE `HangThanhVien` (
  `maHang` VARCHAR(40) NOT NULL,
  `tenHang` VARCHAR(50) NOT NULL,
  `thuTuHang` INT NOT NULL UNIQUE,
  `moTa` VARCHAR(500) NULL,
  `trangThai` VARCHAR(20) NOT NULL,
  PRIMARY KEY (maHang),
  CONSTRAINT ck_HangThanhVien_1 CHECK (thuTuHang > 0),
  CONSTRAINT ck_HangThanhVien_2 CHECK (trangThai IN ('HOAT_DONG','NGUNG_AP_DUNG'))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE `ThanhVien` (
  `maThanhVien` VARCHAR(40) NOT NULL,
  `maTaiKhoan` VARCHAR(40) NOT NULL UNIQUE,
  `maHang` VARCHAR(40) NOT NULL,
  `hoTen` VARCHAR(100) NOT NULL,
  `email` VARCHAR(100) NULL,
  `soDienThoai` VARCHAR(15) NULL,
  `ngaySinh` DATE NULL,
  `ngayThamGia` DATETIME NOT NULL,
  PRIMARY KEY (maThanhVien),
  CONSTRAINT fk_ThanhVien_maTaiKhoan FOREIGN KEY (maTaiKhoan) REFERENCES TaiKhoan (maTaiKhoan),
  CONSTRAINT fk_ThanhVien_maHang FOREIGN KEY (maHang) REFERENCES HangThanhVien (maHang)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE `QuanTriVien` (
  `maQuanTriVien` VARCHAR(40) NOT NULL,
  `maTaiKhoan` VARCHAR(40) NOT NULL UNIQUE,
  `hoTen` VARCHAR(100) NOT NULL,
  `email` VARCHAR(100) NULL,
  `soDienThoai` VARCHAR(15) NULL,
  PRIMARY KEY (maQuanTriVien),
  CONSTRAINT fk_QuanTriVien_maTaiKhoan FOREIGN KEY (maTaiKhoan) REFERENCES TaiKhoan (maTaiKhoan)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE `TaiKhoanXu` (
  `maTaiKhoanXu` VARCHAR(40) NOT NULL,
  `maThanhVien` VARCHAR(40) NOT NULL UNIQUE,
  `soDuXuHienTai` DECIMAL(18,2) NOT NULL,
  `trangThai` VARCHAR(20) NOT NULL,
  `ngayTao` DATETIME NOT NULL,
  `ngayCapNhatCuoi` DATETIME NOT NULL,
  PRIMARY KEY (maTaiKhoanXu),
  CONSTRAINT fk_TaiKhoanXu_maThanhVien FOREIGN KEY (maThanhVien) REFERENCES ThanhVien (maThanhVien),
  CONSTRAINT ck_TaiKhoanXu_1 CHECK (soDuXuHienTai >= 0),
  CONSTRAINT ck_TaiKhoanXu_2 CHECK (trangThai IN ('HOAT_DONG','BI_KHOA')),
  CONSTRAINT ck_TaiKhoanXu_3 CHECK (ngayCapNhatCuoi >= ngayTao)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE `QuyenLoiThanhVien` (
  `maQuyenLoi` VARCHAR(40) NOT NULL,
  `tenQuyenLoi` VARCHAR(100) NOT NULL,
  `moTa` VARCHAR(1000) NULL,
  `dieuKienApDung` VARCHAR(1000) NULL,
  `ngayBatDau` DATETIME NOT NULL,
  `ngayKetThuc` DATETIME NULL,
  `trangThai` VARCHAR(20) NOT NULL,
  PRIMARY KEY (maQuyenLoi),
  CONSTRAINT ck_QuyenLoiThanhVien_1 CHECK (ngayKetThuc IS NULL OR ngayBatDau < ngayKetThuc),
  CONSTRAINT ck_QuyenLoiThanhVien_2 CHECK (trangThai IN ('DANG_AP_DUNG','NGUNG_AP_DUNG'))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE `HangQuyenLoi` (
  `maHang` VARCHAR(40) NOT NULL,
  `maQuyenLoi` VARCHAR(40) NOT NULL,
  PRIMARY KEY (maHang, maQuyenLoi),
  CONSTRAINT fk_HangQuyenLoi_maHang FOREIGN KEY (maHang) REFERENCES HangThanhVien (maHang),
  CONSTRAINT fk_HangQuyenLoi_maQuyenLoi FOREIGN KEY (maQuyenLoi) REFERENCES QuyenLoiThanhVien (maQuyenLoi)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE `DonHang` (
  `maDonHang` VARCHAR(40) NOT NULL,
  `maThanhVien` VARCHAR(40) NOT NULL,
  `loaiDon` VARCHAR(40) NOT NULL,
  `trangThai` VARCHAR(30) NOT NULL,
  `giaTriDuocTinh` DECIMAL(18,2) NOT NULL,
  `thoiDiemHoanTat` DATETIME NULL,
  PRIMARY KEY (maDonHang),
  CONSTRAINT fk_DonHang_maThanhVien FOREIGN KEY (maThanhVien) REFERENCES ThanhVien (maThanhVien),
  CONSTRAINT ck_DonHang_1 CHECK (giaTriDuocTinh >= 0),
  CONSTRAINT ck_DonHang_2 CHECK (trangThai IN ('HOAN_TAT','TRA_HANG_HOAN_TIEN','DA_HUY','DANG_GIAO','GIAO_THAT_BAI','CHO_XAC_NHAN','CHO_GIAO')),
  CONSTRAINT ck_DonHang_3 CHECK ((trangThai NOT IN ('HOAN_TAT','TRA_HANG_HOAN_TIEN') OR thoiDiemHoanTat IS NOT NULL))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE `ChuKyTichLuy` (
  `maChuKy` VARCHAR(40) NOT NULL,
  `ngayBatDau` DATE NOT NULL,
  `ngayKetThuc` DATE NOT NULL,
  `trangThai` VARCHAR(20) NOT NULL,
  PRIMARY KEY (maChuKy),
  CONSTRAINT ck_ChuKyTichLuy_1 CHECK (ngayBatDau <= ngayKetThuc),
  CONSTRAINT ck_ChuKyTichLuy_2 CHECK (trangThai IN ('CHUA_BAT_DAU','DANG_AP_DUNG','DA_KET_THUC'))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE `QuyDinhTichLuy` (
  `maQuyDinh` VARCHAR(40) NOT NULL,
  `ngayHieuLuc` DATETIME NOT NULL,
  `ngayHetHieuLuc` DATETIME NULL,
  `maQuanTriVien` VARCHAR(40) NULL,
  PRIMARY KEY (maQuyDinh),
  CONSTRAINT fk_QuyDinhTichLuy_maQuanTriVien FOREIGN KEY (maQuanTriVien) REFERENCES QuanTriVien (maQuanTriVien),
  CONSTRAINT ck_QuyDinhTichLuy_1 CHECK (ngayHetHieuLuc IS NULL OR ngayHieuLuc < ngayHetHieuLuc)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE `NguongXetHang` (
  `maQuyDinh` VARCHAR(40) NOT NULL,
  `maHang` VARCHAR(40) NOT NULL,
  `nguongSoDon` INT NOT NULL,
  `nguongChiTieu` DECIMAL(18,2) NOT NULL,
  PRIMARY KEY (maQuyDinh, maHang),
  CONSTRAINT fk_NguongXetHang_maQuyDinh FOREIGN KEY (maQuyDinh) REFERENCES QuyDinhTichLuy (maQuyDinh),
  CONSTRAINT fk_NguongXetHang_maHang FOREIGN KEY (maHang) REFERENCES HangThanhVien (maHang),
  CONSTRAINT ck_NguongXetHang_1 CHECK (nguongSoDon >= 0 AND nguongChiTieu >= 0)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE `QuyDinhLoaiTru` (
  `maQuyDinh` VARCHAR(40) NOT NULL,
  `loaiDon` VARCHAR(40) NOT NULL,
  PRIMARY KEY (maQuyDinh, loaiDon),
  CONSTRAINT fk_QuyDinhLoaiTru_maQuyDinh FOREIGN KEY (maQuyDinh) REFERENCES QuyDinhTichLuy (maQuyDinh)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE `ThanhTichChuKy` (
  `maThanhTich` VARCHAR(40) NOT NULL,
  `maThanhVien` VARCHAR(40) NOT NULL,
  `maChuKy` VARCHAR(40) NOT NULL,
  `maHangHienTai` VARCHAR(40) NOT NULL,
  `hangKhoiDiem` VARCHAR(40) NOT NULL,
  `tongSoDon` INT NOT NULL,
  `tongChiTieu` DECIMAL(18,2) NOT NULL,
  `ngayCapNhat` DATETIME NOT NULL,
  PRIMARY KEY (maThanhTich),
  UNIQUE (maThanhVien, maChuKy),
  CONSTRAINT fk_ThanhTichChuKy_maThanhVien FOREIGN KEY (maThanhVien) REFERENCES ThanhVien (maThanhVien),
  CONSTRAINT fk_ThanhTichChuKy_maChuKy FOREIGN KEY (maChuKy) REFERENCES ChuKyTichLuy (maChuKy),
  CONSTRAINT fk_ThanhTichChuKy_maHangHienTai FOREIGN KEY (maHangHienTai) REFERENCES HangThanhVien (maHang),
  CONSTRAINT fk_ThanhTichChuKy_hangKhoiDiem FOREIGN KEY (hangKhoiDiem) REFERENCES HangThanhVien (maHang),
  CONSTRAINT ck_ThanhTichChuKy_1 CHECK (tongSoDon >= 0 AND tongChiTieu >= 0)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE `GiaoDichTichLuy` (
  `maGiaoDich` VARCHAR(40) NOT NULL,
  `maThanhTich` VARCHAR(40) NOT NULL,
  `maDonHang` VARCHAR(40) NOT NULL,
  `maQuyDinh` VARCHAR(40) NOT NULL,
  `maSuKienNguon` VARCHAR(80) NOT NULL UNIQUE,
  `loaiGiaoDich` VARCHAR(20) NOT NULL,
  `soDonThayDoi` INT NOT NULL,
  `chiTieuThayDoi` DECIMAL(18,2) NOT NULL,
  `thoiDiem` DATETIME NOT NULL,
  PRIMARY KEY (maGiaoDich),
  CONSTRAINT fk_GiaoDichTichLuy_maThanhTich FOREIGN KEY (maThanhTich) REFERENCES ThanhTichChuKy (maThanhTich),
  CONSTRAINT fk_GiaoDichTichLuy_maDonHang FOREIGN KEY (maDonHang) REFERENCES DonHang (maDonHang),
  CONSTRAINT fk_GiaoDichTichLuy_maQuyDinh FOREIGN KEY (maQuyDinh) REFERENCES QuyDinhTichLuy (maQuyDinh),
  CONSTRAINT ck_GiaoDichTichLuy_1 CHECK ((loaiGiaoDich='CONG' AND soDonThayDoi=1 AND chiTieuThayDoi>=0) OR (loaiGiaoDich='DIEU_CHINH' AND soDonThayDoi BETWEEN -1 AND 0 AND chiTieuThayDoi<=0 AND (soDonThayDoi<>0 OR chiTieuThayDoi<>0)))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE `LichSuXetHang` (
  `maLichSu` VARCHAR(40) NOT NULL,
  `maThanhTich` VARCHAR(40) NOT NULL,
  `maQuyDinh` VARCHAR(40) NOT NULL,
  `maHangCu` VARCHAR(40) NULL,
  `maHangMoi` VARCHAR(40) NOT NULL,
  `thoiDiem` DATETIME NOT NULL,
  `lyDo` VARCHAR(255) NOT NULL,
  PRIMARY KEY (maLichSu),
  CONSTRAINT fk_LichSuXetHang_maThanhTich FOREIGN KEY (maThanhTich) REFERENCES ThanhTichChuKy (maThanhTich),
  CONSTRAINT fk_LichSuXetHang_maQuyDinh FOREIGN KEY (maQuyDinh) REFERENCES QuyDinhTichLuy (maQuyDinh),
  CONSTRAINT fk_LichSuXetHang_maHangCu FOREIGN KEY (maHangCu) REFERENCES HangThanhVien (maHang),
  CONSTRAINT fk_LichSuXetHang_maHangMoi FOREIGN KEY (maHangMoi) REFERENCES HangThanhVien (maHang),
  CONSTRAINT ck_LichSuXetHang_1 CHECK (maHangCu IS NULL OR maHangCu <> maHangMoi)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE `QuyDinhHoanXu` (
  `maQuyDinh` VARCHAR(40) NOT NULL,
  `tenQuyDinh` VARCHAR(100) NOT NULL,
  `maHang` VARCHAR(40) NOT NULL,
  `tyLeHoan` DECIMAL(5,2) NOT NULL,
  `hanMucToiDa` INT NOT NULL,
  `giaTriDonToiThieu` DECIMAL(18,2) NOT NULL,
  `ngayBatDau` DATETIME NOT NULL,
  `ngayKetThuc` DATETIME NULL,
  `trangThai` VARCHAR(20) NOT NULL,
  `maQuanTriVien` VARCHAR(40) NULL,
  PRIMARY KEY (maQuyDinh),
  CONSTRAINT fk_QuyDinhHoanXu_maHang FOREIGN KEY (maHang) REFERENCES HangThanhVien (maHang),
  CONSTRAINT fk_QuyDinhHoanXu_maQuanTriVien FOREIGN KEY (maQuanTriVien) REFERENCES QuanTriVien (maQuanTriVien),
  CONSTRAINT ck_QuyDinhHoanXu_1 CHECK (tyLeHoan BETWEEN 0 AND 100),
  CONSTRAINT ck_QuyDinhHoanXu_2 CHECK (hanMucToiDa >= 0 AND giaTriDonToiThieu >= 0),
  CONSTRAINT ck_QuyDinhHoanXu_3 CHECK (ngayKetThuc IS NULL OR ngayBatDau < ngayKetThuc),
  CONSTRAINT ck_QuyDinhHoanXu_4 CHECK (trangThai IN ('DANG_AP_DUNG','NGUNG_AP_DUNG'))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE `YeuCauTraSoat` (
  `maTraSoat` VARCHAR(40) NOT NULL,
  `maThanhVien` VARCHAR(40) NOT NULL,
  `maDonHang` VARCHAR(40) NULL,
  `loaiNghiepVu` VARCHAR(20) NOT NULL,
  `maGiaoDichNguon` VARCHAR(40) NULL,
  `lyDoTraSoat` VARCHAR(255) NOT NULL,
  `hinhAnhMinhChung` VARCHAR(255) NULL,
  `soXuYeuCau` INT NULL,
  `ngayGui` DATETIME NOT NULL,
  `trangThaiXuLy` VARCHAR(20) NOT NULL,
  `ngayXuLy` DATETIME NULL,
  `ghiChuXuLy` VARCHAR(255) NULL,
  `maQuanTriVien` VARCHAR(40) NULL,
  PRIMARY KEY (maTraSoat),
  CONSTRAINT fk_YeuCauTraSoat_maThanhVien FOREIGN KEY (maThanhVien) REFERENCES ThanhVien (maThanhVien),
  CONSTRAINT fk_YeuCauTraSoat_maDonHang FOREIGN KEY (maDonHang) REFERENCES DonHang (maDonHang),
  CONSTRAINT fk_YeuCauTraSoat_maQuanTriVien FOREIGN KEY (maQuanTriVien) REFERENCES QuanTriVien (maQuanTriVien),
  CONSTRAINT ck_YeuCauTraSoat_1 CHECK (loaiNghiepVu IN ('HOAN_XU','TICH_LUY','VOUCHER')),
  CONSTRAINT ck_YeuCauTraSoat_2 CHECK (trangThaiXuLy IN ('CHO_XU_LY','DA_CHAP_THUAN','TU_CHOI')),
  CONSTRAINT ck_YeuCauTraSoat_3 CHECK (soXuYeuCau IS NULL OR (loaiNghiepVu='HOAN_XU' AND soXuYeuCau>=0)),
  CONSTRAINT ck_YeuCauTraSoat_4 CHECK ((trangThaiXuLy='CHO_XU_LY' AND ngayXuLy IS NULL) OR (trangThaiXuLy IN ('DA_CHAP_THUAN','TU_CHOI') AND maQuanTriVien IS NOT NULL AND ngayXuLy IS NOT NULL AND ngayXuLy>=ngayGui AND ghiChuXuLy IS NOT NULL))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE `GiaoDichHoanXu` (
  `maGiaoDich` VARCHAR(40) NOT NULL,
  `maTaiKhoanXu` VARCHAR(40) NOT NULL,
  `maDonHang` VARCHAR(40) NOT NULL,
  `maQuyDinh` VARCHAR(40) NULL,
  `soXuHoan` INT NOT NULL,
  `loaiGiaoDich` VARCHAR(30) NOT NULL,
  `thoiGianGiaoDich` DATETIME NOT NULL,
  `trangThaiGiaoDich` VARCHAR(20) NOT NULL,
  `noiDungGiaoDich` VARCHAR(255) NULL,
  `maTraSoat` VARCHAR(40) NULL,
  PRIMARY KEY (maGiaoDich),
  CONSTRAINT fk_GiaoDichHoanXu_maTaiKhoanXu FOREIGN KEY (maTaiKhoanXu) REFERENCES TaiKhoanXu (maTaiKhoanXu),
  CONSTRAINT fk_GiaoDichHoanXu_maDonHang FOREIGN KEY (maDonHang) REFERENCES DonHang (maDonHang),
  CONSTRAINT fk_GiaoDichHoanXu_maQuyDinh FOREIGN KEY (maQuyDinh) REFERENCES QuyDinhHoanXu (maQuyDinh),
  CONSTRAINT fk_GiaoDichHoanXu_maTraSoat FOREIGN KEY (maTraSoat) REFERENCES YeuCauTraSoat (maTraSoat),
  CONSTRAINT ck_GiaoDichHoanXu_1 CHECK (soXuHoan>=0),
  CONSTRAINT ck_GiaoDichHoanXu_2 CHECK (loaiGiaoDich IN ('CONG_HOAN_TAT','CONG_BU_TRA_SOAT')),
  CONSTRAINT ck_GiaoDichHoanXu_3 CHECK (trangThaiGiaoDich IN ('CHO_XU_LY','THANH_CONG','THAT_BAI')),
  CONSTRAINT ck_GiaoDichHoanXu_4 CHECK ((loaiGiaoDich='CONG_HOAN_TAT' AND maQuyDinh IS NOT NULL AND maTraSoat IS NULL) OR (loaiGiaoDich='CONG_BU_TRA_SOAT' AND maTraSoat IS NOT NULL))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE `Voucher` (
  `maVoucher` VARCHAR(40) NOT NULL,
  `tenVoucher` VARCHAR(150) NOT NULL,
  `loaiVoucher` VARCHAR(30) NOT NULL,
  `giaTriGiam` INT NOT NULL,
  `xuCanDoi` INT NULL,
  `donHangToiThieu` INT NOT NULL,
  `ngayBatDau` DATETIME NOT NULL,
  `ngayKetThuc` DATETIME NOT NULL,
  `soLuongConLai` INT NULL,
  `dieuKienApDung` VARCHAR(1000) NULL,
  PRIMARY KEY (maVoucher),
  CONSTRAINT ck_Voucher_1 CHECK (giaTriGiam>=0 AND donHangToiThieu>=0),
  CONSTRAINT ck_Voucher_2 CHECK (xuCanDoi IS NULL OR xuCanDoi>=0),
  CONSTRAINT ck_Voucher_3 CHECK (soLuongConLai IS NULL OR soLuongConLai>=0),
  CONSTRAINT ck_Voucher_4 CHECK (ngayBatDau < ngayKetThuc),
  CONSTRAINT ck_Voucher_5 CHECK (loaiVoucher<>'GIAM_PHAN_TRAM' OR giaTriGiam<=100)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE `ChuongTrinhKhuyenMai` (
  `maChuongTrinh` VARCHAR(40) NOT NULL,
  `tenChuongTrinh` VARCHAR(150) NOT NULL,
  `loaiUuDai` VARCHAR(20) NOT NULL,
  `moTa` VARCHAR(1000) NULL,
  `ngayBatDau` DATETIME NOT NULL,
  `ngayKetThuc` DATETIME NOT NULL,
  `phamViApDung` VARCHAR(255) NULL,
  `trangThai` VARCHAR(30) NOT NULL,
  `ngayTao` DATETIME NOT NULL,
  `maVoucher` VARCHAR(40) NULL,
  `soLuongPhanBo` INT NULL,
  `soLuongDaCap` INT NULL,
  `trangThaiPhanBo` VARCHAR(30) NULL,
  `maQuanTriVien` VARCHAR(40) NOT NULL,
  PRIMARY KEY (maChuongTrinh),
  CONSTRAINT fk_ChuongTrinhKhuyenMai_maVoucher FOREIGN KEY (maVoucher) REFERENCES Voucher (maVoucher),
  CONSTRAINT fk_ChuongTrinhKhuyenMai_maQuanTriVien FOREIGN KEY (maQuanTriVien) REFERENCES QuanTriVien (maQuanTriVien),
  CONSTRAINT ck_ChuongTrinhKhuyenMai_1 CHECK (loaiUuDai IN ('TICH_LUY','HOAN_XU','VOUCHER')),
  CONSTRAINT ck_ChuongTrinhKhuyenMai_2 CHECK (trangThai IN ('CHUA_KICH_HOAT','DANG_HOAT_DONG','TAM_DUNG','KET_THUC')),
  CONSTRAINT ck_ChuongTrinhKhuyenMai_3 CHECK (ngayBatDau < ngayKetThuc),
  CONSTRAINT ck_ChuongTrinhKhuyenMai_4 CHECK ((loaiUuDai='VOUCHER' AND ((maVoucher IS NULL AND trangThai='CHUA_KICH_HOAT' AND soLuongPhanBo IS NULL AND soLuongDaCap IS NULL AND trangThaiPhanBo IS NULL) OR (maVoucher IS NOT NULL AND soLuongPhanBo IS NOT NULL AND soLuongDaCap IS NOT NULL AND soLuongDaCap BETWEEN 0 AND soLuongPhanBo AND trangThaiPhanBo IS NOT NULL))) OR (loaiUuDai<>'VOUCHER' AND maVoucher IS NULL AND soLuongPhanBo IS NULL AND soLuongDaCap IS NULL AND trangThaiPhanBo IS NULL))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE `VoucherThanhVien` (
  `maVoucherThanhVien` VARCHAR(40) NOT NULL,
  `maVoucher` VARCHAR(40) NOT NULL,
  `maThanhVien` VARCHAR(40) NOT NULL,
  `ngayNhan` DATETIME NOT NULL,
  `hinhThucNhan` VARCHAR(20) NOT NULL,
  `trangThaiSuDung` VARCHAR(20) NOT NULL,
  `ngaySuDung` DATETIME NULL,
  `kyQuyenLoi` VARCHAR(20) NULL,
  `maDonHang` VARCHAR(40) NULL,
  `maChuongTrinh` VARCHAR(40) NULL,
  PRIMARY KEY (maVoucherThanhVien),
  UNIQUE (maThanhVien, maVoucher, kyQuyenLoi),
  CONSTRAINT fk_VoucherThanhVien_maVoucher FOREIGN KEY (maVoucher) REFERENCES Voucher (maVoucher),
  CONSTRAINT fk_VoucherThanhVien_maThanhVien FOREIGN KEY (maThanhVien) REFERENCES ThanhVien (maThanhVien),
  CONSTRAINT fk_VoucherThanhVien_maDonHang FOREIGN KEY (maDonHang) REFERENCES DonHang (maDonHang),
  CONSTRAINT fk_VoucherThanhVien_maChuongTrinh FOREIGN KEY (maChuongTrinh) REFERENCES ChuongTrinhKhuyenMai (maChuongTrinh),
  CONSTRAINT ck_VoucherThanhVien_1 CHECK (hinhThucNhan IN ('THEO_HANG','DOI_XU')),
  CONSTRAINT ck_VoucherThanhVien_2 CHECK ((hinhThucNhan='THEO_HANG' AND kyQuyenLoi IS NOT NULL) OR (hinhThucNhan='DOI_XU' AND kyQuyenLoi IS NULL)),
  CONSTRAINT ck_VoucherThanhVien_3 CHECK (trangThaiSuDung IN ('CHUA_SU_DUNG','DA_SU_DUNG','HET_HAN')),
  CONSTRAINT ck_VoucherThanhVien_4 CHECK ((trangThaiSuDung='DA_SU_DUNG' AND ngaySuDung IS NOT NULL AND ngaySuDung>=ngayNhan AND maDonHang IS NOT NULL) OR (trangThaiSuDung<>'DA_SU_DUNG' AND ngaySuDung IS NULL AND maDonHang IS NULL))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE `GiaoDichDoiVoucher` (
  `maGiaoDichDoi` VARCHAR(40) NOT NULL,
  `maThanhVien` VARCHAR(40) NOT NULL,
  `maVoucher` VARCHAR(40) NOT NULL,
  `maTaiKhoanXu` VARCHAR(40) NOT NULL,
  `maVoucherThanhVien` VARCHAR(40) NULL UNIQUE,
  `soXuQuyDoi` INT NOT NULL,
  `thoiGianDoi` DATETIME NOT NULL,
  `trangThaiGiaoDich` VARCHAR(20) NOT NULL,
  `ketQuaTruXu` VARCHAR(30) NULL,
  PRIMARY KEY (maGiaoDichDoi),
  CONSTRAINT fk_GiaoDichDoiVoucher_maThanhVien FOREIGN KEY (maThanhVien) REFERENCES ThanhVien (maThanhVien),
  CONSTRAINT fk_GiaoDichDoiVoucher_maVoucher FOREIGN KEY (maVoucher) REFERENCES Voucher (maVoucher),
  CONSTRAINT fk_GiaoDichDoiVoucher_maTaiKhoanXu FOREIGN KEY (maTaiKhoanXu) REFERENCES TaiKhoanXu (maTaiKhoanXu),
  CONSTRAINT fk_GiaoDichDoiVoucher_maVoucherThanhVien FOREIGN KEY (maVoucherThanhVien) REFERENCES VoucherThanhVien (maVoucherThanhVien),
  CONSTRAINT ck_GiaoDichDoiVoucher_1 CHECK (soXuQuyDoi>=0),
  CONSTRAINT ck_GiaoDichDoiVoucher_2 CHECK (trangThaiGiaoDich IN ('CHO_XU_LY','HOAN_THANH','THAT_BAI','CHO_DOI_SOAT')),
  CONSTRAINT ck_GiaoDichDoiVoucher_3 CHECK ((trangThaiGiaoDich='HOAN_THANH' AND maVoucherThanhVien IS NOT NULL AND ketQuaTruXu IS NOT NULL AND ketQuaTruXu='THANH_CONG') OR (trangThaiGiaoDich<>'HOAN_THANH' AND maVoucherThanhVien IS NULL))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Chống giao dịch trùng có điều kiện (RB06, RB11–RB13)
CREATE UNIQUE INDEX ux_tl_cong_goc ON GiaoDichTichLuy ((CASE WHEN loaiGiaoDich='CONG' THEN maDonHang ELSE NULL END));
CREATE UNIQUE INDEX ux_hx_hoan_tat ON GiaoDichHoanXu ((CASE WHEN loaiGiaoDich='CONG_HOAN_TAT' AND trangThaiGiaoDich='THANH_CONG' THEN maDonHang ELSE NULL END));
CREATE UNIQUE INDEX ux_hx_cong_bu ON GiaoDichHoanXu ((CASE WHEN loaiGiaoDich='CONG_BU_TRA_SOAT' AND trangThaiGiaoDich='THANH_CONG' THEN maTraSoat ELSE NULL END));
CREATE UNIQUE INDEX ux_ts_dang_cho ON YeuCauTraSoat ((CASE WHEN trangThaiXuLy='CHO_XU_LY' THEN maDonHang ELSE NULL END), (CASE WHEN trangThaiXuLy='CHO_XU_LY' THEN loaiNghiepVu ELSE NULL END));

START TRANSACTION;

-- TaiKhoan: 17 bản ghi
INSERT INTO `TaiKhoan` (`maTaiKhoan`, `tenDangNhap`, `matKhauHash`, `vaiTro`, `trangThai`, `ngayTao`, `lanDangNhapCuoi`) VALUES
  ('TK001', 'tv001', 'pbkdf2:sha256:600000$f402b329d5ae0121$d8c41f88b0ce144b73ed0cdfba5f848bdf305262bd8e3117786e7fb683458196', 'THANH_VIEN', 'HOAT_DONG', '2026-07-01 09:00:00', '2026-12-15 09:00:00'),
  ('TK002', 'tv002', 'pbkdf2:sha256:600000$888464b4f00b0c0a$739709c61897509a77c88a772901ef6973012da4daa89e0c1f2ab5cdcfc17de6', 'THANH_VIEN', 'HOAT_DONG', '2026-07-01 09:00:00', '2026-12-15 09:00:00'),
  ('TK003', 'tv003', 'pbkdf2:sha256:600000$bf86f24f27ae6a5b$5ca944d3c0649b6dc93b96e8495c29871f1d642f58ed36ba637cdf529af16205', 'THANH_VIEN', 'HOAT_DONG', '2025-12-15 09:00:00', '2026-12-15 09:00:00'),
  ('TK004', 'tv004', 'pbkdf2:sha256:600000$044b8824b98e4663$e885d231d0cdd4bc4066f8ad1d7796663a5c02a9443145afdebec9257175edfa', 'THANH_VIEN', 'HOAT_DONG', '2025-12-15 09:00:00', '2026-12-15 09:00:00'),
  ('TK005', 'tv005', 'pbkdf2:sha256:600000$0526cb6d54754b11$a2c6a97ec4301df493512dcb12ef1889cc4b0a8f5f5007034fd0a7cf19a9b404', 'THANH_VIEN', 'HOAT_DONG', '2026-07-01 09:00:00', '2026-12-15 09:00:00'),
  ('TK006', 'tv006', 'pbkdf2:sha256:600000$9c48032a5290e747$dce8b3e90b14cfb6408ecb29062adf1a80c3c61611afee84308d69e8a93708cb', 'THANH_VIEN', 'HOAT_DONG', '2026-07-01 09:00:00', '2026-12-15 09:00:00'),
  ('TK007', 'tv007', 'pbkdf2:sha256:600000$9310194c653552fc$e7f6e9f8954a5c0b6c5a0aff6a9d207a2a0741ed6bfdb30655efc25b212c35ef', 'THANH_VIEN', 'HOAT_DONG', '2026-07-01 09:00:00', '2026-12-15 09:00:00'),
  ('TK008', 'tv008', 'pbkdf2:sha256:600000$1c69dcac55d66827$5df6d8780e4cc0b9cc149da7ee94cc3715f6205efbe50d417face3a5993e2878', 'THANH_VIEN', 'HOAT_DONG', '2025-12-15 09:00:00', '2026-12-15 09:00:00'),
  ('TK009', 'tv009', 'pbkdf2:sha256:600000$33b08ab348a0c872$94cc944dfa17bb76a9901801f0d88cd6c20c4815167fccebff36f60638c8bbfd', 'THANH_VIEN', 'BI_KHOA', '2026-11-01 09:00:00', NULL),
  ('TK010', 'tv010', 'pbkdf2:sha256:600000$a2aa0a62902a4dad$0dce2e052abd48e3237ab8e08ba01881b2a1a718f0895fe69c3952dd6ec29995', 'THANH_VIEN', 'HOAT_DONG', '2026-11-01 09:00:00', '2026-12-15 09:00:00'),
  ('TK011', 'tv011', 'pbkdf2:sha256:600000$72cc8e827264b3fe$ab91279bb4046189ae0ca3e28c78c22522f2acb766c0a02ff85bbae6640000ae', 'THANH_VIEN', 'HOAT_DONG', '2026-11-01 09:00:00', NULL),
  ('TK012', 'tv012', 'pbkdf2:sha256:600000$c75fbc8e1a262b6e$3f9da8282a225ab191339db238d858fe1bcc8bc234192e77b31a0cd216bc270f', 'THANH_VIEN', 'HOAT_DONG', '2025-12-15 09:00:00', '2026-12-15 09:00:00'),
  ('TK013', 'tv013', 'pbkdf2:sha256:600000$35c371224c49c496$f5e6512e966b9b100fc67c06f1485c7b36bfe576c4c927dee43a15b9cab7e79a', 'THANH_VIEN', 'HOAT_DONG', '2025-12-15 09:00:00', '2026-12-15 09:00:00'),
  ('TK014', 'tv014', 'pbkdf2:sha256:600000$10a403497f6a4f7a$ec5ebcadca833b587a5939451f704c8fd6119ae8f212d0a801b0daf40d0342d4', 'THANH_VIEN', 'HOAT_DONG', '2026-07-01 09:00:00', '2026-12-15 09:00:00'),
  ('TK101', 'admin01', 'pbkdf2:sha256:600000$050d9f16c6875856$55ea129f7d5c89921186bc01bf86347ca8261d9ce308e5b2eb79f0dc45e0d693', 'QUAN_TRI_VIEN', 'HOAT_DONG', '2025-12-01 09:00:00', '2026-12-16 09:00:00'),
  ('TK102', 'admin02', 'pbkdf2:sha256:600000$838bc7596df41843$0aa9b88e9d7715612dddd86ad42a28630050810fe6a3ad564cdd053edf6b8cdc', 'QUAN_TRI_VIEN', 'HOAT_DONG', '2025-12-01 09:00:00', '2026-12-16 09:00:00'),
  ('TK103', 'admin03', 'pbkdf2:sha256:600000$8516cd486b1deb5b$526e7d5ae47478aff4179955b281380557ad3fbcf8fe1034f34a2dac3ebf68c3', 'QUAN_TRI_VIEN', 'HOAT_DONG', '2025-12-01 09:00:00', '2026-12-16 09:00:00');

-- HangThanhVien: 4 bản ghi
INSERT INTO `HangThanhVien` (`maHang`, `tenHang`, `thuTuHang`, `moTa`, `trangThai`) VALUES
  ('H01', 'Thành viên', 1, '0 đơn và 0 đồng', 'HOAT_DONG'),
  ('H02', 'Bạc', 2, '3 đơn và 1.000.000 đồng', 'HOAT_DONG'),
  ('H03', 'Vàng', 3, '20 đơn và 5.000.000 đồng', 'HOAT_DONG'),
  ('H04', 'Kim Cương', 4, '75 đơn và 15.000.000 đồng', 'HOAT_DONG');

-- ThanhVien: 14 bản ghi
INSERT INTO `ThanhVien` (`maThanhVien`, `maTaiKhoan`, `maHang`, `hoTen`, `email`, `soDienThoai`, `ngaySinh`, `ngayThamGia`) VALUES
  ('TV001', 'TK001', 'H03', 'Nguyễn Minh Anh', 'tv001@example.test', '0900000001', '1996-02-15', '2026-07-01 09:00:00'),
  ('TV002', 'TK002', 'H02', 'Trần Gia Huy', 'tv002@example.test', '0900000002', '1997-03-15', '2026-07-01 09:00:00'),
  ('TV003', 'TK003', 'H04', 'Lê Bảo Ngọc', 'tv003@example.test', '0900000003', '1998-04-15', '2025-12-15 09:00:00'),
  ('TV004', 'TK004', 'H03', 'Phạm Đức Minh', 'tv004@example.test', '0900000004', '1999-05-15', '2025-12-15 09:00:00'),
  ('TV005', 'TK005', 'H01', 'Hoàng Khánh Linh', 'tv005@example.test', '0900000005', '2000-06-15', '2026-07-01 09:00:00'),
  ('TV006', 'TK006', 'H01', 'Vũ Nhật Nam', 'tv006@example.test', '0900000006', '2001-07-15', '2026-07-01 09:00:00'),
  ('TV007', 'TK007', 'H02', 'Đỗ Phương Thảo', 'tv007@example.test', '0900000007', '2002-08-15', '2026-07-01 09:00:00'),
  ('TV008', 'TK008', 'H02', 'Bùi Anh Tuấn', 'tv008@example.test', '0900000008', '2003-09-15', '2025-12-15 09:00:00'),
  ('TV009', 'TK009', 'H01', 'Ngô Hà My', 'tv009@example.test', '0900000009', '1995-01-15', '2026-11-01 09:00:00'),
  ('TV010', 'TK010', 'H01', 'Đặng Quang Hưng', 'tv010@example.test', NULL, NULL, '2026-11-01 09:00:00'),
  ('TV011', 'TK011', 'H01', 'Phan Thu Trang', NULL, NULL, NULL, '2026-11-01 09:00:00'),
  ('TV012', 'TK012', 'H02', 'Võ Thanh Tâm', 'tv012@example.test', '0900000012', '1998-04-15', '2025-12-15 09:00:00'),
  ('TV013', 'TK013', 'H01', 'Đinh Hải Yến', 'tv013@example.test', '0900000013', '1999-05-15', '2025-12-15 09:00:00'),
  ('TV014', 'TK014', 'H01', 'Hồ Minh Khang', 'tv014@example.test', '0900000014', '2000-06-15', '2026-07-01 09:00:00');

-- QuanTriVien: 3 bản ghi
INSERT INTO `QuanTriVien` (`maQuanTriVien`, `maTaiKhoan`, `hoTen`, `email`, `soDienThoai`) VALUES
  ('QTV001', 'TK101', 'Trần Quản An', 'admin01@example.test', NULL),
  ('QTV002', 'TK102', 'Nguyễn Điều Minh', 'admin02@example.test', NULL),
  ('QTV003', 'TK103', 'Lê Báo Linh', 'admin03@example.test', NULL);

-- TaiKhoanXu: 13 bản ghi
INSERT INTO `TaiKhoanXu` (`maTaiKhoanXu`, `maThanhVien`, `soDuXuHienTai`, `trangThai`, `ngayTao`, `ngayCapNhatCuoi`) VALUES
  ('XU001', 'TV001', 8000, 'HOAT_DONG', '2026-07-01 09:00:00', '2026-11-23 09:00:00'),
  ('XU002', 'TV002', 5500, 'HOAT_DONG', '2026-07-01 09:00:00', '2026-12-07 09:00:00'),
  ('XU003', 'TV003', 54000, 'HOAT_DONG', '2025-12-15 09:00:00', '2026-12-10 09:00:00'),
  ('XU004', 'TV004', 15000, 'HOAT_DONG', '2025-12-15 09:00:00', '2026-12-16 09:00:00'),
  ('XU005', 'TV005', 0, 'HOAT_DONG', '2026-07-01 09:00:00', '2026-07-01 09:00:00'),
  ('XU006', 'TV006', 0, 'HOAT_DONG', '2026-07-01 09:00:00', '2026-07-01 09:00:00'),
  ('XU007', 'TV007', 5500, 'HOAT_DONG', '2026-07-01 09:00:00', '2026-12-14 09:00:00'),
  ('XU008', 'TV008', 9100, 'HOAT_DONG', '2025-12-15 09:00:00', '2026-12-06 09:00:00'),
  ('XU009', 'TV009', 0, 'BI_KHOA', '2026-11-01 09:00:00', '2026-11-01 09:00:00'),
  ('XU011', 'TV011', 0, 'HOAT_DONG', '2026-11-01 09:00:00', '2026-11-01 09:00:00'),
  ('XU012', 'TV012', 2000, 'HOAT_DONG', '2025-12-15 09:00:00', '2026-11-21 09:00:00'),
  ('XU013', 'TV013', 0, 'HOAT_DONG', '2025-12-15 09:00:00', '2025-12-15 09:00:00'),
  ('XU014', 'TV014', 0, 'HOAT_DONG', '2026-07-01 09:00:00', '2026-07-01 09:00:00');

-- QuyenLoiThanhVien: 8 bản ghi
INSERT INTO `QuyenLoiThanhVien` (`maQuyenLoi`, `tenQuyenLoi`, `moTa`, `dieuKienApDung`, `ngayBatDau`, `ngayKetThuc`, `trangThai`) VALUES
  ('QL001', 'Theo dõi thành tích', 'Theo dõi thành tích', 'Mọi thành viên', '2026-07-01 09:00:00', NULL, 'DANG_AP_DUNG'),
  ('QL002', 'Voucher vận chuyển', 'Voucher vận chuyển', 'Bạc trở lên', '2026-07-01 09:00:00', NULL, 'DANG_AP_DUNG'),
  ('QL003', 'Ưu đãi giảm giá', 'Ưu đãi giảm giá', 'Bạc trở lên', '2026-07-01 09:00:00', NULL, 'DANG_AP_DUNG'),
  ('QL004', 'Voucher hoàn Xu', 'Voucher hoàn Xu', 'Bạc trở lên', '2026-07-01 09:00:00', NULL, 'DANG_AP_DUNG'),
  ('QL005', 'Voucher Vàng', 'Voucher Vàng', 'Vàng trở lên', '2026-07-01 09:00:00', NULL, 'DANG_AP_DUNG'),
  ('QL006', 'Voucher Kim Cương', 'Voucher Kim Cương', 'Kim Cương', '2026-07-01 09:00:00', NULL, 'DANG_AP_DUNG'),
  ('QL007', 'Ưu tiên hỗ trợ', 'Ưu tiên hỗ trợ', 'Vàng trở lên', '2026-07-01 09:00:00', NULL, 'DANG_AP_DUNG'),
  ('QL008', 'Ưu đãi riêng tháng 10', 'Ưu đãi riêng tháng 10', 'Bạc trở lên', '2026-07-01 09:00:00', '2026-10-31 23:59:59', 'NGUNG_AP_DUNG');

-- HangQuyenLoi: 21 bản ghi
INSERT INTO `HangQuyenLoi` (`maHang`, `maQuyenLoi`) VALUES
  ('H01', 'QL001'),
  ('H02', 'QL001'),
  ('H02', 'QL002'),
  ('H02', 'QL003'),
  ('H02', 'QL004'),
  ('H02', 'QL008'),
  ('H03', 'QL001'),
  ('H03', 'QL002'),
  ('H03', 'QL003'),
  ('H03', 'QL004'),
  ('H03', 'QL005'),
  ('H03', 'QL007'),
  ('H03', 'QL008'),
  ('H04', 'QL001'),
  ('H04', 'QL002'),
  ('H04', 'QL003'),
  ('H04', 'QL004'),
  ('H04', 'QL005'),
  ('H04', 'QL006'),
  ('H04', 'QL007'),
  ('H04', 'QL008');

-- DonHang: 62 bản ghi
INSERT INTO `DonHang` (`maDonHang`, `maThanhVien`, `loaiDon`, `trangThai`, `giaTriDuocTinh`, `thoiDiemHoanTat`) VALUES
  ('DH001', 'TV012', 'HANG_HOA', 'HOAN_TAT', 300000, '2026-06-13 09:00:00'),
  ('DH002', 'TV012', 'HANG_HOA', 'HOAN_TAT', 350000, '2026-06-14 09:00:00'),
  ('DH003', 'TV012', 'HANG_HOA', 'HOAN_TAT', 350000, '2026-06-15 09:00:00'),
  ('DH004', 'TV013', 'HANG_HOA', 'HOAN_TAT', 600000, '2026-06-14 09:00:00'),
  ('DH005', 'TV013', 'HANG_HOA', 'HOAN_TAT', 600000, '2026-06-15 09:00:00'),
  ('DH006', 'TV001', 'HANG_HOA', 'HOAN_TAT', 250000, '2026-11-01 09:00:00'),
  ('DH007', 'TV001', 'HANG_HOA', 'HOAN_TAT', 250000, '2026-11-02 09:00:00'),
  ('DH008', 'TV001', 'HANG_HOA', 'HOAN_TAT', 250000, '2026-11-03 09:00:00'),
  ('DH009', 'TV001', 'HANG_HOA', 'HOAN_TAT', 250000, '2026-11-04 09:00:00'),
  ('DH010', 'TV001', 'HANG_HOA', 'HOAN_TAT', 250000, '2026-11-05 09:00:00'),
  ('DH011', 'TV001', 'HANG_HOA', 'HOAN_TAT', 250000, '2026-11-06 09:00:00'),
  ('DH012', 'TV001', 'HANG_HOA', 'HOAN_TAT', 250000, '2026-11-07 09:00:00'),
  ('DH013', 'TV001', 'HANG_HOA', 'HOAN_TAT', 250000, '2026-11-08 09:00:00'),
  ('DH014', 'TV001', 'HANG_HOA', 'HOAN_TAT', 250000, '2026-11-09 09:00:00'),
  ('DH015', 'TV001', 'HANG_HOA', 'HOAN_TAT', 250000, '2026-11-10 09:00:00'),
  ('DH016', 'TV001', 'HANG_HOA', 'HOAN_TAT', 250000, '2026-11-11 09:00:00'),
  ('DH017', 'TV001', 'HANG_HOA', 'HOAN_TAT', 250000, '2026-11-12 09:00:00'),
  ('DH018', 'TV001', 'HANG_HOA', 'HOAN_TAT', 250000, '2026-11-13 09:00:00'),
  ('DH019', 'TV001', 'HANG_HOA', 'HOAN_TAT', 250000, '2026-11-14 09:00:00'),
  ('DH020', 'TV001', 'HANG_HOA', 'HOAN_TAT', 250000, '2026-11-15 09:00:00'),
  ('DH021', 'TV001', 'HANG_HOA', 'HOAN_TAT', 250000, '2026-11-16 09:00:00'),
  ('DH022', 'TV001', 'HANG_HOA', 'HOAN_TAT', 250000, '2026-11-17 09:00:00'),
  ('DH023', 'TV001', 'HANG_HOA', 'HOAN_TAT', 250000, '2026-11-18 09:00:00'),
  ('DH024', 'TV001', 'HANG_HOA', 'HOAN_TAT', 250000, '2026-11-19 09:00:00'),
  ('DH025', 'TV001', 'HANG_HOA', 'HOAN_TAT', 250000, '2026-11-20 09:00:00'),
  ('DH026', 'TV002', 'HANG_HOA', 'HOAN_TAT', 300000, '2026-11-24 09:00:00'),
  ('DH027', 'TV002', 'HANG_HOA', 'HOAN_TAT', 300000, '2026-11-25 09:00:00'),
  ('DH028', 'TV002', 'HANG_HOA', 'HOAN_TAT', 400000, '2026-11-26 09:00:00'),
  ('DH029', 'TV003', 'HANG_HOA', 'HOAN_TAT', 1000000, '2026-10-03 09:00:00'),
  ('DH030', 'TV003', 'HANG_HOA', 'HOAN_TAT', 350000, '2026-11-15 09:00:00'),
  ('DH031', 'TV003', 'HANG_HOA', 'HOAN_TAT', 1200000, '2026-12-09 09:00:00'),
  ('DH032', 'TV004', 'HANG_HOA', 'HOAN_TAT', 250000, '2026-11-08 09:00:00'),
  ('DH033', 'TV004', 'HANG_HOA', 'HOAN_TAT', 500000, '2026-12-07 09:00:00'),
  ('DH034', 'TV004', 'HANG_HOA', 'HOAN_TAT', 120000, '2026-12-08 09:00:00'),
  ('DH035', 'TV005', 'HANG_HOA', 'HOAN_TAT', 80000, '2026-11-10 09:00:00'),
  ('DH036', 'TV005', 'HANG_HOA', 'HOAN_TAT', 90000, '2026-11-11 09:00:00'),
  ('DH037', 'TV005', 'HANG_HOA', 'HOAN_TAT', 70000, '2026-12-03 09:00:00'),
  ('DH038', 'TV006', 'HANG_HOA', 'HOAN_TAT', 800000, '2026-11-12 09:00:00'),
  ('DH039', 'TV006', 'HANG_HOA', 'HOAN_TAT', 800000, '2026-12-04 09:00:00'),
  ('DH040', 'TV007', 'HANG_HOA', 'HOAN_TAT', 400000, '2026-11-01 09:00:00'),
  ('DH041', 'TV007', 'HANG_HOA', 'HOAN_TAT', 400000, '2026-11-03 09:00:00'),
  ('DH042', 'TV007', 'HANG_HOA', 'HOAN_TAT', 400000, '2026-11-05 09:00:00'),
  ('DH043', 'TV007', 'HANG_HOA', 'TRA_HANG_HOAN_TIEN', 400000, '2026-11-06 09:00:00'),
  ('DH044', 'TV008', 'HANG_HOA', 'HOAN_TAT', 180000, '2026-11-25 09:00:00'),
  ('DH045', 'TV008', 'HANG_HOA', 'HOAN_TAT', 500000, '2026-12-05 09:00:00'),
  ('DH046', 'TV010', 'HANG_HOA', 'HOAN_TAT', 700000, '2026-12-07 09:00:00'),
  ('DH047', 'TV012', 'HANG_HOA', 'HOAN_TAT', 150000, '2026-11-19 09:00:00'),
  ('DH048', 'TV012', 'HANG_HOA', 'HOAN_TAT', 250000, '2026-12-10 09:00:00'),
  ('DH049', 'TV013', 'HANG_HOA', 'HOAN_TAT', 140000, '2026-12-11 09:00:00'),
  ('DH050', 'TV014', 'HANG_HOA', 'HOAN_TAT', 200000, '2026-11-01 09:00:00'),
  ('DH051', 'TV014', 'HANG_HOA', 'HOAN_TAT', 300000, '2026-11-09 09:00:00'),
  ('DH052', 'TV014', 'HANG_HOA', 'HOAN_TAT', 400000, '2026-12-14 09:00:00'),
  ('DH053', 'TV005', 'VOUCHER_DICH_VU', 'HOAN_TAT', 150000, '2026-12-01 09:00:00'),
  ('DH054', 'TV006', 'NAP_DAU_THAU', 'HOAN_TAT', 750000, '2026-12-01 09:00:00'),
  ('DH055', 'TV014', 'VI_PHAM_CHINH_SACH', 'HOAN_TAT', 130000, '2026-12-03 09:00:00'),
  ('DH056', 'TV002', 'HANG_HOA', 'DA_HUY', 500000, NULL),
  ('DH057', 'TV003', 'HANG_HOA', 'DANG_GIAO', 650000, NULL),
  ('DH058', 'TV005', 'HANG_HOA', 'GIAO_THAT_BAI', 0, NULL),
  ('DH059', 'TV014', 'HANG_HOA', 'CHO_XAC_NHAN', 120000, NULL),
  ('DH060', 'TV011', 'HANG_HOA', 'DA_HUY', 0, NULL),
  ('DH061', 'TV002', 'HANG_HOA', 'HOAN_TAT', 600000, '2026-12-06 09:00:00'),
  ('DH062', 'TV007', 'HANG_HOA', 'HOAN_TAT', 450000, '2026-12-13 09:00:00');

-- ChuKyTichLuy: 3 bản ghi
INSERT INTO `ChuKyTichLuy` (`maChuKy`, `ngayBatDau`, `ngayKetThuc`, `trangThai`) VALUES
  ('CK2026H1', '2026-01-01', '2026-06-30', 'DA_KET_THUC'),
  ('CK2026H2', '2026-07-01', '2026-12-31', 'DANG_AP_DUNG'),
  ('CK2027H1', '2027-01-01', '2027-06-30', 'CHUA_BAT_DAU');

-- QuyDinhTichLuy: 2 bản ghi
INSERT INTO `QuyDinhTichLuy` (`maQuyDinh`, `ngayHieuLuc`, `ngayHetHieuLuc`, `maQuanTriVien`) VALUES
  ('TL01', '2026-01-01 00:00:00', '2026-07-01 00:00:00', 'QTV001'),
  ('TL02', '2026-07-01 00:00:00', NULL, 'QTV001');

-- NguongXetHang: 8 bản ghi
INSERT INTO `NguongXetHang` (`maQuyDinh`, `maHang`, `nguongSoDon`, `nguongChiTieu`) VALUES
  ('TL01', 'H01', 0, 0),
  ('TL01', 'H02', 3, 1000000),
  ('TL01', 'H03', 20, 5000000),
  ('TL01', 'H04', 75, 15000000),
  ('TL02', 'H01', 0, 0),
  ('TL02', 'H02', 3, 1000000),
  ('TL02', 'H03', 20, 5000000),
  ('TL02', 'H04', 75, 15000000);

-- QuyDinhLoaiTru: 6 bản ghi
INSERT INTO `QuyDinhLoaiTru` (`maQuyDinh`, `loaiDon`) VALUES
  ('TL01', 'VOUCHER_DICH_VU'),
  ('TL01', 'NAP_DAU_THAU'),
  ('TL01', 'VI_PHAM_CHINH_SACH'),
  ('TL02', 'VOUCHER_DICH_VU'),
  ('TL02', 'NAP_DAU_THAU'),
  ('TL02', 'VI_PHAM_CHINH_SACH');

-- ThanhTichChuKy: 16 bản ghi
INSERT INTO `ThanhTichChuKy` (`maThanhTich`, `maThanhVien`, `maChuKy`, `maHangHienTai`, `hangKhoiDiem`, `tongSoDon`, `tongChiTieu`, `ngayCapNhat`) VALUES
  ('TT012-H1', 'TV012', 'CK2026H1', 'H02', 'H01', 3, 1000000, '2026-06-15 09:00:00'),
  ('TT013-H1', 'TV013', 'CK2026H1', 'H01', 'H01', 2, 1200000, '2026-06-15 09:00:00'),
  ('TT001-H2', 'TV001', 'CK2026H2', 'H03', 'H01', 20, 5000000, '2026-11-20 09:00:00'),
  ('TT002-H2', 'TV002', 'CK2026H2', 'H02', 'H01', 4, 1600000, '2026-12-06 09:00:00'),
  ('TT003-H2', 'TV003', 'CK2026H2', 'H04', 'H04', 3, 2550000, '2026-12-09 09:00:00'),
  ('TT004-H2', 'TV004', 'CK2026H2', 'H03', 'H03', 3, 870000, '2026-12-08 09:00:00'),
  ('TT005-H2', 'TV005', 'CK2026H2', 'H01', 'H01', 3, 240000, '2026-12-03 09:00:00'),
  ('TT006-H2', 'TV006', 'CK2026H2', 'H01', 'H01', 2, 1600000, '2026-12-04 09:00:00'),
  ('TT007-H2', 'TV007', 'CK2026H2', 'H02', 'H01', 4, 1550000, '2026-12-13 09:00:00'),
  ('TT008-H2', 'TV008', 'CK2026H2', 'H02', 'H02', 2, 680000, '2026-12-05 09:00:00'),
  ('TT009-H2', 'TV009', 'CK2026H2', 'H01', 'H01', 0, 0, '2026-11-01 09:00:00'),
  ('TT010-H2', 'TV010', 'CK2026H2', 'H01', 'H01', 1, 700000, '2026-12-07 09:00:00'),
  ('TT011-H2', 'TV011', 'CK2026H2', 'H01', 'H01', 0, 0, '2026-11-01 09:00:00'),
  ('TT012-H2', 'TV012', 'CK2026H2', 'H02', 'H02', 2, 400000, '2026-12-10 09:00:00'),
  ('TT013-H2', 'TV013', 'CK2026H2', 'H01', 'H01', 1, 140000, '2026-12-11 09:00:00'),
  ('TT014-H2', 'TV014', 'CK2026H2', 'H01', 'H01', 3, 900000, '2026-12-14 09:00:00');

-- GiaoDichTichLuy: 56 bản ghi
INSERT INTO `GiaoDichTichLuy` (`maGiaoDich`, `maThanhTich`, `maDonHang`, `maQuyDinh`, `maSuKienNguon`, `loaiGiaoDich`, `soDonThayDoi`, `chiTieuThayDoi`, `thoiDiem`) VALUES
  ('TLGD001', 'TT012-H1', 'DH001', 'TL01', 'EV-TLGD001', 'CONG', 1, 300000, '2026-06-13 09:00:00'),
  ('TLGD002', 'TT012-H1', 'DH002', 'TL01', 'EV-TLGD002', 'CONG', 1, 350000, '2026-06-14 09:00:00'),
  ('TLGD003', 'TT012-H1', 'DH003', 'TL01', 'EV-TLGD003', 'CONG', 1, 350000, '2026-06-15 09:00:00'),
  ('TLGD004', 'TT013-H1', 'DH004', 'TL01', 'EV-TLGD004', 'CONG', 1, 600000, '2026-06-14 09:00:00'),
  ('TLGD005', 'TT013-H1', 'DH005', 'TL01', 'EV-TLGD005', 'CONG', 1, 600000, '2026-06-15 09:00:00'),
  ('TLGD006', 'TT001-H2', 'DH006', 'TL02', 'EV-TLGD006', 'CONG', 1, 250000, '2026-11-01 09:00:00'),
  ('TLGD007', 'TT001-H2', 'DH007', 'TL02', 'EV-TLGD007', 'CONG', 1, 250000, '2026-11-02 09:00:00'),
  ('TLGD008', 'TT001-H2', 'DH008', 'TL02', 'EV-TLGD008', 'CONG', 1, 250000, '2026-11-03 09:00:00'),
  ('TLGD009', 'TT001-H2', 'DH009', 'TL02', 'EV-TLGD009', 'CONG', 1, 250000, '2026-11-04 09:00:00'),
  ('TLGD010', 'TT001-H2', 'DH010', 'TL02', 'EV-TLGD010', 'CONG', 1, 250000, '2026-11-05 09:00:00'),
  ('TLGD011', 'TT001-H2', 'DH011', 'TL02', 'EV-TLGD011', 'CONG', 1, 250000, '2026-11-06 09:00:00'),
  ('TLGD012', 'TT001-H2', 'DH012', 'TL02', 'EV-TLGD012', 'CONG', 1, 250000, '2026-11-07 09:00:00'),
  ('TLGD013', 'TT001-H2', 'DH013', 'TL02', 'EV-TLGD013', 'CONG', 1, 250000, '2026-11-08 09:00:00'),
  ('TLGD014', 'TT001-H2', 'DH014', 'TL02', 'EV-TLGD014', 'CONG', 1, 250000, '2026-11-09 09:00:00'),
  ('TLGD015', 'TT001-H2', 'DH015', 'TL02', 'EV-TLGD015', 'CONG', 1, 250000, '2026-11-10 09:00:00'),
  ('TLGD016', 'TT001-H2', 'DH016', 'TL02', 'EV-TLGD016', 'CONG', 1, 250000, '2026-11-11 09:00:00'),
  ('TLGD017', 'TT001-H2', 'DH017', 'TL02', 'EV-TLGD017', 'CONG', 1, 250000, '2026-11-12 09:00:00'),
  ('TLGD018', 'TT001-H2', 'DH018', 'TL02', 'EV-TLGD018', 'CONG', 1, 250000, '2026-11-13 09:00:00'),
  ('TLGD019', 'TT001-H2', 'DH019', 'TL02', 'EV-TLGD019', 'CONG', 1, 250000, '2026-11-14 09:00:00'),
  ('TLGD020', 'TT001-H2', 'DH020', 'TL02', 'EV-TLGD020', 'CONG', 1, 250000, '2026-11-15 09:00:00'),
  ('TLGD021', 'TT001-H2', 'DH021', 'TL02', 'EV-TLGD021', 'CONG', 1, 250000, '2026-11-16 09:00:00'),
  ('TLGD022', 'TT001-H2', 'DH022', 'TL02', 'EV-TLGD022', 'CONG', 1, 250000, '2026-11-17 09:00:00'),
  ('TLGD023', 'TT001-H2', 'DH023', 'TL02', 'EV-TLGD023', 'CONG', 1, 250000, '2026-11-18 09:00:00'),
  ('TLGD024', 'TT001-H2', 'DH024', 'TL02', 'EV-TLGD024', 'CONG', 1, 250000, '2026-11-19 09:00:00'),
  ('TLGD025', 'TT001-H2', 'DH025', 'TL02', 'EV-TLGD025', 'CONG', 1, 250000, '2026-11-20 09:00:00'),
  ('TLGD026', 'TT002-H2', 'DH026', 'TL02', 'EV-TLGD026', 'CONG', 1, 300000, '2026-11-24 09:00:00'),
  ('TLGD027', 'TT002-H2', 'DH027', 'TL02', 'EV-TLGD027', 'CONG', 1, 300000, '2026-11-25 09:00:00'),
  ('TLGD028', 'TT002-H2', 'DH028', 'TL02', 'EV-TLGD028', 'CONG', 1, 400000, '2026-11-26 09:00:00'),
  ('TLGD029', 'TT003-H2', 'DH029', 'TL02', 'EV-TLGD029', 'CONG', 1, 1000000, '2026-10-03 09:00:00'),
  ('TLGD030', 'TT003-H2', 'DH030', 'TL02', 'EV-TLGD030', 'CONG', 1, 350000, '2026-11-15 09:00:00'),
  ('TLGD031', 'TT003-H2', 'DH031', 'TL02', 'EV-TLGD031', 'CONG', 1, 1200000, '2026-12-09 09:00:00'),
  ('TLGD032', 'TT004-H2', 'DH032', 'TL02', 'EV-TLGD032', 'CONG', 1, 250000, '2026-11-08 09:00:00'),
  ('TLGD033', 'TT004-H2', 'DH033', 'TL02', 'EV-TLGD033', 'CONG', 1, 500000, '2026-12-07 09:00:00'),
  ('TLGD034', 'TT004-H2', 'DH034', 'TL02', 'EV-TLGD034', 'CONG', 1, 120000, '2026-12-08 09:00:00'),
  ('TLGD035', 'TT005-H2', 'DH035', 'TL02', 'EV-TLGD035', 'CONG', 1, 80000, '2026-11-10 09:00:00'),
  ('TLGD036', 'TT005-H2', 'DH036', 'TL02', 'EV-TLGD036', 'CONG', 1, 90000, '2026-11-11 09:00:00'),
  ('TLGD037', 'TT005-H2', 'DH037', 'TL02', 'EV-TLGD037', 'CONG', 1, 70000, '2026-12-03 09:00:00'),
  ('TLGD038', 'TT006-H2', 'DH038', 'TL02', 'EV-TLGD038', 'CONG', 1, 800000, '2026-11-12 09:00:00'),
  ('TLGD039', 'TT006-H2', 'DH039', 'TL02', 'EV-TLGD039', 'CONG', 1, 800000, '2026-12-04 09:00:00'),
  ('TLGD040', 'TT007-H2', 'DH040', 'TL02', 'EV-TLGD040', 'CONG', 1, 400000, '2026-11-01 09:00:00'),
  ('TLGD041', 'TT007-H2', 'DH041', 'TL02', 'EV-TLGD041', 'CONG', 1, 400000, '2026-11-03 09:00:00'),
  ('TLGD042', 'TT007-H2', 'DH042', 'TL02', 'EV-TLGD042', 'CONG', 1, 400000, '2026-11-05 09:00:00'),
  ('TLGD043', 'TT007-H2', 'DH043', 'TL02', 'EV-TLGD043', 'CONG', 1, 400000, '2026-11-06 09:00:00'),
  ('TLGD044', 'TT008-H2', 'DH044', 'TL02', 'EV-TLGD044', 'CONG', 1, 180000, '2026-11-25 09:00:00'),
  ('TLGD045', 'TT008-H2', 'DH045', 'TL02', 'EV-TLGD045', 'CONG', 1, 500000, '2026-12-05 09:00:00'),
  ('TLGD046', 'TT010-H2', 'DH046', 'TL02', 'EV-TLGD046', 'CONG', 1, 700000, '2026-12-07 09:00:00'),
  ('TLGD047', 'TT012-H2', 'DH047', 'TL02', 'EV-TLGD047', 'CONG', 1, 150000, '2026-11-19 09:00:00'),
  ('TLGD048', 'TT012-H2', 'DH048', 'TL02', 'EV-TLGD048', 'CONG', 1, 250000, '2026-12-10 09:00:00'),
  ('TLGD049', 'TT013-H2', 'DH049', 'TL02', 'EV-TLGD049', 'CONG', 1, 140000, '2026-12-11 09:00:00'),
  ('TLGD050', 'TT014-H2', 'DH050', 'TL02', 'EV-TLGD050', 'CONG', 1, 200000, '2026-11-01 09:00:00'),
  ('TLGD051', 'TT014-H2', 'DH051', 'TL02', 'EV-TLGD051', 'CONG', 1, 300000, '2026-11-09 09:00:00'),
  ('TLGD052', 'TT014-H2', 'DH052', 'TL02', 'EV-TLGD052', 'CONG', 1, 400000, '2026-12-14 09:00:00'),
  ('TLGD053', 'TT007-H2', 'DH040', 'TL02', 'EV-TLGD053', 'DIEU_CHINH', 0, -100000, '2026-11-08 09:00:00'),
  ('TLGD054', 'TT007-H2', 'DH043', 'TL02', 'EV-TLGD054', 'DIEU_CHINH', -1, -400000, '2026-11-09 09:00:00'),
  ('TLGD055', 'TT002-H2', 'DH061', 'TL02', 'EV-TLGD055', 'CONG', 1, 600000, '2026-12-06 09:00:00'),
  ('TLGD056', 'TT007-H2', 'DH062', 'TL02', 'EV-TLGD056', 'CONG', 1, 450000, '2026-12-13 09:00:00');

-- LichSuXetHang: 5 bản ghi
INSERT INTO `LichSuXetHang` (`maLichSu`, `maThanhTich`, `maQuyDinh`, `maHangCu`, `maHangMoi`, `thoiDiem`, `lyDo`) VALUES
  ('LS001', 'TT012-H1', 'TL01', 'H01', 'H02', '2026-06-15 09:00:00', 'Đạt đồng thời 3 đơn và 1.000.000 đồng'),
  ('LS002', 'TT001-H2', 'TL02', 'H01', 'H02', '2026-11-04 09:00:00', 'Đạt đồng thời 4 đơn và 1.000.000 đồng'),
  ('LS003', 'TT001-H2', 'TL02', 'H02', 'H03', '2026-11-20 09:00:00', 'Đạt đồng thời 20 đơn và 5.000.000 đồng'),
  ('LS004', 'TT002-H2', 'TL02', 'H01', 'H02', '2026-11-26 09:00:00', 'Đạt đồng thời 3 đơn và 1.000.000 đồng'),
  ('LS005', 'TT007-H2', 'TL02', 'H01', 'H02', '2026-11-05 09:00:00', 'Đạt đồng thời 3 đơn và 1.200.000 đồng');

-- QuyDinhHoanXu: 8 bản ghi
INSERT INTO `QuyDinhHoanXu` (`maQuyDinh`, `tenQuyDinh`, `maHang`, `tyLeHoan`, `hanMucToiDa`, `giaTriDonToiThieu`, `ngayBatDau`, `ngayKetThuc`, `trangThai`, `maQuanTriVien`) VALUES
  ('HX01A', 'Hoàn Xu Thành viên - kỳ I', 'H01', 1, 3000, 100000, '2026-01-01 00:00:00', '2026-07-01 00:00:00', 'NGUNG_AP_DUNG', 'QTV002'),
  ('HX02A', 'Hoàn Xu Bạc - kỳ I', 'H02', 2, 6000, 150000, '2026-01-01 00:00:00', '2026-07-01 00:00:00', 'NGUNG_AP_DUNG', 'QTV002'),
  ('HX03A', 'Hoàn Xu Vàng - kỳ I', 'H03', 3, 10000, 200000, '2026-01-01 00:00:00', '2026-07-01 00:00:00', 'NGUNG_AP_DUNG', 'QTV002'),
  ('HX04A', 'Hoàn Xu Kim Cương - kỳ I', 'H04', 5, 20000, 300000, '2026-01-01 00:00:00', '2026-07-01 00:00:00', 'NGUNG_AP_DUNG', 'QTV002'),
  ('HX01B', 'Hoàn Xu Thành viên - kỳ II', 'H01', 1, 3000, 100000, '2026-07-01 00:00:00', NULL, 'DANG_AP_DUNG', 'QTV002'),
  ('HX02B', 'Hoàn Xu Bạc - kỳ II', 'H02', 2, 6000, 150000, '2026-07-01 00:00:00', NULL, 'DANG_AP_DUNG', 'QTV002'),
  ('HX03B', 'Hoàn Xu Vàng - kỳ II', 'H03', 3, 10000, 200000, '2026-07-01 00:00:00', NULL, 'DANG_AP_DUNG', 'QTV002'),
  ('HX04B', 'Hoàn Xu Kim Cương - kỳ II', 'H04', 5, 20000, 300000, '2026-07-01 00:00:00', NULL, 'DANG_AP_DUNG', 'QTV002');

-- YeuCauTraSoat: 9 bản ghi
INSERT INTO `YeuCauTraSoat` (`maTraSoat`, `maThanhVien`, `maDonHang`, `loaiNghiepVu`, `maGiaoDichNguon`, `lyDoTraSoat`, `hinhAnhMinhChung`, `soXuYeuCau`, `ngayGui`, `trangThaiXuLy`, `ngayXuLy`, `ghiChuXuLy`, `maQuanTriVien`) VALUES
  ('TS001', 'TV004', 'DH033', 'HOAN_XU', 'HXGD007', 'Đơn hoàn tất nhưng ví chưa nhận Xu', 'minhchung/TS001.png', 10000, '2026-12-14 09:00:00', 'DA_CHAP_THUAN', '2026-12-15 09:00:00', 'Xác nhận chưa cộng; thực hiện cộng bù', 'QTV002'),
  ('TS002', 'TV003', 'DH031', 'HOAN_XU', 'HXGD005', 'Thắc mắc hạn mức hoàn Xu', 'minhchung/TS002.png', 60000, '2026-12-16 09:00:00', 'CHO_XU_LY', NULL, NULL, 'QTV002'),
  ('TS003', 'TV008', 'DH045', 'HOAN_XU', 'HXGD009', 'Yêu cầu hoàn thêm dù đã nhận đủ', NULL, 1000, '2026-12-12 09:00:00', 'TU_CHOI', '2026-12-13 09:00:00', 'Đã hoàn đúng hạn mức', 'QTV002'),
  ('TS004', 'TV012', 'DH048', 'HOAN_XU', 'HXGD011', 'Chờ ví xác nhận hoàn Xu', NULL, 3000, '2026-12-16 09:00:00', 'CHO_XU_LY', NULL, NULL, NULL),
  ('TS005', 'TV007', 'DH043', 'TICH_LUY', 'TLGD043', 'Thành tích bị giảm do hoàn trả', NULL, NULL, '2026-11-12 09:00:00', 'TU_CHOI', '2026-11-13 09:00:00', 'Thu hồi đúng số đơn và chi tiêu', 'QTV001'),
  ('TS006', 'TV006', 'DH039', 'TICH_LUY', 'TLGD039', 'Có chi tiêu nhưng chưa lên Bạc', NULL, NULL, '2026-12-12 09:00:00', 'TU_CHOI', '2026-12-13 09:00:00', 'Chưa đủ số đơn tối thiểu', 'QTV001'),
  ('TS007', 'TV005', 'DH053', 'TICH_LUY', NULL, 'Cần kiểm tra đơn thuộc nhóm loại trừ', NULL, NULL, '2026-12-15 09:00:00', 'CHO_XU_LY', NULL, NULL, 'QTV001'),
  ('TS008', 'TV003', NULL, 'VOUCHER', 'DV017', 'Đổi voucher chưa có kết quả từ ví Xu', 'minhchung/TS008.png', NULL, '2026-12-16 09:00:00', 'CHO_XU_LY', NULL, NULL, NULL),
  ('TS009', 'TV005', NULL, 'VOUCHER', 'DV012', 'Đổi voucher không thành công', NULL, NULL, '2026-12-12 09:00:00', 'TU_CHOI', '2026-12-13 09:00:00', 'Số dư không đủ, không trừ Xu', 'QTV003');

-- GiaoDichHoanXu: 14 bản ghi
INSERT INTO `GiaoDichHoanXu` (`maGiaoDich`, `maTaiKhoanXu`, `maDonHang`, `maQuyDinh`, `soXuHoan`, `loaiGiaoDich`, `thoiGianGiaoDich`, `trangThaiGiaoDich`, `noiDungGiaoDich`, `maTraSoat`) VALUES
  ('HXGD001', 'XU001', 'DH010', 'HX02B', 5000, 'CONG_HOAN_TAT', '2026-11-05 09:00:00', 'THANH_CONG', 'Tính hoàn Xu theo hạng; theo tỷ lệ', NULL),
  ('HXGD002', 'XU001', 'DH023', 'HX02B', 5000, 'CONG_HOAN_TAT', '2026-11-18 09:00:00', 'THANH_CONG', 'Tính hoàn Xu theo hạng; theo tỷ lệ', NULL),
  ('HXGD003', 'XU003', 'DH029', 'HX04B', 20000, 'CONG_HOAN_TAT', '2026-10-03 09:00:00', 'THANH_CONG', 'Tính hoàn Xu theo hạng; áp dụng hạn mức', NULL),
  ('HXGD004', 'XU003', 'DH030', 'HX04B', 17500, 'CONG_HOAN_TAT', '2026-11-15 09:00:00', 'THANH_CONG', 'Tính hoàn Xu theo hạng; theo tỷ lệ', NULL),
  ('HXGD005', 'XU003', 'DH031', 'HX04B', 20000, 'CONG_HOAN_TAT', '2026-12-09 09:00:00', 'THANH_CONG', 'Tính hoàn Xu theo hạng; áp dụng hạn mức', NULL),
  ('HXGD006', 'XU004', 'DH032', 'HX03B', 7500, 'CONG_HOAN_TAT', '2026-11-08 09:00:00', 'THANH_CONG', 'Tính hoàn Xu theo hạng; theo tỷ lệ', NULL),
  ('HXGD007', 'XU004', 'DH033', 'HX03B', 10000, 'CONG_HOAN_TAT', '2026-12-07 09:00:00', 'THAT_BAI', 'Dịch vụ thanh toán từ chối', NULL),
  ('HXGD008', 'XU008', 'DH044', 'HX02B', 3600, 'CONG_HOAN_TAT', '2026-11-25 09:00:00', 'THANH_CONG', 'Tính hoàn Xu theo hạng; theo tỷ lệ', NULL),
  ('HXGD009', 'XU008', 'DH045', 'HX02B', 6000, 'CONG_HOAN_TAT', '2026-12-05 09:00:00', 'THANH_CONG', 'Tính hoàn Xu theo hạng; áp dụng hạn mức', NULL),
  ('HXGD010', 'XU012', 'DH047', 'HX02B', 3000, 'CONG_HOAN_TAT', '2026-11-19 09:00:00', 'THANH_CONG', 'Tính hoàn Xu theo hạng; theo tỷ lệ', NULL),
  ('HXGD011', 'XU012', 'DH048', 'HX02B', 5000, 'CONG_HOAN_TAT', '2026-12-10 09:00:00', 'CHO_XU_LY', 'Chờ xác nhận từ ví Xu', NULL),
  ('HXGD012', 'XU002', 'DH061', 'HX02B', 6000, 'CONG_HOAN_TAT', '2026-12-06 09:00:00', 'THANH_CONG', 'Tính hoàn Xu theo hạng; áp dụng hạn mức', NULL),
  ('HXGD013', 'XU007', 'DH062', 'HX02B', 6000, 'CONG_HOAN_TAT', '2026-12-13 09:00:00', 'THANH_CONG', 'Tính hoàn Xu theo hạng; áp dụng hạn mức', NULL),
  ('HXGD014', 'XU004', 'DH033', NULL, 10000, 'CONG_BU_TRA_SOAT', '2026-12-15 09:00:00', 'THANH_CONG', 'Cộng bù sau xác minh', 'TS001');

-- Voucher: 16 bản ghi
INSERT INTO `Voucher` (`maVoucher`, `tenVoucher`, `loaiVoucher`, `giaTriGiam`, `xuCanDoi`, `donHangToiThieu`, `ngayBatDau`, `ngayKetThuc`, `soLuongConLai`, `dieuKienApDung`) VALUES
  ('VC01', 'Freeship 15K theo hạng', 'MIEN_PHI_VAN_CHUYEN', 15000, NULL, 99000, '2026-07-01 00:00:00', '2026-12-31 23:59:59', NULL, 'Bạc trở lên; một lần/kỳ tháng'),
  ('VC02', 'Giảm 10% theo hạng', 'GIAM_PHAN_TRAM', 10, NULL, 150000, '2026-07-01 00:00:00', '2026-12-31 23:59:59', NULL, 'Bạc trở lên; một lần/kỳ tháng'),
  ('VC03', 'Ưu đãi Vàng 50K', 'GIAM_TIEN', 50000, NULL, 250000, '2026-07-01 00:00:00', '2026-12-31 23:59:59', NULL, 'Vàng trở lên'),
  ('VC04', 'Ưu đãi Kim Cương 100K', 'GIAM_TIEN', 100000, NULL, 500000, '2026-07-01 00:00:00', '2026-12-31 23:59:59', NULL, 'Kim Cương'),
  ('VC05', 'Voucher hoàn Xu Bạc A', 'HOAN_XU', 2, NULL, 150000, '2026-11-01 00:00:00', '2026-12-31 23:59:59', NULL, 'Bạc trở lên; tỷ lệ theo QuyDinhHoanXu'),
  ('VC06', 'Voucher hoàn Xu Bạc B', 'HOAN_XU', 2, NULL, 150000, '2026-11-01 00:00:00', '2026-12-31 23:59:59', NULL, 'Bạc trở lên; tỷ lệ theo QuyDinhHoanXu'),
  ('VC07', 'Đổi 1000 Xu giảm 20K', 'GIAM_TIEN', 20000, 1000, 150000, '2026-11-01 00:00:00', '2026-12-31 23:59:59', 12, 'Mọi hạng; đổi bằng Xu'),
  ('VC08', 'Đổi 2000 Xu freeship', 'MIEN_PHI_VAN_CHUYEN', 25000, 2000, 200000, '2026-11-01 00:00:00', '2026-12-31 23:59:59', 0, 'Đổi bằng Xu; đã hết suất'),
  ('VC09', 'Đổi 500 Xu giảm 5K tháng 10', 'GIAM_TIEN', 5000, 500, 50000, '2026-10-01 00:00:00', '2026-10-31 23:59:59', 2, 'Đã hết hiệu lực'),
  ('VC10', 'Đổi 500 Xu giảm 10K', 'GIAM_TIEN', 10000, 500, 80000, '2026-12-01 00:00:00', '2026-12-31 23:59:59', 18, 'Đổi bằng Xu'),
  ('VC11', 'Voucher tháng 1 năm sau', 'GIAM_TIEN', 30000, 3000, 200000, '2027-01-01 00:00:00', '2027-01-31 23:59:59', 100, 'Chưa hiệu lực'),
  ('VC12', 'Giảm 15K quyền lợi tháng 10', 'GIAM_TIEN', 15000, NULL, 90000, '2026-10-01 00:00:00', '2026-10-31 23:59:59', NULL, 'Bạc trở lên; đã hết hạn'),
  ('VC14', 'Voucher hoàn Xu Vàng', 'HOAN_XU', 3, NULL, 200000, '2026-11-01 00:00:00', '2026-12-31 23:59:59', NULL, 'Vàng; tỷ lệ theo QuyDinhHoanXu'),
  ('VC15', 'Voucher hoàn Xu Kim Cương A', 'HOAN_XU', 5, NULL, 300000, '2026-10-01 00:00:00', '2026-12-31 23:59:59', NULL, 'Kim Cương; tỷ lệ theo QuyDinhHoanXu'),
  ('VC16', 'Voucher hoàn Xu Kim Cương B', 'HOAN_XU', 5, NULL, 300000, '2026-11-01 00:00:00', '2026-12-31 23:59:59', NULL, 'Kim Cương; tỷ lệ theo QuyDinhHoanXu'),
  ('VC13', 'Đổi 5000 Xu giảm 80K', 'GIAM_TIEN', 80000, 5000, 450000, '2026-12-01 00:00:00', '2026-12-31 23:59:59', 5, 'Chương trình đang tạm dừng');

-- ChuongTrinhKhuyenMai: 11 bản ghi
INSERT INTO `ChuongTrinhKhuyenMai` (`maChuongTrinh`, `tenChuongTrinh`, `loaiUuDai`, `moTa`, `ngayBatDau`, `ngayKetThuc`, `phamViApDung`, `trangThai`, `ngayTao`, `maVoucher`, `soLuongPhanBo`, `soLuongDaCap`, `trangThaiPhanBo`, `maQuanTriVien`) VALUES
  ('CT01', 'Quyền lợi hạng cuối năm', 'VOUCHER', 'Quyền lợi hạng cuối năm', '2026-07-01 00:00:00', '2026-12-31 23:59:59', 'Toàn hệ thống', 'DANG_HOAT_DONG', '2026-06-24 09:00:00', 'VC01', 100, 5, 'DANG_PHAN_BO', 'QTV003'),
  ('CT02', 'Đổi Xu giảm 20K', 'VOUCHER', 'Đổi Xu giảm 20K', '2026-11-01 00:00:00', '2026-12-31 23:59:59', 'Toàn hệ thống', 'DANG_HOAT_DONG', '2026-10-25 09:00:00', 'VC07', 20, 4, 'DANG_PHAN_BO', 'QTV003'),
  ('CT03', 'Đổi Xu freeship giới hạn', 'VOUCHER', 'Đổi Xu freeship giới hạn', '2026-11-01 00:00:00', '2026-12-31 23:59:59', 'Toàn hệ thống', 'DANG_HOAT_DONG', '2026-10-25 09:00:00', 'VC08', 2, 2, 'HET_SUAT', 'QTV003'),
  ('CT04', 'Voucher tháng 10', 'VOUCHER', 'Voucher tháng 10', '2026-10-01 00:00:00', '2026-10-31 23:59:59', 'Toàn hệ thống', 'KET_THUC', '2026-09-24 09:00:00', 'VC12', 50, 4, 'NGUNG_PHAN_BO', 'QTV003'),
  ('CT05', 'Đổi Xu tháng 12', 'VOUCHER', 'Đổi Xu tháng 12', '2026-12-01 00:00:00', '2026-12-31 23:59:59', 'Toàn hệ thống', 'DANG_HOAT_DONG', '2026-11-24 09:00:00', 'VC10', 20, 4, 'DANG_PHAN_BO', 'QTV003'),
  ('CT06', 'Voucher Tết 2027', 'VOUCHER', 'Voucher Tết 2027', '2027-01-01 00:00:00', '2027-01-31 23:59:59', 'Toàn hệ thống', 'CHUA_KICH_HOAT', '2026-12-25 09:00:00', 'VC11', 100, 0, 'CHUA_PHAN_BO', 'QTV003'),
  ('CT07', 'Đổi Xu ưu đãi lớn', 'VOUCHER', 'Đổi Xu ưu đãi lớn', '2026-12-01 00:00:00', '2026-12-31 23:59:59', 'Toàn hệ thống', 'TAM_DUNG', '2026-11-24 09:00:00', 'VC13', 5, 0, 'NGUNG_PHAN_BO', 'QTV003'),
  ('CT08', 'Tích lũy kỳ II', 'TICH_LUY', 'Tích lũy kỳ II', '2026-07-01 00:00:00', '2026-12-31 23:59:59', 'Toàn hệ thống', 'DANG_HOAT_DONG', '2026-06-24 09:00:00', NULL, NULL, NULL, NULL, 'QTV003'),
  ('CT09', 'Hoàn Xu theo hạng cuối năm', 'HOAN_XU', 'Hoàn Xu theo hạng cuối năm', '2026-07-01 00:00:00', '2026-12-31 23:59:59', 'Toàn hệ thống', 'DANG_HOAT_DONG', '2026-06-24 09:00:00', NULL, NULL, NULL, NULL, 'QTV003'),
  ('CT10', 'Hoàn Xu kỳ I', 'HOAN_XU', 'Hoàn Xu kỳ I', '2026-01-01 00:00:00', '2026-06-30 23:59:59', 'Toàn hệ thống', 'KET_THUC', '2025-12-25 09:00:00', NULL, NULL, NULL, NULL, 'QTV003'),
  ('CT11', 'Voucher nháp chưa chọn loại', 'VOUCHER', 'Voucher nháp chưa chọn loại', '2027-01-01 00:00:00', '2027-02-28 23:59:59', 'Toàn hệ thống', 'CHUA_KICH_HOAT', '2026-12-25 09:00:00', NULL, NULL, NULL, NULL, 'QTV003');

-- VoucherThanhVien: 37 bản ghi
INSERT INTO `VoucherThanhVien` (`maVoucherThanhVien`, `maVoucher`, `maThanhVien`, `ngayNhan`, `hinhThucNhan`, `trangThaiSuDung`, `ngaySuDung`, `kyQuyenLoi`, `maDonHang`, `maChuongTrinh`) VALUES
  ('VT001', 'VC05', 'TV001', '2026-11-04 09:00:00', 'THEO_HANG', 'DA_SU_DUNG', '2026-11-05 09:00:00', '2026-11', 'DH010', NULL),
  ('VT002', 'VC06', 'TV001', '2026-11-15 09:00:00', 'THEO_HANG', 'DA_SU_DUNG', '2026-11-18 09:00:00', '2026-11', 'DH023', NULL),
  ('VT003', 'VC15', 'TV003', '2026-10-01 09:00:00', 'THEO_HANG', 'DA_SU_DUNG', '2026-10-03 09:00:00', '2026-10', 'DH029', NULL),
  ('VT004', 'VC16', 'TV003', '2026-11-02 09:00:00', 'THEO_HANG', 'DA_SU_DUNG', '2026-11-15 09:00:00', '2026-11', 'DH030', NULL),
  ('VT005', 'VC15', 'TV003', '2026-12-01 09:00:00', 'THEO_HANG', 'DA_SU_DUNG', '2026-12-09 09:00:00', '2026-12', 'DH031', NULL),
  ('VT006', 'VC14', 'TV004', '2026-11-01 09:00:00', 'THEO_HANG', 'DA_SU_DUNG', '2026-11-08 09:00:00', '2026-11', 'DH032', NULL),
  ('VT007', 'VC14', 'TV004', '2026-12-01 09:00:00', 'THEO_HANG', 'DA_SU_DUNG', '2026-12-07 09:00:00', '2026-12', 'DH033', NULL),
  ('VT008', 'VC05', 'TV008', '2026-11-02 09:00:00', 'THEO_HANG', 'DA_SU_DUNG', '2026-11-25 09:00:00', '2026-11', 'DH044', NULL),
  ('VT009', 'VC06', 'TV008', '2026-12-01 09:00:00', 'THEO_HANG', 'DA_SU_DUNG', '2026-12-05 09:00:00', '2026-12', 'DH045', NULL),
  ('VT010', 'VC05', 'TV012', '2026-11-01 09:00:00', 'THEO_HANG', 'DA_SU_DUNG', '2026-11-19 09:00:00', '2026-11', 'DH047', NULL),
  ('VT011', 'VC06', 'TV012', '2026-12-01 09:00:00', 'THEO_HANG', 'DA_SU_DUNG', '2026-12-10 09:00:00', '2026-12', 'DH048', NULL),
  ('VT012', 'VC05', 'TV002', '2026-12-01 09:00:00', 'THEO_HANG', 'DA_SU_DUNG', '2026-12-06 09:00:00', '2026-12', 'DH061', NULL),
  ('VT013', 'VC06', 'TV007', '2026-12-01 09:00:00', 'THEO_HANG', 'DA_SU_DUNG', '2026-12-13 09:00:00', '2026-12', 'DH062', NULL),
  ('VT014', 'VC01', 'TV003', '2026-10-01 09:00:00', 'THEO_HANG', 'DA_SU_DUNG', '2026-10-03 09:00:00', '2026-10', 'DH029', 'CT01'),
  ('VT015', 'VC01', 'TV004', '2026-11-01 09:00:00', 'THEO_HANG', 'DA_SU_DUNG', '2026-11-08 09:00:00', '2026-11', 'DH032', 'CT01'),
  ('VT016', 'VC01', 'TV008', '2026-12-01 09:00:00', 'THEO_HANG', 'CHUA_SU_DUNG', NULL, '2026-12', NULL, 'CT01'),
  ('VT017', 'VC01', 'TV012', '2026-12-01 09:00:00', 'THEO_HANG', 'CHUA_SU_DUNG', NULL, '2026-12', NULL, 'CT01'),
  ('VT018', 'VC03', 'TV001', '2026-12-01 09:00:00', 'THEO_HANG', 'CHUA_SU_DUNG', NULL, '2026-12', NULL, NULL),
  ('VT019', 'VC04', 'TV003', '2026-12-01 09:00:00', 'THEO_HANG', 'CHUA_SU_DUNG', NULL, '2026-12', NULL, NULL),
  ('VT020', 'VC02', 'TV002', '2026-12-01 09:00:00', 'THEO_HANG', 'CHUA_SU_DUNG', NULL, '2026-12', NULL, NULL),
  ('VT021', 'VC02', 'TV007', '2026-12-01 09:00:00', 'THEO_HANG', 'CHUA_SU_DUNG', NULL, '2026-12', NULL, NULL),
  ('VT022', 'VC12', 'TV003', '2026-10-03 09:00:00', 'THEO_HANG', 'HET_HAN', NULL, '2026-10', NULL, 'CT04'),
  ('VT023', 'VC12', 'TV004', '2026-10-04 09:00:00', 'THEO_HANG', 'HET_HAN', NULL, '2026-10', NULL, 'CT04'),
  ('VT024', 'VC12', 'TV008', '2026-10-05 09:00:00', 'THEO_HANG', 'HET_HAN', NULL, '2026-10', NULL, 'CT04'),
  ('VT025', 'VC12', 'TV012', '2026-10-05 09:00:00', 'THEO_HANG', 'HET_HAN', NULL, '2026-10', NULL, 'CT04'),
  ('VT026', 'VC01', 'TV001', '2026-12-03 09:00:00', 'THEO_HANG', 'CHUA_SU_DUNG', NULL, '2026-12', NULL, 'CT01'),
  ('VT027', 'VC07', 'TV001', '2026-11-10 09:00:00', 'DOI_XU', 'DA_SU_DUNG', '2026-11-12 09:00:00', NULL, 'DH017', 'CT02'),
  ('VT028', 'VC07', 'TV001', '2026-11-23 09:00:00', 'DOI_XU', 'CHUA_SU_DUNG', NULL, NULL, NULL, 'CT02'),
  ('VT029', 'VC08', 'TV003', '2026-11-10 09:00:00', 'DOI_XU', 'CHUA_SU_DUNG', NULL, NULL, NULL, 'CT03'),
  ('VT030', 'VC08', 'TV004', '2026-11-12 09:00:00', 'DOI_XU', 'CHUA_SU_DUNG', NULL, NULL, NULL, 'CT03'),
  ('VT031', 'VC09', 'TV003', '2026-10-05 09:00:00', 'DOI_XU', 'HET_HAN', NULL, NULL, NULL, NULL),
  ('VT032', 'VC07', 'TV003', '2026-12-10 09:00:00', 'DOI_XU', 'CHUA_SU_DUNG', NULL, NULL, NULL, 'CT02'),
  ('VT033', 'VC10', 'TV002', '2026-12-07 09:00:00', 'DOI_XU', 'CHUA_SU_DUNG', NULL, NULL, NULL, 'CT05'),
  ('VT034', 'VC10', 'TV008', '2026-12-06 09:00:00', 'DOI_XU', 'CHUA_SU_DUNG', NULL, NULL, NULL, 'CT05'),
  ('VT035', 'VC10', 'TV007', '2026-12-14 09:00:00', 'DOI_XU', 'CHUA_SU_DUNG', NULL, NULL, NULL, 'CT05'),
  ('VT036', 'VC07', 'TV012', '2026-11-21 09:00:00', 'DOI_XU', 'CHUA_SU_DUNG', NULL, NULL, NULL, 'CT02'),
  ('VT037', 'VC10', 'TV004', '2026-12-16 09:00:00', 'DOI_XU', 'CHUA_SU_DUNG', NULL, NULL, NULL, 'CT05');

-- GiaoDichDoiVoucher: 17 bản ghi
INSERT INTO `GiaoDichDoiVoucher` (`maGiaoDichDoi`, `maThanhVien`, `maVoucher`, `maTaiKhoanXu`, `maVoucherThanhVien`, `soXuQuyDoi`, `thoiGianDoi`, `trangThaiGiaoDich`, `ketQuaTruXu`) VALUES
  ('DV001', 'TV001', 'VC07', 'XU001', 'VT027', 1000, '2026-11-10 09:00:00', 'HOAN_THANH', 'THANH_CONG'),
  ('DV002', 'TV001', 'VC07', 'XU001', 'VT028', 1000, '2026-11-23 09:00:00', 'HOAN_THANH', 'THANH_CONG'),
  ('DV003', 'TV003', 'VC08', 'XU003', 'VT029', 2000, '2026-11-10 09:00:00', 'HOAN_THANH', 'THANH_CONG'),
  ('DV004', 'TV004', 'VC08', 'XU004', 'VT030', 2000, '2026-11-12 09:00:00', 'HOAN_THANH', 'THANH_CONG'),
  ('DV005', 'TV003', 'VC09', 'XU003', 'VT031', 500, '2026-10-05 09:00:00', 'HOAN_THANH', 'THANH_CONG'),
  ('DV006', 'TV003', 'VC07', 'XU003', 'VT032', 1000, '2026-12-10 09:00:00', 'HOAN_THANH', 'THANH_CONG'),
  ('DV007', 'TV002', 'VC10', 'XU002', 'VT033', 500, '2026-12-07 09:00:00', 'HOAN_THANH', 'THANH_CONG'),
  ('DV008', 'TV008', 'VC10', 'XU008', 'VT034', 500, '2026-12-06 09:00:00', 'HOAN_THANH', 'THANH_CONG'),
  ('DV009', 'TV007', 'VC10', 'XU007', 'VT035', 500, '2026-12-14 09:00:00', 'HOAN_THANH', 'THANH_CONG'),
  ('DV010', 'TV012', 'VC07', 'XU012', 'VT036', 1000, '2026-11-21 09:00:00', 'HOAN_THANH', 'THANH_CONG'),
  ('DV011', 'TV004', 'VC10', 'XU004', 'VT037', 500, '2026-12-16 09:00:00', 'HOAN_THANH', 'THANH_CONG'),
  ('DV012', 'TV005', 'VC07', 'XU005', NULL, 1000, '2026-12-11 09:00:00', 'THAT_BAI', 'KHONG_DU_XU'),
  ('DV013', 'TV011', 'VC10', 'XU011', NULL, 500, '2026-12-13 09:00:00', 'THAT_BAI', 'KHONG_DU_XU'),
  ('DV014', 'TV003', 'VC08', 'XU003', NULL, 2000, '2026-12-12 09:00:00', 'THAT_BAI', 'HET_SO_LUONG'),
  ('DV015', 'TV004', 'VC13', 'XU004', NULL, 5000, '2026-12-14 09:00:00', 'THAT_BAI', 'CHUONG_TRINH_TAM_DUNG'),
  ('DV016', 'TV008', 'VC07', 'XU008', NULL, 1000, '2026-12-16 09:00:00', 'CHO_XU_LY', NULL),
  ('DV017', 'TV003', 'VC07', 'XU003', NULL, 1000, '2026-12-16 09:00:00', 'CHO_DOI_SOAT', 'CHUA_XAC_DINH');

COMMIT;

-- Kiểm tra số lượng bản ghi từng bảng
SELECT 'TaiKhoan' AS bang, COUNT(*) AS soBanGhi FROM TaiKhoan
UNION ALL
SELECT 'HangThanhVien' AS bang, COUNT(*) AS soBanGhi FROM HangThanhVien
UNION ALL
SELECT 'ThanhVien' AS bang, COUNT(*) AS soBanGhi FROM ThanhVien
UNION ALL
SELECT 'QuanTriVien' AS bang, COUNT(*) AS soBanGhi FROM QuanTriVien
UNION ALL
SELECT 'TaiKhoanXu' AS bang, COUNT(*) AS soBanGhi FROM TaiKhoanXu
UNION ALL
SELECT 'QuyenLoiThanhVien' AS bang, COUNT(*) AS soBanGhi FROM QuyenLoiThanhVien
UNION ALL
SELECT 'HangQuyenLoi' AS bang, COUNT(*) AS soBanGhi FROM HangQuyenLoi
UNION ALL
SELECT 'DonHang' AS bang, COUNT(*) AS soBanGhi FROM DonHang
UNION ALL
SELECT 'ChuKyTichLuy' AS bang, COUNT(*) AS soBanGhi FROM ChuKyTichLuy
UNION ALL
SELECT 'QuyDinhTichLuy' AS bang, COUNT(*) AS soBanGhi FROM QuyDinhTichLuy
UNION ALL
SELECT 'NguongXetHang' AS bang, COUNT(*) AS soBanGhi FROM NguongXetHang
UNION ALL
SELECT 'QuyDinhLoaiTru' AS bang, COUNT(*) AS soBanGhi FROM QuyDinhLoaiTru
UNION ALL
SELECT 'ThanhTichChuKy' AS bang, COUNT(*) AS soBanGhi FROM ThanhTichChuKy
UNION ALL
SELECT 'GiaoDichTichLuy' AS bang, COUNT(*) AS soBanGhi FROM GiaoDichTichLuy
UNION ALL
SELECT 'LichSuXetHang' AS bang, COUNT(*) AS soBanGhi FROM LichSuXetHang
UNION ALL
SELECT 'QuyDinhHoanXu' AS bang, COUNT(*) AS soBanGhi FROM QuyDinhHoanXu
UNION ALL
SELECT 'YeuCauTraSoat' AS bang, COUNT(*) AS soBanGhi FROM YeuCauTraSoat
UNION ALL
SELECT 'GiaoDichHoanXu' AS bang, COUNT(*) AS soBanGhi FROM GiaoDichHoanXu
UNION ALL
SELECT 'Voucher' AS bang, COUNT(*) AS soBanGhi FROM Voucher
UNION ALL
SELECT 'ChuongTrinhKhuyenMai' AS bang, COUNT(*) AS soBanGhi FROM ChuongTrinhKhuyenMai
UNION ALL
SELECT 'VoucherThanhVien' AS bang, COUNT(*) AS soBanGhi FROM VoucherThanhVien
UNION ALL
SELECT 'GiaoDichDoiVoucher' AS bang, COUNT(*) AS soBanGhi FROM GiaoDichDoiVoucher;
SELECT SUM(soBanGhi) AS tong_thuc_te, 350 AS tong_du_kien FROM (
SELECT 'TaiKhoan' AS bang, COUNT(*) AS soBanGhi FROM TaiKhoan
UNION ALL
SELECT 'HangThanhVien' AS bang, COUNT(*) AS soBanGhi FROM HangThanhVien
UNION ALL
SELECT 'ThanhVien' AS bang, COUNT(*) AS soBanGhi FROM ThanhVien
UNION ALL
SELECT 'QuanTriVien' AS bang, COUNT(*) AS soBanGhi FROM QuanTriVien
UNION ALL
SELECT 'TaiKhoanXu' AS bang, COUNT(*) AS soBanGhi FROM TaiKhoanXu
UNION ALL
SELECT 'QuyenLoiThanhVien' AS bang, COUNT(*) AS soBanGhi FROM QuyenLoiThanhVien
UNION ALL
SELECT 'HangQuyenLoi' AS bang, COUNT(*) AS soBanGhi FROM HangQuyenLoi
UNION ALL
SELECT 'DonHang' AS bang, COUNT(*) AS soBanGhi FROM DonHang
UNION ALL
SELECT 'ChuKyTichLuy' AS bang, COUNT(*) AS soBanGhi FROM ChuKyTichLuy
UNION ALL
SELECT 'QuyDinhTichLuy' AS bang, COUNT(*) AS soBanGhi FROM QuyDinhTichLuy
UNION ALL
SELECT 'NguongXetHang' AS bang, COUNT(*) AS soBanGhi FROM NguongXetHang
UNION ALL
SELECT 'QuyDinhLoaiTru' AS bang, COUNT(*) AS soBanGhi FROM QuyDinhLoaiTru
UNION ALL
SELECT 'ThanhTichChuKy' AS bang, COUNT(*) AS soBanGhi FROM ThanhTichChuKy
UNION ALL
SELECT 'GiaoDichTichLuy' AS bang, COUNT(*) AS soBanGhi FROM GiaoDichTichLuy
UNION ALL
SELECT 'LichSuXetHang' AS bang, COUNT(*) AS soBanGhi FROM LichSuXetHang
UNION ALL
SELECT 'QuyDinhHoanXu' AS bang, COUNT(*) AS soBanGhi FROM QuyDinhHoanXu
UNION ALL
SELECT 'YeuCauTraSoat' AS bang, COUNT(*) AS soBanGhi FROM YeuCauTraSoat
UNION ALL
SELECT 'GiaoDichHoanXu' AS bang, COUNT(*) AS soBanGhi FROM GiaoDichHoanXu
UNION ALL
SELECT 'Voucher' AS bang, COUNT(*) AS soBanGhi FROM Voucher
UNION ALL
SELECT 'ChuongTrinhKhuyenMai' AS bang, COUNT(*) AS soBanGhi FROM ChuongTrinhKhuyenMai
UNION ALL
SELECT 'VoucherThanhVien' AS bang, COUNT(*) AS soBanGhi FROM VoucherThanhVien
UNION ALL
SELECT 'GiaoDichDoiVoucher' AS bang, COUNT(*) AS soBanGhi FROM GiaoDichDoiVoucher
) AS dem;
