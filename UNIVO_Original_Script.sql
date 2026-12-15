CREATE DATABASE UNIVO_Phase3;

USE UNIVO_Phase3;

CREATE TABLE Department (
    DepartmentID INT UNSIGNED NOT NULL AUTO_INCREMENT,
    DepartmentName VARCHAR(100) NOT NULL,
    HeadOfDepartment VARCHAR(100) NULL,
    CONSTRAINT pk_department PRIMARY KEY (DepartmentID),
    CONSTRAINT uq_department_name UNIQUE (DepartmentName)
);

CREATE TABLE Faculty (
    FacultyID INT UNSIGNED NOT NULL AUTO_INCREMENT,
    FacultyName VARCHAR(100) NOT NULL,
    Email VARCHAR(100) NOT NULL,
    Phone VARCHAR(15) NULL,
    Designation VARCHAR(50) NULL,
    DepartmentID INT UNSIGNED NOT NULL,
    CONSTRAINT pk_faculty PRIMARY KEY (FacultyID),
    CONSTRAINT uq_faculty_email UNIQUE (Email),
    CONSTRAINT fk_faculty_department FOREIGN KEY (DepartmentID)
        REFERENCES Department (DepartmentID)
        ON UPDATE CASCADE ON DELETE RESTRICT
);

SHOW TABLES;

CREATE TABLE Student (
    StudentID INT UNSIGNED NOT NULL AUTO_INCREMENT,
    RollNo VARCHAR(20) NOT NULL,
    FirstName VARCHAR(50) NOT NULL,
    LastName VARCHAR(50) NOT NULL,
    Email VARCHAR(100) NOT NULL,
    Phone VARCHAR(15) NULL,
    Street VARCHAR(100) NULL,
    City VARCHAR(50) NULL,
    State VARCHAR(50) NULL,
    PIN CHAR(6) NULL,
    DepartmentID INT UNSIGNED NOT NULL,
    Semester TINYINT UNSIGNED NOT NULL,
    Section VARCHAR(5) NOT NULL,
    CGPA DECIMAL(4,2) NULL,

    CONSTRAINT pk_student PRIMARY KEY (StudentID),
    CONSTRAINT uq_student_rollno UNIQUE (RollNo),
    CONSTRAINT uq_student_email UNIQUE (Email),
    CONSTRAINT chk_student_cgpa CHECK (CGPA BETWEEN 0 AND 10),
    CONSTRAINT chk_student_semester CHECK (Semester >= 1),
    CONSTRAINT chk_student_pin CHECK (PIN REGEXP '^[0-9]{6}$'),

    CONSTRAINT fk_student_department FOREIGN KEY (DepartmentID)
        REFERENCES Department (DepartmentID)
        ON UPDATE CASCADE ON DELETE RESTRICT
);

CREATE TABLE Subject (
    SubjectCode VARCHAR(10) NOT NULL,
    SubjectName VARCHAR(100) NOT NULL,
    DepartmentID INT UNSIGNED NOT NULL,
    FacultyID INT UNSIGNED NOT NULL,
    Semester TINYINT UNSIGNED NOT NULL,
    Credits TINYINT UNSIGNED NOT NULL,

    CONSTRAINT pk_subject PRIMARY KEY (SubjectCode),
    CONSTRAINT chk_subject_semester CHECK (Semester >= 1),
    CONSTRAINT chk_subject_credits CHECK (Credits > 0),

    CONSTRAINT fk_subject_department FOREIGN KEY (DepartmentID)
        REFERENCES Department (DepartmentID)
        ON UPDATE CASCADE ON DELETE RESTRICT,

    CONSTRAINT fk_subject_faculty FOREIGN KEY (FacultyID)
        REFERENCES Faculty (FacultyID)
        ON UPDATE CASCADE ON DELETE RESTRICT
);


SHOW TABLES;

CREATE TABLE Enrollment (
    EnrollmentID INT UNSIGNED NOT NULL AUTO_INCREMENT,
    StudentID INT UNSIGNED NOT NULL,
    SubjectCode VARCHAR(10) NOT NULL,
    Semester TINYINT UNSIGNED NOT NULL,
    AcademicYear CHAR(9) NOT NULL,

    CONSTRAINT pk_enrollment PRIMARY KEY (EnrollmentID),
    CONSTRAINT uq_enrollment UNIQUE (StudentID, SubjectCode, AcademicYear),
    CONSTRAINT chk_enrollment_semester CHECK (Semester >= 1),
    CONSTRAINT chk_enrollment_year CHECK (AcademicYear REGEXP '^[0-9]{4}-[0-9]{4}$'),

    CONSTRAINT fk_enrollment_student FOREIGN KEY (StudentID)
        REFERENCES Student (StudentID)
        ON UPDATE CASCADE ON DELETE RESTRICT,

    CONSTRAINT fk_enrollment_subject FOREIGN KEY (SubjectCode)
        REFERENCES Subject (SubjectCode)
        ON UPDATE CASCADE ON DELETE RESTRICT
);


