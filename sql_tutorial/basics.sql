-- Active: 1754303878390@@127.0.0.1@5433@salesdb@inventory_monitoring


SELECT table_name
FROM information_schema.tables;

SELECT *
FROM students;

-- DML: Insertion, Updating, Upsert(MERGE), and Delete
/*
UPDATE TABLE_NAME
SET COLUMN_NAME = VALUE
WHERE CONDITION;
*/

UPDATE students SET status = 'graduated', created_at = '2024-06-01' WHERE id = 1;

/*
DELETE FROM TABLE_NAME
WHERE CONDITION;
*/

DELETE FROM students 
WHERE id = 7;


-- DQL: Data Query Language: SELECT 
SELECT 'Taofeek Oladipupo' AS Name, 'Software Engineer' AS Position;


SELECT 90 + 23 AS sum;

SELECT NOW() AS current_time;

SELECT CURRENT_DATE AS current_date_;

-- from statements tells where to get the data from
/*
SELECT column_name1, column_name2, ...
FROM table_name;
*/

SELECT id, full_name, status
FROM students;

-- *: means all columns
SELECT *
FROM students;

/*
Disadvantages
1. Reads more data than you need
Snowflake stores data by column (columnar), so it reads only the columns you ask for. SELECT * forces it to scan all of them, which means more I/O, slower queries, and higher warehouse cost.
In Postgres (row-based), you transfer more data over the network and use more memory, and you lose the chance of an index-only scan.
2. Breaks when the table changes
If someone adds, drops, or reorders a column, your query's output changes silently.
Code that depends on column position ($1, $2 in a COPY, or INSERT INTO a SELECT * FROM b) can load the wrong data into the wrong columns with no error.
3. Exposes sensitive data
It pulls in columns like password, email, or salary that you never meant to expose.
This matters for dashboards, APIs, and text-to-SQL chatbots.
4. Causes naming problems in joins and views
Joining two tables that both have id returns duplicate column names, which breaks views, CTAS statements, and pandas or Snowpark DataFrames.
5. Hard to read and review
Readers can't tell which columns the query depends on.
It makes debugging and lineage tracking harder. dbt can't tell which columns a model really uses.
6. Wastes the query cache and optimizer help
Wider result sets use more memory, and dropping unused columns early helps the optimizer.
*/


SELECT *
FROM students
limit 5;

SELECT *
FROM students;

-- ORDER OF EXECUTION: FROM -> WHERE -> GROUP BY -> HAVING -> SELECT -> DISTINCT -> ORDER BY -> LIMIT

-- LIMIT, DISTINCT, and ORDER BY, COUNT, Expression, Aliases or Column Aliases, Filtering, GROUP BY and HAVING

SELECT *
FROM students
LIMIT 5;

SELECT DISTINCT (gender)
FROM students;

SELECT COUNT (*)
FROM students;

-- COUNT(*) / COUNT(column_name) / COUNT(DISTINCT column_name)
-- gender: male, female, non-binary, prefer not to say, male, null, female -> 
   -- COUNT(*) = 7
   -- COUNT(gender) = 5
   -- COUNT(DISTINCT gender) = 4;

SELECT COUNT(DISTINCT email)
FROM students;

SELECT *
FROM students
ORDER BY grade_level DESC;

SELECT *
FROM students
ORDER BY guardian_name ASC, grade_level DESC;  -- A-Z (ASC), Z-A (DESC)

SELECT guardian_name parent_name,
       full_name student_name, 
       grade_level class
FROM students;

SELECT table_name
FROM information_schema.tables;

SELECT *,
      quantity * unit_price AS revenue
FROM order_items;


-- Comparison Operators: =, !=, <>, >, <, >=, <=
SELECT *
FROM order_items
WHERE quantity != 10;

-- Range Operators: BETWEEN, NOT BETWEEN
SELECT *
FROM order_items
WHERE quantity NOT BETWEEN 5 AND 10;

