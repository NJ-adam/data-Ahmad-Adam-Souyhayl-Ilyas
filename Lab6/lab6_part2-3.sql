USE lab6;

INSERT INTO Person (pid, firstName, lastName, email, affiliation, startDate, endDate) VALUES
(1,  'Ahmad', 'Khriss', 'ahmad.khriss@um6p.ma', 'College of Computing', '2020-09-01', NULL),
(2,  'Karima', 'Echihabi', 'karima.echihabi@um6p.ma','College of Computing', '2020-01-21', NULL),
(3,  'Youssef', 'Ouazanni','youssef.ouazanni@um6p.ma','Physics Department',   '2021-09-01', NULL),
(4,  'Ilyas', 'Mouhri', 'ilyas.mouhri@um6p.ma','Chemistry Department', '2023-03-01', '2026-08-31'),
(5,  'Souhayl', 'Moujahid', 'souhayl.moujahid@um6p.ma', 'Administration',       '2022-02-01', NULL),
(6,  'Mohamed', 'Jbari','mohamed.jbari@um6p.ma','Technical Services',   '2022-06-01', NULL),
(7,  'Anouar', 'Derouich', 'anouar.derouich@um6p.ma', 'Technical Services',   '2023-01-10', NULL),
(8,  'Adam', 'Naji', 'adam.naji@um6p.ma', 'College of Computing', '2024-09-01', NULL),
(9,  'Riyad', 'Habibi', 'riyad.habibi@um6p.ma',    'Physics Department',   '2024-09-01', NULL),
(10, 'Chems Eddine', 'Deghmaoui', 'chemseddine.deghmaoui@gmail.com',  'External Exchange',    '2025-09-01', NULL);

INSERT INTO Student (pid, program) VALUES
(8,  'MSc CS'),
(9,  'PhD Physics'),
(10, 'MSc CS');

INSERT INTO Employee (pid, phone, office, position, supervisorPid) VALUES
(1, '+212-52025-000001', 'Riad8-1',    'Dean',  NULL),
(2, '+212-52025-000002', 'Riad8-1', 'Full Professor', 1),
(3, '+212-52025-000003', 'Riad5-105', 'Associate Prof', 1),
(4, '+212-52025-000004', 'Riad5-4',    'Postdoc',  2),
(5, '+212-52025-000005', 'TC-002',    'Secretary', 1),
(6, '+212-52025-000006', 'Riad5-010', 'Senior Tech',  2),
(7, '+212-52025-000007', 'TC-001',    'Technician', 3);

INSERT INTO Academic (pid) VALUES
(1), (2), (3), (4);

INSERT INTO Faculty (pid) VALUES
(1), (2), (3);

INSERT INTO Administrative (pid) VALUES
(5);

INSERT INTO Technical (pid) VALUES
(6), (7);


INSERT INTO Advises (academicPid, studentPid) VALUES
(2, 8),
(3, 9),
(2, 10),
(4, 8);


INSERT INTO Laboratory (labId, name, building, roomNumber, discipline, supervisorPid) VALUES
(1, 'Physics Laboratory', 'Riad5', '1', 'Physics', 3),
(2, 'Data Systems Lab', 'Riad8', '2', 'Computer Science', 2),
(3, 'Nanomaterials Lab', 'Riad5',    '110', 'Chemistry',  1),
(4, 'Applied Optics Lab','TC',  '1', 'Physics',  3);

INSERT INTO Attached (pid, labId) VALUES
(3, 1), (6, 1), (9, 1),
(2, 2), (8, 2), (10, 2),
(1, 3), (4, 3), (7, 3),
(3, 4), (9, 4);


INSERT INTO ResearchProject (code, title, startDate, endDate, status) VALUES
('PRJ-AI', 'Vector Search in RDBMS', '2025-01-01', '2027-12-31', 'Active'),
('PRJ-OPT',  'Quantum Optics and whatever', '2025-06-01', '2026-12-31', 'Active'),
('PRJ-THERM', 'Thermal matrices',   '2025-03-01', '2026-05-01', 'Cancelled'),
('PRJ-ZERO', 'Extermination Of CS Students', '2026-01-01', '2027-06-30', 'Active');


