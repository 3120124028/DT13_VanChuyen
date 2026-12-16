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