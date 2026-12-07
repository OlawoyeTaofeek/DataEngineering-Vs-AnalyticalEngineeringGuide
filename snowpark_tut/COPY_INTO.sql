// ADDED: run everything as ACCOUNTADMIN for this exercise (avoids the ownership errors)
USE ROLE ACCOUNTADMIN;

// ADDED: make sure a warehouse exists and is selected (COPY INTO needs one)
CREATE WAREHOUSE IF NOT EXISTS WH_LOAD
    WAREHOUSE_SIZE = 'XSMALL' AUTO_SUSPEND = 60 AUTO_RESUME = TRUE
    INITIALLY_SUSPENDED = TRUE;
USE WAREHOUSE WH_LOAD;

// ADDED: drop leftovers from earlier attempts (only these two databases)
DROP DATABASE IF EXISTS OUR_FIRST_DB;
DROP DATABASE IF EXISTS MANAGE_DB;

// ADDED: recreate databases and schema
CREATE DATABASE OUR_FIRST_DB;      -- PUBLIC schema exists by default
CREATE DATABASE MANAGE_DB;
CREATE SCHEMA MANAGE_DB.external_stages;

// ADDED: creating the external stage (public bucket, so no credentials needed)
CREATE OR REPLACE STAGE MANAGE_DB.external_stages.aws_stage
    url = 's3://bucketsnowflakes3';

// ADDED: check the stage can see the files before loading
LIST @MANAGE_DB.external_stages.aws_stage;


// Creating ORDERS table

CREATE OR REPLACE TABLE OUR_FIRST_DB.PUBLIC.ORDERS (
    ORDER_ID VARCHAR(30),
    AMOUNT INT,
    PROFIT INT,
    QUANTITY INT,
    CATEGORY VARCHAR(30),
    SUBCATEGORY VARCHAR(30));
    
SELECT * FROM OUR_FIRST_DB.PUBLIC.ORDERS;
   
// First copy command

// First copy command

USE SCHEMA MANAGE_DB.external_stages;

COPY INTO OUR_FIRST_DB.PUBLIC.ORDERS
    FROM @aws_stage
    file_format = (type = csv field_delimiter=',' skip_header=1)
    files = ('OrderDetails.csv');                          -- CHANGED

SELECT COUNT(*) FROM OUR_FIRST_DB.PUBLIC.ORDERS;




// Copy command with fully qualified stage object

TRUNCATE TABLE OUR_FIRST_DB.PUBLIC.ORDERS;

COPY INTO OUR_FIRST_DB.PUBLIC.ORDERS
    FROM @MANAGE_DB.external_stages.aws_stage
    file_format= (type = csv field_delimiter=',' skip_header=1)
    pattern='.*OrderDetails.*';                            -- CHANGED

SELECT COUNT(*) FROM OUR_FIRST_DB.PUBLIC.ORDERS;


select current_user()

set my_user = current_user();

use role accountadmin;

alter user "TAOFEEKOLAWOYE391@GMAIL.COM" set rsa_public_key = 'MIIBIjANBgkqhkiG9w0BAQEFAAOCAQ8AMIIBCgKCAQEAyu3POkUQh+VreEbqbBXTFu+XVOLHoU2pnRn54gMoPGnnyUVX0n8FXqY2HzqbJKaRRYUn0jwNiuvHZVaU5iR+dRn+OEEQjtk9WnixVaUSROZnZsBXawvVRUC2OUsSZuqd3p3a3MIoosMJaX+CwrQCp7ZJUMIDt6NN8KOthJixL3Ta2gwHKNc8GFLAxqU4gqSyrouNeooxVAdvG27oHpmO1fwqFlI+VeGsMPCiBJ4b5lDDYCMBZZ/0vDOUzIYye9zscDWI2vL5IX0JxpLPLwbSsQ76+6TVGiug+4BuEbkddTul+auhdHobSZAFXoC7H2li+WjbRqmdHjxX6+X6bWFjMQIDAQAB';
