--
SQL PRACTICE QUESTIONS
--

--
PART : 1 Modifying Data
--

-- Q1 
-- The club is adding a new facility - a spa. We need to add it into the facilities table. Use the following values:
-- facid: 9, Name: 'Spa', membercost: 20, guestcost: 30, initialoutlay: 100000, monthlymaintenance: 800.
INSERT INTO cd.facilities (facid,name,membercost,guestcost,initialoutlay,monthlymaintenance)
VALUES (9,'Spa',20,30,100000,800);

-- Q2 
-- Let's try adding the spa to the facilities table again. This time, though, we want to automatically generate the value for the next facid, rather than specifying it as a constant. Use the following values for everything else:
-- Name: 'Spa', membercost: 20, guestcost: 30, initialoutlay: 100000, monthlymaintenance: 800.
INSERT INTO cd.facilities (facid,name,membercost,guestcost,initialoutlay,monthlymaintenance)
VALUES ((select MAX(facid + 1) from cd.facilities),'Spa',20,30,100000,800);

-- Q3
-- We made a mistake when entering the data for the second tennis court. The initial outlay was 10000 rather than 8000: you need to alter the data to fix the error.
UPDATE cd.facilities
SET initialoutlay = 10000
WHERE name = 'Tennis Court 2';

-- Q4
-- We want to alter the price of the second tennis court so that it costs 10% more than the first one. Try to do this without using constant values for the prices, so that we can reuse the statement if we want to.
UPDATE cd.facilities
SET membercost = (SELECT membercost * 1.1 FROM cd.facilities WHERE name = 'Tennis Court 1'),
	guestcost = (SELECT guestcost * 1.1 FROM cd.facilities WHERE name = 'Tennis Court 1')
WHERE name = 'Tennis Court 2';

-- Q5
-- As part of a clearout of our database, we want to delete all bookings from the cd.bookings table. How can we accomplish this?
DELETE FROM cd.bookings;

-- Q6
-- We want to remove member 37, who has never made a booking, from our database. How can we achieve that?
DELETE FROM cd.members
WHERE memid = 37;

--
Basics
-- 

-- Q7
-- How can you produce a list of facilities that charge a fee to members, and that fee is less than 1/50th of the monthly maintenance cost? Return the facid, facility name, member cost, and monthly maintenance of the facilities in question.
SELECT facid, name, membercost, monthlymaintenance 
FROM cd.facilities
WHERE membercost < monthlymaintenance/50
AND membercost>0;

-- Q8
-- How can you produce a list of all facilities with the word 'Tennis' in their name?
SELECT * FROM cd.facilities
WHERE name LIKE '%Tennis%';

-- Q9
-- How can you retrieve the details of facilities with ID 1 and 5? Try to do it without using the OR operator.
SELECT * FROM cd.facilities
WHERE facid in (1,5);

-- Q10
-- How can you produce a list of members who joined after the start of September 2012? Return the memid, surname, firstname, and joindate of the members in question.
SELECT memid,surname,firstname,joindate FROM cd.members
WHERE joindate > '2012-09-01';

-- Q11
-- You, for some reason, want a combined list of all surnames and all facility names. Yes, this is a contrived example :-). Produce that list!
SELECT surname FROM cd.members
UNION
SELECT name FROM cd.facilities;

--
JOIN
--

-- Q12
-- How can you produce a list of the start times for bookings by members named 'David Farrell'?
SELECT starttime FROM cd.bookings b
INNER JOIN cd.members m
	ON b.memid = m.memid
WHERE firstname = 'David' AND surname = 'Farrell';

-- Q13
-- How can you produce a list of the start times for bookings for tennis courts, for the date '2012-09-21'? Return a list of start time and facility name pairings, ordered by the time.
SELECT starttime as start, name  FROM cd.bookings b
JOIN cd.facilities f
	ON b.facid = f.facid
WHERE f.name LIKE 'Tennis Court%' AND b.starttime>'2012-09-21' AND b.starttime<'2012-09-22'
ORDER BY start;

-- Q14
-- How can you output a list of all members, including the individual who recommended them (if any)? Ensure that results are ordered by (surname, firstname).
SELECT mem.firstname as memfname,mem.surname memsname,res.firstname recfname,res.surname recsname 
FROM cd.members mem
LEFT JOIN cd.members res
	ON mem.recommendedby = res.memid 
ORDER BY memsname, memfname;

