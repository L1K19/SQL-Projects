-- Data Cleaning practice
select*
from dirty_cafe_sales;

create table cafe_sales_staging2 as
select
	`Transaction ID` Transaction_id,
    `Transaction Date`  Transaction_Date,
    `Item` item,
    `Quantity` Qty,
    `Price Per Unit` price_per_unit,
    `Total Spent` total_spent,
    `Payment Method` payment_method,
    `Location` location
from dirty_cafe_sales;


select*
from cafe_sales_staging2;

--  Duplicate checking
select Transaction_id , Transaction_Date, count(*)
from cafe_sales_staging2
group by Transaction_id, Transaction_Date
HAVING count(*)>1;

select *,
row_number() over( 
partition by  Transaction_id , Transaction_Date, item, Qty,price_per_unit,location ) as row_num
from cafe_sales_staging2;

select  Transaction_id,item,price_per_unit,location
from cafe_sales_staging2
where ( item = 'UNKNOWN' or item= '')
and price_per_unit = 3 or price_per_unit = 4
order by 1;


with duplicate_cte as
(
select *,
row_number() over( 
partition by  Transaction_id , Transaction_Date, item, Qty,price_per_unit,location ) as row_num
from cafe_sales_staging2
)
select *
from duplicate_cte
where row_num >1;

-- standardization - formatting
select item , trim(item)
from cafe_sales_staging2;

select  Transaction_id,item,price_per_unit,Qty,location, total_spent
from cafe_sales_staging2
 where ( item = 'UNKNOWN' or item= ' ')
#and price_per_unit = 3
order by 2;

select distinct Transaction_id,item,price_per_unit,Qty,location, total_spent
from cafe_sales_staging2
where item = 'Juice'
and price_per_unit = 3
order by 2;

select  Transaction_id,item,price_per_unit
from cafe_sales_staging2
order by 2;

select t1.item, t2.item
from cafe_sales_staging2 t1
join cafe_sales_staging2 t2
	on t1.item = t2.item
    and t1.price_per_unit = t2.price_per_unit
where (t1.item ='Unknown' or t1.item = 'Error ')
and (t2.item !='unknown' or t2.item != 'Error');

create temporary table Cafe_Item1
select*
from cafe_sales_staging2
where (item = 'UNKNOWN' or item = 'ERROR');

select*
from cafe_Item1;

-- joining with cafe_item to find the price

select T1.Transaction_id, T2.Transaction_id
from cafe_sales_staging2 as T1
join cafe_Item1 as T2
on T1.item = T2.item
and T1.price_per_unit = T2.price_per_unit
where (T1.item !='Unknown' or T2.item != 'Error ');


# PROCESS OF STANDARDIZATION
-- To find distinguish item
SELECT
    item,
    Qty,
    price_per_unit,
    total_spent,
    payment_method,
    transaction_date
FROM cafe_sales_staging2
WHERE item NOT IN ('UNKNOWN', 'ERROR')
ORDER BY price_per_unit, item;


SELECT
    item,
    price_per_unit,
    Qty,
    total_spent,
    payment_method,
    COUNT(*) AS count_rows
FROM cafe_sales_staging2
WHERE item NOT IN ('UNKNOWN', 'ERROR')
GROUP BY
    item,
    price_per_unit,
    Qty,
    total_spent,
    payment_method
ORDER BY price_per_unit;

-- for count of rows with same categorical data
SELECT
    item,
    Qty,
    price_per_unit,
    COUNT(*) AS records
FROM cafe_sales_staging2
WHERE item NOT IN ('UNKNOWN', 'ERROR')
GROUP BY
    item,
    Qty,
    price_per_unit
ORDER BY
    price_per_unit,
    Qty,
    item;
    -- before updating checking what would update look like
    SELECT
    transaction_id,
    item,
    price_per_unit,
    CASE
        WHEN item IN ('UNKNOWN', 'ERROR') AND price_per_unit = 1.5
            THEN 'Tea'
        WHEN item IN ('UNKNOWN', 'ERROR') AND price_per_unit = 2
            THEN 'Coffee'
        WHEN item IN ('UNKNOWN', 'ERROR') AND price_per_unit = 5
            THEN 'Salad'
        WHEN item IN ('UNKNOWN', 'ERROR') AND price_per_unit = 1
            THEN 'Cookie'
        ELSE item
    END AS new_item
FROM cafe_sales_staging2
WHERE item IN ('UNKNOWN', 'ERROR');

-- updating the item column   table

UPDATE cafe_sales_staging2
SET item = CASE
  WHEN item IN ('UNKNOWN', 'ERROR') AND price_per_unit = 1.5
            THEN 'Tea'
        WHEN item IN ('UNKNOWN', 'ERROR') AND price_per_unit = 2
            THEN 'Coffee'
        WHEN item IN ('UNKNOWN', 'ERROR') AND price_per_unit = 5
            THEN 'Salad'
        WHEN item IN ('UNKNOWN', 'ERROR') AND price_per_unit = 1
            THEN 'Cookie'
    ELSE item
