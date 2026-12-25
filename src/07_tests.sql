-- ============================================================================
-- DE TAI 13: PHI VAN CHUYEN VA NGAY GIAO HANG
-- Tep: 07_tests.sql
-- Mo ta: Kiem thu cac doi tuong CSDL va sinh 250 don van mau
-- Thu tu chay: 01_schema.sql, 02_data.sql, 05_functions.sql,
--              04_procedures.sql, 06_triggers.sql, sau do tep nay
-- Chay tren CSDL thu nghiem moi; 01_schema.sql se xoa va tao lai cac bang.
-- Sap xep: rang buoc, functions, procedures, triggers; procedure 1 tao du lieu mau.
-- ============================================================================

-- ============================================================================
-- 1. KIEM THU RANG BUOC UNIQUE CUA BANG NGAYNGHI
-- Tac gia: Hoang Thi Nhu Quynh
-- ============================================================================

DO $$
DECLARE
    v_thong_bao_loi TEXT;
BEGIN
    INSERT INTO ngaynghi (ngay_nghi, mo_ta)
    VALUES ('2026-12-31', 'Ngay test trung');

    BEGIN
        INSERT INTO ngaynghi (ngay_nghi, mo_ta)
        VALUES ('2026-12-31', 'Ngay test trung lan hai');
    EXCEPTION
        WHEN unique_violation THEN
            GET STACKED DIAGNOSTICS v_thong_bao_loi = MESSAGE_TEXT;
    END;

    IF v_thong_bao_loi IS NULL THEN
        RAISE EXCEPTION 'FAIL: Bang ngaynghi chap nhan ngay trung';
    END IF;

    DELETE FROM ngaynghi WHERE ngay_nghi = '2026-12-31';
    RAISE NOTICE 'PASS: Rang buoc UNIQUE chan ngay nghi trung';
END;
$$;

-- ============================================================================
-- 2. KIEM THU FUNCTION 1: fn_tinh_phi_van_chuyen
-- Tac gia: Hoang Thi Nhu Quynh
-- ============================================================================

-- Ca hop le: kiem tra tinh phi luy tien va moc khoi luong toi da.
DO $$
DECLARE
    v_phi_1_5 NUMERIC;
    v_phi_2_5 NUMERIC;
    v_phi_50 NUMERIC;
BEGIN
    v_phi_1_5 := fn_tinh_phi_van_chuyen('V1', 'TK', 1.5);
    v_phi_2_5 := fn_tinh_phi_van_chuyen('V1', 'TK', 2.5);
    v_phi_50 := fn_tinh_phi_van_chuyen('V1', 'TK', 50);

    IF v_phi_1_5 <> 22500 OR v_phi_2_5 <> 41000 OR v_phi_50 <> 1671000 THEN
        RAISE EXCEPTION 'FAIL: Phi khong dung (1.5kg %, 2.5kg %, 50kg %)',
            v_phi_1_5, v_phi_2_5, v_phi_50;
    END IF;

    RAISE NOTICE 'PASS: Tinh phi luy tien va moc 50 kg';
END;
$$;

-- Ca vi pham: khoi luong am phai bi tu choi.
DO $$
DECLARE
    v_thong_bao_loi TEXT;
BEGIN
    BEGIN
        PERFORM fn_tinh_phi_van_chuyen('V1', 'TK', -2);
    EXCEPTION
        WHEN OTHERS THEN
            GET STACKED DIAGNOSTICS v_thong_bao_loi = MESSAGE_TEXT;
    END;

    IF v_thong_bao_loi IS NULL
       OR v_thong_bao_loi NOT LIKE '%Khoi luong don hang phai lon hon 0%' THEN
        RAISE EXCEPTION 'FAIL: Khong tu choi khoi luong am: %', v_thong_bao_loi;
    END IF;

    RAISE NOTICE 'PASS: Tu choi khoi luong am';
END;
$$;

-- Ca vi pham: ma vung khong co bang gia phai bi tu choi.
DO $$
DECLARE
    v_thong_bao_loi TEXT;
