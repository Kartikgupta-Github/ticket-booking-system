-- ============================================================
-- Q5: Optimistic Locking using Version Column
-- Prevents lost updates without holding DB-level locks
-- ============================================================

/*
  HOW IT WORKS:
  1. Read the row + current version number
  2. Do your business logic (no lock held during this time)
  3. UPDATE only if version still matches what you read
  4. If version changed → someone else updated it → abort
*/

-- Step 1: Read seat with its version
SELECT seat_id, seat_no, status, version
FROM   Seats
WHERE  seat_id = 2;
-- Assume version = 0 is returned

-- Step 2: Attempt update with version check
UPDATE Seats
SET    status  = 'BOOKED',
       version = version + 1       -- increment version
WHERE  seat_id  = 2
AND    version  = 0                -- only update if version matches
AND    status   = 'AVAILABLE';

-- Step 3: Check if update succeeded
-- If SQL%ROWCOUNT = 0 → version mismatch → lost update prevented

DECLARE
    rows_updated NUMBER;
BEGIN
    UPDATE Seats
    SET    status  = 'BOOKED',
           version = version + 1
    WHERE  seat_id = 2
    AND    version = 0
    AND    status  = 'AVAILABLE';

    rows_updated := SQL%ROWCOUNT;

    IF rows_updated = 0 THEN
        DBMS_OUTPUT.PUT_LINE('Conflict detected: seat was modified by another user. Retry.');
        ROLLBACK;
    ELSE
        INSERT INTO Bookings (user_id, seat_id, status)
        VALUES (2, 2, 'CONFIRMED');
        COMMIT;
        DBMS_OUTPUT.PUT_LINE('Booking confirmed with optimistic lock.');
    END IF;
END;
/

/*
  OPTIMISTIC vs PESSIMISTIC:
  - Pessimistic (FOR UPDATE): locks row immediately, blocks others
  - Optimistic (version check): no lock, but detects conflict at write time
  - Optimistic is better when reads >> writes and conflicts are rare
*/
