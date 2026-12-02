CREATE DATABASE IF NOT EXISTS tailor_shop_db
  CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
USE tailor_shop_db;

CREATE TABLE IF NOT EXISTS users (
  user_id INT AUTO_INCREMENT PRIMARY KEY,
  full_name VARCHAR(100) NOT NULL,
  username VARCHAR(50) NOT NULL UNIQUE,
  email VARCHAR(100) UNIQUE,
  password_hash VARCHAR(255) NOT NULL,
  role ENUM('admin','employee') NOT NULL DEFAULT 'employee',
  phone VARCHAR(20),
  is_active BOOLEAN NOT NULL DEFAULT TRUE,
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE IF NOT EXISTS customers (
  customer_id INT AUTO_INCREMENT PRIMARY KEY,
  name VARCHAR(100) NOT NULL,
  phone VARCHAR(20) NOT NULL,
  email VARCHAR(100),
  address TEXT,
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  INDEX idx_customer_phone(phone)
);

CREATE TABLE IF NOT EXISTS measurements (
  measurement_id INT AUTO_INCREMENT PRIMARY KEY,
  customer_id INT NOT NULL,
  chest DECIMAL(6,2), waist DECIMAL(6,2), shoulder DECIMAL(6,2),
  sleeve DECIMAL(6,2), shirt_length DECIMAL(6,2), neck DECIMAL(6,2),
  trouser_length DECIMAL(6,2), hip DECIMAL(6,2), notes TEXT,
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  CONSTRAINT fk_measurement_customer FOREIGN KEY(customer_id)
    REFERENCES customers(customer_id) ON DELETE CASCADE,
  INDEX idx_measurement_customer(customer_id)
);

CREATE TABLE IF NOT EXISTS orders (
  order_id INT AUTO_INCREMENT PRIMARY KEY,
  customer_id INT NOT NULL,
  measurement_id INT NULL,
  order_date DATE NOT NULL,
  delivery_date DATE NULL,
  status ENUM('Pending','In Progress','Completed','Delivered','Cancelled') NOT NULL DEFAULT 'Pending',
  total_amount DECIMAL(10,2) NOT NULL DEFAULT 0.00,
  notes TEXT,
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  CONSTRAINT fk_order_customer FOREIGN KEY(customer_id) REFERENCES customers(customer_id),
  CONSTRAINT fk_order_measurement FOREIGN KEY(measurement_id)
    REFERENCES measurements(measurement_id) ON DELETE SET NULL,
  INDEX idx_order_customer(customer_id),
  INDEX idx_order_status(status),
  INDEX idx_order_date(order_date)
);

CREATE TABLE IF NOT EXISTS order_items (
  item_id INT AUTO_INCREMENT PRIMARY KEY,
  order_id INT NOT NULL,
  dress_type VARCHAR(100) NOT NULL,
  quantity INT NOT NULL,
  price_per_dress DECIMAL(10,2) NOT NULL,
  total_price DECIMAL(10,2) GENERATED ALWAYS AS (quantity * price_per_dress) STORED,
  CONSTRAINT fk_item_order FOREIGN KEY(order_id) REFERENCES orders(order_id) ON DELETE CASCADE
);

CREATE TABLE IF NOT EXISTS payments (
  payment_id INT AUTO_INCREMENT PRIMARY KEY,
  order_id INT NOT NULL,
  amount DECIMAL(10,2) NOT NULL,
  payment_method ENUM('Cash','Card','Bank Transfer','Online') NOT NULL DEFAULT 'Cash',
  payment_date TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  notes TEXT,
  CONSTRAINT fk_payment_order FOREIGN KEY(order_id) REFERENCES orders(order_id) ON DELETE CASCADE,
  INDEX idx_payment_order(order_id)
);

CREATE TABLE IF NOT EXISTS inventory (
  product_id INT AUTO_INCREMENT PRIMARY KEY,
  product_name VARCHAR(100) NOT NULL,
  category VARCHAR(100),
  sku VARCHAR(50) UNIQUE,
  quantity DECIMAL(10,2) NOT NULL DEFAULT 0,
  unit VARCHAR(30) NOT NULL DEFAULT 'Piece',
  purchase_price DECIMAL(10,2) NOT NULL DEFAULT 0,
  selling_price DECIMAL(10,2) NOT NULL DEFAULT 0,
  reorder_level DECIMAL(10,2) NOT NULL DEFAULT 5,
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE IF NOT EXISTS stock_movements (
  movement_id INT AUTO_INCREMENT PRIMARY KEY,
  product_id INT NOT NULL,
  movement_type ENUM('IN','OUT') NOT NULL,
  quantity DECIMAL(10,2) NOT NULL,
  reason VARCHAR(255),
  movement_date TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  CONSTRAINT fk_stock_product FOREIGN KEY(product_id) REFERENCES inventory(product_id)
);

CREATE TABLE IF NOT EXISTS invoices (
  invoice_id INT AUTO_INCREMENT PRIMARY KEY,
  order_id INT NOT NULL UNIQUE,
  invoice_number VARCHAR(50) NOT NULL UNIQUE,
  invoice_date TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  CONSTRAINT fk_invoice_order FOREIGN KEY(order_id) REFERENCES orders(order_id) ON DELETE CASCADE
);
