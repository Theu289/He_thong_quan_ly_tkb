/* =====================================================================
   QLTKB_FULL.sql - FILE TONG HOP: DDL + Index + DML + Function + Trigger + Procedure
   Chay mot lan trong SSMS (F5) de co day du CSDL kem du lieu mau.
   ===================================================================== */
GO

/* >>>>>>>>>> 01_DDL.sql <<<<<<<<<< */
/* =====================================================================
   01_DDL.sql - Tao CSDL QLThoiKhoaBieu: bang, PK, FK, CHECK, DEFAULT, INDEX
   Chay lai file nay = reset sach toan bo CSDL.
   ===================================================================== */
USE master;
GO
IF DB_ID('QLThoiKhoaBieu') IS NOT NULL
BEGIN
    ALTER DATABASE QLThoiKhoaBieu SET SINGLE_USER WITH ROLLBACK IMMEDIATE;
    DROP DATABASE QLThoiKhoaBieu;
END
GO
CREATE DATABASE QLThoiKhoaBieu;
GO
USE QLThoiKhoaBieu;
GO

/* ---------- 1. KHOA ---------- */
CREATE TABLE Khoa (
    MaKhoa  VARCHAR(10)   NOT NULL,
    TenKhoa NVARCHAR(100) NOT NULL,
    CONSTRAINT PK_Khoa PRIMARY KEY (MaKhoa),
    CONSTRAINT UQ_Khoa_Ten UNIQUE (TenKhoa)
);

/* ---------- 2. NAM HOC ---------- */
CREATE TABLE NamHoc (
    MaNH   VARCHAR(10)  NOT NULL,
    TenNH  NVARCHAR(50) NOT NULL,
    NgayBD DATE NOT NULL,
    NgayKT DATE NOT NULL,
    CONSTRAINT PK_NamHoc PRIMARY KEY (MaNH),
    CONSTRAINT UQ_NamHoc_Ten UNIQUE (TenNH),
    CONSTRAINT CK_NamHoc_Ngay CHECK (NgayKT > NgayBD)
);

/* ---------- 3. HOC KY ---------- */
CREATE TABLE HocKy (
    MaHK   VARCHAR(10)  NOT NULL,
    MaNH   VARCHAR(10)  NOT NULL,
    TenHK  NVARCHAR(30) NOT NULL,
    NgayBD DATE NOT NULL,
    NgayKT DATE NOT NULL,
    CONSTRAINT PK_HocKy PRIMARY KEY (MaHK),
    CONSTRAINT FK_HocKy_NamHoc FOREIGN KEY (MaNH) REFERENCES NamHoc(MaNH),
    CONSTRAINT UQ_HocKy UNIQUE (MaNH, TenHK),
    CONSTRAINT CK_HocKy_Ngay CHECK (NgayKT > NgayBD)
);

/* ---------- 4. GIANG VIEN ---------- */
CREATE TABLE GiangVien (
    MaGV      VARCHAR(10)   NOT NULL,
    HoTen     NVARCHAR(100) NOT NULL,
    Email     VARCHAR(100)  NOT NULL,
    MaKhoa    VARCHAR(10)   NOT NULL,
    TrangThai VARCHAR(10)   NOT NULL CONSTRAINT DF_GV_TrangThai DEFAULT 'DangDay',
    CONSTRAINT PK_GiangVien PRIMARY KEY (MaGV),
    CONSTRAINT UQ_GV_Email UNIQUE (Email),
    CONSTRAINT FK_GV_Khoa FOREIGN KEY (MaKhoa) REFERENCES Khoa(MaKhoa),
    CONSTRAINT CK_GV_TrangThai CHECK (TrangThai IN ('DangDay','Nghi'))
);

/* ---------- 5. MON HOC ---------- */
CREATE TABLE MonHoc (
    MaMon    VARCHAR(10)   NOT NULL,
    TenMon   NVARCHAR(100) NOT NULL,
    SoTinChi INT           NOT NULL,
    SoTiet   INT           NOT NULL,
    MaKhoa   VARCHAR(10)   NOT NULL,
    CONSTRAINT PK_MonHoc PRIMARY KEY (MaMon),
    CONSTRAINT FK_MonHoc_Khoa FOREIGN KEY (MaKhoa) REFERENCES Khoa(MaKhoa),
    CONSTRAINT CK_MonHoc_TinChi CHECK (SoTinChi BETWEEN 1 AND 6),
    CONSTRAINT CK_MonHoc_SoTiet CHECK (SoTiet > 0)
);

/* ---------- 6. LOP HOC PHAN (= phan cong giang day) ---------- */
CREATE TABLE LopHocPhan (
    MaLHP     VARCHAR(15) NOT NULL,
    MaMon     VARCHAR(10) NOT NULL,
    MaHK      VARCHAR(10) NOT NULL,
    MaGV      VARCHAR(10) NOT NULL,
    SiSoToiDa INT         NOT NULL,
    CONSTRAINT PK_LopHocPhan PRIMARY KEY (MaLHP),
    CONSTRAINT FK_LHP_Mon FOREIGN KEY (MaMon) REFERENCES MonHoc(MaMon),
    CONSTRAINT FK_LHP_HK  FOREIGN KEY (MaHK)  REFERENCES HocKy(MaHK),
    CONSTRAINT FK_LHP_GV  FOREIGN KEY (MaGV)  REFERENCES GiangVien(MaGV),
    CONSTRAINT UQ_LHP UNIQUE (MaMon, MaHK, MaGV),
    CONSTRAINT CK_LHP_SiSo CHECK (SiSoToiDa > 0)
);

