


CREATE DATABASE StudentPerformance;
USE StudentPerformance;


CREATE TABLE Students (
    student_id INT PRIMARY KEY AUTO_INCREMENT,
    name VARCHAR(100),
    department VARCHAR(50)
);

CREATE TABLE Courses (
    course_id INT PRIMARY KEY AUTO_INCREMENT,
    course_name VARCHAR(100),
    department VARCHAR(50),
    credits INT
);

CREATE TABLE Enrollments (
    enrollment_id INT PRIMARY KEY AUTO_INCREMENT,
    student_id INT,
    course_id INT,
    grade DECIMAL(5,2),
    semester VARCHAR(25),
    FOREIGN KEY (student_id) REFERENCES Students(student_id),
    FOREIGN KEY (course_id) REFERENCES Courses(course_id)
);
INSERT INTO Students (name, department) VALUES
('Aarav', 'Computer Science'),
('Arjun', 'Mathematics'),
('Rohan', 'Physics'),
('Kunal', 'Chemistry'),
('Rajesh', 'Biology'),
('Ravi', 'Computer Science'),
('Suresh', 'Mathematics'),
('Vijay', 'Physics'),
('Manoj', 'Chemistry'),
('Anil', 'Biology'),
('Deepak', 'Computer Science'),
('Sanjay', 'Mathematics'),
('Amit', 'Physics'),
('Prakash', 'Chemistry'),
('Nitin', 'Biology'),
('Ashok', 'Computer Science'),
('Harish', 'Mathematics'),
('Gopal', 'Physics'),
('Dev', 'Chemistry'),
('Shyam', 'Biology');

INSERT INTO Courses (course_name, department, credits) VALUES
 ('Data Structures', 'Computer Science', 4),
  ('Calculus', 'Mathematics', 3),
  ('Algorithms', 'Computer Science', 4),
  ('Operating Systems', 'Computer Science', 4),
  ('Linear Algebra', 'Mathematics', 3),
  ('Database Systems', 'Computer Science', 4),
  ('Probability and Statistics', 'Mathematics', 3),
  ('Computer Networks', 'Computer Science', 4),
  ('Discrete Mathematics', 'Mathematics', 3),
  ('Software Engineering', 'Computer Science', 4),
  ('Numerical Methods', 'Mathematics', 3),
  ('Artificial Intelligence', 'Computer Science', 4),
  ('Real Analysis', 'Mathematics', 3),
  ('Machine Learning', 'Computer Science', 4),
  ('Topology', 'Mathematics', 3),
  ('Compiler Design', 'Computer Science', 4),
  ('Abstract Algebra', 'Mathematics', 3),
  ('Cyber Security', 'Computer Science', 4),
  ('Graph Theory', 'Mathematics', 3),
  ('Cloud Computing', 'Computer Science', 4);


INSERT INTO Enrollments (student_id, course_id, grade, semester) VALUES
(1, 1, 85, 'Fall2024'),
(1, 3, 90, 'Fall2024'),
(2, 2, 75, 'Fall2024'),
(3, 6, 88, 'Fall2024'),
(3, 1, 92, 'Fall2024'),
(4, 4, 78, 'Fall2024'),
(4, 6, 81, 'Fall2024'),
(5, 5, 69, 'Fall2024'),
(6, 1, 95, 'Fall2024'),
(6, 3, 89, 'Fall2024'),
(7, 2, 72, 'Fall2024'),
(8, 6, 84, 'Fall2024'),
(8, 1, 88, 'Fall2024'),
(9, 4, 76, 'Fall2024'),
(10, 5, 90, 'Fall2024'),
(10, 3, 85, 'Fall2024'),
(11, 1, 80, 'Fall2024'),
(12, 2, 87, 'Fall2024'),
(13, 6, 91, 'Fall2024'),
(14, 4, 73, 'Fall2024');


