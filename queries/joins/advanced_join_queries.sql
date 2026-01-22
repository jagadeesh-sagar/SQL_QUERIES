-- ADVANCED QUESTIONS:

-- 21. Find boats that have never been rented

SELECT b.boat_name
FROM Boat b 
LEFT JOIN Rental r ON r.boat_id = b.boat_id
WHERE r.rental_id IS NULL;

SELECT b.boat_name
FROM Boat b
WHERE NOT EXISTS (
    SELECT 1 FROM Rental r WHERE r.boat_id = b.boat_id
);

-- 22. List sailors who have rented boats from multiple owners

SELECT s.sailor_name 
from Sailor s
LEFT JOIN Rental r on r.sailor_id= s.sailor_id
LEFT JOIN Boat b on b.boat_id=r.boat_id
LEFT JOIN Owner o on o.owner_id=b.owner_id
GROUP By s.sailor_id,s.sailor_name
having count( distinct o.owner_id) >1;

-- 23. Show owners who have boats in more than one marina

SELECT o.owner_name
from Owner o
LEFT JOIN Boat b on b.owner_id=o.owner_id
LEFT JOIN Boat_Marina bm on bm.boat_id=b.boat_id
GROUP by o.owner_id,o.owner_name
HAVING count(distinct bm.marina_id)>1;

-- 24. Find the most popular boat (most rentals) with owner and marina info

SELECT b.boat_name, o.owner_name, m.marina_name, COUNT(r.rental_id) AS rental_count
FROM Boat b 
LEFT JOIN Owner o ON o.owner_id = b.owner_id
LEFT JOIN Rental r ON r.boat_id = b.boat_id
LEFT JOIN Boat_Marina bm ON bm.boat_id = b.boat_id
LEFT JOIN Marina m ON m.marina_id = bm.marina_id
GROUP BY b.boat_id, b.boat_name, o.owner_name, m.marina_name
ORDER BY rental_count DESC
LIMIT 1;

-- 25. Display sailors who have only rented Yachts

SELECT s.sailor_name
FROM Sailor s 
LEFT JOIN Rental r ON r.sailor_id = s.sailor_id
LEFT JOIN Boat b ON b.boat_id = r.boat_id
GROUP BY s.sailor_id, s.sailor_name
HAVING COUNT(DISTINCT r.rental_id) = COUNT(DISTINCT CASE WHEN b.boat_type = 'Yacht' THEN r.rental_id END);

- CROSS JOIN

SELECT Boat.boat_name,Owner.owner_name
from Boat
cross join Owner;

-- /////////////////////////////////////////////////////////////////////


SELECT boat_name from Boat 
UNION
SELECT owner_name from Owner;

SELECT boat_name from Boat 
UNION all
SELECT owner_name from Owner;

-- ///////////////////////////////////////////////////////////

select Boat.boat_name
from Boat
where boat_id =(select boat_id from Rental r where r.rental_id=1);

-- //////////////////////////////////////////////////////////////////////////////////


select o.owner_name
from Owner o
where o.owner_id in (select owner_id from Boat b where b.capacity=20);