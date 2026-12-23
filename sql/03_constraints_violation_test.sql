-- ============================================================================
-- LAB 3: ทดสอบ Constraint Violation (4 รูปแบบ: FK, UNIQUE, CHECK, NOT NULL)
-- ผู้จัดทำ: นายอนันต์ มะดาแฮ (รหัสนักศึกษา 6760506031)
-- หมายเหตุ: คำสั่งด้านล่างจงใจให้เกิด ERROR เพื่อยืนยันการทำงานของ Constraints
-- ============================================================================

-- [Test 1] Foreign Key Violation: student_id = 9999 ไม่มีอยู่ในตาราง students
INSERT INTO enrollments (student_id, course_id, semester, score, grade)
VALUES (9999, 1, '2/2569', 80.00, 'A');

-- [Test 2] UNIQUE Violation: รหัสนักศึกษา 6760506031 ซ้ำกับข้อมูลที่มีอยู่แล้ว
INSERT INTO students (student_code, full_name, email, dept_id, gpa, enroll_year)
VALUES ('6760506031', 'นายทดสอบ รหัสซ้ำ', 'dup6031@pnu.ac.th', 1, 3.50, 2567);

-- [Test 3] CHECK Violation: ค่า GPA = 4.75 เกินขอบเขตที่กำหนด (0.00 - 4.00)
INSERT INTO students (student_code, full_name, email, dept_id, gpa, enroll_year)
VALUES ('6760509999', 'นายทดสอบ เกรดเกิน', 'overgpa@pnu.ac.th', 1, 4.75, 2567);

-- [Test 4] NOT NULL Violation: ชื่อรายวิชา (course_name) เป็น NULL
INSERT INTO courses (course_code, course_name, credits, dept_id)
VALUES ('05-104-999', NULL, 3, 1);

-- [Test 5] ON DELETE RESTRICT Violation: ลบสาขาวิชาที่ยังมีนักศึกษาสังกัดอยู่
DELETE FROM departments WHERE dept_code = 'CPE';
