-- EventHive — Database · queries.sql
-- Database: PostgreSQL
-- Tables used: users, events, bookings


-- Query 1
-- Booking history: every matching booking with the attendee's name and event details.
-- INNER JOIN across all three tables, oldest booking ID first.
SELECT
    b.id AS booking_id,
    u.name AS attendee_name,
    e.id AS event_id,
    e.title AS event_title,
    b.tickets_booked,
    b.total_price,
    b.status
FROM bookings AS b
INNER JOIN users AS u
    ON b.attendee_id = u.id
INNER JOIN events AS e
    ON b.event_id = e.id
ORDER BY b.id ASC;


-- Query 2
-- Unbooked events: events that have never received any bookings.
-- NOT EXISTS subquery, ordered by event ID in ascending order.
SELECT
    e.id AS event_id,
    e.title,
    e.category
FROM events AS e
WHERE NOT EXISTS (
    SELECT *
    FROM bookings AS b
    WHERE b.event_id = e.id
)
ORDER BY e.id ASC;

-- Query 3
-- Upcoming tech events: events with at least one available seat
-- scheduled on or after February 1, 2027, at 9:00 AM (UTC+06).
-- WHERE clause for filtering, earliest event date first,
-- followed by event ID.
SELECT
    id AS event_id,
    title,
    available_seats,
    price
FROM
    events
WHERE
    category = 'tech'
    AND available_seats >= 1
    AND date >= '2027-02-01 09:00:00+06'
ORDER BY
    date ASC,
    id ASC;

-- Query 4
-- Event performance: confirmed booking count, tickets sold,
-- and total revenue for events with more than two confirmed bookings.
-- INNER JOIN, aggregate functions, GROUP BY and HAVING,
-- highest revenue first, followed by event ID.
SELECT
    e.id AS event_id,
    e.title,
    COUNT(b.id) AS confirmed_bookings,
    SUM(b.tickets_booked) AS tickets_sold,
    SUM(b.total_price) AS revenue
FROM events AS e
INNER JOIN bookings AS b
    ON e.id = b.event_id
WHERE b.status = 'confirmed'
GROUP BY e.id, e.title
HAVING COUNT(b.id) > 2
ORDER BY revenue DESC, e.id ASC;


