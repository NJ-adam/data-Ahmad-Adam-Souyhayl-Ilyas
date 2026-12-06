USE rlms_perf;
SET SESSION time_zone = '+00:00';

-- 15(a) Original primary key, testing the partition-key restriction.
-- Error Code: 1503. A PRIMARY KEY must include all columns in the table's partitioning function (prefixed columns are not considered).
/*
CREATE TABLE ReservationP (
    resId INT NOT NULL,
    submissionTS TIMESTAMP NOT NULL,
    plannedStart DATETIME NOT NULL,
    plannedEnd TIMESTAMP NOT NULL,
    purpose VARCHAR(255) NOT NULL,
    status VARCHAR(20) NOT NULL DEFAULT 'Pending',
    madeByPid INT NOT NULL,
    projectCode VARCHAR(50) NOT NULL,
    approverPid INT,
    PRIMARY KEY (resId)
) ENGINE = InnoDB
PARTITION BY RANGE COLUMNS (plannedStart) (
    PARTITION p2025q1 VALUES LESS THAN ('2025-04-01'),
    PARTITION p2025q2 VALUES LESS THAN ('2025-07-01'),
    PARTITION p2025q3 VALUES LESS THAN ('2025-10-01'),
    PARTITION p2025q4 VALUES LESS THAN ('2026-01-01'),
    PARTITION p2026q1 VALUES LESS THAN ('2026-04-01'),
    PARTITION p2026q2 VALUES LESS THAN ('2026-07-01'),
    PARTITION p2026q3 VALUES LESS THAN ('2026-10-01'),
    PARTITION p2026q4 VALUES LESS THAN ('2027-01-01'),
    PARTITION pmax VALUES LESS THAN (MAXVALUE)
);
*/

-- 15(b) Partition column included in the primary key, with the three foreign keys.
-- Error Code: 1506. Foreign keys are not yet supported in conjunction with partitioning
/*
CREATE TABLE ReservationP (
    resId INT NOT NULL,
    submissionTS TIMESTAMP NOT NULL,
    plannedStart DATETIME NOT NULL,
    plannedEnd TIMESTAMP NOT NULL,
    purpose VARCHAR(255) NOT NULL,
    status VARCHAR(20) NOT NULL DEFAULT 'Pending',
    madeByPid INT NOT NULL,
    projectCode VARCHAR(50) NOT NULL,
    approverPid INT,
    PRIMARY KEY (resId, plannedStart),
    FOREIGN KEY (madeByPid) REFERENCES Person(pid),
    FOREIGN KEY (projectCode) REFERENCES ResearchProject(code),
    FOREIGN KEY (approverPid) REFERENCES Person(pid) ON DELETE SET NULL
) ENGINE = InnoDB
PARTITION BY RANGE COLUMNS (plannedStart) (
    PARTITION p2025q1 VALUES LESS THAN ('2025-04-01'),
    PARTITION p2025q2 VALUES LESS THAN ('2025-07-01'),
    PARTITION p2025q3 VALUES LESS THAN ('2025-10-01'),
    PARTITION p2025q4 VALUES LESS THAN ('2026-01-01'),
    PARTITION p2026q1 VALUES LESS THAN ('2026-04-01'),
    PARTITION p2026q2 VALUES LESS THAN ('2026-07-01'),
    PARTITION p2026q3 VALUES LESS THAN ('2026-10-01'),
    PARTITION p2026q4 VALUES LESS THAN ('2027-01-01'),
    PARTITION pmax VALUES LESS THAN (MAXVALUE)
);
*/

