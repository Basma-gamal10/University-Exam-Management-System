-- =========================================================
-- University Exam Management System (Task 3)
-- Member 2 : Tests for Feature 2 and Feature 6
-- Execute as USER1 (the schema owner that owns all the tables).
-- Run AFTER Feature2_Prereq_Trigger.sql and Feature6_Course_Report.sql
-- =========================================================

SET SERVEROUTPUT ON SIZE UNLIMITED

-- =========================================================
-- TESTS (based on Insert_Sample_Data.sql)
-- All test inserts are rolled back at the end, so the sample
-- data stays unchanged.
-- Sample data reminder:
--   Intro to Programming (no prereq)  <- Data Structures
--   Database Systems     (no prereq)  <- Advanced Databases
--   Ali = Pass in Intro, Sara = Fail in Intro
--   Omar = Pass in DB Systems, Mariam = Fail in DB Systems
--   Youssef = registered only in Mathematics I
-- =========================================================

PROMPT ====================== FEATURE 2 TESTS ======================

-- Test 1 (valid): course WITHOUT prerequisite
-- Youssef -> Database Systems.   Expected: ALLOWED
DECLARE
BEGIN
    INSERT INTO Register (student_id, course_id)
    VALUES ((SELECT id FROM Students WHERE name = 'Youssef Adel'),
            (SELECT id FROM Courses  WHERE name = 'Database Systems'));
    DBMS_OUTPUT.PUT_LINE('Test 1: ALLOWED (no prerequisite)  -> as expected');
EXCEPTION WHEN OTHERS THEN
    DBMS_OUTPUT.PUT_LINE('Test 1: REJECTED -> UNEXPECTED: ' || SQLERRM);
END;
/

-- Test 2 (valid): prerequisite passed
-- Ali (Pass in Intro) -> Data Structures.   Expected: ALLOWED
DECLARE
BEGIN
    INSERT INTO Register (student_id, course_id)
    VALUES ((SELECT id FROM Students WHERE name = 'Ali Mohamed'),
            (SELECT id FROM Courses  WHERE name = 'Data Structures'));
    DBMS_OUTPUT.PUT_LINE('Test 2: ALLOWED (prerequisite passed) -> as expected');
EXCEPTION WHEN OTHERS THEN
    DBMS_OUTPUT.PUT_LINE('Test 2: REJECTED -> UNEXPECTED: ' || SQLERRM);
END;
/

-- Test 3 (valid): prerequisite passed (other pair)
-- Omar (Pass in DB Systems) -> Advanced Databases.   Expected: ALLOWED
DECLARE
BEGIN
    INSERT INTO Register (student_id, course_id)
    VALUES ((SELECT id FROM Students WHERE name = 'Omar Hassan'),
            (SELECT id FROM Courses  WHERE name = 'Advanced Databases'));
    DBMS_OUTPUT.PUT_LINE('Test 3: ALLOWED (prerequisite passed) -> as expected');
EXCEPTION WHEN OTHERS THEN
    DBMS_OUTPUT.PUT_LINE('Test 3: REJECTED -> UNEXPECTED: ' || SQLERRM);
END;
/

-- Test 4 (error): prerequisite FAILED
-- Sara (Fail in Intro) -> Data Structures.   Expected: REJECTED ORA-20001
DECLARE
BEGIN
    INSERT INTO Register (student_id, course_id)
    VALUES ((SELECT id FROM Students WHERE name = 'Sara Ahmed'),
            (SELECT id FROM Courses  WHERE name = 'Data Structures'));
    DBMS_OUTPUT.PUT_LINE('Test 4: ALLOWED -> UNEXPECTED');
EXCEPTION WHEN OTHERS THEN
    DBMS_OUTPUT.PUT_LINE('Test 4: REJECTED -> as expected: ' || SQLERRM);
END;
/

