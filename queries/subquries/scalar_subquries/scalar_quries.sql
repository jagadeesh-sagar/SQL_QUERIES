select b.boat_name ,b.price_per_hour
from Boat b  
where b.price_per_hour >(select AVG(price_per_hour) from Boat);

select s.sailor_name,s.age 
from Sailor s 
where s.age > (select AVG(age) from Sailor);

select total_cost   
from Rental 
where total_cost > (select AVG(total_cost) from Rental);

select boat_name ,price_per_hour 
from Boat
ORDER BY price_per_hour DESC
limit 1;

select boat_name ,price_per_hour
from Boat
where price_per_hour=(select Max(price_per_hour) from Boat);

select boat_name,price_per_hour,
(select AVG(price_per_hour) from Boat ) as avg_price,
 price_per_hour -(select AVG(price_per_hour) from Boat ) as difference
from Boat;

