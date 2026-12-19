/*
Warehouse Integrated BI Platform

File: 01_create_database.sql

Description:
Creates the Data Warehouse database and defines the default character
set and collation used by the project.

Database:
- warehouse_integrated
*/

CREATE DATABASE IF NOT EXISTS warehouse_integrated
  CHARACTER SET utf8mb4
  COLLATE utf8mb4_0900_ai_ci;

USE warehouse_integrated;