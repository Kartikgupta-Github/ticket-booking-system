-- ============================================================
-- Q2: Advanced Booking Transaction (Pessimistic Locking)
-- Uses FOR UPDATE NOWAIT to lock seat before booking
-- ============================================================

CREATE OR REPLACE PROCEDURE book_seat (
    p_user_id  IN NUMBER,
    p_seat_id  IN NUMBER
) AS
    v_status   Seats.status%TYPE;
    seat_unavailable EXCEPTION;
BEGIN
    -- Step 1: Lock the row — fails immediately if another session holds it
    SELECT status
    INTO   v_status
    FROM   Seats
    WHERE  seat_id = p_seat_id
    FOR UPDATE NOWAIT;

    -- Step 2: Check if seat is still available
    IF v_status != 'AVAILABLE' THEN
        RAISE seat_unavailable;
    END IF;

    -- Step 3: Mark seat as BOOKED
    UPDATE Seats
    SET    status  = 'BOOKED',
           version = version + 1
    WHERE  seat_id = p_seat_id;

    -- Step 4: Insert booking record
    INSERT INTO Bookings (user_id, seat_id, status)
    VALUES (p_user_id, p_seat_id, 'CONFIRMED');

    -- Step 5: Commit the transaction
    COMMIT;
    DBMS_OUTPUT.PUT_LINE('Booking successful for seat: ' || p_seat_id);

EXCEPTION
    WHEN seat_unavailable THEN
        ROLLBACK;
        DBMS_OUTPUT.PUT_LINE('ERROR: Seat is not available.');
    WHEN OTHERS THEN
        -- Covers ORA-00054: resource busy (NOWAIT fired)
        ROLLBACK;
        DBMS_OUTPUT.PUT_LINE('ERROR: ' || SQLERRM);
END;
/

-- Test
EXEC book_seat(1, 1);  -- Alice books seat A1
EXEC book_seat(2, 1);  -- Bob tries same seat → should fail