/* ---------- 7. LOAI PHONG ---------- */
CREATE TABLE LoaiPhong (
    MaLoai  VARCHAR(10)  NOT NULL,
    TenLoai NVARCHAR(50) NOT NULL,
    CONSTRAINT PK_LoaiPhong PRIMARY KEY (MaLoai),
    CONSTRAINT UQ_LoaiPhong_Ten UNIQUE (TenLoai)
);

/* ---------- 8. PHONG HOC ---------- */
CREATE TABLE PhongHoc (
    MaPhong   VARCHAR(10)  NOT NULL,
    TenPhong  NVARCHAR(50) NOT NULL,
    MaLoai    VARCHAR(10)  NOT NULL,
    SucChua   INT          NOT NULL,
    ToaNha    NVARCHAR(20) NOT NULL,
    TrangThai VARCHAR(10)  NOT NULL CONSTRAINT DF_Phong_TrangThai DEFAULT 'HoatDong',
    CONSTRAINT PK_PhongHoc PRIMARY KEY (MaPhong),
    CONSTRAINT FK_Phong_Loai FOREIGN KEY (MaLoai) REFERENCES LoaiPhong(MaLoai),
    CONSTRAINT CK_Phong_SucChua CHECK (SucChua > 0),
    CONSTRAINT CK_Phong_TrangThai CHECK (TrangThai IN ('HoatDong','BaoTri'))
);

/* ---------- 9. THIET BI (danh muc) ---------- */
CREATE TABLE ThietBi (
    MaTB      VARCHAR(10)   NOT NULL,
    TenTB     NVARCHAR(100) NOT NULL,
    DonViTinh NVARCHAR(20)  NOT NULL CONSTRAINT DF_TB_DonVi DEFAULT N'Cái',
    CONSTRAINT PK_ThietBi PRIMARY KEY (MaTB),
    CONSTRAINT UQ_ThietBi_Ten UNIQUE (TenTB)
);

/* ---------- 10. PHONG - THIET BI (N-M) ---------- */
CREATE TABLE PhongThietBi (
    MaPhong   VARCHAR(10) NOT NULL,
    MaTB      VARCHAR(10) NOT NULL,
    SoLuong   INT         NOT NULL,
    TinhTrang VARCHAR(10) NOT NULL CONSTRAINT DF_PTB_TinhTrang DEFAULT 'Tot',
    CONSTRAINT PK_PhongThietBi PRIMARY KEY (MaPhong, MaTB),
    CONSTRAINT FK_PTB_Phong FOREIGN KEY (MaPhong) REFERENCES PhongHoc(MaPhong),
    CONSTRAINT FK_PTB_TB    FOREIGN KEY (MaTB)    REFERENCES ThietBi(MaTB),
    CONSTRAINT CK_PTB_SoLuong CHECK (SoLuong >= 0),
    CONSTRAINT CK_PTB_TinhTrang CHECK (TinhTrang IN ('Tot','Hong','DangSua'))
);

/* ---------- 11. LICH HOC ---------- */
CREATE TABLE LichHoc (
    MaLich    INT IDENTITY(1,1) NOT NULL,
    MaLHP     VARCHAR(15) NOT NULL,
    MaPhong   VARCHAR(10) NOT NULL,
    Ngay      DATE        NOT NULL,
    TietBD    INT         NOT NULL,
    TietKT    INT         NOT NULL,
    TrangThai VARCHAR(10) NOT NULL CONSTRAINT DF_Lich_TrangThai DEFAULT 'DuKien',
    CONSTRAINT PK_LichHoc PRIMARY KEY (MaLich),
    CONSTRAINT FK_Lich_LHP   FOREIGN KEY (MaLHP)   REFERENCES LopHocPhan(MaLHP),
    CONSTRAINT FK_Lich_Phong FOREIGN KEY (MaPhong) REFERENCES PhongHoc(MaPhong),
    CONSTRAINT CK_Lich_TietBD CHECK (TietBD BETWEEN 1 AND 12),
    CONSTRAINT CK_Lich_TietKT CHECK (TietKT BETWEEN 1 AND 12),
    CONSTRAINT CK_Lich_Tiet CHECK (TietKT >= TietBD),
    CONSTRAINT CK_Lich_TrangThai CHECK (TrangThai IN ('DuKien','DaHuy'))
);

/* ---------- 12. NHAT KY LICH (khong FK co chu dich: nhat ky phai song sot khi lich bi xoa) ---------- */
CREATE TABLE NhatKyLich (
    MaLog         INT IDENTITY(1,1) NOT NULL,
    MaLich        INT           NOT NULL,
    MaPhongCu     VARCHAR(10)   NULL,
    NgayCu        DATE          NULL,
    TietBDCu      INT           NULL,
    TietKTCu      INT           NULL,
    HanhDong      NVARCHAR(30)  NOT NULL,
    GhiChu        NVARCHAR(200) NULL,
    ThoiGian      DATETIME2     NOT NULL CONSTRAINT DF_NK_ThoiGian DEFAULT SYSDATETIME(),
    NguoiThucHien NVARCHAR(100) NOT NULL CONSTRAINT DF_NK_Nguoi DEFAULT SUSER_SNAME(),
    CONSTRAINT PK_NhatKyLich PRIMARY KEY (MaLog)
);
GO

