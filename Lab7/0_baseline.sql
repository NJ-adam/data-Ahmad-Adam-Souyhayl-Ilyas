-- Lab 7 baseline (MySQL 8.0)
-- Run: mysql -u root -p < 0_baseline.sql
-- Changes from Lab 6:
-- - DROP DATABASE IF EXISTS (plain DROP failed on a new machine)
-- - enumerated values aligned with the Lab 1 domains (PE3, PE4, PR3, EQ3, MA2, CA2)
-- - same-day reservations get times (09:00-17:00) so that plannedEnd > plannedStart
-- - 4-digit years everywhere, corrupted Lab 6 values removed

DROP DATABASE IF EXISTS lab6;
CREATE DATABASE lab6 ;
USE lab6;

-- A) Schema

CREATE TABLE Person (
    pid INT PRIMARY KEY,
    firstName VARCHAR(100) NOT NULL,
    lastName VARCHAR(100) NOT NULL,
    email VARCHAR(150) NOT NULL UNIQUE,
    affiliation VARCHAR(150) NOT NULL,
    startDate DATE NOT NULL,
    endDate DATE DEFAULT NULL
);

CREATE TABLE Student (
    pid INT PRIMARY KEY,
    program VARCHAR(20) NOT NULL,
    FOREIGN KEY (pid) REFERENCES Person(pid)
        ON DELETE CASCADE
        ON UPDATE CASCADE
);

CREATE TABLE Employee (
    pid INT PRIMARY KEY,
    phone VARCHAR(30) NOT NULL,
    office VARCHAR(100) NOT NULL,
    position VARCHAR(100) NOT NULL,
    supervisorPid INT DEFAULT NULL,
    FOREIGN KEY (pid) REFERENCES Person(pid)
        ON DELETE CASCADE
        ON UPDATE CASCADE,
    FOREIGN KEY (supervisorPid) REFERENCES Employee(pid)
        ON DELETE SET NULL
        ON UPDATE CASCADE
);

CREATE TABLE Academic (
    pid INT PRIMARY KEY,
    FOREIGN KEY (pid) REFERENCES Employee(pid)
        ON DELETE CASCADE
        ON UPDATE CASCADE
);

CREATE TABLE Faculty (
    pid INT PRIMARY KEY,
    FOREIGN KEY (pid) REFERENCES Academic(pid)
        ON DELETE CASCADE
        ON UPDATE CASCADE
);

CREATE TABLE Administrative (
    pid INT PRIMARY KEY,
    FOREIGN KEY (pid) REFERENCES Employee(pid)
        ON DELETE CASCADE
        ON UPDATE CASCADE
);

CREATE TABLE Technical (
    pid INT PRIMARY KEY,
    FOREIGN KEY (pid) REFERENCES Employee(pid)
        ON DELETE CASCADE
        ON UPDATE CASCADE
);

CREATE TABLE Advises (
    academicPid INT NOT NULL,
    studentPid INT NOT NULL,
    PRIMARY KEY (academicPid, studentPid),
    FOREIGN KEY (academicPid) REFERENCES Academic(pid)
        ON DELETE CASCADE
        ON UPDATE CASCADE,
    FOREIGN KEY (studentPid) REFERENCES Student(pid)
        ON DELETE CASCADE
        ON UPDATE CASCADE
);

CREATE TABLE Laboratory (
    labId INT PRIMARY KEY,
    name VARCHAR(150) NOT NULL UNIQUE,
    building VARCHAR(100) NOT NULL,
    roomNumber VARCHAR(50) NOT NULL,
    discipline VARCHAR(150) NOT NULL,
    supervisorPid INT NOT NULL,
    FOREIGN KEY (supervisorPid) REFERENCES Faculty(pid)
        ON DELETE RESTRICT
        ON UPDATE CASCADE
);

CREATE TABLE Attached (
    pid INT NOT NULL,
    labId INT NOT NULL,
    PRIMARY KEY (pid, labId),
    FOREIGN KEY (pid) REFERENCES Person(pid)
        ON DELETE CASCADE
        ON UPDATE CASCADE,
    FOREIGN KEY (labId) REFERENCES Laboratory(labId)
        ON DELETE CASCADE
        ON UPDATE CASCADE
);

CREATE TABLE ResearchProject (
    code VARCHAR(50) PRIMARY KEY,
    title VARCHAR(200) NOT NULL,
    startDate DATE NOT NULL,
    endDate DATE NOT NULL,
    status VARCHAR(20) NOT NULL DEFAULT 'Active'
);

