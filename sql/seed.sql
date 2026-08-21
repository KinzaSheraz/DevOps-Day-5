USE day5_catalog;



INSERT INTO categories (name, description) VALUES
('Electronics', 'Consumer electronic devices'),
('Computers', 'Desktop and laptop computers'),
('Accessories', 'Computer and device accessories'),
('Networking', 'Networking equipment and components'),
('Storage', 'Storage devices and media'),
('Mobile', 'Mobile phones and related devices'),
('Audio', 'Audio equipment and accessories'),
('Gaming', 'Gaming hardware and peripherals'),
('Office', 'Office technology and equipment'),
('Monitors', 'Displays and monitor equipment');

-- ============================================================
-- Generate 20,000 products
-- ============================================================

INSERT INTO products
    (category_id, sku, name, description, price, stock)
SELECT
    ((n - 1) % 10) + 1 AS category_id,
    CONCAT('SKU-', LPAD(n, 6, '0')) AS sku,
    CONCAT('Product ', n) AS name,
    CONCAT('Day 5 demonstration product number ', n) AS description,
    ROUND(10 + (n % 1000) * 0.75, 2) AS price,
    (n * 7) % 500 AS stock
FROM (
    SELECT
        ones.n
        + tens.n * 10
        + hundreds.n * 100
        + thousands.n * 1000
        + tenthousands.n * 10000
        + 1 AS n
    FROM
        (SELECT 0 n UNION ALL SELECT 1 UNION ALL SELECT 2 UNION ALL
         SELECT 3 UNION ALL SELECT 4 UNION ALL SELECT 5 UNION ALL
         SELECT 6 UNION ALL SELECT 7 UNION ALL SELECT 8 UNION ALL
         SELECT 9) ones
    CROSS JOIN
        (SELECT 0 n UNION ALL SELECT 1 UNION ALL SELECT 2 UNION ALL
         SELECT 3 UNION ALL SELECT 4 UNION ALL SELECT 5 UNION ALL
         SELECT 6 UNION ALL SELECT 7 UNION ALL SELECT 8 UNION ALL
         SELECT 9) tens
    CROSS JOIN
        (SELECT 0 n UNION ALL SELECT 1 UNION ALL SELECT 2 UNION ALL
         SELECT 3 UNION ALL SELECT 4 UNION ALL SELECT 5 UNION ALL
         SELECT 6 UNION ALL SELECT 7 UNION ALL SELECT 8 UNION ALL
         SELECT 9) hundreds
    CROSS JOIN
        (SELECT 0 n UNION ALL SELECT 1 UNION ALL SELECT 2 UNION ALL
         SELECT 3 UNION ALL SELECT 4 UNION ALL SELECT 5 UNION ALL
         SELECT 6 UNION ALL SELECT 7 UNION ALL SELECT 8 UNION ALL
         SELECT 9) thousands
    CROSS JOIN
        (SELECT 0 n UNION ALL SELECT 1) tenthousands
) numbers
WHERE n <= 20000;