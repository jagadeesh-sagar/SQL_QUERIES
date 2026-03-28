
-- Q6. Show each boat with its type's average price
-- Show: boat_name, boat_type, price_per_hour, type_avg_price, difference
-- Use AVG() OVER (PARTITION BY boat_type)
-- This replaces your Q16 correlated subquery!

with AVGBoatPriceByType as(
    select b.boat_name,b.boat_type,b.price_per_hour,
        AVG(b.price_per_hour) over(partition by b.boat_type) as type_avg_price,
        b.price_per_hour-AVG(b.price_per_hour) over(partition by b.boat_type)as difference

    FROM Boat b
)
select * from AVGBoatPriceByType;


-- Q7. Show each rental with the total rentals for that boat
-- Show: rental_id, boat_name, rental_count_for_boat
-- Use COUNT() OVER (PARTITION BY boat_id)


with RentalHistory as (
    SELECT  r.rental_id ,b.boat_name ,
        count(r.rental_id) over (PARTITION BY r.boat_id) as rental_count_for_boat
        from Rental r 
        LEFT JOIN Boat b on b.boat_id=r.boat_id

)

select * from RentalHistory;


-- Q8. Show each sailor with their percentage of total spending
-- Show: sailor_name, their_spending, total_all_sailors, percentage
-- Use SUM() OVER () for total, SUM() OVER (PARTITION BY sailor_id) for individual


with SailorDetails as (
    SELECT s.sailor_name,
        sum(r.total_cost) over () as total_all_sailors,
        sum(r.total_cost) OVER(PARTITION BY r.sailor_id) as total_spending
        from Rental r  
        LEFT JOIN Sailor s on s.sailor_id=r.sailor_id 
) 

SELECT DISTINCT sailor_name,total_spending,
total_all_sailors,(cast(total_spending as DECIMAL)/total_all_sailors*100 )as percentage 

 from SailorDetails;

-- /////// avoid using distinct while using rank . becoz the intent of using ranks is to avoid joinig and distinct is like joining(above code)
WITH SailorSpending AS (
    SELECT s.sailor_id,
           s.sailor_name,
           COALESCE(SUM(r.total_cost), 0) AS total_spending
    FROM Sailor s
    LEFT JOIN Rental r ON r.sailor_id = s.sailor_id
    GROUP BY s.sailor_id, s.sailor_name
)
SELECT sailor_name,
       total_spending,
       SUM(total_spending) OVER () AS total_all_sailors,
       ROUND((total_spending * 100.0 / SUM(total_spending) OVER ()), 2) AS percentage
FROM SailorSpending
ORDER BY total_spending DESC;

-- ////////////////////////
WITH SailorSpending AS (
    SELECT s.sailor_id,
           s.sailor_name,
           COALESCE(SUM(r.total_cost), 0) AS total_spending
    FROM Sailor s
    LEFT JOIN Rental r ON r.sailor_id = s.sailor_id
    GROUP BY s.sailor_id, s.sailor_name
),
Totals AS (
    SELECT SUM(total_spending) AS total_all_sailors
    FROM SailorSpending
)
SELECT ss.sailor_name,
       ss.total_spending,
       t.total_all_sailors,
       ROUND((ss.total_spending * 100.0 / t.total_all_sailors), 2) AS percentage
FROM SailorSpending ss
CROSS JOIN Totals t
ORDER BY ss.total_spending DESC;


-- Q9. Show each boat type with count and percentage of total boats
-- Show: boat_type, type_count, total_boats, percentage
-- Use COUNT() OVER (PARTITION BY boat_type) and COUNT() OVER ()


WITH BoatDetailsByType AS(
SELECT b.boat_type,
    count(b.boat_id) over() as total_boats,
    count(b.boat_id) OVER(PARTITION BY b.boat_type) as type_count
    from Boat b 
)

SELECT DISTINCT boat_type,type_count,total_boats,
    (cast(type_count as DECIMAL)/total_boats*100) AS percentage_of_total_boats
    from BoatDetailsByType;


-- Q10. For each rental, show the boat's average rental cost
-- Show: rental_id, boat_name, this_rental_cost, boat_avg_cost
-- Use AVG() OVER (PARTITION BY boat_id)

SELECT r.rental_id,b.boat_name,r.total_cost,
    AVG(r.total_cost) OVER(PARTITION BY r.boat_id) as boat_avg_cost
    from Rental r 
    LEFT JOIN Boat b on b.boat_id=r.boat_id