CREATE TABLE Participates (
    pid INT NOT NULL,
    projectCode VARCHAR(50) NOT NULL,
    role VARCHAR(30) NOT NULL,
    PRIMARY KEY (pid, projectCode),
    FOREIGN KEY (pid) REFERENCES Person(pid)
        ON DELETE CASCADE
        ON UPDATE CASCADE,
    FOREIGN KEY (projectCode) REFERENCES ResearchProject(code)
        ON DELETE CASCADE
        ON UPDATE CASCADE
);

CREATE TABLE Budget (
    budgetLine VARCHAR(50) PRIMARY KEY,
    amountGranted DECIMAL(12,2) NOT NULL,
    amountDisbursed DECIMAL(12,2) NOT NULL DEFAULT 0.00,
    startDate DATE NOT NULL,
    endDate DATE NOT NULL,
    managerPid INT NOT NULL,
    FOREIGN KEY (managerPid) REFERENCES Academic(pid)
        ON DELETE RESTRICT
        ON UPDATE CASCADE
);

CREATE TABLE FundsPrj (
    budgetLine VARCHAR(50) NOT NULL,
    projectCode VARCHAR(50) NOT NULL,
    PRIMARY KEY (budgetLine, projectCode),
    FOREIGN KEY (budgetLine) REFERENCES Budget(budgetLine)
        ON DELETE CASCADE
        ON UPDATE CASCADE,
    FOREIGN KEY (projectCode) REFERENCES ResearchProject(code)
        ON DELETE CASCADE
        ON UPDATE CASCADE
);

CREATE TABLE FundsLab (
    budgetLine VARCHAR(50) NOT NULL,
    labId INT NOT NULL,
    PRIMARY KEY (budgetLine, labId),
    FOREIGN KEY (budgetLine) REFERENCES Budget(budgetLine)
        ON DELETE CASCADE
        ON UPDATE CASCADE,
    FOREIGN KEY (labId) REFERENCES Laboratory(labId)
        ON DELETE CASCADE
        ON UPDATE CASCADE
);

CREATE TABLE EquipmentModel (
    modelId INT PRIMARY KEY,
    commercialName VARCHAR(150) NOT NULL,
    manufacturer VARCHAR(150) NOT NULL,
    category VARCHAR(100) NOT NULL,
    requiredEnvironment VARCHAR(200) NOT NULL,
    trainingMandatory BOOLEAN NOT NULL DEFAULT FALSE
);

CREATE TABLE EquipmentUnit (
    serialNo VARCHAR(100) PRIMARY KEY,
    acquisitionDate DATE NOT NULL,
    purchaseCost DECIMAL(12,2) NOT NULL,
    status VARCHAR(30) NOT NULL DEFAULT 'InService',
    portable BOOLEAN NOT NULL DEFAULT FALSE,
    modelId INT NOT NULL,
    labId INT NOT NULL,
    FOREIGN KEY (modelId) REFERENCES EquipmentModel(modelId)
        ON DELETE RESTRICT
        ON UPDATE CASCADE,
    FOREIGN KEY (labId) REFERENCES Laboratory(labId)
        ON DELETE RESTRICT
        ON UPDATE CASCADE
);

CREATE TABLE Certification (
    code VARCHAR(50) PRIMARY KEY,
    title VARCHAR(150) NOT NULL,
    issuingAuthority VARCHAR(150) NOT NULL,
    validityPeriod INT NOT NULL,
    safetyLevel VARCHAR(100) NOT NULL
);

CREATE TABLE Requires (
    modelId INT NOT NULL,
    certCode VARCHAR(50) NOT NULL,
    PRIMARY KEY (modelId, certCode),
    FOREIGN KEY (modelId) REFERENCES EquipmentModel(modelId)
        ON DELETE CASCADE
        ON UPDATE CASCADE,
    FOREIGN KEY (certCode) REFERENCES Certification(code)
        ON DELETE CASCADE
        ON UPDATE CASCADE
);

CREATE TABLE Holds (
    pid INT NOT NULL,
    certCode VARCHAR(50) NOT NULL,
    issueDate DATE NOT NULL,
    expirationDate DATE NOT NULL,
    grade VARCHAR(50) DEFAULT NULL,
    PRIMARY KEY (pid, certCode),
    FOREIGN KEY (pid) REFERENCES Person(pid)
        ON DELETE CASCADE
        ON UPDATE CASCADE,
    FOREIGN KEY (certCode) REFERENCES Certification(code)
        ON DELETE CASCADE
        ON UPDATE CASCADE
);

