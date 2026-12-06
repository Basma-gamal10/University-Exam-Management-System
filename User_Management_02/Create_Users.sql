
/*
    University Exam Management System
    Member 1 - Feature 1
    User Management and Privileges

    IMPORTANT:
    1. Replace the example passwords with your own.
    2. Run each section using the specified database user.
    3. Connect to the correct Oracle PDB.
*/


------------------------------------------------------------
-- STEP 1: Create the Manager User
-- Execute as SYSTEM or another authorized DBA
------------------------------------------------------------

CREATE USER MANAGER
IDENTIFIED BY Manager123;

GRANT CREATE SESSION TO MANAGER;

GRANT CREATE USER TO MANAGER;

GRANT ALTER USER TO MANAGER;


------------------------------------------------------------
-- STEP 2: Create User 1 and User 2
-- Execute as MANAGER
------------------------------------------------------------

CREATE USER USER1
IDENTIFIED BY User1Pass123
DEFAULT TABLESPACE USERS
QUOTA UNLIMITED ON USERS;

CREATE USER USER2
IDENTIFIED BY User2Pass123
DEFAULT TABLESPACE USERS
QUOTA UNLIMITED ON USERS;


------------------------------------------------------------
-- STEP 3: Grant Required Privileges to User 1
-- Execute as MANAGER
------------------------------------------------------------

-- Allow User 1 to connect to the database
GRANT CREATE SESSION TO USER1;

-- Allow User 1 to create tables
GRANT CREATE TABLE TO USER1;

-- Allow User 1 to create triggers
GRANT CREATE TRIGGER TO USER1;

-- Allow User 1 to create procedures and functions
GRANT CREATE PROCEDURE TO USER1;

-- Required for creating a database-level DDL trigger
GRANT ADMINISTER DATABASE TRIGGER TO USER1;


------------------------------------------------------------
-- STEP 4: Grant Required Privileges to User 2
-- Execute as MANAGER
------------------------------------------------------------

GRANT CREATE SESSION TO USER2;


------------------------------------------------------------
-- STEP 5: Grant User 2 Access to the Required Tables
-- Execute as USER1
--
-- User 1 must already have created the tables:
-- STUDENTS
-- COURSES
-- REGISTER
------------------------------------------------------------

GRANT SELECT, INSERT ON STUDENTS TO USER2;

GRANT SELECT, INSERT ON COURSES TO USER2;

GRANT SELECT, INSERT ON REGISTER TO USER2;


------------------------------------------------------------
-- STEP 6: Create DBUserCreationLog
-- Execute as USER1
------------------------------------------------------------

CREATE TABLE DBUserCreationLog
(
    username       VARCHAR2(128),
    created_by     VARCHAR2(128),
    creation_date  TIMESTAMP DEFAULT SYSTIMESTAMP
);


------------------------------------------------------------
-- STEP 7: Create the Database-Level DDL Trigger
-- Execute as USER1
------------------------------------------------------------

CREATE OR REPLACE TRIGGER TRG_LOG_DATABASE_USER_CREATION
AFTER CREATE ON DATABASE
BEGIN

    IF ORA_DICT_OBJ_TYPE = 'USER' THEN

        INSERT INTO DBUserCreationLog
        (
            username,
            created_by,
            creation_date
        )
        VALUES
        (
            ORA_DICT_OBJ_NAME,
            ORA_LOGIN_USER,
            SYSTIMESTAMP
        );

    END IF;

END;
/
