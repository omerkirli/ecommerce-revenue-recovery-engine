```sql
/*
Project: E-commerce Revenue Recovery Engine
File: 01_create_database_and_raw_table.sql

Purpose:
Creates the SQL Server database and raw event table used for importing
the Kaggle e-commerce event dataset.

Important:
Run this script before importing the CSV file.
This script resets dbo.raw_events if it already exists.

Source dataset:
Kaggle - eCommerce events history in electronics store
*/

IF DB_ID('ecommerce_recovery_engine') IS NULL
BEGIN
    CREATE DATABASE ecommerce_recovery_engine;
END;
GO

USE ecommerce_recovery_engine;
GO

DROP TABLE IF EXISTS dbo.raw_events;
GO

CREATE TABLE dbo.raw_events (
    event_time      NVARCHAR(50)  NULL,
    event_type      NVARCHAR(50)  NULL,
    product_id      INT           NULL,
    category_id     BIGINT        NULL,
    category_code   NVARCHAR(220) NULL,
    brand           NVARCHAR(220) NULL,
    price           FLOAT         NULL,
    user_id         BIGINT        NULL,
    user_session    NVARCHAR(220) NULL
);
GO

/*
Data import note:
events.csv was imported into dbo.raw_events using SSMS Import Flat File.

Expected source columns:
event_time, event_type, product_id, category_id, category_code,
brand, price, user_id, user_session
*/
```