CREATE TABLE Reservation (
    resId INT PRIMARY KEY,
    submissionTS TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    plannedStart TIMESTAMP NOT NULL,
    plannedEnd TIMESTAMP NOT NULL,
    purpose VARCHAR(255) NOT NULL,
    status VARCHAR(20) NOT NULL DEFAULT 'Pending',
    madeByPid INT NOT NULL,
    projectCode VARCHAR(50) NOT NULL,
    approverPid INT DEFAULT NULL, -- Nullable per RE3
    FOREIGN KEY (madeByPid) REFERENCES Person(pid)
        ON DELETE RESTRICT
        ON UPDATE CASCADE,
    FOREIGN KEY (projectCode) REFERENCES ResearchProject(code)
        ON DELETE RESTRICT
        ON UPDATE CASCADE,
    FOREIGN KEY (approverPid) REFERENCES Person(pid)
        ON DELETE SET NULL
        ON UPDATE CASCADE
);

CREATE TABLE Reserves (
    resId INT NOT NULL,
    serialNo VARCHAR(100) NOT NULL,
    PRIMARY KEY (resId, serialNo),
    FOREIGN KEY (resId) REFERENCES Reservation(resId)
        ON DELETE CASCADE
        ON UPDATE CASCADE,
    FOREIGN KEY (serialNo) REFERENCES EquipmentUnit(serialNo)
        ON DELETE RESTRICT
        ON UPDATE CASCADE
);

CREATE TABLE Maintenance (
    serialNo VARCHAR(100) NOT NULL,
    startTS TIMESTAMP NOT NULL,
    endTS TIMESTAMP NOT NULL,
    type VARCHAR(20) NOT NULL,
    description VARCHAR(255) NOT NULL,
    cost DECIMAL(12,2) NOT NULL DEFAULT 0.00,
    outcome VARCHAR(30) NOT NULL,
    technicalPid INT NOT NULL,
    PRIMARY KEY (serialNo, startTS),
    FOREIGN KEY (serialNo) REFERENCES EquipmentUnit(serialNo)
        ON DELETE CASCADE
        ON UPDATE CASCADE,
    FOREIGN KEY (technicalPid) REFERENCES Technical(pid)
        ON DELETE RESTRICT
        ON UPDATE CASCADE
);

CREATE TABLE CalibrationRecord (
    serialNo VARCHAR(100) NOT NULL,
    calibDate DATE NOT NULL,
    calibrationType VARCHAR(100) NOT NULL,
    result VARCHAR(20) NOT NULL,
    nextDueDate DATE NOT NULL,
    remarks VARCHAR(255) NOT NULL,
    PRIMARY KEY (serialNo, calibDate),
    FOREIGN KEY (serialNo) REFERENCES EquipmentUnit(serialNo)
        ON DELETE CASCADE
        ON UPDATE CASCADE
);

CREATE TABLE Consumable (
    consId INT PRIMARY KEY,
    name VARCHAR(150) NOT NULL UNIQUE,
    unitOfMeasure VARCHAR(50) NOT NULL,
    hazardLevel VARCHAR(100) NOT NULL DEFAULT 'None',
    reorderThreshold DECIMAL(12,2) NOT NULL DEFAULT 0.00
);

CREATE TABLE Supplier (
    suppId INT PRIMARY KEY,
    name VARCHAR(150) NOT NULL,
    phone VARCHAR(30) NOT NULL,
    contactEmail VARCHAR(150) NOT NULL UNIQUE
);

CREATE TABLE Supplies (
    suppId INT NOT NULL,
    consId INT NOT NULL,
    labId INT NOT NULL,
    unitPrice DECIMAL(12,2) NOT NULL,
    PRIMARY KEY (suppId, consId, labId),
    FOREIGN KEY (suppId) REFERENCES Supplier(suppId)
        ON DELETE CASCADE
        ON UPDATE CASCADE,
    FOREIGN KEY (consId) REFERENCES Consumable(consId)
        ON DELETE CASCADE
        ON UPDATE CASCADE,
    FOREIGN KEY (labId) REFERENCES Laboratory(labId)
        ON DELETE CASCADE
        ON UPDATE CASCADE
);

