-- 1) Create the database
CREATE DATABASE IF NOT EXISTS netflix_db CHARACTER SET utf8mb4;

-- 2) Load the data by running notebooks/04_load_to_mysql.ipynb

-- 3) Run once, after loading: add the keys that link the tables
USE netflix_db;
ALTER TABLE titles ADD PRIMARY KEY (show_id);
ALTER TABLE title_country  ADD FOREIGN KEY (show_id) REFERENCES titles(show_id);
ALTER TABLE title_genre    ADD FOREIGN KEY (show_id) REFERENCES titles(show_id);
ALTER TABLE title_director ADD FOREIGN KEY (show_id) REFERENCES titles(show_id);
ALTER TABLE title_cast     ADD FOREIGN KEY (show_id) REFERENCES titles(show_id);