/* ---------- CHI MUC (INDEX) ---------- */
-- Kiem tra trung phong, tim phong trong, trang thai phong
CREATE NONCLUSTERED INDEX IX_Lich_Phong_Ngay
    ON LichHoc (MaPhong, Ngay) INCLUDE (TietBD, TietKT, TrangThai);
-- JOIN lich voi lop hoc phan
CREATE NONCLUSTERED INDEX IX_Lich_LHP ON LichHoc (MaLHP);
-- Dem so lop cua giang vien trong hoc ky, kiem tra trung giang vien
CREATE NONCLUSTERED INDEX IX_LHP_GV_HK ON LopHocPhan (MaGV, MaHK);
-- Liet ke giang vien theo khoa
CREATE NONCLUSTERED INDEX IX_GV_Khoa ON GiangVien (MaKhoa);
-- Loc phong theo loai va trang thai
CREATE NONCLUSTERED INDEX IX_PhongHoc_Loai_TT ON PhongHoc (MaLoai, TrangThai);
-- Tra lich su thay doi cua mot buoi hoc
CREATE NONCLUSTERED INDEX IX_NhatKy_Lich ON NhatKyLich (MaLich, ThoiGian);
GO

/* ---------- KIEM TRA ---------- */
SELECT COUNT(*) AS SoBang FROM sys.tables;                 -- phai = 12
SELECT COUNT(*) AS SoChiMuc FROM sys.indexes WHERE name LIKE 'IX[_]%';  -- phai = 6
GO

GO

/* >>>>>>>>>> 02_DML.sql <<<<<<<<<< */
/* =====================================================================
   02_DML.sql - Du lieu mau (chay SAU 01_DDL.sql, TRUOC khi tao trigger)
   Ngay mau: 12/2026 - 01/2027. 2026-12-07 la thu Hai.
   ===================================================================== */
USE QLThoiKhoaBieu;
GO

INSERT Khoa(MaKhoa, TenKhoa) VALUES
('CNTT', N'Công nghệ thông tin'),
('KT',   N'Kinh tế');

INSERT NamHoc(MaNH, TenNH, NgayBD, NgayKT) VALUES
('2026-2027', N'Năm học 2026-2027', '2026-09-01', '2027-08-31');

INSERT HocKy(MaHK, MaNH, TenHK, NgayBD, NgayKT) VALUES
('HK1-26', '2026-2027', N'Học kỳ 1', '2026-09-01', '2027-01-15'),
('HK2-26', '2026-2027', N'Học kỳ 2', '2027-02-01', '2027-06-15');

INSERT GiangVien(MaGV, HoTen, Email, MaKhoa, TrangThai) VALUES
('GV01', N'Nguyễn Văn An',  'an@uni.edu',    'CNTT', 'DangDay'),
('GV02', N'Trần Thị Bình',  'binh@uni.edu',  'CNTT', 'DangDay'),
('GV03', N'Lê Văn Cường',   'cuong@uni.edu', 'KT',   'DangDay'),
('GV04', N'Phạm Thị Dung',  'dung@uni.edu',  'KT',   'Nghi'),      -- test GV nghi viec
('GV05', N'Hoàng Minh Em',  'em@uni.edu',    'CNTT', 'DangDay');

INSERT MonHoc(MaMon, TenMon, SoTinChi, SoTiet, MaKhoa) VALUES
('CSDL', N'Cơ sở dữ liệu',        3, 45, 'CNTT'),
('LTW',  N'Lập trình Web',         3, 45, 'CNTT'),
('CTDL', N'Cấu trúc dữ liệu',      3, 45, 'CNTT'),
('MMT',  N'Mạng máy tính',         3, 45, 'CNTT'),
('ATTT', N'An toàn thông tin',     3, 45, 'CNTT'),
('KTVM', N'Kinh tế vi mô',         3, 45, 'KT');

INSERT LopHocPhan(MaLHP, MaMon, MaHK, MaGV, SiSoToiDa) VALUES
('CSDL-01', 'CSDL', 'HK1-26', 'GV01',  60),
('LTW-01',  'LTW',  'HK1-26', 'GV01',  40),
('CSDL-02', 'CSDL', 'HK1-26', 'GV02',  80),   -- si so 80: chi vua C201/C301
('LTW-02',  'LTW',  'HK1-26', 'GV02',  40),
('KTVM-01', 'KTVM', 'HK1-26', 'GV03', 100),
('CSDL-03', 'CSDL', 'HK2-26', 'GV02',  60);

INSERT LoaiPhong(MaLoai, TenLoai) VALUES
('LT', N'Lý thuyết'),
('MT', N'Phòng máy'),
('HT', N'Hội trường');

INSERT PhongHoc(MaPhong, TenPhong, MaLoai, SucChua, ToaNha, TrangThai) VALUES
('A101', N'Phòng A101',         'LT',  60, N'Nhà A', 'HoatDong'),
('A102', N'Phòng A102',         'LT',  40, N'Nhà A', 'HoatDong'),
('B201', N'Phòng máy B201',     'MT',  50, N'Nhà B', 'HoatDong'),
('C201', N'Hội trường C201',    'HT', 120, N'Nhà C', 'HoatDong'),
('C301', N'Hội trường C301',    'HT', 200, N'Nhà C', 'BaoTri');   -- test bao tri