CREATE TABLE AttendanceRecord (
    AttendanceID INT UNSIGNED NOT NULL AUTO_INCREMENT,
    StudentID INT UNSIGNED NOT NULL,
    SubjectCode VARCHAR(10) NOT NULL,
    AttendedClasses SMALLINT UNSIGNED NOT NULL DEFAULT 0,
    TotalClasses SMALLINT UNSIGNED NOT NULL DEFAULT 0,
    Status ENUM('Safe','Warning','Critical') NOT NULL,

    CONSTRAINT pk_attendance PRIMARY KEY (AttendanceID),
    CONSTRAINT uq_attendance UNIQUE (StudentID, SubjectCode),
    CONSTRAINT chk_attendance_classes CHECK (AttendedClasses <= TotalClasses),

    CONSTRAINT fk_attendance_student FOREIGN KEY (StudentID)
        REFERENCES Student (StudentID)
        ON UPDATE CASCADE ON DELETE RESTRICT,

    CONSTRAINT fk_attendance_subject FOREIGN KEY (SubjectCode)
        REFERENCES Subject (SubjectCode)
        ON UPDATE CASCADE ON DELETE RESTRICT
);


CREATE TABLE TimetableSlot (
    SlotID INT UNSIGNED NOT NULL AUTO_INCREMENT,
    SubjectCode VARCHAR(10) NOT NULL,
    `Day` ENUM('Monday','Tuesday','Wednesday','Thursday','Friday','Saturday','Sunday') NOT NULL,
    StartTime TIME NOT NULL,
    EndTime TIME NOT NULL,
    Room VARCHAR(20) NOT NULL,
    SessionType ENUM('Lecture','Lab','Tutorial') NOT NULL,

    CONSTRAINT pk_timetable PRIMARY KEY (SlotID),
    CONSTRAINT chk_timetable_time CHECK (EndTime > StartTime),

    CONSTRAINT fk_timetable_subject FOREIGN KEY (SubjectCode)
        REFERENCES Subject (SubjectCode)
        ON UPDATE CASCADE ON DELETE RESTRICT
);


SHOW TABLES;

CREATE TABLE Assignment (
    AssignmentID INT UNSIGNED NOT NULL AUTO_INCREMENT,
    SubjectCode VARCHAR(10) NOT NULL,
    FacultyID INT UNSIGNED NOT NULL,
    Title VARCHAR(150) NOT NULL,
    Description TEXT NULL,
    DueDate DATE NOT NULL,
    TotalMarks DECIMAL(5,2) NOT NULL,
    Priority ENUM('High','Medium','Low') NOT NULL,

    CONSTRAINT pk_assignment PRIMARY KEY (AssignmentID),
    CONSTRAINT chk_assignment_marks CHECK (TotalMarks > 0),

    CONSTRAINT fk_assignment_subject FOREIGN KEY (SubjectCode)
        REFERENCES Subject (SubjectCode)
        ON UPDATE CASCADE ON DELETE RESTRICT,

    CONSTRAINT fk_assignment_faculty FOREIGN KEY (FacultyID)
        REFERENCES Faculty (FacultyID)
        ON UPDATE CASCADE ON DELETE RESTRICT
);


CREATE TABLE AssignmentSubmission (
    SubmissionID INT UNSIGNED NOT NULL AUTO_INCREMENT,
    AssignmentID INT UNSIGNED NOT NULL,
    StudentID INT UNSIGNED NOT NULL,
    Status ENUM('Pending','Submitted','Graded') NOT NULL DEFAULT 'Pending',
    SubmittedDate DATE NULL,
    SubmissionNotes TEXT NULL,
    AttachmentName VARCHAR(255) NULL,
    Marks DECIMAL(5,2) NULL,
    Grade VARCHAR(2) NULL,
    Feedback TEXT NULL,

    CONSTRAINT pk_submission PRIMARY KEY (SubmissionID),
    CONSTRAINT uq_submission UNIQUE (StudentID, AssignmentID),
    CONSTRAINT chk_submission_marks CHECK (Marks >= 0),

    CONSTRAINT fk_submission_assignment FOREIGN KEY (AssignmentID)
        REFERENCES Assignment (AssignmentID)
        ON UPDATE CASCADE ON DELETE RESTRICT,

    CONSTRAINT fk_submission_student FOREIGN KEY (StudentID)
        REFERENCES Student (StudentID)
        ON UPDATE CASCADE ON DELETE RESTRICT
);


CREATE TABLE StudyNote (
    NoteID INT UNSIGNED NOT NULL AUTO_INCREMENT,
    SubjectCode VARCHAR(10) NOT NULL,
    FacultyID INT UNSIGNED NOT NULL,
    Title VARCHAR(150) NOT NULL,
    NoteType ENUM('PDF','PPT','DOCX') NOT NULL,
    UploadDate DATE NOT NULL,

    CONSTRAINT pk_studynote PRIMARY KEY (NoteID),

    CONSTRAINT fk_note_subject FOREIGN KEY (SubjectCode)
        REFERENCES Subject (SubjectCode)
        ON UPDATE CASCADE ON DELETE RESTRICT,

    CONSTRAINT fk_note_faculty FOREIGN KEY (FacultyID)
        REFERENCES Faculty (FacultyID)
        ON UPDATE CASCADE ON DELETE RESTRICT
);

SHOW TABLES;


USE UNIVO_Phase3;

INSERT INTO Department (DepartmentID, DepartmentName, HeadOfDepartment) VALUES
(1, 'Computer Science and Engineering', 'Dr. Rajesh Verma'),
(2, 'Electronics and Communication Engineering', 'Dr. Sunita Rao');

