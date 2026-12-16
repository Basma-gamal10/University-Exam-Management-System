-- =========================================================
-- University Exam Management System (Task 3)
-- Member 4 : Feature 4 (Automated Warning Issuance)
-- Execute as USER1 after Create_Tables.sql and Insert_Sample_Data.sql
-- =========================================================
-- Logic:
--   1. Find students with 'Fail' in 2 or more DIFFERENT courses.
--   2. Build the warning reason from the failed course ids,
--      so the reason identifies the failure case.
--   3. Insert the warning only if the same student does not
--      already have a warning with the same reason.
--   A new failed course = a new case = a new warning.
--   No COMMIT inside the procedure: the caller decides.
-- =========================================================

SET SERVEROUTPUT ON SIZE UNLIMITED

CREATE OR REPLACE PROCEDURE issue_academic_warnings
IS
    CURSOR c_failing IS
        SELECT r.student_id,
               COUNT(DISTINCT r.course_id) AS failed_count,
               LISTAGG(r.course_id, ',')
                   WITHIN GROUP (ORDER BY r.course_id) AS failed_courses
        FROM   Register r
               JOIN ExamResults er ON er.registration_id = r.id
        WHERE  er.status = 'Fail'
        GROUP  BY r.student_id
        HAVING COUNT(DISTINCT r.course_id) >= 2
        ORDER  BY r.student_id;

    v_reason  Warnings.warning_reason%TYPE;
    v_exists  NUMBER;
    v_added   NUMBER := 0;
BEGIN
    FOR s IN c_failing LOOP
        v_reason := 'Failed ' || s.failed_count ||
                    ' courses (course IDs: ' || s.failed_courses || ')';

        SELECT COUNT(*)
        INTO   v_exists
        FROM   Warnings
        WHERE  student_id     = s.student_id
        AND    warning_reason = v_reason;

        IF v_exists = 0 THEN
            INSERT INTO Warnings (student_id, warning_reason, warning_date)
            VALUES (s.student_id, v_reason, SYSDATE);

            v_added := v_added + 1;
            DBMS_OUTPUT.PUT_LINE('Warning issued to student ' ||
                                 s.student_id || ': ' || v_reason);
        ELSE
            DBMS_OUTPUT.PUT_LINE('Student ' || s.student_id ||
                                 ' already warned for this case. Skipped.');
        END IF;
    END LOOP;

    DBMS_OUTPUT.PUT_LINE('New warnings added: ' || v_added);
END issue_academic_warnings;
/

SHOW ERRORS PROCEDURE issue_academic_warnings
