-- Insert sample data for the CDC demo

-- Insert sample customers
INSERT INTO customers (first_name, last_name, email, city, country) VALUES
('John', 'Doe', 'john.doe@email.com', 'New York', 'USA'),
('Jane', 'Smith', 'jane.smith@email.com', 'London', 'UK'),
('Carlos', 'Garcia', 'carlos.garcia@email.com', 'Madrid', 'Spain'),
('Marie', 'Dubois', 'marie.dubois@email.com', 'Paris', 'France'),
('Yuki', 'Tanaka', 'yuki.tanaka@email.com', 'Tokyo', 'Japan');

-- Insert sample inventory
INSERT INTO inventory (product_name, category, stock_quantity, unit_price) VALUES
('Laptop Pro 15', 'Electronics', 50, 1299.99),
('Wireless Mouse', 'Electronics', 200, 29.99),
('USB-C Cable', 'Accessories', 500, 12.99),
('Monitor 27"', 'Electronics', 75, 349.99),
('Keyboard Mechanical', 'Electronics', 120, 89.99),
('Webcam HD', 'Electronics', 85, 79.99),
('Desk Lamp LED', 'Furniture', 150, 45.99),
('Office Chair', 'Furniture', 30, 299.99);

-- Insert sample sales transactions
INSERT INTO sales_transactions (customer_id, product_name, quantity, unit_price, total_amount, status) VALUES
(1, 'Laptop Pro 15', 1, 1299.99, 1299.99, 'COMPLETED'),
(1, 'Wireless Mouse', 2, 29.99, 59.98, 'COMPLETED'),
(2, 'Monitor 27"', 1, 349.99, 349.99, 'COMPLETED'),
(3, 'Keyboard Mechanical', 1, 89.99, 89.99, 'COMPLETED'),
(4, 'Office Chair', 2, 299.99, 599.98, 'PENDING'),
(5, 'Webcam HD', 1, 79.99, 79.99, 'COMPLETED');