BEGIN
    BEGIN
        PERFORM fn_tinh_phi_van_chuyen('V99', 'TK', 1.5);
    EXCEPTION
        WHEN OTHERS THEN
            GET STACKED DIAGNOSTICS v_thong_bao_loi = MESSAGE_TEXT;
    END;

    IF v_thong_bao_loi IS NULL
       OR v_thong_bao_loi NOT LIKE '%Khong tim thay bieu gia hop le%' THEN
        RAISE EXCEPTION 'FAIL: Khong tu choi ma vung khong co gia: %', v_thong_bao_loi;
    END IF;

    RAISE NOTICE 'PASS: Tu choi ma vung khong co bang gia';
END;
$$;

-- Ca bien: khoi luong vuot bac gia cao nhat phai bi tu choi, khong tinh thieu phi.
DO $$
DECLARE
    v_thong_bao_loi TEXT;
BEGIN
    BEGIN
        PERFORM fn_tinh_phi_van_chuyen('V1', 'TK', 50.01);
    EXCEPTION
        WHEN OTHERS THEN
            GET STACKED DIAGNOSTICS v_thong_bao_loi = MESSAGE_TEXT;
    END;

    IF v_thong_bao_loi IS NULL
       OR v_thong_bao_loi NOT LIKE '%vuot muc toi da 50.00 kg%' THEN
        RAISE EXCEPTION 'FAIL: Khong tu choi khoi luong vuot bang gia: %', v_thong_bao_loi;
    END IF;

    RAISE NOTICE 'PASS: Tu choi khoi luong vuot muc toi da';
END;
$$;

-- ============================================================================
-- 3. KIEM THU FUNCTION 2: fn_uoc_tinh_ngay_giao
-- Tac gia: Phan Thi Cam Tu
-- ============================================================================

DO $$
BEGIN
    IF fn_uoc_tinh_ngay_giao('2026-04-13', 'V2', 'TK') <> DATE '2026-04-15' THEN
        RAISE EXCEPTION 'FAIL: Ngay giao ngay thuong khong dung';
    END IF;

    IF fn_uoc_tinh_ngay_giao('2026-04-18', 'V2', 'TK') <> DATE '2026-04-21' THEN
        RAISE EXCEPTION 'FAIL: Ngay giao qua Chu nhat khong dung';
    END IF;

    IF fn_uoc_tinh_ngay_giao('2026-04-29', 'V3', 'TK') <> DATE '2026-05-05' THEN
        RAISE EXCEPTION 'FAIL: Ngay giao qua ngay le khong dung';
    END IF;

    RAISE NOTICE 'PASS: Function 2 tinh dung ngay thuong, Chu nhat va ngay le';
END;
$$;

DO $$
DECLARE
    v_thong_bao_loi TEXT;
BEGIN
    BEGIN
        PERFORM fn_uoc_tinh_ngay_giao('2026-04-13', 'V99', 'TK');
    EXCEPTION
        WHEN OTHERS THEN
            GET STACKED DIAGNOSTICS v_thong_bao_loi = MESSAGE_TEXT;
    END;

    IF v_thong_bao_loi IS NULL
       OR v_thong_bao_loi NOT LIKE '%Ma vung "V99" khong ton tai%' THEN
        RAISE EXCEPTION 'FAIL: Function 2 khong tu choi ma vung sai: %', v_thong_bao_loi;
    END IF;

    RAISE NOTICE 'PASS: Function 2 tu choi ma vung khong ton tai';
END;
$$;

-- ============================================================================
-- 4. KIEM THU PROCEDURE 1: sp_tao_don_van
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
    SELECT COUNT(*) INTO v_so_don_truoc FROM donvan;

    BEGIN
        CALL sp_tao_don_van(1, 'V1', 'TK', 0, v_ma_don);
    EXCEPTION
        WHEN OTHERS THEN
            GET STACKED DIAGNOSTICS v_thong_bao_loi = MESSAGE_TEXT;
    END;

    IF v_thong_bao_loi IS NULL
       OR v_thong_bao_loi NOT LIKE '%Khoi luong don hang phai lon hon 0%' THEN
        RAISE EXCEPTION 'FAIL: Loi khoi luong khong dung nhu mong doi: %', v_thong_bao_loi;
    END IF;

    SELECT COUNT(*) INTO v_so_don_sau FROM donvan;
    IF v_so_don_sau <> v_so_don_truoc THEN
        RAISE EXCEPTION 'FAIL: Don van khong hop le da duoc ghi vao bang';
    END IF;

    RAISE NOTICE 'PASS: Tu choi khoi luong 0 va khong tao don';
