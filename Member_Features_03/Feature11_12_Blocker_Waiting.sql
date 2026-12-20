-- =========================================================
-- Advanced Database Project
-- Task 3: University Exam Management System
-- Member 7 - Bonus Features 11 & 12
-- File: Feature11_12_Blocker_Waiting.sql
--
-- Tables used: Students, Register
--
-- NOTE: this script is NOT run all at once.
-- Each step is run in a specific session:
--   Session 1 = USER1 (the blocker)
--   Session 2 = USER2 (the waiter)
-- Use two separate windows / connections.
-- =========================================================


-- =========================================================
-- STEP 0: PRIVILEGES (run once)
-- =========================================================

-- Execute as SYS or SYSTEM (in the same PDB as the project).
-- We need to read v$session to find the SID and SERIAL# of the sessions.
GRANT SELECT ON v_$session TO USER1;
GRANT SELECT ON v_$session TO USER2;

-- Execute as USER1.
-- These grants are already in Grant_Privileges.sql, repeated here
-- to show what the bonus needs. Running them twice does no harm.
GRANT SELECT ON Students TO USER2;   -- needed by the subquery in Session 2
GRANT SELECT ON Courses  TO USER2;   -- needed by the subquery in Session 2
GRANT SELECT, INSERT ON Register TO USER2;  -- needed to insert the registration

-- USER1 owns the Students table, so no extra privilege is needed
-- for LOCK TABLE.


-- =========================================================
-- FEATURE 11: BLOCKER-WAITING SITUATION
-- =========================================================

-- ---------------------------------------------------------
-- STEP 1: SESSION 1 (connected as USER1)
-- Lock the Students table and update one student.
-- Do NOT commit or rollback. Keep this window open.
-- ---------------------------------------------------------

-- Show the SID and SERIAL# of this session (the blocker)
SELECT sid, serial#, username
FROM v$session
WHERE sid = SYS_CONTEXT('USERENV', 'SID');

-- Lock the whole table in exclusive mode
LOCK TABLE Students IN EXCLUSIVE MODE;

-- Update the status of one student
UPDATE Students
SET academic_status = 'Suspended'
WHERE name = 'Youssef Adel';

-- No COMMIT and no ROLLBACK here!


-- ---------------------------------------------------------
-- STEP 2: SESSION 2 (connected as USER2, in a new window)
-- Register the same student (Youssef Adel) in a course.
-- 'Introduction to Programming' has no prerequisite, and Youssef
-- is not registered in it yet, so the only problem is the lock.
-- ---------------------------------------------------------

-- Show the SID and SERIAL# of this session (the waiter)
SELECT sid, serial#, username
FROM v$session
WHERE sid = SYS_CONTEXT('USERENV', 'SID');

-- Oracle must check the foreign key (student_id -> Students.id),
-- but Students is locked by Session 1, so this statement WAITS
-- and does not return.
INSERT INTO USER1.Register (student_id, course_id)
VALUES (
    (SELECT id FROM USER1.Students WHERE name = 'Youssef Adel'),
    (SELECT id FROM USER1.Courses  WHERE name = 'Introduction to Programming')
);


-- =========================================================
-- FEATURE 12: IDENTIFY THE BLOCKER AND THE WAITING SESSIONS
-- =========================================================

-- ---------------------------------------------------------
-- STEP 3: run these queries in SESSION 1 (USER1)
-- while Session 2 is still waiting.
-- Session 1 is not stuck, it only holds the lock,
-- so it can run SELECT statements normally.
-- ---------------------------------------------------------

-- Query A: each session with a clear label
-- The waiting session has a value in blocking_session,
-- and that value is the SID of the blocking session.
SELECT 'BLOCKING SESSION' AS session_role, sid, serial#, username, status
FROM v$session
WHERE sid IN (SELECT blocking_session
              FROM v$session
              WHERE blocking_session IS NOT NULL)
UNION ALL
SELECT 'WAITING SESSION', sid, serial#, username, status
FROM v$session
WHERE blocking_session IS NOT NULL;

-- Query B: blocker and waiter side by side
SELECT b.sid      AS blocking_sid,
       b.serial#  AS blocking_serial,
       b.username AS blocking_user,
       w.sid      AS waiting_sid,
       w.serial#  AS waiting_serial,
       w.username AS waiting_user,
       w.event    AS wait_event
FROM v$session w
JOIN v$session b ON w.blocking_session = b.sid;


-- ---------------------------------------------------------
-- STEP 4: RESOLVE THE WAIT
-- ---------------------------------------------------------

-- In SESSION 1: release the lock.
-- ROLLBACK is used so the student goes back to 'Active'
-- and the sample data stays clean for the other members' tests.
ROLLBACK;

-- Now go to SESSION 2: the INSERT finishes immediately
-- and shows "1 row inserted".


-- ---------------------------------------------------------
-- STEP 5: VERIFY
-- ---------------------------------------------------------

-- In SESSION 1: Query B again, it must return no rows (no more waiting)
SELECT b.sid AS blocking_sid, w.sid AS waiting_sid
FROM v$session w
JOIN v$session b ON w.blocking_session = b.sid;

-- In SESSION 1: the student is back to Active (the update was rolled back)
SELECT id, name, academic_status
FROM Students
WHERE name = 'Youssef Adel';

-- In SESSION 2: the new registration exists
SELECT *
FROM USER1.Register
WHERE student_id = (SELECT id FROM USER1.Students WHERE name = 'Youssef Adel')
  AND course_id  = (SELECT id FROM USER1.Courses  WHERE name = 'Introduction to Programming');

-- In SESSION 2: clean up so the sample data is not changed
ROLLBACK;

-- =========================================================
-- END OF BONUS FEATURES 11 & 12
-- =========================================================
