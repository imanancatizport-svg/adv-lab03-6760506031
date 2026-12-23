-- ============================================================================
-- LAB 3: ทดสอบ CRUD (CREATE/INSERT, READ/SELECT, UPDATE, DELETE)
-- ผู้จัดทำ: นายอนันต์ มะดาแฮ (รหัสนักศึกษา 6760506031)
-- ============================================================================

-- 1) CREATE (INSERT): เพิ่มนักศึกษาชั่วคราว 1 คน พร้อมลงทะเบียน 1 วิชา
INSERT INTO students (student_code, full_name, email, dept_id, gpa, enroll_year, status)
VALUES ('6760506099', 'นายทดสอบ ซีอาร์ยูดี', '6760506099@pnu.ac.th', 1, 3.20, 2567, 'ACTIVE')
RETURNING student_id, student_code, full_name, gpa;

-- 2) READ (SELECT แบบมีเงื่อนไข WHERE, ORDER BY, LIMIT)
SELECT student_code, full_name, gpa, status
FROM students
WHERE dept_id = 1 AND gpa >= 3.40
ORDER BY gpa DESC
LIMIT 6;

-- 3) UPDATE (แก้ไขข้อมูลแบบมีเงื่อนไข WHERE)
UPDATE students
SET gpa = 3.55
WHERE student_code = '6760506099'
RETURNING student_id, student_code, full_name, gpa;

-- 4) DELETE (ลบข้อมูลแบบมีเงื่อนไข WHERE)
DELETE FROM students
WHERE student_code = '6760506099'
RETURNING student_id, student_code, full_name;

-- ตรวจสอบว่าลบเรียบร้อยแล้ว
SELECT COUNT(*) AS remaining_test_student
FROM students
WHERE student_code = '6760506099';
