# EventHive | Event Booking System

EventHive is a PostgreSQL database project for organizing events and booking
tickets. Organizers list events, and users reserve one or more tickets per
booking. The four reports in [queries.sql](./queries.sql) cover booking history,
events without bookings, seat availability, and ticket revenue.

## ERD

[View the EventHive entity relationship diagram][erd]

## Database design

Each table has an auto-generated primary key called `id` and two timestamps,
`created_at` and `updated_at`. All fields are required.

| Table      | What one row represents                | Fields and constraints                                                                                                                                                                                                              |
| ---------- | -------------------------------------- | ----------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| `users`    | One account                            | `name`, unique `email`, hashed `password`, and `role`. The role defaults to `attendee` and can also be `organizer`.                                                                                                                 |
| `events`   | One scheduled event                    | `title`, `description`, `category`, `date` (with time zone), `location`, `organizer_id`, `total_seats`, `available_seats`, and `price`. Capacity must be positive. Available seats range from zero to capacity. Prices can be zero. |
| `bookings` | One reservation by a user for an event | `event_id`, `attendee_id`, `tickets_booked` (at least one), `total_price` (zero or more), and `status`. A booking starts as `confirmed` and can become `cancelled`.                                                                 |

## Table relationships

| Relationship            | Cardinality | Foreign key                         | Meaning                                                                  |
| ----------------------- | :---------: | ----------------------------------- | ------------------------------------------------------------------------ |
| User organizes events   |     1:N     | `events.organizer_id` → `users.id`  | An organizer can run zero or more events. Each event has one organizer.  |
| User makes bookings     |     1:N     | `bookings.attendee_id` → `users.id` | A user can make zero or more bookings. Each booking belongs to one user. |
| Event receives bookings |     1:N     | `bookings.event_id` → `events.id`   | An event can have zero or more bookings. Each booking is for one event.  |

**Attendance is many-to-many (M:N).** A user can attend several events, and an
event can have several attendees. The `bookings` table connects them. Each
booking has its own ID, so a user can book the same event more than once.

Both roles can book tickets. An organizer can attend another organizer’s event
but cannot book their own.

## Booking rules

- An event starts with all seats available. A confirmed booking uses the
  requested seats and requires enough remaining capacity.
- Cancelling a booking restores its seats and preserves the booking history.
- The booking total records the ticket quantity multiplied by the price at
  booking time. Later price changes leave earlier totals unchanged.

## SQL reports

The four queries in [queries.sql](./queries.sql) read the stored data without
changing it.

### Query 1 — Booking history

Two `INNER JOIN` operations match each booking to the attendee and the event.
The report includes confirmed and cancelled bookings, shows the original booking
total, and sorts by booking ID in ascending order.

### Query 2 — Events with no booking history

`NOT EXISTS` checks whether any booking references each event. Even a cancelled
booking counts as history. The report lists events with no matching rows in
ascending event ID order.

### Query 3 — Available tech events

`WHERE` and `AND` select events in the `tech` category with at least one
available seat and a start time on or after 1 February 2027 at 09:00 in Dhaka
(`2027-02-01 09:00:00+06`). The report uses the stored `available_seats` value
and sorts by start time, then event ID, both ascending.

### Query 4 — Ticket sales and revenue

`WHERE` keeps confirmed bookings. `GROUP BY` uses the event ID and title so
events with identical titles stay separate. `HAVING COUNT(b.id) > 2` keeps
events with at least three confirmed bookings. `SUM` adds the ticket quantities
and original booking totals. The highest revenue appears first, with the smaller
event ID first when revenue is equal.

For example, Acoustic Night in the sample data sold five tickets across two
confirmed bookings. It falls below the three-booking threshold.

## Viva video

[Watch the four viva answers](https://drive.google.com/file/d/1iXiSEcxSf84rlvtpIdP_qH2hpr8iWyZc/view?usp=drivesdk)

[erd]:
  https://viewer.diagrams.net/?tags=%7B%7D&lightbox=1&viewer-ui=modern&highlight=0000ff&layers=1&nav=1&title=as-2-diagram.drawio&dark=auto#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