CREATE TABLE Stocks (
    labId INT NOT NULL,
    consId INT NOT NULL,
    quantityOnHand DECIMAL(12,2) NOT NULL DEFAULT 0.00,
    lastRestockDate DATE NOT NULL,
    storageCondition VARCHAR(150) DEFAULT NULL,
    technicalPid INT NOT NULL,
    monitoringSince DATE NOT NULL,
    PRIMARY KEY (labId, consId),
    FOREIGN KEY (labId) REFERENCES Laboratory(labId)
        ON DELETE CASCADE
        ON UPDATE CASCADE,
    FOREIGN KEY (consId) REFERENCES Consumable(consId)
        ON DELETE RESTRICT
        ON UPDATE CASCADE,
    FOREIGN KEY (technicalPid) REFERENCES Technical(pid)
        ON DELETE RESTRICT
        ON UPDATE CASCADE
);

CREATE TABLE Consumes (
    resId INT NOT NULL,
    labId INT NOT NULL,
    consId INT NOT NULL,
    quantityUsed DECIMAL(12,2) NOT NULL,
    PRIMARY KEY (resId, labId, consId),
    FOREIGN KEY (resId) REFERENCES Reservation(resId)
        ON DELETE CASCADE
        ON UPDATE CASCADE,
    FOREIGN KEY (labId, consId) REFERENCES Stocks(labId, consId)
        ON DELETE RESTRICT
        ON UPDATE CASCADE
);


-- B) Lab 6 population

-- Hierarchy:
--   pid 1: Dean (Academic -> Faculty, supervisorPid = NULL)
--   pid 2, 3: Professors (Academic -> Faculty, report to Dean)
--   pid 4: postdoc (Academic only, reports to pid 2)
--   pid 5: Secretary (Administrative, reports to Dean)
--   pid 6, 7: Technicians (Technical, report to pid 2 and 3)
--   pid 8, 9, 10: Students (pid 10 has no reservations & an external email)
INSERT INTO Person (pid, firstName, lastName, email, affiliation, startDate, endDate) VALUES
(1,  'Ahmad',   'Khriss',   'ahmad.khriss@um6p.ma',            'College of Computing', '2020-09-01', NULL),
(2,  'Karima',  'Echihabi', 'karima.echihabi@um6p.ma',         'College of Computing', '2020-01-21', NULL),
(3,  'Youssef', 'Ouazanni', 'youssef.ouazanni@um6p.ma',        'Physics Department',   '2021-09-01', NULL),
(4,  'Ilyas',   'Mouhri',   'ilyas.mouhri@um6p.ma',            'Chemistry Department', '2023-03-01', '2026-08-31'),
(5,  'Souhayl', 'Moujahid', 'souhayl.moujahid@um6p.ma',        'Administration',       '2022-02-01', NULL),
(6,  'Mohamed', 'Jbari',    'mohamed.jbari@um6p.ma',           'Technical Services',   '2022-06-01', NULL),
(7,  'Anouar',  'Derouich', 'anouar.derouich@um6p.ma',         'Technical Services',   '2023-01-10', NULL),
(8,  'Adam',    'Naji',     'adam.naji@um6p.ma',               'College of Computing', '2024-09-01', NULL),
(9,  'Riyad',   'Habibi',   'riyad.habibi@um6p.ma',            'Physics Department',   '2024-09-01', NULL),
(10, 'Chems Eddine', 'Deghmaoui', 'chemseddine.deghmaoui@gmail.com', 'External Exchange', '2025-09-01', NULL);

INSERT INTO Student (pid, program) VALUES
(8,  'MSc'),
(9,  'PhD'),
(10, 'MSc');

INSERT INTO Employee (pid, phone, office, position, supervisorPid) VALUES
(1, '+212-525-000001', 'Riad8-1',   'dean',           NULL),
(2, '+212-525-000002', 'Riad8-1',   'faculty',        1),
(3, '+212-525-000003', 'Riad5-105', 'faculty',        1),
(4, '+212-525-000004', 'Riad5-4',   'postdoc',        2),
(5, '+212-525-000005', 'TC-002',    'secretary',      1),
(6, '+212-525-000006', 'Riad5-010', 'lab manager',    2),
(7, '+212-525-000007', 'TC-001',    'technician',     3);

