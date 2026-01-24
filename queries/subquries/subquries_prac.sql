
-- Rental_cost more than average in their status(jaggu)
-- ////////// corelated subquery

select r.boat_id, r.status,b.boat_name,r.total_cost
from Rental r 
left join Boat b on b.boat_id=r.boat_id
where r.total_cost > ( select AVG(total_cost) from Rental where Rental.status=r.status);


-- ///////////////////////////////////////////////////////////////////////////////////


-- subquery practicse ----CLAUDE

-- //////////////////////////////////////////////////////////////////////

-- TYPE 1 : SCALAR subquries
-- returns: single value (1 row , 1 COLUMN)


SELECT boat_name, price_per_hour,
       (SELECT AVG(price_per_hour) FROM Boat) AS avg_price
FROM Boat
WHERE price_per_hour > (SELECT AVG(price_per_hour) FROM Boat);

-- it is also a scalar subquery but only one . it first filters the scalar subquery then AVG of the results
SELECT boat_name, price_per_hour,AVG(price_per_hour) AS av_price
FROM Boat
WHERE price_per_hour > (SELECT AVG(price_per_hour) FROM Boat);

SELECT AVG(price_per_hour) FROM Boat;
-- //////////////////////////////////////////////////////////////////

-- - TYPE 2: COLUMN SUBQUERIES (with IN/NOT IN)
-- -- Returns: Single column, multiple rows


-- Use IN when you want to:

-- ✅ Check if value exists in another table
-- ✅ Filter based on subquery results
-- ✅ Keep queries readable with multiple conditions
-- ✅ Don't need columns from the subquery table
-- ✅ Subquery returns small distinct set

-- Avoid IN when:

-- ❌ Subquery returns millions of rows (use JOIN)
-- ❌ Using NOT IN with potential NULLs (use NOT EXISTS)
-- ❌ Need columns from both tables (use JOIN)
-- same query using subquries and joins 
-- this subqury is called as  COLUMN SUBQUERIES
-- ❌ Subquery returns millions of rows (use JOIN) not info



SELECT b.boat_name 
from Boat b 
WHERE b.owner_id in (SELECT Owner.owner_id from Owner WHERE Owner.city='Mumbai');

-- - fast faster compared to COLUMN Subqueries (IN) (if it has a large no of rows)
SELECT b.boat_name
from Boat b 
Left join Owner o on o.owner_id=b.owner_id  
WHERE o.city="Mumbai";


-- ///////////////////////////////////////////////////////////////////////////

-- TYPE 3: TABLE QUERIES 
-- Returns : multiple columns and rows (acts like table)
-- it first makes a temp table then we filter to it 
-- we can do this HAVING clause too but not for complex filtering
-- WHERE clause with AGGREGATE doesn't work here

-- Option 1: Use Subquery in FROM (what we're learning)

SELECT boat_type,avg_price ,boat_count
FROM (
   SELECT boat_type,
         avg(price_per_hour) as avg_price,
         COUNT(*)  as boat_count
   from Boat 
   GROUP by boat_type
) AS boat_stats
where boat_count>1;


-- Option 2: Use HAVING (simpler for this case)

SELECT boat_type, AVG(price_per_hour) AS avg_price ,COUNT(*) AS boat_count
FROM Boat 
GROUP BY boat_type
HAVING boat_count >2;


-- ❌ THIS DOESN'T WORK!
-- SELECT boat_type, AVG(price_per_hour) AS avg_price ,COUNT(*) AS boat_count
-- FROM Boat 
-- where boat_count >1  
-- -- (or) where COUNT(*) > 1;
-- GROUP BY boat_type;

-- ///////////////////////////////////////////////////////////

-- ==========================================
-- TYPE 4: CORRELATED SUBQUERIES
-- Subquery references outer query (runs for EACH row)
-- ==========================================

-- outer query references is compulsory then it runs for each qurery

-- 🎯 When to Use Correlated:
-- Use Case 1: Compare to Own Group
-- Use Case 2: Per-Row Calculations
-- Use Case 3: Existence Checks
-- Use Case :. FINDING BEST/WORST WITHIN GROUPS                                     │
-- │    Example: "Most expensive boat per owner"                              
-- │    - For each owner, find their priciest boat                            
-- │    - GROUP BY would aggregate, we want individual rows                   
-- │                                                                           
-- │ ❌ DON'T USE WHEN:                                                        │
-- │    - Subquery is independent (non-correlated is faster)                  
-- │    - Can be done with simple JOIN                                        
-- │    - Need results from both tables (use JOIN instead)                    
-- │                                                           

-- Example: Boats with above-average price in their category

SELECT b.boat_name,b.boat_type,b.price_per_hour
from Boat b
where b.price_per_hour>(
    SELECT avg(sb.price_per_hour)
    from Boat sb 
    where sb.boat_type=b.boat_type
    );

-- Example: Boats with above-average price in their category

SELECT b1.boat_name, b1.boat_type, b1.price_per_hour
FROM Boat b1
WHERE b1.price_per_hour > (
    SELECT AVG(b2.price_per_hour)
    FROM Boat b2
    WHERE b2.boat_type = b1.boat_type  -- References outer query!
);


-- ///////////////////////////////////////////////////////////////////


-- ==========================================
-- TYPE 5: EXISTS / NOT EXISTS
-- Just checks if any rows exist (returns TRUE/FALSE)
-- ==========================================

-- EXISTS - Checks EXISTENCE-> STOPS at first match, corelated supportss
-- where as IN - compare values soo in Subquery SELECT return proper value to compare for IN ,Builds full list,non corelated

-- Example: Sailors who have made rentals

SELECT s.sailor_name
FROM Sailor s
WHERE EXISTS (
    SELECT 1 FROM Rental r WHERE r.sailor_id = s.sailor_id
);

-- (or)

SELECT s.sailor_name,s.sailor_id
FROM Sailor s
WHERE s.sailor_id in (
    SELECT s.sailor_id FROM Rental r WHERE r.sailor_id = s.sailor_id
);






























