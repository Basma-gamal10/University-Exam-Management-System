SELECT table_name FROM user_tables;
SELECT * FROM ExamResults;
UPDATE ExamResults SET grade = 'A' WHERE id = 1;

DECLARE
    v_g VARCHAR2(2);
BEGIN
    v_g := calculate_grade(1);
    DBMS_OUTPUT.PUT_LINE('USER1 function result: ' || v_g);
END;
/

ROLLBACK;
SELECT object_name, status FROM user_objects
WHERE object_name IN ('CALCULATE_GRADE', 'TRG_EXAMRESULTS_GRADE_AUTH');