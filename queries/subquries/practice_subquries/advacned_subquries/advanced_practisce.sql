SELECT s.sailor_name
from Sailor s 
where (
    SELECT count(distinct bm.marina_id) from Rental r 
    JOIN Boat_Marina bm on bm.boat_id=r.boat_id
    WHERE r.sailor_id=s.sailor_id 
 )>=3;

-- bettter than subquery
SELECT s.sailor_id ,count(DISTINCT bm.marina_id) as Marinas_count
from Sailor s 
LEFT JOIN Rental r on r.sailor_id=s.sailor_id
LEFT JOIN Boat_Marina bm on bm.boat_id=r.boat_id
GROUP BY s.sailor_id
HAVING Marinas_count>=3
;

-- SELECT b.boat_name,b.boat_id
-- from Boat b 
-- where 
-- (
-- SELECT sum(r.total_cost) 
-- from Rental r
-- WHERE r.boat_id=b.boat_id
-- )
-- >

-- (select avg(sum(r1.total_cost)) as boat_total
-- from Boat b1
-- join Rental r1 on r1.boat_id=b1.boat_id
-- where b1.owner_id=b.owner_id
-- Group by b1.boat_id
-- );