END;
$$;

-- Sinh va xac nhan chinh xac 250 don thu.
DO $$
DECLARE
    v_so_khach_hang INT;
    v_ma_kh INT;
    v_ma_don INT;
    v_so_don_truoc INT;
    v_so_don_sau INT;
    r RECORD;
BEGIN
    SELECT COUNT(*) INTO v_so_khach_hang FROM khachhang;
    IF v_so_khach_hang = 0 THEN
        RAISE EXCEPTION 'Khong co khach hang de tao du lieu kiem thu';
    END IF;

    SELECT COUNT(*) INTO v_so_don_truoc FROM donvan;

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

    SELECT COUNT(*) INTO v_so_don_sau FROM donvan;
    IF v_so_don_sau - v_so_don_truoc <> 250 THEN
        RAISE EXCEPTION 'FAIL: Mong doi 250 don moi, thuc te %',
            v_so_don_sau - v_so_don_truoc;
    END IF;

    RAISE NOTICE 'PASS: Da tao 250 don van kiem thu';
END;
$$;

-- ============================================================================
-- 5. KIEM THU PROCEDURE 2: sp_cap_nhat_trang_thai_hang_loat
-- Tac gia: Quin Tran
-- ============================================================================

DO $$
DECLARE
    v_ma_don INT;
    v_trang_thai VARCHAR(30);
    v_so_nhat_ky INT;
    v_thong_bao_loi TEXT;
BEGIN
    SELECT ma_don INTO v_ma_don
    FROM donvan
    WHERE trang_thai = 'Cho lay hang'
    ORDER BY ma_don
    LIMIT 1;

    IF NOT FOUND THEN
        RAISE EXCEPTION 'FAIL: Khong co don Cho lay hang de kiem thu';
    END IF;

    CALL sp_cap_nhat_trang_thai_hang_loat(ARRAY[v_ma_don], 'Dang giao');

    SELECT trang_thai INTO v_trang_thai
    FROM donvan
    WHERE ma_don = v_ma_don;

    IF v_trang_thai IS DISTINCT FROM 'Dang giao' THEN
        RAISE EXCEPTION 'FAIL: Procedure khong cap nhat trang thai';
    END IF;

    SELECT COUNT(*) INTO v_so_nhat_ky
    FROM nhatkytrangthaidon
    WHERE ma_don = v_ma_don
      AND trang_thai_cu = 'Cho lay hang'
      AND trang_thai_moi = 'Dang giao';

    IF v_so_nhat_ky <> 1 THEN
        RAISE EXCEPTION 'FAIL: Thieu nhat ky trang thai tu procedure 2';
    END IF;
    RAISE NOTICE 'PASS: Procedure 2 cap nhat don va tao nhat ky';

    BEGIN
        CALL sp_cap_nhat_trang_thai_hang_loat(ARRAY[2147483647], 'Da huy');
    EXCEPTION
        WHEN OTHERS THEN
            GET STACKED DIAGNOSTICS v_thong_bao_loi = MESSAGE_TEXT;
    END;

    IF v_thong_bao_loi IS NULL
       OR v_thong_bao_loi NOT LIKE '%Don hang 2147483647 khong ton tai%' THEN
        RAISE EXCEPTION 'FAIL: Procedure 2 khong tu choi ma don khong ton tai: %',
            v_thong_bao_loi;
    END IF;

    RAISE NOTICE 'PASS: Procedure 2 tu choi ma don khong ton tai';

    v_thong_bao_loi := NULL;
    BEGIN
        CALL sp_cap_nhat_trang_thai_hang_loat(ARRAY[v_ma_don], 'Trang thai sai');
    EXCEPTION
        WHEN OTHERS THEN
            GET STACKED DIAGNOSTICS v_thong_bao_loi = MESSAGE_TEXT;
    END;

    IF v_thong_bao_loi IS NULL
       OR v_thong_bao_loi NOT LIKE '%Trang thai moi khong hop le%' THEN
        RAISE EXCEPTION 'FAIL: Procedure 2 chap nhan trang thai khong hop le: %',
            v_thong_bao_loi;
    END IF;

    SELECT trang_thai INTO v_trang_thai
    FROM donvan
    WHERE ma_don = v_ma_don;

    IF v_trang_thai IS DISTINCT FROM 'Dang giao' THEN
        RAISE EXCEPTION 'FAIL: Procedure 2 lam thay doi don khi tham so khong hop le';
    END IF;

    RAISE NOTICE 'PASS: Procedure 2 tu choi trang thai khong hop le';
