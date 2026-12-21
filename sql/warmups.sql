-- 1 -Revenue by nation and year. Join orders → customer → nation, then sum o_totalprice grouped by n_name and year(o_orderdate). Show the top 10 rows by revenue.
SELECT 
    C.c_name,
    YEAR(O.o_orderdate) as year,
    SUM(O.o_totalprice) as revenue
FROM samples.tpch.orders O
JOIN samples.tpch.customer C
    ON O.o_custkey = C.c_custkey
JOIN samples.tpch.nation N
    ON C.c_nationkey = N.n_nationkey
GROUP BY ALL
ORDER BY revenue DESC
LIMIT 10

-- 2 - Top 3 customers per nation. Same joins. Rank customers by total spend inside each nation with ROW_NUMBER() OVER (PARTITION BY ...), then filter with QUALIFY. QUALIFY is worth learning because it replaces the subquery you'd usually write.
SELECT 
    C.c_name,
    N.n_name,
    SUM(O.o_totalprice) as revenue
FROM samples.tpch.orders O
JOIN samples.tpch.customer C
    ON O.o_custkey = C.c_custkey
JOIN samples.tpch.nation N
    ON C.c_nationkey = N.n_nationkey
GROUP BY ALL
QUALIFY ROW_NUMBER() OVER (PARTITION BY N.n_name ORDER BY revenue DESC) <= 3
ORDER BY N.n_name, revenue DESC

-- 3 - Late delivery rate by ship mode. In lineitem, a line is late when l_receiptdate > l_commitdate. Return the % late per l_shipmode. This is the same shape as the Olist delivery-delay metric in Week 6.
select
    l_shipmode,
    try_divide(
        sum(case when l_receiptdate > l_commitdate then 1 else 0 end),
        count(*)
    ) as pct_late    
from `samples`.`tpch`.`lineitem` 
group by l_shipmode;

-- 4 - Save all three in sql/warmups.sql in the repo, with a one-line comment above each query, then commit.