-- ============================================================================
-- DE TAI 13: PHI VAN CHUYEN VA NGAY GIAO HANG
-- Tep: 05_functions.sql
-- ============================================================================

-- Tac gia: Hoang Thi Nhu Quynh
-- Mo ta: Function 1 - Tinh phi van chuyen luy tien theo bac khoi luong, vung va loai dich vu
CREATE OR REPLACE FUNCTION fn_tinh_phi_van_chuyen(
    p_ma_vung VARCHAR,
    p_ma_dv VARCHAR,
    p_khoi_luong NUMERIC
)
RETURNS NUMERIC
LANGUAGE plpgsql
STABLE
AS $$
DECLARE
    v_tong_phi NUMERIC(12, 2) := 0;
    v_kl_bac NUMERIC(10, 2) := 0;
    v_co_bang_gia BOOLEAN := FALSE;
    r RECORD;
BEGIN
    -- 1. Kiem tra tinh hop le cua du lieu dau vao
    IF p_khoi_luong IS NULL OR p_khoi_luong <= 0 THEN
        RAISE EXCEPTION 'Khoi luong don hang phai lon hon 0 (gia tri nhan duoc: %)', p_khoi_luong;
    END IF;

    IF p_ma_vung IS NULL OR p_ma_dv IS NULL THEN
        RAISE EXCEPTION 'Ma vung va ma loai dich vu khong duoc de trong';
    END IF;

    -- 2. Duyet tung bac khoi luong trong banggiacuoc de tinh cuoc luy tien
    FOR r IN
        SELECT khoi_luong_tu, khoi_luong_den, don_gia
        FROM banggiacuoc
        WHERE ma_vung = p_ma_vung
          AND ma_dv = p_ma_dv
        ORDER BY khoi_luong_tu ASC
    LOOP
        v_co_bang_gia := TRUE;

        IF p_khoi_luong > r.khoi_luong_tu THEN
            v_kl_bac := LEAST(p_khoi_luong, r.khoi_luong_den) - r.khoi_luong_tu;
            v_tong_phi := v_tong_phi + (v_kl_bac * r.don_gia);
        END IF;
    END LOOP;

    -- 3. Bat loi neu khong tim thay bieu gia hoac tinh ra phi <= 0
    IF NOT v_co_bang_gia OR v_tong_phi <= 0 THEN
        RAISE EXCEPTION 'Khong tim thay bieu gia hop le cho vung % va dich vu %', p_ma_vung, p_ma_dv;
    END IF;

    RETURN ROUND(v_tong_phi, 2);
END;
$$;