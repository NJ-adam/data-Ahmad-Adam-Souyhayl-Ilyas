-- Lab 7 — Part 4: Triggers (MySQL 8.0)
-- RLMS triggers labeled by Lab 7 task, sub-task, timing, and event (18 triggers)
-- Run after the Lab 6 baseline:  mysql -u root -p lab6 < lab7_part4_triggers.sql

USE lab6;

DROP TRIGGER IF EXISTS AdminParticipation;
DROP TRIGGER IF EXISTS CheckAcademic;
DROP TRIGGER IF EXISTS CheckUniqueRoleUpdate;
DROP TRIGGER IF EXISTS CheckUniqueRoleInsert;
DROP TRIGGER IF EXISTS CheckDoubleBooking;
DROP TRIGGER IF EXISTS CheckEquipmentUpdate;
DROP TRIGGER IF EXISTS CheckCertificationEligibility;
DROP TRIGGER IF EXISTS ValidateConsumption;
DROP TRIGGER IF EXISTS UpdateStock;
DROP TRIGGER IF EXISTS MaintenanceStarts;
DROP TRIGGER IF EXISTS MaintenanceResolved;
DROP TRIGGER IF EXISTS CheckStudentDisjointness;
DROP TRIGGER IF EXISTS CheckEmployeeDisjointness;
DROP TRIGGER IF EXISTS FacultyReportsToDean;
DROP TRIGGER IF EXISTS AdministrativeReportsToDean;
DROP TRIGGER IF EXISTS CheckSupervisorChange;
DROP TRIGGER IF EXISTS DeanNoSupervisorInsert;
DROP TRIGGER IF EXISTS DeanNoSupervisorUpdate;

-- ======================================================================
-- Task 1: Enforce Project Participation Rules (PR2–PR4)
-- ======================================================================

-- Task 1.1: Administrative staff cannot participate in research projects (BEFORE INSERT on Participates)
DELIMITER //
CREATE TRIGGER AdminParticipation
BEFORE INSERT ON Participates
FOR EACH ROW
BEGIN
    IF EXISTS (
        SELECT *
        FROM Administrative AS ad
        WHERE ad.pid = NEW.pid
    ) THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Administrative staff cannot participate in research projects.';
    END IF;
END //
DELIMITER ;

-- Task 1.2: A participant with role 'PI' or 'Co-PI' must belong to Academic (BEFORE INSERT on Participates)
DELIMITER //
CREATE TRIGGER CheckAcademic
BEFORE INSERT ON Participates
FOR EACH ROW
BEGIN
    IF NEW.role IN ('PI', 'Co-PI')
       AND NOT EXISTS (
           SELECT *
           FROM Academic AS ac
           WHERE ac.pid = NEW.pid
       ) THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'A PI or Co-PI must belong to Academic staff.';
    END IF;
END //
DELIMITER ;

-- Task 1.3: At most one 'PI' and at most one 'Co-PI' per project (BEFORE UPDATE on Participates)
DELIMITER //
CREATE TRIGGER CheckUniqueRoleUpdate
BEFORE UPDATE ON Participates
FOR EACH ROW
BEGIN
    IF NEW.role IN ('PI', 'Co-PI')
       AND EXISTS (
           SELECT *
           FROM Participates AS p
           WHERE p.projectCode = NEW.projectCode
             AND p.role = NEW.role
             AND p.pid <> OLD.pid
       ) THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'A project cannot have more than one PI or more than one Co-PI.';
    END IF;
END //
DELIMITER ;

-- Task 1.4: At most one 'PI' and at most one 'Co-PI' per project (BEFORE INSERT on Participates)
DELIMITER //
CREATE TRIGGER CheckUniqueRoleInsert
BEFORE INSERT ON Participates
FOR EACH ROW
BEGIN
    IF NEW.role IN ('PI', 'Co-PI')
       AND EXISTS (
           SELECT *
           FROM Participates AS p
           WHERE p.projectCode = NEW.projectCode
             AND p.role = NEW.role
       ) THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'A project cannot have more than one PI or more than one Co-PI.';
    END IF;
END //
DELIMITER ;

-- ======================================================================
-- Task 2: Prevent Double Booking of Equipment Units (EQ7)
-- ======================================================================

