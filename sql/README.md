# SQL Queries

---

##### Data Modeling and DDL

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
---