INSERT INTO Participates (pid, projectCode, role) VALUES
(2, 'PRJ-AI', 'Resp'),
(8, 'PRJ-AI', 'Research Assistant'),
(3, 'PRJ-OPT','Resp'),
(4, 'PRJ-OPT','Co-Resp'),
(9, 'PRJ-OPT','PhD Researcher'),
(6, 'PRJ-OPT', 'Technical Support'),
(3, 'PRJ-THERM','Resp'),
(8, 'PRJ-THERM', 'Research Assistant'),
(1, 'PRJ-ZERO', 'Resp'),
(4, 'PRJ-ZERO', 'Co-Resp');


INSERT INTO Budget (budgetLine, amountGranted, amountDisbursed, startDate, endDate, managerPid) VALUES
('BDG-CS',   500000.00, 120000.00, '2025-01-01', '2027-12-31', 2),
('BDG-PHY',  750000.00, 300000.00, '2025-01-01', '2026-12-31', 3),
('BDG-CHEM', 300000.00,  50000.00, '2026-01-01', '2027-12-31', 4),
('BDG-TONG',  200000.00,  80000.00, '2026-01-01', '2026-12-31', 1);

INSERT INTO FundsPrj (budgetLine, projectCode) VALUES
('BDG-CS',   'PRJ-AI'),
('BDG-TONG',  'PRJ-AI'),
('BDG-PHY',  'PRJ-OPT'),
('BDG-PHY',  'PRJ-THERM'),
('BDG-CHEM', 'PRJ-ZERO');

INSERT INTO FundsLab (budgetLine, labId) VALUES
('BDG-PHY', 1),
('BDG-CS', 2),
('BDG-CHEM', 3),
('BDG-PHY', 4),
('BDG-TONG', 1);


INSERT INTO EquipmentModel (modelId, commercialName, manufacturer, category, requiredEnvironment, trainingMandatory) VALUES
(1, 'ZZ2', 'Yamaha', 'Optical Microscope', 'Darkroom', TRUE),
(2, '1524Thermo', 'Chrome', 'Thermometer', 'Laboratory', FALSE),
(3, 'NVIDIA Radeon 2200k', 'NVIDIA', 'Graphics Card',     'Server rack',      TRUE),
(4, 'LOGI BX', 'Logitech', 'Optical Microscope', 'Bunker',     TRUE);


INSERT INTO EquipmentUnit (serialNo, acquisitionDate, purchaseCost, status, portable, modelId, labId) VALUES
('MIC-001', '2024-03-15', 45000.00, 'InService', FALSE, 1, 1),
('MIC-002', '2024-06-20', 47000.00, 'InService', FALSE, 1, 1),
('THM-001', '2024-09-10',  3500.00, 'InService', TRUE,  2, 1),
('THM-002', '2025-01-12',  3800.00, 'InService', TRUE,  2, 1),
('SRV-001', '2025-02-01', 95000.00, 'InService', FALSE, 3, 2),
('MIC-003', '2025-05-18', 46000.00, 'UnderMaintenance', FALSE, 1, 3);

INSERT INTO Certification (code, title, issuingAuthority, validityPeriod, safetyLevel) VALUES
('CERT-LASER', 'Laser Safety', 'UM6P Science Faculty', 24, 'High'),
('CERT-BIO',   'Biosafety', 'UM6P Science Faculty', 36, 'Medium'),
('CERT-JBG',   'High-Voltage Server Operations', 'NVIDIA',  48, 'Standard');


INSERT INTO Requires (modelId, certCode) VALUES
(1, 'CERT-LASER'),
(1, 'CERT-BIO'),
(3, 'CERT-JBG');