INSERT INTO Faculty (FacultyID, FacultyName, Email, Phone, Designation, DepartmentID) VALUES
(1, 'Dr. Anil Kumar', 'anil.kumar@univo.edu', '9876500001', 'Professor', 1),
(2, 'Ms. Neha Gupta', 'neha.gupta@univo.edu', '9876500002', 'Assistant Professor', 1),
(3, 'Dr. Meera Iyer', 'meera.iyer@univo.edu', NULL, 'Associate Professor', 2);

SELECT * FROM Department;

SELECT * FROM Faculty;


INSERT INTO Student
(StudentID, RollNo, FirstName, LastName, Email, Phone, Street, City,
 State, PIN, DepartmentID, Semester, Section, CGPA)
VALUES
(1, '2510990101', 'Aarav', 'Mehta', 'aarav.mehta@univo.edu',
 '9811000001', '12 Model Town', 'Patiala', 'Punjab', '147001', 1, 3, '3G10', 8.45),

(2, '2510990102', 'Simran', 'Kaur', 'simran.kaur@univo.edu',
 '9811000002', '45 Sector 17', 'Chandigarh', 'Chandigarh', '160017', 1, 3, '3G10', 9.10),

(3, '2510990107', 'Rohan', 'Das', 'rohan.das@univo.edu',
 NULL, NULL, NULL, NULL, NULL, 2, 3, '3G11', NULL);
 
 
 INSERT INTO Subject
(SubjectCode, SubjectName, DepartmentID, FacultyID, Semester, Credits)
VALUES
('CS201', 'Database Management Systems', 1, 1, 3, 4),
('CS202', 'Data Structures', 1, 2, 3, 4),
('EC201', 'Digital Electronics', 2, 3, 3, 3);

SELECT * FROM Student;

SELECT * FROM Subject;


INSERT INTO Enrollment
(EnrollmentID, StudentID, SubjectCode, Semester, AcademicYear)
VALUES
(1, 1, 'CS201', 3, '2025-2026'),
(2, 1, 'CS202', 3, '2025-2026'),
(3, 2, 'CS201', 3, '2025-2026'),
(4, 3, 'EC201', 3, '2025-2026');


INSERT INTO AttendanceRecord
(AttendanceID, StudentID, SubjectCode, AttendedClasses, TotalClasses, Status)
VALUES
(1, 1, 'CS201', 36, 40, 'Safe'),
(2, 1, 'CS202', 20, 40, 'Critical'),
(3, 2, 'CS201', 34, 40, 'Safe'),
(4, 3, 'EC201', 28, 35, 'Safe');


INSERT INTO TimetableSlot
(SlotID, SubjectCode, `Day`, StartTime, EndTime, Room, SessionType)
VALUES
(1, 'CS201', 'Monday', '09:00:00', '10:00:00', 'A-101', 'Lecture'),
(2, 'CS201', 'Wednesday', '11:00:00', '13:00:00', 'Lab-3', 'Lab'),
(3, 'CS201', 'Tuesday', '10:00:00', '11:00:00', 'A-102', 'Lecture'),
(4, 'EC201', 'Thursday', '14:00:00', '15:00:00', 'B-204', 'Tutorial');


SELECT * FROM Enrollment;

SELECT * FROM AttendanceRecord;

SELECT * FROM TimetableSlot;


INSERT INTO Assignment
(AssignmentID, SubjectCode, FacultyID, Title, Description, DueDate, TotalMarks, Priority)
VALUES
(1, 'CS201', 1, 'ER Diagram Design',
 'Draw an ER diagram for a library system.',
 '2025-11-20', 20.00, 'High'),

(2, 'CS201', 1, 'Normalization Exercise',
 'Normalize the given relation up to BCNF.',
 '2025-12-05', 25.00, 'Medium'),

(3, 'CS202', 2, 'Linked List Program',
 'Implement a singly linked list.',
 '2025-11-28', 15.00, 'Low');
 
 
 INSERT INTO AssignmentSubmission
(SubmissionID, AssignmentID, StudentID, Status, SubmittedDate,
 SubmissionNotes, AttachmentName, Marks, Grade, Feedback)
VALUES
(1, 1, 1, 'Graded', '2025-11-18',
 'Submitted before the due date.',
 'er_diagram_aarav.pdf', 18.00, 'A', 'Good work. Mark the keys clearly.'),

(2, 1, 2, 'Submitted', '2025-11-19',
 NULL, 'er_diagram_simran.pdf', NULL, NULL, NULL),

(3, 2, 1, 'Pending', NULL, NULL, NULL, NULL, NULL, NULL);


INSERT INTO StudyNote
(NoteID, SubjectCode, FacultyID, Title, NoteType, UploadDate)
VALUES
(1, 'CS201', 1, 'DBMS Unit 3: Normalization', 'PDF', '2025-10-10'),
(2, 'CS201', 1, 'ER Modelling Slides', 'PPT', '2025-09-25'),
(3, 'CS202', 2, 'Linked Lists Notes', 'DOCX', '2025-10-05');


SELECT * FROM Assignment;

SELECT * FROM AssignmentSubmission;

SELECT * FROM StudyNote;


