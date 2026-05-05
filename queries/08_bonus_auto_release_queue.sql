-- ============================================================
-- Q8 BONUS: Auto-release Locked Seats + Waiting Queue
-- ============================================================

-- PART A: Auto-release seats locked beyond timeout (5 min)

CREATE OR REPLACE PROCEDURE release_expired_seats AS
BEGIN
    UPDATE Seats
    SET    status    = 'AVAILABLE',
           locked_at = NULL
    WHERE  status    = 'LOCKED'
    AND    locked_at < SYSDATE - INTERVAL '5' MINUTE;

    IF SQL%ROWCOUNT > 0 THEN
        DBMS_OUTPUT.PUT_LINE(SQL%ROWCOUNT || ' expired seat(s) released.');
    ELSE
        DBMS_OUTPUT.PUT_LINE('No expired seats found.');
    END IF;

    COMMIT;
END;
/

EXEC release_expired_seats;

-- Schedule to run every minute automatically:
BEGIN
    DBMS_SCHEDULER.CREATE_JOB (
        job_name        => 'AUTO_RELEASE_SEATS',
        job_type        => 'PLSQL_BLOCK',
        job_action      => 'BEGIN release_expired_seats; END;',
        start_date      => SYSTIMESTAMP,
        repeat_interval => 'FREQ=MINUTELY; INTERVAL=1',
        enabled         => TRUE
    );
END;
/

-- PART B: Waiting Queue

CREATE OR REPLACE PROCEDURE join_waiting_queue (
    p_user_id IN NUMBER,
    p_show_id IN NUMBER
) AS
BEGIN
    INSERT INTO WaitingQueue (user_id, show_id)
    VALUES (p_user_id, p_show_id);
    COMMIT;
    DBMS_OUTPUT.PUT_LINE('User ' || p_user_id || ' added to queue for show ' || p_show_id);
END;
/

CREATE OR REPLACE PROCEDURE process_waiting_queue (
    p_show_id IN NUMBER
) AS
    v_next_user_id NUMBER;
    v_queue_id     NUMBER;
    v_seat_id      NUMBER;
BEGIN
    SELECT queue_id, user_id
    INTO   v_queue_id, v_next_user_id
    FROM   WaitingQueue
    WHERE  show_id = p_show_id
    ORDER BY requested_at ASC
    FETCH FIRST 1 ROW ONLY
    FOR UPDATE SKIP LOCKED;

    SELECT seat_id INTO v_seat_id
    FROM   Seats
    WHERE  show_id = p_show_id AND status = 'AVAILABLE'
    FETCH FIRST 1 ROW ONLY
    FOR UPDATE NOWAIT;

    UPDATE Seats SET status = 'BOOKED', version = version + 1
    WHERE  seat_id = v_seat_id;

    INSERT INTO Bookings (user_id, seat_id, status)
    VALUES (v_next_user_id, v_seat_id, 'CONFIRMED');

    DELETE FROM WaitingQueue WHERE queue_id = v_queue_id;

    COMMIT;
    DBMS_OUTPUT.PUT_LINE('Seat ' || v_seat_id || ' assigned to user ' || v_next_user_id);

EXCEPTION
    WHEN NO_DATA_FOUND THEN
        ROLLBACK;
        DBMS_OUTPUT.PUT_LINE('No waiting users or no available seats.');
    WHEN OTHERS THEN
        ROLLBACK;
        DBMS_OUTPUT.PUT_LINE('Error: ' || SQLERRM);
END;
/

-- Test queue flow:
EXEC join_waiting_queue(2, 1);
EXEC release_expired_seats;
EXEC process_waiting_queue(1);
