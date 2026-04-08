-- Q4. Create a BEFORE INSERT trigger on Rental that auto-calculates total_cost using price_per_hour × duration_hours from the Boat table — even if the user passes a wrong value.


CREATE TRIGGER before_insert_total_cost
before Insert on Rental 
for EACH ROW
Begin
    declare Price DECIMAL(10,2);

    select price_per_hour 
    into Price
    from Boat 
    where boat_id=new.boat_id;

    if Price is Not Null THEN
         set new.total_cost=Price*new.duration_hours;
    End If;

END;

-- Q5. Create an AFTER UPDATE trigger on Rental that logs into Rental_Log only when status changes (old vs new), capturing both old and new status in the log. (you'll need to alter Rental_Log to add old_status, new_status columns)

-- IF NOT (NEW.status <=> OLD.status) THEN  null comparison (safety)
CREATE TRIGGER after_update_rental_status
AFTER UPDATE on Rental
for each ROW
Begin
    if new.status <> old.status THEN
    INSERT INTO Rental_Log (rental_id, boat_id, sailor_id, action,new_action, action_time)
    VALUES (NEW.rental_id, NEW.boat_id, NEW.sailor_id, old.status,new.status, NOW());
    END IF;
END;


-- Q6. Create a BEFORE UPDATE trigger on Boat that prevents price_per_hour from being decreased (can only increase or stay same).

CREATE TRIGGER before_update_boat_price
before UPDATE on Boat
for each ROW
Begin 
    if new.price_per_hour < old.price_per_hour THEN
        SIGNAL SQLSTATE '45000'
        set MESSAGE_TEXT="updated price can't be lesser than previous";
    End if;
End;



-- Q7. Create an AFTER DELETE trigger on Rental that logs the deleted rental into Rental_Log with action = 'DELETED'

CREATE trigger after_rental_delete
after delete on Rental
for each row 
Begin
     INSERT INTO Rental_Log (rental_id, boat_id, sailor_id, action,new_action, action_time)
     VALUES (old.rental_id, old.boat_id, old.sailor_id, old.status,'Deleted', NOW());
End;



-- Q8. Create a BEFORE INSERT trigger on Rental that checks if the boat is already in an 'Active' rental — if yes, block the insert with error 'Boat is already rented'.

CREATE Trigger before_insert_rental_boat
before insert on Rental
for each row 
Begin 
    declare active_count INT;

    select count(*)
    into active_count
    from Rental
    where boat_id=new.boat_id
    AND status ='Active';

    if active_count > 0 THEN
      SIGNAL SQLSTATE '45000'
      SET MESSAGE_TEXT='Boat is already rented';
    End if;
End;

-- Q9. Create a BEFORE UPDATE trigger on Rental that prevents changing status from 'Completed' or 'Cancelled' back to 'Active' — once done, it stays done.

CREATE Trigger before_update_rental
before UPDATE on Rental
for each row
Begin

    if old.status in ('Completed','Cancelled') and new.status ="Active" THEN
        SIGNAL SQLSTATE '45000'
        set MESSAGE_TEXT= 'Cannot revert completed/cancelled rental back to active';
    END IF;
End;