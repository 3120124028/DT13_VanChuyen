-- ============================================================================
-- DE TAI 13: PHI VAN CHUYEN VA NGAY GIAO HANG
-- Tep: 03_queries_views.sql (Phan 1: 06 truy van nghiep vu)
-- Tac gia: Nguyen Huy Tuan
-- ============================================================================

-- Truy van 1 (JOIN nhieu bang): Hien thi thong tin chi tiet cac don van kem ten khach hang, ten vung va ten loai dich vu
SELECT 
    dv.ma_don,
    kh.ho_ten AS ten_khach_hang,
    kh.so_dien_thoai,
    vg.ten_vung,
    ldv.ten_dv,
    dv.khoi_luong,
    dv.phi_van_chuyen,
    dv.ngay_gui,
    dv.ngay_giao_du_kien,
    dv.trang_thai
FROM donvan dv
INNER JOIN khachhang kh ON dv.ma_kh = kh.ma_kh
INNER JOIN vung_giaohang vg ON dv.ma_vung = vg.ma_vung
INNER JOIN loaidichvu ldv ON dv.ma_dv = ldv.ma_dv
ORDER BY dv.ngay_gui DESC, dv.ma_don DESC;

-- Truy van 2 (GROUP BY + HAVING): Thong ke tong so don va tong doanh thu theo tung vung giao hang (chi lay vung co doanh thu > 100.000)
SELECT 
    vg.ma_vung,
    vg.ten_vung,
    COUNT(dv.ma_don) AS tong_so_don,
    SUM(dv.phi_van_chuyen) AS tong_doanh_thu
FROM vung_giaohang vg
LEFT JOIN donvan dv ON vg.ma_vung = dv.ma_vung AND dv.trang_thai <> 'Da huy'
GROUP BY vg.ma_vung, vg.ten_vung
HAVING COALESCE(SUM(dv.phi_van_chuyen), 0) > 100000
ORDER BY tong_doanh_thu DESC;

-- Truy van 3 (Truy van long - Subquery): Tim cac don van co phi van chuyen cao hon muc phi trung binh cua toan he thong
SELECT 
    ma_don,
    ma_kh,
    ma_vung,
    khoi_luong,
    phi_van_chuyen,
    trang_thai
FROM donvan
WHERE phi_van_chuyen > (
    SELECT AVG(phi_van_chuyen) 
    FROM donvan 
    WHERE trang_thai <> 'Da huy'
)
ORDER BY phi_van_chuyen DESC;

-- Truy van 4 (Truy van long voi NOT EXISTS): Liet ke cac khach hang chua tung phat sinh don van nao
SELECT 
    kh.ma_kh,
    kh.ho_ten,
    kh.so_dien_thoai,
    kh.dia_chi
FROM khachhang kh
WHERE NOT EXISTS (
    SELECT 1 
    FROM donvan dv 
    WHERE dv.ma_kh = kh.ma_kh
);

-- Truy van 5 (CTE - Bieu thuc bang chung): Thong ke ty le giao hang thanh cong theo tung loai dich vu
WITH thong_ke_dv AS (
    SELECT 
        ma_dv,
        COUNT(*) AS tong_don,
        COUNT(*) FILTER (WHERE trang_thai = 'Da giao') AS don_thanh_cong
    FROM donvan
    GROUP BY ma_dv
)
SELECT 
    ldv.ma_dv,
    ldv.ten_dv,
    COALESCE(tk.tong_don, 0) AS tong_don,
    COALESCE(tk.don_thanh_cong, 0) AS don_thanh_cong,
    CASE 
        WHEN COALESCE(tk.tong_don, 0) = 0 THEN 0
        ELSE ROUND((tk.don_thanh_cong::NUMERIC / tk.tong_don) * 100, 2)
    END AS ty_le_thanh_cong_phan_tram
FROM loaidichvu ldv
LEFT JOIN thong_ke_dv tk ON ldv.ma_dv = tk.ma_dv;

-- Truy van 6 (Phep toan tap hop - EXCEPT): Tim ma cac vung giao hang da co bang gia cuoc nhung chua phat sinh don van nao
SELECT DISTINCT ma_vung 
FROM banggiacuoc
EXCEPT
SELECT DISTINCT ma_vung 
FROM donvan;


-- ============================================================================
-- Tac gia: Quin Tran
-- VIEW: Tra cuu thong tin chi tiet don van
-- ============================================================================

CREATE OR REPLACE VIEW vw_chi_tiet_don_van AS
SELECT
    d.ma_don,
    k.ho_ten,
    k.so_dien_thoai,
    v.ten_vung,
    dv.ten_dv,
    d.khoi_luong,
    d.ngay_gui,
    d.ngay_giao_du_kien,
    d.phi_van_chuyen,
    d.trang_thai
FROM donvan d
JOIN khachhang k
    ON d.ma_kh = k.ma_kh
JOIN vung_giaohang v
    ON d.ma_vung = v.ma_vung
JOIN loaidichvu dv
    ON d.ma_dv = dv.ma_dv;


-- ============================================================================
-- Tac gia: Quin Tran
-- MATERIALIZED VIEW: Thong ke doanh thu theo thang va vung
-- ============================================================================

CREATE MATERIALIZED VIEW mv_doanh_thu_theo_thang AS
SELECT
    DATE_TRUNC('month', d.ngay_gui)::DATE AS thang,
    v.ma_vung,
    v.ten_vung,
    COUNT(d.ma_don) AS tong_so_don,
    SUM(d.phi_van_chuyen) AS tong_doanh_thu
FROM donvan d
JOIN vung_giaohang v
    ON d.ma_vung = v.ma_vung
WHERE d.trang_thai = 'Da giao'
GROUP BY
    DATE_TRUNC('month', d.ngay_gui)::DATE,
    v.ma_vung,
    v.ten_vung;