INSERT INTO Holds (pid, certCode, issueDate, expirationDate, grade) VALUES
(3, 'CERT-LASER', '2025-01-10', '2027-01-10', 'C1'),
(3, 'CERT-BIO', '2025-01-15', '2028-01-15', 'C2'),
(9, 'CERT-LASER', '2025-02-01', '2027-02-01', 'C1'),
(9, 'CERT-BIO', '2025-02-05', '2028-02-05', 'C1'),
(2, 'CERT-JBG', '2025-03-01', '2029-03-01', 'B2'),
(8, 'CERT-JBG', '2025-04-01', '2029-04-01', 'C2'),
(6, 'CERT-LASER', '2025-01-20', '2027-01-20', 'C1');


INSERT INTO Reservation (resId, submissionTS, plannedStart, plannedEnd, purpose, status, madeByPid, projectCode, approverPid) VALUES
(1, '2026-10-01 09:00:00', '2026-10-15 09:00:00', '2026-10-15 13:00:00', 'Goon measurement',  'Completed', 3, 'PRJ-OPT',  1),
(2, '2026-11-01 10:30:00', '2026-11-12 09:00:00', '2026-11-12 17:00:00', 'Bibi scaling',  'Approved',  9, 'PRJ-OPT',  3),
(3, '2026-11-02 11:00:00', '2026-11-18 08:00:00', '2026-11-19 18:00:00', 'BI-deltoid evaluation', 'Pending',   8, 'PRJ-AI',   NULL),
(4, '2026-11-03 14:15:00', '2026-11-20 10:00:00', '2026-11-20 12:00:00', 'Bone smaching session', 'Rejected',  6, 'PRJ-OPT',  NULL),
(5, '2026-11-04 16:00:00', '2026-11-22 14:00:00', '2026-11-22 16:00:00', 'Mogging check','Cancelled', 9, 'PRJ-OPT',  NULL),
(6, '2026-11-05 09:30:00', '2026-11-25 09:00:00', '2026-11-25 11:30:00', 'D-sizing calibration', 'Pending',   8, 'PRJ-THERM', NULL);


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
('MIC-001', '2026-09-10 08:00:00', '2026-09-10 12:00:00', 'Preventive', 'Lens cleaning and stage lubrication', 250.00,  'Resolved', 6),
('MIC-003', '2026-10-20 09:00:00', '2026-10-21 17:00:00', 'Corrective', 'Replaced faulty illumination module', 1800.00, 'FollowUpRequired', 7),
('SRV-001', '2026-10-25 14:00:00', '2026-10-25 16:30:00', 'Preventive', 'Dust filter and coolant inspection',  150.00,  'Resolved', 6);

INSERT INTO CalibrationRecord (serialNo, calibDate, calibrationType, result, nextDueDate, remarks) VALUES
('THM-001', '2026-08-01', 'Ice-Point Reference Check', 'Passed', '2027-02-01', 'Drift within 0.01 C tolerance'),
('THM-002', '2026-08-15', 'Multi-Point Thermal Bath',  'Passed', '2027-02-15', 'Factory accuracy verified'),
('MIC-001', '2026-09-11', 'Stage Micrometer Alignment','Passed', '2027-03-11', 'Calibrated post-maintenance');


INSERT INTO Consumable (consId, name, unitOfMeasure, hazardLevel, reorderThreshold) VALUES
(1, 'Immersion Oil Type F', 'mL',     'Low',      50.00),
(2, 'Liquid Nitrogen',      'Liters', 'Cryogenic', 100.00),
(3, 'Isopropyl Alcohol 99%','Liters', 'Flammable', 20.00),
(4, 'Thermal Paste Pro',    'Grams',  'None',      30.00);

INSERT INTO Supplier (suppId, name, phone, contactEmail) VALUES
(1, 'Sigma-Aldrich Maroc', '+212-522-111111', 'orders@sigma-maroc.ma'),
(2, 'Afriquia Gaz Lab',    '+212-522-222222', 'cryo@afriquiagaz.ma'),
(3, 'TechLab Supplies',    '+212-537-333333', 'sales@techlab.ma');


