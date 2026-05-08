-- 1. Xóa trigger cũ bị lỗi logic (lỗi dùng NEW thay vì OLD)
DROP TRIGGER IF EXISTS PreventStatusRevert;

-- 2. Thiết lập DELIMITER để định nghĩa Trigger mới
DELIMITER //

CREATE TRIGGER PreventStatusRevert
BEFORE UPDATE ON Appointments
FOR EACH ROW
BEGIN
/* PHÂN TÍCH LOGIC:
	- OLD.status: Trạng thái hiện tại đang nằm trong Database.
	- Nếu OLD.status đã là 'Completed', nghĩa là hồ sơ đã "đóng sổ".
	- Trigger sẽ chặn đứng mọi hành vi chỉnh sửa dữ liệu của hồ sơ này.
*/
    
    IF OLD.status = 'Completed' THEN
        SIGNAL SQLSTATE '45000' 
        SET MESSAGE_TEXT = 'Lỗi: Tuyệt đối không được phép thay đổi trạng thái của những lịch khám đã Completed!';
    END IF;
    
END //

DELIMITER ;

-- 3. TEST CASE (Dùng để kiểm tra)
UPDATE Appointments SET status = 'Completed' WHERE appointment_id = 104 AND status = 'Pending';

-- Vi phạm: Sửa bất kỳ thông tin gì khi status đã là Completed (Sẽ bị báo lỗi)
UPDATE Appointments SET status = 'Pending' WHERE appointment_id = 104;