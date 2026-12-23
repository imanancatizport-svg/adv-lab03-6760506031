-- ============================================================================
-- LAB 3: ทดสอบ Transaction (BEGIN -> UPDATE -> SELECT -> ROLLBACK -> SELECT และ COMMIT)
-- ผู้จัดทำ: นายอนันต์ มะดาแฮ (รหัสนักศึกษา 6760506031)
-- ============================================================================

-- กรณีที่ 1: ทดสอบ ROLLBACK (ยกเลิกการเปลี่ยนแปลงกลับสู่ค่าเดิม)
-- (ก) ตรวจสอบค่า GPA เดิมก่อนเริ่ม Transaction
SELECT student_code, full_name, gpa
FROM students
WHERE student_code = '6760506031';

BEGIN;

-- (ข) แก้ไข GPA ชั่วคราวภายใน Transaction
UPDATE students
SET gpa = 2.00
WHERE student_code = '6760506031';

-- (ค) ตรวจสอบค่าภายใน Transaction (ก่อน ROLLBACK) -> จะเห็น gpa = 2.00
SELECT student_code, full_name, gpa
FROM students
WHERE student_code = '6760506031';

ROLLBACK;

-- (ง) ตรวจสอบค่าหลัง ROLLBACK -> ค่าต้องกลับมาเป็น 3.65 เหมือนเดิม
SELECT student_code, full_name, gpa
FROM students
WHERE student_code = '6760506031';

-- กรณีที่ 2: ทดสอบ COMMIT (ยืนยันการบันทึกถาวร)
BEGIN;

UPDATE students
SET gpa = 3.70
WHERE student_code = '6760506031';

COMMIT;

-- ตรวจสอบค่าหลัง COMMIT -> ค่าเปลี่ยนเป็น 3.70 ถาวร
SELECT student_code, full_name, gpa
FROM students
WHERE student_code = '6760506031';
