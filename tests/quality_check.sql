----Checking quality of bronze layer

SELECT cst_id,COUNT(*) FROM bronze.crm_cust_info
GROUP BY cst_id
HAVING COUNT(*)>1 OR cst_id IS NULL


SELECT *,ROW_NUMBER() OVER(PARTITION BY CST_ID ORDER BY CST_CREATE_DATE DESC)  AS RANK FROM bronze.crm_cust_info
WHERE cst_id=29449


SELECT * FROM (SELECT *,ROW_NUMBER() OVER(PARTITION BY CST_ID ORDER BY CST_CREATE_DATE DESC)  AS RANK 
FROM bronze.crm_cust_info)T
WHERE RANK<>1
-------------------------------------
--CHECK UNWANTED SPACES FOR STRING
SELECT * FROM bronze.crm_cust_info
WHERE cst_firstname<>TRIM(cst_firstname)

SELECT * FROM bronze.crm_cust_info
WHERE cst_lastname<>TRIM(cst_lastname)

--QUALITY CHECK --Check the Consistency of values in low cardinality columns
--Data standardization & Consistency
select distinct cst_gndr from bronze.crm_cust_info

select distinct cst_marital_status from bronze.crm_cust_info

----------------------------------
PRINT '>>Truncating Table: silver.crm_cust_info';
TRUNCATE TABLE silver.crm_cust_info
PRINT '>>Inserting Data Into: silver.crm_cust_info'
INSERT INTO silver.crm_cust_info(
	cst_id,
	cst_key,
	cst_firstname,
	cst_lastname,
	cst_marital_status,
	cst_gndr,
	cst_create_date)
SELECT 
cst_id,
cst_key,
TRIM(cst_firstname) cst_firstname,
TRIM(cst_lastname) cst_lastname,
case when upper(trim(cst_marital_status))='S' then 'Single'
	when upper(trim(cst_marital_status))='M' then 'Married'
	else 'n/a'
end cst_marital_status,
case when upper(trim(cst_gndr))='M' then 'Male'
	 when upper(trim(cst_gndr))='F' then 'Female'
	 else 'n/a'
end cst_gndr,
cst_create_date
FROM (SELECT *,ROW_NUMBER() OVER(PARTITION BY CST_ID ORDER BY CST_CREATE_DATE DESC)  AS FLAG
FROM bronze.crm_cust_info WHERE cst_id IS NOT NULL)T
WHERE FLAG=1

------------------------------------------
----Checking quality of bronze layer

SELECT cst_id,COUNT(*) FROM silver.crm_cust_info
GROUP BY cst_id
HAVING COUNT(*)>1 OR cst_id IS NULL



SELECT *,ROW_NUMBER() OVER(PARTITION BY CST_ID ORDER BY CST_CREATE_DATE DESC)  AS RANK FROM silver.crm_cust_info
WHERE cst_id=29449


SELECT * FROM (SELECT *,ROW_NUMBER() OVER(PARTITION BY CST_ID ORDER BY CST_CREATE_DATE DESC)  AS RANK 
FROM silver.crm_cust_info)T
WHERE RANK<>1
-------------------------------------
--CHECK UNWANTED SPACES FOR STRING
SELECT * FROM silver.crm_cust_info
WHERE cst_firstname<>TRIM(cst_firstname)

SELECT * FROM silver.crm_cust_info
WHERE cst_lastname<>TRIM(cst_lastname)

--QUALITY CHECK --Check the Consistency of values in low cardinality columns
--Data standardization & Consistency
select distinct cst_gndr from silver.crm_cust_info

select distinct cst_marital_status from silver.crm_cust_info

--remove unwanted space to ensure data consistency
--Data sandardization 
--handle missing value
--remove duplicates or data filtering
--Derived column 
--data transformation--ex typecasting
--Data Enrichment
select prd_id,count(*) from bronze.crm_prd_info
group by prd_id
having count(*)>1
EXEC sp_help 'bronze.crm_prd_info';


PRINT '>>Truncating Table: silver.crm_cust_info';
TRUNCATE TABLE silver.crm_prd_info
PRINT '>>Inserting Data Into: silver.crm_cust_info'

INSERT INTO silver.crm_prd_info(
    prd_id ,     
	cat_id,         
    prd_key ,
    prd_nm  ,
    prd_cost ,
    prd_line ,
    prd_start_dt ,
    prd_end_dt)
