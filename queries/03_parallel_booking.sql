-- ============================================================
-- Q3: Parallel Booking — FOR UPDATE SKIP LOCKED
-- Multiple users can book different seats simultaneously.
-- SKIP LOCKED skips any seat already locked by another session.
-- ============================================================

-- Session 1 (User: Alice — books first available seat)
SELECT seat_id, seat_no
FROM   Seats
WHERE  show_id = 1
AND    status  = 'AVAILABLE'
AND    ROWNUM  = 1
FOR UPDATE SKIP LOCKED;

-- At this point Alice holds the lock on A1.
-- Session 2 (User: Bob — runs same query simultaneously)
-- Oracle skips A1 (locked) and returns A2 to Bob.

SELECT seat_id, seat_no
FROM   Seats
WHERE  show_id = 1
AND    status  = 'AVAILABLE'
AND    ROWNUM  = 1
FOR UPDATE SKIP LOCKED;

-- Both proceed with their own seat — no waiting, no blocking.
-- Each session then runs UPDATE + INSERT + COMMIT independently.

/*
  WHY THIS WORKS:
  SKIP LOCKED tells Oracle: "if a row is locked, don't wait — just skip it."
  This prevents queue buildup under heavy concurrent load.
  Ideal for ticket booking, food ordering, job queues.
*/