SELECT *
FROM orders
WHERE order_date BETWEEN '2022-10-01' AND '2023-12-31';

SELECT *
FROM orders
WHERE notes IS NOT NULL;

SELECT *
FROM customers
WHERE email IS NULL;


SELECT *
FROM customers
WHERE contact_name = 'John Smith' OR contact_name = 'Maria Garcia' OR contact_name = 'Willy Wonka';

SELECT *
FROM customers
WHERE contact_name IN ('John Smith', 'Maria Garcia', 'Willy Wonka');   

SELECT *
FROM customers
WHERE contact_name NOT IN ('John Smith', 'Maria Garcia', 'Willy Wonka');


SELECT *
FROM customers
WHERE contact_name = 'John Smith' AND country = 'USA';

SELECT *
FROM customers
WHERE contact_name LIKE '__________'; -- %: any number of characters, _: single character

SELECT *
FROM products
WHERE product_name LIKE 'A%';

-- Find all row that starts with C, and has Store somewhere in the middle and ends with TB
SELECT *
FROM products
WHERE product_name LIKE 'C%Store%TB';

-- GROUP BY and HAVING

SELECT *
FROM customers;

SELECT country, COUNT(*) AS total_customers
FROM customers
GROUP BY country
ORDER BY total_customers DESC;

SELECT payment_method, COUNT(*) AS total_sales
FROM Orders
GROUP BY payment_method
HAVING COUNT(*) > 4
ORDER BY total_sales DESC;

SELECT *
FROM order_items


SELECT product_id, SUM(quantity * unit_price) AS total_revenue
FROM order_items
GROUP BY product_id
ORDER BY total_revenue DESC
LIMIT 3;

/*
SELECT *
FROM Table1 
[Type] JOIN Table2
    ON Table1.column_name = Table2.column_name;
*/

SELECT *
FROM order_items;

SELECT *
FROM products;

SELECT *
FROM order_items
JOIN products
ON order_items.product_id = products.product_id;

SELECT p.product_name, oi.quantity, oi.unit_price, (oi.quantity * oi.unit_price) AS total_amount
FROM order_items as oi
JOIN products as p
ON oi.product_id = p.product_id;


SELECT p.product_id, p.product_name, SUM(oi.quantity * oi.unit_price) AS total_revenue
FROM order_items as oi
INNER JOIN products as p
ON oi.product_id = p.product_id
GROUP BY p.product_id, p.product_name
ORDER BY total_revenue DESC;

SELECT p.product_name, 
       oi.quantity,
       oi.unit_price
FROM order_items as oi
JOIN products as p
  on p.product_id = oi.product_id;

SELECT p.product_name, p.product_id,
       SUM(oi.quantity * oi.unit_price) AS total_revenue
FROM order_items as oi
JOIN products as p
  on p.product_id = oi.product_id
GROUP BY p.product_name, p.product_id
ORDER BY total_revenue DESC
LIMIT 3;

-- Order of Execution: FROM -> JOIN / WHERE -> GROUP BY -> HAVING -> SELECT -> DISTINCT -> ORDER BY -> LIMIT
SELECT pc.category_name, 
       SUM(oi.quantity * oi.unit_price) AS total_revenue
FROM orders as o
JOIN order_items as oi
  ON o.order_id = oi.order_id
JOIN products as p
  ON oi.product_id = p.product_id
JOIN product_categories as pc
  ON p.category_id = pc.category_id
WHERE o.status = 'Completed'
GROUP BY pc.category_name
ORDER BY total_revenue DESC;


SELECT *
FROM customers as c
LEFT JOIN orders as o
  ON c.customer_id = o.customer_id
WHERE o.customer_id IS NULL;

SELECT *
FROM customers as c
RIGHT JOIN orders as o
  ON c.customer_id = o.customer_id;

SELECT *
FROM customers as c
FULL OUTER JOIN orders as o
  ON c.customer_id = o.customer_id;