-- Task 2(a): Adding an equipment unit to a reservation (BEFORE INSERT on Reserves)
DELIMITER //
CREATE TRIGGER CheckDoubleBooking
BEFORE INSERT ON Reserves
FOR EACH ROW
BEGIN
    IF EXISTS (
        SELECT *
        FROM Reservation AS new_r
        WHERE new_r.resId = NEW.resId
          AND new_r.status = 'Approved'
    ) AND EXISTS (
        SELECT *
        FROM Reserves AS re, Reservation AS r
        WHERE re.resId = r.resId
          AND re.serialNo = NEW.serialNo
          AND r.resId <> NEW.resId
          AND r.status = 'Approved'
          AND r.plannedStart < (
              SELECT plannedEnd FROM Reservation WHERE resId = NEW.resId
          )
          AND r.plannedEnd > (
              SELECT plannedStart FROM Reservation WHERE resId = NEW.resId
          )
    ) THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Equipment unit is already booked in an overlapping approved reservation.';
    END IF;
END //
DELIMITER ;

-- Task 2(b): Approving or rescheduling an existing reservation (BEFORE UPDATE on Reservation)
DELIMITER //
CREATE TRIGGER CheckEquipmentUpdate
BEFORE UPDATE ON Reservation
FOR EACH ROW
BEGIN
    IF NEW.status = 'Approved'
       AND EXISTS (
           SELECT *
           FROM Reserves AS re, Reservation AS r, Reserves AS other
           WHERE re.resId = NEW.resId
             AND other.serialNo = re.serialNo
             AND r.resId = other.resId
             AND r.resId <> NEW.resId
             AND r.status = 'Approved'
             AND NEW.plannedStart < r.plannedEnd
             AND NEW.plannedEnd > r.plannedStart
       ) THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Cannot approve or reschedule: an equipment unit has an overlapping approved reservation.';
    END IF;
END //
DELIMITER ;

-- ======================================================================
-- Task 3: Enforce Certification Eligibility for Equipment Reservation (CE5–CE6)
-- ======================================================================

-- Task 3: Verify required certifications are held and valid at plannedStart (BEFORE INSERT on Reserves)
DELIMITER //
CREATE TRIGGER CheckCertificationEligibility
BEFORE INSERT ON Reserves
FOR EACH ROW
BEGIN
    IF EXISTS (
        SELECT *
        FROM Reservation AS re,
             EquipmentUnit AS eu,
             EquipmentModel AS em,
             Requires AS req
        WHERE re.resId = NEW.resId
          AND eu.serialNo = NEW.serialNo
          AND em.modelId = eu.modelId
          AND req.modelId = em.modelId
          AND NOT EXISTS (
              SELECT *
              FROM Holds AS h
              WHERE h.pid = re.madeByPid
                AND h.certCode = req.certCode
                AND h.expirationDate >= DATE(re.plannedStart)
          )
    ) THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Reservation rejected: requester is missing a required or valid certification for this equipment model.';
    END IF;
END //
DELIMITER ;

-- ======================================================================
-- Task 4: Enforce Consumable Stock Consistency (CO6–CO10)
-- ======================================================================

-- Task 4(a): Validate consumption before inserting (BEFORE INSERT on Consumes)
DELIMITER //
CREATE TRIGGER ValidateConsumption
BEFORE INSERT ON Consumes
FOR EACH ROW
BEGIN
    IF NEW.quantityUsed <= 0
       OR NOT EXISTS (
           SELECT *
           FROM Stocks AS s
           WHERE s.labId = NEW.labId
             AND s.consId = NEW.consId
             AND s.quantityOnHand >= NEW.quantityUsed
       ) THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Invalid consumption: quantity must be positive and cannot exceed available laboratory stock.';
    END IF;
END //
DELIMITER ;

-- Task 4(b): Update stock after valid consumption (AFTER INSERT on Consumes)
DELIMITER //
CREATE TRIGGER UpdateStock
AFTER INSERT ON Consumes
FOR EACH ROW
BEGIN
    UPDATE Stocks AS s
    SET s.quantityOnHand = s.quantityOnHand - NEW.quantityUsed
    WHERE s.labId = NEW.labId
      AND s.consId = NEW.consId;
END //
DELIMITER ;

-- ======================================================================
-- Task 5: Synchronize Maintenance and Equipment Status (EQ3, MA1–MA3)
-- ======================================================================

-- Task 5(a): Maintenance starts — set equipment status to 'UnderMaintenance' (AFTER INSERT on Maintenance)
DELIMITER //
CREATE TRIGGER MaintenanceStarts
AFTER INSERT ON Maintenance
FOR EACH ROW
BEGIN
    UPDATE EquipmentUnit AS eu
    SET eu.status = 'UnderMaintenance'
    WHERE eu.serialNo = NEW.serialNo;