END;
$$;

-- ============================================================================
-- 6. KIEM THU PROCEDURE 3: sp_dieu_chinh_bang_gia
-- Tac gia: Bao
-- ============================================================================

DO $$
DECLARE
    v_so_bac_cap_nhat INT := 0;
    v_don_gia NUMERIC(12, 2);
    v_thong_bao_loi TEXT;
BEGIN
    CALL sp_dieu_chinh_bang_gia(
        p_ma_vung => 'V5',
        p_ma_dv => 'TK',
        p_ty_le_dieu_chinh => 0.10,
        p_so_bac_cap_nhat => v_so_bac_cap_nhat
    );

    SELECT don_gia INTO v_don_gia
    FROM banggiacuoc
    WHERE ma_vung = 'V5'
      AND ma_dv = 'TK'
      AND khoi_luong_tu = 0;

    IF v_so_bac_cap_nhat IS DISTINCT FROM 2 OR v_don_gia IS DISTINCT FROM 44000 THEN
        RAISE EXCEPTION 'FAIL: Procedure 3 cap nhat sai so bac hoac don gia';
    END IF;

    BEGIN
        CALL sp_dieu_chinh_bang_gia(
            p_ma_vung => 'V5',
            p_ma_dv => 'TK',
            p_so_bac_cap_nhat => v_so_bac_cap_nhat
        );
    EXCEPTION
        WHEN OTHERS THEN
            GET STACKED DIAGNOSTICS v_thong_bao_loi = MESSAGE_TEXT;
    END;

    IF v_thong_bao_loi IS NULL
       OR v_thong_bao_loi NOT LIKE '%Phai truyen dung mot trong hai tham so%' THEN
        RAISE EXCEPTION 'FAIL: Procedure 3 khong tu choi tham so dieu chinh thieu: %',
            v_thong_bao_loi;
    END IF;

    RAISE NOTICE 'PASS: Procedure 3 dieu chinh gia va tu choi tham so khong hop le';
END;
$$;

-- ============================================================================
-- 7. KIEM THU TRIGGER 1: trg_before_iu_banggiacuoc
-- Tac gia: Bao
-- ============================================================================

DO $$
DECLARE
    v_ma_gia INT;
    v_thong_bao_loi TEXT;
BEGIN
    -- Ca hop le: bac gia voi khoang va don gia hop le duoc chap nhan.
    INSERT INTO banggiacuoc (
        ma_vung, ma_dv, khoi_luong_tu, khoi_luong_den, don_gia
    )
    VALUES ('V5', 'HT', 50, 60, 160000)
    RETURNING ma_gia INTO v_ma_gia;

    IF NOT EXISTS (SELECT 1 FROM banggiacuoc WHERE ma_gia = v_ma_gia) THEN
        RAISE EXCEPTION 'FAIL: Trigger chan mot bac gia hop le';
    END IF;
    DELETE FROM banggiacuoc WHERE ma_gia = v_ma_gia;
    RAISE NOTICE 'PASS: Trigger 1 chap nhan bac gia hop le';

    -- Ca vi pham: don gia khong duong bi trigger tu choi truoc rang buoc bang.
    BEGIN
        INSERT INTO banggiacuoc (
            ma_vung, ma_dv, khoi_luong_tu, khoi_luong_den, don_gia
        )
        VALUES ('V5', 'HT', 50, 60, -1);
    EXCEPTION
        WHEN OTHERS THEN
            GET STACKED DIAGNOSTICS v_thong_bao_loi = MESSAGE_TEXT;
    END;

    IF v_thong_bao_loi IS NULL
       OR v_thong_bao_loi NOT LIKE 'Gia cuoc (%' THEN
        RAISE EXCEPTION 'FAIL: Trigger khong chan don gia khong hop le: %', v_thong_bao_loi;
    END IF;

    v_thong_bao_loi := NULL;
    BEGIN
        INSERT INTO banggiacuoc (
            ma_vung, ma_dv, khoi_luong_tu, khoi_luong_den, don_gia
        )
        VALUES ('V5', 'HT', 60, 50, 160000);
    EXCEPTION
        WHEN OTHERS THEN
            GET STACKED DIAGNOSTICS v_thong_bao_loi = MESSAGE_TEXT;
    END;

    IF v_thong_bao_loi IS NULL
       OR v_thong_bao_loi NOT LIKE 'Khoang khoi luong [%' THEN
        RAISE EXCEPTION 'FAIL: Trigger khong chan bac khoi luong sai: %', v_thong_bao_loi;
    END IF;

    RAISE NOTICE 'PASS: Trigger 1 tu choi don gia va bac khoi luong khong hop le';