select 
prd_id,
replace(SUBSTRING(prd_key,1,5),'-','_') as cat_id,
SUBSTRING(prd_key,7,len(prd_key)) as prd_key,
prd_nm,
isnull(prd_cost,0) prd_cost,
case when upper(trim(prd_line))='M' THEN 'Mountain'
	 when upper(trim(prd_line))='R' THEN 'Road' 
	 when upper(trim(prd_line))='S' THEN 'other Sales' 
	 when upper(trim(prd_line))='T' THEN 'Touring' 
	 else 'n/a'
end as prd_line,  
cast(prd_start_dt as date) prd_start_dt,
cast(lead(prd_start_dt) over(partition by prd_key order by prd_start_dt)-1 as date) as prd_end_dt
from bronze.crm_prd_info
--Check for unwanted Spaces
select prd_nm from bronze.crm_prd_info
where trim(prd_nm)<>prd_nm

--check nulls or negative numbers
select prd_cost from bronze.crm_prd_info
where prd_cost<0 or prd_cost is null
----Data standardization & Consistency

select distinct prd_line from bronze.crm_prd_info
---check  for invalid date orders

select *  from bronze.crm_prd_info
where prd_end_dt<prd_start_dt;


select * ,lead(prd_start_dt) over(partition by prd_key order by prd_start_dt)-1 as prd_end_dt_test 
from bronze.crm_prd_info
where prd_key in ('AC-HE-HL-U509','AC-HE-HL-U509-B')

----

--check nulls or negative numbers
select prd_cost from SILVER.crm_prd_info
where prd_cost<0 or prd_cost is null
----Data standardization & Consistency

select distinct prd_line from silver.crm_prd_info
---check  for invalid date orders

select *  from SILVER.crm_prd_info
where prd_end_dt<prd_start_dt;
--------------------------

exec sp_help 'silver.crm_sales_details'

select NULLIF(sls_order_dt,0) sls_order_dt from bronze.crm_sales_details
where sls_order_dt<=0 
or LEN(sls_order_dt)!=8 
or sls_order_dt>20500101 
or sls_order_dt<19000101
---------------------------------

select NULLIF(sls_ship_dt,0) sls_order_dt from bronze.crm_sales_details
where sls_ship_dt<=0 
or LEN(sls_ship_dt)!=8 
or sls_ship_dt>20500101 
or sls_ship_dt<19000101
----------------------------------------------------------
select NULLIF(sls_due_dt,0) sls_order_dt from bronze.crm_sales_details
where sls_due_dt<=0 
or LEN(sls_due_dt)!=8 
or sls_due_dt>20500101 
or sls_due_dt<19000101
----------------------------------------------------------

select 
sls_ord_num,
sls_prd_key,
sls_cust_id,
case when sls_order_dt=0 or len(sls_order_dt)<>8 then NULL
	else cast(cast(sls_order_dt as varchar) as date) 
end as sls_order_dt,
case when sls_ship_dt=0 or len(sls_ship_dt)<>8 then NULL
	else cast(cast(sls_ship_dt as varchar) as date) 
end as sls_ship_dt,
case when sls_due_dt=0 or len(sls_due_dt)<>8 then NULL
	else cast(cast(sls_due_dt as varchar) as date) 
end as sls_due_dt,
sls_sales,
sls_quantity,
sls_price
from bronze.crm_sales_details
-----------------------------------------------------------------

PRINT '>>Truncating Table: silver.crm_sales_details';
TRUNCATE TABLE silver.crm_sales_details
PRINT '>>Inserting Data Into: silver.crm_sales_details'

insert into silver.crm_sales_details(
sls_ord_num,
sls_prd_key,
sls_cust_id,
sls_order_dt,
sls_ship_dt,
sls_due_dt,
sls_sales,
sls_quantity,
sls_price)
select 
sls_ord_num,
sls_prd_key,
sls_cust_id,
case when sls_order_dt=0 or len(sls_order_dt)<>8 then NULL
	else cast(cast(sls_order_dt as varchar) as date) 
end as sls_order_dt,
case when sls_ship_dt=0 or len(sls_ship_dt)<>8 then NULL
	else cast(cast(sls_ship_dt as varchar) as date) 
end as sls_ship_dt,
case when sls_due_dt=0 or len(sls_due_dt)<>8 then NULL
	else cast(cast(sls_due_dt as varchar) as date) 
