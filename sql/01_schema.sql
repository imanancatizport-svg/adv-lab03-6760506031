-- ============================================================================
-- LAB 3 (ปฏิบัติการครั้งที่ 4): SQL Database - Schema & Constraints (3NF)
-- รายวิชา: 05-104-221 / 05-104-223 วิศวกรรมคอมพิวเตอร์
-- ผู้จัดทำ: นายอนันต์ มะดาแฮ (รหัสนักศึกษา 6760506031)
-- ระบบฐานข้อมูล: ระบบนักศึกษา รายวิชา และการลงทะเบียน (PostgreSQL)
-- ============================================================================

-- ล้างตารางเดิมหากมีอยู่ (เพื่อรันซ้ำได้อย่างสะอาด)
DROP VIEW IF EXISTS vw_student_transcript CASCADE;
DROP VIEW IF EXISTS vw_course_enrollment_summary CASCADE;
DROP TABLE IF EXISTS study_logs CASCADE;
DROP TABLE IF EXISTS enrollments CASCADE;
DROP TABLE IF EXISTS courses CASCADE;
DROP TABLE IF EXISTS students CASCADE;
DROP TABLE IF EXISTS departments CASCADE;

-- ----------------------------------------------------------------------------
-- 1. ตาราง departments (สาขาวิชา/ภาควิชา) — แยกเพื่อลด Transitive Dependency (3NF)
-- ----------------------------------------------------------------------------
CREATE TABLE departments (
    dept_id      SERIAL PRIMARY KEY,
    dept_code    VARCHAR(10)  NOT NULL UNIQUE,
    dept_name    VARCHAR(120) NOT NULL,
    faculty_name VARCHAR(120) NOT NULL,
    created_at   TIMESTAMP    NOT NULL DEFAULT CURRENT_TIMESTAMP
);

-- ----------------------------------------------------------------------------
-- 2. ตาราง students (ข้อมูลนักศึกษา)
-- ----------------------------------------------------------------------------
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

-- ----------------------------------------------------------------------------
-- 3. ตาราง courses (ข้อมูลรายวิชา)
-- ----------------------------------------------------------------------------
CREATE TABLE courses (
    course_id    SERIAL PRIMARY KEY,
    course_code  VARCHAR(15)  NOT NULL UNIQUE,
    course_name  VARCHAR(150) NOT NULL,
    credits      INT          NOT NULL CHECK (credits BETWEEN 1 AND 6),
    dept_id      INT          NOT NULL REFERENCES departments(dept_id) ON DELETE RESTRICT,
    max_seats    INT          NOT NULL DEFAULT 40 CHECK (max_seats > 0 AND max_seats <= 200),
    created_at   TIMESTAMP    NOT NULL DEFAULT CURRENT_TIMESTAMP
);

-- ----------------------------------------------------------------------------
-- 4. ตาราง enrollments (การลงทะเบียนเรียน — แก้ความสัมพันธ์ M:N ให้อยู่ใน 2NF/3NF)
-- ----------------------------------------------------------------------------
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

-- ----------------------------------------------------------------------------
-- 5. ตาราง study_logs (ตารางทดสอบประสิทธิภาพ 1,000 แถวด้วย generate_series)
-- ----------------------------------------------------------------------------
CREATE TABLE study_logs (
    log_id       SERIAL PRIMARY KEY,
    student_id   INT          NOT NULL REFERENCES students(student_id) ON DELETE CASCADE,
    ref_code     VARCHAR(30)  NOT NULL,
    action_type  VARCHAR(30)  NOT NULL CHECK (action_type IN ('LOGIN', 'VIEW_COURSE', 'SUBMIT_LAB', 'DOWNLOAD_SLIDE', 'CHECK_GRADE')),
    ip_address   VARCHAR(45)  NOT NULL,
    detail_note  TEXT         NOT NULL,
    logged_at    TIMESTAMP    NOT NULL DEFAULT CURRENT_TIMESTAMP
);
