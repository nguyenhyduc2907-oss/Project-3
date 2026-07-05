SELECT 
    p.categoryname AS Category,
    ROUND (MAX (CASE WHEN s.orderdate between '2022-01-01' and '2022-12-31' then (s.quantity*s.netprice*s.exchangerate)::numeric end), 2) as max_net_revenue_2022,
    ROUND (MAX (CASE WHEN s.orderdate between '2023-01-01' and '2023-12-31' then (s.quantity*s.netprice*s.exchangerate)::numeric end), 2) as max_net_revenue_2023
FROM sales s
LEFT JOIN product p on s.productkey = p.productkey
GROUP BY p.categoryname
ORDER BY p.categoryname
;

SELECT 
    PERCENTILE_CONT (0.5) WITHIN GROUP (ORDER BY (s.quantity*s.netprice*s.exchangerate)::NUMERIC) AS median
FROM sales s
WHERE
    s.orderdate between '2022-01-01' and '2023-12-31'
;

SELECT 
    p.categoryname AS Category,
    ROUND (PERCENTILE_CONT (0.5)  WITHIN GROUP (ORDER BY (CASE 
        WHEN s.orderdate between '2022-01-01' and '2022-12-31' 
            THEN(s.quantity*s.netprice*s.exchangerate) END))::NUMERIC, 2) AS y2022_median_sales,
    ROUND (PERCENTILE_CONT (0.5)  WITHIN GROUP (ORDER BY (CASE 
        WHEN s.orderdate between '2023-01-01' and '2023-12-31' 
            THEN(s.quantity*s.netprice*s.exchangerate) END))::NUMERIC, 2) AS y2023_median_sales
FROM sales s
LEFT JOIN product p on s.productkey = p.productkey
GROUP BY p.categoryname
ORDER BY p.categoryname
;