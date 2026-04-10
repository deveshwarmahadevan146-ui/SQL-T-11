create database task;

use task;

-- Employee table
CREATE TABLE employees (
    emp_id INT AUTO_INCREMENT PRIMARY KEY,
    name VARCHAR(50),
    salary DECIMAL(10,2),
    dept VARCHAR(50)
);

-- Audit table
CREATE TABLE audit_log (
    log_id INT AUTO_INCREMENT PRIMARY KEY,
    action VARCHAR(50),
    emp_id INT,
    timestamp DATETIME
);

-- Orders + Stock tables
CREATE TABLE stock (
    product_id INT PRIMARY KEY,
    product_name VARCHAR(50),
    quantity INT
);

CREATE TABLE orders (
    order_id INT AUTO_INCREMENT PRIMARY KEY,
    product_id INT,
    quantity INT
);

-- Update log table
CREATE TABLE update_log (
    log_id INT AUTO_INCREMENT PRIMARY KEY,
    emp_id INT,
    old_salary DECIMAL(10,2),
    new_salary DECIMAL(10,2),
    changed_at DATETIME
);

DELIMITER //

CREATE PROCEDURE add_employee(
    IN emp_name VARCHAR(50),
    IN emp_salary DECIMAL(10,2),
    IN emp_dept VARCHAR(50)
)
BEGIN
    INSERT INTO employees(name, salary, dept)
    VALUES(emp_name, emp_salary, emp_dept);
END //

DELIMITER ;

CALL add_employee('John', 50000, 'IT');
SELECT * FROM employees;

DELIMITER //

CREATE TRIGGER before_insert_employee
BEFORE INSERT ON employees
FOR EACH ROW
BEGIN
    IF NEW.salary < 0 THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Salary cannot be negative';
    END IF;
END //

DELIMITER ;

INSERT INTO employees(name, salary, dept)
VALUES('Mike', 1000, 'HR');  

DELIMITER //

CREATE TRIGGER after_order_insert
AFTER INSERT ON orders
FOR EACH ROW
BEGIN
    UPDATE stock
    SET quantity = quantity - NEW.quantity
    WHERE product_id = NEW.product_id;
END //

DELIMITER ;


-- Insert stock
INSERT INTO stock VALUES (1, 'Laptop', 10);

-- Place order
INSERT INTO orders(product_id, quantity) VALUES (1, 2);

SELECT * FROM stock;  

DELIMITER //

CREATE TRIGGER after_employee_update
AFTER UPDATE ON employees
FOR EACH ROW
BEGIN
    INSERT INTO update_log(emp_id, old_salary, new_salary, changed_at)
    VALUES(OLD.emp_id, OLD.salary, NEW.salary, NOW());
END //

DELIMITER ;


UPDATE employees
SET salary = 60000
WHERE emp_id = 1;

SELECT * FROM update_log;