SELECT *
FROM orders;

SELECT *,
      CASE
        WHEN discount_percent > 0 THEN 'Yes'
        ELSE 'No'
      END as has_discount
FROM orders;

SELECT MAX(quantity) AS max_quantity, MIN(quantity) AS min_quantity, AVG(quantity) AS avg_quantity,
      MAX(unit_price) AS max_unit_price, MIN(unit_price) AS min_unit_price, AVG(unit_price) AS avg_unit_price
FROM order_items;

/*
Write a SQL query that returns every column from the order_items table, plus a new column called value_category. 
Each row gets one category based on quantity and unit_price:

High Value: quantity > 50 and unit_price > 350
Medium Value: quantity <= 30 and unit_price > 350
Low Value: quantity <= 10 and unit_price <= 350
*/


SELECT *,
      CASE
        WHEN quantity > 50 AND unit_price > 350 THEN 'High Value'
        WHEN quantity <= 30 AND unit_price > 350 THEN 'Medium Value'
        WHEN quantity <= 10 AND unit_price <= 350 THEN 'Low Value'
        ELSE 'Other'
      END AS value_category
FROM order_items;

-- NO other
SELECT *,
      CASE
        WHEN quantity > 50 AND unit_price > 350 THEN 'High Value'
        WHEN quantity <= 30 AND unit_price > 350 THEN 'Medium Value'
        ELSE 'Low Value'
      END AS value_category
FROM order_items;

-- ONly on quantity: 1-10, 11-30, 31-50 high value

SELECT 
    ROUND(CAST(
    SUM(CASE 
        WHEN status = 'Completed' THEN 1
        else 0
    END) AS DECIMAL(10, 2)) / COUNT(*), 2) AS percentage_completed_orders,
    ROUND(CAST(
    SUM(CASE 
        WHEN status = 'Cancelled' THEN 1
        else 0
    END) AS DECIMAL(10, 2)) / COUNT(*), 2) AS percentage_cancelled_orders,
    ROUND(CAST(
    SUM(CASE 
        WHEN status = 'Pending' THEN 1
        else 0
    END) AS DECIMAL(10, 2)) / COUNT(*), 2) AS percentage_pending_orders
FROM orders;

SELECT COUNT(*)
FROM orders;

-- FUNCIONS

/*
STRING FUNCTIONS: CONCAT, LENGTH, LOWER, UPPER, TRIM, REPLACE, SUBSTRING, SUBSTR, LEFT, RIGHT, POSITION, CHARINDEX, INSTR, LPAD, RPAD
NUMERIC FUNCTIONS: ABS, CEIL, FLOOR, ROUND, MOD, POWER, SQRT
DATE FUNCTIONS: CURRENT_DATE, CURRENT_TIME, CURRENT_TIMESTAMP, DATEADD, DATEDIFF, EXTRACT, NOW, TO_DATE, TO_CHAR, INTERVAL, TIMESTAMPADD, TIMESTAMPDIFF
MISCELLANEOUS FUNCTIONS: COALESCE, NULLIF, CASE, CAST, CONVERT, IFNULL, ISNULL, NVL, DECODE
*/


-- Date Functions

SELECT CURRENT_DATE AS current_date;


/*
CURRENT_DATE	date	Today's date
CURRENT_TIME	time with time zone	Current time
NOW() / CURRENT_TIMESTAMP	timestamptz	Start time of the current transaction, so it is the same for every call in that transaction
CLOCK_TIMESTAMP()	timestamptz	The actual current time, changes during the statement
LOCALTIMESTAMP	timestamp	Current time without a time zone
*/

SELECT
    CURRENT_DATE            AS today,
    NOW()                   AS now_with_tz,
    CLOCK_TIMESTAMP()       AS exact_now,
    CURRENT_TIMESTAMP       AS current_transaction_time,
    LOCALTIMESTAMP          AS local_now;

