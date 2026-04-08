
Insert a new rental
INSERT INTO Rental (boat_id, sailor_id, rental_date, duration_hours, total_cost, status)
VALUES (2, 3, '2025-05-01', 3, 9000.00, 'Active');

-- Check if log captured it
SELECT * FROM Rental_Log;


This should FAIL
INSERT INTO Rental (boat_id, sailor_id, rental_date, duration_hours, total_cost, status)
VALUES (1, 1, '2025-05-01', 4, 0.00, 'Active');

INSERT INTO Sailor (sailor_name, experience_level, license_number, age) VALUES
('anjali sagar', 'Expert', 'LIC-011', 22);

SELECT * FROM Sailor;

