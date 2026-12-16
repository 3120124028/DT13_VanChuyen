-- ============================================================================
-- KIEM THU TRIGGER 2 (trg_chan_xoa_donvan)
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