INSERT ThietBi(MaTB, TenTB, DonViTinh) VALUES
('MC',  N'Máy chiếu', N'Cái'),
('MT',  N'Máy tính',  N'Bộ'),
('DH',  N'Điều hòa',  N'Cái'),
('LOA', N'Loa',       N'Bộ'),
('MIC', N'Micro',     N'Cái');

INSERT PhongThietBi(MaPhong, MaTB, SoLuong, TinhTrang) VALUES
('A101', 'MC',  1, 'Tot'),
('A101', 'DH',  2, 'Tot'),
('A102', 'MC',  1, 'Hong'),
('A102', 'DH',  1, 'Tot'),
('B201', 'MT', 50, 'Tot'),
('B201', 'MC',  1, 'Tot'),
('B201', 'DH',  2, 'Tot'),
('C201', 'MC',  2, 'Tot'),
('C201', 'LOA', 4, 'Tot'),
('C201', 'MIC', 4, 'DangSua'),
('C301', 'LOA', 4, 'Tot');

/* ---- Lich hoc: 4 tuan (bat dau thu Hai 07/12, 14/12, 21/12, 28/12/2026), 7 buoi/tuan ---- */
DECLARE @w INT = 0, @mon DATE;
WHILE @w < 4
BEGIN
    SET @mon = DATEADD(WEEK, @w, '2026-12-07');
    INSERT LichHoc(MaLHP, MaPhong, Ngay, TietBD, TietKT) VALUES
    ('CSDL-01', 'A101', DATEADD(DAY, 0, @mon), 1, 3),   -- Thu 2
    ('KTVM-01', 'C201', DATEADD(DAY, 0, @mon), 4, 6),
    ('LTW-01',  'B201', DATEADD(DAY, 1, @mon), 7, 9),   -- Thu 3
    ('CSDL-02', 'C201', DATEADD(DAY, 2, @mon), 1, 3),   -- Thu 4
    ('CSDL-01', 'A101', DATEADD(DAY, 2, @mon), 4, 6),
    ('KTVM-01', 'C201', DATEADD(DAY, 3, @mon), 1, 3),   -- Thu 5
    ('LTW-02',  'A102', DATEADD(DAY, 4, @mon), 1, 3);   -- Thu 6
    SET @w += 1;
END

-- 1 buoi da huy (khong tinh vao xung dot)
INSERT LichHoc(MaLHP, MaPhong, Ngay, TietBD, TietKT, TrangThai)
VALUES ('LTW-01', 'B201', '2026-12-04', 7, 9, 'DaHuy');

-- Nhat ky ban dau cho moi buoi da co
INSERT NhatKyLich(MaLich, HanhDong, GhiChu)
SELECT MaLich, N'Xếp lịch mới', N'Dữ liệu mẫu' FROM LichHoc;
GO

/* ---- KIEM TRA SO DONG ---- */
SELECT 'Khoa' AS Bang, COUNT(*) AS SoDong FROM Khoa UNION ALL
SELECT 'NamHoc', COUNT(*) FROM NamHoc UNION ALL
SELECT 'HocKy', COUNT(*) FROM HocKy UNION ALL
SELECT 'GiangVien', COUNT(*) FROM GiangVien UNION ALL
SELECT 'MonHoc', COUNT(*) FROM MonHoc UNION ALL
SELECT 'LopHocPhan', COUNT(*) FROM LopHocPhan UNION ALL
SELECT 'LoaiPhong', COUNT(*) FROM LoaiPhong UNION ALL
SELECT 'PhongHoc', COUNT(*) FROM PhongHoc UNION ALL
SELECT 'ThietBi', COUNT(*) FROM ThietBi UNION ALL
SELECT 'PhongThietBi', COUNT(*) FROM PhongThietBi UNION ALL
SELECT 'LichHoc', COUNT(*) FROM LichHoc UNION ALL
SELECT 'NhatKyLich', COUNT(*) FROM NhatKyLich;
GO

GO

/* >>>>>>>>>> 03_Functions.sql <<<<<<<<<< */
/* =====================================================================
   03_Functions.sql - 5 ham + 1 view (chay sau 02_DML.sql)
   ===================================================================== */
USE QLThoiKhoaBieu;
GO

/* 3.1 Trang thai phong tai 1 ngay/tiet: Bao tri / Dang su dung / Trong
       (Trong - Dang su dung duoc TINH tu LichHoc, khong luu cung) */
CREATE FUNCTION dbo.fn_TrangThaiPhong (@MaPhong VARCHAR(10), @Ngay DATE, @Tiet INT)
RETURNS NVARCHAR(20)
AS
BEGIN
    DECLARE @kq NVARCHAR(20);
    IF EXISTS (SELECT 1 FROM PhongHoc WHERE MaPhong = @MaPhong AND TrangThai = 'BaoTri')
        SET @kq = N'Bảo trì';
    ELSE IF EXISTS (SELECT 1 FROM LichHoc
                    WHERE MaPhong = @MaPhong AND Ngay = @Ngay AND TrangThai = 'DuKien'
                      AND @Tiet BETWEEN TietBD AND TietKT)
        SET @kq = N'Đang sử dụng';
    ELSE
        SET @kq = N'Trống';
    RETURN @kq;