END //
DELIMITER ;

-- Task 5(b): Maintenance is resolved — restore equipment status to 'InService' (AFTER UPDATE on Maintenance)
DELIMITER //
CREATE TRIGGER MaintenanceResolved
AFTER UPDATE ON Maintenance
FOR EACH ROW
BEGIN
    IF NEW.outcome = 'Resolved'
       AND (OLD.outcome IS NULL OR OLD.outcome <> 'Resolved') THEN
        UPDATE EquipmentUnit AS eu
        SET eu.status = 'InService'
        WHERE eu.serialNo = NEW.serialNo;
    END IF;
END //
DELIMITER ;

-- ======================================================================
-- Task 6: Enforce People-Hierarchy Rules (PE2, PE4–PE5)
-- ======================================================================

-- Task 6(a) [1/2]: Disjointness of Student and Employee — reject student already in Employee (BEFORE INSERT on Student)
DELIMITER //
CREATE TRIGGER CheckStudentDisjointness
BEFORE INSERT ON Student
FOR EACH ROW
BEGIN
    IF EXISTS (
        SELECT *
        FROM Employee AS e
        WHERE e.pid = NEW.pid
    ) THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'A person cannot be both a Student and an Employee.';
    END IF;
END //
DELIMITER ;

-- Task 6(a) [2/2]: Disjointness of Student and Employee — reject employee already in Student (BEFORE INSERT on Employee)
DELIMITER //
CREATE TRIGGER CheckEmployeeDisjointness
BEFORE INSERT ON Employee
FOR EACH ROW
BEGIN
    IF EXISTS (
        SELECT *
        FROM Student AS s
        WHERE s.pid = NEW.pid
    ) THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'A person cannot be both an Employee and a Student.';
    END IF;
END //
DELIMITER ;

-- Task 6(b) [1/3]: Reporting to the Dean — Faculty must report to the dean (BEFORE INSERT on Faculty)
DELIMITER //
CREATE TRIGGER FacultyReportsToDean
BEFORE INSERT ON Faculty
FOR EACH ROW
BEGIN
    IF NOT EXISTS (
        SELECT *
        FROM Employee AS me, Employee AS e
        WHERE me.pid = NEW.pid
          AND (me.position = 'dean'
               OR (e.pid = me.supervisorPid AND e.position = 'dean'))
    ) THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Faculty members must report to the Dean.';
    END IF;
END //
DELIMITER ;

-- Task 6(b) [2/3]: Reporting to the Dean — Administrative staff must report to the dean (BEFORE INSERT on Administrative)
DELIMITER //
CREATE TRIGGER AdministrativeReportsToDean
BEFORE INSERT ON Administrative
FOR EACH ROW
BEGIN
    IF NOT EXISTS (
        SELECT *
        FROM Employee AS me, Employee AS e
        WHERE me.pid = NEW.pid
          AND e.pid = me.supervisorPid
          AND e.position = 'dean'
    ) THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Administrative staff must report to the Dean.';
    END IF;
END //
DELIMITER ;

-- Task 6(b) [3/3]: Reporting to the Dean — enforce supervisor changes on Employee (BEFORE UPDATE on Employee)
DELIMITER //
CREATE TRIGGER CheckSupervisorChange
BEFORE UPDATE ON Employee
FOR EACH ROW
BEGIN
    IF NEW.position <> 'dean' AND (
        EXISTS (SELECT * FROM Faculty AS f WHERE f.pid = NEW.pid)
        OR EXISTS (SELECT * FROM Administrative AS a WHERE a.pid = NEW.pid)
    )
    AND NOT EXISTS (
        SELECT *
        FROM Employee AS e
        WHERE e.position = 'dean'
          AND e.pid = NEW.supervisorPid
    ) THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Faculty and Administrative staff must report to the Dean.';
    END IF;
END //
DELIMITER ;

-- Task 6(c) [1/2]: The Dean has no supervisor — reject dean with supervisor on insert (BEFORE INSERT on Employee)
DELIMITER //
CREATE TRIGGER DeanNoSupervisorInsert
BEFORE INSERT ON Employee
FOR EACH ROW
BEGIN
    IF NEW.position = 'dean'
       AND NEW.supervisorPid IS NOT NULL THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'The Dean cannot have a supervisor (supervisorPid must be NULL).';
    END IF;
END //
DELIMITER ;