-- 15(c) Working table for the quarterly partition experiments.
CREATE TABLE ReservationP (
    resId INT NOT NULL,
    submissionTS TIMESTAMP NOT NULL,
    plannedStart DATETIME NOT NULL,
    plannedEnd TIMESTAMP NOT NULL,
    purpose VARCHAR(255) NOT NULL,
    status VARCHAR(20) NOT NULL DEFAULT 'Pending',
    madeByPid INT NOT NULL,
    projectCode VARCHAR(50) NOT NULL,
    approverPid INT,
    PRIMARY KEY (resId, plannedStart)
) ENGINE = InnoDB
PARTITION BY RANGE COLUMNS (plannedStart) (
    PARTITION p2025q1 VALUES LESS THAN ('2025-04-01'),
    PARTITION p2025q2 VALUES LESS THAN ('2025-07-01'),
    PARTITION p2025q3 VALUES LESS THAN ('2025-10-01'),
    PARTITION p2025q4 VALUES LESS THAN ('2026-01-01'),
    PARTITION p2026q1 VALUES LESS THAN ('2026-04-01'),
    PARTITION p2026q2 VALUES LESS THAN ('2026-07-01'),
    PARTITION p2026q3 VALUES LESS THAN ('2026-10-01'),
    PARTITION p2026q4 VALUES LESS THAN ('2027-01-01'),
    PARTITION pmax VALUES LESS THAN (MAXVALUE)
);

INSERT INTO ReservationP SELECT * FROM Reservation;
SELECT COUNT(*) AS reservationp_rows FROM ReservationP;

-- Task 16: capture all three plans before measuring either count.
EXPLAIN SELECT COUNT(*) FROM ReservationP
WHERE plannedStart >= '2026-07-01'
  AND plannedStart < '2026-10-01';

EXPLAIN SELECT COUNT(*) FROM Reservation IGNORE INDEX (ix_cover)
WHERE plannedStart >= '2026-07-01'
  AND plannedStart < '2026-10-01';

EXPLAIN SELECT COUNT(*) FROM ReservationP
WHERE MONTH(plannedStart) = 9;

-- Execute each range count three times for the measurement table.
SELECT COUNT(*) FROM ReservationP
WHERE plannedStart >= '2026-07-01'
  AND plannedStart < '2026-10-01';

SELECT COUNT(*) FROM Reservation IGNORE INDEX (ix_cover)
WHERE plannedStart >= '2026-07-01'
  AND plannedStart < '2026-10-01';

-- Task 17: compare partition row estimates before and after updating statistics.
SELECT PARTITION_NAME, TABLE_ROWS
FROM information_schema.PARTITIONS
WHERE TABLE_SCHEMA = 'rlms_perf'
  AND TABLE_NAME = 'ReservationP'
ORDER BY PARTITION_ORDINAL_POSITION;

ANALYZE TABLE ReservationP;

SELECT PARTITION_NAME, TABLE_ROWS
FROM information_schema.PARTITIONS
WHERE TABLE_SCHEMA = 'rlms_perf'
  AND TABLE_NAME = 'ReservationP'
ORDER BY PARTITION_ORDINAL_POSITION;

-- Verify whether the catch-all partition really is empty.
SELECT COUNT(*) AS actual_pmax_rows
FROM ReservationP
WHERE plannedStart >= '2027-01-01';

-- Task 18: compare row deletion and restoration with dropping Q1 2025.
EXPLAIN DELETE FROM ReservationP WHERE plannedStart < '2025-04-01';

EXPLAIN INSERT INTO ReservationP
SELECT * FROM Reservation WHERE plannedStart < '2025-04-01';

DELETE FROM ReservationP WHERE plannedStart < '2025-04-01';

INSERT INTO ReservationP
SELECT * FROM Reservation WHERE plannedStart < '2025-04-01';

-- For repeat drop timings, rebuild the copy with Task 15(c) before each trial.
ALTER TABLE ReservationP DROP PARTITION p2025q1;

SELECT COUNT(*) AS archived_quarter_remaining
FROM ReservationP
WHERE plannedStart < '2025-04-01';

SELECT COUNT(*) AS partitioned_rows_remaining FROM ReservationP;

SELECT COUNT(*) AS source_quarter_rows
FROM Reservation
WHERE plannedStart < '2025-04-01';

SELECT COUNT(*) AS source_rows FROM Reservation;
