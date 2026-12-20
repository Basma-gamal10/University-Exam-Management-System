-- =========================================================
-- Advanced Database Project
-- Task 3: University Exam Management System
-- Member 7 - Tests for Bonus Features 11 & 12
-- File: Member7_Tests.sql
--
-- Session 1 = USER1, Session 2 = USER2 (two separate windows)
-- Student: Youssef Adel | Course: Introduction to Programming
-- =========================================================


-- =========================================================
-- TEST 1: Control case (no lock) - run this FIRST
-- Expected: the insert finishes immediately, no waiting.
-- =========================================================

-- SESSION 2 (USER2) only:
INSERT INTO USER1.Register (student_id, course_id)
VALUES (
    (SELECT id FROM USER1.Students WHERE name = 'Youssef Adel'),
    (SELECT id FROM USER1.Courses  WHERE name = 'Introduction to Programming')
);
-- Expected: 1 row inserted immediately.

ROLLBACK;  -- clean up


-- =========================================================
-- TEST 2: Successful case - blocker/waiting situation
-- Expected: the insert in Session 2 waits until Session 1 ends.
-- =========================================================

-- SESSION 1 (USER1):
LOCK TABLE Students IN EXCLUSIVE MODE;

UPDATE Students
SET academic_status = 'Suspended'
WHERE name = 'Youssef Adel';
-- Expected: Table(s) Locked. 1 row updated. (no commit)

-- SESSION 2 (USER2):
INSERT INTO USER1.Register (student_id, course_id)
VALUES (
    (SELECT id FROM USER1.Students WHERE name = 'Youssef Adel'),
    (SELECT id FROM USER1.Courses  WHERE name = 'Introduction to Programming')
);
-- Expected: the statement hangs (waiting).

-- SESSION 1 (USER1): identify both sessions while Session 2 waits
SELECT 'BLOCKING SESSION' AS session_role, sid, serial#, username, status
FROM v$session
WHERE sid IN (SELECT blocking_session
              FROM v$session
              WHERE blocking_session IS NOT NULL)
UNION ALL
SELECT 'WAITING SESSION', sid, serial#, username, status
FROM v$session
WHERE blocking_session IS NOT NULL;
-- Expected: 2 rows. BLOCKING = USER1, WAITING = USER2.

SELECT b.sid      AS blocking_sid,
       b.serial#  AS blocking_serial,
       w.sid      AS waiting_sid,
       w.serial#  AS waiting_serial,
       w.event    AS wait_event
FROM v$session w
JOIN v$session b ON w.blocking_session = b.sid;
-- Expected: 1 row with the SID and SERIAL# of both sessions.

-- SESSION 1 (USER1): release the lock
ROLLBACK;
-- Expected: Session 2's insert finishes immediately (1 row inserted).


-- =========================================================
-- TEST 3: Verify the wait is resolved
-- =========================================================

-- SESSION 1 (USER1):
SELECT b.sid AS blocking_sid, w.sid AS waiting_sid
FROM v$session w
JOIN v$session b ON w.blocking_session = b.sid;
-- Expected: no rows selected.

SELECT id, name, academic_status
FROM Students
WHERE name = 'Youssef Adel';
-- Expected: academic_status = 'Active' (the update was rolled back).

-- SESSION 2 (USER2):
SELECT *
FROM USER1.Register
WHERE student_id = (SELECT id FROM USER1.Students WHERE name = 'Youssef Adel')
  AND course_id  = (SELECT id FROM USER1.Courses  WHERE name = 'Introduction to Programming');
-- Expected: 1 row (the new registration).

ROLLBACK;  -- clean up, so the sample data is not changed
