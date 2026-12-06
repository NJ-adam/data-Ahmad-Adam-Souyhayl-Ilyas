-- Lab 8 - Part 3: every CREATE INDEX / DROP INDEX in order
USE rlms_perf;

-- Task 8
CREATE INDEX ix_status ON Reservation (status);

-- Task 9 (rejected: low selectivity, random clustered-index lookups)
DROP INDEX ix_status ON Reservation;

-- Task 10 - candidate 1: equality column first, then range column
CREATE INDEX ix_sp ON Reservation (status, plannedStart);
DROP INDEX ix_sp ON Reservation;

-- Task 10 - candidate 2: range column first
CREATE INDEX ix_ps ON Reservation (plannedStart, status);
DROP INDEX ix_ps ON Reservation;

-- Task 11 - covering index (kept for the rest of the lab)
CREATE INDEX ix_cover ON Reservation (status, plannedStart, plannedEnd);
