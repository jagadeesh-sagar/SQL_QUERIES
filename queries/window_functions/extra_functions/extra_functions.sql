-- 1. FIRST_VALUE() and LAST_VALUE()
-- What they do: Get the first or last value in a window.

with BoatRentalHistory AS (
SELECT b.boat_name,
       r.rental_date,
       r.total_cost,
       FIRST_VALUE(r.total_cost) OVER(
        PARTITION BY b.boat_id
        ORDER BY r.total_cost DESC
       ) as highest_rental_income,
       LAST_VALUE(r.total_cost) OVER(
        PARTITION BY b.boat_id
        ORDER BY r.total_cost DESC
        ROWS BETWEEN UNBOUNDED PRECEDING AND UNBOUNDED FOLLOWING
       )as lowest_rental_income
       from Rental r 
       LEFT JOIN Boat b on b.boat_id=r.boat_id
)

SELECT * FROM BoatRentalHistory;

-- 2. NTH_VALUE()
-- What it does: Get the Nth value in a window.

with SecondHigestRentalIcome AS(
SELECT b.boat_name,
       r.rental_date,
       r.total_cost,
        CASE    
            WHEN COUNT(r.rental_id) OVER(PARTITION BY b.boat_id)<2
            THEN FIRST_VALUE(r.total_cost) OVER(PARTITION BY r.boat_id ORDER BY r.total_cost DESC) 
            ELSE  NTH_VALUE(r.total_cost,2) over( PARTITION BY r.boat_id order by r.total_cost DESC
            ROWS between UNBOUNDED PRECEDING and UNBOUNDED FOLLOWING
        )
        End as second_high_rental
        from Boat b 
        LEFT JOIN Rental r on r.boat_id=b.boat_id
)
select * from SecondHigestRentalIcome;

-- 3. RANGE vs ROWS (Frame Specification)
-- ROWS BETWEEN - Physical rows
-- RANGE BETWEEN - Logical range based on values
-- Calculate 7-day rolling sum of rental income

-- SELECT 
--     rental_date,
--     total_cost,
--     SUM(total_cost) OVER (
--         ORDER BY rental_date
--         RANGE BETWEEN INTERVAL 7 DAY PRECEDING AND CURRENT ROW
--     ) AS last_7_days_income
-- FROM Rental;

SELECT
    r1.rental_date,
    r1.total_cost,
    (SELECT SUM(r2.total_cost)
     FROM Rental r2
     WHERE r2.rental_date <= r1.rental_date
       AND r2.rental_date >= DATE_SUB(r1.rental_date, INTERVAL 6 DAY) -- Using DATE_SUB
    ) AS last_7_days_income
FROM Rental r1;