USE supply_chain_db;

CREATE TABLE customers (
    customer_id INT PRIMARY KEY,
    customer_fname VARCHAR(100),
    customer_lname VARCHAR(100),
    customer_segment VARCHAR(50),
    customer_city VARCHAR(100),
    customer_state VARCHAR(100),
    customer_country VARCHAR(100),
    customer_street VARCHAR(255),
    customer_zipcode VARCHAR(20)
);

CREATE TABLE products (
    product_card_id INT PRIMARY KEY,
    product_name VARCHAR(255),
    product_price DECIMAL(10,2),
    product_status INT,
    category_id INT,
    category_name VARCHAR(100),
    department_id INT,
    department_name VARCHAR(100)
);

CREATE TABLE orders (
    order_id INT PRIMARY KEY,
    customer_id INT,
    order_date DATETIME,
    order_status VARCHAR(50),
    shipping_date DATETIME,
    shipping_mode VARCHAR(50),
    days_for_shipping_real INT,
    days_for_shipment_scheduled INT,
    delivery_status VARCHAR(50),
    late_delivery_risk INT,
    order_city VARCHAR(100),
    order_state VARCHAR(100),
    order_country VARCHAR(100),
    order_region VARCHAR(100),
    market VARCHAR(100),
    latitude DECIMAL(10,6),
    longitude DECIMAL(10,6),
    FOREIGN KEY (customer_id) REFERENCES customers(customer_id)
);

CREATE TABLE order_items (
    order_item_id INT PRIMARY KEY,
    order_id INT,
    product_card_id INT,
    order_item_quantity INT,
    order_item_product_price DECIMAL(10,2),
    order_item_discount DECIMAL(10,2),
    order_item_discount_rate DECIMAL(5,2),
    order_item_profit_ratio DECIMAL(10,4),
    sales DECIMAL(10,2),
    order_item_total DECIMAL(10,2),
    order_profit_per_order DECIMAL(10,2),
    benefit_per_order DECIMAL(10,2),
    sales_per_customer DECIMAL(10,2),
    FOREIGN KEY (order_id) REFERENCES orders(order_id),
    FOREIGN KEY (product_card_id) REFERENCES products(product_card_id)
);