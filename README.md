# LAB 3 (ปฏิบัติการครั้งที่ 4): SQL Database — ระบบนักศึกษา รายวิชา และการลงทะเบียน

- **รายวิชา**: 05-104-221 ปฏิบัติการวิศวกรรมคอมพิวเตอร์ขั้นสูง 2 / 05-104-223 ปฏิบัติการฮาร์ดแวร์ทางวิศวกรรมคอมพิวเตอร์
- **ผู้จัดทำ**: นายอนันต์ มะดาแฮ
- **รหัสนักศึกษา**: `6760506031`
- **ฐานข้อมูล**: PostgreSQL 18.7 บน Dokploy
- **External Port**: `27311` *(รุ่น 67 → `27` + สองตัวท้าย `31` + ฐานข้อมูลที่ `1` = `27311`)*

---

## โครงสร้างไฟล์ SQL ใน Repository

| ไฟล์ | คำอธิบาย |
| :--- | :--- |
| [`sql/01_schema.sql`](sql/01_schema.sql) | สร้างตาราง 5 ตารางในรูปแบบ 3NF พร้อม PK, FK (`ON DELETE RESTRICT` / `CASCADE`), `NOT NULL`, `UNIQUE`, `CHECK` |
| [`sql/02_seed_data.sql`](sql/02_seed_data.sql) | เพิ่มข้อมูลตั้งต้น ≥ 10 แถวต่อตารางหลัก และสร้างข้อมูลทดสอบ 1,000 แถวใน `study_logs` ด้วย `generate_series` |
| [`sql/03_constraints_violation_test.sql`](sql/03_constraints_violation_test.sql) | ทดสอบให้เกิด Constraint Violation ครบทั้ง FK, UNIQUE, CHECK, NOT NULL และ ON DELETE RESTRICT |
| [`sql/04_crud_operations.sql`](sql/04_crud_operations.sql) | ทดสอบคำสั่ง CRUD (`INSERT`, `SELECT`, `UPDATE`, `DELETE`) แบบมีเงื่อนไขครบถ้วน |
| [`sql/05_transaction_test.sql`](sql/05_transaction_test.sql) | ทดสอบ Transaction (`BEGIN → UPDATE → SELECT → ROLLBACK → SELECT` และ `COMMIT`) |
| [`sql/06_queries_join_cte_view.sql`](sql/06_queries_join_cte_view.sql) | ทดสอบ `INNER JOIN` 4 ตาราง, `LEFT JOIN` 3 ตาราง, `GROUP BY / HAVING`, `CTE` และ `VIEW` |
| [`sql/07_index_explain_analyze.sql`](sql/07_index_explain_analyze.sql) | เปรียบเทียบ `EXPLAIN ANALYZE` ก่อน–หลัง `CREATE INDEX` บนตาราง 1,000 แถว และกรณีที่ไม่ใช้ Index (`Seq Scan`) |
| [`sql/all_in_one.sql`](sql/all_in_one.sql) | สคริปต์รวมสำหรับติดตั้งโครงสร้าง ข้อมูล View และ Index ในครั้งเดียว |
| [`docs/er_diagram.png`](docs/er_diagram.png) | ภาพ ER Diagram แสดงโครงสร้างตาราง ความสัมพันธ์ และสรุป 3NF |
| [`docs/er_diagram.mmd`](docs/er_diagram.mmd) | โค้ด Mermaid ER Diagram |

---

## การออกแบบฐานข้อมูลและการทำ Normalization ถึง 3NF

1. **1NF (First Normal Form)**: ทุกคอลัมน์เก็บค่าเดี่ยว (Atomic Value) ไม่มีค่าซ้ำหลายค่าในเซลล์เดียว และทุกตารางมี Primary Key (`SERIAL`) ชัดเจน
2. **2NF (Second Normal Form)**: แยกความสัมพันธ์แบบ Many-to-Many (M:N) ระหว่าง `students` และ `courses` ออกเป็นตารางกลาง `enrollments` ที่มี `UNIQUE (student_id, course_id, semester)` ทำให้ `score` และ `grade` ขึ้นกับคีย์การลงทะเบียนทั้งชุด ไม่มี Partial Dependency
3. **3NF (Third Normal Form)**: แยกข้อมูลสาขาวิชาและคณะ (`dept_code`, `dept_name`, `faculty_name`) ออกเป็นตาราง `departments` โดย `students` และ `courses` อ้างอิงผ่าน `dept_id` (FK) เพื่อขจัด Transitive Dependency

