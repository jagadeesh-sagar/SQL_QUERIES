SELECT s.sailor_name,s.sailor_id
from Sailor s
where EXISTS (
    SELECT 1 from Rental r 
    where r.sailor_id=s.sailor_id);

SELECT b.boat_name 
from Boat b
where NOT EXISTS (
    SELECT 1 from Rental r 
    WHERE r.boat_id=b.boat_id
);

-- if you use NOT IN and the subquery returns even a single NULL value, the entire query will return zero results.
SELECT b.boat_name
from Boat b
WHERE b.boat_id not in 
(SELECT r.boat_id from Rental r 
WHERE r.boat_id is not NULL   );

SELECT o.owner_name ,o.owner_id
from Owner o
where EXISTS (
   SELECT 1 from Boat b 
   LEFT JOIN Boat_Marina bm on bm.boat_id=b.boat_id 
   LEFT JOIN Marina m on m.marina_id=bm.marina_id 
   where b.owner_id=o.owner_id
   AND m.marina_name='Gateway Marina' 
);


SELECT m.marina_name 
FROM Marina m
WHERE EXISTS(
    SELECT 1 FROM Boat_Marina bm
    LEFT JOIN Boat b on b.boat_id=bm.boat_id
    LEFT JOIN Rental r on r.boat_id=b.boat_id
    WHERE bm.marina_id = m.marina_id 
);

-- 5th question (relational division pblm)
SELECT s.sailor_name
FROM Sailor s
WHERE NOT EXISTS (
    -- Find owners that have boats
    SELECT 1 FROM Owner o
    WHERE EXISTS (
        SELECT 1 FROM Boat b WHERE b.owner_id = o.owner_id
    )
    -- That this sailor has NOT rented from
    AND NOT EXISTS (
        SELECT 1 FROM Rental r
        INNER JOIN Boat b ON b.boat_id = r.boat_id
        WHERE r.sailor_id = s.sailor_id
          AND b.owner_id = o.owner_id
    )
);

-- **Logic in English:**
-- 1. For each sailor...
-- 2. Check if there exists ANY owner (who has boats)...
-- 3. From whom this sailor has NOT rented

-- **If no such owner exists → sailor has rented from ALL owners!**

-- ---

-- ### 🧠 Understanding the Double NOT EXISTS:

-- **Think of it like this:**
-- ```
-- "Find sailors for whom there does NOT exist an owner 
--  that they have NOT rented from"

-- Double negative = They've rented from everyone!