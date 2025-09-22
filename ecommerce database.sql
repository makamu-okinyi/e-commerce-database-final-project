
-- ecommerce_full.sql
-- Combined schema, sample data, stored procedures, and triggers for the E-commerce Store
-- Run this file in MySQL (InnoDB). Adjust user privileges and SQL_MODE as needed.

-- Drop DB if exists (uncomment to reset)
-- DROP DATABASE IF EXISTS ecommerce_store;
CREATE DATABASE IF NOT EXISTS ecommerce_store
CHARACTER SET = 'utf8mb4'
COLLATE = 'utf8mb4_unicode_ci';
USE ecommerce_store;

-- ========== SCHEMA (same as provided earlier) ==========
-- (For brevity in this file we re-create the full schema)
-- Users and profiles
CREATE TABLE IF NOT EXISTS users (
    user_id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
    email VARCHAR(255) NOT NULL,
    password_hash VARCHAR(255) NOT NULL,
    phone VARCHAR(30),
    created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    is_active BOOLEAN NOT NULL DEFAULT TRUE,
    PRIMARY KEY (user_id),
    UNIQUE KEY uq_users_email (email),
    UNIQUE KEY uq_users_phone (phone)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS user_profiles (
    user_id BIGINT UNSIGNED NOT NULL,
    first_name VARCHAR(100),
    last_name VARCHAR(100),
    date_of_birth DATE,
    gender ENUM('male','female','other') DEFAULT NULL,
    bio TEXT,
    avatar_url VARCHAR(512),
    PRIMARY KEY (user_id),
    CONSTRAINT fk_user_profiles_user FOREIGN KEY (user_id)
      REFERENCES users(user_id) ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Addresses
CREATE TABLE IF NOT EXISTS addresses (
    address_id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
    user_id BIGINT UNSIGNED NOT NULL,
    label VARCHAR(50) DEFAULT 'home',
    street VARCHAR(255) NOT NULL,
    city VARCHAR(100) NOT NULL,
    state VARCHAR(100),
    postal_code VARCHAR(30),
    country VARCHAR(100) NOT NULL,
    phone VARCHAR(30),
    is_default BOOLEAN NOT NULL DEFAULT FALSE,
    created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (address_id),
    INDEX idx_addresses_user (user_id),
    CONSTRAINT fk_addresses_user FOREIGN KEY (user_id)
      REFERENCES users(user_id) ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Categories
CREATE TABLE IF NOT EXISTS categories (
    category_id INT UNSIGNED NOT NULL AUTO_INCREMENT,
    parent_id INT UNSIGNED DEFAULT NULL,
    name VARCHAR(150) NOT NULL,
    slug VARCHAR(200) NOT NULL,
    description TEXT,
    is_active BOOLEAN NOT NULL DEFAULT TRUE,
    sort_order INT NOT NULL DEFAULT 0,
    PRIMARY KEY (category_id),
    UNIQUE KEY uq_categories_slug (slug),
    CONSTRAINT fk_categories_parent FOREIGN KEY (parent_id)
      REFERENCES categories(category_id) ON DELETE SET NULL ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Suppliers
CREATE TABLE IF NOT EXISTS suppliers (
    supplier_id INT UNSIGNED NOT NULL AUTO_INCREMENT,
    name VARCHAR(255) NOT NULL,
    contact_name VARCHAR(200),
    contact_email VARCHAR(255),
    contact_phone VARCHAR(50),
    address TEXT,
    is_active BOOLEAN NOT NULL DEFAULT TRUE,
    created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (supplier_id),
    UNIQUE KEY uq_suppliers_name (name)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Products
CREATE TABLE IF NOT EXISTS products (
    product_id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
    sku VARCHAR(100) NOT NULL,
    name VARCHAR(255) NOT NULL,
    description TEXT,
    price DECIMAL(12,2) NOT NULL DEFAULT 0.00,
    cost_price DECIMAL(12,2) DEFAULT NULL,
    weight_grams INT UNSIGNED DEFAULT NULL,
    length_mm INT UNSIGNED DEFAULT NULL,
    width_mm INT UNSIGNED DEFAULT NULL,
    height_mm INT UNSIGNED DEFAULT NULL,
    is_active BOOLEAN NOT NULL DEFAULT TRUE,
    created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    PRIMARY KEY (product_id),
    UNIQUE KEY uq_products_sku (sku)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS product_categories (
    product_id BIGINT UNSIGNED NOT NULL,
    category_id INT UNSIGNED NOT NULL,
    PRIMARY KEY (product_id, category_id),
    INDEX idx_pc_category (category_id),
    CONSTRAINT fk_pc_product FOREIGN KEY (product_id)
      REFERENCES products(product_id) ON DELETE CASCADE ON UPDATE CASCADE,
    CONSTRAINT fk_pc_category FOREIGN KEY (category_id)
      REFERENCES categories(category_id) ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS supplier_products (
    supplier_id INT UNSIGNED NOT NULL,
    product_id BIGINT UNSIGNED NOT NULL,
    supplier_sku VARCHAR(150),
    lead_time_days INT UNSIGNED DEFAULT 0,
    cost_price DECIMAL(12,2) DEFAULT NULL,
    PRIMARY KEY (supplier_id, product_id),
    INDEX idx_sp_product (product_id),
    CONSTRAINT fk_sp_supplier FOREIGN KEY (supplier_id)
      REFERENCES suppliers(supplier_id) ON DELETE CASCADE ON UPDATE CASCADE,
    CONSTRAINT fk_sp_product FOREIGN KEY (product_id)
      REFERENCES products(product_id) ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS product_images (
    image_id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
    product_id BIGINT UNSIGNED NOT NULL,
    url VARCHAR(1024) NOT NULL,
    alt_text VARCHAR(255),
    sort_order INT DEFAULT 0,
    is_primary BOOLEAN NOT NULL DEFAULT FALSE,
    created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (image_id),
    INDEX idx_product_images_product (product_id),
    CONSTRAINT fk_product_images_product FOREIGN KEY (product_id)
      REFERENCES products(product_id) ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Warehouses & inventories
CREATE TABLE IF NOT EXISTS warehouses (
    warehouse_id INT UNSIGNED NOT NULL AUTO_INCREMENT,
    name VARCHAR(200) NOT NULL,
    location VARCHAR(255),
    is_active BOOLEAN NOT NULL DEFAULT TRUE,
    PRIMARY KEY (warehouse_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS inventories (
    inventory_id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
    product_id BIGINT UNSIGNED NOT NULL,
    warehouse_id INT UNSIGNED NOT NULL,
    quantity INT NOT NULL DEFAULT 0,
    reorder_level INT NOT NULL DEFAULT 0,
    last_restocked DATETIME DEFAULT NULL,
    PRIMARY KEY (inventory_id),
    UNIQUE KEY uq_inventory_product_warehouse (product_id, warehouse_id),
    INDEX idx_inventory_product (product_id),
    CONSTRAINT fk_inventories_product FOREIGN KEY (product_id)
      REFERENCES products(product_id) ON DELETE CASCADE ON UPDATE CASCADE,
    CONSTRAINT fk_inventories_warehouse FOREIGN KEY (warehouse_id)
      REFERENCES warehouses(warehouse_id) ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Orders & items
CREATE TABLE IF NOT EXISTS orders (
    order_id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
    user_id BIGINT UNSIGNED,
    order_number VARCHAR(100) NOT NULL,
    status ENUM('pending','processing','paid','shipped','completed','cancelled','refunded') NOT NULL DEFAULT 'pending',
    shipping_address_id BIGINT UNSIGNED,
    billing_address_id BIGINT UNSIGNED,
    placed_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    total_amount DECIMAL(12,2) NOT NULL DEFAULT 0.00,
    currency CHAR(3) NOT NULL DEFAULT 'USD',
    notes TEXT,
    PRIMARY KEY (order_id),
    UNIQUE KEY uq_orders_order_number (order_number),
    INDEX idx_orders_user (user_id),
    CONSTRAINT fk_orders_user FOREIGN KEY (user_id)
      REFERENCES users(user_id) ON DELETE SET NULL ON UPDATE CASCADE,
    CONSTRAINT fk_orders_shipping_address FOREIGN KEY (shipping_address_id)
      REFERENCES addresses(address_id) ON DELETE SET NULL ON UPDATE CASCADE,
    CONSTRAINT fk_orders_billing_address FOREIGN KEY (billing_address_id)
      REFERENCES addresses(address_id) ON DELETE SET NULL ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS order_items (
    order_item_id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
    order_id BIGINT UNSIGNED NOT NULL,
    product_id BIGINT UNSIGNED,
    sku VARCHAR(100) NOT NULL,
    product_name VARCHAR(255),
    quantity INT NOT NULL DEFAULT 1,
    unit_price DECIMAL(12,2) NOT NULL DEFAULT 0.00,
    line_total DECIMAL(12,2) NOT NULL DEFAULT 0.00,
    warehouse_id INT UNSIGNED,
    PRIMARY KEY (order_item_id),
    INDEX idx_order_items_order (order_id),
    INDEX idx_order_items_product (product_id),
    CONSTRAINT fk_order_items_order FOREIGN KEY (order_id)
      REFERENCES orders(order_id) ON DELETE CASCADE ON UPDATE CASCADE,
    CONSTRAINT fk_order_items_product FOREIGN KEY (product_id)
      REFERENCES products(product_id) ON DELETE SET NULL ON UPDATE CASCADE,
    CONSTRAINT fk_order_items_warehouse FOREIGN KEY (warehouse_id)
      REFERENCES warehouses(warehouse_id) ON DELETE SET NULL ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Payments
CREATE TABLE IF NOT EXISTS payments (
    payment_id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
    order_id BIGINT UNSIGNED NOT NULL,
    payment_method ENUM('card','paypal','bank_transfer','wallet','cash_on_delivery') NOT NULL,
    amount DECIMAL(12,2) NOT NULL,
    currency CHAR(3) NOT NULL DEFAULT 'USD',
    status ENUM('initiated','completed','failed','refunded') NOT NULL DEFAULT 'initiated',
    transaction_reference VARCHAR(255),
    paid_at DATETIME DEFAULT NULL,
    created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (payment_id),
    INDEX idx_payments_order (order_id),
    CONSTRAINT fk_payments_order FOREIGN KEY (order_id)
      REFERENCES orders(order_id) ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4_COLLATE=utf8mb4_unicode_ci;

-- Coupons & redemptions
CREATE TABLE IF NOT EXISTS coupons (
    coupon_id INT UNSIGNED NOT NULL AUTO_INCREMENT,
    code VARCHAR(100) NOT NULL,
    description VARCHAR(255),
    type ENUM('percentage','fixed_amount','free_shipping') NOT NULL,
    value DECIMAL(10,2) NOT NULL,
    starts_at DATETIME DEFAULT NULL,
    expires_at DATETIME DEFAULT NULL,
    usage_limit INT UNSIGNED DEFAULT NULL,
    used_count INT UNSIGNED NOT NULL DEFAULT 0,
    is_active BOOLEAN NOT NULL DEFAULT TRUE,
    PRIMARY KEY (coupon_id),
    UNIQUE KEY uq_coupons_code (code)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4_COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS coupon_redemptions (
    redemption_id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
    coupon_id INT UNSIGNED NOT NULL,
    user_id BIGINT UNSIGNED,
    order_id BIGINT UNSIGNED,
    redeemed_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (redemption_id),
    INDEX idx_coupon_redemptions_coupon (coupon_id),
    CONSTRAINT fk_coupon_redemptions_coupon FOREIGN KEY (coupon_id)
      REFERENCES coupons(coupon_id) ON DELETE CASCADE ON UPDATE CASCADE,
    CONSTRAINT fk_coupon_redemptions_user FOREIGN KEY (user_id)
      REFERENCES users(user_id) ON DELETE SET NULL ON UPDATE CASCADE,
    CONSTRAINT fk_coupon_redemptions_order FOREIGN KEY (order_id)
      REFERENCES orders(order_id) ON DELETE SET NULL ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4_COLLATE=utf8mb4_unicode_ci;

-- Reviews
CREATE TABLE IF NOT EXISTS product_reviews (
    review_id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
    product_id BIGINT UNSIGNED NOT NULL,
    user_id BIGINT UNSIGNED NOT NULL,
    rating TINYINT UNSIGNED NOT NULL CHECK (rating >= 1 AND rating <= 5),
    title VARCHAR(255),
    body TEXT,
    is_verified_purchase BOOLEAN NOT NULL DEFAULT FALSE,
    created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (review_id),
    UNIQUE KEY uq_review_user_product (product_id, user_id),
    INDEX idx_reviews_product (product_id),
    CONSTRAINT fk_reviews_product FOREIGN KEY (product_id)
      REFERENCES products(product_id) ON DELETE CASCADE ON UPDATE CASCADE,
    CONSTRAINT fk_reviews_user FOREIGN KEY (user_id)
      REFERENCES users(user_id) ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4_COLLATE=utf8mb4_unicode_ci;

-- Carts
CREATE TABLE IF NOT EXISTS carts (
    cart_id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
    user_id BIGINT UNSIGNED NOT NULL,
    created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    PRIMARY KEY (cart_id),
    UNIQUE KEY uq_cart_user (user_id),
    CONSTRAINT fk_carts_user FOREIGN KEY (user_id)
      REFERENCES users(user_id) ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4_COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS cart_items (
    cart_item_id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
    cart_id BIGINT UNSIGNED NOT NULL,
    product_id BIGINT UNSIGNED NOT NULL,
    quantity INT UNSIGNED NOT NULL DEFAULT 1,
    added_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (cart_item_id),
    UNIQUE KEY uq_cart_item_cart_product (cart_id, product_id),
    INDEX idx_cart_items_cart (cart_id),
    CONSTRAINT fk_cart_items_cart FOREIGN KEY (cart_id)
      REFERENCES carts(cart_id) ON DELETE CASCADE ON UPDATE CASCADE,
    CONSTRAINT fk_cart_items_product FOREIGN KEY (product_id)
      REFERENCES products(product_id) ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4_COLLATE=utf8mb4_unicode_ci;

-- Roles & admins
CREATE TABLE IF NOT EXISTS roles (
    role_id INT UNSIGNED NOT NULL AUTO_INCREMENT,
    name VARCHAR(100) NOT NULL,
    description VARCHAR(255),
    PRIMARY KEY (role_id),
    UNIQUE KEY uq_roles_name (name)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4_COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS admin_users (
    admin_id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
    user_id BIGINT UNSIGNED NOT NULL,
    role_id INT UNSIGNED NOT NULL,
    is_superadmin BOOLEAN NOT NULL DEFAULT FALSE,
    created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (admin_id),
    UNIQUE KEY uq_admins_user (user_id),
    INDEX idx_admins_role (role_id),
    CONSTRAINT fk_admins_user FOREIGN KEY (user_id)
      REFERENCES users(user_id) ON DELETE CASCADE ON UPDATE CASCADE,
    CONSTRAINT fk_admins_role FOREIGN KEY (role_id)
      REFERENCES roles(role_id) ON DELETE RESTRICT ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4_COLLATE=utf8mb4_unicode_ci;

-- Audit logs
CREATE TABLE IF NOT EXISTS audit_logs (
    log_id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
    user_id BIGINT UNSIGNED NULL,
    action VARCHAR(255) NOT NULL,
    details JSON NULL,
    ip_address VARCHAR(45),
    created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (log_id),
    INDEX idx_audit_user (user_id),
    CONSTRAINT fk_audit_user FOREIGN KEY (user_id)
      REFERENCES users(user_id) ON DELETE SET NULL ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4_COLLATE=utf8mb4_unicode_ci;

-- Trigger to increment coupon used_count on redemption
DELIMITER $$
CREATE TRIGGER IF NOT EXISTS trg_coupon_redemption_after_insert
AFTER INSERT ON coupon_redemptions
FOR EACH ROW
BEGIN
    UPDATE coupons
    SET used_count = used_count + 1
    WHERE coupon_id = NEW.coupon_id;
END$$
DELIMITER ;

-- ========== SAMPLE DATA ==========
-- Users
INSERT INTO users (email, password_hash, phone) VALUES
('alice@example.com', 'hash_alice', '+254700000001'),
('bob@example.com', 'hash_bob', '+254700000002'),
('carol@example.com', 'hash_carol', '+254700000003');

-- Profiles
INSERT INTO user_profiles (user_id, first_name, last_name) VALUES
(1, 'Alice','Mwangi'),
(2, 'Bob','Kamau'),
(3, 'Carol','Otieno');

-- Addresses
INSERT INTO addresses (user_id, label, street, city, country, phone, is_default) VALUES
(1,'home','12 River Rd','Nairobi','Kenya','+254700000001', TRUE),
(2,'home','45 Hill St','Mombasa','Kenya','+254700000002', TRUE),
(3,'home','78 Park Ave','Nakuru','Kenya','+254700000003', TRUE);

-- Categories
INSERT INTO categories (parent_id, name, slug, description) VALUES
(NULL,'Electronics','electronics','Electronic devices & accessories'),
(NULL,'Books','books','Printed and electronic books'),
(NULL,'Clothing','clothing','Men & Women apparel');

-- Suppliers
INSERT INTO suppliers (name, contact_name, contact_email) VALUES
('Acme Electronics','John Supplier','john@acme.example'),
('BookWorld','Sally Books','sally@bookworld.example');

-- Products
INSERT INTO products (sku, name, description, price, cost_price) VALUES
('SKU-1001','Wireless Mouse','Ergonomic wireless mouse',25.00,10.00),
('SKU-2001','Learning Python Book','Comprehensive Python guide',45.00,20.00),
('SKU-3001','T-Shirt','100% cotton t-shirt',15.00,5.00);

-- Product Categories
INSERT INTO product_categories (product_id, category_id) VALUES
(1,1),(2,2),(3,3);

-- Supplier Products
INSERT INTO supplier_products (supplier_id, product_id, supplier_sku, lead_time_days, cost_price) VALUES
(1,1,'ACME-MOUSE-1',7,9.50),
(2,2,'BW-PY-1',3,18.00),
(1,3,'ACME-TSHIRT-1',10,4.00);

-- Product Images
INSERT INTO product_images (product_id, url, alt_text, is_primary) VALUES
(1,'/images/mouse.jpg','Wireless mouse',TRUE),
(2,'/images/python_book.jpg','Learning Python',TRUE),
(3,'/images/tshirt.jpg','Cotton t-shirt',TRUE);

-- Warehouses & Inventory
INSERT INTO warehouses (name, location) VALUES
('Main Warehouse','Nairobi'),
('Secondary Warehouse','Mombasa');

INSERT INTO inventories (product_id, warehouse_id, quantity, reorder_level, last_restocked) VALUES
(1,1,100,10,'2025-09-01 10:00:00'),
(1,2,30,5,'2025-08-20 09:00:00'),
(2,1,50,5,'2025-08-15 12:00:00'),
(3,1,200,20,'2025-09-05 08:00:00');

-- Roles & admin
INSERT INTO roles (name, description) VALUES
('admin','Full administrator'),
('manager','Inventory manager');

INSERT INTO admin_users (user_id, role_id, is_superadmin) VALUES
(1,1,TRUE);

-- Coupons
INSERT INTO coupons (code, description, type, value, starts_at, expires_at, usage_limit) VALUES
('WELCOME10','10% off for new users','percentage',10.00,'2025-01-01 00:00:00','2026-01-01 00:00:00',100),
('FREESHIP','Free shipping promo','free_shipping',0.00,'2025-06-01 00:00:00','2025-12-31 00:00:00',NULL);

-- Carts & items
INSERT INTO carts (user_id) VALUES (2);
INSERT INTO cart_items (cart_id, product_id, quantity) VALUES (1,1,2);

-- Orders & order_items (sample pending order)
INSERT INTO orders (user_id, order_number, status, shipping_address_id, billing_address_id, total_amount, currency) VALUES
(2,'ORD-0001','pending',2,2,50.00,'USD');

INSERT INTO order_items (order_id, product_id, sku, product_name, quantity, unit_price, line_total, warehouse_id) VALUES
(1,1,'SKU-1001','Wireless Mouse',2,25.00,50.00,1);

-- Payments (pending)
INSERT INTO payments (order_id, payment_method, amount, currency, status) VALUES
(1,'card',50.00,'USD','initiated');

-- Reviews
INSERT INTO product_reviews (product_id, user_id, rating, title, body, is_verified_purchase) VALUES
(1,2,5,'Great mouse','Works well and battery lasts long',TRUE);

-- Coupon redemption sample
INSERT INTO coupon_redemptions (coupon_id, user_id, order_id) VALUES
(1,2,1);

-- Audit log
INSERT INTO audit_logs (user_id, action, details, ip_address) VALUES
(2,'created_order', JSON_OBJECT('order_number','ORD-0001'), '196.168.0.1');

-- ========== STORED PROCEDURES & TRIGGERS ==========
DELIMITER $$
-- Simple procedure to calculate discount amount for a coupon code and order subtotal
CREATE PROCEDURE sp_calculate_coupon_discount (
    IN p_coupon_code VARCHAR(100),
    IN p_subtotal DECIMAL(12,2),
    OUT p_discount DECIMAL(12,2),
    OUT p_error_msg VARCHAR(255)
)
BEGIN
    DECLARE v_coupon_id INT DEFAULT NULL;
    DECLARE v_type ENUM('percentage','fixed_amount','free_shipping');
    DECLARE v_value DECIMAL(10,2);
    DECLARE v_starts DATETIME;
    DECLARE v_expires DATETIME;
    SET p_discount = 0.00;
    SET p_error_msg = NULL;

    SELECT coupon_id, type, value, starts_at, expires_at
    INTO v_coupon_id, v_type, v_value, v_starts, v_expires
    FROM coupons
    WHERE code = p_coupon_code
      AND is_active = TRUE
    LIMIT 1;

    IF v_coupon_id IS NULL THEN
        SET p_error_msg = 'Coupon not found or inactive';
        LEAVE proc_end;
    END IF;

    IF v_starts IS NOT NULL AND v_starts > NOW() THEN
        SET p_error_msg = 'Coupon not active yet';
        LEAVE proc_end;
    END IF;

    IF v_expires IS NOT NULL AND v_expires < NOW() THEN
        SET p_error_msg = 'Coupon expired';
        LEAVE proc_end;
    END IF;

    IF v_type = 'percentage' THEN
        SET p_discount = ROUND((p_subtotal * v_value) / 100, 2);
    ELSEIF v_type = 'fixed_amount' THEN
        SET p_discount = v_value;
    ELSE
        SET p_discount = 0.00; -- free_shipping handled at application level
    END IF;

    proc_end: BEGIN END;
END$$

-- Procedure to decrement inventory for an order (called after payment completed)
CREATE PROCEDURE sp_decrement_inventory_for_order (IN p_order_id BIGINT UNSIGNED)
BEGIN
    DECLARE done INT DEFAULT 0;
    DECLARE v_order_item_id BIGINT;
    DECLARE v_product_id BIGINT;
    DECLARE v_qty INT;
    DECLARE v_warehouse_id INT;
    DECLARE cur CURSOR FOR
        SELECT order_item_id, product_id, quantity, warehouse_id
        FROM order_items
        WHERE order_id = p_order_id;
    DECLARE CONTINUE HANDLER FOR NOT FOUND SET done = 1;

    OPEN cur;
    read_loop: LOOP
        FETCH cur INTO v_order_item_id, v_product_id, v_qty, v_warehouse_id;
        IF done = 1 THEN
            LEAVE read_loop;
        END IF;
        -- Decrement inventory in the specified warehouse if present; otherwise pick any warehouse
        IF v_warehouse_id IS NOT NULL THEN
            UPDATE inventories
            SET quantity = GREATEST(quantity - v_qty, 0)
            WHERE product_id = v_product_id AND warehouse_id = v_warehouse_id;
        ELSE
            -- pick warehouse with highest quantity for that product
            UPDATE inventories
            SET quantity = GREATEST(quantity - v_qty, 0)
            WHERE inventory_id IN (
                SELECT inventory_id FROM (
                    SELECT inventory_id FROM inventories
                    WHERE product_id = v_product_id
                    ORDER BY quantity DESC
                    LIMIT 1
                ) x
            );
        END IF;
    END LOOP;
    CLOSE cur;
END$$

DELIMITER ;

-- Trigger: after a payment is set to 'completed', mark order as 'paid' and decrement inventory
DELIMITER $$
CREATE TRIGGER trg_payments_after_update
AFTER UPDATE ON payments
FOR EACH ROW
BEGIN
    IF NEW.status = 'completed' AND OLD.status <> 'completed' THEN
        -- mark order as paid if total payments >= order total (simple approach: mark paid on any completed payment equal or greater than order total)
        UPDATE orders o
        SET o.status = 'paid'
        WHERE o.order_id = NEW.order_id
          AND (SELECT IFNULL(SUM(p.amount),0) FROM payments p WHERE p.order_id = o.order_id AND p.status = 'completed') >= o.total_amount;

        -- call stored procedure to decrement inventories for this order
        CALL sp_decrement_inventory_for_order(NEW.order_id);
    END IF;
END$$
DELIMITER ;

-- End of file
