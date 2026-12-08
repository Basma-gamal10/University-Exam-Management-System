-- =========================================================
-- Advanced Database Project
-- Task 3: University Exam Management System
-- Member 1 - Privileges
-- File: GrantPrivilege.sql
--
-- Run Section 2 as USER1 after creating all project tables.
-- =========================================================

-- =========================================================
-- SECTION 2: OBJECT PRIVILEGES
-- Execute as USER1 after all project tables are created
-- =========================================================

-- Allow USER2 to read and modify project data.
GRANT SELECT, INSERT ON Students TO USER2;

GRANT SELECT ON Courses TO USER2;

GRANT SELECT, INSERT ON Register TO USER2;

-- =========================================================
-- END OF PRIVILEGE SETUP
-- =========================================================