-- Insert_Sample_Data.sql
-- Run after 01_Create_Tables.sql
-- Assumes the tables are empty and identity IDs are generated automatically.

SET SERVEROUTPUT ON;

------------------------------------------------------------
-- 1. PROFESSORS
------------------------------------------------------------

INSERT INTO Professors (name, department)
VALUES ('Dr. Ahmed Hassan', 'Computer Science');

INSERT INTO Professors (name, department)
VALUES ('Dr. Mona Ali', 'Information Systems');

INSERT INTO Professors (name, department)
VALUES ('Dr. Omar Khaled', 'Mathematics');


------------------------------------------------------------
-- 2. STUDENTS
------------------------------------------------------------

INSERT INTO Students (name, academic_status, total_credits)
VALUES ('Ali Mohamed', 'Active', 0);

INSERT INTO Students (name, academic_status, total_credits)
VALUES ('Sara Ahmed', 'Active', 0);

INSERT INTO Students (name, academic_status, total_credits)
VALUES ('Omar Hassan', 'Active', 0);

INSERT INTO Students (name, academic_status, total_credits)
VALUES ('Mariam Khaled', 'Active', 0);

INSERT INTO Students (name, academic_status, total_credits)
VALUES ('Youssef Adel', 'Active', 0);


------------------------------------------------------------
-- 3. COURSES
-- Prerequisite courses are inserted before dependent courses.
------------------------------------------------------------

INSERT INTO Courses (name, professor_id, credit_hours, prerequisite_course_id)
VALUES (
    'Introduction to Programming',
    (SELECT id FROM Professors WHERE name = 'Dr. Ahmed Hassan'),
    3,
    NULL
);

INSERT INTO Courses (name, professor_id, credit_hours, prerequisite_course_id)
VALUES (
    'Data Structures',
    (SELECT id FROM Professors WHERE name = 'Dr. Ahmed Hassan'),
    3,
    (SELECT id FROM Courses WHERE name = 'Introduction to Programming')
);

INSERT INTO Courses (name, professor_id, credit_hours, prerequisite_course_id)
VALUES (
    'Database Systems',
    (SELECT id FROM Professors WHERE name = 'Dr. Mona Ali'),
    3,
    NULL
);

INSERT INTO Courses (name, professor_id, credit_hours, prerequisite_course_id)
VALUES (
    'Advanced Databases',
    (SELECT id FROM Professors WHERE name = 'Dr. Mona Ali'),
    3,
    (SELECT id FROM Courses WHERE name = 'Database Systems')
);

INSERT INTO Courses (name, professor_id, credit_hours, prerequisite_course_id)
VALUES (
    'Mathematics I',
    (SELECT id FROM Professors WHERE name = 'Dr. Omar Khaled'),
    2,
    NULL
);


------------------------------------------------------------
-- 4. REGISTER
-- Register students in courses with no prerequisite.
------------------------------------------------------------

INSERT INTO Register (student_id, course_id)
VALUES (
    (SELECT id FROM Students WHERE name = 'Ali Mohamed'),
    (SELECT id FROM Courses WHERE name = 'Introduction to Programming')
);

INSERT INTO Register (student_id, course_id)
VALUES (
    (SELECT id FROM Students WHERE name = 'Sara Ahmed'),
    (SELECT id FROM Courses WHERE name = 'Introduction to Programming')
);

INSERT INTO Register (student_id, course_id)
VALUES (
    (SELECT id FROM Students WHERE name = 'Omar Hassan'),
    (SELECT id FROM Courses WHERE name = 'Database Systems')
);

INSERT INTO Register (student_id, course_id)
VALUES (
    (SELECT id FROM Students WHERE name = 'Mariam Khaled'),
    (SELECT id FROM Courses WHERE name = 'Database Systems')
);

INSERT INTO Register (student_id, course_id)
VALUES (
    (SELECT id FROM Students WHERE name = 'Youssef Adel'),
    (SELECT id FROM Courses WHERE name = 'Mathematics I')
);


