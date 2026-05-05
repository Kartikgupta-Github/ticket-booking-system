-- ============================================================
-- Q1: Database Design
-- Advanced Ticket Booking System — Table Creation
-- ============================================================

-- Users Table
CREATE TABLE Users (
    user_id   NUMBER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    username  VARCHAR2(50)  NOT NULL UNIQUE,
    email     VARCHAR2(100) NOT NULL UNIQUE,
    created_at DATE DEFAULT SYSDATE
);

-- Shows Table
CREATE TABLE Shows (
    show_id     NUMBER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    show_name   VARCHAR2(100) NOT NULL,
    show_date   DATE NOT NULL,
    venue       VARCHAR2(100),
    total_seats NUMBER NOT NULL
);

-- Seats Table
CREATE TABLE Seats (
    seat_id   NUMBER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    show_id   NUMBER NOT NULL,
    seat_no   VARCHAR2(10) NOT NULL,
    status    VARCHAR2(10) DEFAULT 'AVAILABLE'
                CHECK (status IN ('AVAILABLE', 'BOOKED', 'LOCKED')),
    version   NUMBER DEFAULT 0,          -- used in Q5 optimistic locking
    locked_at DATE,                       -- used in Q8 auto-release
    CONSTRAINT fk_seat_show FOREIGN KEY (show_id) REFERENCES Shows(show_id),
    CONSTRAINT uq_seat UNIQUE (show_id, seat_no)
);

-- Bookings Table
CREATE TABLE Bookings (
    booking_id  NUMBER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    user_id     NUMBER NOT NULL,
    seat_id     NUMBER NOT NULL,
    booked_at   DATE DEFAULT SYSDATE,
    status      VARCHAR2(10) DEFAULT 'CONFIRMED'
                CHECK (status IN ('CONFIRMED', 'CANCELLED', 'PENDING')),
    CONSTRAINT fk_booking_user FOREIGN KEY (user_id) REFERENCES Users(user_id),
    CONSTRAINT fk_booking_seat FOREIGN KEY (seat_id) REFERENCES Seats(seat_id)
);

-- Waiting Queue Table (for Q8 Bonus)
CREATE TABLE WaitingQueue (
    queue_id   NUMBER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    user_id    NUMBER NOT NULL,
    show_id    NUMBER NOT NULL,
    requested_at DATE DEFAULT SYSDATE,
    CONSTRAINT fk_queue_user FOREIGN KEY (user_id) REFERENCES Users(user_id),
    CONSTRAINT fk_queue_show FOREIGN KEY (show_id) REFERENCES Shows(show_id)
);

-- ---- Sample Data ----
INSERT INTO Users (username, email) VALUES ('alice', 'alice@email.com');
INSERT INTO Users (username, email) VALUES ('bob',   'bob@email.com');
INSERT INTO Users (username, email) VALUES ('charlie','charlie@email.com');

INSERT INTO Shows (show_name, show_date, venue, total_seats)
VALUES ('Rock Concert', TO_DATE('2025-06-15','YYYY-MM-DD'), 'City Arena', 5);

INSERT INTO Seats (show_id, seat_no) VALUES (1, 'A1');
INSERT INTO Seats (show_id, seat_no) VALUES (1, 'A2');
INSERT INTO Seats (show_id, seat_no) VALUES (1, 'A3');
INSERT INTO Seats (show_id, seat_no) VALUES (1, 'A4');
INSERT INTO Seats (show_id, seat_no) VALUES (1, 'A5');

COMMIT;