INSERT INTO Academic (pid) VALUES (1), (2), (3), (4);
INSERT INTO Faculty (pid) VALUES (1), (2), (3);
INSERT INTO Administrative (pid) VALUES (5);
INSERT INTO Technical (pid) VALUES (6), (7);

-- Every Student has at least one Academic advisor
INSERT INTO Advises (academicPid, studentPid) VALUES
(2, 8),
(3, 9),
(2, 10),
(4, 8);

INSERT INTO Laboratory (labId, name, building, roomNumber, discipline, supervisorPid) VALUES
(1, 'Physics Laboratory', 'Riad5', '1',   'Physics',          3),
(2, 'Data Systems Lab',   'Riad8', '2',   'Computer Science', 2),
(3, 'Nanomaterials Lab',  'Riad5', '110', 'Chemistry',        1),
(4, 'Applied Optics Lab', 'TC',    '1',   'Physics',          3);

INSERT INTO Attached (pid, labId) VALUES
(3, 1), (6, 1), (9, 1),
(2, 2), (8, 2), (10, 2),
(1, 3), (4, 3), (7, 3),
(3, 4), (9, 4);

-- PRJ-ZERO has no reservations; PRJ-THERM is the Cancelled project
INSERT INTO ResearchProject (code, title, startDate, endDate, status) VALUES
('PRJ-AI',    'Vector Search in RDBMS',         '2025-01-01', '2027-12-31', 'Active'),
('PRJ-OPT',   'Quantum Optics and whatever',    '2025-06-01', '2026-12-31', 'Active'),
('PRJ-THERM', 'Thermal matrices',               '2025-03-01', '2026-05-01', 'Cancelled'),
('PRJ-ZERO',  'Extermination Of CS Students',   '2026-01-01', '2027-06-30', 'Active');

-- Exactly one PI per project (Academic); at most one Co-PI; no Administrative staff
INSERT INTO Participates (pid, projectCode, role) VALUES
(2, 'PRJ-AI',    'PI'),
(8, 'PRJ-AI',    'Collaborator'),
(3, 'PRJ-OPT',   'PI'),
(4, 'PRJ-OPT',   'Co-PI'),
(9, 'PRJ-OPT',   'Collaborator'),
(6, 'PRJ-OPT',   'Collaborator'),
(3, 'PRJ-THERM', 'PI'),
(8, 'PRJ-THERM', 'Collaborator'),
(1, 'PRJ-ZERO',  'PI'),
(4, 'PRJ-ZERO',  'Co-PI');

-- pid 2 and 3 both supervise labs and manage budgets (Lab 6 Query 20)
INSERT INTO Budget (budgetLine, amountGranted, amountDisbursed, startDate, endDate, managerPid) VALUES
('BDG-CS',   500000.00, 120000.00, '2025-01-01', '2027-12-31', 2),
('BDG-PHY',  750000.00, 300000.00, '2025-01-01', '2026-12-31', 3),
('BDG-CHEM', 300000.00,  50000.00, '2026-01-01', '2027-12-31', 4),
('BDG-TONG', 200000.00,  80000.00, '2026-01-01', '2026-12-31', 1);

INSERT INTO FundsPrj (budgetLine, projectCode) VALUES
('BDG-CS',   'PRJ-AI'),
('BDG-TONG', 'PRJ-AI'),
('BDG-PHY',  'PRJ-OPT'),
('BDG-PHY',  'PRJ-THERM'),
('BDG-CHEM', 'PRJ-ZERO');

INSERT INTO FundsLab (budgetLine, labId) VALUES
('BDG-PHY',  1),
('BDG-CS',   2),
('BDG-CHEM', 3),
('BDG-PHY',  4),
('BDG-TONG', 1);

-- Model 4 has no physical unit
INSERT INTO EquipmentModel (modelId, commercialName, manufacturer, category, requiredEnvironment, trainingMandatory) VALUES
(1, 'ZZ2',                 'Yamaha',   'Optical Microscope', 'Darkroom',    TRUE),
(2, '1524Thermo',          'Chrome',   'Thermometer',        'Laboratory',  FALSE),
(3, 'NVIDIA Radeon 2200k', 'NVIDIA',   'Graphics Card',      'Server rack', TRUE),
(4, 'LOGI BX',             'Logitech', 'Optical Microscope', 'Bunker',      TRUE);

