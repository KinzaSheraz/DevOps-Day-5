# Day 5 — Databases in Production: MySQL & Redis

## Overview

This project demonstrates production-oriented database practices using **MySQL** and **Redis**.

The application implements:

* Relational schema design and normalization
* MySQL CRUD operations
* Foreign-key relationships
* Indexed queries
* Query analysis with `EXPLAIN`
* Redis cache-aside caching
* Redis TTLs
* Redis Pub/Sub
* Redis persistence inspection
* MySQL backup with `mysqldump`
* Database restoration verification
* Application-level latency benchmarking

---

## Project Structure

```text
day5-databases/
├── app/
│   └── server.py
├── backups/
│   └── day5_catalog_20260821_142806.sql
├── scripts/
│   ├── backup.sh
│   ├── restore.sh
│   └── benchmark.sh
├── .venv/
└── README.md
```

---

# 1. Technology Stack

| Technology   | Purpose                       |
| ------------ | ----------------------------- |
| Python       | Application runtime           |
| Flask        | HTTP API                      |
| MySQL 8.4    | Primary relational database   |
| Redis        | Application cache and Pub/Sub |
| curl         | API testing                   |
| mysql client | Database administration       |
| mysqldump    | Database backup               |
| Bash         | Automation and benchmarking   |

---

# 2. Application

The Day 5 application runs on:

```text
http://127.0.0.1:8081
```

The application connects to MySQL for persistent data and Redis for caching.

## API Endpoints

### Get Products

```bash
curl -i http://127.0.0.1:8081/products
```

Example response:

```json
{
  "products": [
    {
      "category": "Monitors",
      "description": "Day 5 demonstration product number 910",
      "id": 1,
      "name": "Product 910",
      "price": "692.50",
      "sku": "SKU-000910",
      "stock": 370
    }
  ],
  "source": "mysql"
}
```

The product list endpoint uses MySQL as its persistent source.

---

## Get Product by ID

```bash
curl -i http://127.0.0.1:8081/products/1
```

Example cold-cache response:

```json
{
  "product": {
    "category": "Monitors",
    "description": "Day 5 demonstration product number 910",
    "id": 1,
    "name": "Product 910",
    "price": "692.50",
    "sku": "SKU-000910",
    "stock": 370
  },
  "source": "mysql"
}
```

After the product is cached:

```json
{
  "product": {
    "category": "Monitors",
    "description": "Day 5 demonstration product number 910",
    "id": 1,
    "name": "Product 910",
    "price": "692.50",
    "sku": "SKU-000910",
    "stock": 370
  },
  "source": "redis"
}
```

---

# 3. MySQL Database

Database:

```text
day5_catalog
```

Application user:

```text
day5_app
```

MySQL version:

```text
8.4.10
```

The database contains two main tables:

```text
categories
products
```

---

# 4. Database Schema

## Categories

The `categories` table stores product categories.

Important columns:

```text
id
name
description
created_at
```

Indexes:

```text
PRIMARY KEY (id)
UNIQUE KEY (name)
```

---

## Products

The `products` table stores product information.

Important columns:

```text
id
category_id
sku
name
description
price
stock
created_at
updated_at
```

Relationships:

```text
products.category_id
        |
        v
categories.id
```

The foreign-key index is:

```text
fk_products_category
```

The SKU column has a unique index:

```text
sku
```

The product ID is the primary key:

```text
PRIMARY
```

---

# 5. Database Size

The database contains:

```text
20,000 products
```

The seed data contains demonstration products such as:

```text
Product 910
Product 10910
Product 909
Product 10909
Product 908
Product 10908
```

Product 1:

```text
ID:       1
Name:     Product 910
SKU:      SKU-000910
Price:    692.50
Stock:    370
Category: Monitors
```

---

# 6. MySQL Indexes

The following indexes were verified using:

```bash
mysql -u day5_app -p day5_catalog -e "SHOW INDEX FROM products;"
```

Results:

```text
PRIMARY
sku
fk_products_category
```

The categories table contains:

```text
PRIMARY
name
```

The indexes allow MySQL to efficiently locate rows using:

* Product ID
* SKU
* Category ID
* Category name

---

# 7. EXPLAIN Query Analysis

## Query Using the Category Index

```sql
EXPLAIN
SELECT p.id, p.name, p.price, c.name AS category
FROM products p
JOIN categories c
  ON p.category_id = c.id
WHERE p.category_id = 1;
```

MySQL selected:

