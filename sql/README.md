# Introduction

This project implements a PostgreSQL-based data management solution for a recreational club booking system. The objective is to design a relational database that stores member information, facility details, and booking activity, and then answer business questions using SQL queries.  

The system supports administrators who need to analyze usage trends, manage facilities, and maintain member records. The database enables tasks such as tracking bookings, calculating facility utilization, identifying member behavior, and generating operational insights.  

The project demonstrates practical database engineering skills including schema design (DDL), data manipulation (CRUD), joins, aggregations, window functions, and reporting queries.  

Technologies used include **PostgreSQL, SQL, Docker, Bash, Git, and Linux CLI tools**, ensuring the solution is portable, reproducible, and easy to deploy in a containerized environment.


# SQL Queries

## Data Modeling and DDL

```sql
CREATE SCHEMA IF NOT EXISTS cd;

CREATE TABLE cd.members (
	memid INTEGER PRIMARY KEY,
	surname VARCHAR(200) NOT NULL,
	firstname VARCHAR(200) NOT NULL,
	address VARCHAR(300),
	zipcode INTEGER,
	telephone VARCHAR(20),
	recommendedby INTEGER,
	joindate TIMESTAMP NOT NULL,
	FOREIGN KEY (recommendedby) REFERENCES cd.members(memid)
)

CREATE TABLE cd.facilities (
	facid INTEGER PRIMARY KEY,
	name VARCHAR(200) NOT NULL,
	membercost NUMERIC NOT NULL,
	guestcost NUMERIC NOT NULL,
	initialoutlay NUMERIC NOT NULL,
	monthlymaintenance NUMERIC NOT NULL
);

CREATE TABLE cd.bookings (
	bookid INTEGER PRIMARY KEY,
	facid INTEGER NOT NULL,
	memid INTEGER NOT NULL,
	starttime TIMESTAMP NOT NULL,
	slots INTEGER NOT NULL,
	FOREIGN KEY (facid) REFERENCES cd.facilities(facid),
	FOREIGN KEY (memid) REFERENCES cd.members(memid)
);
```

## Part 1: Modifying Data
 
###### Question 1: Insert a new facility
 
The club is adding a new facility, a spa. Add it to the facilities table with `facid` 9, name `'Spa'`, member cost 20, guest cost 30, initial outlay 100000 and monthly maintenance 800.
 
```sql
INSERT INTO cd.facilities (facid, name, membercost, guestcost, initialoutlay, monthlymaintenance)
VALUES (9, 'Spa', 20, 30, 100000, 800);
```
 
###### Question 2: Insert with a generated `facid`
 
Add the spa again, but generate the next `facid` automatically instead of hard-coding it.
 
```sql
INSERT INTO cd.facilities (facid, name, membercost, guestcost, initialoutlay, monthlymaintenance)
VALUES (
    (SELECT MAX(facid + 1) FROM cd.facilities),
    'Spa', 20, 30, 100000, 800
);
```
 
*Approach:* A scalar subquery computes the next id. It runs inside the same statement, so no constant is needed.
 
###### Question 3: Update a value
 
The initial outlay of the second tennis court was entered incorrectly. Fix it to 10000.
 
```sql
UPDATE cd.facilities
SET initialoutlay = 10000
WHERE name = 'Tennis Court 2';
```
 
###### Question 4: Update using values from another row
 
Make the second tennis court cost 10% more than the first, without using constant prices so the statement is reusable.
 
```sql
UPDATE cd.facilities
SET membercost = (SELECT membercost * 1.1 FROM cd.facilities WHERE name = 'Tennis Court 1'),
    guestcost  = (SELECT guestcost * 1.1 FROM cd.facilities WHERE name = 'Tennis Court 1')
WHERE name = 'Tennis Court 2';
```
 
###### Question 5: Delete all bookings
 
As part of a clear-out, delete all bookings from `cd.bookings`.
 
```sql
DELETE FROM cd.bookings;
```
 
*Note:* `TRUNCATE cd.bookings;` does the same job faster, but it cannot be filtered and skips row triggers.
 
###### Question 6: Delete a specific member
 
Remove member 37, who has never made a booking.
 
```sql
DELETE FROM cd.members
WHERE memid = 37;
```
 
*Note:* This succeeds because no booking references member 37, so the foreign key is not violated.
 
## Part 2: Basics
 
###### Question 7: Facilities with a small member fee
 
List facilities that charge members a fee, where that fee is less than 1/50th of the monthly maintenance cost. Return `facid`, name, member cost and monthly maintenance.
 
```sql
SELECT facid, name, membercost, monthlymaintenance
FROM cd.facilities
WHERE membercost < monthlymaintenance / 50
  AND membercost > 0;
```
 
###### Question 8: Facilities with "Tennis" in the name
 
```sql
SELECT *
FROM cd.facilities
WHERE name LIKE '%Tennis%';
```
 
*Note:* `LIKE` is case-sensitive in PostgreSQL. Use `ILIKE` for a case-insensitive match.
 
###### Question 9: Facilities with ID 1 and 5, without `OR`
 
```sql
SELECT *
FROM cd.facilities
WHERE facid IN (1, 5);
```
 
###### Question 10: Members who joined after September 2012
 
Return `memid`, surname, first name and join date of members who joined after the start of September 2012.
 
```sql
SELECT memid, surname, firstname, joindate
FROM cd.members
WHERE joindate > '2012-09-01';
```
 
###### Question 11: Combined list of surnames and facility names
 
```sql
SELECT surname
FROM cd.members
UNION
SELECT name
FROM cd.facilities;
```
 
*Note:* `UNION` removes duplicates. Use `UNION ALL` to keep them.
 
## Part 3: Joins
 
###### Question 12: Booking start times for David Farrell
 
