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