```text
fk_products_category
```

The execution plan showed:

```text
type: ref
key: fk_products_category
rows: 2000
```

This demonstrates that MySQL uses the category index instead of scanning the entire table.

---

## Query Using the Primary Key

```sql
EXPLAIN
SELECT id, name, price
FROM products
WHERE id = 100;
```

Execution plan:

```text
type: const
key: PRIMARY
rows: 1
```

The primary key allows MySQL to locate the product directly.

---

## Query Using the SKU Index

```sql
EXPLAIN
SELECT id, name, price
FROM products
WHERE sku = 'SKU-000910';
```

Execution plan:

```text
type: const
key: sku
rows: 1
```

The unique SKU index allows the database to locate the product efficiently.

---

# 8. Deliberately Slow Query

The following query searches by product name:

```sql
EXPLAIN
SELECT id, name, price
FROM products
WHERE name = 'Product 910';
```

The execution plan showed:

```text
type: ALL
key: NULL
rows: 19102
Extra: Using where
```

This means MySQL performs a full table scan because there is no index on `name`.

The database must examine a large portion of the `products` table to find the matching product.

This demonstrates why query performance depends heavily on appropriate indexing.

---

# 9. Query Results

The name query returned:

```text
id | name         | price
---+--------------+-------
1  | Product 910  | 692.50
```

The SKU query returned the same product:

```text
id | name         | price
---+--------------+-------
1  | Product 910  | 692.50
```

The category query returned products belonging to category `1`, including:

```text
19   Product 901
20   Product 10901
39   Product 911
40   Product 10911
59   Product 921
60   Product 10921
99   Product 941
100  Product 10941
```

---

# 10. Redis

Redis is used as the application's cache.

Redis availability was verified with:

```bash
redis-cli ping
```

Result:

```text
PONG
```

---

# 11. Cache-Aside Pattern

The product endpoint follows a cache-aside pattern.

The request flow is:

```text
Client
  |
  v
Flask API
  |
  v
Check Redis
  |
  +---- Cache HIT ----> Return cached product
  |
  +---- Cache MISS
           |
           v
        MySQL
           |
           v
      Store in Redis
           |
           v
      Return product
```

For product 1, the Redis key is:

```text
product:1
```

The first request after clearing Redis returned:

```json
"source": "mysql"
```

The next request returned:

```json
"source": "redis"
```

This confirms that the cache-aside implementation is working.

---

# 12. Redis Cache Verification

Redis was cleared:

```bash
redis-cli FLUSHDB
```

Verification:

```bash
redis-cli DBSIZE
```

Result:

```text
(integer) 0
```

The first product request:

```bash
time curl -s http://127.0.0.1:8081/products/1
```

Result:

```text
source: mysql

real    0m0.040s
```

The second request:

```bash
time curl -s http://127.0.0.1:8081/products/1
```

Result:

```text
source: redis

real    0m0.019s
```

This demonstrates the cache hit.

---

# 13. Cache Latency Comparison

A direct cold/warm test was performed.

## Cold Cache

```text
COLD CACHE:

real    0m0.040s
```

Approximately:

```text
40 ms
```

## Warm Cache

```text
WARM CACHE:

real    0m0.017s
```

Approximately:

```text
17 ms
```

Observed improvement:

```text
40 ms → 17 ms
```

The warm-cache request was approximately **57.5% faster** in this single-request measurement.

The exact latency varies because the measurement includes HTTP, Flask, Python, operating-system scheduling, Redis, and MySQL overhead.

---

# 14. Redis Cache Keys

After accessing the product endpoint:

```bash
redis-cli KEYS '*'
```

Example:

```text
1) "product:1"
```

The application also creates the product-list cache:

```text
products:limit:10
```

and product-specific keys such as:

```text
product:1
product:100
```

---

# 15. Redis TTL

Redis TTL functionality was tested with:

```bash
redis-cli SET day5:ttl:test "hello" EX 60
```

Result:

```text
OK
```

TTL was checked:

```bash
redis-cli TTL day5:ttl:test
```

Example result:

```text
(integer) 50
```

The value was retrieved:

```bash
redis-cli GET day5:ttl:test
```

Result:

```text
"hello"
```

Existence was verified:

```bash
redis-cli EXISTS day5:ttl:test
```

Result:

```text
(integer) 1
```

This demonstrates Redis automatic expiration using TTL.

---

# 16. Redis Persistence

Redis persistence configuration was inspected.

## RDB