/*
Extracting parts of a date

EXTRACT(field FROM source) returns one part of a date. In PostgreSQL 14 and later it returns numeric. 
Older versions return double precision. date_part('field', source) works the same way.
*/
SELECT
    order_id,
    order_date,
    EXTRACT(YEAR    FROM order_date) AS yr,
    EXTRACT(MONTH   FROM order_date) AS mo,
    EXTRACT(DAY     FROM order_date) AS dy,
    EXTRACT(QUARTER FROM order_date) AS qtr,
    EXTRACT(ISODOW  FROM order_date) AS weekday_num,      -- 1 = Mon
    EXTRACT(WEEK    FROM order_date) AS iso_week,
   -- EXTRACT(MINUTE  FROM order_date) AS minute,
    EXTRACT(DOW     FROM order_date) AS weekday_num_zero, -- 0 = Sun
    EXTRACT(EPOCH   FROM order_date) AS epoch_time        -- seconds since 1970-01-01 UTC
FROM orders;

SELECT *
FROM orders;


/*
date_trunc(unit, timestamp) rounds a timestamp down to the start of a unit. It is the usual way to group by month, 
week, or day.

Units: microseconds, milliseconds, second, minute, hour, day, week, month, quarter, year, decade, century, millennium.
*/

SELECT 
    order_date,
    date_trunc('microseconds', order_date) AS microsecond_start,
    date_trunc('milliseconds', order_date) AS millisecond_start,
    date_trunc('second', order_date) AS second_start,
    date_trunc('minute', order_date) AS minute_start,
    date_trunc('hour', order_date) AS hour_start,
    date_trunc('day', order_date) AS day_start,
    date_trunc('week', order_date) AS week_start,
    date_trunc('month', order_date) AS month_start,
    date_trunc('quarter', order_date) AS quarter_start,
    date_trunc('year', order_date) AS year_start
FROM orders;

-- CAST('2025-06-12' AS DATE)
SELECT date_trunc('month', '2023-06-15'::date) AS month_start,
       date_trunc('quarter', '2023-06-15'::date) AS quarter_start,
       date_trunc('year', '2023-06-15'::date) AS year_start;

-- Monthly revenue
SELECT date_trunc('month', o.order_date) AS month_start,
       SUM(oi.quantity * oi.unit_price) AS monthly_revenue
FROM orders as o
JOIN order_items as oi
   USING(order_id)
GROUP BY 1
ORDER BY 1;

SELECT *
FROM order_items;

-- Date Arithmetic: DATEADD, DATEDIFF, TIMESTAMPADD, TIMESTAMPDIFF, INTERVAL, AGE
SELECT 
    current_date AS today,
    current_date + INTERVAL '7 DAYS' as in_one_Week_time,
    CURRENT_DATE + INTERVAL '1 MONTH' as in_one_month_time,
    CURRENT_DATE + INTERVAL '1 YEAR' as in_one_year_time,
    NOW() + INTERVAL '1 HOUR 30 MINUTES' as in_one_hour_30_minute_time;

SELECT MIN(order_date) AS earliest_order_date,
       MAX(order_date) AS latest_order_date
       --DATEDIFF(DAY, MIN(order_date), MAX(order_date)) AS days_between_earliest_and_latest
FROM orders;

-- Find all orders in the last 30 days
SELECT *
FROM orders
WHERE order_date >= '2022-11-15'::DATE  - INTERVAL '30 DAYS';

SELECT '2022-11-15'::DATE  + INTERVAL '3 YEARS';

SELECT
    DATE '2026-12-31' - DATE '2026-12-01'                     AS days_diff,        -- 30 (integer)
    TIMESTAMP '2026-12-07 17:00' - TIMESTAMP '2026-12-07 09:30' AS time_diff;      -- 07:30:00 (interval)

-- DATEDIFF(part, min_date(actual_date), date(recent_date)): No DATEDIFF in Postgres, but you can use subtraction to get the difference between two dates or timestamps. 
-- The result will be an interval, which you can then extract parts from if needed.