-- Task 6(c) [2/2]: The Dean has no supervisor — reject dean with supervisor on update (BEFORE UPDATE on Employee)
DELIMITER //
CREATE TRIGGER DeanNoSupervisorUpdate
BEFORE UPDATE ON Employee
FOR EACH ROW
BEGIN
    IF NEW.position = 'dean'
       AND NEW.supervisorPid IS NOT NULL THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'The Dean cannot have a supervisor (supervisorPid must be NULL).';
    END IF;
END //
DELIMITER ;


-- ======================================================================
-- Demonstrations: one valid operation and the rejected ones for each task
-- (run with mysql --force so that the script continues after each rejection)
-- ======================================================================

-- Task 1: participation rules
-- valid: a student joins PRJ-AI as collaborator
INSERT INTO Participates (pid, projectCode, role) VALUES (9, 'PRJ-AI', 'Collaborator');
-- rejected: pid 5 is administrative staff
INSERT INTO Participates (pid, projectCode, role) VALUES (5, 'PRJ-AI', 'Collaborator');
-- rejected: pid 6 (technician) cannot be Co-PI
INSERT INTO Participates (pid, projectCode, role) VALUES (6, 'PRJ-AI', 'Co-PI');
-- rejected: PRJ-AI already has a PI (pid 2)
INSERT INTO Participates (pid, projectCode, role) VALUES (3, 'PRJ-AI', 'PI');
-- valid update: the current PI row is not counted against itself
UPDATE Participates SET role = 'PI' WHERE pid = 2 AND projectCode = 'PRJ-AI';
-- rejected update: PRJ-OPT already has a PI (pid 3)
UPDATE Participates SET role = 'PI' WHERE pid = 4 AND projectCode = 'PRJ-OPT';
SELECT * FROM Participates WHERE projectCode IN ('PRJ-AI', 'PRJ-OPT') ORDER BY projectCode, role;

-- Task 2: double booking
-- valid: THM-002 is free during reservation 702
INSERT INTO Reserves (resId, serialNo) VALUES (702, 'THM-002');
-- rejected (2a): THM-001 is in approved reservation 701, which overlaps 702
INSERT INTO Reserves (resId, serialNo) VALUES (702, 'THM-001');
-- valid (2b): approving 507, no conflict
UPDATE Reservation SET status = 'Approved', approverPid = 3 WHERE resId = 507;
-- rejected (2b): approving 704, MIC-001 is already in approved 701 at the same time
UPDATE Reservation SET status = 'Approved', approverPid = 3 WHERE resId = 704;
-- rejected (2b): moving 703 onto reservation 2 (MIC-002, 2026-11-12)
UPDATE Reservation SET plannedStart = '2026-11-12 09:00:00', plannedEnd = '2026-11-12 12:00:00' WHERE resId = 703;
SELECT resId, status, plannedStart, plannedEnd FROM Reservation WHERE resId IN (507, 703, 704);

-- Task 3: certification eligibility
-- valid: pid 9 holds CERT-LASER and CERT-BIO, both valid at the start of 704
INSERT INTO Reserves (resId, serialNo) VALUES (704, 'MIC-002');
-- valid: model 2 requires no certification
INSERT INTO Reserves (resId, serialNo) VALUES (706, 'THM-002');
-- rejected: pid 8 (reservation 702) has no CERT-LASER
INSERT INTO Reserves (resId, serialNo) VALUES (702, 'MIC-003');
-- rejected: pid 3's CERT-LASER expires on 2027-01-10, before 706 starts (2027-03-01)
INSERT INTO Reserves (resId, serialNo) VALUES (706, 'MIC-001');

-- Task 4: stock consistency
SELECT labId, consId, quantityOnHand FROM Stocks WHERE labId = 1 AND consId = 1;
-- valid: 10 units taken, the stock goes down by 10
INSERT INTO Consumes (resId, labId, consId, quantityUsed) VALUES (701, 1, 1, 10.00);
SELECT labId, consId, quantityOnHand FROM Stocks WHERE labId = 1 AND consId = 1;
-- rejected: more than the 80 liters on hand
INSERT INTO Consumes (resId, labId, consId, quantityUsed) VALUES (701, 1, 2, 500.00);
-- rejected: lab 2 does not stock consumable 1
INSERT INTO Consumes (resId, labId, consId, quantityUsed) VALUES (701, 2, 1, 1.00);
-- rejected: quantity must be positive
INSERT INTO Consumes (resId, labId, consId, quantityUsed) VALUES (703, 1, 1, 0.00);

