-- ============================================================================
-- TRIGGER 2: Chan xoa don van dang giao hoac da giao
-- Tac gia: Nguyen Huy Tuan
-- ============================================================================

-- Tac gia: Nguyen Huy Tuan
CREATE OR REPLACE FUNCTION fn_chan_xoa_donvan()
RETURNS TRIGGER
LANGUAGE plpgsql
AS $$
BEGIN
    -- Kiem tra trang thai cu (OLD) truoc khi xoa
    IF OLD.trang_thai IN ('Dang giao', 'Da giao') THEN
        RAISE EXCEPTION 'Khong the xoa don van ma % vi don dang o trang thai "%". Chi duoc xoa don "Cho lay hang" hoac "Da huy".', 
            OLD.ma_don, OLD.trang_thai;
    END IF;
    
    RETURN OLD;
END;
$$;

-- Tac gia: Nguyen Huy Tuan
DROP TRIGGER IF EXISTS trg_chan_xoa_donvan ON donvan;
CREATE TRIGGER trg_chan_xoa_donvan
BEFORE DELETE ON donvan
FOR EACH ROW
EXECUTE FUNCTION fn_chan_xoa_donvan();
-- ============================================================================
-- TRIGGER 1: Kiem tra rang buoc gia cuoc va bac khoi luong truoc khi INSERT/UPDATE
-- Tac gia: Bao (feature/bao)
-- ============================================================================

CREATE OR REPLACE FUNCTION fn_kiem_tra_banggiacuoc()
RETURNS TRIGGER
LANGUAGE plpgsql
AS $$
BEGIN
    -- Chan gia cuoc am hoac bang 0
    IF NEW.don_gia IS NULL OR NEW.don_gia <= 0 THEN
        RAISE EXCEPTION 'Gia cuoc (don_gia = %) khong hop le. Don gia phai lon hon 0.', NEW.don_gia;
    END IF;

    -- Chan bac khoi luong khong hop le
    IF NEW.khoi_luong_tu IS NULL OR NEW.khoi_luong_den IS NULL
       OR NEW.khoi_luong_tu < 0 OR NEW.khoi_luong_den <= NEW.khoi_luong_tu THEN
        RAISE EXCEPTION 'Khoang khoi luong [% - %] khong hop le.', NEW.khoi_luong_tu, NEW.khoi_luong_den;
    END IF;

    RETURN NEW;
END;
$$;

DROP TRIGGER IF EXISTS trg_before_iu_banggiacuoc ON banggiacuoc;
CREATE TRIGGER trg_before_iu_banggiacuoc
BEFORE INSERT OR UPDATE ON banggiacuoc
FOR EACH ROW
EXECUTE FUNCTION fn_kiem_tra_banggiacuoc();


-- ============================================================================
-- TRIGGER 3: Ghi nhat ky khi trang thai don van thay doi (AFTER UPDATE)
-- Tac gia: Bao
-- ============================================================================

CREATE OR REPLACE FUNCTION fn_ghi_nhat_ky_trang_thai_donvan()
RETURNS TRIGGER
LANGUAGE plpgsql
AS $$
BEGIN
    IF NEW.trang_thai IS DISTINCT FROM OLD.trang_thai THEN
        INSERT INTO nhatkytrangthaidon (
            ma_don,
            trang_thai_cu,
            trang_thai_moi,
            nguoi_thay_doi,
            thoi_diem_thay_doi
        )
        VALUES (
            NEW.ma_don,
            OLD.trang_thai,
            NEW.trang_thai,
            current_user,
            CURRENT_TIMESTAMP
        );
    END IF;

    RETURN NEW;
END;
$$;

DROP TRIGGER IF EXISTS trg_after_update_donvan_nhatky ON donvan;
CREATE TRIGGER trg_after_update_donvan_nhatky
AFTER UPDATE OF trang_thai ON donvan
FOR EACH ROW
EXECUTE FUNCTION fn_ghi_nhat_ky_trang_thai_donvan();