CREATE TABLE user_attributes (
  user_id text,
  creation_app_platform text,
  user_created_on date,
  user_retained_4_weeks boolean
);

COPY user_attributes FROM '$path_to_repo/test_data/user_attributes.csv' CSV HEADER;
