
WITH RANK_BOATS AS(
SELECT b.boat_name,b.price_per_hour ,
        RANK() OVER(ORDER BY b.price_per_hour DESC) as price_rank
        from Boat b
        )

SELECT boat_name,price_per_hour,price_rank
from RANK_BOATS;

SELECT b.boat_name ,
        ROW_NUMBER() over(ORDER BY b.boat_name) as boat_row_numbers
        from Boat b;

with RankedBoatsByType AS( 
    SELECT b.boat_name,b.boat_type,b.price_per_hour,
            RANK() OVER(partition by b.boat_type order by b.price_per_hour DESC)as rank_in_type
            from Boat b  
 )
 select * from RankedBoatsByType;


WITH DENSE_RANK_BOATS AS(
SELECT b.boat_name,b.price_per_hour ,
        RANK() over(ORDER BY b.price_per_hour DESC) as price_rank,
        DENSE_RANK() OVER(ORDER BY b.price_per_hour DESC) as dense_price_rank
        from Boat b
        )

SELECT *
from DENSE_RANK_BOATS;

with ExpensiveBoatsByType as(
        
SELECT b.boat_name,b.price_per_hour ,
        ROW_NUMBER() OVER(PARTITION BY b.boat_type ORDER BY b.price_per_hour DESC )as row_num
        from Boat b

)
select * from ExpensiveBoatsByType
       where row_num<=2
;

