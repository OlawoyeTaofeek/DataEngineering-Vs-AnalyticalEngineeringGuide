//Rename data base & creating the table + meta data

ALTER DATABASE FIRST_DB RENAME TO OUR_FIRST_DB; 

CREATE TABLE "OUR_FIRST_DB"."PUBLIC"."LOAN_PAYMENT" (
  "Loan_ID" STRING,
  "loan_status" STRING,
  "Principal" STRING,
  "terms" STRING,
  "effective_date" STRING,
  "due_date" STRING,
  "paid_off_time" STRING,
  "past_due_days" STRING,
  "age" STRING,
  "education" STRING,
  "Gender" STRING);
  
  
 //Check that table is empy
 USE DATABASE OUR_FIRST_DB;

 SELECT * FROM LOAN_PAYMENT;

 
 //Loading the data from S3 bucket
  
 COPY INTO LOAN_PAYMENT
    FROM s3://bucketsnowflakes3/Loan_payments_data.csv
    file_format = (type = csv 
                   field_delimiter = ',' 
                   skip_header=1);
    

//Validate
 SELECT * FROM LOAN_PAYMENT;

 USE ROLE SYSADMIN;
USE WAREHOUSE WH_LOAD;

-- 1. Database
CREATE DATABASE IF NOT EXISTS EXERCISE_DB;
USE DATABASE EXERCISE_DB;
USE SCHEMA PUBLIC;

-- 2. Table
CREATE OR REPLACE TABLE CUSTOMERS (
    ID          INT,
    FIRST_NAME  VARCHAR,
    LAST_NAME   VARCHAR,
    EMAIL       VARCHAR,
    AGE         INT,
    CITY        VARCHAR
);

-- 3. Load the data
-- The bucket is public, so no storage integration or credentials are needed.
CREATE OR REPLACE FILE FORMAT CSV_COMMA
    TYPE = CSV
    FIELD_DELIMITER = ','
    SKIP_HEADER = 1;

CREATE OR REPLACE STAGE CUSTOMERS_STAGE
    URL = 's3://snowflake-assignments-mc/gettingstarted/'
    FILE_FORMAT = CSV_COMMA;

LIST @CUSTOMERS_STAGE;   -- sanity check: should show customers.csv

COPY INTO CUSTOMERS
FROM @CUSTOMERS_STAGE
FILES = ('customers.csv');

-- 4. Count the rows
SELECT COUNT(*) AS ROW_COUNT FROM CUSTOMERS;


// Database to manage stage objects, fileformats etc.

CREATE OR REPLACE DATABASE MANAGE_DB;

CREATE OR REPLACE SCHEMA external_stages;


// Creating external stage

CREATE OR REPLACE STAGE MANAGE_DB.external_stages.aws_stage
    url='s3://bucketsnowflakes3'
    credentials=(aws_key_id='ABCD_DUMMY_ID' aws_secret_key='1234abcd_key');


// Description of external stage

DESC STAGE MANAGE_DB.external_stages.aws_stage; 
    
    
// Alter external stage   

ALTER STAGE aws_stage
    SET credentials=(aws_key_id='XYZ_DUMMY_ID' aws_secret_key='987xyz');
    
    
// Publicly accessible staging area    

CREATE OR REPLACE STAGE MANAGE_DB.external_stages.aws_stage
    url='s3://bucketsnowflakes3';

// List files in stage

LIST @aws_stage;

SELECT $1 AS order_id, $2 AS amount, $3 AS price
FROM @aws_stage/OrderDetails.csv
WHERE METADATA$FILE_ROW_NUMBER > 1
LIMIT 20;

CREATE FILE FORMAT IF NOT EXISTS CSV_FORMAT
    TYPE = CSV
    SKIP_HEADER = 1
    FIELD_OPTIONALLY_ENCLOSED_BY = '"';

SELECT $1 AS order_id, $2 AS AMOUNT, $3 AS price
FROM @aws_stage/OrderDetails.csv (FILE_FORMAT => 'CSV_FORMAT')
LIMIT 20;

//Load data using copy command
COPY INTO OUR_FIRST_DB.PUBLIC.ORDERS
    FROM @aws_stage
    file_format= (type = csv field_delimiter=',' skip_header=1)
    pattern='.*Order.*';

