SELECT 
    orderdate,
    DATE_PART ('year', orderdate) as year,
    DATE_PART ('month', orderdate) as month,
    DATE_PART ('day', orderdate) as day
FROM sales
ORDER BY RANDOM ()
LIMIT 10;


SELECT 
    orderdate,
    EXTRACT (year from orderdate) as year,
    EXTRACT (month from orderdate) as month,
    EXTRACT (day from orderdate) as day
FROM sales
ORDER BY RANDOM ()
LIMIT 10;


SELECT
    EXTRACT (year from orderdate) as year,
    EXTRACT (month from orderdate) as month,
    product.categoryname as category,
    ROUND (SUM (sales.quantity*sales.netprice*sales.exchangerate)::NUMERIC, 2) as net_revenue
FROM 
    sales
    LEFT JOIN product on sales.productkey = product.productkey
GROUP BY 
    year,
    month,
    category
ORDER BY
    year,
    month,
    category
;


SELECT
    current_date,
    sales.orderdate,
    product.categoryname,
    ROUND (SUM (sales.quantity*sales.netprice*sales.exchangerate)::NUMERIC, 2) as net_revenue
FROM  
    sales
    LEFT JOIN product on sales.productkey = product.productkey
WHERE 
    EXTRACT (year from sales.orderdate) >= (EXTRACT (year from current_date) - 5)
GROUP BY 
    sales.orderdate,
    product.categoryname
ORDER BY
    sales.orderdate,
    product.categoryname
;


SELECT
    current_date,
    sales.orderdate,
    product.categoryname,
    ROUND (SUM (sales.quantity*sales.netprice*sales.exchangerate)::NUMERIC, 2) as net_revenue
FROM  
    sales
    LEFT JOIN product on sales.productkey = product.productkey
WHERE 
    sales.orderdate >= (CURRENT_DATE - INTERVAL '5 years' + INTERVAL '1 day')
GROUP BY 
    sales.orderdate,
    product.categoryname
ORDER BY
    sales.orderdate,
    product.categoryname
;