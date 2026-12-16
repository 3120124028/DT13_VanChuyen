-- ============================================================================
-- KIEM THU TRIGGER 2 (trg_chan_xoa_donvan)
-- Tac gia: Nguyen Huy Tuan
-- ============================================================================

-- Ca 1 (Hop le): Xoa don van co trang thai 'Cho lay hang' -> Thanh cong
-- Gia su don_van co ma_don = 9991 dang o trang thai 'Cho lay hang'
DELETE FROM donvan WHERE ma_don = 9991;
-- Ket qua mong doi: Xoa thanh cong 1 dong (DELETE 1).

-- Ca 2 (Vi pham): Xoa don van co trang thai 'Dang giao' hoac 'Da giao' -> Bi chan
-- Gia su don_van co ma_don = 9992 dang o trang thai 'Da giao'
DELETE FROM donvan WHERE ma_don = 9992;
-- Ket qua mong doi: He thong bao loi RAISE EXCEPTION "Khong the xoa don van ma 9992 vi don dang o trang thai Da giao..."


-- ============================================================================
-- CA KIEM THU HAM 2: fn_uoc_tinh_ngay_giao
-- Tac gia: Phan Thi Cam Tu
-- ============================================================================

-- Ca 1 (Hop le - Ngay thuong): Mong doi ket qua la 2026-04-15
SELECT fn_uoc_tinh_ngay_giao('2026-04-13', 'V2', 'TK') AS ca_1_ngay_thuong;

-- Ca 2 (Bien - Truot qua Chu nhat 19/04): Mong doi ket qua la 2026-04-21
SELECT fn_uoc_tinh_ngay_giao('2026-04-18', 'V2', 'TK') AS ca_2_qua_chu_nhat;

-- Ca 3 (Bien - Vuot qua chuoi nghi le 30/4 - 1/5 va Chu nhat 03/05): Mong doi ket qua la 2026-05-05
SELECT fn_uoc_tinh_ngay_giao('2026-04-29', 'V3', 'TK') AS ca_3_qua_le_30_4;

-- Ca 4 (Vi pham - Ma vung khong ton tai): Mong doi bao loi do (ERROR)
SELECT fn_uoc_tinh_ngay_giao('2026-04-13', 'V99', 'TK') AS ca_4_loi_ma_vung;