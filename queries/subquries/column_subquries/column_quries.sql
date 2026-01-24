select b.boat_name
FROM Boat b 
where b.owner_id in (SELECT owner_id from Owner WHERE city in ('Goa', 'Kochi', 'Chennai'));


SELECT s.sailor_name 
from Sailor s
where s.sailor_id in 
(SELECT r.sailor_id from Rental r where r.boat_id IN
(SELECT boat_id from Boat WHERE price_per_hour > 5000));

SELECT s.sailor_name 
FROM Sailor s
WHERE s.sailor_id IN (
    SELECT r.sailor_id 
    FROM Rental r
    JOIN Boat b ON b.boat_id = r.boat_id
    WHERE b.price_per_hour > 5000
);

SELECT b.boat_name ,b.boat_id
FROM Boat b 
where b.boat_id NOT IN (SELECT r.boat_id from Rental r where r.boat_id IS NOT NULL );


SELECT m.marina_name 
FROM Marina m
where m.marina_id NOT IN
 (SELECT bm.marina_id FROM Boat_Marina bm where bm.boat_id in
 (SELECT b.boat_id from Boat b WHERE b.owner_id IN
 (SELECT o.owner_id from Owner o where o.city='Mumbai'))
 );


SELECT m.marina_name 
FROM Marina m
where m.marina_id NOT IN
 (SELECT bm.marina_id
 FROM Boat_Marina bm
INNER JOIN Boat b on b.boat_id=bm.boat_id
INNER JOIN Owner o on o.owner_id=b.owner_id
where o.city='Mumbai'
 );


SELECT s.sailor_name ,s.sailor_id
from Sailor s
where s.sailor_id IN(
    SELECT r.sailor_id from Rental r
    WHERE r.boat_id in 
    (SELECT b.boat_id 
    FROM Boat b
    where b.boat_type='Yacht')
)
    AND 
    s.sailor_id IN(
    ( SELECT r.sailor_id from Rental r
    WHERE r.boat_id in 
    (SELECT b.boat_id 
    FROM Boat b
    where b.boat_type='Speedboat')
    )
);

select s.sailor_name,s.sailor_id
from Sailor s
inner join Rental r on r.sailor_id=s.sailor_id
inner join Boat b on b.boat_id=r.boat_id
where b.boat_type in ('Yacht','Speedboat')
GROUP BY s.sailor_id,s.sailor_name
HAVING COUNT(DISTINCT (b.boat_id)) =2;