END;
$$;

-- ============================================================================
-- 8. KIEM THU TRIGGER 2: trg_chan_xoa_donvan
-- Tac gia: Nguyen Huy Tuan
-- ============================================================================

DO $$
DECLARE
    v_ma_don_cho_xoa INT;
    v_ma_don_da_giao INT;
    v_thong_bao_loi TEXT;
BEGIN
    -- Ca hop le: don Cho lay hang duoc xoa.
    INSERT INTO donvan (
        ma_kh, ma_vung, ma_dv, khoi_luong, ngay_gui,
        ngay_giao_du_kien, phi_van_chuyen, trang_thai
    )
    VALUES (1, 'V1', 'TK', 1.5, CURRENT_DATE, CURRENT_DATE + 1, 22500, 'Cho lay hang')
    RETURNING ma_don INTO v_ma_don_cho_xoa;

    DELETE FROM donvan WHERE ma_don = v_ma_don_cho_xoa;
    IF NOT FOUND OR EXISTS (
        SELECT 1 FROM donvan WHERE ma_don = v_ma_don_cho_xoa
    ) THEN
        RAISE EXCEPTION 'FAIL: Trigger khong cho xoa don Cho lay hang';
    END IF;
    RAISE NOTICE 'PASS: Trigger 2 cho xoa don Cho lay hang';

    -- Ca vi pham: don Da giao phai duoc giu lai.
    INSERT INTO donvan (
        ma_kh, ma_vung, ma_dv, khoi_luong, ngay_gui,
        ngay_giao_du_kien, phi_van_chuyen, trang_thai
    )
    VALUES (1, 'V1', 'TK', 1.5, CURRENT_DATE, CURRENT_DATE + 1, 22500, 'Da giao')
    RETURNING ma_don INTO v_ma_don_da_giao;

    BEGIN
        DELETE FROM donvan WHERE ma_don = v_ma_don_da_giao;
    EXCEPTION
        WHEN OTHERS THEN
            GET STACKED DIAGNOSTICS v_thong_bao_loi = MESSAGE_TEXT;
    END;

    IF v_thong_bao_loi IS NULL
       OR v_thong_bao_loi NOT LIKE 'Khong the xoa don van ma %' THEN
        RAISE EXCEPTION 'FAIL: Trigger khong chan xoa don Da giao: %', v_thong_bao_loi;
    END IF;

    IF NOT EXISTS (
        SELECT 1 FROM donvan
        WHERE ma_don = v_ma_don_da_giao AND trang_thai = 'Da giao'
    ) THEN
        RAISE EXCEPTION 'FAIL: Don Da giao bi xoa sau khi trigger bao loi';
    END IF;

    RAISE NOTICE 'PASS: Trigger 2 chan xoa don Da giao';
END;
$$;

-- ============================================================================
-- 9. KIEM THU FUNCTION 3: fn_thong_ke_doanh_thu_theo_vung
-- Tac gia: Quin Tran
-- Phu thuoc don Da giao duoc tao boi ca kiem thu Trigger 2 ngay truoc.
-- ============================================================================

DO $$
DECLARE
    v_so_vung INT;
    v_so_don_v1 BIGINT;
    v_doanh_thu_v1 NUMERIC;