------------------------------------------------------------
-- 5. EXAMS
------------------------------------------------------------

INSERT INTO Exams (course_id, exam_date, exam_type)
VALUES (
    (SELECT id FROM Courses WHERE name = 'Introduction to Programming'),
    DATE '2026-12-15',
    'Midterm'
);

INSERT INTO Exams (course_id, exam_date, exam_type)
VALUES (
    (SELECT id FROM Courses WHERE name = 'Introduction to Programming'),
    DATE '2027-01-20',
    'Final'
);

INSERT INTO Exams (course_id, exam_date, exam_type)
VALUES (
    (SELECT id FROM Courses WHERE name = 'Database Systems'),
    DATE '2026-12-17',
    'Midterm'
);

INSERT INTO Exams (course_id, exam_date, exam_type)
VALUES (
    (SELECT id FROM Courses WHERE name = 'Mathematics I'),
    DATE '2026-12-19',
    'Midterm'
);


------------------------------------------------------------
-- 6. EXAMRESULTS
-- One result per registration, based on the current table design.
------------------------------------------------------------

INSERT INTO ExamResults (registration_id, exam_score, grade, status)
VALUES (
    (SELECT r.id
     FROM Register r
     JOIN Students s ON s.id = r.student_id
     JOIN Courses c ON c.id = r.course_id
     WHERE s.name = 'Ali Mohamed'
       AND c.name = 'Introduction to Programming'),
    85,
    'B',
    'Pass'
);

INSERT INTO ExamResults (registration_id, exam_score, grade, status)
VALUES (
    (SELECT r.id
     FROM Register r
     JOIN Students s ON s.id = r.student_id
     JOIN Courses c ON c.id = r.course_id
     WHERE s.name = 'Sara Ahmed'
       AND c.name = 'Introduction to Programming'),
    55,
    'F',
    'Fail'
);

INSERT INTO ExamResults (registration_id, exam_score, grade, status)
VALUES (
    (SELECT r.id
     FROM Register r
     JOIN Students s ON s.id = r.student_id
     JOIN Courses c ON c.id = r.course_id
     WHERE s.name = 'Omar Hassan'
       AND c.name = 'Database Systems'),
    92,
    'A',
    'Pass'
);

INSERT INTO ExamResults (registration_id, exam_score, grade, status)
VALUES (
    (SELECT r.id
     FROM Register r
     JOIN Students s ON s.id = r.student_id
     JOIN Courses c ON c.id = r.course_id
     WHERE s.name = 'Mariam Khaled'
       AND c.name = 'Database Systems'),
    48,
    'F',
    'Fail'
);

INSERT INTO ExamResults (registration_id, exam_score, grade, status)
VALUES (
    (SELECT r.id
     FROM Register r
     JOIN Students s ON s.id = r.student_id
     JOIN Courses c ON c.id = r.course_id
     WHERE s.name = 'Youssef Adel'
       AND c.name = 'Mathematics I'),
    76,
    'C',
    'Pass'
);


------------------------------------------------------------
-- 7. WARNINGS
------------------------------------------------------------

INSERT INTO Warnings (student_id, warning_reason, warning_date)
VALUES (
    (SELECT id FROM Students WHERE name = 'Sara Ahmed'),
    'Failed Introduction to Programming',
    DATE '2026-12-20'
);

INSERT INTO Warnings (student_id, warning_reason, warning_date)
VALUES (
    (SELECT id FROM Students WHERE name = 'Mariam Khaled'),
    'Failed Database Systems',
    DATE '2026-12-20'
);


------------------------------------------------------------
-- 8. COMMIT
------------------------------------------------------------

COMMIT;

------------------------------------------------------------
-- 9. BASIC VERIFICATION
------------------------------------------------------------

SELECT * FROM Professors;
SELECT * FROM Students;
SELECT * FROM Courses;
SELECT * FROM Register;
SELECT * FROM Exams;
SELECT * FROM ExamResults;
SELECT * FROM Warnings;