END;
GO

/* 3.2 Inline TVF: phong dang hoat dong, du cho, khong trung lich trong khoang tiet */
CREATE FUNCTION dbo.fn_TimPhongTrong
    (@Ngay DATE, @TietBD INT, @TietKT INT, @SoCho INT, @MaLoai VARCHAR(10) = NULL)
RETURNS TABLE
AS
RETURN
(
    SELECT p.MaPhong, p.TenPhong, p.MaLoai, p.SucChua, p.ToaNha
    FROM PhongHoc p
    WHERE p.TrangThai = 'HoatDong'
      AND p.SucChua >= @SoCho
      AND (@MaLoai IS NULL OR p.MaLoai = @MaLoai)
      AND NOT EXISTS (SELECT 1 FROM LichHoc l
                      WHERE l.MaPhong = p.MaPhong AND l.Ngay = @Ngay AND l.TrangThai = 'DuKien'
                        AND l.TietBD <= @TietKT AND l.TietKT >= @TietBD)
);
GO

/* 3.3 Tong so tiet giang vien da duoc xep trong hoc ky (khong tinh lich huy) */
CREATE FUNCTION dbo.fn_SoTietGiangDay (@MaGV VARCHAR(10), @MaHK VARCHAR(10))
RETURNS INT
AS
BEGIN
    RETURN ISNULL((SELECT SUM(l.TietKT - l.TietBD + 1)
                   FROM LichHoc l
                   JOIN LopHocPhan h ON h.MaLHP = l.MaLHP
                   WHERE h.MaGV = @MaGV AND h.MaHK = @MaHK AND l.TrangThai = 'DuKien'), 0);
END;
GO

/* 3.4 Ty le su dung phong (%) = so tiet da xep / (so ngay x 12 tiet) */
CREATE FUNCTION dbo.fn_TyLeSuDungPhong (@MaPhong VARCHAR(10), @TuNgay DATE, @DenNgay DATE)
RETURNS DECIMAL(5,2)
AS
BEGIN
    DECLARE @dung INT, @tong INT;
    SET @tong = (DATEDIFF(DAY, @TuNgay, @DenNgay) + 1) * 12;
    SELECT @dung = ISNULL(SUM(TietKT - TietBD + 1), 0)
    FROM LichHoc
    WHERE MaPhong = @MaPhong AND Ngay BETWEEN @TuNgay AND @DenNgay AND TrangThai = 'DuKien';
    RETURN CASE WHEN @tong <= 0 THEN 0 ELSE CAST(@dung * 100.0 / @tong AS DECIMAL(5,2)) END;
END;
GO

/* 3.5 Inline TVF: thiet bi di kem mot phong */
CREATE FUNCTION dbo.fn_ThietBiPhong (@MaPhong VARCHAR(10))
RETURNS TABLE
AS
RETURN
(
    SELECT t.MaTB, t.TenTB, pt.SoLuong, t.DonViTinh, pt.TinhTrang
    FROM PhongThietBi pt
    JOIN ThietBi t ON t.MaTB = pt.MaTB
    WHERE pt.MaPhong = @MaPhong
);
GO

/* 3.6 Doi gio thuc sang tiet: tiet 1-6 tu 07:00, tiet 7-12 tu 13:00, moi tiet 50 phut */
CREATE FUNCTION dbo.fn_TietHienTai (@Gio TIME)
RETURNS INT
AS
BEGIN
    DECLARE @tiet INT = NULL;
    IF @Gio >= CAST('07:00' AS TIME) AND @Gio < CAST('12:00' AS TIME)
        SET @tiet = DATEDIFF(MINUTE, CAST('07:00' AS TIME), @Gio) / 50 + 1;
    ELSE IF @Gio >= CAST('13:00' AS TIME) AND @Gio < CAST('18:00' AS TIME)
        SET @tiet = DATEDIFF(MINUTE, CAST('13:00' AS TIME), @Gio) / 50 + 7;
    RETURN @tiet;
END;
GO

/* 3.7 View: trang thai tung phong NGAY LUC NAY */
CREATE VIEW dbo.vw_TrangThaiPhongHienTai
AS
SELECT p.MaPhong, p.TenPhong, p.ToaNha, p.SucChua,
       dbo.fn_TrangThaiPhong(p.MaPhong,
                             CAST(GETDATE() AS DATE),
                             dbo.fn_TietHienTai(CAST(GETDATE() AS TIME))) AS TrangThaiHienTai
FROM PhongHoc p;
GO

/* ---- Thu nhanh ---- */
SELECT dbo.fn_TrangThaiPhong('A101', '2026-12-07', 2) AS A101_T2;   -- Dang su dung
SELECT dbo.fn_TrangThaiPhong('A101', '2026-12-07', 8) AS A101_T8;   -- Trong
SELECT dbo.fn_TrangThaiPhong('C301', '2026-12-07', 2) AS C301;      -- Bao tri
SELECT * FROM dbo.fn_TimPhongTrong('2026-12-07', 1, 3, 45, NULL);   -- B201, C201
GO

GO

/* >>>>>>>>>> 04_Triggers.sql <<<<<<<<<< */
/* =====================================================================
   04_Triggers.sql - 4 trigger kiem soat toan ven nghiep vu cheo bang
   Tat ca viet theo kieu set-based (xu ly nhieu dong trong inserted).
   ===================================================================== */
