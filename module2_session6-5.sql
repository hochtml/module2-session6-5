CREATE TABLE categories (
	category_id INT AUTO_INCREMENT PRIMARY KEY,
    category_name VARCHAR(50) NOT NULL	
);
CREATE TABLE products (
	product_id INT AUTO_INCREMENT PRIMARY KEY,
    product_name VARCHAR(50) NOT NULL,  
	price DOUBLE NOT NULL,
    category_id INT,
    FOREIGN KEY (category_id) REFERENCES categories(category_id)
);
CREATE TABLE customers (
    customer_id INT AUTO_INCREMENT PRIMARY KEY,
    customer_name VARCHAR(50) NOT NULL, 
    customer_email VARCHAR(50) NOT NULL           
);
CREATE TABLE orders (
    order_id INT AUTO_INCREMENT PRIMARY KEY,
    customer_id INT, 
    FOREIGN KEY (customer_id) REFERENCES customers(customer_id),
    order_date DATE NOT NULL           
);
CREATE TABLE order_details (
    order_id INT, 
    product_id INT,          
    quantity INT NOT NULL,              
	price DOUBLE NOT NULL,  
    PRIMARY KEY (order_id, product_id),                         
    FOREIGN KEY (order_id) REFERENCES orders(order_id),
	FOREIGN KEY (product_id) REFERENCES products(product_id)
);
-- Liệt kê sản phẩm cùng với tên danh mục tương ứng.
SELECT 
    p.product_id,
    p.product_name AS 'Sản phẩm',
    c.category_name AS 'Danh mục'
FROM 
    products p
INNER JOIN 
    categories c ON p.category_id = c.category_id
ORDER BY 
    c.category_name, p.product_name;

-- Đếm số đơn hàng của từng khách hàng.
SELECT 
    cu.customer_id,
    cu.customer_name AS 'Khách hàng',
    COUNT(o.order_id) AS 'Số đơn hàng'
FROM 
    customers cu
LEFT JOIN 
    orders o ON cu.customer_id = o.customer_id
GROUP BY 
    cu.customer_id, cu.customer_name
ORDER BY 
    COUNT(o.order_id) DESC;

-- Xác định 5 khách hàng có tổng doanh thu chi tiêu cao nhất.
SELECT 
    cu.customer_id,
    cu.customer_name AS 'Khách hàng',
    SUM(od.quantity * od.price) AS 'Tổng chi tiêu'
FROM 
    customers cu
INNER JOIN orders o ON cu.customer_id = o.customer_id
INNER JOIN order_details od ON o.order_id = od.order_id
GROUP BY 
    cu.customer_id, cu.customer_name
ORDER BY 
    SUM(od.quantity * od.price) DESC
LIMIT 5;

-- Tìm các sản phẩm chưa từng xuất hiện trong bất kỳ đơn hàng nào.
SELECT 
    p.product_id,
    p.product_name AS 'Sản phẩm chưa bán'
FROM 
    products p
LEFT JOIN 
    order_details od ON p.product_id = od.product_id
WHERE 
    od.order_id IS NULL;
    
-- Tìm những khách hàng đã mua sản phẩm thuộc danh mục có số lượng sản phẩm lớn nhất.
SELECT DISTINCT
    cu.customer_id,
    cu.customer_name AS 'Khách hàng'
FROM 
    customers cu
INNER JOIN orders o ON cu.customer_id = o.customer_id
INNER JOIN order_details od ON o.order_id = od.order_id
INNER JOIN products p ON od.product_id = p.product_id
WHERE 
    p.category_id = (
        SELECT category_id
        FROM products
        GROUP BY category_id
        ORDER BY COUNT(product_id) DESC
        LIMIT 1
    );
