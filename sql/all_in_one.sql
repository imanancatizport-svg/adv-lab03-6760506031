-- ============================================================================
-- LAB 3 (ปฏิบัติการครั้งที่ 4): All-in-One SQL Script (Schema + Seed + View + Index)
-- ระบบฐานข้อมูลนักศึกษา รายวิชา และการลงทะเบียน (Normalized to 3NF)
-- ผู้จัดทำ: นายอนันต์ มะดาแฮ (รหัสนักศึกษา 6760506031)
-- ============================================================================

DROP VIEW IF EXISTS vw_student_transcript CASCADE;
DROP TABLE IF EXISTS study_logs CASCADE;
DROP TABLE IF EXISTS enrollments CASCADE;
DROP TABLE IF EXISTS courses CASCADE;
DROP TABLE IF EXISTS students CASCADE;
DROP TABLE IF EXISTS departments CASCADE;

CREATE TABLE departments (
    dept_id      SERIAL PRIMARY KEY,
    dept_code    VARCHAR(10)  NOT NULL UNIQUE,
    dept_name    VARCHAR(120) NOT NULL,
    faculty_name VARCHAR(120) NOT NULL,
    created_at   TIMESTAMP    NOT NULL DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE students (
    student_id   SERIAL PRIMARY KEY,
    student_code VARCHAR(10)   NOT NULL UNIQUE CHECK (student_code ~ '^[0-9]{10}$'),
    full_name    VARCHAR(120)  NOT NULL,
    email        VARCHAR(120)  NOT NULL UNIQUE CHECK (email LIKE '%@%.%'),
    dept_id      INT           NOT NULL REFERENCES departments(dept_id) ON DELETE RESTRICT,
    gpa          NUMERIC(3,2)  NOT NULL DEFAULT 0.00 CHECK (gpa >= 0.00 AND gpa <= 4.00),
    enroll_year  INT           NOT NULL CHECK (enroll_year BETWEEN 2560 AND 2580),
    status       VARCHAR(20)   NOT NULL DEFAULT 'ACTIVE'
                 CHECK (status IN ('ACTIVE', 'GRADUATED', 'SUSPENDED', 'WITHDRAWN')),
    created_at   TIMESTAMP     NOT NULL DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE courses (
    course_id    SERIAL PRIMARY KEY,
    course_code  VARCHAR(15)  NOT NULL UNIQUE,
    course_name  VARCHAR(150) NOT NULL,
    credits      INT          NOT NULL CHECK (credits BETWEEN 1 AND 6),
    dept_id      INT          NOT NULL REFERENCES departments(dept_id) ON DELETE RESTRICT,
    max_seats    INT          NOT NULL DEFAULT 40 CHECK (max_seats > 0 AND max_seats <= 200),
    created_at   TIMESTAMP    NOT NULL DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE enrollments (
    enrollment_id SERIAL PRIMARY KEY,
    student_id    INT          NOT NULL REFERENCES students(student_id) ON DELETE CASCADE,
    course_id     INT          NOT NULL REFERENCES courses(course_id)   ON DELETE RESTRICT,
    semester      VARCHAR(10)  NOT NULL CHECK (semester ~ '^[1-3]/25[0-9]{2}$'),
    score         NUMERIC(5,2) CHECK (score >= 0.00 AND score <= 100.00),
    grade         VARCHAR(2)   CHECK (grade IN ('A', 'B+', 'B', 'C+', 'C', 'D+', 'D', 'F', 'W') OR grade IS NULL),
    enrolled_at   TIMESTAMP    NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT uq_student_course_semester UNIQUE (student_id, course_id, semester)
);

CREATE TABLE study_logs (
    log_id       SERIAL PRIMARY KEY,
    student_id   INT          NOT NULL REFERENCES students(student_id) ON DELETE CASCADE,
    ref_code     VARCHAR(30)  NOT NULL,
    action_type  VARCHAR(30)  NOT NULL CHECK (action_type IN ('LOGIN', 'VIEW_COURSE', 'SUBMIT_LAB', 'DOWNLOAD_SLIDE', 'CHECK_GRADE')),
    ip_address   VARCHAR(45)  NOT NULL,
    detail_note  TEXT         NOT NULL,
    logged_at    TIMESTAMP    NOT NULL DEFAULT CURRENT_TIMESTAMP
);

INSERT INTO departments (dept_code, dept_name, faculty_name) VALUES
('CPE', 'วิศวกรรมคอมพิวเตอร์',            'คณะวิศวกรรมศาสตร์'),
('EE',  'วิศวกรรมไฟฟ้า',                  'คณะวิศวกรรมศาสตร์'),
('ME',  'วิศวกรรมเครื่องกล',               'คณะวิศวกรรมศาสตร์'),
('CE',  'วิศวกรรมโยธา',                   'คณะวิศวกรรมศาสตร์'),
('IE',  'วิศวกรรมอุตสาหการ',              'คณะวิศวกรรมศาสตร์'),
('CS',  'วิทยาการคอมพิวเตอร์',            'คณะวิทยาศาสตร์และเทคโนโลยี'),
('IT',  'เทคโนโลยีสารสนเทศ',              'คณะวิทยาศาสตร์และเทคโนโลยี'),
('DS',  'วิทยาการข้อมูลและการวิเคราะห์',    'คณะวิทยาศาสตร์และเทคโนโลยี'),
('AI',  'ปัญญาประดิษฐ์ประยุกต์',           'คณะวิศวกรรมศาสตร์'),
('SE',  'วิศวกรรมซอฟต์แวร์',              'คณะวิศวกรรมศาสตร์');

INSERT INTO students (student_code, full_name, email, dept_id, gpa, enroll_year, status) VALUES
('6760506031', 'นายอนันต์ มะดาแฮ',          '6760506031@pnu.ac.th', 1, 3.65, 2567, 'ACTIVE'),
('6760506030', 'นายฟีรดาวส์ สาแม',         '6760506030@pnu.ac.th', 1, 3.52, 2567, 'ACTIVE'),
('6760506001', 'นายอัฟฟาน เจ๊ะอาแว',        '6760506001@pnu.ac.th', 1, 3.40, 2567, 'ACTIVE'),
('6760506002', 'นางสาวนูรฮายาตี ดอเลาะ',    '6760506002@pnu.ac.th', 1, 3.78, 2567, 'ACTIVE'),
('6760506003', 'นายมูฮัมหมัดฟาอิส บือราเฮง', '6760506003@pnu.ac.th', 2, 3.15, 2567, 'ACTIVE'),
('6760506004', 'นางสาวซัลมา หะยีสาและ',    '6760506004@pnu.ac.th', 6, 3.85, 2567, 'ACTIVE'),
('6760506005', 'นายอับดุลเลาะ ยูโซะ',       '6760506005@pnu.ac.th', 7, 2.95, 2567, 'ACTIVE'),
('6760506006', 'นางสาวฟาตีมะห์ เจะมะ',     '6760506006@pnu.ac.th', 1, 3.60, 2567, 'ACTIVE'),
('6760506007', 'นายฮากีม มะลี',             '6760506007@pnu.ac.th', 9, 3.28, 2567, 'ACTIVE'),
('6760506008', 'นางสาวอามีนะห์ กาเดร์',     '6760506008@pnu.ac.th', 10, 3.45, 2567, 'ACTIVE'),
('6760506009', 'นายรุสลัน แวดอเลาะ',        '6760506009@pnu.ac.th', 2, 2.75, 2567, 'ACTIVE'),
('6760506010', 'นางสาวซูไฮลา มะแซ',        '6760506010@pnu.ac.th', 8, 3.90, 2567, 'ACTIVE');

INSERT INTO courses (course_code, course_name, credits, dept_id, max_seats) VALUES
('05-104-221', 'ปฏิบัติการวิศวกรรมคอมพิวเตอร์ขั้นสูง 2',  1, 1, 40),
('05-104-223', 'ปฏิบัติการฮาร์ดแวร์ทางวิศวกรรมคอมพิวเตอร์', 1, 1, 40),
('05-104-210', 'ระบบฐานข้อมูล (Database Systems)',       3, 1, 50),
('05-104-212', 'โครงสร้างข้อมูลและอัลกอริทึม',            3, 1, 50),
('05-104-215', 'เครือข่ายคอมพิวเตอร์',                   3, 1, 45),
('05-104-301', 'วิศวกรรมซอฟต์แวร์',                      3, 10, 45),
('05-104-305', 'ระบบปฏิบัติการ (Operating Systems)',     3, 1, 40),
('05-104-310', 'การพัฒนาเว็บแอปพลิเคชัน',                3, 7, 50),
('05-104-320', 'ปัญญาประดิษฐ์เบื้องต้น',                 3, 9, 40),
('05-104-330', 'ความมั่นคงปลอดภัยทางไซเบอร์',            3, 6, 35);

INSERT INTO enrollments (student_id, course_id, semester, score, grade) VALUES
(1, 1, '2/2569', 92.50, 'A'),
(1, 2, '2/2569', 88.00, 'A'),
(1, 3, '2/2569', 90.00, 'A'),
(1, 4, '2/2569', 84.50, 'A'),
(2, 1, '2/2569', 85.00, 'A'),
(2, 2, '2/2569', 78.50, 'B+'),
(2, 3, '2/2569', 82.00, 'A'),
(3, 1, '2/2569', 76.00, 'B+'),
(3, 3, '2/2569', 74.00, 'B'),
(4, 1, '2/2569', 94.00, 'A'),
(4, 3, '2/2569', 91.50, 'A'),
(4, 5, '2/2569', 86.00, 'A'),
(5, 2, '2/2569', 71.00, 'B'),
(5, 5, '2/2569', 68.50, 'C+'),
(6, 3, '2/2569', 95.00, 'A'),
(6, 8, '2/2569', 89.00, 'A'),
(7, 8, '2/2569', 64.00, 'C'),
(8, 1, '2/2569', 83.00, 'A'),
(8, 4, '2/2569', 79.00, 'B+'),
(9, 9, '2/2569', 81.50, 'A');

INSERT INTO study_logs (student_id, ref_code, action_type, ip_address, detail_note, logged_at)
SELECT
    ((g - 1) % 12) + 1,
    'LOG-' || LPAD(g::TEXT, 6, '0'),
    (ARRAY['LOGIN', 'VIEW_COURSE', 'SUBMIT_LAB', 'DOWNLOAD_SLIDE', 'CHECK_GRADE'])[((g - 1) % 5) + 1],
    '10.20.' || ((g / 256) % 255)::TEXT || '.' || ((g % 254) + 1)::TEXT,
    'Activity log #' || g::TEXT || ' for student portal session audit trail - course lab 05-104-223 SQL database performance benchmark record ' || REPEAT('X', 180),
    CURRENT_TIMESTAMP - ((1000 - g) || ' minutes')::INTERVAL
FROM generate_series(1, 1000) AS g;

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

CREATE INDEX idx_study_logs_ref_code ON study_logs (ref_code);
ANALYZE;
