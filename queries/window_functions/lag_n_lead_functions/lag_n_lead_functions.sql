-- Q16. Compare each rental to the previous rental
-- Show: rental_date, total_cost, previous_cost, change
-- Use LAG(total_cost) OVER (ORDER BY rental_date)

with RentalTrends AS( 
    SELECT r.rental_date,r.total_cost,
    LAG(r.total_cost) over(order by r.rental_date) as previous_cost,
    r.total_cost-LAG(r.total_cost) over(ORDER BY r.rental_date) as cost_change
    from Rental r
 )
 select * from RentalTrends;


-- Q17. Show month-over-month growth in rental income
-- Group by month first, then use LAG
-- Hint: Use DATE_FORMAT or MONTH/YEAR
-- Show: month, monthly_income, previous_month_income, growth_percentage

with MonthlyIncome AS(
    SELECT 
            DATE_FORMAT(r.rental_date,'%y-%m') as MONTH,
            sum(r.total_cost) AS monthly_income
            from Rental r
            Group by DATE_FORMAT(rental_date,'%y-%m')
),
MonthlyTrends AS(
    SELECT MONTH,monthly_income,
    lag(monthly_income) over(ORDER BY MONTH) as previous_month_income
    FROM MonthlyIncome

 )

 select MONTH,monthly_income,previous_month_income,
     round(((monthly_income-previous_month_income)*100.0)/(previous_month_income),2) as growth
  from MonthlyTrends;


-- Q18. For each boat, show time between rentals
-- Show: boat_name, rental_date, previous_rental_date, days_between
-- Use LAG(rental_date) OVER (PARTITION BY boat_id ORDER BY rental_date)
-- Use DATEDIFF to calculate days


-- SELECT r.rental_date ,r.total_cost,
--     LAG(r.total_cost) OVER(PARTITION BY r.boat_id ) as rw
--     from Rental r ;

-- it works fine for postgressql,oracle
-- SELECT b.boat_name,r.rental_date,
--     LAG(r.rental_date) OVER(PARTITION BY r.boat_id ORDER BY r.rental_date) as previous_rental_date,
--     r.rental_date-LAG(r.rental_date) as days_between
--     FROM Rental r 
--     LEFT JOIN Boat b on b.boat_id=r.boat_id; 

-- -- For SQL Server, MySQL, or other databases supporting DATEDIFF

-- SELECT b.boat_name,r.rental_date,
--     LAG(r.rental_date) OVER(PARTITION BY r.boat_id ORDER BY r.rental_date) as previous_rental_date,
--     DATEDIFF(day,LAG(r.rental_date) OVER(PARTITION BY r.boat_id ORDER BY r.rental_date),r.rental_date) as days_between
--     FROM Rental r 
--     LEFT JOIN Boat b on b.boat_id=r.boat_id; 


SELECT b.boat_name, r.rental_date,
    LAG(r.rental_date) OVER(PARTITION BY r.boat_id ORDER BY r.rental_date) as previous_rental_date,
    DATEDIFF(r.rental_date, LAG(r.rental_date) OVER(PARTITION BY r.boat_id ORDER BY r.rental_date)) as days_between
FROM Rental r
LEFT JOIN Boat b on b.boat_id=r.boat_id;


-- Q19. Show each sailor's spending trend
-- Show: sailor_name, rental_date, amount, previous_amount, spending_trend
-- Use LAG and CASE to show 'Increasing', 'Decreasing', 'First'
-- Use PARTITION BY sailor_id


WITH SailorTrends AS(
SELECT s.sailor_name,r.rental_date,r.total_cost as amount,
LAG(r.total_cost) over(PARTITION BY s.sailor_id ORDER BY r.rental_date) AS previous_amount,

CASE
    WHEN LAG(r.total_cost) OVER(PARTITION BY s.sailor_id ORDER BY r.rental_date) IS NULL 
                    THEN 'First'  
    when r.total_cost-LAG(r.total_cost) OVER(PARTITION BY s.sailor_id ORDER BY rental_date) > 0 THEN 'increasing'
    when r.total_cost-LAG(r.total_cost) OVER(PARTITION BY s.sailor_id ORDER BY rental_date) < 0 THEN 'decreasing'
    ELSE 'Same' 
END as spending_trend

from Sailor s
LEFT JOIN Rental r on r.sailor_id=s.sailor_id
)

select * from SailorTrends;


-- Q20. Find sailors who increased spending on consecutive rentals
-- Use LAG to compare, filter WHERE current > previous
-- Show: sailor_name, rental_date, current_cost, previous_cost


with SailorRentalTrends AS( 
    SELECT s.sailor_name,r.rental_date,r.total_cost as current_cost,
    LAG(r.total_cost) OVER(PARTITION BY s.sailor_id ORDER BY r.rental_date) as previous_cost
 from Sailor s
 LEFT JOIN Rental r on r.sailor_id=s.sailor_id
 )

select * from SailorRentalTrends
where current_cost>previous_cost
;