```sql
SELECT starttime
FROM cd.bookings b
INNER JOIN cd.members m
    ON b.memid = m.memid
WHERE firstname = 'David'
  AND surname = 'Farrell';
```
 
###### Question 13: Tennis court bookings on 2012-09-21
 
Return start time and facility name pairs for tennis courts on `2012-09-21`, ordered by time.
 
```sql
SELECT starttime AS start, name
FROM cd.bookings b
JOIN cd.facilities f
    ON b.facid = f.facid
WHERE f.name LIKE 'Tennis Court%'
  AND b.starttime > '2012-09-21'
  AND b.starttime < '2012-09-22'
ORDER BY start;
```
 
###### Question 14: All members and who recommended them
 
List all members with the member who recommended them (if any), ordered by surname and first name.
 
```sql
SELECT mem.firstname AS memfname,
       mem.surname   AS memsname,
       res.firstname AS recfname,
       res.surname   AS recsname
FROM cd.members mem
LEFT JOIN cd.members res
    ON mem.recommendedby = res.memid
ORDER BY memsname, memfname;
```
 
*Approach:* A **self left join** keeps members who were not recommended by anyone.
 
###### Question 15: Members who have recommended another member
 
No duplicates, ordered by surname and first name.
 
```sql
SELECT DISTINCT mem.firstname, mem.surname
FROM cd.members mem
JOIN cd.members ref
    ON mem.memid = ref.recommendedby
ORDER BY mem.surname, mem.firstname;
```
 
###### Question 16: Members and recommenders, without joins
 
Output each member and their recommender as formatted name columns, with no duplicates and no joins.
 
```sql
SELECT DISTINCT
    m.firstname || ' ' || m.surname AS member,
    (SELECT r.firstname || ' ' || r.surname
     FROM cd.members r
     WHERE r.memid = m.recommendedby) AS recommender
FROM cd.members m;
```
 
*Approach:* A **correlated scalar subquery** looks up each member's recommender row by row.
 
## Part 4: Aggregation
 
###### Question 17: Recommendations made by each member
 
```sql
SELECT recommendedby, COUNT(*)
FROM cd.members
WHERE recommendedby IS NOT NULL
GROUP BY recommendedby
ORDER BY recommendedby;
```
 
###### Question 18: Total slots booked per facility
 
```sql
SELECT facid, SUM(slots) AS total_slots
FROM cd.bookings
GROUP BY facid
ORDER BY facid;
```
 
###### Question 19: Slots booked per facility in September 2012
 
Sorted by number of slots.
 
```sql
SELECT facid, SUM(slots) AS total_slots
FROM cd.bookings
WHERE starttime > '2012-09-01'
  AND starttime < '2012-10-01'
GROUP BY facid
ORDER BY total_slots;
```
 
###### Question 20: Slots booked per facility per month in 2012
 
```sql
SELECT facid,
       EXTRACT(MONTH FROM starttime) AS month,
       SUM(slots) AS total_slots
FROM cd.bookings
WHERE starttime > '2012-01-01'
  AND starttime < '2013-01-01'
GROUP BY facid, month
ORDER BY facid, month, total_slots;
```
 
###### Question 21: Members who have made at least one booking
 
Count the total number of members, including guests, with at least one booking.
 
```sql
SELECT COUNT(DISTINCT memid)
FROM cd.bookings
WHERE slots > 0;
```
 
###### Question 22: Each member's first booking after September 1st 2012
 
Include member name and id, ordered by member id.
 
```sql
SELECT m.surname, m.firstname, b.memid, MIN(b.starttime)
FROM cd.members m
JOIN cd.bookings b
    ON m.memid = b.memid
WHERE b.starttime > '2012-09-01'
GROUP BY m.surname, m.firstname, b.memid
ORDER BY b.memid;
```
 
###### Question 23: Member names, each row with the total member count
 
Ordered by join date, including guests.
 
```sql
SELECT (SELECT COUNT(*) FROM cd.members) AS count,
       firstname,
       surname
FROM cd.members
ORDER BY joindate;
```
 
###### Question 24: Numbered list of members
 
Produce a monotonically increasing numbered list of members (including guests), ordered by join date. Member IDs are not guaranteed to be sequential.
 
```sql
SELECT ROW_NUMBER() OVER () AS row_number, firstname, surname
FROM cd.members
ORDER BY joindate;
```
 
###### Question 25: Facility with the most slots booked
 
Output the facility id with the highest number of slots booked. In the event of a tie, output all tying results.
 
```sql
SELECT facid, total
FROM (
    SELECT facid,
           SUM(slots) AS total,
           RANK() OVER (ORDER BY SUM(slots) DESC) AS rank
    FROM cd.bookings
    GROUP BY facid
) AS ranked
WHERE rank = 1;
```
 
*Approach:* `RANK()` gives tied rows the same rank, so every tying facility is returned. Window functions cannot be filtered in `WHERE` directly, so the ranking happens in a subquery.
 
## Part 5: String Functions
 
###### Question 26: Names formatted as 'Surname, Firstname'
 
```sql
SELECT surname || ', ' || firstname AS name
FROM cd.members;
```
 
###### Question 27: Telephone numbers containing parentheses
 
Return the member id and telephone number, sorted by member id.
 
```sql
SELECT memid, telephone
FROM cd.members
WHERE telephone LIKE '%(___)%'
ORDER BY memid;
```
 
*Note:* `_` matches exactly one character and `%` matches any number, so `(___)` matches a three-character area code in brackets.
 
###### Question 28: Members per starting letter of surname
 
Sort by letter. Letters with a count of 0 can be skipped.
 
```sql
SELECT SUBSTRING(surname, 1, 1) AS letter, COUNT(*)
FROM cd.members
GROUP BY letter
ORDER BY letter;
```
