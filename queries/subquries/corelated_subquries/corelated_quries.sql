SELECT b.boat_name ,b.boat_type ,b.price_per_hour
FROM Boat b
where b.price_per_hour=(SELECT max(b2.price_per_hour)
from Boat b2
where b2.boat_type=b.boat_type
);

select b.boat_name ,
(select COUNT(*) 
from Rental r
 where r.boat_id=b.boat_id) as rental_count 
from Boat b;  

select s.sailor_name ,
(select SUM(r.total_cost) 
from Rental r 
where r.sailor_id=s.sailor_id
 ) as total_spent
from Sailor s;

SELECT b1.boat_name, b1.boat_type,
       (SELECT COUNT(*) FROM Rental r WHERE r.boat_id = b1.boat_id) AS rentals
FROM Boat b1
WHERE (
    SELECT COUNT(*) FROM Rental r WHERE r.boat_id = b1.boat_id
) > (
    SELECT AVG(cnt)
    FROM (
        SELECT b2.boat_id, COUNT(*) AS cnt
        FROM Boat b2
        LEFT JOIN Rental r2 ON r2.boat_id = b2.boat_id
        WHERE b2.boat_type = b1.boat_type  -- Same type as outer boat
        GROUP BY b2.boat_id
    ) AS avg_calc
);

select o.owner_name,(select count(DISTINCT b.boat_id) 
from Boat b
join Rental r on r.boat_id=b.boat_id
where b.owner_id=o.owner_id and r.status='Active'
) as active_boats 
from Owner o;

(select o.owner_name,count(r.rental_id) as active_boats 
from Owner o
left join Boat b on b.owner_id=o.owner_id 
left join Rental r on r.boat_id=b.boat_id and r.status='Active'
GROUP BY o.owner_id,o.owner_name
);

