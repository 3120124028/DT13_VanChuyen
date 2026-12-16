-- ============================================================================
-- DE TAI 13: PHI VAN CHUYEN VA NGAY GIAO HANG
-- Tep: 01_schema.sql
-- Tac gia: Hoang Thi Nhu Quynh
-- Mo ta: Tao cau truc 7 bang, khoa chinh, khoa ngoai va rang buoc toan ven
-- ============================================================================

-- 1. Xoa cac bang cu neu ton tai (theo thu tu tu bang con den bang cha)
DROP TABLE IF EXISTS nhatkytrangthaidon CASCADE;
DROP TABLE IF EXISTS donvan CASCADE;
DROP TABLE IF EXISTS banggiacuoc CASCADE;
DROP TABLE IF EXISTS ngaynghi CASCADE;
DROP TABLE IF EXISTS loaidichvu CASCADE;
DROP TABLE IF EXISTS vung_giaohang CASCADE;
DROP TABLE IF EXISTS khachhang CASCADE;

-- 2. Tao bang KHACHHANG
CREATE TABLE khachhang (
    ma_kh SERIAL PRIMARY KEY,
    ho_ten VARCHAR(100) NOT NULL,
    so_dien_thoai VARCHAR(15) NOT NULL UNIQUE,
    dia_chi TEXT NOT NULL,
    ngay_tao TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
);

-- 3. Tao bang VUNG_GIAOHANG
CREATE TABLE vung_giaohang (
    ma_vung VARCHAR(10) PRIMARY KEY,
    ten_vung VARCHAR(100) NOT NULL UNIQUE,
    so_ngay_giao_du_kien INT NOT NULL CHECK (so_ngay_giao_du_kien > 0)
);

-- 4. Tao bang LOAIDICHVU
CREATE TABLE loaidichvu (
    ma_dv VARCHAR(10) PRIMARY KEY,
    ten_dv VARCHAR(100) NOT NULL UNIQUE,
    he_so_thoi_gian NUMERIC(3, 2) NOT NULL DEFAULT 1.00 CHECK (he_so_thoi_gian > 0)
);

-- 5. Tao bang BANGGIACUOC (Bieu gia theo vung, loai dich vu va bac khoi luong)
CREATE TABLE banggiacuoc (
    ma_gia SERIAL PRIMARY KEY,
    ma_vung VARCHAR(10) NOT NULL,
    ma_dv VARCHAR(10) NOT NULL,
    khoi_luong_tu NUMERIC(10, 2) NOT NULL CHECK (khoi_luong_tu >= 0),
    khoi_luong_den NUMERIC(10, 2) NOT NULL,
    don_gia NUMERIC(12, 2) NOT NULL CHECK (don_gia > 0),
    CONSTRAINT fk_banggiacuoc_vung FOREIGN KEY (ma_vung) REFERENCES vung_giaohang(ma_vung),
    CONSTRAINT fk_banggiacuoc_dv FOREIGN KEY (ma_dv) REFERENCES loaidichvu(ma_dv),
    CONSTRAINT chk_bac_khoi_luong CHECK (khoi_luong_den > khoi_luong_tu),
    CONSTRAINT uq_banggiacuoc_bac UNIQUE (ma_vung, ma_dv, khoi_luong_tu, khoi_luong_den)
);

-- 6. Tao bang NGAYNGHI (Dung UNIQUE chan trung ngay nghi theo quy dinh do an)
CREATE TABLE ngaynghi (
    ma_ngay_nghi SERIAL PRIMARY KEY,
    ngay_nghi DATE NOT NULL UNIQUE,
    mo_ta VARCHAR(200) NOT NULL
);

-- 7. Tao bang DONVAN
-- Quy uoc trang_thai chung cho toan nhom: 'Cho lay hang', 'Dang giao', 'Da giao', 'Da huy'
CREATE TABLE donvan (
    ma_don SERIAL PRIMARY KEY,
    ma_kh INT NOT NULL,
    ma_vung VARCHAR(10) NOT NULL,
    ma_dv VARCHAR(10) NOT NULL,
    khoi_luong NUMERIC(10, 2) NOT NULL CHECK (khoi_luong > 0),
    ngay_gui DATE NOT NULL DEFAULT CURRENT_DATE,
    ngay_giao_du_kien DATE NOT NULL,
    phi_van_chuyen NUMERIC(12, 2) NOT NULL CHECK (phi_van_chuyen > 0),
    trang_thai VARCHAR(30) NOT NULL DEFAULT 'Cho lay hang',
    CONSTRAINT fk_donvan_khachhang FOREIGN KEY (ma_kh) REFERENCES khachhang(ma_kh),
    CONSTRAINT fk_donvan_vung FOREIGN KEY (ma_vung) REFERENCES vung_giaohang(ma_vung),
    CONSTRAINT fk_donvan_dv FOREIGN KEY (ma_dv) REFERENCES loaidichvu(ma_dv),
    CONSTRAINT chk_donvan_ngay CHECK (ngay_giao_du_kien >= ngay_gui),
    CONSTRAINT chk_donvan_trangthai CHECK (trang_thai IN ('Cho lay hang', 'Dang giao', 'Da giao', 'Da huy'))
);

-- 8. Tao bang NHATKYTRANGTHAIDON (Luu vet thay doi trang thai don hang)
CREATE TABLE nhatkytrangthaidon (
    ma_nhat_ky SERIAL PRIMARY KEY,
    ma_don INT NOT NULL,
    trang_thai_cu VARCHAR(30),
    trang_thai_moi VARCHAR(30) NOT NULL,
    nguoi_thay_doi VARCHAR(50) NOT NULL DEFAULT current_user,
    thoi_diem_thay_doi TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT fk_nhatky_donvan FOREIGN KEY (ma_don) REFERENCES donvan(ma_don) ON DELETE CASCADE
);