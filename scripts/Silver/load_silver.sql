
CREATE OR ALTER PROCEDURE silver.load_silver
AS
BEGIN
	DECLARE @start_time DATETIME,@end_time DATETIME,@batch_start_time  DATETIME,@batch_end_time DATETIME
    BEGIN TRY
		SET @batch_start_time=GETDATE();
		PRINT '=============================================';
		PRINT 'LAONDING BRONZE LAYER';
		PRINT '=============================================';

		PRINT '---------------------------------------------';
		PRINT 'LOADING CRM TABLES'
		PRINT '---------------------------------------------';
		SET @start_time=GETDATE()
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

		SET @end_time=GETDATE()
		PRINT 'LOAD DURATION'+ CAST(DATEDIFF(second,@start_time,@end_time) AS VARCHAR)+'Seconds';
		PRINT '---------------------------------------------';

		SET @start_time=GETDATE()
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
		
		
		SET @end_time=GETDATE()
		PRINT 'LOAD DURATION'+ CAST(DATEDIFF(second,@start_time,@end_time) AS VARCHAR)+'Seconds';
		PRINT '---------------------------------------------';
		SET @start_time=GETDATE()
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

		SET @end_time=GETDATE()
		PRINT 'LOAD DURATION'+ CAST(DATEDIFF(second,@start_time,@end_time) AS VARCHAR)+'Seconds';
		PRINT '---------------------------------------------';
		PRINT '---------------------------------------------';
		PRINT 'LOADING ERP TABLES'
		PRINT '---------------------------------------------';

		PRINT '>>Truncating Table: silver.erp_cust_az12';
		TRUNCATE TABLE silver.crm_sales_details
		PRINT '>>Inserting Data Into: silver.erp_cust_az12'
		SET @start_time=GETDATE();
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
		SET @end_time=GETDATE()
		PRINT 'LOAD DURATION'+ CAST(DATEDIFF(second,@start_time,@end_time) AS VARCHAR)+'Seconds';
		PRINT '---------------------------------------------';
		SET @start_time=GETDATE();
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
		SET @end_time=GETDATE()
		PRINT 'LOAD DURATION'+ CAST(DATEDIFF(second,@start_time,@end_time) AS VARCHAR)+'Seconds';
		PRINT '---------------------------------------------';
		SET @start_time=GETDATE()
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
		SET @end_time=GETDATE()
		PRINT 'LOAD DURATION'+ CAST(DATEDIFF(second,@start_time,@end_time) AS VARCHAR)+'Seconds';
		PRINT '---------------------------------------------';
		SET @batch_end_time=GETDATE();
		PRINT '======================================================'
		PRINT 'Loading Silver layer is Completed'
		PRINT 'Total Load Duration :'+  CAST(DATEDIFF(second,@start_time,@end_time) AS VARCHAR)+'Seconds';
		PRINT '======================================================'
	END TRY
BEGIN CATCH
	PRINT '======================================================'
	PRINT 'ERROR OCCURED DURING LOADING SILVER LAYER'
	PRINT 'Error Message'+ERROR_MESSAGE();
	PRINT 'Error Message'+CAST(ERROR_NUMBER() AS NVARCHAR) ;
	PRINT 'Error Message'+CAST(ERROR_STATE() AS NVARCHAR);
	PRINT '======================================================'
END CATCH

END
