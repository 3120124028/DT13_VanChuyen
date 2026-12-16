-- ============================================================================
-- DE TAI 13: PHI VAN CHUYEN VA NGAY GIAO HANG
-- Procedure 1: TAO DON VAN MOI
-- Tac gia: Thanh
-- ============================================================================

-- Tao don van va tu dong tinh phi, ngay giao du kien.
CREATE OR REPLACE PROCEDURE sp_tao_don_van(
    IN p_ma_kh INT,
    IN p_ma_vung VARCHAR(10),
    IN p_ma_dv VARCHAR(10),
    IN p_khoi_luong NUMERIC,
    OUT p_ma_don INT
)
LANGUAGE plpgsql
AS $$
DECLARE
    v_ngay_gui DATE := CURRENT_DATE;
    v_phi_van_chuyen NUMERIC(12, 2);
    v_ngay_giao_du_kien DATE;
BEGIN
    v_phi_van_chuyen := fn_tinh_phi_van_chuyen(
        p_ma_vung,
        p_ma_dv,
        p_khoi_luong
    );
    v_ngay_giao_du_kien := fn_uoc_tinh_ngay_giao(
        v_ngay_gui,
        p_ma_vung,
        p_ma_dv
    );

    INSERT INTO donvan (
        ma_kh,
        ma_vung,
        ma_dv,
        khoi_luong,
        ngay_gui,
        ngay_giao_du_kien,
        phi_van_chuyen
    )
    VALUES (
        p_ma_kh,
        p_ma_vung,
        p_ma_dv,
        p_khoi_luong,
        v_ngay_gui,
        v_ngay_giao_du_kien,
        v_phi_van_chuyen
    )
    RETURNING ma_don INTO p_ma_don;
EXCEPTION
    WHEN OTHERS THEN
        RAISE EXCEPTION 'Khong the tao don van: %', SQLERRM
            USING ERRCODE = SQLSTATE;
END;
$$;





-- ============================================================================
-- DE TAI 13: PHI VAN CHUYEN VA NGAY GIAO HANG
-- Tac gia: Quin Tran
-- Procedure 2: Cap nhat trang thai don van hang loat co LOOP
-- ============================================================================

CREATE OR REPLACE PROCEDURE sp_cap_nhat_trang_thai_hang_loat(
    p_danh_sach_ma_don INT[],
    p_trang_thai_moi VARCHAR
)
LANGUAGE plpgsql
AS $$
DECLARE
    v_ma_don INT;
    v_so_don_cap_nhat INT := 0;
BEGIN
    -- 1. Kiem tra danh sach don hang
    IF p_danh_sach_ma_don IS NULL
       OR CARDINALITY(p_danh_sach_ma_don) = 0 THEN
        RAISE EXCEPTION 'Danh sach don hang khong duoc de trong';
    END IF;

    -- 2. Kiem tra trang thai moi
    IF p_trang_thai_moi IS NULL
       OR p_trang_thai_moi NOT IN (
           'Cho lay hang',
           'Dang giao',
           'Da giao',
           'Da huy'
       ) THEN
        RAISE EXCEPTION 'Trang thai moi khong hop le';
    END IF;

    -- 3. Duyet tung don hang bang LOOP
    FOREACH v_ma_don IN ARRAY p_danh_sach_ma_don
    LOOP
        IF NOT EXISTS (
            SELECT 1
            FROM donvan
            WHERE ma_don = v_ma_don
        ) THEN
            RAISE EXCEPTION
                'Don hang % khong ton tai', v_ma_don;
        END IF;

        UPDATE donvan
        SET trang_thai = p_trang_thai_moi
        WHERE ma_don = v_ma_don
          AND trang_thai IS DISTINCT FROM p_trang_thai_moi;

        IF FOUND THEN
            v_so_don_cap_nhat := v_so_don_cap_nhat + 1;

            RAISE NOTICE
                'Da cap nhat don hang %', v_ma_don;
        END IF;
    END LOOP;

    -- 4. Thong bao ket qua
    RAISE NOTICE
        'Tong so don da cap nhat: %', v_so_don_cap_nhat;
END;
$$;


-- ============================================================================
-- DE TAI 13: PHI VAN CHUYEN VA NGAY GIAO HANG
-- Tac gia: Bao
-- Procedure 3: Dieu chinh bang gia cuoc
-- ============================================================================

