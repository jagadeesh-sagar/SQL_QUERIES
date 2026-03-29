-- Q21. Create a "rental leaderboard"
-- Show: sailor_name, total_spent, rank, percentile
-- Use RANK() for rank, NTILE(4) for quartiles
-- Order by total spending

with Rental_leaderboard AS (
    SELECT s.sailor_name,
    sum(r.total_cost) as total_spent
    from Sailor s
    LEFT JOIN Rental r on r.sailor_id=s.sailor_id
    Group by s.sailor_id
 ),
 rank_board as (
    select sailor_name,total_spent,
        DENSE_RANK() over(ORDER BY total_spent DESC) as highest_spend,
        NTILE(4) over(order by total_spent Desc) as percentile
    from Rental_leaderboard
 )

 SELECT * from rank_board;

-- how to avoid of using distinct (when we not use group by)
-- it is good to use "Group by" or below code becoz "Distict" create un expected behavoiur
with Rental_leaderboard AS (
    SELECT s.sailor_name,s.sailor_id,
    sum(r.total_cost) over(PARTITION BY s.sailor_id) as total_spent,
    ROW_NUMBER() over(PARTITION by s.sailor_id order by r.sailor_id) as rn
    from Sailor s
    LEFT JOIN Rental r on r.sailor_id=s.sailor_id
 ),
 unique_sailor as(
    select sailor_name,
    total_spent
    from Rental_leaderboard
    where rn=1
 ),
 rank_board as (
    select sailor_name,total_spent,
        DENSE_RANK() over(ORDER BY total_spent DESC) as highest_spend,
        NTILE(4) over(order by total_spent Desc) as percentile
    from unique_sailor
 )

 SELECT * from rank_board;


-- Q22. Find boats performing above their type's median
-- Show: boat_name, boat_type, earnings, type_median
-- Use PERCENTILE_CONT or calculate median with NTILE
-- Advanced: Median requires creative window function use!

with BoatEarnings AS(
select b.boat_name,b.boat_type,b.boat_id,
    sum(r.total_cost) as total_earnings
    FROM Boat b
    LEFT join Rental r on r.boat_id=b.boat_id
    group by b.boat_id,b.boat_name,b.boat_type
    ),
median_type as ( 
    select boat_name,boat_type,total_earnings,
    PERCENTILE_CONT(0.5) 
    within group (order by total_earnings)
    over(partition by boat_type) as bgt
    from BoatEarnings
 )

select  boat_name,boat_type,total_earnings,bgt
 from median_type
 where total_earnings>bgt
 ;


-- # using ntile will not give proper results
-- percentile_disc>percentile_cont>ntile

with BoatEarnings AS(
select b.boat_name,b.boat_type,b.boat_id,
    sum(r.total_cost) as total_earnings
    FROM Boat b
    LEFT join Rental r on r.boat_id=b.boat_id
    group by b.boat_id,b.boat_name,b.boat_type
    ),
median_type as ( 
    select boat_name,boat_type,total_earnings,
    NTILE(2) over(partition by boat_type order by total_earnings) as bgt
    from BoatEarnings
 )

select  boat_name,boat_type,total_earnings,bgt
 from median_type
 where bgt=2
 ;

-- Q23. Show "best month" for each boat
-- For each boat, find the month with highest rental income
-- Use window functions to calculate monthly totals, then rank
-- Show: boat_name, month, monthly_income, rank_for_boat

with month AS ( 
    select b.boat_name ,r.total_cost,
    DATE_FORMAT(r.rental_date,'%Y-%m') as m 
    from Boat b
    LEFT join Rental r on r.boat_id=b.boat_id
    WHERE r.rental_date IS NOT NULL
 ),
 MonthlyIncome as(
    select boat_name,m,
    sum(total_cost)  as monthly_income
    from month
    group by boat_name,m
    
 ),
 BestMonth as (
    select boat_name,m,monthly_income,
    DENSE_RANK() over(partition by boat_name order by monthly_income Desc) as rank_month
    from MonthlyIncome
 )
select * from BestMonth
where rank_month=1
;

-- Q24. Calculate moving average of rental prices (3-rental window)
-- Show: rental_date, total_cost, moving_avg_last_3
-- Use AVG() OVER (ORDER BY rental_date ROWS BETWEEN 2 PRECEDING AND CURRENT ROW)
-- This is FRAME specification (advanced!)


select r.rental_date,r.total_cost ,
    avg(r.total_cost) over (Order by rental_date ROWS between 2 PRECEDING AND CURRENT ROW) as moving_avg_last_3
    from Rental r ;


-- Q25. Create a complete performance dashboard for boats
-- Show: boat_name, total_rentals, total_earnings, 
--       rank_by_earnings, percentile, avg_per_rental,
--       earnings_vs_type_avg, percentage_of_all_earnings
-- Use multiple window functions in one query!

with BoatDetails as(
select b.boat_name,b.boat_type,
    count(r.boat_id) over(partition by b.boat_id) as total_rentals,
    sum(r.total_cost) over(partition by b.boat_id) as total_earnings,
    sum(r.total_cost) over() as boats_rental_income,
    avg(r.total_cost) over(partition by b.boat_id) as avg_earnings

    from Boat b 
    LEFT Join Rental r on r.boat_id=b.boat_id
    where r.rental_date is not NULL
),
BoatTrends as (
    select boat_name,boat_type,total_earnings,total_rentals,avg_earnings,boats_rental_income,
        DENSE_RANK() over(order by total_earnings DESC) as rank_by_earnings,
        total_earnings-avg(total_earnings) over(partition by boat_type) as earnings_vs_type_avg,
            PERCENT_RANK()over (order by total_earnings) as percent_ranking,
        (cast(total_earnings as DECIMAL)/boats_rental_income*100.0) as percentage_of_all_earnings

    FROM BoatDetails
    group by boat_name
)
select * from BoatTrends;


-- /////////////////// this is chatgpt ans////////////////
WITH BoatAgg AS (
    SELECT 
        b.boat_id,
        b.boat_name,
        b.boat_type,
        COUNT(r.boat_id) AS total_rentals,
        SUM(r.total_cost) AS total_earnings
    FROM Boat b
    LEFT JOIN Rental r 
        ON r.boat_id = b.boat_id
    WHERE r.rental_date IS NOT NULL
    GROUP BY b.boat_id, b.boat_name, b.boat_type
),

BoatTrends AS (
    SELECT 
        boat_name,
        boat_type,
        total_rentals,
        total_earnings,

        -- rank by earnings
        DENSE_RANK() OVER (ORDER BY total_earnings DESC) AS rank_by_earnings,

        -- percentile ranking
        PERCENT_RANK() OVER (ORDER BY total_earnings) AS percentile,

        -- avg per rental
        (total_earnings / NULLIF(total_rentals, 0)) AS avg_per_rental,

        -- compare with type average
        total_earnings - AVG(total_earnings) OVER (PARTITION BY boat_type) 
            AS earnings_vs_type_avg,

        -- percentage contribution
        (total_earnings * 100.0 / SUM(total_earnings) OVER ()) 
            AS percentage_of_all_earnings

    FROM BoatAgg
)

SELECT * 
FROM BoatTrends;