SELECT 'Department' AS TableName, COUNT(*) AS TotalRows FROM Department
UNION ALL
SELECT 'Faculty', COUNT(*) FROM Faculty
UNION ALL
SELECT 'Student', COUNT(*) FROM Student
UNION ALL
SELECT 'Subject', COUNT(*) FROM Subject
UNION ALL
SELECT 'Enrollment', COUNT(*) FROM Enrollment
UNION ALL
SELECT 'AttendanceRecord', COUNT(*) FROM AttendanceRecord
UNION ALL
SELECT 'TimetableSlot', COUNT(*) FROM TimetableSlot
UNION ALL
SELECT 'Assignment', COUNT(*) FROM Assignment
UNION ALL
SELECT 'AssignmentSubmission', COUNT(*) FROM AssignmentSubmission
UNION ALL
SELECT 'StudyNote', COUNT(*) FROM StudyNote;


INSERT INTO Department
(DepartmentID, DepartmentName, HeadOfDepartment)
VALUES
(1, 'Test Department', 'Test Head');

INSERT INTO Department
(DepartmentID, DepartmentName, HeadOfDepartment)
VALUES
(3, 'Computer Science and Engineering', 'Test Head');

INSERT INTO Faculty
(FacultyID, FacultyName, Email, Phone, Designation, DepartmentID)
VALUES
(4, 'Test Faculty', 'test@univo.edu', '9876500099', 'Professor', 99);


INSERT INTO Student
(StudentID, RollNo, FirstName, LastName, Email, DepartmentID, Semester, Section, CGPA)
VALUES
(4, 'TEST001', 'Test', 'Student', 'test@student.com', 1, 3, '3G10', 11.50);

INSERT INTO AttendanceRecord
(AttendanceID, StudentID, SubjectCode, AttendedClasses, TotalClasses, Status)
VALUES
(5, 1, 'CS201', 45, 40, 'Safe');

DELETE FROM Student
WHERE RollNo = 'TEST001';

SELECT VERSION();

SHOW CREATE TABLE Student;

SELECT * FROM Student
WHERE RollNo = 'TEST001';


SELECT
    CONSTRAINT_NAME,
    CHECK_CLAUSE
FROM information_schema.CHECK_CONSTRAINTS
WHERE CONSTRAINT_SCHEMA = 'UNIVO_Phase3';


SELECT
    CONSTRAINT_NAME,
    ENFORCED
FROM information_schema.TABLE_CONSTRAINTS
WHERE CONSTRAINT_SCHEMA = 'UNIVO_Phase3'
AND TABLE_NAME = 'Student'
AND CONSTRAINT_TYPE = 'CHECK';


INSERT INTO Student
(StudentID, RollNo, FirstName, LastName, Email,
 DepartmentID, Semester, Section, CGPA)
VALUES
(4, 'TEST002', 'Test', 'Student', 'test2@student.com',
 1, 3, '3G10', 11.50);
 
 
 
 SELECT
    CONSTRAINT_NAME,
    ENFORCED
FROM information_schema.TABLE_CONSTRAINTS
WHERE CONSTRAINT_SCHEMA = 'UNIVO_Phase3'
AND TABLE_NAME = 'Student'
AND CONSTRAINT_TYPE = 'CHECK';

SELECT
    StudentID,
    RollNo,
    CGPA,
    CGPA BETWEEN 0 AND 10 AS IsValidCGPA
FROM Student
WHERE RollNo = 'TEST002';


DELETE FROM Student
WHERE RollNo = 'TEST002';


INSERT INTO Student
(StudentID, RollNo, FirstName, LastName, Email,
 DepartmentID, Semester, Section, CGPA)
VALUES
(4, 'TEST003', 'Test', 'Student', 'test3@student.com',
 1, 3, '3G10', 11.50);
 
 
 SELECT @@check_constraint_checks;
 
 
 DELETE FROM Student
WHERE RollNo = 'TEST003';



SELECT DATABASE(), VERSION(), @@version_comment;


SELECT
    COLUMN_NAME,
    COLUMN_TYPE,
    IS_NULLABLE
FROM information_schema.COLUMNS
WHERE TABLE_SCHEMA = 'univo_phase3'
AND TABLE_NAME = 'Student'
AND COLUMN_NAME = 'CGPA';

SHOW CREATE TABLE Student;


SELECT
    CONSTRAINT_NAME,
    CHECK_CLAUSE
FROM information_schema.CHECK_CONSTRAINTS
WHERE CONSTRAINT_SCHEMA = 'univo_phase3'
AND CONSTRAINT_NAME = 'chk_student_cgpa';


SELECT StudentID, RollNo, CGPA
FROM Student
WHERE RollNo = 'TEST003';



SELECT
    COLUMN_NAME,
    COLUMN_TYPE,
    IS_NULLABLE,
    COLUMN_DEFAULT,
    EXTRA
FROM information_schema.COLUMNS
WHERE TABLE_SCHEMA = 'univo_phase3'
AND TABLE_NAME = 'Student'
AND COLUMN_NAME = 'CGPA';

SELECT
    11.50 BETWEEN 0 AND 10 AS CGPA_Check,
    9.50 BETWEEN 0 AND 10 AS Valid_CGPA;
    
    
    SELECT
    TABLE_NAME,
    ENGINE
FROM information_schema.TABLES
WHERE TABLE_SCHEMA = 'univo_phase3'
AND TABLE_NAME = 'Student';


START TRANSACTION;

INSERT INTO Student
(StudentID, RollNo, FirstName, LastName, Email,
 DepartmentID, Semester, Section, CGPA)
