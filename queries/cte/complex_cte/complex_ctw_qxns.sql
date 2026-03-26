
-- Q11. Create a rental summary report with:
-- - Total rentals per boat type
-- - Average cost per type
-- - Percentage of total rentals
-- Use 2 CTEs: TypeStats and TotalRentals

with TypeStats as (
    SELECT b.boat_type,count(r.rental_id)as rental_counts,avg(r.total_cost) as avg_cost
    from Boat b 
    LEFT JOIN Rental r on r.boat_id=b.boat_id
    GROUP BY b.boat_type
),
TotalRentals as( 
SELECT sum(rental_counts) as total_rents
FROM TypeStats
 )

select ts.boat_type ,ts.rental_counts,
ts.avg_cost,ROUND((ts.rental_counts * 100.0 / tr.total_rents), 2) AS percentage
from TotalRentals tr
cross JOIN TypeStats ts ;


-- Q12. Find sailors who have rented boats from multiple marinas
-- Use 3 CTEs: BoatMarinas, SailorMarinas, Result
-- (Count distinct marinas per sailor)


with BoatMarinas as (
    SELECT bm.marina_id,bm.boat_id
    from Boat_Marina bm   
),
SailorMarinas AS(
    SELECT s.sailor_id,s.sailor_name,bm.marina_id
    FROM Sailor s 
    LEFT JOIN Rental r on r.sailor_id=s.sailor_id
    LEFT JOIN Boat_Marina bm on bm.boat_id=r.boat_id
),
result AS (
    SELECT sm.sailor_name,sm.sailor_id,count(DISTINCT sm.marina_id) as diff_c
    FROM SailorMarinas sm
    GROUP BY sm.sailor_id
    HAVING diff_c>1
 )

SELECT * from result;


SELECT s.sailor_name, s.sailor_id,count(DISTINCT bm.marina_id) as diff_C
from Sailor s
LEFT JOIN Rental r on r.sailor_id=s.sailor_id
LEFT JOIN Boat_Marina bm on bm.boat_id=r.boat_id
GROUP BY s.sailor_id,s.sailor_name
HAVING diff_C >1;


-- Q13. Owner performance report:
-- - Owner name
-- - Number of boats
-- - Total earnings
-- - Average earnings per boat
-- Use 2 CTEs: BoatEarnings and OwnerReport


WITH BoatEarnings AS (
    SELECT 
        b.boat_id,
        b.owner_id,
        COALESCE(SUM(r.total_cost), 0) AS boat_earnings
    FROM Boat b 
    LEFT JOIN Rental r ON r.boat_id = b.boat_id
    GROUP BY b.boat_id, b.owner_id
),
OwnerReport AS (
    SELECT 
        o.owner_id,
        o.owner_name,
        COUNT(be.boat_id) AS boats_owned,
        SUM(be.boat_earnings) AS total_earnings,
        AVG(be.boat_earnings) AS avg_per_boat  -- ← Average of boat totals!
    FROM Owner o 
    LEFT JOIN BoatEarnings be ON be.owner_id = o.owner_id
    GROUP BY o.owner_id, o.owner_name
)
SELECT * FROM OwnerReport;

-- Q14. Boat utilization report:
-- - Boat name
-- - Total rentals
-- - Total earnings
-- - Average earnings per rental
-- Use 1 CTE: RentalStats


with RentalStats as ( 
    SELECT 
            b.boat_id,
            b.boat_name,
            count(r.rental_id) as total_rentals,
            sum(r.total_cost) as total_earnings,
            avg(r.total_cost) as avg_earnings
    from Boat b 
    JOIN Rental r on r.boat_id=b.boat_id
    GROUP BY b.boat_id,b.boat_name
)

select * from RentalStats;

with RentalStatus as (
    SELECT 
        r.boat_id,
        count(r.rental_id) as total_rentals,
        sum(r.total_cost) as total_earnings,
        avg(r.total_cost) as avg_earnings
    from Rental r
    GROUP BY r.boat_id
)
select b.boat_id, b.boat_name,rb.total_rentals,rb.total_earnings,rb.avg_earnings
from Boat b 
Join RentalStatus rb on rb.boat_id=b.boat_id;


-- Q15. Find marinas with above-average boat occupancy
-- Use 2 CTEs: MarinaBoatCounts and AvgBoatCount


with MarinaBoatCounts as ( 
    SELECT 
            bm.marina_id,
            m.marina_name,
            count(b.boat_id) as boat_count
    from Boat b
    LEFT JOIN Boat_Marina bm on bm.boat_id=b.boat_id
    LEFT JOIN Marina m on m.marina_id=bm.marina_id
    GROUP BY bm.marina_id,m.marina_name
 ),
AvgBoatCount as (  
    select avg(m.boat_count) as avg_occ
    from MarinaBoatCounts m
)
select mbc.marina_name,mbc.boat_count
from AvgBoatCount abc
cross Join MarinaBoatCounts mbc 
where mbc.boat_count>abc.avg_occ;
