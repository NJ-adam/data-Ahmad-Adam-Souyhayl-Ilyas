-- ============================================================
-- tablespaces.sql -- Lab 8 Part 5 (Tasks 19-21)
-- Author: Ilyas
-- ============================================================

USE rlms_perf;

-- Task 19: Check innodb_file_per_table, list database files, and measure index disk overhead
SHOW VARIABLES LIKE 'innodb_file_per_table';

SELECT FILE_NAME
FROM information_schema.FILES
WHERE FILE_NAME LIKE '%rlms_perf%';

SELECT NAME, ROUND(FILE_SIZE/1048576) AS sizeMB
FROM information_schema.INNODB_TABLESPACES
WHERE NAME LIKE 'rlms_perf/%'
ORDER BY FILE_SIZE DESC;

-- Task 20: Create general tablespace for archived data and verify
CREATE TABLESPACE rlms_arch
    ADD DATAFILE 'rlms_arch.ibd' ENGINE = InnoDB;

CREATE TABLE ReservationArchive2025Q1 (
    resId        INT PRIMARY KEY,
    plannedStart DATETIME NOT NULL,
    plannedEnd   TIMESTAMP NOT NULL,
    status       VARCHAR(20) NOT NULL,
    madeByPid    INT NOT NULL
) TABLESPACE rlms_arch;

INSERT INTO ReservationArchive2025Q1
SELECT resId, plannedStart, plannedEnd, status, madeByPid
FROM Reservation
WHERE plannedStart < '2025-04-01';

SELECT NAME, SPACE_TYPE
FROM information_schema.INNODB_TABLESPACES
WHERE NAME = 'rlms_arch';

-- Task 20 (expected failure when moving a partitioned table to a general tablespace):
-- Error message: ERROR 1478 (HY000) at line 1: InnoDB : A partitioned table is not allowed in a shared tablespace.
-- ALTER TABLE ReservationP TABLESPACE rlms_arch;

-- Task 21 (Architectural justification for rlms_arch):
-- Placing ReservationArchive2025Q1 in a dedicated general tablespace (rlms_arch.ibd) is motivated
-- by independent backup and cold-data lifecycle management: read-only archived quarters are isolated
-- from active transactional tables so regular incremental/full backups skip static historical data
-- while avoiding file-per-table proliferation.
