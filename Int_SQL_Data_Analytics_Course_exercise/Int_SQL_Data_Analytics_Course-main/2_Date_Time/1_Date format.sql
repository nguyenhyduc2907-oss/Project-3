SELECT
    DATE_TRUNC ('month', sales.orderdate)::DATE as order_month,
    ROUND (SUM (sales.quantity*sales.netprice*sales.exchangerate)::NUMERIC, 2) as net_revenue,
    COUNT (DISTINCT sales.customerkey) as total_unique_customer
FROM
    sales 
GROUP BY 
    order_month
ORDER BY
    order_month
;


SELECT
    TO_CHAR (sales.orderdate, 'YYYY-MM') as order_month_year,
    COUNT (DISTINCT sales.customerkey) as total_unique_customer,
    ROUND (SUM (sales.quantity*sales.netprice*sales.exchangerate)::NUMERIC, 2) as net_revenue  
FROM
    sales 
GROUP BY 
    order_month_year
ORDER BY
    order_month_year
;


SELECT
    TO_CHAR (sales.orderdate, 'YYYY-MM') as order_month_year,
    ROUND (SUM (sales.quantity*sales.netprice*sales.exchangerate)::NUMERIC, 2) as net_revenue,
    COUNT (DISTINCT sales.customerkey) as total_unique_customer
FROM
    sales 
GROUP BY 
    order_month_year
ORDER BY
    order_month_year
;