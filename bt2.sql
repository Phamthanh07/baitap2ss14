USE RikkeiClinicDB;

-- 1. Xóa thủ tục cũ không an toàn
DROP PROCEDURE IF EXISTS TransferBed;

-- 2. Tạo thủ tục mới có bảo vệ bằng Transaction
DELIMITER //

CREATE PROCEDURE TransferBed(
    IN p_patient_id INT, 
    IN p_new_bed_id INT
)
BEGIN
    -- Nếu xảy ra bất kỳ lỗi hệ thống nào (SQLEXCEPTION), tự động nhảy vào đây
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK; -- Hủy bỏ mọi thay đổi, trả bệnh nhân về lại giường cũ ban đầu
        RESIGNAL; -- Hiển thị thông báo lỗi hệ thống lên màn hình
    END;

    -- Bắt đầu mở một khối giao dịch an toàn
    START TRANSACTION;

    -- Thao tác 1: Giải phóng giường cũ (Đổi giường cũ của bệnh nhân này thành NULL)
    UPDATE Beds 
    SET patient_id = NULL 
    WHERE patient_id = p_patient_id;

    -- Thao tác 2: Gán bệnh nhân vào giường mới
    UPDATE Beds 
    SET patient_id = p_patient_id 
    WHERE bed_id = p_new_bed_id;

    -- Nếu cả 2 lệnh trên đều chạy thành công mà không lỗi, lưu dữ liệu vĩnh viễn
    COMMIT;

END //

DELIMITER ;