END;


select item , price_per_unit
from cafe_sales_staging2
where item in ('Unknown','Error')
order by item;

-- checking for missing value in total_spent 
select item, 
price_per_unit,
Qty,
total_spent
from cafe_sales_staging2
where total_spent in ('Unknown','Error')
order by item, price_per_unit;

-- updating the total spent value
select item, total_spent,location,
case
	when total_spent in  ('Unknown','Error') 
    then price_per_unit*Qty
    else total_spent
end new_total_spent
from cafe_sales_staging2;

update cafe_sales_staging2
SET total_spent = Case
   when total_spent in  ('Unknown','Error') 
    then price_per_unit*Qty
    else total_spent
end ;

-- for missing values for total spent
select item, total_spent,location,
case
	when total_spent = ''
    then price_per_unit*Qty
    else total_spent
end new_total_spent
from cafe_sales_staging2;

update cafe_sales_staging2
SET total_spent = Case
   when total_spent = ''
    then price_per_unit*Qty
    else total_spent
end ;


select *
from cafe_sales_staging2
where Transaction_Date in ('Unknown','Error ') 
order by item,price_per_unit;


select item, Transaction_Date,total_spent,price_per_unit,Qty
from cafe_sales_staging2
where Transaction_Date in ('Unknown','Error ') 
order by item,price_per_unit,2;

-- check for missing value 
select item, Transaction_Date,total_spent,price_per_unit,Qty
from cafe_sales_staging2
where item = ''
order by item,price_per_unit,2;

-- upadating missing value

SELECT
    transaction_id,
    item,
    price_per_unit,
    CASE
        WHEN item ='' AND price_per_unit = 1.5
            THEN 'Tea'
        WHEN item ='' AND price_per_unit = 2
            THEN 'Coffee'
        WHEN item = '' AND price_per_unit = 5
            THEN 'Salad'
        WHEN item = '' AND price_per_unit = 1
            THEN 'Cookie'
        ELSE item
    END AS new_item
FROM cafe_sales_staging2
WHERE item = '';

UPDATE cafe_sales_staging2
SET item = CASE
  WHEN item ='' AND price_per_unit = 1.5
            THEN 'Tea'
        WHEN item ='' AND price_per_unit = 2
            THEN 'Coffee'
        WHEN item = '' AND price_per_unit = 5
            THEN 'Salad'
        WHEN item = '' AND price_per_unit = 1
            THEN 'Cookie'
        ELSE item
END;

select item, Transaction_Date,total_spent,price_per_unit,Qty
from cafe_sales_staging2
where (Transaction_Date in ('Unknown','Error ') or Transaction_Date = '')
and (item = '' or item in ('unknown', 'Error') )
order by item,price_per_unit,2;

Delete
from cafe_sales_staging2
where (Transaction_Date in ('Unknown','Error ') or Transaction_Date = '')
and (item = '' or item in ('unknown', 'Error') );

select *
from cafe_sales_staging2
where Transaction_Date in ('Unknown','Error ')
and item in ('unknown', 'Error') 
order by item;

select item, Transaction_Date
from cafe_sales_staging2
where (Transaction_Date in ('Unknown','Error ') or Transaction_Date = '')
and (item = '' or item in ('unknown', 'Error') );

select *
from cafe_sales_staging2
order by item, price_per_unit;


select item, Transaction_Date
from cafe_sales_staging2
where Transaction_Date is null
and item is null;

-- change date type

select Transaction_Date
from cafe_sales_staging2;

#update cafe_sales_scafe_sales_stagingtaging2
#set Transaction_Date = str_to_date(Transaction_Date, '%m/%d/%Y');

select item, Transaction_Date,total_spent
from cafe_sales_staging2
where Transaction_Date in ('' ,'UNKNOWN');

-- replacing error with missing value for proper date formatting.
UPDATE cafe_sales_staging2
SET Transaction_Date = REPLACE(Transaction_Date, 'ERROR', '')
where Transaction_Date = 'Error';

-- again deleting
select item, Transaction_Date
from cafe_sales_staging2cafe_sales_staging2
where item = 'Error'
order by item , price_per_unit;


alter table cafe_sales_staging2
modify column Transaction_Date date;


-- 1. Update any empty strings to NULL so they don't block the conversion
UPDATE cafe_sales_staging2
SET cafe_sales_staging2 = NULL 
WHERE TRIM(cafe_sales_staging2 ) = '';

-- 2. Safely convert the text to a standard date format (adjust '%Y-%m-%d' if your text looks like '%m/%d/%Y')
UPDATE your_table_name 
SET your_column_name = DATE_FORMAT(STR_TO_DATE(TRIM(your_column_name), '%Y-%m-%d'), '%Y-%m-%d')
WHERE your_column_name IS NOT NULL;

-- 3. Now, alter the table modify the data type
ALTER TABLE your_table_name 
MODIFY COLUMN your_column_name DATE;