-- Test 5 (error): prerequisite FAILED (other pair)
-- Mariam (Fail in DB Systems) -> Advanced Databases.   Expected: REJECTED ORA-20001
DECLARE
BEGIN
    INSERT INTO Register (student_id, course_id)
    VALUES ((SELECT id FROM Students WHERE name = 'Mariam Khaled'),
            (SELECT id FROM Courses  WHERE name = 'Advanced Databases'));
    DBMS_OUTPUT.PUT_LINE('Test 5: ALLOWED -> UNEXPECTED');
EXCEPTION WHEN OTHERS THEN
    DBMS_OUTPUT.PUT_LINE('Test 5: REJECTED -> as expected: ' || SQLERRM);
END;
/

-- Test 6 (error): prerequisite never taken
-- Youssef (never registered in Intro) -> Data Structures.   Expected: REJECTED ORA-20001
DECLARE
BEGIN
    INSERT INTO Register (student_id, course_id)
    VALUES ((SELECT id FROM Students WHERE name = 'Youssef Adel'),
            (SELECT id FROM Courses  WHERE name = 'Data Structures'));
    DBMS_OUTPUT.PUT_LINE('Test 6: ALLOWED -> UNEXPECTED');
EXCEPTION WHEN OTHERS THEN
    DBMS_OUTPUT.PUT_LINE('Test 6: REJECTED -> as expected: ' || SQLERRM);
END;
/

-- Test 7 (error): prerequisite registered but NO result yet
-- Youssef registers in Intro (no prereq -> allowed, no ExamResults row),
-- then tries Data Structures.   Expected: REJECTED ORA-20001
DECLARE
BEGIN
    INSERT INTO Register (student_id, course_id)
    VALUES ((SELECT id FROM Students WHERE name = 'Youssef Adel'),
            (SELECT id FROM Courses  WHERE name = 'Introduction to Programming'));
    INSERT INTO Register (student_id, course_id)
    VALUES ((SELECT id FROM Students WHERE name = 'Youssef Adel'),
            (SELECT id FROM Courses  WHERE name = 'Data Structures'));
    DBMS_OUTPUT.PUT_LINE('Test 7: ALLOWED -> UNEXPECTED');
EXCEPTION WHEN OTHERS THEN
    DBMS_OUTPUT.PUT_LINE('Test 7: REJECTED -> as expected: ' || SQLERRM);
END;
/

PROMPT ====================== FEATURE 6 TESTS ======================

-- Test 8: course with results.
-- Expected (Intro): Ali=B, Sara=F, Youssef=Not graded (added in Test 7)
--                   Passed 1, Failed 1, Not graded 1
DECLARE v_id NUMBER;
BEGIN
    SELECT id INTO v_id FROM Courses WHERE name = 'Introduction to Programming';
    course_performance_report(v_id);
END;
/

-- Test 9: Database Systems.
-- Expected: Omar=A, Mariam=F, Youssef=Not graded (added in Test 1)
--           Passed 1, Failed 1, Not graded 1
DECLARE v_id NUMBER;
BEGIN
    SELECT id INTO v_id FROM Courses WHERE name = 'Database Systems';
    course_performance_report(v_id);
END;
/

-- Test 10: course with NO registrations.
-- Advanced Databases only has Omar (added in Test 3), so remove him first.
-- Expected: "No students are registered in this course."
DELETE FROM Register
WHERE  student_id = (SELECT id FROM Students WHERE name = 'Omar Hassan')
AND    course_id  = (SELECT id FROM Courses  WHERE name = 'Advanced Databases');

DECLARE v_id NUMBER;
BEGIN
    SELECT id INTO v_id FROM Courses WHERE name = 'Advanced Databases';
    course_performance_report(v_id);
END;
/

-- Test 11: course id that does not exist.
-- Expected: "Course 9999 does not exist."
EXEC course_performance_report(9999);

-- Undo every test insert/delete so the sample data is unchanged
ROLLBACK;

PROMPT ====================== DONE (test data rolled back) ======================

