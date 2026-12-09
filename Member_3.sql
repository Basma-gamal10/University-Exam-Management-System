-- Name: Jana Amr El-Sayed Soliman
-- Feature 3 / 10B
-- Execute as USER1
-- Run this file after Create_Tables.sql and Insert_Sample_Data.sql
-- The GRANT statements below are executed by USER1

SET SERVEROUTPUT ON SIZE UNLIMITED

CREATE OR REPLACE FUNCTION calculate_grade (p_result_id IN NUMBER)
RETURN VARCHAR2
IS
    -- Variables typed after the table columns
    v_score  ExamResults.exam_score%TYPE;
    v_grade  ExamResults.grade%TYPE;
    v_status ExamResults.status%TYPE;
BEGIN
    -- 1. Get the student's score from the table
    SELECT exam_score INTO v_score
    FROM ExamResults
    WHERE id = p_result_id;

    -- 2. Reject invalid scores (NULL, below 0, or above 100)
    IF v_score IS NULL OR v_score < 0 OR v_score > 100 THEN
        -- -20002 is used because -20001 is taken by Member 2's trigger
        RAISE_APPLICATION_ERROR(-20002, 'Invalid exam score: ' || v_score);
    END IF;

    -- 3. Find the letter grade using >= (not BETWEEN) because the score has decimals
    IF v_score >= 90 THEN
        v_grade := 'A';
    ELSIF v_score >= 80 THEN
        v_grade := 'B';
    ELSIF v_score >= 70 THEN
        v_grade := 'C';
    ELSIF v_score >= 60 THEN
        v_grade := 'D';
    ELSE
        v_grade := 'F';
    END IF;

    -- 4. Set the status: Fail for grade F, otherwise Pass
    IF v_grade = 'F' THEN
        v_status := 'Fail';
    ELSE
        v_status := 'Pass';
    END IF;

    -- 5. Save the grade and status in the table
    UPDATE ExamResults
    SET grade = v_grade, status = v_status
    WHERE id = p_result_id;

    -- 6. Return the grade (no COMMIT inside the function)
    RETURN v_grade;

EXCEPTION
    -- If the result id does not exist, raise a clear error message
    WHEN NO_DATA_FOUND THEN
        RAISE_APPLICATION_ERROR(-20003, 'Result id not found');
END;
/
-- Test 1: call the function with a valid id
DECLARE
    -- Variable to hold the returned grade
    v_result VARCHAR2(5);
BEGIN
    -- Call the function (it also updates the table)
    v_result := calculate_grade(1);
    DBMS_OUTPUT.PUT_LINE('Grade for id 1: ' || v_result);
END;
/

-- Boundary tests for calculate_grade
-- Each block sets a score, calls the function, and prints the grade
DECLARE
    v_g VARCHAR2(2);
    -- List of scores to test at the grade boundaries
    TYPE t_scores IS TABLE OF NUMBER;
    v_scores t_scores := t_scores(0, 59, 59.99, 60, 69.99, 70, 79.99, 80, 89.99, 90, 100);
BEGIN
    FOR i IN 1 .. v_scores.COUNT LOOP
        -- Set the score for id 1
        UPDATE ExamResults SET exam_score = v_scores(i) WHERE id = 1;
        -- Call the function and print the result
        v_g := calculate_grade(1);
        DBMS_OUTPUT.PUT_LINE('Score ' || v_scores(i) || ' -> Grade ' || v_g);
    END LOOP;
END;
/

-- Test 101: invalid score. The CHECK constraint stops the UPDATE before the function runs
BEGIN
    UPDATE ExamResults SET exam_score = 101 WHERE id = 1;
    DBMS_OUTPUT.PUT_LINE(calculate_grade(1));
EXCEPTION
    WHEN OTHERS THEN
        -- Print what actually happened (expected: ORA-02290 check constraint violated)
        DBMS_OUTPUT.PUT_LINE('Score 101 rejected: ' || SQLERRM);
END;
/

