-- ============================================================
-- Q7: Isolation Level Analysis
-- ============================================================

-- ---- SET ISOLATION LEVEL ----

-- READ COMMITTED (Oracle default)
SET TRANSACTION ISOLATION LEVEL READ COMMITTED;

-- SERIALIZABLE
SET TRANSACTION ISOLATION LEVEL SERIALIZABLE;

/*
  ============================================================
  READ COMMITTED — Oracle Default
  ============================================================
  - Each statement sees only data committed BEFORE that statement began.
  - Another session's commit mid-transaction IS visible to the NEXT statement.

  IMPACT ON TICKET BOOKING:
  - Session A reads seat A1 as AVAILABLE.
  - Session B books and commits A1.
  - Session A's NEXT query sees A1 as BOOKED. ✓ (correct)
  - But if Session A already read A1 as AVAILABLE and acts on that stale read
    without re-checking → potential double booking without FOR UPDATE.

  Phantom reads ARE possible under READ COMMITTED.
  That's why FOR UPDATE / FOR UPDATE NOWAIT is essential.
*/

-- Test: READ COMMITTED
SET TRANSACTION ISOLATION LEVEL READ COMMITTED;
SELECT seat_id, status FROM Seats WHERE show_id = 1;
-- [Session B commits a booking here in parallel]
SELECT seat_id, status FROM Seats WHERE show_id = 1;  -- now sees B's commit
COMMIT;

/*
  ============================================================
  SERIALIZABLE
  ============================================================
  - Transaction sees a snapshot of data as of when the transaction BEGAN.
  - Changes committed by other sessions during this transaction are INVISIBLE.

  IMPACT ON TICKET BOOKING:
  - Provides consistent view throughout the transaction.
  - If Session B books A1 after Session A's transaction starts →
    Session A still sees A1 as AVAILABLE for its entire transaction.
  - When Session A tries to UPDATE A1 → ORA-08177: can't serialize access
    (Oracle detects the conflict at write time)

  More conflicts/errors in high-concurrency, but data is always consistent.
  Suitable for financial/critical booking where phantom reads are unacceptable.
*/

SET TRANSACTION ISOLATION LEVEL SERIALIZABLE;
SELECT seat_id, status FROM Seats WHERE show_id = 1;
-- [Session B commits a booking here]
SELECT seat_id, status FROM Seats WHERE show_id = 1;  -- STILL sees old data
UPDATE Seats SET status = 'BOOKED' WHERE seat_id = 1; -- ORA-08177 if B already updated
COMMIT;

/*
  COMPARISON SUMMARY:
  ┌─────────────────────┬──────────────────────┬──────────────────────┐
  │ Property            │ READ COMMITTED        │ SERIALIZABLE         │
  ├─────────────────────┼──────────────────────┼──────────────────────┤
  │ Dirty Reads         │ No                   │ No                   │
  │ Non-repeatable Read │ Yes                  │ No                   │
  │ Phantom Reads       │ Yes                  │ No                   │
  │ Concurrency         │ High                 │ Lower                │
  │ Conflict Detection  │ At lock time         │ At write time        │
  │ Double booking risk │ Without FOR UPDATE   │ Very low             │
  └─────────────────────┴──────────────────────┴──────────────────────┘
*/
