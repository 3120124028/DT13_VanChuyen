-- ============================================================================
-- DE TAI 13: PHI VAN CHUYEN VA NGAY GIAO HANG
-- Tep: 02_data.sql
-- Tac gia: Phan Thi Cam Tu
-- Mo ta: Nhap du lieu danh muc nen (>= 20 dong danh muc) phuc vu he thong
-- ============================================================================

-- 1. Du lieu bang VUNG_GIAOHANG (5 dong)
INSERT INTO vung_giaohang (ma_vung, ten_vung, so_ngay_giao_du_kien) VALUES
('V1', 'Noi thanh', 1),
('V2', 'Ngoai thanh', 2),
('V3', 'Noi tinh lan can', 3),
('V4', 'Noi mien', 4),
('V5', 'Lien mien', 6);

-- 2. Du lieu bang LOAIDICHVU (3 dong)
INSERT INTO loaidichvu (ma_dv, ten_dv, he_so_thoi_gian) VALUES
('TK', 'Tiet kiem', 1.00),
('NH', 'Chuyen phat nhanh', 0.70),
('HT', 'Hoa toc', 0.50);

-- 3. Du lieu bang NGAYNGHI (14 dong - bao gom nghi le lien tiep va nghi bu nam 2026)
INSERT INTO ngaynghi (ngay_nghi, mo_ta) VALUES
('2026-01-01', 'Tet Duong lich'),
('2026-01-02', 'Nghi bu Tet Duong lich'),
('2026-02-16', '29 Tet Nguyen Dan'),
('2026-02-17', 'Mung 1 Tet Nguyen Dan'),
('2026-02-18', 'Mung 2 Tet Nguyen Dan'),
('2026-02-19', 'Mung 3 Tet Nguyen Dan'),
('2026-02-20', 'Mung 4 Tet Nguyen Dan'),
('2026-04-26', 'Gio To Hung Vuong (10/3 Am lich)'),
('2026-04-27', 'Nghi bu Gio To Hung Vuong'),
('2026-04-30', 'Ngay Giai phong mien Nam'),
('2026-05-01', 'Ngay Quoc te Lao dong'),
('2026-09-02', 'Ngay Quoc khanh'),
('2026-09-03', 'Nghi lien ke Quoc khanh'),
('2026-12-25', 'Nghi bao tri he thong cuoi nam');

-- 4. Du lieu bang KHACHHANG (6 dong)
INSERT INTO khachhang (ho_ten, so_dien_thoai, dia_chi) VALUES
('Nguyen Minh Anh', '0905111222', '123 Le Duan, Hai Chau, Da Nang'),
('Tran Quoc Bao', '0905333444', '45 Nguyen Luong Bang, Lien Chieu, Da Nang'),
('Le Thi Thu Ha', '0914555666', '78 Nguyen Hue, Quan 1, TP. Ho Chi Minh'),
('Pham Hoang Nam', '0988777888', '12 Xuan Thuy, Cau Giay, Ha Noi'),
('Vo Ngoc Tram', '0935999000', '90 Le Van Hien, Ngu Hanh Son, Da Nang'),
('Dang Hoang Phuc', '0977123456', '56 Tran Phu, Nha Trang, Khanh Hoa');

-- 5. Du lieu bang BANGGIACUOC (20 dong)
INSERT INTO banggiacuoc (ma_vung, ma_dv, khoi_luong_tu, khoi_luong_den, don_gia) VALUES
('V1', 'TK', 0.00, 2.00, 15000),
('V1', 'TK', 2.00, 5.00, 22000),
('V1', 'TK', 5.00, 50.00, 35000),
('V1', 'NH', 0.00, 2.00, 25000),
('V1', 'NH', 2.00, 50.00, 40000),
('V1', 'HT', 0.00, 50.00, 55000),
('V2', 'TK', 0.00, 2.00, 20000),
('V2', 'TK', 2.00, 50.00, 35000),
('V2', 'NH', 0.00, 50.00, 45000),
('V2', 'HT', 0.00, 50.00, 70000),
('V3', 'TK', 0.00, 50.00, 30000),
('V3', 'NH', 0.00, 50.00, 50000),
('V3', 'HT', 0.00, 50.00, 85000),
('V4', 'TK', 0.00, 50.00, 35000),
('V4', 'NH', 0.00, 50.00, 60000),
('V4', 'HT', 0.00, 50.00, 110000),
('V5', 'TK', 0.00, 2.00, 40000),
('V5', 'TK', 2.00, 50.00, 60000),
('V5', 'NH', 0.00, 50.00, 80000),
('V5', 'HT', 0.00, 50.00, 150000);