CREATE VIEW StudentGPA AS
SELECT 
    s.student_id,
    s.name,
    ROUND(SUM(e.grade * c.credits) / SUM(c.credits), 2) AS GPA
FROM Students s
JOIN Enrollments e ON s.student_id = e.student_id
JOIN Courses c ON c.course_id = e.course_id
GROUP BY s.student_id, s.name;

CREATE VIEW CoursePerformance AS
SELECT 
    c.course_id,
    c.course_name,
    AVG(e.grade) AS average_grade,
    COUNT(e.student_id) AS total_enrollments
FROM Courses c
JOIN Enrollments e ON c.course_id = e.course_id
GROUP BY c.course_id, c.course_name;

SELECT 
    student_id,
    name,
    GPA,
    RANK() OVER (ORDER BY GPA DESC) AS gpa_rank
FROM StudentGPA;


SELECT 
    e.student_id,
    s.name,
    c.course_name,
    e.grade,
    RANK() OVER (PARTITION BY c.course_id ORDER BY e.grade DESC) AS rank_in_course
FROM Enrollments e
JOIN Students s ON e.student_id = s.student_id
JOIN Courses c ON e.course_id = c.course_id;

CREATE USER 'faculty_user'@'localhost' IDENTIFIED BY 'faculty123';
GRANT SELECT ON StudentPerformance.CoursePerformance TO 'faculty_user'@'localhost';
GRANT SELECT ON StudentPerformance.StudentGPA TO 'faculty_user'@'localhost';


CREATE USER 'student_user'@'localhost' IDENTIFIED BY 'student123';
-- For demo purposes, allow SELECT on StudentGPA
GRANT SELECT ON StudentPerformance.StudentGPA TO 'student_user'@'localhost';

CREATE TABLE GradeChangesLog (
    log_id INT PRIMARY KEY AUTO_INCREMENT,
    enrollment_id INT,
    old_grade DECIMAL(5,2),
    new_grade DECIMAL(5,2),
    changed_on DATETIME,
    action_type ENUM('INSERT', 'UPDATE') NOT NULL
);


--After INSERT on Enrollments
--Logs initial grade when a new enrollment is added.

DELIMITER $$

CREATE TRIGGER trg_log_insert_grade
AFTER INSERT ON Enrollments
FOR EACH ROW
BEGIN
    INSERT INTO GradeChangesLog (enrollment_id, old_grade, new_grade, changed_on, action_type)
    VALUES (NEW.enrollment_id, NULL, NEW.grade, NOW(), 'INSERT');
END$$

DELIMITER ;


--After UPDATE on Enrollments
--Logs the old and new grade if a grade is updated.

DELIMITER $$

CREATE TRIGGER trg_log_update_grade
AFTER UPDATE ON Enrollments
FOR EACH ROW
BEGIN
    IF OLD.grade <> NEW.grade THEN
        INSERT INTO GradeChangesLog (enrollment_id, old_grade, new_grade, changed_on, action_type)
        VALUES (NEW.enrollment_id, OLD.grade, NEW.grade, NOW(), 'UPDATE');
    END IF;
END$$

DELIMITER ;


--Trigger to Prevent Invalid Grades
--Grades should be between 0 and 100. This trigger prevents insertion or updates outside the valid range.

--Prevent invalid INSERTs:

DELIMITER $$

CREATE TRIGGER trg_prevent_invalid_grade_insert
BEFORE INSERT ON Enrollments
FOR EACH ROW
BEGIN
    IF NEW.grade < 0 OR NEW.grade > 100 THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Grade must be between 0 and 100';
    END IF;
END$$

DELIMITER ;


--Prevent invalid UPDATEs:

DELIMITER $$

CREATE TRIGGER trg_prevent_invalid_grade_update
BEFORE UPDATE ON Enrollments
FOR EACH ROW
BEGIN
    IF NEW.grade < 0 OR NEW.grade > 100 THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Grade must be between 0 and 100';
    END IF;
END$$

DELIMITER ;