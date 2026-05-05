-- ============================================================
-- Q6: Failure & Rollback Handling
-- Simulate: seat locked, payment fails → rollback releases seat
-- ============================================================

DECLARE
    v_status      Seats.status%TYPE;
    payment_failed EXCEPTION;
    v_payment_ok  BOOLEAN := FALSE;   -- simulate failed payment
BEGIN
    -- Step 1: Lock the seat
    SELECT status
    INTO   v_status
    FROM   Seats
    WHERE  seat_id = 3
    FOR UPDATE NOWAIT;

    IF v_status != 'AVAILABLE' THEN
        RAISE_APPLICATION_ERROR(-20001, 'Seat not available.');
    END IF;

    -- Step 2: Temporarily mark as LOCKED (hold state during payment)
    UPDATE Seats
    SET    status    = 'LOCKED',
           locked_at = SYSDATE
    WHERE  seat_id = 3;

    -- Step 3: Simulate payment gateway call
    -- v_payment_ok := call_payment_gateway(...);  -- in real system
    v_payment_ok := FALSE;   -- hardcoded failure for simulation

    IF NOT v_payment_ok THEN
        RAISE payment_failed;
    END IF;

    -- Step 4 (only reached if payment succeeds): confirm booking
    UPDATE Seats SET status = 'BOOKED' WHERE seat_id = 3;
    INSERT INTO Bookings (user_id, seat_id, status) VALUES (3, 3, 'CONFIRMED');
    COMMIT;
    DBMS_OUTPUT.PUT_LINE('Payment successful. Booking confirmed.');

EXCEPTION
    WHEN payment_failed THEN
        ROLLBACK;   -- releases the lock, seat goes back to AVAILABLE
        DBMS_OUTPUT.PUT_LINE('Payment failed. Seat released. Transaction rolled back.');
    WHEN OTHERS THEN
        ROLLBACK;
        DBMS_OUTPUT.PUT_LINE('Unexpected error: ' || SQLERRM);
END;
/

-- Verify seat is back to AVAILABLE after rollback
SELECT seat_id, seat_no, status FROM Seats WHERE seat_id = 3;
