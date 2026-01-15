-- =========================================
-- BÀI 3: QUẢN LÝ CHUYỂN LƯƠNG NHÂN VIÊN
-- =========================================

CREATE TABLE employees (
    emp_id INT PRIMARY KEY AUTO_INCREMENT,
    emp_name VARCHAR(50),
    salary DECIMAL(10,2)
);

CREATE TABLE company_funds (
    fund_id INT PRIMARY KEY AUTO_INCREMENT,
    balance DECIMAL(15,2)
);

CREATE TABLE payroll (
    payroll_id INT PRIMARY KEY AUTO_INCREMENT,
    emp_id INT,
    salary DECIMAL(10,2),
    pay_date DATE,
    FOREIGN KEY (emp_id) REFERENCES employees(emp_id)
);

INSERT INTO employees (emp_name, salary) VALUES
('Nguyễn Văn A', 800.00),
('Trần Thị B', 1200.00),
('Lê Văn C', 1000.00);

INSERT INTO company_funds (balance) VALUES
(5000.00);

DELIMITER $$

CREATE PROCEDURE pay_salary(
    IN p_emp_id INT
)
BEGIN
    DECLARE v_salary DECIMAL(10,2);
    DECLARE v_balance DECIMAL(15,2);
    DECLARE v_bank_status INT DEFAULT 1; 

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
    END;

    START TRANSACTION;

    SELECT salary INTO v_salary
    FROM employees
    WHERE emp_id = p_emp_id
    FOR UPDATE;

    SELECT balance INTO v_balance
    FROM company_funds
    WHERE fund_id = 1
    FOR UPDATE;

    IF v_balance < v_salary THEN
        ROLLBACK;
    ELSE
        UPDATE company_funds
        SET balance = balance - v_salary
        WHERE fund_id = 1;

        INSERT INTO payroll (emp_id, salary, pay_date)
        VALUES (p_emp_id, v_salary, CURDATE());

        IF v_bank_status = 0 THEN
            ROLLBACK;
        ELSE
            COMMIT;
        END IF;
    END IF;

END$$

DELIMITER ;

CALL pay_salary(1);

-- 7. Kiểm tra kết quả
SELECT * FROM company_funds;
SELECT * FROM payroll;