-- Task 5: maintenance and status
SELECT serialNo, status FROM EquipmentUnit WHERE serialNo IN ('THM-001', 'THM-002');
-- a maintenance starts on THM-002: its status becomes UnderMaintenance
INSERT INTO Maintenance (serialNo, startTS, endTS, type, description, cost, outcome, technicalPid)
VALUES ('THM-002', '2026-11-22 08:00:00', '2026-11-22 10:00:00', 'Corrective', 'Sensor drift check', 80.00, 'FollowUpRequired', 7);
SELECT serialNo, status FROM EquipmentUnit WHERE serialNo IN ('THM-001', 'THM-002');
-- the maintenance is resolved: THM-002 is back InService, THM-001 is untouched
UPDATE Maintenance SET outcome = 'Resolved' WHERE serialNo = 'THM-002' AND startTS = '2026-11-22 08:00:00';
SELECT serialNo, status FROM EquipmentUnit WHERE serialNo IN ('THM-001', 'THM-002');

-- Task 6: people hierarchy
-- (a) valid: a new person becomes a student
INSERT INTO Person (pid, firstName, lastName, email, affiliation, startDate, endDate)
VALUES (12, 'Salma', 'Bennani', 'salma.bennani@um6p.ma', 'College of Computing', '2026-09-01', NULL);
INSERT INTO Student (pid, program) VALUES (12, 'BSc');
-- (a) rejected: pid 5 is an employee
INSERT INTO Student (pid, program) VALUES (5, 'MSc');
-- (a) rejected: pid 8 is a student
INSERT INTO Employee (pid, phone, office, position, supervisorPid) VALUES (8, '+212-525-000008', 'Riad8-3', 'engineer', 2);

-- (b) valid: a new faculty member who reports to the dean
INSERT INTO Person (pid, firstName, lastName, email, affiliation, startDate, endDate)
VALUES (13, 'Nadia', 'Alaoui', 'nadia.alaoui@um6p.ma', 'College of Computing', '2026-09-01', NULL);
INSERT INTO Employee (pid, phone, office, position, supervisorPid) VALUES (13, '+212-525-000013', 'Riad8-4', 'faculty', 1);
INSERT INTO Academic (pid) VALUES (13);
INSERT INTO Faculty (pid) VALUES (13);
-- (b) rejected: a faculty member who reports to pid 2 instead of the dean
INSERT INTO Person (pid, firstName, lastName, email, affiliation, startDate, endDate)
VALUES (14, 'Omar', 'Tazi', 'omar.tazi@um6p.ma', 'Physics Department', '2026-09-01', NULL);
INSERT INTO Employee (pid, phone, office, position, supervisorPid) VALUES (14, '+212-525-000014', 'Riad5-6', 'faculty', 2);
INSERT INTO Academic (pid) VALUES (14);
INSERT INTO Faculty (pid) VALUES (14);
-- (b) rejected: an accountant who reports to the lab manager
INSERT INTO Person (pid, firstName, lastName, email, affiliation, startDate, endDate)
VALUES (15, 'Hind', 'Saidi', 'hind.saidi@um6p.ma', 'Administration', '2026-09-01', NULL);
INSERT INTO Employee (pid, phone, office, position, supervisorPid) VALUES (15, '+212-525-000015', 'TC-003', 'accountant', 6);
INSERT INTO Administrative (pid) VALUES (15);
-- (b) valid update: the postdoc (not faculty) now reports to pid 3
UPDATE Employee SET supervisorPid = 3 WHERE pid = 4;
-- (b) rejected update: faculty pid 3 cannot report to pid 2
UPDATE Employee SET supervisorPid = 2 WHERE pid = 3;

-- (c) rejected: a dean with a supervisor
INSERT INTO Person (pid, firstName, lastName, email, affiliation, startDate, endDate)
VALUES (16, 'Rachid', 'Fassi', 'rachid.fassi@um6p.ma', 'College of Computing', '2026-09-01', NULL);
INSERT INTO Employee (pid, phone, office, position, supervisorPid) VALUES (16, '+212-525-000016', 'Riad8-5', 'dean', 1);
-- (c) valid update on the dean, then a rejected update giving the dean a supervisor
UPDATE Employee SET office = 'Riad8-2' WHERE pid = 1;
UPDATE Employee SET supervisorPid = 2 WHERE pid = 1;
SELECT e.pid, e.position, e.supervisorPid FROM Employee e ORDER BY e.pid;
