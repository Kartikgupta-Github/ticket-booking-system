# Advanced Ticket Booking System — Detailed Explanation

## Q1: Database Design

The schema consists of 5 tables: **Users**, **Shows**, **Seats**, **Bookings**, and **WaitingQueue**.

- `Seats.version` enables optimistic locking (Q5)
- `Seats.locked_at` enables auto-release timeout (Q8)
- `Seats.status` uses a CHECK constraint: `AVAILABLE`, `BOOKED`, `LOCKED`

Referential integrity is enforced via foreign keys between all related tables.

---

## Q2: Pessimistic Locking — `FOR UPDATE NOWAIT`

The `book_seat` procedure locks the target seat row **immediately**. If another session already holds the lock, Oracle raises `ORA-00054` (resource busy) instead of waiting. This is the **pessimistic** approach — assume conflict is likely and lock early.

---

## Q3: Parallel Booking — `FOR UPDATE SKIP LOCKED`

`SKIP LOCKED` allows multiple sessions to each grab **different** available seats without blocking each other. Locked rows are simply skipped. This is ideal for high-concurrency systems like ticket booking.

---

## Q4: Deadlock Simulation & Prevention

A deadlock occurs when two sessions hold locks and each waits for the other's lock. Oracle detects this cycle and rolls back one session (`ORA-00060`).

**Prevention**: Always acquire locks in a **consistent order** (e.g., ascending `seat_id`).

---

## Q5: Optimistic Locking

Instead of locking rows upfront, the application reads the `version` column, performs logic, then attempts an `UPDATE ... WHERE version = :old_version`. If the version changed (another user modified the row), the update affects 0 rows — conflict detected, retry required.

Best when **conflicts are rare** and **read-heavy** workloads dominate.

---

## Q6: Failure & Rollback

Demonstrates a payment failure scenario:
1. Seat is locked (`LOCKED` status)
2. Payment fails (simulated)
3. `ROLLBACK` releases the lock and restores the seat to `AVAILABLE`

This ensures **atomicity** — either the entire booking succeeds or nothing changes.

---

## Q7: Isolation Levels

| Property | READ COMMITTED | SERIALIZABLE |
|----------|---------------|--------------|
| Dirty Reads | No | No |
| Non-repeatable Reads | Yes | No |
| Phantom Reads | Yes | No |
| Concurrency | High | Lower |

**READ COMMITTED** (Oracle default): each statement sees latest committed data.
**SERIALIZABLE**: entire transaction sees a snapshot from when it started.

---

## Q8: Auto-release + Waiting Queue (Bonus)

- **Auto-release**: A scheduled job runs every minute to release seats locked longer than 5 minutes.
- **Waiting Queue**: Users can join a FIFO queue for a show. When a seat becomes available, `process_waiting_queue` assigns it to the next user automatically.
