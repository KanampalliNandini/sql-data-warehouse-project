##**Modern Data Warehouse & Analytics Project**
Welcome to the Modern **Data Warehouse and Analytics Project!** 🚀

This project focuses on designing and implementing an end-to-end data warehouse solution using SQL Server. It covers the complete data engineering lifecycle, starting from raw data ingestion and transformation to analytical data modeling and business reporting.
The main goal is to integrate data from multiple business systems, improve data quality, and transform raw information into meaningful insights that support business decisions.
_______________________________________________________________________________________________________________________________________________________________________
🏗️ **Data Architecture**
This solution is built using the Medallion Architecture, which organizes data into three layers: Bronze, Silver, and Gold.

**Data Architecture**

1. **Bronze Layer** – Raw Data Storage
--Collects data directly from source systems.
--Imports ERP and CRM datasets from CSV files.
--Preserves the original structure and values of incoming data.
Acts as the initial storage layer for the ETL process.
2. **Silver Layer** – Data Preparation
--Performs data cleaning and validation.
--Handles missing values and duplicate records.
--Standardizes formats and corrects inconsistencies.
--Integrates information from different source systems.
--Prepares reliable data for analytical processing.
3. **Gold Layer** – Business Analytics
--Contains structured and business-ready datasets.
--Organizes information using a Star Schema.
--Includes fact and dimension tables.
--Supports reporting, business intelligence, and analytical queries.



📌 **Project Overview**
The project demonstrates how to build a complete data warehouse solution using SQL Server and SQL-based ETL processes.

The major implementation areas include:

**Data Architecture Design**: Creating a scalable warehouse structure based on Bronze, Silver, and Gold layers.
**ETL Development**: Extracting data from ERP and CRM CSV files, applying transformations, and loading it into the respective warehouse layers.
**Data Cleaning and Integration**: Identifying data quality issues, standardizing information, and combining datasets from multiple sources.
**Data Modeling**: Designing fact and dimension tables using a Star Schema to simplify analytical queries.
**SQL Analytics**: Writing SQL queries to analyze business performance, customer activity, product sales, and revenue trends.


## 🚀 Project Requirements

### Building the Data Warehouse (Data Engineering)

#### Objective
Develop a modern data warehouse using SQL Server to consolidate sales data, enabling analytical reporting and informed decision-making.

#### Specifications
- **Data Sources**: Import data from two source systems (ERP and CRM) provided as CSV files.
- **Data Quality**: Cleanse and resolve data quality issues prior to analysis.
- **Integration**: Combine both sources into a single, user-friendly data model designed for analytical queries.
- **Scope**: Focus on the latest dataset only; historization of data is not required.