VALUES
(4, 'TEST004', 'Test', 'Student', 'test4@student.com',
 1, 3, '3G10', 11.50);
 
 
 ROLLBACK;


ALTER TABLE Student
DROP CHECK chk_student_cgpa;

ALTER TABLE Student
ADD CONSTRAINT chk_student_cgpa
CHECK (CGPA >= 0 AND CGPA <= 10);

SELECT
    CONSTRAINT_NAME,
    CHECK_CLAUSE
FROM information_schema.CHECK_CONSTRAINTS
WHERE CONSTRAINT_SCHEMA = 'univo_phase3'
AND CONSTRAINT_NAME = 'chk_student_cgpa';

INSERT INTO Student
(StudentID, RollNo, FirstName, LastName, Email,
 DepartmentID, Semester, Section, CGPA)
VALUES
(4, 'TEST005', 'Test', 'Student', 'test5@student.com',
 1, 3, '3G10', 11.50);
 
 
SELECT COUNT(*) AS TotalStudents
FROM Student;
 
 
 
 SELECT 'Department' AS TableName, COUNT(*) AS TotalRows FROM Department
UNION ALL
SELECT 'Faculty', COUNT(*) FROM Faculty
UNION ALL
SELECT 'Student', COUNT(*) FROM Student
UNION ALL
SELECT 'Subject', COUNT(*) FROM Subject
UNION ALL
SELECT 'Enrollment', COUNT(*) FROM Enrollment
UNION ALL
SELECT 'AttendanceRecord', COUNT(*) FROM AttendanceRecord
UNION ALL
SELECT 'TimetableSlot', COUNT(*) FROM TimetableSlot
UNION ALL
SELECT 'Assignment', COUNT(*) FROM Assignment
UNION ALL
SELECT 'AssignmentSubmission', COUNT(*) FROM AssignmentSubmission
UNION ALL
SELECT 'StudyNote', COUNT(*) FROM StudyNote;


SELECT * FROM Student;

SELECT *
FROM Student
WHERE CGPA >= 9.0
ORDER BY CGPA DESC;




SELECT
    S.StudentID,
    S.FirstName,
    S.LastName,
    S.RollNo,
    D.DepartmentName
FROM Student S
INNER JOIN Department D
    ON S.DepartmentID = D.DepartmentID;
    
    
    
    
    SELECT
    S.StudentID,
    S.FirstName,
    S.LastName,
    E.SubjectCode,
    Sub.SubjectName,
    E.Semester,
    E.AcademicYear
FROM Enrollment E
INNER JOIN Student S
    ON E.StudentID = S.StudentID
INNER JOIN Subject Sub
    ON E.SubjectCode = Sub.SubjectCode
ORDER BY S.StudentID;


SELECT
    S.StudentID,
    S.FirstName,
    S.LastName,
    COUNT(E.SubjectCode) AS TotalSubjects
FROM Student S
LEFT JOIN Enrollment E
    ON S.StudentID = E.StudentID
GROUP BY
    S.StudentID,
    S.FirstName,
    S.LastName
ORDER BY S.StudentID;




SELECT
    ASU.SubmissionID,
    S.FirstName,
    S.LastName,
    A.Title AS AssignmentTitle,
    ASU.Status,
    ASU.Marks,
    ASU.Grade
FROM AssignmentSubmission ASU
INNER JOIN Student S
    ON ASU.StudentID = S.StudentID
INNER JOIN Assignment A
    ON ASU.AssignmentID = A.AssignmentID
ORDER BY ASU.SubmissionID;



SELECT
    S.FirstName,
    S.LastName,
    A.SubjectCode,
    A.AttendedClasses,
    A.TotalClasses,
    A.Status
FROM AttendanceRecord A
INNER JOIN Student S
    ON A.StudentID = S.StudentID
ORDER BY A.AttendanceID;



SELECT
    T.SlotID,
    S.SubjectName,
    T.`Day`,
    T.StartTime,
    T.EndTime,
    T.Room,
    T.SessionType
FROM TimetableSlot T
INNER JOIN Subject S
    ON T.SubjectCode = S.SubjectCode
ORDER BY T.SlotID;


SELECT
    N.NoteID,
    N.Title,
    N.NoteType,
    S.SubjectName,
    F.FacultyName,
    N.UploadDate
FROM StudyNote N
INNER JOIN Subject S
    ON N.SubjectCode = S.SubjectCode
INNER JOIN Faculty F
    ON N.FacultyID = F.FacultyID
ORDER BY N.NoteID;




SELECT *
FROM Enrollment e
JOIN Student s ON s.StudentID = e.StudentID
JOIN Department d ON d.DepartmentID = s.DepartmentID
JOIN Subject sub ON sub.SubjectCode = e.SubjectCode
JOIN Faculty f ON f.FacultyID = sub.FacultyID
JOIN AttendanceRecord a
    ON a.StudentID = e.StudentID
    AND a.SubjectCode = e.SubjectCode
JOIN TimetableSlot t ON t.SubjectCode = e.SubjectCode
JOIN StudyNote n ON n.SubjectCode = e.SubjectCode
JOIN Assignment asg ON asg.SubjectCode = e.SubjectCode
JOIN AssignmentSubmission sb
    ON sb.AssignmentID = asg.AssignmentID
    AND sb.StudentID = e.StudentID;
    
    
    
    SELECT DISTINCT
    e.EnrollmentID,
    t.SlotID,
    n.NoteID,
    asg.AssignmentID