-- SRV-001 has the highest purchaseCost; MIC-003 is never reserved
INSERT INTO EquipmentUnit (serialNo, acquisitionDate, purchaseCost, status, portable, modelId, labId) VALUES
('MIC-001', '2024-03-15', 45000.00, 'InService',        FALSE, 1, 1),
('MIC-002', '2024-06-20', 47000.00, 'InService',        FALSE, 1, 1),
('THM-001', '2024-09-10',  3500.00, 'InService',        TRUE,  2, 1),
('THM-002', '2025-01-12',  3800.00, 'InService',        TRUE,  2, 1),
('SRV-001', '2025-02-01', 95000.00, 'InService',        FALSE, 3, 2),
('MIC-003', '2025-05-18', 46000.00, 'UnderMaintenance', FALSE, 1, 3);

INSERT INTO Certification (code, title, issuingAuthority, validityPeriod, safetyLevel) VALUES
('CERT-LASER', 'Laser Safety',                    'UM6P Science Faculty', 24, 'High'),
('CERT-BIO',   'Biosafety',                       'UM6P Science Faculty', 36, 'Medium'),
('CERT-JBG',   'High-Voltage Server Operations',  'NVIDIA',               48, 'Standard');

-- Model 1 requires CERT-LASER and CERT-BIO; model 3 requires CERT-JBG; models 2, 4 require none
INSERT INTO Requires (modelId, certCode) VALUES
(1, 'CERT-LASER'),
(1, 'CERT-BIO'),
(3, 'CERT-JBG');

INSERT INTO Holds (pid, certCode, issueDate, expirationDate, grade) VALUES
(3, 'CERT-LASER', '2025-01-10', '2027-01-10', 'C1'),
(3, 'CERT-BIO',   '2025-01-15', '2028-01-15', 'C2'),
(9, 'CERT-LASER', '2025-02-01', '2027-02-01', 'C1'),
(9, 'CERT-BIO',   '2025-02-05', '2028-02-05', 'C1'),
(2, 'CERT-JBG',   '2025-03-01', '2029-03-01', 'B2'),
(8, 'CERT-JBG',   '2025-04-01', '2029-04-01', 'C2'),
(6, 'CERT-LASER', '2025-01-20', '2027-01-20', 'C1');

-- Statuses: Completed, Approved, Pending, Rejected, Cancelled
INSERT INTO Reservation (resId, submissionTS, plannedStart, plannedEnd, purpose, status, madeByPid, projectCode, approverPid) VALUES
(1, '2026-10-01 09:00:00', '2026-10-15 09:00:00', '2026-10-15 17:00:00', 'Reference measurement run',          'Completed', 3, 'PRJ-OPT',   1),
(2, '2026-11-01 10:30:00', '2026-11-12 09:00:00', '2026-11-12 17:00:00', 'Photon scattering measurement',      'Approved',  9, 'PRJ-OPT',   3),
(3, '2026-11-02 11:00:00', '2026-11-18 09:00:00', '2026-11-19 17:00:00', 'Vector index benchmark run',         'Pending',   8, 'PRJ-AI',    NULL),
(4, '2026-11-03 14:15:00', '2026-11-20 09:00:00', '2026-11-20 17:00:00', 'Unscheduled thermal check',          'Rejected',  6, 'PRJ-OPT',   NULL),
(5, '2026-11-04 16:00:00', '2026-11-22 09:00:00', '2026-11-22 17:00:00', 'Follow-up microscopy session',       'Cancelled', 9, 'PRJ-OPT',   NULL),
(6, '2026-11-05 09:30:00', '2026-11-25 09:00:00', '2026-11-25 17:00:00', 'Sensor calibration test on array',   'Pending',   8, 'PRJ-THERM', NULL);

-- Every reservation reserves >= 1 unit
INSERT INTO Reserves (resId, serialNo) VALUES
(1, 'MIC-001'),
(1, 'THM-001'),
(2, 'MIC-002'),
(2, 'THM-002'),
(3, 'SRV-001'),
(4, 'THM-001'),
(5, 'MIC-001'),
(6, 'THM-002');

INSERT INTO Maintenance (serialNo, startTS, endTS, type, description, cost, outcome, technicalPid) VALUES
('MIC-001', '2026-09-10 08:00:00', '2026-09-10 12:00:00', 'Preventive', 'Lens cleaning and stage lubrication',  250.00, 'Resolved',     6),
('MIC-003', '2026-10-20 09:00:00', '2026-10-21 17:00:00', 'Corrective', 'Replaced faulty illumination module', 1800.00, 'FollowUpRequired', 7),
('SRV-001', '2026-10-25 14:00:00', '2026-10-25 16:30:00', 'Preventive', 'Dust filter and coolant inspection',   150.00, 'Resolved',     6);

