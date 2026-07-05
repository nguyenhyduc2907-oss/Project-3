
SELECT 
    EXTRACT (year from sales.orderdate) as year,
    product.categoryname as Category,
    ROUND (AVG (sales.deliverydate::date - sales.orderdate::date)::NUMERIC, 2) as avg_processing_time
FROM 
    sales
    LEFT JOIN product on sales.productkey = product.productkey
GROUP BY 
    year,
    Category
ORDER BY 
    year,
    Category
;

SELECT
    EXTRACT (year from sales.orderdate) as year,
    ROUND (SUM (sales.quantity*sales.netprice*sales.exchangerate)::NUMERIC, 2) as net_revenue,
    ROUND (AVG (sales.deliverydate::date - sales.orderdate::date)::NUMERIC, 2) as avg_processing_time
FROM
    sales 
WHERE 
    sales.orderdate >= (CURRENT_DATE - INTERVAL '7 years' + INTERVAL '1 day')
GROUP BY
    year
ORDER BY
    year ASC
;