FROM Enrollment e
JOIN Student s ON s.StudentID = e.StudentID
JOIN Department d ON d.DepartmentID = s.DepartmentID
JOIN Subject sub ON sub.SubjectCode = e.SubjectCode
JOIN Faculty f ON f.FacultyID = sub.FacultyID
JOIN AttendanceRecord a
    ON a.StudentID = e.StudentID
    AND a.SubjectCode = e.SubjectCode
JOIN TimetableSlot t ON t.SubjectCode = e.SubjectCode
JOIN StudyNote n ON n.SubjectCode = e.SubjectCode
JOIN Assignment asg ON asg.SubjectCode = e.SubjectCode
JOIN AssignmentSubmission sb
    ON sb.AssignmentID = asg.AssignmentID
    AND sb.StudentID = e.StudentID;
    
    
    
    
    SELECT
    d.DepartmentName,
    COUNT(s.StudentID) AS StudentCount
FROM Department d
LEFT JOIN Student s
    ON s.DepartmentID = d.DepartmentID
GROUP BY d.DepartmentID, d.DepartmentName;





SHOW TABLES;

DESCRIBE Student;



DESCRIBE Enrollment;


SELECT 'Department' AS TableName, COUNT(*) AS TotalRows FROM Department
UNION ALL
SELECT 'Faculty', COUNT(*) FROM Faculty
UNION ALL
SELECT 'Student', COUNT(*) FROM Student
UNION ALL
SELECT 'Subject', COUNT(*) FROM Subject
UNION ALL
SELECT 'Enrollment', COUNT(*) FROM Enrollment
UNION ALL
SELECT 'AttendanceRecord', COUNT(*) FROM AttendanceRecord
UNION ALL
SELECT 'TimetableSlot', COUNT(*) FROM TimetableSlot
UNION ALL
SELECT 'Assignment', COUNT(*) FROM Assignment
UNION ALL
SELECT 'AssignmentSubmission', COUNT(*) FROM AssignmentSubmission
UNION ALL
SELECT 'StudyNote', COUNT(*) FROM StudyNote;



INSERT INTO Student
(StudentID, RollNo, FirstName, LastName, Email, DepartmentID, Semester, Section)
VALUES
(1, 'TEST101', 'Test', 'Student', 'test101@univo.edu', 1, 3, '3G10');



INSERT INTO Student
(StudentID, RollNo, FirstName, LastName, Email, DepartmentID, Semester, Section)
VALUES
(4, '2510990101', 'Test', 'Student', 'testunique@univo.edu', 1, 3, '3G10');


INSERT INTO Student
(StudentID, RollNo, FirstName, LastName, Email, DepartmentID, Semester, Section)
VALUES
(4, 'TEST104', 'Test', 'Student', 'test104@univo.edu', 999, 3, '3G10');



INSERT INTO Student
(StudentID, RollNo, FirstName, LastName, Email, DepartmentID, Semester, Section)
VALUES
(4, 'TEST105', NULL, 'Student', 'test105@univo.edu', 1, 3, '3G10');


INSERT INTO Student
(StudentID, RollNo, FirstName, LastName, Email, DepartmentID, Semester, Section, CGPA)
VALUES
(4, 'TEST109', 'Test', 'Student', 'test109@univo.edu', 1, 3, '3G10', 11.50);



SELECT
    CONSTRAINT_NAME,
    DELETE_RULE
FROM information_schema.REFERENTIAL_CONSTRAINTS
WHERE CONSTRAINT_SCHEMA = DATABASE()
AND TABLE_NAME = 'Student';


DELETE FROM Department
WHERE DepartmentID = 1;




SELECT * 
FROM Department
WHERE DepartmentID = 1;


SHOW TABLES;















USE UNIVO_Phase3;

DROP PROCEDURE IF EXISTS p4_cursor_attendance_alerts;
DROP PROCEDURE IF EXISTS p4_cursor_pending_submissions;
DROP PROCEDURE IF EXISTS p4_department_student_count;
DROP PROCEDURE IF EXISTS p4_student_enrollment_summary;
DROP FUNCTION IF EXISTS p4_attendance_percentage;
DROP FUNCTION IF EXISTS p4_submission_percentage;
DROP TRIGGER IF EXISTS p4_validate_marks_insert;
DROP TRIGGER IF EXISTS p4_validate_marks_update;

DELIMITER $$

