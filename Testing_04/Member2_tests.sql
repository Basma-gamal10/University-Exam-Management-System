-- Tests for Feature 2 and Feature 6
-- Run with F5 AFTER compiling both feature files.
-- Every test row is undone with ROLLBACK TO SAVEPOINT; nothing is committed.
SET SERVEROUTPUT ON SIZE UNLIMITED

-- 0) Sample data check: expected 5 students, 5 courses, 5 registrations, 5 results
SELECT (SELECT COUNT(*) FROM Students)    AS students,
       (SELECT COUNT(*) FROM Courses)     AS courses,
       (SELECT COUNT(*) FROM Register)    AS registrations,
       (SELECT COUNT(*) FROM ExamResults) AS results
FROM dual;

-- ================= FEATURE 2 =================
DECLARE
    PROCEDURE try_register (p_student VARCHAR2, p_course VARCHAR2, p_allowed BOOLEAN) IS
        v_sid Students.id%TYPE;
        v_cid Courses.id%TYPE;
        v_ok  BOOLEAN;
    BEGIN
        SELECT id INTO v_sid FROM Students WHERE name = p_student;
        SELECT id INTO v_cid FROM Courses  WHERE name = p_course;

        SAVEPOINT before_test;
        BEGIN
            INSERT INTO Register (student_id, course_id) VALUES (v_sid, v_cid);
            v_ok := TRUE;
        EXCEPTION
            WHEN OTHERS THEN
                IF SQLCODE <> -20001 THEN RAISE; END IF;  -- unexpected error
                DBMS_OUTPUT.PUT_LINE(SQLERRM);
                v_ok := FALSE;
        END;
        ROLLBACK TO before_test;

        DBMS_OUTPUT.PUT_LINE(
            CASE WHEN v_ok = p_allowed THEN 'TEST OK    : ' ELSE 'TEST FAILED: ' END
            || p_student || ' -> ' || p_course);
    END;
BEGIN
    try_register('Youssef Adel',  'Database Systems',   TRUE);   -- no prerequisite
    try_register('Ali Mohamed',   'Data Structures',    TRUE);   -- passed prerequisite
    try_register('Omar Hassan',   'Advanced Databases', TRUE);   -- passed prerequisite
    try_register('Sara Ahmed',    'Data Structures',    FALSE);  -- failed prerequisite
    try_register('Mariam Khaled', 'Advanced Databases', FALSE);  -- failed prerequisite
    try_register('Youssef Adel',  'Data Structures',    FALSE);  -- never took it
END;
/

-- ================= FEATURE 6 =================
DECLARE
    v_cid Courses.id%TYPE;
    v_sid Students.id%TYPE;

    PROCEDURE report (p_course VARCHAR2) IS
        v_id Courses.id%TYPE;
    BEGIN
        SELECT id INTO v_id FROM Courses WHERE name = p_course;
        course_performance_report(v_id);
    END;
BEGIN
    report('Introduction to Programming');  -- expected: 2 registered, 1 pass, 1 fail
    report('Database Systems');             -- expected: 2 registered, 1 pass, 1 fail
    report('Mathematics I');                -- expected: 1 registered, 1 pass, 0 fail
    report('Data Structures');              -- expected: no students registered
    course_performance_report(9999);        -- expected: course does not exist

    -- Registered but not graded (temporary row)
    SELECT id INTO v_cid FROM Courses  WHERE name = 'Data Structures';
    SELECT id INTO v_sid FROM Students WHERE name = 'Ali Mohamed';
    SAVEPOINT before_pending;
    INSERT INTO Register (student_id, course_id) VALUES (v_sid, v_cid);
    course_performance_report(v_cid);       -- expected: 1 registered, 1 not graded
    ROLLBACK TO before_pending;
END;
/
