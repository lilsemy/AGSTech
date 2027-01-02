-- Notifications (in-app). Extends the existing "notification" table from the ER model.
-- Run once in the Supabase SQL Editor (or against a local Postgres) before starting the backend.

-- Which booking a notification belongs to (null for notifications without a booking)
alter table notification add column bookingid bigint references booking(bookingid);

-- When the customer read it (null = unread)
alter table notification add column readat timestamptz;

-- Each event type is sent at most once per booking (also protects reminder jobs from duplicates)
create unique index notification_once_per_booking
    on notification (bookingid, eventtype)
    where bookingid is not null;

-- Fast "my notifications, newest first"
create index notification_inbox on notification (customerid, sentat desc);

-- Shows the name of the status enum type (needed in the Java entity)
select atttypid::regtype as status_type
from pg_attribute
where attrelid = 'notification'::regclass and attname = 'status';
