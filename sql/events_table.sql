CREATE TABLE events (
  event_id text,
  event_name text,
  event_at bigint,
  user_id text
);

COPY events FROM '../test_data/events.csv' CSV HEADER;