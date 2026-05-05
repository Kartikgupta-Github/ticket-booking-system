-- ============================================================
-- Q4: Deadlock Simulation & Prevention
-- ============================================================

/*
  DEADLOCK SCENARIO:
  - Session A locks Seat 1, then tries to lock Seat 2
  - Session B locks Seat 2, then tries to lock Seat 1
  - Both wait on each other → Oracle detects and kills one → ORA-00060
*/

-- ---- Session A ----
UPDATE Seats SET status = 'LOCKED' WHERE seat_id = 1;
-- (pause — Session B runs its first UPDATE now)
UPDATE Seats SET status = 'LOCKED' WHERE seat_id = 2;  -- WAITS on B
COMMIT;

-- ---- Session B ----
UPDATE Seats SET status = 'LOCKED' WHERE seat_id = 2;
-- (pause — Session A runs its second UPDATE now)
UPDATE Seats SET status = 'LOCKED' WHERE seat_id = 1;  -- DEADLOCK → ORA-00060
COMMIT;

/*
  ORACLE BEHAVIOUR:
  Oracle automatically detects the cycle and rolls back ONE victim session.
  That session gets: ORA-00060: deadlock detected while waiting for resource
*/

-- ============================================================
-- PREVENTION STRATEGY: Always lock seats in consistent order
-- ============================================================

-- Both Session A and Session B must lock seats in ascending seat_id order.
-- If both always lock seat_id 1 before seat_id 2, the cycle never forms.

-- Safe procedure pattern:
BEGIN
    -- Lock lower seat_id first, always
    SELECT seat_id FROM Seats
    WHERE  seat_id IN (1, 2)
    ORDER BY seat_id ASC          -- consistent ordering
    FOR UPDATE NOWAIT;

    -- proceed with booking logic...
    COMMIT;
EXCEPTION
    WHEN OTHERS THEN
        ROLLBACK;
        DBMS_OUTPUT.PUT_LINE('Lock failed: ' || SQLERRM);
END;
/

/*
  OTHER PREVENTION STRATEGIES:
  1. Use FOR UPDATE NOWAIT — fail fast instead of waiting
  2. Use FOR UPDATE SKIP LOCKED — avoid contended rows entirely
  3. Keep transactions short — reduce lock hold time
  4. Application-level seat reservation with expiry (Q8)
*/
