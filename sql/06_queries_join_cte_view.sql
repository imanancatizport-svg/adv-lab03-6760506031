-- ============================================================================
-- LAB 3: JOIN (>= 3 ตาราง), GROUP BY / HAVING, CTE และ VIEW
-- ผู้จัดทำ: นายอนันต์ มะดาแฮ (รหัสนักศึกษา 6760506031)
-- ============================================================================

-- 1) INNER JOIN 4 ตาราง (students + departments + enrollments + courses)
SELECT
    s.student_code,
    s.full_name,
    d.dept_code,
    c.course_code,
    c.course_name,
    e.semester,
    e.score,
    e.grade
FROM students s
INNER JOIN departments d ON s.dept_id = d.dept_id
INNER JOIN enrollments e ON s.student_id = e.student_id
INNER JOIN courses c     ON e.course_id = c.course_id
ORDER BY s.student_code, c.course_code
LIMIT 12;

-- 2) LEFT JOIN 3 ตาราง (แสดงนักศึกษาทุกคนรวมถึงผู้ที่ยังไม่ได้ลงทะเบียนเรียน)
SELECT
    s.student_code,
    s.full_name,
    d.dept_code,
    COALESCE(c.course_code, 'ยังไม่ได้ลงทะเบียน') AS course_code,
    e.grade
FROM students s
INNER JOIN departments d ON s.dept_id = d.dept_id
LEFT JOIN enrollments e  ON s.student_id = e.student_id
LEFT JOIN courses c      ON e.course_id = c.course_id
WHERE e.enrollment_id IS NULL OR s.student_code = '6760506031'
ORDER BY s.student_code;

-- 3) GROUP BY และ HAVING (สรุปรายวิชาที่มีผู้ลงทะเบียน >= 2 คน พร้อมคะแนนเฉลี่ย)
SELECT
    c.course_code,
    c.course_name,
    COUNT(e.enrollment_id) AS total_students,
    ROUND(AVG(e.score), 2) AS avg_score,
    MAX(e.score)           AS max_score,
    MIN(e.score)           AS min_score
FROM courses c
INNER JOIN enrollments e ON c.course_id = e.course_id
GROUP BY c.course_id, c.course_code, c.course_name
HAVING COUNT(e.enrollment_id) >= 2
ORDER BY avg_score DESC;

-- 4) CTE (Common Table Expression): จัดอันดับนักศึกษาตามคะแนนเฉลี่ยและหน่วยกิตรวม
WITH student_performance AS (
    SELECT
        s.student_code,
        s.full_name,
        d.dept_code,
        COUNT(e.enrollment_id) AS courses_taken,
        SUM(c.credits)         AS total_credits,
        ROUND(AVG(e.score), 2) AS avg_score
    FROM students s
    INNER JOIN departments d ON s.dept_id = d.dept_id
    INNER JOIN enrollments e ON s.student_id = e.student_id
    INNER JOIN courses c     ON e.course_id = c.course_id
    GROUP BY s.student_id, s.student_code, s.full_name, d.dept_code
)
SELECT
    RANK() OVER (ORDER BY avg_score DESC) AS rank_no,
    student_code,
    full_name,
    dept_code,
    courses_taken,
    total_credits,
    avg_score
FROM student_performance
ORDER BY rank_no, student_code;

-- 5) VIEW: สร้าง View สรุปผลการลงทะเบียนของนักศึกษา (vw_student_transcript)
CREATE OR REPLACE VIEW vw_student_transcript AS
SELECT
    s.student_code,
    s.full_name,
    d.dept_name,
    c.course_code,
    c.course_name,
    c.credits,
    e.semester,
    e.score,
    e.grade
FROM enrollments e
INNER JOIN students s    ON e.student_id = s.student_id
INNER JOIN departments d ON s.dept_id = d.dept_id
INNER JOIN courses c     ON e.course_id = c.course_id;

-- เรียกใช้งาน VIEW
SELECT student_code, full_name, course_code, credits, semester, score, grade
FROM vw_student_transcript
WHERE student_code = '6760506031'
ORDER BY course_code;