CREATE PROCEDURE p4_cursor_attendance_alerts()
BEGIN
    DECLARE v_done INT DEFAULT 0;
    DECLARE v_student_id INT;
    DECLARE v_first_name VARCHAR(50);
    DECLARE v_last_name VARCHAR(50);
    DECLARE v_subject_code VARCHAR(10);
    DECLARE v_attended INT;
    DECLARE v_total INT;
    DECLARE v_percentage DECIMAL(5,2);

    DECLARE attendance_cursor CURSOR FOR
        SELECT s.StudentID, s.FirstName, s.LastName,
               a.SubjectCode, a.AttendedClasses, a.TotalClasses
        FROM AttendanceRecord a
        JOIN Student s ON s.StudentID = a.StudentID
        WHERE a.TotalClasses > 0;

    DECLARE CONTINUE HANDLER FOR NOT FOUND SET v_done = 1;

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        DROP TEMPORARY TABLE IF EXISTS P4_AttendanceAlerts;
        RESIGNAL;
    END;

    CREATE TEMPORARY TABLE IF NOT EXISTS P4_AttendanceAlerts (
        StudentID INT,
        StudentName VARCHAR(110),
        SubjectCode VARCHAR(10),
        AttendancePercentage DECIMAL(5,2),
        Alert VARCHAR(30)
    );

    TRUNCATE TABLE P4_AttendanceAlerts;

    OPEN attendance_cursor;

    attendance_loop: LOOP
        FETCH attendance_cursor
        INTO v_student_id, v_first_name, v_last_name,
             v_subject_code, v_attended, v_total;

        IF v_done = 1 THEN
            LEAVE attendance_loop;
        END IF;

        SET v_percentage = (v_attended / v_total) * 100;

        IF v_percentage < 75 THEN
            INSERT INTO P4_AttendanceAlerts
            VALUES (
                v_student_id,
                CONCAT(v_first_name, ' ', v_last_name),
                v_subject_code,
                v_percentage,
                'Attendance Below 75%'
            );
        END IF;
    END LOOP;

    CLOSE attendance_cursor;

    SELECT * FROM P4_AttendanceAlerts;
END$$

CREATE PROCEDURE p4_cursor_pending_submissions()
BEGIN
    DECLARE v_done INT DEFAULT 0;
    DECLARE v_submission_id INT;
    DECLARE v_student_id INT;
    DECLARE v_assignment_id INT;
    DECLARE v_status VARCHAR(30);

    DECLARE submission_cursor CURSOR FOR
        SELECT SubmissionID, StudentID, AssignmentID, Status
        FROM AssignmentSubmission
        WHERE Status IN ('Pending', 'Submitted');

    DECLARE CONTINUE HANDLER FOR NOT FOUND SET v_done = 1;

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        DROP TEMPORARY TABLE IF EXISTS P4_PendingReport;
        RESIGNAL;
    END;

    CREATE TEMPORARY TABLE IF NOT EXISTS P4_PendingReport (
        SubmissionID INT,
        StudentID INT,
        AssignmentID INT,
        SubmissionStatus VARCHAR(30)
    );

    TRUNCATE TABLE P4_PendingReport;

    OPEN submission_cursor;

    submission_loop: LOOP
        FETCH submission_cursor
        INTO v_submission_id, v_student_id,
             v_assignment_id, v_status;

        IF v_done = 1 THEN
            LEAVE submission_loop;
        END IF;

        INSERT INTO P4_PendingReport
        VALUES (
            v_submission_id, v_student_id,
            v_assignment_id, v_status
        );
    END LOOP;

    CLOSE submission_cursor;

    SELECT * FROM P4_PendingReport;
END$$

CREATE PROCEDURE p4_department_student_count(
    IN p_department_id INT,
    OUT p_student_count INT
)
BEGIN
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        SET p_student_count = 0;
        RESIGNAL;
    END;

    SELECT COUNT(*)
    INTO p_student_count
    FROM Student
    WHERE DepartmentID = p_department_id;
END$$

CREATE PROCEDURE p4_student_enrollment_summary(
    IN p_student_id INT,
    OUT p_enrollment_count INT,
    OUT p_subject_count INT
)
BEGIN
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        SET p_enrollment_count = 0;
        SET p_subject_count = 0;
        RESIGNAL;
    END;

    SELECT COUNT(*), COUNT(DISTINCT SubjectCode)
    INTO p_enrollment_count, p_subject_count
    FROM Enrollment
    WHERE StudentID = p_student_id;
END$$

CREATE FUNCTION p4_attendance_percentage(
    p_student_id INT,
    p_subject_code VARCHAR(10)
)
RETURNS DECIMAL(5,2)
READS SQL DATA
BEGIN
    DECLARE v_percentage DECIMAL(5,2) DEFAULT 0;

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
        RETURN 0;

    SELECT COALESCE(
        MAX(
            CASE
                WHEN TotalClasses > 0
                THEN (AttendedClasses / TotalClasses) * 100
                ELSE 0
            END
        ), 0
    )
    INTO v_percentage
    FROM AttendanceRecord
    WHERE StudentID = p_student_id
      AND SubjectCode = p_subject_code;

    RETURN v_percentage;
END$$

CREATE FUNCTION p4_submission_percentage(
    p_submission_id INT
)
RETURNS DECIMAL(5,2)
READS SQL DATA
BEGIN
    DECLARE v_percentage DECIMAL(5,2) DEFAULT 0;

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
        RETURN 0;

    SELECT COALESCE(
        MAX(
            CASE
                WHEN a.TotalMarks > 0 AND sb.Marks IS NOT NULL
                THEN (sb.Marks / a.TotalMarks) * 100
                ELSE 0
            END
        ), 0
    )
    INTO v_percentage
    FROM AssignmentSubmission sb
    JOIN Assignment a
      ON a.AssignmentID = sb.AssignmentID
    WHERE sb.SubmissionID = p_submission_id;

    RETURN v_percentage;
END$$

