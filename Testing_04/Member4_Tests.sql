-- =========================================================
-- Member 4 : Tests for Feature 4 and Feature 7
-- Execute as USER1, on the clean sample data, after
-- Feature4_Warnings.sql. Keep this file in the same folder as
-- Feature7_Exam_Schedule.sql.
-- Feature 4 test data is rolled back at the end.
-- =========================================================

SET SERVEROUTPUT ON SIZE UNLIMITED
SET VERIFY OFF

PROMPT ====================== FEATURE 4 TESTS ======================

DECLARE
    v_sara    Students.id%TYPE;
    v_ali     Students.id%TYPE;
    v_mariam  Students.id%TYPE;
    v_base    NUMBER;

    FUNCTION warnings_of(p_id NUMBER) RETURN NUMBER IS
        n NUMBER;
    BEGIN
        SELECT COUNT(*) INTO n FROM Warnings WHERE student_id = p_id;
        RETURN n;
    END;

    PROCEDURE add_fail(p_student NUMBER, p_course_name VARCHAR2) IS
        v_reg Register.id%TYPE;
    BEGIN
        INSERT INTO Register (student_id, course_id)
        VALUES (p_student,
                (SELECT id FROM Courses WHERE name = p_course_name))
        RETURNING id INTO v_reg;

        INSERT INTO ExamResults (registration_id, exam_score, grade, status)
        VALUES (v_reg, 40, 'F', 'Fail');
    END;

    PROCEDURE check_result(p_test VARCHAR2, p_actual NUMBER, p_expected NUMBER) IS
    BEGIN
        DBMS_OUTPUT.PUT_LINE(p_test || ' | expected ' || p_expected ||
            ' | actual ' || p_actual || ' | ' ||
            CASE WHEN p_actual = p_expected THEN 'PASS' ELSE 'FAIL' END);
    END;
BEGIN
    SELECT id INTO v_sara   FROM Students WHERE name = 'Sara Ahmed';
    SELECT id INTO v_ali    FROM Students WHERE name = 'Ali Mohamed';
    SELECT id INTO v_mariam FROM Students WHERE name = 'Mariam Khaled';

    -- Sara already fails Intro; give her a second failed course
    add_fail(v_sara, 'Mathematics I');
    v_base := warnings_of(v_sara);

    issue_academic_warnings;
    check_result('T1 two failed courses -> 1 new warning',
                 warnings_of(v_sara) - v_base, 1);
    check_result('T2 no failed course (Ali)', warnings_of(v_ali), 0);
    check_result('T3 one failed course (Mariam, sample warning only)',
                 warnings_of(v_mariam), 1);

    issue_academic_warnings;
    check_result('T4 run again -> no duplicate',
                 warnings_of(v_sara) - v_base, 1);

    add_fail(v_sara, 'Database Systems');
    issue_academic_warnings;
    check_result('T5 third failed course -> new case',
                 warnings_of(v_sara) - v_base, 2);

    ROLLBACK;
EXCEPTION
    WHEN OTHERS THEN
        ROLLBACK;
        RAISE;
END;
/

PROMPT ====================== FEATURE 7 TESTS ======================

PROMPT T6: course with exams (expected: Midterm and Final)
DEFINE p_course_id = 1
@@Feature7_Exam_Schedule.sql

PROMPT T7: course without exams (expected: "No exams are scheduled")
DEFINE p_course_id = 2
@@Feature7_Exam_Schedule.sql

PROMPT T8: course that does not exist (expected: "does not exist")
DEFINE p_course_id = 999
@@Feature7_Exam_Schedule.sql

UNDEFINE p_course_id
