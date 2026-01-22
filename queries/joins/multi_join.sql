
-- MULTIPLE JOINS QUESTIONS:

-- 11. Show rental details: sailor name, boat name, owner name, rental date, status

select Sailor.sailor_name,Boat.boat_name,Owner.owner_name,Rental.rental_date,Rental.status
from Rental
LEFT join Sailor on Sailor.sailor_id=Rental.sailor_id 
LEFT join Boat on Boat.boat_id=Rental.boat_id
LEFT JOIN Owner ON Boat.owner_id=Owner.owner_id;

-- 12. Display boats with owner city, marina name, and dock number

select b.boat_name,o.city,m.marina_name,bm.dock_number
from Boat b
LEFT JOIN Owner o on o.owner_id=b.owner_id
LEFT JOIN Boat_Marina bm on bm.boat_id=b.boat_id
Left join Marina m on m.marina_id=bm.marina_id;

-- 13. List all Expert sailors' rental history with boat names and total cost
select s.sailor_name,r.rental_date,boat_name,r.total_cost 
from Sailor s 
LEFT JOIN Rental r on r.sailor_id=s.sailor_id
LEFT JOIN Boat b on b.boat_id=r.boat_id
where s.experience_level='Expert';

-- 14. Find boats in Mumbai marinas with their owners and current rental status

select m.marina_name, b.boat_name,o.owner_name,r.status
from Marina m
LEFT JOIN Boat_Marina bm on bm.marina_id=m.marina_id
LEFT JOIN Boat b on b.boat_id=bm.boat_id
LEFT JOIN Rental r on r.boat_id=r.boat_id
LEFT JOIN Owner o on o.owner_id=b.owner_id
where m.location='Mumbai Harbor';