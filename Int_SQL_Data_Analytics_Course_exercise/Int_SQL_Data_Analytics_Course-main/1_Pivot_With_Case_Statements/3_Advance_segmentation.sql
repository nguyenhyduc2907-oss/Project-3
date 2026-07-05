WITH median_value AS
(
    SELECT 
        PERCENTILE_CONT (0.5) WITHIN GROUP (
            ORDER BY (s.quantity*s.netprice*s.exchangerate)
        )::NUMERIC AS Median
    FROM sales s
    WHERE 
        s.orderdate between '2022-01-01' and '2023-12-31'
)

SELECT
    p.categoryname,
    ROUND (SUM (CASE WHEN (s.quantity*s.netprice*s.exchangerate)<mv.Median
            and s.orderdate between '2022-01-01' and '2022-12-31' then 
                (s.quantity*s.netprice*s.exchangerate)::NUMERIC end), 2) as low_net_revenue_2022,
    ROUND (SUM (CASE WHEN (s.quantity*s.netprice*s.exchangerate)>mv.Median
            and s.orderdate between '2022-01-01' and '2022-12-31' then 
        (s.quantity*s.netprice*s.exchangerate)::NUMERIC end), 2) as high_net_revenue_2022,
    ROUND (SUM (CASE WHEN (s.quantity*s.netprice*s.exchangerate)<mv.Median 
            and s.orderdate between '2023-01-01' and '2023-12-31'then 
        (s.quantity*s.netprice*s.exchangerate)::NUMERIC end), 2) as low_net_revenue_2023,  
    ROUND (SUM (CASE WHEN (s.quantity*s.netprice*s.exchangerate)>mv.Median 
            and s.orderdate between '2023-01-01' and '2023-12-31' then 
        (s.quantity*s.netprice*s.exchangerate)::NUMERIC end), 2) as high_net_revenue_2023    
FROM 
    sales s
    LEFT JOIN product p on s.productkey = p.productkey,
    median_value mv
GROUP BY p.categoryname
ORDER BY p.categoryname
;



WITH category_median as
(
    SELECT 
        p.categoryname,
        ROUND (PERCENTILE_CONT (0.5) WITHIN GROUP (
            ORDER BY (s.quantity*s.netprice*s.exchangerate)
        )::NUMERIC, 2) AS Median
    FROM sales s
    LEFT JOIN product p on s.productkey = p.productkey
    WHERE s.orderdate between '2022-01-01' AND '2023-12-31'
    GROUP BY p.categoryname
)

SELECT
    p.categoryname,
    AVG (cm.Median) as median,
    ROUND (SUM (CASE WHEN (s.quantity*s.netprice*s.exchangerate)<cm.Median
            and s.orderdate between '2022-01-01' and '2022-12-31' then 
                (s.quantity*s.netprice*s.exchangerate)::NUMERIC end), 2) as low_net_revenue_2022,
    ROUND (SUM (CASE WHEN (s.quantity*s.netprice*s.exchangerate)>cm.Median
            and s.orderdate between '2022-01-01' and '2022-12-31' then 
        (s.quantity*s.netprice*s.exchangerate)::NUMERIC end), 2) as high_net_revenue_2022,
    ROUND (SUM (CASE WHEN (s.quantity*s.netprice*s.exchangerate)<cm.Median 
            and s.orderdate between '2023-01-01' and '2023-12-31'then 
        (s.quantity*s.netprice*s.exchangerate)::NUMERIC end), 2) as low_net_revenue_2023,  
    ROUND (SUM (CASE WHEN (s.quantity*s.netprice*s.exchangerate)>cm.Median 
            and s.orderdate between '2023-01-01' and '2023-12-31' then 
        (s.quantity*s.netprice*s.exchangerate)::NUMERIC end), 2) as high_net_revenue_2023    
FROM 
    sales s
    LEFT JOIN product p on s.productkey = p.productkey
    LEFT JOIN category_median cm on p.categoryname = cm.categoryname
GROUP BY p.categoryname
ORDER BY p.categoryname
;



 WITH percentiles AS
 (
    SELECT
        ROUND (PERCENTILE_CONT (0.25) WITHIN GROUP (ORDER BY (s.quantity*s.netprice*s.exchangerate))::NUMERIC, 2) AS median_25th,
        ROUND (PERCENTILE_CONT (0.75) WITHIN GROUP (ORDER BY (s.quantity*s.netprice*s.exchangerate))::NUMERIC, 2) AS median_75th
    FROM 
        sales s
    WHERE 
        s.orderdate between '2022-01-01' AND '2023-12-31'
 ) 

 SELECT 
    p.categoryname as Category,
    CASE 
        WHEN (s.quantity*s.netprice*s.exchangerate) < pc.median_25th then '3 - Low'
        WHEN (s.quantity*s.netprice*s.exchangerate) >= pc.median_75th then '1 - High'
        ELSE '2 - Median'
    END AS revenue_tier,
    ROUND (SUM (s.quantity*s.netprice*s.exchangerate)::NUMERIC, 2) AS total_revenue
FROM 
    sales s
    LEFT JOIN product p ON s.productkey = p.productkey,
    percentiles pc
GROUP BY   
    Category,
    revenue_tier
ORDER BY 
    Category ASC,
    revenue_tier ASC
;


WITH category_percentile AS
(
    SELECT 
        p.categoryname,
        ROUND (PERCENTILE_CONT (0.25) WITHIN GROUP (ORDER BY (s.quantity*s.netprice*s.exchangerate))::NUMERIC, 2) AS median_25th,
        ROUND (PERCENTILE_CONT (0.75) WITHIN GROUP (ORDER BY (s.quantity*s.netprice*s.exchangerate))::NUMERIC, 2) AS median_75th
    FROM 
        sales s
        LEFT JOIN product p on s.productkey = p.productkey
    WHERE s.orderdate between '2022-01-01' AND '2023-12-31'
    GROUP BY p.categoryname
)

SELECT
    p.categoryname as Category,
    cp.median_25th as q1_threshold,
    cp.median_75th as q3_threshold,
    CASE 
        WHEN (s.quantity*s.netprice*s.exchangerate) < cp.median_25th then '3 - Low'
        WHEN (s.quantity*s.netprice*s.exchangerate) >= cp.median_75th then '1 - High'
        ELSE '2 - Median'
    END AS revenue_tier,
    ROUND (SUM (s.quantity*s.netprice*s.exchangerate)::NUMERIC, 2) as total_revenue
    
FROM
    sales s
    LEFT JOIN product p on s.productkey = p.productkey
    LEFT JOIN category_percentile cp on cp.categoryname = p.categoryname
GROUP BY
    p.categoryname,
    q1_threshold,
    q3_threshold,
    revenue_tier
ORDER BY
    Category,
    revenue_tier
;