end as sls_due_dt,
case when sls_sales is null or sls_sales<=0 or sls_sales<>(sls_quantity*abs(sls_price))
		then sls_quantity*ABS(sls_price)
    else sls_sales
end sls_sales,
sls_quantity,
case when sls_price is null or sls_price<=0
		then sls_sales/nullif(sls_quantity,0)
		ELSE sls_price
end as sls_price
from bronze.crm_sales_details

	
 exec sp_help 'silver.crm_sales_details'

 select DISTINCT sls_sales ,sls_quantity,sls_price  from silver.crm_sales_details
where sls_sales<>(sls_quantity*sls_price)
or sls_sales is null or sls_quantity is null or sls_price is null
or sls_sales<=0 or sls_quantity<=0 or sls_price<=0

------------------------------------------------------------

 select * from silver.crm_sales_details
 WHERE sls_sales<>(sls_quantity*sls_price)
or sls_sales is null or sls_quantity is null or sls_price is null
or sls_sales<=0 or sls_quantity<=0 or sls_price<=0

PRINT '>>Truncating Table: silver.erp_cust_az12';
TRUNCATE TABLE silver.crm_sales_details
PRINT '>>Inserting Data Into: silver.erp_cust_az12'

INSERT INTO silver.erp_cust_az12(
cid,
bdate,
gen)
select 
case when cid like 'NAS%' then SUBSTRING(cid,4,len(cid))
	ELSE cid
end cid,
case when bdate>getdate() then NULL	
	ELSE bdate
END AS bdate,
CASE WHEN UPPER(trim(gen)) in ('F', 'FEMALE') THEN 'Female'
	WHEN UPPER(trim(gen)) in ('M', 'MALE') THEN 'Male'
	else 'n/a'
end as gen
from bronze.erp_cust_az12

select * from bronze.erp_cust_az12
where bdate>GETDATE()


select DISTINCT GEN from bronze.erp_cust_az12
select * from silver.erp_cust_az12
where bdate>GETDATE()


select DISTINCT GEN from silver.erp_cust_az12
--------------------

PRINT '>>Truncating Table: silver.erp_loc_a101';
TRUNCATE TABLE silver.erp_loc_a101
PRINT '>>Inserting Data Into: silver.erp_loc_a101'
INSERT INTO silver.erp_loc_a101
(cid,
 cntry)
select REPLACE(cid,'-','') cid,
case when trim(cntry)='DE' THEN 'Germany'
	when trim(cntry) in ('US','USA') then 'United States'
	when trim(cntry)='' or cntry is null then 'n/a'
	else trim(cntry)
end as cntry
from bronze.erp_loc_a101


select distinct cntry from bronze.erp_loc_a101



select distinct cntry from silver.erp_loc_a101

-----------------------

PRINT '>>Truncating Table: silver.erp_px_cat_g1v2';
TRUNCATE TABLE silver.erp_loc_a101
PRINT '>>Inserting Data Into: silver.erp_px_cat_g1v2'
INSERT INTO silver.erp_px_cat_g1v2
(id,
cat,
subcat,
maintenance
)
select
id,
cat,
subcat,
maintenance
from bronze.erp_px_cat_g1v2
-- Checking 'gold.dim_customers'
-- ====================================================================
-- Check for Uniqueness of Customer Key in gold.dim_customers
-- Expectation: No results 
SELECT 
    customer_key,
    COUNT(*) AS duplicate_count
FROM gold.dim_customers
GROUP BY customer_key
HAVING COUNT(*) > 1;

-- ====================================================================
-- Checking 'gold.product_key'
-- ====================================================================
-- Check for Uniqueness of Product Key in gold.dim_products
-- Expectation: No results 
SELECT 
    product_key,
    COUNT(*) AS duplicate_count
FROM gold.dim_products
GROUP BY product_key
HAVING COUNT(*) > 1;

-- ====================================================================
-- Checking 'gold.fact_sales'
-- ====================================================================
-- Check the data model connectivity between fact and dimensions
SELECT * 
FROM gold.fact_sales f
LEFT JOIN gold.dim_customers c
ON c.customer_key = f.customer_key
LEFT JOIN gold.dim_products p
ON p.product_key = f.product_key
WHERE p.product_key IS NULL OR c.customer_key IS NULL  

