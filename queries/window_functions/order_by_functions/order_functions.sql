
-- Q11. Show cumulative rental income by date
-- Show: rental_date, daily_income, cumulative_income
-- Use SUM() OVER (ORDER BY rental_date)
-- This shows "total income so far"

with RentalHistory AS ( 
    SELECT r.rental_date,r.total_cost as daily_income,
        sum(r.total_cost) OVER(ORDER BY r.rental_date) as cummulative_income
        from Rental r 
 )

-- Q12. Show running count of rentals over time
-- Show: rental_date, rental_id, rental_number
-- Use ROW_NUMBER() OVER (ORDER BY rental_date)

SELECT * from RentalHistory;

with RentalCount as (  
    select r.rental_date,r.rental_id,
        ROW_NUMBER() OVER(ORDER BY r.rental_date)
        from Rental r
)
-- Q13. Show cumulative rentals per boat over time
-- Show: boat_name, rental_date, rental_number_for_this_boat
-- Use ROW_NUMBER() OVER (PARTITION BY boat_id ORDER BY rental_date)

select * from RentalCount;

with CumulativeRentals AS( 
    SELECT b.boat_name,r.rental_date,
        ROW_NUMBER() OVER(PARTITION BY r.boat_id ORDER BY r.rental_date) as rental_number_for_this_boat
        from Rental r 
        LEFT JOIN Boat b on b.boat_id=r.boat_id
)
-- Q14. Calculate running average of rental costs
-- Show: rental_date, total_cost, running_average
-- Use AVG() OVER (ORDER BY rental_date)

SELECT * FROM CumulativeRentals;

with AverageRental AS (
    SELECT r.rental_date,r.total_cost,
        avg(r.total_cost) OVER(ORDER BY r.rental_date) as running_average
        from Rental r   
 )

SELECT * FROM AverageRental;

-- Q15. Show cumulative earnings per owner over time
-- Show: owner_name, rental_date, this_rental, owner_cumulative_earnings
-- Hint: Join Owner -> Boat -> Rental
-- Use SUM() OVER (PARTITION BY owner_id ORDER BY rental_date)

SELECT o.owner_name,r.rental_date,r.total_cost,
        sum(r.total_cost) over(partition by o.owner_id order by r.rental_date) as owner_cumulative_earnings
        from Owner o 
        LEFT JOIN Boat b on b.owner_id=o.owner_id
        LEFT JOIN Rental r on r.boat_id=b.boat_id;

