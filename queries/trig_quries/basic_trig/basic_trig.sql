CREATE TRIGGER after_rental_insert
AFTER INSERT ON Rental
FOR EACH ROW
BEGIN
    INSERT INTO Rental_Log (rental_id, boat_id, sailor_id, action, action_time)
    VALUES (NEW.rental_id, NEW.boat_id, NEW.sailor_id, 'INSERTED', NOW());
END;


CREATE TRIGGER before_rental_insert
BEFORE INSERT ON Rental
FOR EACH ROW
BEGIN
    IF NEW.duration_hours <=0 THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT= 'Duration hours should be greater that O';
    END IF;
END;

-- Q2. Create a BEFORE INSERT trigger on Sailor that converts experience_level to uppercase before saving. (hint: use SET NEW.experience_level = UPPER(...))

CREATE TRIGGER before_insert_rental_exp 
BEFORE Insert on Sailor
FOR EACH ROW
BEGIN 
    SET NEW.experience_level=UPPER(NEW.experience_level);
END ;

-- Q3. Create a BEFORE DELETE trigger on Boat that raises an error with message 'Cannot delete a boat directly' to prevent any deletion.

-- SQLLite

CREATE TRIGGER before_delete_boat
before DELETE on Boat
for EACH ROW
Begin 
     select RAISE(ABORT, 'Cannot delete a boat directly');
END;

-- for MARIADB,mysql

CREATE TRIGGER before_delete_boat
BEFORE DELETE ON Boat
FOR EACH ROW
BEGIN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Cannot delete a boat directly';
END;

-- SQL SERVER

CREATE TRIGGER before_delete_boat
ON Boat
INSTEAD OF DELETE -- Or BEFORE DELETE / AFTER DELETE, depending on exact version/semantics, but INSTEAD OF is common for prevention
AS
BEGIN
    THROW 50001, 'Cannot delete a boat directly', 1;
END;