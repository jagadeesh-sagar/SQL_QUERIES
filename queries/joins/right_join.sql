-- RIGHT JOIN QUESTIONS:

-- 9. Show all rentals with boat details (even if boat was deleted)

select Rental.rental_id,Boat.boat_name,Boat.boat_type,Boat.price_per_hour
from Boat
RIGHT JOIN Rental on Rental.boat_id=Boat.boat_id;

-- 10. List all marinas with boats docked (show marinas even without boats)

select Marina.marina_name ,Boat_Marina.dock_number,Boat_Marina.docked_since
from Boat_Marina
RIGHT JOIN Marina on Marina.marina_id=Boat_Marina.marina_id;
