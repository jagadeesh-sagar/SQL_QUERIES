-- - =========================================
-- BOAT RENTAL DATABASE SCHEMA
-- ==========================================


DROP DATABASE IF EXISTS BoatDB;
CREATE DATABASE IF NOT EXISTS BoatDB;
USE BoatDB;


-- Table 1: Boat Owners
CREATE TABLE Owner (
    owner_id INT AUTO_INCREMENT PRIMARY KEY,
    owner_name VARCHAR(100) NOT NULL,
    phone VARCHAR(15),
    email VARCHAR(100),
    city VARCHAR(50)
);


-- Table 2: Boats
CREATE TABLE Boat (
    boat_id INT AUTO_INCREMENT PRIMARY KEY,
    boat_name VARCHAR(100) NOT NULL,
    boat_type VARCHAR(50), -- Yacht, Sailboat, Speedboat, etc.
    capacity INT,
    price_per_hour DECIMAL(10,2),
    owner_id INT,
    FOREIGN KEY (owner_id) REFERENCES Owner(owner_id) ON DELETE CASCADE
);

-- Table 3: Sailors/Customers
CREATE TABLE Sailor (
    sailor_id INT AUTO_INCREMENT PRIMARY KEY,
    sailor_name VARCHAR(100) NOT NULL,
    experience_level VARCHAR(20), -- Beginner, Intermediate, Expert
    license_number VARCHAR(50),
    age INT
);

-- Table 4: Rentals (Junction table - links Boats and Sailors)
CREATE TABLE Rental (
    rental_id INT AUTO_INCREMENT PRIMARY KEY,
    boat_id INT,
    sailor_id INT,
    rental_date DATE,
    duration_hours INT,
    total_cost DECIMAL(10,2),
    status VARCHAR(20), -- Active, Completed, Cancelled
    FOREIGN KEY (boat_id) REFERENCES Boat(boat_id) ON DELETE CASCADE,
    FOREIGN KEY (sailor_id) REFERENCES Sailor(sailor_id) ON DELETE CASCADE
);

-- Table 5: Marina (where boats are docked)
CREATE TABLE Marina (
    marina_id INT AUTO_INCREMENT PRIMARY KEY,
    marina_name VARCHAR(100),
    location VARCHAR(100),
    capacity INT
);

-- Table 6: Boat_Marina (which boat is at which marina)
CREATE TABLE Boat_Marina (
    boat_id INT,
    marina_id INT,
    dock_number VARCHAR(10),
    docked_since DATE,
    PRIMARY KEY (boat_id, marina_id),
    FOREIGN KEY (boat_id) REFERENCES Boat(boat_id) ON DELETE CASCADE,
    FOREIGN KEY (marina_id) REFERENCES Marina(marina_id) ON DELETE CASCADE
);

-- triggers
CREATE TABLE Rental_Log (
    log_id INT AUTO_INCREMENT PRIMARY KEY,
    rental_id INT,
    boat_id INT,
    sailor_id INT,
    action VARCHAR(20),
    new_action VARCHAR(20),
    action_time DATETIME
);
-- ==========================================
-- INSERTING SAMPLE DATA
-- ==========================================

-- Insert Owners
INSERT INTO Owner (owner_name, phone, email, city) VALUES
('Captain Jack', '9876543210', 'jack@boats.com', 'Mumbai'),
('Sarah Williams', '9876543211', 'sarah@yachts.com', 'Goa'),
('Raj Patel', '9876543212', 'raj@sailing.com', 'Kochi'),
('Emma Stone', '9876543213', 'emma@marine.com', 'Chennai'),
('Michael Scott', '9876543214', 'michael@boats.com', 'Mumbai');

-- Insert Boats
INSERT INTO Boat (boat_name, boat_type, capacity, price_per_hour, owner_id) VALUES
('Sea Breeze', 'Yacht', 12, 5000.00, 1),
('Wave Rider', 'Speedboat', 6, 3000.00, 1),
('Ocean Dream', 'Sailboat', 8, 2500.00, 2),
('Thunder Wave', 'Speedboat', 4, 3500.00, 3),
('Sunset Glory', 'Yacht', 15, 6000.00, 2),
('Wind Dancer', 'Sailboat', 6, 2000.00, 4),
('Storm Chaser', 'Speedboat', 5, 4000.00, NULL), -- No owner assigned yet
('Paradise', 'Yacht', 20, 8000.00, 5);

-- Insert Sailors
INSERT INTO Sailor (sailor_name, experience_level, license_number, age) VALUES
('Arjun Kumar', 'Expert', 'LIC-001', 35),
('Priya Sharma', 'Intermediate', 'LIC-002', 28),
('Tom Hardy', 'Beginner', 'LIC-003', 22),
('Lisa Ray', 'Expert', 'LIC-004', 40),
('Amit Singh', 'Intermediate', 'LIC-005', 30),
('Nina Patel', 'Beginner', NULL, 25), -- No license yet
('Chris Evans', 'Expert', 'LIC-006', 38);

-- Insert Rentals
INSERT INTO Rental (boat_id, sailor_id, rental_date, duration_hours, total_cost, status) VALUES
(1, 1, '2025-01-05', 4, 20000.00, 'Completed'),
(2, 2, '2025-02-06', 2, 6000.00, 'Completed'),
(3, 1, '2025-03-07', 3, 7500.00, 'Completed'),
(4, 3, '2025-03-08', 5, 17500.00, 'Active'),
(5, 4, '2025-04-08', 6, 36000.00, 'Active'),
(1, 5, '2025-04-09', 3, 15000.00, 'Completed'),
(6, 2, '2025-01-09', 4, 8000.00, 'Cancelled'),
(1, 1, '2025-01-09', 4, 8000.00, 'Cancelled'),
(8, 7, '2025-01-10', 2, 16000.00, 'Active');
-- Note: boat_id 7 (Storm Chaser) has never been rented

-- Insert Marinas
INSERT INTO Marina (marina_name, location, capacity) VALUES
('Gateway Marina', 'Mumbai Harbor', 50),
('Sunset Bay Marina', 'Goa Beach', 30),
('Coastal Marina', 'Kochi Port', 40),
('Royal Marina', 'Chennai Coast', 25);

-- Insert Boat_Marina (where boats are docked)
INSERT INTO Boat_Marina (boat_id, marina_id, dock_number, docked_since) VALUES
(1, 1, 'A-101', '2025-01-01'),
(2, 1, 'A-102', '2025-01-01'),
(3, 2, 'B-201', '2024-12-15'),
(4, 3, 'C-301', '2024-12-20'),
(5, 2, 'B-202', '2025-01-03'),
(6, 4, 'D-401', '2024-11-10'),
(7, 1, 'A-103', '2025-01-05'),
(8, 1, 'A-104', '2024-12-01');

