-- =========================================================
-- University Exam Management System (Task 3)
-- Member 2 : Feature 2 (Exam Eligibility Validation)
-- Execute as USER1 (the schema owner that owns all the tables).
-- Run after: Create_Tables.sql and Insert_Sample_Data.sql
-- =========================================================

SET SERVEROUTPUT ON SIZE UNLIMITED

-- =========================================================
-- FEATURE 2 : Exam Eligibility Validation
-- ---------------------------------------------------------
-- Logic:
--   1. Read the prerequisite of the course being registered.
--   2. No prerequisite (NULL)  -> allow the registration.
--   3. Prerequisite exists     -> the SAME student must have a
--      registration in the prerequisite course whose
--      ExamResults.status = 'Pass'.
--   4. Otherwise               -> RAISE_APPLICATION_ERROR(-20001)
--
-- Notes:
--   * A student who registered in the prerequisite but has no
--     result yet (status NULL) is NOT considered as passed.
--   * If the course id does not exist we simply return and let the
--     foreign key (ORA-02291) report the real problem.
--   * The trigger reads Register inside a row trigger on Register.
--     Oracle allows this for a single-row INSERT ... VALUES.
--     A multi-row INSERT ... SELECT would raise ORA-04091
--     (mutating table), so register students one row at a time.
-- =========================================================

CREATE OR REPLACE TRIGGER trg_register_check_prereq
BEFORE INSERT ON Register
FOR EACH ROW
DECLARE
    v_prereq_id    Courses.prerequisite_course_id%TYPE;
    v_prereq_name  Courses.name%TYPE;
    v_passed_count NUMBER;
BEGIN
    -- Step 1: get the prerequisite of the requested course
    BEGIN
        SELECT prerequisite_course_id
        INTO   v_prereq_id
        FROM   Courses
        WHERE  id = :NEW.course_id;
    EXCEPTION
        WHEN NO_DATA_FOUND THEN
            RETURN; -- invalid course: the FK constraint will reject it
    END;

    -- Step 2: no prerequisite -> registration is allowed
    IF v_prereq_id IS NULL THEN
        RETURN;
    END IF;

    -- Step 3: did this student pass the prerequisite course?
    SELECT COUNT(*)
    INTO   v_passed_count
    FROM   Register r
           JOIN ExamResults er ON er.registration_id = r.id
    WHERE  r.student_id = :NEW.student_id
    AND    r.course_id  = v_prereq_id
    AND    er.status    = 'Pass';

    -- Step 4: not passed -> block the registration
    IF v_passed_count = 0 THEN
        SELECT name INTO v_prereq_name
        FROM   Courses
        WHERE  id = v_prereq_id;

        RAISE_APPLICATION_ERROR(
            -20001,
            'Registration denied: student ' || :NEW.student_id ||
            ' has not passed the prerequisite course "' ||
            v_prereq_name || '" (id ' || v_prereq_id || ').'
        );
    END IF;
END;
/

SHOW ERRORS TRIGGER trg_register_check_prereq