USE QLThoiKhoaBieu;
GO

/* 4.1 Chan lich sai: ngoai hoc ky / bao tri / suc chua / trung phong / trung giang vien */
CREATE TRIGGER trg_LichHoc_KiemTra ON LichHoc
AFTER INSERT, UPDATE
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @msg NVARCHAR(200) = NULL, @num INT = 0;

    IF EXISTS (SELECT 1 FROM inserted i
               JOIN LopHocPhan h ON h.MaLHP = i.MaLHP
               JOIN HocKy k ON k.MaHK = h.MaHK
               WHERE i.TrangThai = 'DuKien' AND i.Ngay NOT BETWEEN k.NgayBD AND k.NgayKT)
    BEGIN SET @num = 50015; SET @msg = N'Ngày học nằm ngoài thời gian của học kỳ.'; END

    ELSE IF EXISTS (SELECT 1 FROM inserted i
                    JOIN PhongHoc p ON p.MaPhong = i.MaPhong
                    WHERE i.TrangThai = 'DuKien' AND p.TrangThai = 'BaoTri')
    BEGIN SET @num = 50013; SET @msg = N'Phòng đang bảo trì, không thể xếp lịch.'; END

    ELSE IF EXISTS (SELECT 1 FROM inserted i
                    JOIN PhongHoc p ON p.MaPhong = i.MaPhong
                    JOIN LopHocPhan h ON h.MaLHP = i.MaLHP
                    WHERE i.TrangThai = 'DuKien' AND p.SucChua < h.SiSoToiDa)
    BEGIN SET @num = 50014; SET @msg = N'Sức chứa phòng nhỏ hơn sĩ số lớp học phần.'; END

    ELSE IF EXISTS (SELECT 1 FROM inserted i
                    JOIN LichHoc l ON l.MaPhong = i.MaPhong AND l.Ngay = i.Ngay
                                  AND l.MaLich <> i.MaLich AND l.TrangThai = 'DuKien'
                                  AND l.TietBD <= i.TietKT AND l.TietKT >= i.TietBD
                    WHERE i.TrangThai = 'DuKien')
    BEGIN SET @num = 50011; SET @msg = N'Phòng đã có lịch trùng thời gian.'; END

    ELSE IF EXISTS (SELECT 1 FROM inserted i
                    JOIN LopHocPhan hi ON hi.MaLHP = i.MaLHP
                    JOIN LichHoc l ON l.Ngay = i.Ngay AND l.MaLich <> i.MaLich
                                  AND l.TrangThai = 'DuKien'
                                  AND l.TietBD <= i.TietKT AND l.TietKT >= i.TietBD
                    JOIN LopHocPhan hl ON hl.MaLHP = l.MaLHP AND hl.MaGV = hi.MaGV
                    WHERE i.TrangThai = 'DuKien')
    BEGIN SET @num = 50012; SET @msg = N'Giảng viên đã có lịch dạy trùng thời gian.'; END

    IF @msg IS NOT NULL
    BEGIN
        IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
        THROW @num, @msg, 1;
    END
END;
GO

/* 4.2 Khong chuyen phong sang Bao tri neu con lich sap toi */
CREATE TRIGGER trg_PhongHoc_BaoTri ON PhongHoc
AFTER UPDATE
AS
BEGIN
    SET NOCOUNT ON;
    IF EXISTS (SELECT 1
               FROM inserted i
               JOIN deleted d ON d.MaPhong = i.MaPhong
               WHERE i.TrangThai = 'BaoTri' AND d.TrangThai <> 'BaoTri'
                 AND EXISTS (SELECT 1 FROM LichHoc l
                             WHERE l.MaPhong = i.MaPhong AND l.TrangThai = 'DuKien'
                               AND l.Ngay >= CAST(GETDATE() AS DATE)))
    BEGIN
        IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
        THROW 50002, N'Phòng còn lịch học sắp tới, hãy dời hoặc hủy lịch trước khi bảo trì.', 1;
    END
END;
GO

/* 4.3 Khong phan cong giang vien da nghi viec */
CREATE TRIGGER trg_LopHocPhan_GV ON LopHocPhan
AFTER INSERT, UPDATE
AS
BEGIN
    SET NOCOUNT ON;
    IF EXISTS (SELECT 1 FROM inserted i
               JOIN GiangVien g ON g.MaGV = i.MaGV
               WHERE g.TrangThai = 'Nghi')
    BEGIN
        IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
        THROW 50003, N'Giảng viên đã nghỉ việc, không thể phân công giảng dạy.', 1;
    END
END;
GO

/* 4.4 Hoc ky phai nam trong nam hoc */
CREATE TRIGGER trg_HocKy_TrongNamHoc ON HocKy
AFTER INSERT, UPDATE
AS
BEGIN
    SET NOCOUNT ON;
    IF EXISTS (SELECT 1 FROM inserted i
               JOIN NamHoc n ON n.MaNH = i.MaNH
               WHERE i.NgayBD < n.NgayBD OR i.NgayKT > n.NgayKT)
    BEGIN
        IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
        THROW 50004, N'Học kỳ phải nằm trong khoảng thời gian của năm học.', 1;
    END
END;
GO

GO