SELECT 
    order_date, 
    order_date + interval '7 days' AS one_Week_later,
    CURRENT_DATE - order_date::date AS days_since_order
FROM orders;



-- DATEADD


SELECT 12 * INTERVAL '1 day' AS twelve_days_interval;\

SELECT EXTRACT(DAY FROM (NOW() - order_date)) AS whole_days
FROM orders;

/*
Formatting: TO_CHAR

TO_CHAR(value, format) converts a date to text. Common patterns:
*/

SELECT 
  order_date,
  TO_CHAR(order_date, 'DD Mon YYYY') AS formatted_date  -- 08 Dec 2026
FROM orders;

SELECT
    order_date,
    TO_CHAR(order_date, 'YYYY-MM-DD')           AS iso_date,
    TO_CHAR(order_date, 'DD Mon YYYY')          AS readable,
    TO_CHAR(order_date, 'Day, Month DD, YYYY')  AS long_form,
    TO_CHAR(order_date, 'HH12:MI AM')           AS time_12h,
    TO_CHAR(order_date, 'YYYY-"Q"Q')            AS year_quarter
FROM orders;

SELECT
    MAKE_DATE(2026, 12, 7)                       AS d,
    MAKE_TIMESTAMP(2026, 12, 7, 15, 43, 0)       AS ts,
    MAKE_INTERVAL(days => 7, hours => 2)         AS iv;
  
-- Timezone
SELECT 
    order_date,
    order_date AT TIME ZONE 'UTC' AS utc_time,
    order_date at time zone 'Africa/Lagos' AS lagos_time,
    order_date at time zone 'America/New_York' AS new_york_time
FROM orders;

SELECT *
FROM generate_series('2022-01-01'::DATE,  '2022-12-31'::DATE, INTERVAL '1 DAY') AS number_series;

SELECT *
FROM generate_series('2022-01-01'::DATE,  '2022-12-31'::DATE, INTERVAL '1 DAY') AS date_series
JOIN orders as o
   on date_series = o.order_date::DATE
ORDER BY date_series;

-- STRING FUNCTIONS

CREATE TABLE new_customers (
    id          SERIAL PRIMARY KEY,
    first_name  VARCHAR(50),
    last_name   VARCHAR(50),
    email       VARCHAR(100),
    phone       VARCHAR(20),
    city        VARCHAR(50)
);

INSERT INTO new_customers (first_name, last_name, email, phone, city) VALUES
('  ada ',     'OKAFOR',   'ADA.okafor@example.com', '0803-123-4567', 'Lagos'),
('chinedu',    'eze',      'chinedu@example.com',    '0901 987 6543', 'Abuja'),
('mary-jane',  'o''neil',  'mj@example.com',         NULL,            'Port Harcourt'),
('tunde',      NULL,       'tunde@example.com',      '0700-555-0000', 'Ibadan');

SELECT * FROM new_customers;

-- LENGTH
SELECT
    first_name, 
    LENGTH(first_name) as chars,
    CHAR_LENGTH(first_name) as char_alias,
    OCTET_LENGTH(first_name) as bytes
FROM new_customers;

SELECT LENGTH(NULL);

-- Changing case: UPPER, LOWER, INITCAP, mary-jane: Mary-Jane
SELECT
    UPPER(last_name)       AS upper_name,    -- 'OKAFOR'
    LOWER(email)           AS lower_email,   -- 'ada.okafor@example.com'
    INITCAP(first_name)    AS title_name     -- 'Mary-Jane'
FROM new_customers;

-- INITCAP capitalizes each word, and it treats hyphens and spaces as word boundaries. 
  -- For o'neil it returns O'Neil.


-- FUNCTION_NAME(column/value)

-- TRIMMING: TRIM, LTRIM, RTRIM

