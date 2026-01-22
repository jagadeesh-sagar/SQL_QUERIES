
-- LEFT JOIN QUESTIONS:
-- 5. Show all boats (including those without owners) with owner details
select Boat.boat_name ,Owner.owner_name ,Owner.phone,Owner.email,Owner.city 
from Boat 
LEFT JOIN Owner on Boat.owner_id=Owner.owner_id;

-- 6. List all sailors (including those who never rented) with their rental history

select Sailor.sailor_name ,Sailor.license_number
,Rental.rental_date,Rental.duration_hours,
Rental.total_cost,Rental.status 
from Sailor
LEFT JOIN Rental ON Rental.sailor_id=Sailor.sailor_id;

-- 7. Display all boats with total rentals count (including boats never rented)

select Boat.boat_name ,count(Rental.boat_id)  AS total_rentals
from Boat
LEFT JOIN Rental ON Rental.boat_id=Boat.boat_id
GROUP BY Boat.boat_id,Boat.boat_name;

-- 8. Show all owners with count of their boats (including owners with no boats)

select Owner.owner_name ,count(Boat.owner_id) AS boats_owned
from Owner
LEFT join Boat on Boat.owner_id =Owner.owner_id
GROUP BY Owner.owner_id,Owner.owner_name;
