-- -                                             INNER JOIN

-- 1. List all boats with their owner names and contact information
-- INNER JOIN IGNORES UNMATCHED ROWS

select Boat.boat_name ,Owner.owner_name ,Owner.phone,Owner.email,Owner.city 
from Boat 
INNER JOIN Owner on Boat.owner_id=Owner.owner_id;

-- select Boat.boat_name ,Owner.owner_name ,Owner.phone,Owner.email,Owner.city from Boat LEFT JOIN Owner on Boat.owner_id=Owner.owner_id;

-- 2. Show all completed rentals with boat names and sailor names

select Boat.boat_name ,Sailor.sailor_name 
from Rental
INNER JOIN Boat on Boat.boat_id=Rental.boat_id 
INNER JOIN Sailor ON  Sailor.sailor_id=Rental.sailor_id
where Rental.status= "Completed";

-- 3. Find boats docked at marinas with their marina names and locations

select Boat.boat_name ,Marina.marina_name, Marina.location
from Boat_Marina 
INNER JOIN Boat on Boat.boat_id=Boat_Marina.boat_id 
INNER JOIN Marina on Marina.marina_id=Boat_Marina.marina_id ;

-- 4. Display all active rentals with boat type, sailor name, and experience level

select Boat.boat_id ,Sailor.sailor_name,Sailor.experience_level 
from Rental
INNER JOIN Boat on Boat.boat_id=Rental.boat_id
INNER JOIN Sailor on Sailor.sailor_id=Rental.sailor_id
where Rental.status="Active";