INSERT INTO Supplies (suppId, consId, labId, unitPrice) VALUES
(1, 1, 1, 12.50),
(3, 1, 1, 11.00),
(2, 2, 1, 25.00),
(1, 3, 3, 18.00),
(3, 4, 2,  8.50),
(1, 3, 2, 17.50);


INSERT INTO Stocks (labId, consId, quantityOnHand, lastRestockDate, storageCondition, technicalPid, monitoringSince) VALUES
(1, 1, 120.00, '2026-09-01', 'Pressurized', 6, '2025-01-01'),
(1, 2,  80.00, '2026-10-15', 'Cool',      6, '2025-01-01'),
(3, 3,  45.00, '2026-10-01', 'Dark', 7, '2025-06-01'),
(2, 4,  60.00, '2026-09-20', 'Dry',     6, '2025-03-01');

INSERT INTO Consumes (resId, labId, consId, quantityUsed) VALUES
(1, 1, 1, 15.00),
(1, 1, 2, 20.00),
(2, 1, 1, 10.00);



INSERT INTO Person (pid, firstName, lastName, email, affiliation, startDate, endDate)
VALUES (11, 'Zakaria', 'Ismaili', 'zakaria.ismaili@um6p.ma', 'College of Computing', '2026-09-01', NULL);

INSERT INTO Student (pid, program)
VALUES (11, 'MSc CS');

INSERT INTO Advises (academicPid, studentPid)
VALUES (2, 11);


INSERT INTO EquipmentUnit (serialNo, acquisitionDate, purchaseCost, status, portable, modelId, labId)
VALUES ('THM-003', '2026-10-01', 3600.00, 'InService', TRUE, 2, 1);


INSERT INTO Reservation (resId, submissionTS, plannedStart, plannedEnd, purpose, status, madeByPid, projectCode, approverPid)
VALUES (507, '2026-11-06 10:00:00', '2026-11-16 09:00:00', '2026-11-16 13:00:00', 'Verification run', 'Pending', 3, 'PRJ-OPT', NULL);

INSERT INTO Reserves (resId, serialNo)
VALUES (507, 'THM-003');


UPDATE Reservation
SET status = 'Approved',
    approverPid = 2
WHERE resId = 3 AND status = 'Pending';


UPDATE Stocks
SET quantityOnHand = quantityOnHand + 50.00,
    lastRestockDate = '2026-11-06'
WHERE labId = 1 AND consId = 1;


INSERT INTO Consumes (resId, labId, consId, quantityUsed)
VALUES (3, 2, 4, 5.00);


UPDATE Reservation
SET status = 'Cancelled'
WHERE status = 'Pending'
  AND projectCode IN (
      SELECT code
      FROM ResearchProject
      WHERE status = 'Cancelled'
  );


DELETE FROM CalibrationRecord
WHERE serialNo = 'MIC-001' AND calibDate = '2026-09-11';



-- Here below our queries ! 



#1

SELECT pid, firstName, lastName, email
FROM Person
ORDER BY lastName, firstName;


#2

SELECT DISTINCT Laboratory.discipline
FROM Laboratory;


#3

SELECT *
FROM Person
WHERE Person.email LIKE '%@um6p.ma';


#4

SELECT Person.pid
FROM Person
WHERE Person.endDate IS NULL;


#5

SELECT *
FROM Reservation
WHERE plannedStart >= '2026-11-01'
  AND plannedStart < '2026-12-01';


#6

SELECT Person.firstName, Person.lastName, ResearchProject.title, Participates.role
FROM Person, ResearchProject, Participates
WHERE Participates.pid = Person.pid
  AND Participates.projectCode = ResearchProject.code;


#7

SELECT Budget.budgetLine, Person.firstName, Person.lastName
FROM Budget, Person, Academic
WHERE Budget.managerPid = Academic.pid
  AND Academic.pid = Person.pid;


#8