### ER Diagram (Mermaid)

```mermaid
erDiagram
    departments ||--o{ students : "has (ON DELETE RESTRICT)"
    departments ||--o{ courses : "offers (ON DELETE RESTRICT)"
    students ||--o{ enrollments : "registers (ON DELETE CASCADE)"
    courses ||--o{ enrollments : "enrolled_in (ON DELETE RESTRICT)"
    students ||--o{ study_logs : "generates (ON DELETE CASCADE)"

    departments {
        SERIAL dept_id PK
        VARCHAR dept_code UK
        VARCHAR dept_name
        VARCHAR faculty_name
        TIMESTAMP created_at
    }

    students {
        SERIAL student_id PK
        VARCHAR student_code UK
        VARCHAR full_name
        VARCHAR email UK
        INT dept_id FK
        NUMERIC gpa
        INT enroll_year
        VARCHAR status
        TIMESTAMP created_at
    }

    courses {
        SERIAL course_id PK
        VARCHAR course_code UK
        VARCHAR course_name
        INT credits
        INT dept_id FK
        INT max_seats
        TIMESTAMP created_at
    }

    enrollments {
        SERIAL enrollment_id PK
        INT student_id FK
        INT course_id FK
        VARCHAR semester
        NUMERIC score
        VARCHAR grade
        TIMESTAMP enrolled_at
    }

    study_logs {
        SERIAL log_id PK
        INT student_id FK
        VARCHAR ref_code
        VARCHAR action_type
        VARCHAR ip_address
        TEXT detail_note
        TIMESTAMP logged_at
    }
```

---

## ผลการทดสอบประสิทธิภาพ Index และ EXPLAIN ANALYZE (ตาราง `study_logs` 1,000 แถว)

| กรณีทดสอบ | แผนการทำงาน (Query Plan) | Cost | Buffers | Planning Time | Execution Time |
| :--- | :--- | :---: | :---: | :---: | :---: |
| ก่อนสร้าง Index (`WHERE ref_code = 'LOG-000750'`) | `Seq Scan on study_logs` (Rows Removed: 999) | `0.00..61.50` | `shared hit=49` | `0.147 ms` | **`0.184 ms`** |
| หลังสร้าง B-Tree Index `idx_study_logs_ref_code` | `Index Scan using idx_study_logs_ref_code` | `0.28..8.29` | `hit=1 read=2` (3) | `0.167 ms` | **`0.050 ms`** *(เร็วขึ้น 3.68x / ลดลง 72.8%)* |
| ไม่ใช้ Index Case 1 (`WHERE ref_code LIKE '%0750'`) | `Seq Scan on study_logs` (Leading Wildcard) | `0.00..61.50` | `shared hit=49` | `0.394 ms` | `0.625 ms` |
| ไม่ใช้ Index Case 2 (`WHERE LOWER(ref_code) = ...`) | `Seq Scan on study_logs` (Function on Column) | `0.00..64.00` | `shared hit=49` | `0.096 ms` | `1.239 ms` |

---

## วิธีใช้งาน (ไม่เก็บรหัสผ่านใน Repository)

ตั้งค่า Environment Variable ก่อนรัน `psql`:

```powershell
$env:PGPASSWORD = "<YOUR_DB_PASSWORD>"
psql -h <DOKPLOY_HOST> -p 27311 -U <DB_USER> -d lab03_university -f sql/01_schema.sql
psql -h <DOKPLOY_HOST> -p 27311 -U <DB_USER> -d lab03_university -f sql/02_seed_data.sql
psql -h <DOKPLOY_HOST> -p 27311 -U <DB_USER> -d lab03_university -f sql/04_crud_operations.sql
psql -h <DOKPLOY_HOST> -p 27311 -U <DB_USER> -d lab03_university -f sql/05_transaction_test.sql
psql -h <DOKPLOY_HOST> -p 27311 -U <DB_USER> -d lab03_university -f sql/06_queries_join_cte_view.sql
psql -h <DOKPLOY_HOST> -p 27311 -U <DB_USER> -d lab03_university -f sql/07_index_explain_analyze.sql
```

> **หมายเหตุด้านความปลอดภัย**: ไม่มี Password, Token, API Key หรือ Connection String จริงจัดเก็บไว้ใน Repository นี้
