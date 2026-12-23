-- ============================================================================
-- LAB 3: Index และ EXPLAIN ANALYZE (ตาราง 1,000 แถว + เคสที่ Index ไม่ถูกใช้งาน)
-- ผู้จัดทำ: นายอนันต์ มะดาแฮ (รหัสนักศึกษา 6760506031)
-- ============================================================================

-- ตรวจสอบจำนวนแถวในตาราง study_logs (1,000 แถว)
SELECT COUNT(*) AS total_rows FROM study_logs;

-- ลบ Index เดิมหากมี เพื่อวัดผลก่อนสร้าง Index
DROP INDEX IF EXISTS idx_study_logs_ref_code;
ANALYZE study_logs;

-- 1) EXPLAIN ANALYZE ก่อนสร้าง Index (คาดว่าจะได้ Seq Scan)
EXPLAIN ANALYZE
SELECT log_id, student_id, ref_code, action_type, logged_at
FROM study_logs
WHERE ref_code = 'LOG-000750';

-- 2) สร้าง B-Tree Index บนคอลัมน์ ref_code
CREATE INDEX idx_study_logs_ref_code ON study_logs (ref_code);
ANALYZE study_logs;

-- 3) EXPLAIN ANALYZE หลังสร้าง Index (คาดว่าจะได้ Index Scan)
EXPLAIN ANALYZE
SELECT log_id, student_id, ref_code, action_type, logged_at
FROM study_logs
WHERE ref_code = 'LOG-000750';

-- 4) กรณีที่ SQL ไม่เลือกใช้ Index (Seq Scan):
-- Case A: ใช้ LIKE ขึ้นต้นด้วย Wildcard '%' (B-Tree Index ไม่รองรับการค้นหาแบบ leading wildcard)
EXPLAIN ANALYZE
SELECT log_id, student_id, ref_code, action_type
FROM study_logs
WHERE ref_code LIKE '%0750';

-- Case B: ใช้ฟังก์ชัน LOWER() ครอบคอลัมน์ที่มี Index โดยตรง (Non-SARGable Predicate)
EXPLAIN ANALYZE
SELECT log_id, student_id, ref_code, action_type
FROM study_logs
WHERE LOWER(ref_code) = 'log-000750';
