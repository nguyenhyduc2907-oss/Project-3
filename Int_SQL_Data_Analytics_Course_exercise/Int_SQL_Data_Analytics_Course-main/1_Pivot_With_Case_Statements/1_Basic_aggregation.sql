SELECT 
    sales.orderdate,
    count (distinct case when customer.continent = 'Europe' then sales.customerkey end) as eu_customers,
    count (distinct case when customer.continent = 'North America' then sales.customerkey end) as na_customers,
    count (distinct case when customer.continent = 'Australia' then sales.customerkey end) as au_customers
FROM sales 
LEFT JOIN customer on sales.customerkey = customer.customerkey
WHERE orderdate between '2023-01-01' and '2023-12-31'
GROUP BY orderdate
ORDER BY orderdate ASC
;

SELECT 
    p.categoryname,
    ROUND (SUM (s.quantity*s.netprice*s.exchangerate)::numeric, 2) as net_revenue
FROM sales s
LEFT JOIN product p on s.productkey = p.productkey
GROUP BY p.categoryname
ORDER BY p.categoryname ASC
LIMIT 10
;

SELECT 
    p.categoryname,
    ROUND (SUM (CASE WHEN s.orderdate between '2022-01-01' and '2022-12-31' then (s.quantity*s.netprice*s.exchangerate)::numeric end), 2) as net_revenue_2022,
    ROUND (SUM (CASE WHEN s.orderdate between '2023-01-01' and '2023-12-31' then (s.quantity*s.netprice*s.exchangerate)::numeric end), 2) as net_revenue_2023
FROM sales s
LEFT JOIN product p on s.productkey = p.productkey
GROUP BY p.categoryname
ORDER BY p.categoryname ASC
LIMIT 10
;