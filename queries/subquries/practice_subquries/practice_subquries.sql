SELECT b.boat_name FROM 
Boat b
WHERE b.owner_id in( SELECT owner_id FROM
(
SELECT o.owner_id,o.owner_name,count(b.boat_id) as boats_owned
from Owner o 
LEFT JOIN Boat b on o.owner_id=b.owner_id
GROUP BY o.owner_id
ORDER BY boats_owned DESC
LIMIT 1
) as max_boats);


SELECT s.sailor_name 
from Sailor s
where
(select sum(r.total_cost) from Rental r 
where r.sailor_id=s.sailor_id 
) 
>
(select avg(total_spent_per_sailor) 
from
(
SELECT sum(r1.total_cost) as total_spent_per_sailor 
from Rental r1
GROUP by r1.sailor_id
 ) as AllSailorsSpendings
 );


SELECT boat_type from(
SELECT b.boat_type,count(r.rental_id) as count_boat_type from Boat b 
LEFT JOIN Rental r on r.boat_id=b.boat_id
GROUP BY b.boat_type
ORDER BY count_boat_type DESC
LIMIT 1
) as popular_boat;


SELECT b.boat_name 
from Boat b 
where b.price_per_hour>
(SELECT max(b1.price_per_hour) 
from Boat b1 
where b1.boat_type='Speedboat');


-- 5th question i tried but i dont " case queries"

select m.marina_name
 from Marina m 
LEFT JOIN Boat_Marina bm on bm.marina_id=m.marina_id
where not EXISTS (
select 1 from Rental r 
where r.boat_id=bm.boat_id 
);

select m.marina_name
 from Marina m 
LEFT JOIN Boat_Marina bm on bm.marina_id=m.marina_id
where EXISTS (
select 1 from Rental r 
where r.boat_id=bm.boat_id and bm.marina_id=m.marina_id

);

-- correct answer
SELECT m.marina_name,
       CASE
           WHEN EXISTS (
               SELECT 1 
               FROM Boat_Marina bm
               INNER JOIN Boat b ON b.boat_id = bm.boat_id
               WHERE bm.marina_id = m.marina_id
                 AND NOT EXISTS (
                     SELECT 1 FROM Rental r 
                     WHERE r.boat_id = b.boat_id
                 )
           ) THEN 'YES'
           ELSE 'NO'
       END AS has_unrented_boats
FROM Marina m;