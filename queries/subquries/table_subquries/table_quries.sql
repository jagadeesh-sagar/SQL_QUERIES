SELECT boat_type,avg_cost
from
(SELECT boat_type ,AVG(price_per_hour) as avg_cost 
from Boat 
GROUP BY boat_type
 ) as boat_cost
 where avg_cost>10000;


SELECT AVG(age) as average_age
FROM
 (
SELECT s.sailor_name ,sum(r.total_cost)as total_spend ,s.age 
from Sailor s
INNER JOIN Rental r on r.sailor_id=s.sailor_id
GROUP BY s.sailor_id
ORDER BY total_spend Desc
LIMIT 3)
as top_sailors
;
  
SELECT boat_type,boat_count 
from (SELECT b.boat_type,COUNT(*) as boat_count
 FROM Boat b 
GROUP BY b.boat_type
)as boat_stats
where boat_count>2;

SELECT boat_type, COUNT(*) AS boat_count 
FROM Boat
GROUP BY boat_type
HAVING COUNT(*) > 2;

SELECT 
    CASE 
        WHEN rental_count > 0 THEN 'Rented'
        ELSE 'Never Rented'
    END AS rental_status,
    COUNT(*) AS boat_count
FROM (
    SELECT b.boat_id, COUNT(r.rental_id) AS rental_count
    FROM Boat b
    LEFT JOIN Rental r ON r.boat_id = b.boat_id
    GROUP BY b.boat_id
) AS boat_rentals
GROUP BY rental_status;


SELECT owner_name, boats_owned
FROM (
    SELECT o.owner_name, o.owner_id, COUNT(b.boat_id) AS boats_owned 
    FROM Owner o
    LEFT JOIN Boat b ON b.owner_id = o.owner_id
    GROUP BY o.owner_id, o.owner_name
) AS owner_stats
WHERE boats_owned > (
    SELECT AVG(boat_count)
    FROM (
        SELECT COUNT(*) AS boat_count
        FROM Boat
        GROUP BY owner_id
    ) AS avg_calc
);