SELECT res.resId, p.firstName, p.lastName, rp.title
FROM Reservation res, Person p, ResearchProject rp
WHERE res.madeByPid = p.pid
  AND res.projectCode = rp.code;


#9

SELECT R.resId, E.serialNo, M.commercialName, L.name
FROM Reserves R, EquipmentUnit E, EquipmentModel M, Laboratory L
WHERE R.serialNo = E.serialNo
  AND E.modelId = M.modelId
  AND E.labId = L.labId;


#10

SELECT res.resId, p.firstName, p.lastName
FROM Reservation res, Person p
WHERE res.approverPid = p.pid
  AND res.status = 'Approved';


#11

SELECT L.name, C.name, S.quantityOnHand, P.firstName, P.lastName
FROM Stocks S, Laboratory L, Consumable C, Person P
WHERE S.labId = L.labId
  AND S.consId = C.consId
  AND S.technicalPid = P.pid;


#12

SELECT labId, COUNT(*)
FROM EquipmentUnit
GROUP BY labId;


#13

SELECT consId, SUM(quantityUsed)
FROM Consumes
GROUP BY consId;


#14

SELECT l.name, COUNT(eu.serialNo)
FROM Laboratory l, EquipmentUnit eu
WHERE l.labId = eu.labId
GROUP BY l.labId, l.name
HAVING COUNT(eu.serialNo) > 3;


#15

SELECT P.title, SUM(B.amountGranted)
FROM ResearchProject P, FundsPrj F, Budget B
WHERE P.code = F.projectCode
  AND F.budgetLine = B.budgetLine
GROUP BY P.code, P.title;


#16

SELECT L.labId, L.name, EM.category, COUNT(EU.serialNo), AVG(EU.purchaseCost)
FROM Laboratory L, EquipmentUnit EU, EquipmentModel EM
WHERE L.labId = EU.labId
  AND EU.modelId = EM.modelId
GROUP BY L.labId, L.name, EM.category;


#17

SELECT S.suppId, S.name, COUNT(DISTINCT SP.consId)
FROM Supplier S, Supplies SP
WHERE S.suppId = SP.suppId
GROUP BY S.suppId, S.name;


#18

SELECT S.labId, S.consId, MIN(S.unitPrice)
FROM Supplies S
GROUP BY S.labId, S.consId;


#19

SELECT R.resId, P.firstName, P.lastName, SUM(C.quantityUsed)
FROM Reservation R, Person P, Consumes C
WHERE R.madeByPid = P.pid
  AND R.resId = C.resId
GROUP BY R.resId, P.firstName, P.lastName;


#20

SELECT P.pid, P.firstName, P.lastName
FROM Person P, Laboratory L
WHERE P.pid = L.supervisorPid
INTERSECT
SELECT P.pid, P.firstName, P.lastName
FROM Person P, Budget B
WHERE P.pid = B.managerPid;


#21

SELECT P.pid, P.firstName, P.lastName
FROM Person P
WHERE P.pid NOT IN (SELECT R.madeByPid
                    FROM Reservation R);


#22

SELECT E.serialNo
FROM EquipmentUnit E
WHERE NOT EXISTS (SELECT *
                  FROM Reserves R
                  WHERE R.serialNo = E.serialNo);


#23

SELECT EU.serialNo, EU.purchaseCost
FROM EquipmentUnit EU
WHERE EU.purchaseCost >= ALL (SELECT EU2.purchaseCost
                              FROM EquipmentUnit EU2);


#24

SELECT M.modelId, M.commercialName, P.pid, P.firstName, P.lastName
FROM EquipmentModel M, Person P, Holds H, Requires R
WHERE R.modelId = M.modelId
  AND H.certCode = R.certCode
  AND H.pid = P.pid
GROUP BY M.modelId, M.commercialName, P.pid, P.firstName, P.lastName
HAVING COUNT(*) = (SELECT COUNT(*)
                   FROM Requires R2
                   WHERE R2.modelId = M.modelId);
