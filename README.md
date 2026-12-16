# DT13_VanChuyen

Đề tài 13: Phí vận chuyển và ngày giao hàng.

## Chạy bằng pgAdmin 4

Yêu cầu PostgreSQL đang chạy và đã kết nối được bằng pgAdmin 4. Không cần `psql` hoặc `createdb` trong `PATH`.

### 1. Tạo database kiểm thử trống

1. Mở pgAdmin 4 và kết nối tới PostgreSQL server.
2. Trong cây **Object Explorer**, nhấp phải **Databases** → **Create** → **Database...**
3. Đặt tên database, ví dụ `dt13_vanchuyen_test`; chọn tài khoản hiện tại làm **Owner** rồi nhấn **Save**.
4. Nhấp phải database vừa tạo → **Query Tool**.

Chỉ dùng database mới này để kiểm thử. `01_schema.sql` có lệnh xóa và tạo lại các bảng.

### 2. Chạy các file theo đúng thứ tự

Trong Query Tool, mở từng file bằng nút **Open File** (biểu tượng thư mục), rồi nhấn **Execute/Refresh** (biểu tượng tia sét hoặc `F5`). Chạy xong file hiện tại và xác nhận không có lỗi trước khi mở file tiếp theo. Giữ nguyên kết nối tới `dt13_vanchuyen_test` cho toàn bộ các bước.

Chạy lần lượt:

1. `src/01_schema.sql` — tạo bảng và ràng buộc.
2. `src/02_data.sql` — nạp dữ liệu mẫu.
3. `src/03_queries_views.sql` — chạy truy vấn và tạo view.
4. `src/05_functions.sql` — tạo các function.
5. `src/04_procedures.sql` — tạo các procedure phụ thuộc vào function.
6. `src/06_triggers.sql` — tạo trigger.
7. `src/07_tests.sql` — chạy các ca kiểm thử và sinh 250 đơn vận.

Trong pgAdmin, các câu `SELECT` ở file truy vấn có thể tạo nhiều tab kết quả; đó là kết quả truy vấn, không phải lỗi. `NOTICE` từ các ca kiểm thử cũng là bình thường. Nếu có thông báo `ERROR`, dừng tại đó và xử lý lỗi trước khi chạy tiếp.

### 3. Xác nhận kết quả

Sau khi `07_tests.sql` chạy xong, mở Query Tool trên cùng database và chạy:

```sql
SELECT COUNT(*) AS tong_so_don
FROM donvan;
```

Trên database mới, kết quả mong đợi là `252`: một đơn từ ca hợp lệ, 250 đơn sinh tự động và một đơn `Da giao` dùng để kiểm thử trigger/thống kê. Trong tab **Messages**, các ca kiểm thử thành công sẽ có thông báo `PASS`, bao gồm `PASS: Da tao 250 don van kiem thu`.

Nếu muốn chạy lại toàn bộ, hãy tạo một database kiểm thử mới và lặp lại thứ tự trên. Chạy riêng `07_tests.sql` lần nữa sẽ thêm 250 đơn và không phải là lần chạy sạch.