/* >>>>>>>>>> 05_Procedures.sql <<<<<<<<<< */
/* =====================================================================
   05_Procedures.sql - 9 stored procedure
   Mau chung cho thao tac tu 2 bang tro len:
   SET XACT_ABORT ON -> BEGIN TRY -> BEGIN TRAN -> ... -> COMMIT
   -> CATCH: IF @@TRANCOUNT > 0 ROLLBACK; THROW;
   ===================================================================== */
USE QLThoiKhoaBieu;
GO

/* 5.1 Phan cong giang day (gioi han 4 lop hoc phan / giang vien / hoc ky) */
CREATE PROCEDURE dbo.sp_PhanCongGiangDay
    @MaLHP VARCHAR(15), @MaMon VARCHAR(10), @MaHK VARCHAR(10),
    @MaGV VARCHAR(10), @SiSoToiDa INT
AS
BEGIN
    SET NOCOUNT ON; SET XACT_ABORT ON;
    BEGIN TRY
        IF (SELECT COUNT(*) FROM LopHocPhan WHERE MaGV = @MaGV AND MaHK = @MaHK) >= 4
            THROW 51001, N'Giảng viên đã nhận tối đa 4 lớp học phần trong học kỳ.', 1;

        INSERT LopHocPhan(MaLHP, MaMon, MaHK, MaGV, SiSoToiDa)
        VALUES (@MaLHP, @MaMon, @MaHK, @MaGV, @SiSoToiDa);   -- trigger 4.3 kiem tra GV nghi
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0 ROLLBACK;
        THROW;
    END CATCH
END;
GO

/* 5.2 Xep 1 buoi hoc: ghi LichHoc + NhatKyLich trong 1 giao dich */
CREATE PROCEDURE dbo.sp_XepLich
    @MaLHP VARCHAR(15), @MaPhong VARCHAR(10),
    @Ngay DATE, @TietBD INT, @TietKT INT
AS
BEGIN
    SET NOCOUNT ON; SET XACT_ABORT ON;
    DECLARE @id INT;
    BEGIN TRY
        BEGIN TRAN;
            INSERT LichHoc(MaLHP, MaPhong, Ngay, TietBD, TietKT)
            VALUES (@MaLHP, @MaPhong, @Ngay, @TietBD, @TietKT);   -- trigger 4.1 kiem tra xung dot
            SET @id = SCOPE_IDENTITY();

            INSERT NhatKyLich(MaLich, HanhDong, GhiChu)
            VALUES (@id, N'Xếp lịch mới',
                    N'Phòng ' + @MaPhong + N', tiết ' + CAST(@TietBD AS NVARCHAR(2))
                    + N'-' + CAST(@TietKT AS NVARCHAR(2)));
        COMMIT;
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0 ROLLBACK;
        THROW;
    END CATCH
END;
GO

/* 5.3 Xep lich lap hang tuan: loi o bat ky tuan nao thi huy TAT CA */
CREATE PROCEDURE dbo.sp_XepLichLapTuan
    @MaLHP VARCHAR(15), @MaPhong VARCHAR(10), @NgayDau DATE,
    @SoTuan INT, @TietBD INT, @TietKT INT
AS
BEGIN
    SET NOCOUNT ON; SET XACT_ABORT ON;
    DECLARE @i INT = 0, @ngay DATE, @id INT;
    BEGIN TRY
        IF @SoTuan < 1 OR @SoTuan > 20
            THROW 51004, N'Số tuần phải từ 1 đến 20.', 1;

        BEGIN TRAN;
            WHILE @i < @SoTuan
            BEGIN
                SET @ngay = DATEADD(WEEK, @i, @NgayDau);

                INSERT LichHoc(MaLHP, MaPhong, Ngay, TietBD, TietKT)
                VALUES (@MaLHP, @MaPhong, @ngay, @TietBD, @TietKT);
                SET @id = SCOPE_IDENTITY();

                INSERT NhatKyLich(MaLich, HanhDong, GhiChu)
                VALUES (@id, N'Xếp lịch lặp tuần', N'Tuần thứ ' + CAST(@i + 1 AS NVARCHAR(3)));

                SET @i += 1;
            END
        COMMIT;
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0 ROLLBACK;
        THROW;
    END CATCH
END;
GO

/* 5.4 Doi phong cho 1 buoi hoc: ghi nhat ky gia tri cu + cap nhat lich */
CREATE PROCEDURE dbo.sp_DoiPhong @MaLich INT, @MaPhongMoi VARCHAR(10)
AS
BEGIN
    SET NOCOUNT ON; SET XACT_ABORT ON;
    DECLARE @tt VARCHAR(10), @phongCu VARCHAR(10);
    BEGIN TRY
        SELECT @tt = TrangThai, @phongCu = MaPhong FROM LichHoc WHERE MaLich = @MaLich;

        IF @tt IS NULL
            THROW 51002, N'Không tồn tại buổi học này.', 1;
        IF @tt = 'DaHuy'
            THROW 51005, N'Buổi học đã hủy, không thể đổi phòng.', 1;

        BEGIN TRAN;
            INSERT NhatKyLich(MaLich, MaPhongCu, NgayCu, TietBDCu, TietKTCu, HanhDong, GhiChu)
            SELECT MaLich, MaPhong, Ngay, TietBD, TietKT, N'Đổi phòng',
                   @phongCu + N' -> ' + @MaPhongMoi
            FROM LichHoc WHERE MaLich = @MaLich;

            UPDATE LichHoc SET MaPhong = @MaPhongMoi WHERE MaLich = @MaLich;  -- trigger 4.1
        COMMIT;
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0 ROLLBACK;
        THROW;
    END CATCH
