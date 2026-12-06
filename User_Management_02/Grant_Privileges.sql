-- =========================================================
-- Advanced Database Project
-- Task 3: University Exam Management System
-- Member 1 - Privileges
-- File: GrantPrivilege.sql
--
-- Run Section 1 as SYSTEM.
-- Run Section 2 as USER1 after creating all project tables.
-- =========================================================


-- =========================================================
-- SECTION 1: SYSTEM PRIVILEGES
-- Execute as SYSTEM
-- =========================================================

-- Allow project users to connect to the database
GRANT CREATE SESSION TO USER1;
GRANT CREATE SESSION TO USER2;

-- USER1 is the project schema owner.
-- Allow creation of tables and required database objects.
GRANT CREATE TABLE TO USER1;
GRANT CREATE VIEW TO USER1;
GRANT CREATE SEQUENCE TO USER1;
GRANT CREATE PROCEDURE TO USER1;
GRANT CREATE TRIGGER TO USER1;
GRANT CREATE SYNONYM TO USER1;

-- Allow USER1 to use space in the USERS tablespace.
ALTER USER USER1 QUOTA UNLIMITED ON USERS;


-- =========================================================
-- SECTION 2: OBJECT PRIVILEGES
-- Execute as USER1 after all project tables are created
-- =========================================================

-- Allow USER2 to read and modify project data.
GRANT SELECT, INSERT, UPDATE, DELETE
ON Professors TO USER2;

GRANT SELECT, INSERT, UPDATE, DELETE
ON Students TO USER2;

GRANT SELECT, INSERT, UPDATE, DELETE
ON Courses TO USER2;

GRANT SELECT, INSERT, UPDATE, DELETE
ON Register TO USER2;

GRANT SELECT, INSERT, UPDATE, DELETE
ON Exams TO USER2;

GRANT SELECT, INSERT, UPDATE, DELETE
ON ExamResults TO USER2;

GRANT SELECT, INSERT, UPDATE, DELETE
ON AuditTrail TO USER2;

GRANT SELECT, INSERT, UPDATE, DELETE
ON Warnings TO USER2;

GRANT SELECT, INSERT, UPDATE, DELETE
ON DBUserCreationLog TO USER2;


-- =========================================================
-- END OF PRIVILEGE SETUP
-- =========================================================