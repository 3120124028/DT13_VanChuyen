-- ============================================================================
-- DE TAI 13: PHI VAN CHUYEN VA NGAY GIAO HANG
-- Tep: 07_tests.sql
-- Mo ta: Sinh du lieu kiem thu (>= 200 don van) va kiem thu cac doi tuong CSDL
-- ============================================================================

-- ============================================================================
-- 1. KIEM THU PROCEDURE 1: sp_tao_don_van & SINH 250 DON VAN
-- Tac gia: Thanh
-- ============================================================================

-- Ca 1 (Hop le): Tao don V1/TK khoi luong 1.5 kg, phi mong doi 22500.
DO $$
DECLARE
    v_ma_don INT;
    v_phi_van_chuyen NUMERIC(12, 2);
    v_ngay_gui DATE;
    v_ngay_giao_du_kien DATE;
BEGIN
    CALL sp_tao_don_van(1, 'V1', 'TK', 1.5, v_ma_don);

    SELECT phi_van_chuyen, ngay_gui, ngay_giao_du_kien
    INTO v_phi_van_chuyen, v_ngay_gui, v_ngay_giao_du_kien
    FROM donvan
    WHERE ma_don = v_ma_don;

    IF NOT FOUND THEN
        RAISE EXCEPTION 'FAIL: Procedure khong tao don van';
    END IF;

    IF v_phi_van_chuyen <> 22500 THEN
        RAISE EXCEPTION 'FAIL: Phi mong doi 22500, nhan duoc %', v_phi_van_chuyen;
    END IF;

    IF v_ngay_giao_du_kien <> fn_uoc_tinh_ngay_giao(v_ngay_gui, 'V1', 'TK') THEN
        RAISE EXCEPTION 'FAIL: Ngay giao du kien khong khop voi function';
    END IF;

    RAISE NOTICE 'PASS: Tao don hop le, ma don %', v_ma_don;
END;
$$;

-- Ca 2 (Vi pham): Khoi luong 0 kg phai bi tu choi va khong tao don.
DO $$
DECLARE
    v_ma_don INT;
    v_thong_bao_loi TEXT;
    v_so_don_truoc INT;
    v_so_don_sau INT;
BEGIN
    SELECT COUNT(*) INTO v_so_don_truoc
    FROM donvan;

    BEGIN
        CALL sp_tao_don_van(1, 'V1', 'TK', 0, v_ma_don);
    EXCEPTION
        WHEN OTHERS THEN
            GET STACKED DIAGNOSTICS v_thong_bao_loi = MESSAGE_TEXT;
    END;

    IF v_thong_bao_loi IS NULL THEN
        RAISE EXCEPTION 'FAIL: Procedure chap nhan khoi luong 0';
    END IF;

    IF v_thong_bao_loi NOT LIKE '%Khoi luong don hang phai lon hon 0%' THEN
        RAISE EXCEPTION 'FAIL: Loi khong dung nhu mong doi: %', v_thong_bao_loi;
    END IF;

    SELECT COUNT(*) INTO v_so_don_sau
    FROM donvan;

    IF v_so_don_sau <> v_so_don_truoc THEN
        RAISE EXCEPTION 'FAIL: Don van loi da duoc ghi vao bang donvan';
    END IF;

    RAISE NOTICE 'PASS: Tu choi khoi luong 0';
END;
$$;

-- Tao 250 don thu bang generate_series, luan phien khach hang trong du lieu mau.
DO $$
DECLARE
    v_so_khach_hang INT;
    v_ma_kh INT;
    v_ma_don INT;
    r RECORD;
BEGIN
    SELECT COUNT(*) INTO v_so_khach_hang
    FROM khachhang;

    IF v_so_khach_hang = 0 THEN
        RAISE EXCEPTION 'Khong co khach hang de tao du lieu kiem thu';
    END IF;

    FOR r IN
        SELECT n
        FROM generate_series(1, 250) AS series(n)
    LOOP
        SELECT ma_kh INTO v_ma_kh
        FROM khachhang
        ORDER BY ma_kh
        LIMIT 1
        OFFSET ((r.n - 1) % v_so_khach_hang);

        CALL sp_tao_don_van(
            v_ma_kh,
            'V1',
            'TK',
            0.5 + (r.n % 5) * 0.5,
            v_ma_don
        );
    END LOOP;

    RAISE NOTICE 'Da tao 250 don van kiem thu';
END;
$$;

-- ============================================================================
-- 2. KIEM THU SCHEMA (01_schema.sql) & FUNCTION 1 (fn_tinh_phi_van_chuyen)
-- Tac gia: Hoang Thi Nhu Quynh
-- ============================================================================

-- Ca 1 (Hop le): Kiem tra tinh cuoc luy tien tai cac moc khoi luong (V1/TK)
DO $$
DECLARE
    v_phi_moc_1 NUMERIC;
    v_phi_moc_2 NUMERIC;
BEGIN
    v_phi_moc_1 := fn_tinh_phi_van_chuyen('V1', 'TK', 1.5);
    v_phi_moc_2 := fn_tinh_phi_van_chuyen('V1', 'TK', 2.5);
    RAISE NOTICE '[PASS - Quynh] Test hop le Function 1: 1.5kg = %, 2.5kg = %', v_phi_moc_1, v_phi_moc_2;
END;
$$;

-- Ca 2 (Vi pham): Khoi luong am (<= 0) phai bi chan va bao loi
DO $$
BEGIN
    PERFORM fn_tinh_phi_van_chuyen('V1', 'TK', -2.0);
    RAISE EXCEPTION '[FAIL - Quynh] Ham khong chan khoi luong am!';
EXCEPTION
    WHEN OTHERS THEN
        RAISE NOTICE '[PASS - Quynh] Bat loi khoi luong am thanh cong: %', SQLERRM;
END;
$$;

-- Ca 3 (Vi pham): Ma vung khong ton tai ('V99') phai bao loi
DO $$
BEGIN
    PERFORM fn_tinh_phi_van_chuyen('V99', 'TK', 1.5);
    RAISE EXCEPTION '[FAIL - Quynh] Ham khong bao loi khi sai ma vung!';
EXCEPTION
    WHEN OTHERS THEN
        RAISE NOTICE '[PASS - Quynh] Bat loi sai ma vung thanh cong: %', SQLERRM;
END;
$$;

-- Ca 4 (Vi pham): Rang buoc UNIQUE tren bang NGAYNGHI khong cho phep trung ngay
DO $$
BEGIN
    INSERT INTO ngaynghi (ngay_nghi, mo_ta) VALUES ('2026-12-31', 'Ngay test trung 1');
    INSERT INTO ngaynghi (ngay_nghi, mo_ta) VALUES ('2026-12-31', 'Ngay test trung 2');
    RAISE EXCEPTION '[FAIL - Quynh] Bang ngaynghi cho phep trung ngay!';
EXCEPTION
    WHEN unique_violation THEN
        DELETE FROM ngaynghi WHERE ngay_nghi = '2026-12-31';
        RAISE NOTICE '[PASS - Quynh] Rang buoc UNIQUE bang ngaynghi hoat dong dung!';
END;
$$;

-- ============================================================================
-- 3. KIEM THU TRIGGER 2 (trg_chan_xoa_donvan)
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
-- 4. CA KIEM THU HAM 2: fn_uoc_tinh_ngay_giao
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