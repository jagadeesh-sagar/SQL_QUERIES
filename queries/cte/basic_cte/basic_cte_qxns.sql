-- Q1. Find boats priced above the average price

with averagePrice as ( 
    SELECT AVG(price_per_hour) average_price from Boat
)

SELECT b.boat_name,b.price_per_hour
from Boat b 
cross JOIN averagePrice ap
where b.price_per_hour>ap.average_price;

-- SELECT b.boat_name,b.price_per_hour
-- from Boat b ,averagePrice ap
-- where b.price_per_hour>ap.average_price;

-- SELECT b.boat_name, b.price_per_hour
-- FROM Boat b
-- WHERE b.price_per_hour > (SELECT average_price FROM averagePrice);

-- WITH AveragePrice AS ( 
--     SELECT AVG(price_per_hour) AS average_price 
--     FROM Boat
-- )
-- SELECT b.boat_name, b.price_per_hour
-- FROM Boat b, AveragePrice ap  -- ← Comma instead of CROSS JOIN
-- WHERE b.price_per_hour > ap.average_price;

-- ///////////////////////////////////////////////////

-- Q2. List sailors who have made rentals

with SailorsWithRentals AS (     
    SELECT sailor_id from Rental
)

SELECT s.sailor_id,s.sailor_name 
from Sailor s
where s.sailor_id in (SELECT sailor_id from SailorsWithRentals);

with TypeStats as(  
    SELECT b.boat_type,avg(b.price_per_hour) as avg_price from Boat b 
    GROUP BY b.boat_type
)
 select boat_type,avg_price 
from TypeStats
where avg_price>3000
 ;

-- Q3. Show boat types with their average price, only types with avg > 3000

 with BoatCounts AS
( 
    SELECT o.owner_name,b.owner_id ,count(b.boat_id) as boats_count
    from Boat b 
    LEFT JOIN Owner o ON o.owner_id=b.owner_id
    GROUP BY b.owner_id,o.owner_name
 ) 

SELECT owner_name,owner_id ,boats_count 
from BoatCounts
where boats_count>1;

-- Q4. Find owners who own multiple boats

with MumbaiOwnerIds AS
(
SELECT o.owner_id
from Owner o 
where o.city='Mumbai'
)

-- Q5. List boats from owners in Mumbai

SELECT b.boat_id,b.boat_name 
FROM Boat b 
where b.owner_id in (SELECT * from MumbaiOwnerIds);


-- ////////////////////////////////////////////////////

-- Q6. Show boats that earned more than their owner's average
-- Use 2 CTEs: BoatEarnings and OwnerAverages
-- This is Q32 from before - now make it cleaner with CTEs!

with BoatEarnings as( 
    SELECT b.boat_name ,b.owner_id,sum(r.total_cost) as total_earnings
    from Boat b 
    LEFT JOIN Rental r on r.boat_id=b.boat_id
    GROUP BY b.boat_name,b.owner_id
),
 OwnerAverages as (
    select owner_id ,avg(total_earnings) as OwnerAverages_income
    from BoatEarnings
    GROUP by owner_id
)

select boat_name 
from BoatEarnings be
join OwnerAverages oa on oa.owner_id=be.owner_id
where be.total_earnings>oa.OwnerAverages_income;

-- Q7. Find the most popular boat type (most rentals) with details
-- Use 2 CTEs: TypeRentalCounts and MaxRentalType

with TypeRentalCounts as (
SELECT b.boat_type,count(r.rental_id) as total_count
from Boat b 
LEFT JOIN Rental r on r.boat_id=b.boat_id
GROUP BY b.boat_type
),

MaxRentalType as (
    SELECT boat_type,total_count
    from  TypeRentalCounts
    ORDER BY total_count DESC 
    limit 1
)

SELECT mt.boat_type,mt.total_count
from MaxRentalType mt
;

-- Q8. Show sailors who spent more than average
-- Use 2 CTEs: SailorSpending and AvgSpending

with SailorSpending as(
    SELECT s.sailor_name,s.sailor_id,sum(r.total_cost) as sailor_income
    from Sailor s
    LEFT JOIN Rental r on r.sailor_id=s.sailor_id
    GROUP BY s.sailor_id
),

AvgSpending as(
    SELECT avg(sailor_income) as avg_income
    FROM SailorSpending
)

SELECT s.sailor_name,s.sailor_id 
FROM SailorSpending s,AvgSpending av
WHERE s.sailor_income>av.avg_income;

-- Q9. Find boats at Gateway Marina that have been rented
-- Use 3 CTEs: GatewayBoats, RentedBoats, Result

with GatewayBoats as(
    select b.boat_name ,b.boat_id
    from Boat b 
    LEFT join Boat_Marina bm on bm.boat_id=b.boat_id
    LEFT JOIN Marina m on m.marina_id=bm.marina_id
    where m.marina_name='Gateway Marina'
),
 RentedBoats as (
    SELECT gb.boat_id
    from GatewayBoats gb 
    join Rental r on gb.boat_id=r.boat_id
 ),
 Result as ( 
    SELECT b.boat_name 
    FROM Boat b
    JOIN RentedBoats rb on rb.boat_id=b.boat_id
  )

 select boat_name from Result;

-- Q10. Show owners with their boat count and total boat earnings
-- Use 2 CTEs: BoatEarnings and OwnerStats

WITH BoatEarnings AS (
    SELECT b.owner_id, 
           b.boat_id, 
           COALESCE(SUM(r.total_cost), 0) AS total_earnings
    FROM Boat b 
    LEFT JOIN Rental r ON r.boat_id = b.boat_id  -- ← LEFT JOIN
    GROUP BY b.owner_id, b.boat_id
),
OwnerStats AS (
    SELECT be.owner_id,
           COUNT(be.boat_id) AS boats_count,
           SUM(be.total_earnings) AS total_earnings  -- ← Add total earnings
    FROM BoatEarnings be
    GROUP BY be.owner_id
)
SELECT o.owner_name,           -- ← Get name from Owner table
       os.boats_count,
       os.total_earnings
FROM OwnerStats os
JOIN Owner o ON o.owner_id = os.owner_id;  -- ← Join Owner table
