# Advanced Ticket Booking System
## MCA Practical Mini Project — Transactions & Locking (Oracle SQL)

A high-concurrency ticket booking system demonstrating advanced Oracle SQL concepts including 
pessimistic/optimistic locking, deadlock simulation, isolation levels, and rollback handling.

---

## Tech Stack
- Oracle Database (SQL*Plus / SQL Developer)
- PL/SQL Procedures & Anonymous Blocks

---

## Setup Instructions

1. Connect to Oracle as your user:
   ```sql
   CONNECT your_username/your_password@XE;
   ```

2. Run scripts in order:
   ```
   @schema/01_create_tables.sql
   @procedures/02_booking_procedure.sql
   @queries/03_parallel_booking.sql
   ... and so on
   ```

---

## Concepts Covered

| Q# | Concept |
|----|---------|
| Q1 | Database Design — PK, FK, Constraints |
| Q2 | Pessimistic Locking — FOR UPDATE NOWAIT |
| Q3 | Parallel Booking — FOR UPDATE SKIP LOCKED |
| Q4 | Deadlock Simulation & Prevention |
| Q5 | Optimistic Locking — Version Column |
| Q6 | Failure & Rollback Handling |
| Q7 | Isolation Levels — READ COMMITTED vs SERIALIZABLE |
| Q8 | Auto-release Timeout + Waiting Queue (Bonus) |

---

## Expected Outcomes
- No double booking under concurrent load
- Safe transaction handling with proper COMMIT/ROLLBACK
- Efficient multi-user seat allocation



## Project Structure
ticket-booking-system/
├── README.md
├── schema/
│   └── 01_create_tables.sql
├── procedures/
│   └── 02_booking_procedure.sql
├── queries/
│   ├── 03_parallel_booking.sql
│   ├── 04_deadlock_simulation.sql
│   ├── 05_optimistic_locking.sql
│   ├── 06_failure_rollback.sql
│   ├── 07_isolation_levels.sql
│   └── 08_bonus_auto_release_queue.sql
└── docs/
    └── explanation.md