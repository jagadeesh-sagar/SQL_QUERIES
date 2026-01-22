-- AGGREGATE + JOIN QUESTIONS:


-- 15. Which owner has earned the most rental income? (sum of total_cost)

select o.owner_name ,sum(r.total_cost) AS earning
from Owner o 
LEFT JOIN Boat b on b.owner_id=o.owner_id
LEFT JOIN Rental r on r.boat_id=b.boat_id
GROUP by o.owner_id,o.owner_name 
order by earning desc
limit 1;

-- 16. Count how many rentals each boat has had

select b.boat_name,Count(r.boat_id) as counts
from Boat b
LEFT JOIN Rental r on r.boat_id=b.boat_id
GROUP by b.boat_id,b.boat_name;

-- 17. Find the average rental cost per boat type

select b.boat_type ,avg(r.total_cost) as average_rental_cost
from Boat b 
LEFT JOIN Rental r on r.boat_id=b.boat_id
GROUP BY b.boat_type;

-- 18. Which marina has the most boats docked?

select m.marina_name,count(bm.boat_id) as docked
from Marina m 
LEFT JOIN Boat_Marina bm on bm.marina_id=m.marina_id
GROUP BY m.marina_id
order by docked desc
limit 1;

-- 19. List sailors who have spent more than 15000 in total rentals

select s.sailor_name ,sum(r.total_cost) as cost
from Sailor s 
LEFT JOIN  Rental r ON r.sailor_id=s.sailor_id
GROUP by s.sailor_id
having cost>15000;

-- 20. Show boat types with their average price and total rental count

select b.boat_type ,avg(b.price_per_hour) as average_price,count(r.rental_id) as total_rentals
from Boat b 
LEFT JOIN Rental r ON r.boat_id=b.boat_id
GROUP BY b.boat_type;