BEGIN
    SELECT COUNT(*) INTO v_so_vung
    FROM fn_thong_ke_doanh_thu_theo_vung();

    SELECT tong_so_don, tong_doanh_thu
    INTO v_so_don_v1, v_doanh_thu_v1
    FROM fn_thong_ke_doanh_thu_theo_vung()
    WHERE ma_vung = 'V1';

    IF v_so_vung IS DISTINCT FROM 5
       OR v_so_don_v1 IS DISTINCT FROM 1
       OR v_doanh_thu_v1 IS DISTINCT FROM 22500 THEN
        RAISE EXCEPTION 'FAIL: Function 3 tra ve so lieu khong dung';
    END IF;

    RAISE NOTICE 'PASS: Function 3 thong ke doanh thu vung co don Da giao';
END;
$$;

DO $$
DECLARE
    v_so_don BIGINT;
    v_doanh_thu NUMERIC;
BEGIN
    SELECT tong_so_don, tong_doanh_thu
    INTO v_so_don, v_doanh_thu
    FROM fn_thong_ke_doanh_thu_theo_vung()
    WHERE ma_vung = 'V5';

    IF v_so_don IS DISTINCT FROM 0 OR v_doanh_thu IS DISTINCT FROM 0 THEN
        RAISE EXCEPTION 'FAIL: Function 3 khong tra ve 0 cho vung chua co don Da giao';
    END IF;

    RAISE NOTICE 'PASS: Function 3 tra ve 0 cho vung chua co don Da giao';
END;
$$;

-- ============================================================================
-- 10. KIEM THU TRIGGER 3: trg_after_update_donvan_nhatky
-- Tac gia: Bao
-- ============================================================================

DO $$
DECLARE
    v_ma_don INT;
    v_so_nhat_ky_truoc INT;
    v_so_nhat_ky_sau INT;
BEGIN
    SELECT ma_don INTO v_ma_don
    FROM donvan
    WHERE trang_thai = 'Cho lay hang'
    ORDER BY ma_don
    LIMIT 1;

    IF NOT FOUND THEN
        RAISE EXCEPTION 'FAIL: Khong co don Cho lay hang de kiem thu trigger 3';
    END IF;

    SELECT COUNT(*) INTO v_so_nhat_ky_truoc
    FROM nhatkytrangthaidon
    WHERE ma_don = v_ma_don;

    UPDATE donvan
    SET trang_thai = trang_thai
    WHERE ma_don = v_ma_don;

    SELECT COUNT(*) INTO v_so_nhat_ky_sau
    FROM nhatkytrangthaidon
    WHERE ma_don = v_ma_don;

    IF v_so_nhat_ky_sau <> v_so_nhat_ky_truoc THEN
        RAISE EXCEPTION 'FAIL: Trigger 3 ghi nhat ky khi trang thai khong doi';
    END IF;
    RAISE NOTICE 'PASS: Trigger 3 khong ghi log khi trang thai khong doi';

    UPDATE donvan
    SET trang_thai = 'Dang giao'
    WHERE ma_don = v_ma_don;

    SELECT COUNT(*) INTO v_so_nhat_ky_sau
    FROM nhatkytrangthaidon
    WHERE ma_don = v_ma_don
      AND trang_thai_cu = 'Cho lay hang'
      AND trang_thai_moi = 'Dang giao';

    IF v_so_nhat_ky_sau <> 1 THEN
        RAISE EXCEPTION 'FAIL: Trigger 3 khong ghi nhat ky khi trang thai doi';
    END IF;

    UPDATE donvan
    SET trang_thai = 'Dang giao'
    WHERE ma_don = v_ma_don;

    SELECT COUNT(*) INTO v_so_nhat_ky_sau
    FROM nhatkytrangthaidon
    WHERE ma_don = v_ma_don
      AND trang_thai_cu = 'Cho lay hang'
      AND trang_thai_moi = 'Dang giao';

    IF v_so_nhat_ky_sau <> 1 THEN
        RAISE EXCEPTION 'FAIL: Trigger 3 ghi nhat ky trung khi trang thai khong doi';
    END IF;

    RAISE NOTICE 'PASS: Trigger 3 chi ghi nhat ky khi trang thai thay doi';
END;
$$;
