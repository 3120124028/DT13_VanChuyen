-- ============================================================================
-- DE TAI 13: PHI VAN CHUYEN VA NGAY GIAO HANG
-- Tep: 04_procedures.sql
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
