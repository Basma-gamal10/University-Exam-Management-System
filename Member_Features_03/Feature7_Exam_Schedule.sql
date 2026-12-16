-- =========================================================
-- University Exam Management System (Task 3)
-- Member 4 : Feature 7 (Exam Schedule Management)
-- Execute as USER1. SQL*Plus / SQL Developer asks for p_course_id
-- (or set it first:  DEFINE p_course_id = 1)
-- =========================================================

SET SERVEROUTPUT ON SIZE UNLIMITED
SET VERIFY OFF

DECLARE
    v_course_id    Courses.id%TYPE := &p_course_id;
    v_course_name  Courses.name%TYPE;
    v_count        NUMBER := 0;
BEGIN
    SELECT name
    INTO   v_course_name
    FROM   Courses
    WHERE  id = v_course_id;

    DBMS_OUTPUT.PUT_LINE('Exam schedule for: ' || v_course_name ||
                         ' (ID ' || v_course_id || ')');

    FOR e IN (SELECT exam_type, exam_date
              FROM   Exams
              WHERE  course_id = v_course_id
              ORDER  BY exam_date)
    LOOP
        v_count := v_count + 1;
        DBMS_OUTPUT.PUT_LINE(RPAD(e.exam_type, 10) || ' : ' ||
                             TO_CHAR(e.exam_date, 'YYYY-MM-DD'));
    END LOOP;

    IF v_count = 0 THEN
        DBMS_OUTPUT.PUT_LINE('No exams are scheduled for this course.');
    END IF;
EXCEPTION
    WHEN NO_DATA_FOUND THEN
        DBMS_OUTPUT.PUT_LINE('Course ' || v_course_id || ' does not exist.');
END;
/