END;
GO

/* 5.5 Huy 1 buoi hoc: doi trang thai + ghi nhat ky */
CREATE PROCEDURE dbo.sp_HuyLich @MaLich INT, @LyDo NVARCHAR(200) = NULL
AS
BEGIN
    SET NOCOUNT ON; SET XACT_ABORT ON;
    DECLARE @tt VARCHAR(10);
    BEGIN TRY
        SELECT @tt = TrangThai FROM LichHoc WHERE MaLich = @MaLich;

        IF @tt IS NULL
            THROW 51002, N'Không tồn tại buổi học này.', 1;
        IF @tt = 'DaHuy'
            THROW 51006, N'Buổi học đã được hủy trước đó.', 1;

        BEGIN TRAN;
            INSERT NhatKyLich(MaLich, MaPhongCu, NgayCu, TietBDCu, TietKTCu, HanhDong, GhiChu)
            SELECT MaLich, MaPhong, Ngay, TietBD, TietKT, N'Hủy lịch', @LyDo
            FROM LichHoc WHERE MaLich = @MaLich;

            UPDATE LichHoc SET TrangThai = 'DaHuy' WHERE MaLich = @MaLich;
        COMMIT;
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0 ROLLBACK;
        THROW;
    END CATCH
END;
GO

/* 5.6 Dieu chuyen thiet bi giua 2 phong: tru phong nguon, cong phong dich */
CREATE PROCEDURE dbo.sp_ChuyenThietBi
    @TuPhong VARCHAR(10), @DenPhong VARCHAR(10), @MaTB VARCHAR(10), @SoLuong INT
AS
BEGIN
    SET NOCOUNT ON; SET XACT_ABORT ON;
    BEGIN TRY
        IF @SoLuong <= 0
            THROW 51007, N'Số lượng chuyển phải lớn hơn 0.', 1;
        IF @TuPhong = @DenPhong
            THROW 51008, N'Phòng nguồn và phòng đích phải khác nhau.', 1;

        BEGIN TRAN;
            UPDATE PhongThietBi SET SoLuong = SoLuong - @SoLuong
            WHERE MaPhong = @TuPhong AND MaTB = @MaTB AND SoLuong >= @SoLuong;
            IF @@ROWCOUNT = 0
                THROW 51003, N'Phòng nguồn không đủ thiết bị để chuyển.', 1;

            MERGE PhongThietBi AS t
            USING (SELECT @DenPhong AS MaPhong, @MaTB AS MaTB) AS s
               ON t.MaPhong = s.MaPhong AND t.MaTB = s.MaTB
            WHEN MATCHED THEN
                UPDATE SET SoLuong = t.SoLuong + @SoLuong
            WHEN NOT MATCHED THEN
                INSERT (MaPhong, MaTB, SoLuong) VALUES (s.MaPhong, s.MaTB, @SoLuong);
        COMMIT;
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0 ROLLBACK;
        THROW;
    END CATCH
END;
GO

/* 5.7 Bao cao su dung phong va so thiet bi tot */
CREATE PROCEDURE dbo.sp_BaoCaoSuDungPhong @TuNgay DATE, @DenNgay DATE
AS
BEGIN
    SET NOCOUNT ON;
    SELECT p.MaPhong, p.TenPhong, p.TrangThai,
           dbo.fn_TyLeSuDungPhong(p.MaPhong, @TuNgay, @DenNgay) AS TyLeSuDung_Pct,
           ISNULL((SELECT SUM(SoLuong) FROM PhongThietBi
                   WHERE MaPhong = p.MaPhong AND TinhTrang = 'Tot'), 0) AS SoThietBiTot
    FROM PhongHoc p
    ORDER BY TyLeSuDung_Pct DESC, p.MaPhong;
END;
GO

/* 5.8 Tim phong trong theo ngay, tiet, si so, loai phong */
CREATE PROCEDURE dbo.sp_TimPhongTrong
    @Ngay DATE, @TietBD INT, @TietKT INT, @SoCho INT, @MaLoai VARCHAR(10) = NULL
AS
BEGIN
    SET NOCOUNT ON;
    SELECT * FROM dbo.fn_TimPhongTrong(@Ngay, @TietBD, @TietKT, @SoCho, @MaLoai)
    ORDER BY SucChua;
END;
GO

/* 5.9 Bao cao tai giang day theo hoc ky */
CREATE PROCEDURE dbo.sp_BaoCaoTaiGiangDay @MaHK VARCHAR(10)
AS
BEGIN
    SET NOCOUNT ON;
    SELECT g.MaGV, g.HoTen, k.TenKhoa, g.TrangThai,
           COUNT(h.MaLHP) AS SoLopHocPhan,
           dbo.fn_SoTietGiangDay(g.MaGV, @MaHK) AS SoTietDaXep
    FROM GiangVien g
    JOIN Khoa k ON k.MaKhoa = g.MaKhoa
    LEFT JOIN LopHocPhan h ON h.MaGV = g.MaGV AND h.MaHK = @MaHK
    GROUP BY g.MaGV, g.HoTen, k.TenKhoa, g.TrangThai
    ORDER BY SoTietDaXep DESC, g.MaGV;
END;
GO

GO
