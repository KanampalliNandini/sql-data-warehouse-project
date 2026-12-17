/*
==================================================================
create database and Schemas
==================================================================
*/

USE master;
GO
--Drop and recreate the 'DataWarehouse' data
IF EXISTS (SELECT 1 FROM sys.databases where name='DataWarehouse')
BEGIN
	ALTER DATABASE DataWarehouse SET SINGLE_USER WITH ROLLBACK IMMEDIATE;
	DROP DATABASE Datawarehouse
END;
GO
--Create Database 'DataWarehoue'
CREATE DATABASE DataWarehouse;
GO

Use DataWarehouse;
Go

--Create Schema
CREATE SCHEMA bronze;
GO
CREATE SCHEMA silver;
GO
CREATE SCHEMA gold;
GO

