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
    v_khoi_luong_toi_da NUMERIC(10, 2) := 0;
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
        v_khoi_luong_toi_da := GREATEST(v_khoi_luong_toi_da, r.khoi_luong_den);

        IF p_khoi_luong > r.khoi_luong_tu THEN
            v_kl_bac := LEAST(p_khoi_luong, r.khoi_luong_den) - r.khoi_luong_tu;
            v_tong_phi := v_tong_phi + (v_kl_bac * r.don_gia);
        END IF;
    END LOOP;

    -- 3. Bat loi neu khong tim thay bieu gia hoac khoi luong vuot muc da khai bao
    IF NOT v_co_bang_gia THEN
        RAISE EXCEPTION 'Khong tim thay bieu gia hop le cho vung % va dich vu %', p_ma_vung, p_ma_dv;
    END IF;

    IF p_khoi_luong > v_khoi_luong_toi_da THEN
        RAISE EXCEPTION
            'Khoi luong % vuot muc toi da % kg cho vung % va dich vu %',
            p_khoi_luong, v_khoi_luong_toi_da, p_ma_vung, p_ma_dv;
    END IF;

    IF v_tong_phi <= 0 THEN
        RAISE EXCEPTION 'Khong tim thay bieu gia hop le cho vung % va dich vu %', p_ma_vung, p_ma_dv;
    END IF;

    RETURN ROUND(v_tong_phi, 2);
END;
$$;

-- Tac gia: Phan Thi Cam Tu
-- Mo ta: Function 2 - Uoc tinh ngay giao hang bo qua Chu nhat va ngay nghi le
CREATE OR REPLACE FUNCTION fn_uoc_tinh_ngay_giao(
    p_ngay_gui DATE,
    p_ma_vung VARCHAR(10),
    p_ma_dv VARCHAR(10)
)
RETURNS DATE
LANGUAGE plpgsql
STABLE
AS $$
DECLARE
    v_ngay_chuan INT;
    v_he_so NUMERIC(3, 2);
    v_so_ngay_can_giao INT;
    v_ngay_du_kien DATE := p_ngay_gui;
    v_so_ngay_da_dem INT := 0;
BEGIN
    -- 1. Kiem tra du lieu dau vao co ban
    IF p_ngay_gui IS NULL THEN
        RAISE EXCEPTION 'Loi: Ngay gui khong duoc de trong (NULL).';
    END IF;

    -- 2. Lay so ngay giao chuan theo vung
    SELECT so_ngay_giao_du_kien INTO v_ngay_chuan
    FROM vung_giaohang
    WHERE ma_vung = p_ma_vung;

    IF NOT FOUND THEN
        RAISE EXCEPTION 'Loi: Ma vung "%" khong ton tai trong he thong.', p_ma_vung;
    END IF;

    -- 3. Lay he so thoi gian theo loai dich vu
    SELECT he_so_thoi_gian INTO v_he_so
    FROM loaidichvu
    WHERE ma_dv = p_ma_dv;

    IF NOT FOUND THEN
        RAISE EXCEPTION 'Loi: Ma dich vu "%" khong ton tai trong he thong.', p_ma_dv;
    END IF;

    -- 4. Tinh tong so ngay lam viec can thiet (lam tron len, toi thieu 1 ngay)
    v_so_ngay_can_giao := GREATEST(1, CEIL(v_ngay_chuan * v_he_so)::INT);

    -- 5. Vong lap cong tung ngay va bo qua Chu nhat (DOW = 0) cung ngay nghi le
    WHILE v_so_ngay_da_dem < v_so_ngay_can_giao LOOP
        v_ngay_du_kien := v_ngay_du_kien + 1;

        IF EXTRACT(DOW FROM v_ngay_du_kien) <> 0
           AND NOT EXISTS (
               SELECT 1
               FROM ngaynghi nn
               WHERE nn.ngay_nghi = v_ngay_du_kien
           ) THEN
            v_so_ngay_da_dem := v_so_ngay_da_dem + 1;
        END IF;
    END LOOP;

    RETURN v_ngay_du_kien;
END;
$$;
-- ============================================================================
-- Tac gia: Quìn Trần
-- Function 3: Thong ke doanh thu theo vung giao hang
-- ============================================================================

CREATE OR REPLACE FUNCTION fn_thong_ke_doanh_thu_theo_vung()
RETURNS TABLE (
    ma_vung VARCHAR,
    ten_vung VARCHAR,
    tong_so_don BIGINT,
    tong_doanh_thu NUMERIC
)
LANGUAGE plpgsql
STABLE
AS $$
BEGIN
    RETURN QUERY
    SELECT
        v.ma_vung,
        v.ten_vung,
        COUNT(d.ma_don),
        COALESCE(SUM(d.phi_van_chuyen), 0)
    FROM vung_giaohang v
    LEFT JOIN donvan d
        ON v.ma_vung = d.ma_vung
        AND d.trang_thai = 'Da giao'
    GROUP BY v.ma_vung, v.ten_vung
    ORDER BY COALESCE(SUM(d.phi_van_chuyen), 0) DESC;
END;
$$;