CREATE OR REPLACE PROCEDURE sp_dieu_chinh_bang_gia(
    IN p_ma_vung VARCHAR(10) DEFAULT NULL,
    IN p_ma_dv VARCHAR(10) DEFAULT NULL,
    IN p_khoi_luong_tu NUMERIC(10, 2) DEFAULT NULL,
    IN p_khoi_luong_den NUMERIC(10, 2) DEFAULT NULL,
    IN p_ty_le_dieu_chinh NUMERIC(6, 4) DEFAULT NULL,
    IN p_don_gia_moi NUMERIC(12, 2) DEFAULT NULL,
    INOUT p_so_bac_cap_nhat INT DEFAULT 0
)
LANGUAGE plpgsql
AS $$
DECLARE
    v_count INT := 0;
BEGIN
    p_so_bac_cap_nhat := 0;

    -- 1. Kiem tra tham so dieu chinh: chon 1 trong 2 cach (ty le % hoac don gia moi)
    IF (p_ty_le_dieu_chinh IS NULL AND p_don_gia_moi IS NULL)
       OR (p_ty_le_dieu_chinh IS NOT NULL AND p_don_gia_moi IS NOT NULL) THEN
        RAISE EXCEPTION 'Phai truyen dung mot trong hai tham so: p_ty_le_dieu_chinh hoac p_don_gia_moi';
    END IF;

    IF p_ty_le_dieu_chinh IS NOT NULL AND p_ty_le_dieu_chinh <= -1 THEN
        RAISE EXCEPTION 'Ty le dieu chinh (%) khong hop le (khong duoc giam >= 100%%)', p_ty_le_dieu_chinh;
    END IF;

    IF p_don_gia_moi IS NOT NULL AND p_don_gia_moi <= 0 THEN
        RAISE EXCEPTION 'Don gia moi (%) phai lon hon 0', p_don_gia_moi;
    END IF;

    IF p_khoi_luong_tu IS NOT NULL AND p_khoi_luong_den IS NOT NULL
       AND p_khoi_luong_den <= p_khoi_luong_tu THEN
        RAISE EXCEPTION 'Khoi luong den (%) phai lon hon khoi luong tu (%)', p_khoi_luong_den, p_khoi_luong_tu;
    END IF;

    -- 2. Kiem tra ma vung / ma dv neu co truyen
    IF p_ma_vung IS NOT NULL AND NOT EXISTS (
        SELECT 1 FROM vung_giaohang WHERE ma_vung = p_ma_vung
    ) THEN
        RAISE EXCEPTION 'Ma vung "%" khong ton tai', p_ma_vung;
    END IF;

    IF p_ma_dv IS NOT NULL AND NOT EXISTS (
        SELECT 1 FROM loaidichvu WHERE ma_dv = p_ma_dv
    ) THEN
        RAISE EXCEPTION 'Ma dich vu "%" khong ton tai', p_ma_dv;
    END IF;

    -- 3. Cap nhat bang gia cuoc theo dieu kien loc
    IF p_ty_le_dieu_chinh IS NOT NULL THEN
        UPDATE banggiacuoc
        SET don_gia = ROUND(don_gia * (1 + p_ty_le_dieu_chinh), 2)
        WHERE (p_ma_vung IS NULL OR ma_vung = p_ma_vung)
          AND (p_ma_dv IS NULL OR ma_dv = p_ma_dv)
          AND (p_khoi_luong_tu IS NULL OR khoi_luong_tu >= p_khoi_luong_tu)
          AND (p_khoi_luong_den IS NULL OR khoi_luong_den <= p_khoi_luong_den);
    ELSE
        UPDATE banggiacuoc
        SET don_gia = ROUND(p_don_gia_moi, 2)
        WHERE (p_ma_vung IS NULL OR ma_vung = p_ma_vung)
          AND (p_ma_dv IS NULL OR ma_dv = p_ma_dv)
          AND (p_khoi_luong_tu IS NULL OR khoi_luong_tu >= p_khoi_luong_tu)
          AND (p_khoi_luong_den IS NULL OR khoi_luong_den <= p_khoi_luong_den);
    END IF;

    GET DIAGNOSTICS v_count = ROW_COUNT;
    p_so_bac_cap_nhat := v_count;

    IF v_count = 0 THEN
        RAISE NOTICE 'Khong co bac gia nao thoa man dieu kien de dieu chinh';
    ELSE
        RAISE NOTICE 'Da dieu chinh thanh cong % bac gia cuoc', v_count;
    END IF;
EXCEPTION
    WHEN OTHERS THEN
        RAISE EXCEPTION 'Khong the dieu chinh bang gia: %', SQLERRM
            USING ERRCODE = SQLSTATE;
END;
$$;