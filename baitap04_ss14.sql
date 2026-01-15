-- =========================================
-- BÀI 4: QUẢN LÝ ĐĂNG KÝ HỌC PHẦN
-- =========================================

CREATE TABLE students (
    student_id INT PRIMARY KEY AUTO_INCREMENT,
    student_name VARCHAR(50) NOT NULL
);

CREATE TABLE courses (
    course_id INT PRIMARY KEY AUTO_INCREMENT,
    course_name VARCHAR(100) NOT NULL,
    available_seats INT NOT NULL
);

CREATE TABLE enrollments (
    enrollment_id INT PRIMARY KEY AUTO_INCREMENT,
    student_id INT,
    course_id INT,
    FOREIGN KEY (student_id) REFERENCES students(student_id),
    FOREIGN KEY (course_id) REFERENCES courses(course_id)
);

INSERT INTO students (student_name) VALUES
('Nguyễn Văn A'),
('Trần Thị B'),
('Lê Văn C');

INSERT INTO courses (course_name, available_seats) VALUES
('Cơ sở dữ liệu', 2),
('Lập trình Java', 1),
('Mạng máy tính', 0);

DELIMITER $$

CREATE PROCEDURE enroll_course(
    IN p_student_name VARCHAR(50),
    IN p_course_name VARCHAR(100)
)
BEGIN
    DECLARE v_student_id INT;
    DECLARE v_course_id INT;
    DECLARE v_available_seats INT;

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
    END;

    START TRANSACTION;

    SELECT student_id INTO v_student_id
    FROM students
    WHERE student_name = p_student_name
    FOR UPDATE;

    SELECT course_id, available_seats
    INTO v_course_id, v_available_seats
    FROM courses
    WHERE course_name = p_course_name
    FOR UPDATE;

    IF v_available_seats > 0 THEN

        INSERT INTO enrollments (student_id, course_id)
        VALUES (v_student_id, v_course_id);

        UPDATE courses
        SET available_seats = available_seats - 1
        WHERE course_id = v_course_id;

        COMMIT;
    ELSE
        ROLLBACK;
    END IF;

END$$

DELIMITER ;

CALL enroll_course('Nguyễn Văn A', 'Cơ sở dữ liệu');

-- 7. Kiểm tra kết quả
SELECT * FROM courses;
SELECT * FROM enrollments;