INSERT INTO CalibrationRecord (serialNo, calibDate, calibrationType, result, nextDueDate, remarks) VALUES
('THM-001', '2026-08-01', 'Ice-Point Reference Check',      'Pass', '2027-02-01', 'Drift within 0.01 C tolerance'),
('THM-002', '2026-08-15', 'Multi-Point Thermal Bath',       'Pass', '2027-02-15', 'Factory accuracy verified'),
('MIC-001', '2026-09-11', 'Stage Micrometer Alignment',     'Pass', '2027-03-11', 'Calibrated post-maintenance');

INSERT INTO Consumable (consId, name, unitOfMeasure, hazardLevel, reorderThreshold) VALUES
(1, 'Immersion Oil Type F',  'mL',     'Low',       50.00),
(2, 'Liquid Nitrogen',       'Liters', 'Cryogenic', 100.00),
(3, 'Isopropyl Alcohol 99%', 'Liters', 'Flammable',  20.00),
(4, 'Thermal Paste Pro',     'Grams',  'None',       30.00);

INSERT INTO Supplier (suppId, name, phone, contactEmail) VALUES
(1, 'Sigma-Aldrich Maroc', '+212-522-111111', 'orders@sigma-maroc.ma'),
(2, 'Afriquia Gaz Lab',    '+212-522-222222', 'cryo@afriquiagaz.ma'),
(3, 'TechLab Supplies',    '+212-537-333333', 'sales@techlab.ma');

-- Arrangement (1, 3, 2) exists but Lab 2 does not stock consId 3 (kept from Lab 6)
INSERT INTO Supplies (suppId, consId, labId, unitPrice) VALUES
(1, 1, 1, 12.50),
(3, 1, 1, 11.00),
(2, 2, 1, 25.00),
(1, 3, 3, 18.00),
(3, 4, 2,  8.50),
(1, 3, 2, 17.50);

-- Stock (1, 2): 80 <= 100, below its reorder threshold
INSERT INTO Stocks (labId, consId, quantityOnHand, lastRestockDate, storageCondition, technicalPid, monitoringSince) VALUES
(1, 1, 120.00, '2026-09-01', 'Room Temp Dark Cabinet', 6, '2025-01-01'),
(1, 2,  80.00, '2026-10-15', 'Pressurized Dewar',      6, '2025-01-01'),
(3, 3,  45.00, '2026-10-01', 'Flammable Safety Vault', 7, '2025-06-01'),
(2, 4,  60.00, '2026-09-20', 'Dry Storage Drawer',     6, '2025-03-01');

INSERT INTO Consumes (resId, labId, consId, quantityUsed) VALUES
(1, 1, 1, 15.00),
(1, 1, 2, 20.00),
(2, 1, 1, 10.00);


-- C) Lab 6 DML steps 1-8

-- 1. New person + subtype + advisor
INSERT INTO Person (pid, firstName, lastName, email, affiliation, startDate, endDate)
VALUES (11, 'Zakaria', 'Ismaili', 'zakaria.ismaili@um6p.ma', 'College of Computing', '2026-09-01', NULL);
INSERT INTO Student (pid, program) VALUES (11, 'MSc');
INSERT INTO Advises (academicPid, studentPid) VALUES (2, 11);

-- 2. New equipment unit
INSERT INTO EquipmentUnit (serialNo, acquisitionDate, purchaseCost, status, portable, modelId, labId)
VALUES ('THM-003', '2026-10-01', 3600.00, 'InService', TRUE, 2, 1);

-- 3. New reservation + Reserves
INSERT INTO Reservation (resId, submissionTS, plannedStart, plannedEnd, purpose, status, madeByPid, projectCode, approverPid)
VALUES (507, '2026-11-06 10:00:00', '2026-11-16 09:00:00', '2026-11-16 13:00:00', 'Calibration verification run', 'Pending', 3, 'PRJ-OPT', NULL);
INSERT INTO Reserves (resId, serialNo) VALUES (507, 'THM-003');

-- 4. Approve reservation 3
UPDATE Reservation SET status = 'Approved', approverPid = 2 WHERE resId = 3 AND status = 'Pending';

