UPDATE USER1.ExamResults SET grade = 'A' WHERE id = 1;
DECLARE
    v_g VARCHAR2(2);
BEGIN
    v_g := USER1.calculate_grade(1);
    DBMS_OUTPUT.PUT_LINE(v_g);
END;
/

ROLLBACK;