-- Test id that does not exist: should raise ORA-20003
BEGIN
    DBMS_OUTPUT.PUT_LINE(calculate_grade(999));
EXCEPTION
    WHEN OTHERS THEN
        DBMS_OUTPUT.PUT_LINE('Id 999 rejected: ' || SQLERRM);
END;
/

-- Test NULL score: should raise ORA-20002
BEGIN
    UPDATE ExamResults SET exam_score = NULL WHERE id = 1;
    DBMS_OUTPUT.PUT_LINE(calculate_grade(1));
EXCEPTION
    WHEN OTHERS THEN
        DBMS_OUTPUT.PUT_LINE('NULL score rejected: ' || SQLERRM);
END;
/

-- Undo all the test changes
ROLLBACK;

-- Trigger: only authorized users may change the grade
-- Authorized: USER1 (admin/professor in the project script)
-- Only an authorized professor or administrator can change the grade
-- USER1 is the authorized user, SYSTEM is not authorized on purpose
-- More users or roles can be added inside NOT IN (...)
CREATE OR REPLACE TRIGGER trg_examresults_grade_auth
BEFORE UPDATE OF grade ON ExamResults
FOR EACH ROW
DECLARE
    -- Name of the user who is running this session
    v_user VARCHAR2(128) := SYS_CONTEXT('USERENV', 'SESSION_USER');
BEGIN
    -- Block anyone who is not in the authorized list
    IF v_user NOT IN ('USER1') THEN
        RAISE_APPLICATION_ERROR(-20004, 'User ' || v_user || ' is not authorized to change grades');
    END IF;
END;
/

-- Let USER2 run the function
GRANT EXECUTE ON calculate_grade TO USER2;

-- Only if not already done in Grant_Privileges.sql
GRANT SELECT, UPDATE ON ExamResults TO USER2;

-- Run as USER1 (rows A and B)
-- UPDATE ExamResults SET grade = 'A' WHERE id = 1;
-- BEGIN
--     DBMS_OUTPUT.PUT_LINE(calculate_grade(1));
-- END;
-- /

-- Run as USER2 (rows C and D)
-- Both should fail with ORA-20004
-- UPDATE USER1.ExamResults SET grade = 'A' WHERE id = 1;
-- BEGIN
--     DBMS_OUTPUT.PUT_LINE(USER1.calculate_grade(1));
-- END;
-- /

-- Results table
-- No | Input                              | Expected                | Actual                          | Pass/Fail
-- A  | USER1: UPDATE grade = 'A' id=1     | Success                 | 1 row updated                   | Pass
-- B  | USER1: calculate_grade(1)          | Success, returns B      | Returned B                      | Pass
-- C  | USER2: UPDATE grade = 'A' id=1     | ORA-20004 rejected      | ORA-20004 not authorized        | Pass
-- D  | USER2: USER1.calculate_grade(1)    | ORA-20004 rejected      | ORA-20004 not authorized        | Pass
-- E  | Score 0                            | F                       | F                               | Pass
-- F  | Score 59                           | F                       | F                               | Pass
-- G  | Score 59.99                        | F                       | F                               | Pass
-- H  | Score 60                           | D                       | D                               | Pass
-- I  | Score 69.99                        | D                       | D                               | Pass
-- J  | Score 70                           | C                       | C                               | Pass
-- K  | Score 79.99                        | C                       | C                               | Pass
-- L  | Score 80                           | B                       | B                               | Pass
-- M  | Score 89.99                        | B                       | B                               | Pass
-- N  | Score 90                           | A                       | A                               | Pass
-- O  | Score 100                          | A                       | A                               | Pass
-- P  | NULL score, id 1                   | ORA-20002               | ORA-20002 Invalid exam score    | Pass
-- Q  | Score 101, id 1                    | ORA-02290 (constraint)  | ORA-02290 check constraint      | Pass
-- R  | calculate_grade(999)               | ORA-20003               | ORA-20003 Result id not found   | Pass