select  
    '[' || TRIM(first_name) || ']' as both_side,
    '[' || LTRIM(first_name) || ']' as left_only,
    '[' || RTRIM(first_name) || ']' right_only,
    TRIM(BOTH 'x' from 'xxhixx') AS CUSTOM_CHARS
from new_customers;

-- || : Concate  fisrt_name || ' ' || last_name

SELECT 
   TRIM(first_name) || ' ' || TRIM(last_name)
from new_customers;

SELECT 
   CONCAT(INITCAP(TRIM(first_name)), ' ', INITCAP(TRIM(last_name))) as full_name,
   CONCAT_WS(' ', INITCAP(TRIM(first_name)), INITCAP(TRIM(last_name))) as full_name_ws
FROM new_customers;


SELECT
    first_name || ' ' || last_name              AS full_name,   -- NULL if last_name is NULL
    CONCAT(first_name, ' ', last_name)          AS full_name2,  -- NULLs are treated as ''
    CONCAT_WS(', ', city, 'Nigeria')            AS location     -- 'Lagos, Nigeria'
FROM customers;

-- Extracting Parts of a string: LEFT, RIGHT, SUBSTRING, SUBSTR
SELECT 
    city,
    LEFT(city, 3) as first_3,
    RIGHT(city, 3) as last_3,
    SUBSTRING(city, 2, 3) as middle_3,
    SUBSTR(city, 2, 3) as middle_3_substr,
    SUBSTRING(city FROM 2 FOR 3) AS middle_3_from
FROM new_customers;

-- Finding the position of a substring: POSITION, STRPOS

SELECT 
    city,
    POSITION('a' IN city) as pos_a,
    STRPOS(city, 'a') as strpos_a
FROM new_customers;

-- Replacing Text: REPLACE, TRANSLATE

SELECT 
    phone,
    REPLACE(REPLACE(phone, '-', ''), ' ', ''),
    TRANSLATE('12345', '143', 'ax') as translated
FROM new_customers;

-- Splitting and Joining: SPLIT_PART, STRING_TO_ARRAY, ARRAY_TO_STRING
SELECT 
    SPLIT_PART('2026-12-08', '-', 1) as year,
    SPLIT_PART('2026-12-08', '-', 2) as MONTH,
    SPLIT_PART('2026-12-08', '-', 3) as DAY;

SELECT 
   (STRING_TO_ARRAY('lagos,abuja,ibadan', ','))[1];

SELECT
    (STRING_TO_ARRAY('lagos,abuja,ibadan', ','))[2] AS second,  -- 'abuja'
    (STRING_TO_ARRAY('lagos,abuja,ibadan', ','))[3] AS third,   -- 'ibadan'
    (STRING_TO_ARRAY('lagos,abuja,ibadan', ','))[4] AS fourth;  -- NULL (out of range)

    -- Somolu, Lagos, Nigeria

SELECT
    STRING_TO_ARRAY('lagos,abuja,ibadan', ',')          AS as_array,   -- {lagos,abuja,ibadan}
    ARRAY_TO_STRING(ARRAY['a','b','c'], ' | ')          AS joined,     -- 'a | b | c'
    ARRAY_TO_STRING(ARRAY[INITCAP(TRIM(first_name)), INITCAP(TRIM(last_name))], ' ')  AS full_name
FROM new_customers;


SELECT * FROM new_customers;

-- LPAD, RPAD, REPEAT, REVERSE, FORMAT
-- Learn how to STARTS_WITH for filtering in a where clause for string
SELECT email
FROM customers
WHERE STARTS_WITH(email, 'ada');


SELECT
    first_name,
    CASE
        WHEN city = 'Lagos' THEN 'Lagos customer'
        WHEN city IS NULL   THEN 'Unknown location'
        ELSE 'Other city'
    END AS segment
FROM new_customers;

-- COALESCE, CAST, NULLIF, GREATEST, LEAST, 

-- WINDOW FUNCTIONS, SUBQUERY AND CTE, VIEWS.