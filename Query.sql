-- =========================================================================
-- 1. CREATE USERS TABLE
-- =========================================================================


CREATE TABLE Users (
  user_id INT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  full_name VARCHAR(70) NOT NULL,
  email VARCHAR(100) UNIQUE NOT NULL,
  role VARCHAR(20) DEFAULT 'Football Fan' CHECK (role IN ('Ticket Manager', 'Football Fan')),
  phone_number VARCHAR(15)
);




-- =========================================================================
-- 2. CREATE MATCHES TABLE
-- =========================================================================
CREATE TABLE Matches (
  match_id INT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  fixture VARCHAR(100) NOT NULL,
  tournament_category VARCHAR(50) NOT NULL,
  base_ticket_price NUMERIC(10, 2) NOT NULL,
  match_status VARCHAR(20) DEFAULT 'Available' CHECK (
    match_status IN (
      'Available',
      'Selling Fast',
      'Sold Out',
      'Postponed'
    )
  )
);



-- =========================================================================
-- 3. CREATE BOOKINGS TABLE
-- =========================================================================

CREATE TABLE Bookings (
  booking_id INT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  user_id INT REFERENCES Users (user_id) NOT NULL,
  match_id INT REFERENCES Matches (match_id)NOT NULL,
  seat_number VARCHAR(10),
  payment_status VARCHAR(20) default 'Pending' CHECK (
    payment_status IN ('Pending', 'Confirmed', 'Cancelled', 'Refunded')
  ),
  total_cost NUMERIC(10, 2) NOT NULL
);




-- =========================================================================
-- DATA SEEDING: INSERT SAMPLE DATA INTO USERS
-- =========================================================================
INSERT INTO Users ( full_name, email, role, phone_number) VALUES
( 'Tanvir Rahman', 'tanvir@mail.com', 'Football Fan', '+8801711111111'),
( 'Asif Haque', 'asif@mail.com', 'Football Fan', '+8801722222222'),
( 'Sajjad Rahman', 'sajjad@mail.com', 'Ticket Manager', '+8801733333333'),
( 'Jannat Ara', 'jannat@mail.com', 'Football Fan', NULL);


-- =========================================================================
-- DATA SEEDING: INSERT SAMPLE DATA INTO MATCHES
-- =========================================================================
INSERT INTO Matches ( fixture, tournament_category, base_ticket_price, match_status) VALUES
( 'Real Madrid vs Barcelona', 'Champions League', 150.00, 'Available'),
( 'Man City vs Liverpool', 'Premier League', 120.00, 'Selling Fast'),
( 'Bayern Munich vs PSG', 'Champions League', 130.00, 'Available'),
( 'AC Milan vs Inter Milan', 'Serie A', 90.00, 'Sold Out'),
( 'Juventus vs Roma', 'Serie A', 80.00, 'Available');



-- =========================================================================
-- DATA SEEDING: INSERT SAMPLE DATA INTO BOOKINGS
-- =========================================================================
INSERT INTO Bookings ( user_id, match_id, seat_number, payment_status, total_cost) VALUES
( 1, 1, 'A-12', 'Confirmed', 150.00),
( 1, 2, 'B-04', 'Confirmed', 120.00),
( 2, 1, 'A-13', 'Confirmed', 150.00),
( 2, 1, NULL, NULL, 150.00),
( 3, 2, 'C-20', 'Pending', 120.00);



-- Assignment Queries


-- Query 1: Retrieve all upcoming football matches belonging to the 'Champions League' where the match status is 'Available'.
select
  match_id,
  fixture,
  base_ticket_price
from
  matches
where
  tournament_category = 'Champions League'
  and match_status = 'Available';


  -- Query 2: Search for all users whose full names start with 'Tanvir' or contain the phrase 'Haque' (case-insensitive).
select
  user_id,
  full_name,
  email
from
  users
where
  full_name ilike 'Tanvir%'
  or full_name ilike '%Haque%';


  -- Query 3: Retrieve all booking records where the payment status is missing (NULL), replacing the empty result with 'Action Required'.
select
  booking_id,
  user_id,
  match_id,
  coalesce(payment_status, 'Action Required') as "systematic_status"
from
  bookings
where
  payment_status is null;


  -- Query 4: Retrieve match booking details along with the User's full name and the scheduled Match fixture teams.
select
  bookings.booking_id,
  users.full_name,
  matches.fixture,
  bookings.total_cost
FROM
  bookings
  inner join users ON bookings.user_id = users.user_id
  inner join matches ON bookings.match_id = matches.match_id;


-- Query 5: Display a comprehensive list of all users and their booking IDs, ensuring that fans who have never bought a ticket are still listed.
select
  users.user_id,
  users.full_name,
  bookings.booking_id
from
  users
  left join bookings on bookings.user_id = users.user_id;


  -- Query 6: Find all ticket bookings where the total cost is strictly higher than the average cost of all ticket bookings.
select
  booking_id,
  match_id,
  total_cost
from
  bookings
where
  total_cost > (
    select
      avg(total_cost)
    from
      bookings
  );


  -- Query 7: Retrieve the top 2 most expensive matches sorted by base ticket price, skipping the absolute highest premium match.
select
  match_id,
  fixture,
  base_ticket_price
from
  matches
order by
  base_ticket_price desc
limit
  2
offset
  1;