-- 5. Restock (1, 1)
UPDATE Stocks SET quantityOnHand = quantityOnHand + 50.00, lastRestockDate = '2026-11-06'
WHERE labId = 1 AND consId = 1;

-- 6. Reservation 3 consumes thermal paste from Lab 2
INSERT INTO Consumes (resId, labId, consId, quantityUsed) VALUES (3, 2, 4, 5.00);

-- 7. Cancel pending reservations of Cancelled projects (reservation 6)
UPDATE Reservation SET status = 'Cancelled'
WHERE status = 'Pending'
  AND projectCode IN (SELECT code FROM ResearchProject WHERE status = 'Cancelled');

-- 8. Delete one test calibration record
DELETE FROM CalibrationRecord WHERE serialNo = 'MIC-001' AND calibDate = '2026-09-11';

-- These Consumes rows predate the stock triggers, so stock is not reduced.


-- D) Lab 7 test rows
-- - 701-703, 705: approved reservations, dates relative to today (view 1, double booking)
-- - 704: pending, overlaps 701 on MIC-001 (approval rejected by trigger 2b)
-- - 706: holder's CERT-LASER expires before the planned start (trigger 3)
SET @today = CURDATE();

INSERT INTO Reservation (resId, submissionTS, plannedStart, plannedEnd, purpose, status, madeByPid, projectCode, approverPid) VALUES
(701, TIMESTAMP(@today - INTERVAL 3 DAY, '09:00:00'), TIMESTAMP(@today + INTERVAL 2 DAY,  '09:00:00'), TIMESTAMP(@today + INTERVAL 2 DAY,  '12:00:00'), 'Optical alignment session',        'Approved', 3, 'PRJ-OPT', 1),
(702, TIMESTAMP(@today - INTERVAL 2 DAY, '14:00:00'), TIMESTAMP(@today + INTERVAL 2 DAY,  '10:00:00'), TIMESTAMP(@today + INTERVAL 2 DAY,  '11:00:00'), 'Vector index benchmark, batch 2', 'Approved', 8, 'PRJ-AI',  2),
(703, TIMESTAMP(@today - INTERVAL 1 DAY, '10:00:00'), TIMESTAMP(@today + INTERVAL 9 DAY,  '08:00:00'), TIMESTAMP(@today + INTERVAL 9 DAY,  '10:00:00'), 'Photon scattering follow-up',    'Approved', 9, 'PRJ-OPT', 3),
(704, TIMESTAMP(@today - INTERVAL 1 DAY, '16:00:00'), TIMESTAMP(@today + INTERVAL 2 DAY,  '11:00:00'), TIMESTAMP(@today + INTERVAL 2 DAY,  '13:00:00'), 'Microscopy session',              'Pending',  9, 'PRJ-OPT', NULL),
(705, TIMESTAMP(@today - INTERVAL 1 DAY, '11:00:00'), TIMESTAMP(@today + INTERVAL 30 DAY, '09:00:00'), TIMESTAMP(@today + INTERVAL 30 DAY, '12:00:00'), 'Thermometer drift study',        'Approved', 8, 'PRJ-AI',  2),
(706, TIMESTAMP(@today,                  '08:00:00'), '2027-03-01 09:00:00',                          '2027-03-01 12:00:00',                          'Next-year microscopy booking',    'Pending',  3, 'PRJ-OPT', NULL);

INSERT INTO Reserves (resId, serialNo) VALUES
(701, 'MIC-001'),
(701, 'THM-001'),
(702, 'THM-003'),
(702, 'SRV-001'),
(703, 'MIC-002'),
(704, 'MIC-001'),
(705, 'THM-002'),
(706, 'THM-001');

-- Consumable 4 stocked in every lab (Part 1 query 7); stock (3, 4) equals its threshold (view 5)
INSERT INTO Stocks (labId, consId, quantityOnHand, lastRestockDate, storageCondition, technicalPid, monitoringSince) VALUES
(1, 4, 45.00, '2026-10-05', 'Dry Storage Drawer', 6, '2026-01-01'),
(3, 4, 30.00, '2026-10-12', 'Dry Storage Drawer', 7, '2026-01-01'),
(4, 4, 75.00, '2026-10-20', 'Dry Storage Drawer', 6, '2026-01-01');

INSERT INTO Supplies (suppId, consId, labId, unitPrice) VALUES
(3, 4, 1, 8.50),
(3, 4, 3, 8.50),
(3, 4, 4, 8.50);

