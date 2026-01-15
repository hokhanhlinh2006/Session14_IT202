-- =========================================
-- BÀI 2: XỬ LÝ ĐẶT HÀNG & CẬP NHẬT TỒN KHO
-- =========================================

-- 1. Tạo bảng products
CREATE TABLE products (
    product_id INT PRIMARY KEY AUTO_INCREMENT,
    product_name VARCHAR(50),
    price DECIMAL(10,2),
    stock INT NOT NULL
);

-- 2. Tạo bảng orders
CREATE TABLE orders (
    order_id INT PRIMARY KEY AUTO_INCREMENT,
    product_id INT,
    quantity INT NOT NULL,
    total_price DECIMAL(10,2),
    FOREIGN KEY (product_id) REFERENCES products(product_id)
);

-- 3. Thêm dữ liệu ban đầu cho products
INSERT INTO products (product_name, price, stock) VALUES
('Laptop Dell', 1500.00, 10),
('iPhone 13', 1200.00, 8),
('Samsung TV', 800.00, 5),
('AirPods Pro', 250.00, 20),
('MacBook Air', 1300.00, 7);

-- 4. Tạo Stored Procedure xử lý đặt hàng
DELIMITER $$

CREATE PROCEDURE place_order(
    IN p_product_id INT,
    IN p_quantity INT
)
BEGIN
    DECLARE v_stock INT;
    DECLARE v_price DECIMAL(10,2);
    DECLARE v_total_price DECIMAL(10,2);

    -- Nếu có lỗi SQL thì rollback
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
    END;

    START TRANSACTION;

    -- Lấy số lượng tồn kho và giá sản phẩm
    SELECT stock, price
    INTO v_stock, v_price
    FROM products
    WHERE product_id = p_product_id
    FOR UPDATE;

    -- Kiểm tra tồn kho
    IF v_stock < p_quantity THEN
        ROLLBACK;
    ELSE
        -- Tính tổng tiền
        SET v_total_price = v_price * p_quantity;

        -- Thêm đơn hàng
        INSERT INTO orders (product_id, quantity, total_price)
        VALUES (p_product_id, p_quantity, v_total_price);

        -- Cập nhật tồn kho
        UPDATE products
        SET stock = stock - p_quantity
        WHERE product_id = p_product_id;

        COMMIT;
    END IF;

END$$

DELIMITER ;

-- 5. Gọi Stored Procedure (ví dụ)
-- Mua 2 sản phẩm có product_id = 1 (Laptop Dell)
CALL place_order(1, 2);

-- 6. Kiểm tra kết quả
SELECT * FROM products;
SELECT * FROM orders;
