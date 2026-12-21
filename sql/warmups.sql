-- Q1: Top 10 nation-years by order revenue (o_totalprice)
SELECT 
    N.n_name AS nation,
    YEAR(O.o_orderdate) AS order_year,
    SUM(O.o_totalprice) AS revenue
FROM samples.tpch.orders O
JOIN samples.tpch.customer C
    ON O.o_custkey = C.c_custkey
JOIN samples.tpch.nation N
    ON C.c_nationkey = N.n_nationkey
GROUP BY ALL
ORDER BY revenue DESC
LIMIT 10;

-- Q2: Top 3 customers by total spend in each nation
SELECT 
    C.c_name AS customer,
    N.n_name AS nation,
    SUM(O.o_totalprice) AS revenue
FROM samples.tpch.orders O
JOIN samples.tpch.customer C
    ON O.o_custkey = C.c_custkey
JOIN samples.tpch.nation N
    ON C.c_nationkey = N.n_nationkey
GROUP BY C.c_name, N.n_name
QUALIFY ROW_NUMBER() OVER (PARTITION BY N.n_name ORDER BY revenue DESC) <= 3
ORDER BY N.n_name, revenue DESC;

-- Q3: Share of line items received after the committed date, by ship mode
SELECT
    l_shipmode AS ship_mode,
    ROUND(
        TRY_DIVIDE(
            COUNT_IF(l_receiptdate > l_commitdate),
            COUNT(*)
        )*100,
        2
    ) AS pct_late    
FROM samples.tpch.lineitem 
GROUP BY l_shipmode
ORDER BY pct_late DESC;