```bash
redis-cli CONFIG GET save
```

Result:

```text
save
3600 1 300 100 60 10000
```

This means Redis is configured to create RDB snapshots based on configured change/time thresholds.

Persistence status was also checked:

```bash
redis-cli INFO persistence | grep -E 'rdb_|aof_'
```

Important results included:

```text
rdb_last_bgsave_status:ok
rdb_saves:3
aof_enabled:0
```

Therefore:

```text
RDB: enabled
AOF: disabled
```

---

# 17. RDB vs AOF

## RDB

RDB periodically creates snapshots of Redis data.

Advantages:

* Compact
* Fast to load
* Suitable for backups
* Lower ongoing overhead

Disadvantage:

* Data written after the last snapshot can be lost if Redis fails.

## AOF

AOF records write operations.

Advantages:

* Better durability
* Can reduce data loss between snapshots
* Logs Redis write operations

Disadvantages:

* Larger files
* More disk I/O
* Requires rewrite/maintenance

This project currently uses:

```text
RDB = enabled
AOF = disabled
```

---

# 18. Redis Pub/Sub

A Redis channel was created:

```text
day5:events
```

A subscriber was started:

```bash
redis-cli SUBSCRIBE day5:events
```

The subscriber received:

```text
"Product 1 cache invalidated"
```

A second Redis client published the event:

```bash
redis-cli PUBLISH day5:events "Product 1 cache invalidated"
```

Result:

```text
(integer) 1
```

The `1` indicates that one subscriber received the message.

Message flow:

```text
Publisher
    |
    v
Redis channel: day5:events
    |
    v
Subscriber
```

This demonstrates Redis Pub/Sub for event-driven communication.

---

# 19. Redis Cache Invalidation

The application provides a cache-clearing endpoint:

```bash
curl -i -X DELETE http://127.0.0.1:8081/cache/products
```

Response:

```json
{
  "message": "Product list cache cleared"
}
```

Before clearing:

```text
products:limit:10
product:1
product:100
```

After clearing the product-list cache:

```text
product:1
product:100
```

This demonstrates targeted cache invalidation.

---

# 20. Benchmarking

A Bash benchmark script was created:

```text
scripts/benchmark.sh
```

It performs 100 requests for:

```text
Product 1
Product 100
Product list
```

The script measures total elapsed time and average latency.

Example result:

```text
Target: http://127.0.0.1:8081
Iterations: 100

--- Warm-cache benchmark ---

Testing: Product 1
Total: 1579 ms
Average: 15.79 ms/request

Testing: Product 100
Total: 1633 ms
Average: 16.33 ms/request

Testing: Product list
Total: 1510 ms
Average: 15.10 ms/request
```

The benchmark confirms that the API can repeatedly serve requests through the Flask application while Redis handles cached data.

---

# 21. MySQL Backup

A backup script was created:

```text
scripts/backup.sh
```

The script creates timestamped backups under:

```text
~/day5-databases/backups/
```

The initial backup attempt using the application user failed because `mysqldump` requires privileges that were not available to `day5_app`:

```text
Access denied; you need (at least one of) the PROCESS privilege(s)
```

and:

```text
Access denied ... when using LOCK TABLES
```

Instead of giving unnecessary administrative privileges to the application user, a dedicated backup user was created.

---

# 22. Dedicated Backup User

A dedicated MySQL user was created:

```text
day5_backup
```

Required privileges were granted:

```sql
GRANT SELECT, SHOW VIEW, TRIGGER, LOCK TABLES
ON day5_catalog.*
TO 'day5_backup'@'localhost';

GRANT PROCESS
ON *.*
TO 'day5_backup'@'localhost';
```

The resulting grants were verified:

```text
GRANT PROCESS ON *.* TO day5_backup@localhost
GRANT SELECT, LOCK TABLES, SHOW VIEW, TRIGGER
ON day5_catalog.* TO day5_backup@localhost
```

This follows the principle of using a separate account for backup operations instead of giving the application account excessive privileges.

---

# 23. Successful Backup

A successful backup was created:

```text
backups/day5_catalog_20260821_142806.sql
```

File size:

```text
2.6M
```

The backup contains both database tables:

```text
CREATE TABLE `categories`
CREATE TABLE `products`
```

The dump contains four `INSERT INTO` statements:

```bash
grep -c "INSERT INTO" backups/day5_catalog_20260821_142806.sql
```

Result:

```text
4
```

The multiple-row INSERT statements contain the seeded database
