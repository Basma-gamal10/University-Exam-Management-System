-- =========================================================
-- University Exam Management System (Task 3)
-- Member 2 : Feature 6 (Course Performance Report)
-- Execute as USER1 (the schema owner that owns all the tables).
-- Run after: Create_Tables.sql and Insert_Sample_Data.sql
-- =========================================================

SET SERVEROUTPUT ON SIZE UNLIMITED

-- =========================================================
-- FEATURE 6 : Course Performance Report (explicit cursor)
-- ---------------------------------------------------------
-- Logic:
--   1. Validate that the course exists.
--   2. Open a parameterised cursor joining Register with
--      ExamResults (LEFT JOIN so registered students without a
--      result still appear, shown as "Not graded").
--   3. Loop with FETCH, print each student id + grade and count
--      Pass / Fail based on ExamResults.status.
--   4. Print the summary. If nobody is registered, print a message.
-- =========================================================

CREATE OR REPLACE PROCEDURE course_performance_report (
    p_course_id IN Courses.id%TYPE
)
IS
    v_course_name Courses.name%TYPE;

    CURSOR c_results (cp_course_id NUMBER) IS
        SELECT r.student_id,
               er.grade,
               er.status
        FROM   Register r
               LEFT JOIN ExamResults er ON er.registration_id = r.id
        WHERE  r.course_id = cp_course_id
        ORDER  BY r.student_id;

    v_row      c_results%ROWTYPE;
    v_passed   NUMBER := 0;
    v_failed   NUMBER := 0;
    v_pending  NUMBER := 0;
BEGIN
    -- Step 1: validate the course
    BEGIN
        SELECT name INTO v_course_name
        FROM   Courses
        WHERE  id = p_course_id;
    EXCEPTION
        WHEN NO_DATA_FOUND THEN
            DBMS_OUTPUT.PUT_LINE('Course ' || p_course_id || ' does not exist.');
            RETURN;
    END;

    DBMS_OUTPUT.PUT_LINE('==============================================');
    DBMS_OUTPUT.PUT_LINE('Course Performance Report');
    DBMS_OUTPUT.PUT_LINE('Course: ' || v_course_name || ' (ID ' || p_course_id || ')');
    DBMS_OUTPUT.PUT_LINE('==============================================');

    -- Step 2 + 3: explicit cursor loop
    OPEN c_results(p_course_id);
    LOOP
        FETCH c_results INTO v_row;
        EXIT WHEN c_results%NOTFOUND;

        DBMS_OUTPUT.PUT_LINE(
            'Student ID: ' || v_row.student_id ||
            ' | Grade: ' || NVL(v_row.grade, 'Not graded')
        );

        IF v_row.status = 'Pass' THEN
            v_passed := v_passed + 1;
        ELSIF v_row.status = 'Fail' THEN
            v_failed := v_failed + 1;
        ELSE
            v_pending := v_pending + 1;
        END IF;
    END LOOP;

    -- Step 4: no registrations -> message, otherwise summary
    IF c_results%ROWCOUNT = 0 THEN
        DBMS_OUTPUT.PUT_LINE('No students are registered in this course.');
    ELSE
        DBMS_OUTPUT.PUT_LINE('----------------------------------------------');
        DBMS_OUTPUT.PUT_LINE('Total registered : ' || c_results%ROWCOUNT);
        DBMS_OUTPUT.PUT_LINE('Passed           : ' || v_passed);
        DBMS_OUTPUT.PUT_LINE('Failed           : ' || v_failed);
        IF v_pending > 0 THEN
            DBMS_OUTPUT.PUT_LINE('Not graded yet   : ' || v_pending);
        END IF;
    END IF;
    CLOSE c_results;
    DBMS_OUTPUT.PUT_LINE('==============================================');
EXCEPTION
    WHEN OTHERS THEN
        IF c_results%ISOPEN THEN
            CLOSE c_results;
        END IF;
        RAISE;
END course_performance_report;
/

SHOW ERRORS PROCEDURE course_performance_report
