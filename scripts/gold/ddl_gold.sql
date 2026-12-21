===========================================================================================
--Create Gold Views
===========================================================================================
IF OBJECT_ID ('gold.dim_customer','V') IS NOT NULL
	DROP VIEW gold.dim_customer;
GO
CREATE VIEW gold.dim_customer As
select 
	ROW_NUMBER() over(order by cst_id) as customer_key,
	cst_id as customer_id,
	cst_key as cutomer_number,
	cst_firstname as first_name,
	cst_lastname as last_name,
	loc.cntry as country,
	cst_marital_status as marital_status,
	case when ci.cst_gndr<>'n/a' then ci.cst_gndr
			else coalesce(cd.gen,'n/a')
			end as gender,
	bdate as birth_date,
	cst_create_date as create_date
from silver.crm_cust_info ci 
left join silver.erp_cust_az12 cd on ci.cst_key=cd.cid
left join silver.erp_loc_a101 loc on ci.cst_key=loc.cid;
GO
	
IF OBJECT_ID ('gold.dim_products','V') IS NOT NULL
	DROP VIEW gold.dim_products;
GO
CREATE VIEW gold.dim_products as
select 
    ROW_NUMBER() OVER(ORDER BY p.prd_start_dt,p.prd_key) as product_key,
	p.prd_id as product_id,
	p.prd_key as product_number,
	prd_nm as product_name,
	p.cat_id as category_id,
	px.cat as category,
	px.subcat as subcategory,
	px.maintenance,
	p.prd_cost as cost,
	p.prd_line as product_line,
	p.prd_start_dt as start_date
from silver.crm_prd_info p 
left join silver.erp_px_cat_g1v2 px on p.cat_id=px.id
where p.prd_end_dt is null;
GO
	
IF OBJECT_ID ('gold.fact_sales','V') IS NOT NULL
	DROP VIEW gold.fact_sales;
GO
CREATE VIEW gold.fact_sales as
select 
s.sls_ord_num as order_number,
p.product_key,
c.customer_key,
s.sls_order_dt as order_date,
s.sls_ship_dt as shipping_date,
s.sls_due_dt as due_date,
s.sls_sales as sales_amount,
s.sls_quantity as quantity,
s.sls_price as price
from silver.crm_sales_details s
left join gold.dim_products  p on s.sls_prd_key=p.product_number
left join gold.dim_customer c on s.sls_cust_id=c.customer_id
GO


