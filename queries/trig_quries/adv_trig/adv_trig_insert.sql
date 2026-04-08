INSERT INTO Rental (boat_id, sailor_id, rental_date, duration_hours, total_cost, status)
VALUES (1, 1, '2025-05-01', 4, 0.00, 'Active');

UPDATE Rental SET status = 'Active' WHERE rental_id = 7;

UPDATE Boat SET price_per_hour=6000 WHERE boat_id=1;

delete from Rental where rental_id=1;

INSERT INTO Rental (boat_id, sailor_id, rental_date, duration_hours, total_cost, status)
VALUES (5, 4, '2025-05-01', 7, 3342, 'Active');


delete from Boat b where b.boat_id=2;