CREATE TRIGGER p4_validate_marks_insert
BEFORE INSERT ON AssignmentSubmission
FOR EACH ROW
BEGIN
    DECLARE v_total_marks INT DEFAULT NULL;

    DECLARE CONTINUE HANDLER FOR NOT FOUND
        SET v_total_marks = NULL;

    SELECT TotalMarks
    INTO v_total_marks
    FROM Assignment
    WHERE AssignmentID = NEW.AssignmentID;

    IF v_total_marks IS NULL THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Assignment not found or total marks unavailable';
    END IF;

    IF NEW.Marks IS NOT NULL
       AND (NEW.Marks < 0 OR NEW.Marks > v_total_marks) THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Marks cannot exceed assignment total marks';
    END IF;
END$$

CREATE TRIGGER p4_validate_marks_update
BEFORE UPDATE ON AssignmentSubmission
FOR EACH ROW
BEGIN
    DECLARE v_total_marks INT DEFAULT NULL;

    DECLARE CONTINUE HANDLER FOR NOT FOUND
        SET v_total_marks = NULL;

    SELECT TotalMarks
    INTO v_total_marks
    FROM Assignment
    WHERE AssignmentID = NEW.AssignmentID;

    IF v_total_marks IS NULL THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Assignment not found or total marks unavailable';
    END IF;

    IF NEW.Marks IS NOT NULL
       AND (NEW.Marks < 0 OR NEW.Marks > v_total_marks) THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Updated marks cannot exceed assignment total marks';
    END IF;
END$$

DELIMITER ;


SHOW PROCEDURE STATUS
WHERE Db = 'UNIVO_Phase3';



SHOW FUNCTION STATUS
WHERE Db = 'UNIVO_Phase3';


SHOW TRIGGERS;



CALL p4_cursor_attendance_alerts();

CALL p4_cursor_pending_submissions();

SET @student_count = 0;
CALL p4_department_student_count(1, @student_count);
SELECT @student_count AS DepartmentStudentCount;

SET @enrollment_count = 0;
SET @subject_count = 0;
CALL p4_student_enrollment_summary(1, @enrollment_count, @subject_count);
SELECT @enrollment_count AS TotalEnrollments,
       @subject_count AS DifferentSubjects;

SELECT StudentID, SubjectCode,
       p4_attendance_percentage(StudentID, SubjectCode) AS AttendancePercentage
FROM AttendanceRecord;

SELECT SubmissionID,
       p4_submission_percentage(SubmissionID) AS MarksPercentage
FROM AssignmentSubmission;




SHOW PROCEDURE STATUS
WHERE Db = 'UNIVO_Phase3';

SHOW FUNCTION STATUS
WHERE Db = 'UNIVO_Phase3';

SHOW TRIGGERS FROM UNIVO_Phase3;



CALL p4_cursor_attendance_alerts();

CALL p4_cursor_pending_submissions();

CALL p4_cursor_attendance_alerts();





SET @student_count = 0;
CALL p4_department_student_count(1, @student_count);
SELECT @student_count AS DepartmentStudentCount;


SET @enrollment_count = 0;
SET @subject_count = 0;
CALL p4_student_enrollment_summary(1, @enrollment_count, @subject_count);
SELECT @enrollment_count AS TotalEnrollments,
       @subject_count AS DifferentSubjects;
       
       
       
       
SELECT StudentID, SubjectCode,
       p4_attendance_percentage(StudentID, SubjectCode) AS AttendancePercentage
FROM AttendanceRecord;


SELECT SubmissionID,
       p4_submission_percentage(SubmissionID) AS MarksPercentage
FROM AssignmentSubmission;


SHOW CREATE TRIGGER p4_validate_marks_insert;
SHOW TRIGGERS FROM UNIVO_Phase3
WHERE `Trigger` = 'p4_validate_marks_insert';

SHOW CREATE TRIGGER p4_validate_marks_insert;


SELECT ACTION_STATEMENT
FROM information_schema.TRIGGERS
WHERE TRIGGER_SCHEMA = 'UNIVO_Phase3'
AND TRIGGER_NAME = 'p4_validate_marks_insert';


SELECT CHAR_LENGTH(ACTION_STATEMENT) AS TriggerCodeLength
FROM information_schema.TRIGGERS
WHERE TRIGGER_SCHEMA = 'UNIVO_Phase3'
AND TRIGGER_NAME = 'p4_validate_marks_insert';




SELECT SUBSTRING(ACTION_STATEMENT, 1, 250) AS TriggerPart1
FROM information_schema.TRIGGERS
WHERE TRIGGER_SCHEMA = 'UNIVO_Phase3'
AND TRIGGER_NAME = 'p4_validate_marks_insert';



SELECT SUBSTRING(ACTION_STATEMENT, 251, 250) AS TriggerPart2
FROM information_schema.TRIGGERS
WHERE TRIGGER_SCHEMA = 'UNIVO_Phase3'
AND TRIGGER_NAME = 'p4_validate_marks_insert';


SELECT SUBSTRING(ACTION_STATEMENT, 501, 250) AS TriggerPart3
FROM information_schema.TRIGGERS
WHERE TRIGGER_SCHEMA = 'UNIVO_Phase3'
AND TRIGGER_NAME = 'p4_validate_marks_insert';


DESCRIBE AssignmentSubmission;



SELECT * FROM Assignment;
INSERT INTO AssignmentSubmission
(AssignmentID, StudentID, Status, Marks)
VALUES
(1, 3, 'Graded', 25.00);

UPDATE AssignmentSubmission
SET Marks = 25.00
WHERE SubmissionID = 1;