-- Q15
-- How can you output a list of all members who have recommended another member? Ensure that there are no duplicates in the list, and that results are ordered by (surname, firstname).
SELECT DISTINCT mem.firstname, mem.surname FROM cd.members mem
JOIN cd.members ref
	ON mem.memid = ref.recommendedby
ORDER BY mem.surname, mem.firstname

-- Q16
-- How can you output a list of all members, including the individual who recommended them (if any), without using any joins? Ensure that there are no duplicates in the list, and that each firstname + surname pairing is formatted as a column and ordered.
SELECT DISTINCT m.firstname || ' ' || m.surname as member,
(SELECT r.firstname || ' ' || r.surname
FROM cd.members r
WHERE r.memid = m.recommendedby) as recommender
FROM cd.members m;

--
Aggregation
--

-- Q17
-- Produce a count of the number of recommendations each member has made. Order by member ID.
SELECT recommendedby, COUNT(*)
FROM cd.members
WHERE recommendedby IS NOT NULL
GROUP BY recommendedby
ORDER BY recommendedby;

-- Q18
-- Produce a list of the total number of slots booked per facility. For now, just produce an output table consisting of facility id and slots, sorted by facility id.
SELECT facid, SUM(slots) AS Total_Slots 
FROM cd.bookings
GROUP BY facid
ORDER BY facid;

-- Q19
-- Produce a list of the total number of slots booked per facility in the month of September 2012. Produce an output table consisting of facility id and slots, sorted by the number of slots.
SELECT facid, SUM(slots) AS Total_Slots 
FROM cd.bookings
WHERE starttime > '2012-09-01' AND starttime < '2012-10-01'
GROUP BY facid
ORDER BY Total_Slots;

-- Q20
-- Produce a list of the total number of slots booked per facility in the month of September 2012. Produce an output table consisting of facility id and slots, sorted by the number of slots.
SELECT facid, EXTRACT(month FROM starttime) AS month , SUM(slots) AS Total_Slots 
FROM cd.bookings
WHERE starttime > '2012-01-01' AND starttime < '2013-01-01'
GROUP BY facid, month
ORDER BY facid, month, Total_Slots;

-- Q21
-- Find the total number of members (including guests) who have made at least one booking.
SELECT COUNT(DISTINCT memid) FROM cd.bookings
WHERE slots>0;

-- Q22
-- Produce a list of each member name, id, and their first booking after September 1st 2012. Order by member ID.
SELECT m.surname, m.firstname, b.memid, MIN(b.starttime)
FROM cd.members m
JOIN cd.bookings b
	ON m.memid = b.memid
WHERE b.starttime> '2012-09-01'
GROUP BY m.surname, m.firstname, b.memid
ORDER BY b.memid;

-- Q23
-- Produce a list of member names, with each row containing the total member count. Order by join date, and include guest members.
SELECT (SELECT COUNT(*) FROM cd.members) AS count , firstname, surname
FROM cd.members
ORDER BY joindate;

-- Q24
-- Produce a monotonically increasing numbered list of members (including guests), ordered by their date of joining. Remember that member IDs are not guaranteed to be sequential. Schema
SELECT ROW_NUMBER() OVER() AS row_number, firstname, surname
FROM cd.members
ORDER BY joindate;

-- Q25
-- Output the facility id that has the highest number of slots booked. Ensure that in the event of a tie, all tieing results get output.
SELECT facid, total FROM (
SELECT facid, SUM(slots) total, RANK() over (order by sum(slots) desc) rank
FROM cd.bookings
GROUP BY facid
) AS ranked
WHERE rank =  1;

--
String
--

-- Q26
-- Output the names of all members, formatted as 'Surname, Firstname'
SELECT surname || ', ' || firstname as name
FROM cd.members;

-- Q27
-- You've noticed that the club's member table has telephone numbers with very inconsistent formatting. You'd like to find all the telephone numbers that contain parentheses, returning the member ID and telephone number sorted by member ID.
SELECT memid, telephone
FROM cd.members
WHERE telephone LIKE '%(___)%'
ORDER BY memid;

-- Q28
-- You'd like to produce a count of how many members you have whose surname starts with each letter of the alphabet. Sort by the letter, and don't worry about printing out a letter if the count is 0.
SELECT SUBSTRING(surname,1,1) AS letter, COUNT(*)
FROM cd.members
GROUP BY letter
ORDER BY letter;










