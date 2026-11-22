USE lab6;

-- domain constraints & rejected statement
ALTER TABLE Student
  ADD CONSTRAINT chk_student_program CHECK (program IN ('BSc', 'BEng', 'MSc', 'PhD'));
UPDATE Student SET program = 'MSc CS' WHERE pid = 8; -- Rejected

ALTER TABLE Employee
  ADD CONSTRAINT chk_employee_position CHECK (`position` IN ('dean', 'faculty', 'scientist', 'postdoc', 'secretary', 'accountant', 'technician', 'engineer', 'lab manager'));
UPDATE Employee SET position = 'Full Professor' WHERE pid = 2; -- Rejected

ALTER TABLE ResearchProject
  ADD CONSTRAINT chk_project_status CHECK (status IN ('Proposed', 'Active', 'Suspended', 'Completed', 'Cancelled'));
UPDATE ResearchProject SET status = 'Finished' WHERE code = 'PRJ-AI'; -- Rejected

ALTER TABLE Participates
  ADD CONSTRAINT chk_participates_role CHECK (role IN ('PI', 'Co-PI', 'Collaborator'));
UPDATE Participates SET role = 'Resp' WHERE pid = 2 AND projectCode = 'PRJ-AI'; -- Rejected

ALTER TABLE EquipmentUnit
  ADD CONSTRAINT chk_equipunit_status CHECK (status IN ('InService', 'UnderMaintenance', 'OutOfService', 'Retired'));
UPDATE EquipmentUnit SET status = 'Operational' WHERE serialNo = 'MIC-001'; -- Rejected

ALTER TABLE Reservation
  ADD CONSTRAINT chk_reservation_status CHECK (status IN ('Pending', 'Approved', 'Rejected', 'Cancelled', 'Completed'));
UPDATE Reservation SET status = 'Done' WHERE resId = 1; -- Rejected

ALTER TABLE Maintenance
  ADD CONSTRAINT chk_maintenance_type CHECK (type IN ('Preventive', 'Corrective'));
UPDATE Maintenance SET type = 'Routine' WHERE serialNo = 'MIC-001'; -- Rejected

ALTER TABLE Maintenance
  ADD CONSTRAINT chk_maintenance_outcome CHECK (outcome IN ('Resolved', 'FollowUpRequired'));
UPDATE Maintenance SET outcome = 'Operational' WHERE serialNo = 'MIC-001'; -- Rejected

ALTER TABLE CalibrationRecord
  ADD CONSTRAINT chk_calibration_result CHECK (result IN ('Pass', 'Fail', 'Adjusted'));
UPDATE CalibrationRecord SET result = 'Passed' WHERE serialNo = 'THM-001'; -- Rejected

-- sanity constraints & rejected statements

ALTER TABLE Budget
  ADD CONSTRAINT chk_budget_granted CHECK (amountGranted >= 0);
UPDATE Budget SET amountGranted = -1 WHERE budgetLine = 'BDG-CS'; -- Rejected

ALTER TABLE Budget
  ADD CONSTRAINT chk_budget_disbursed CHECK (amountDisbursed >= 0);
UPDATE Budget SET amountDisbursed = -500 WHERE budgetLine = 'BDG-CS'; -- Rejected

ALTER TABLE EquipmentUnit
  ADD CONSTRAINT chk_equipunit_cost CHECK (purchaseCost >= 0);
UPDATE EquipmentUnit SET purchaseCost = -1 WHERE serialNo = 'MIC-001'; -- Rejected

ALTER TABLE Maintenance
  ADD CONSTRAINT chk_maintenance_cost CHECK (cost >= 0);
UPDATE Maintenance SET cost = -10 WHERE serialNo = 'MIC-001'; -- Rejected

ALTER TABLE Supplies
  ADD CONSTRAINT chk_supplies_price CHECK (unitPrice >= 0);
UPDATE Supplies SET unitPrice = -1 WHERE suppId = 1 AND consId = 1 AND labId = 1; -- Rejected

ALTER TABLE Stocks
  ADD CONSTRAINT chk_stocks_quantity CHECK (quantityOnHand >= 0);
UPDATE Stocks SET quantityOnHand = -5 WHERE labId = 1 AND consId = 1; -- Rejected

ALTER TABLE Consumable
  ADD CONSTRAINT chk_consumable_threshold CHECK (reorderThreshold >= 0);
UPDATE Consumable SET reorderThreshold = -1 WHERE consId = 1; -- Rejected

ALTER TABLE Consumes
  ADD CONSTRAINT chk_consumes_quantity CHECK (quantityUsed > 0);
UPDATE Consumes SET quantityUsed = 0 WHERE resId = 1 AND labId = 1 AND consId = 1; -- Rejected


-- temporal sanity & rejected statements

-- 18. [RE2] A reservation must end strictly after it starts
ALTER TABLE Reservation
  ADD CONSTRAINT chk_reservation_interval CHECK (plannedEnd > plannedStart);
-- Rejected (chk_reservation_interval):
UPDATE Reservation SET plannedEnd = plannedStart WHERE resId = 1; -- Rejected

-- 19. [MA2] A maintenance may not end before it starts
ALTER TABLE Maintenance
  ADD CONSTRAINT chk_maintenance_interval CHECK (endTS >= startTS);
-- Rejected (chk_maintenance_interval):
UPDATE Maintenance SET endTS = startTS - INTERVAL 1 HOUR WHERE serialNo = 'MIC-001'; -- Rejected



-- what a CHECK cannot express

-- A CHECK sees one row of one table, and MySQL refuses a subquery inside it. It therefore cannot express: 
-- (1) rules that read other tables: administrative staff may not join projects or make reservations (PR2, RE1), 
-- PI/Co-PI must be Academic (PR3), only certified and unexpired holders may reserve a unit (CE7), consumption 
-- cannot exceed stock (CO6-CO7), Student and Employee are disjoint (PE2), faculty and administrative staff
-- report to the dean (PE5); 
-- (2) rules that compare rows of the same table: at most one PI and one Co-PI per project (PR3), no two  
-- overlapping approved reservations on one unit (EQ7);
-- (3) rules that must change other data: unit status follows maintenance (EQ3, MA2); 
-- (4) "at least one" rules (PR2, PR3, LA3, PE6, RE1), since the first row cannot exist when the parent is created; 
-- (5) rules that depend on the current date, because CHECK refuses non-deterministic functions. "The dean has no 
-- supervisor" involves a single row, but supervisorPid has ON DELETE SET NULL, so MySQL refuses a CHECK on
-- it (error 3823). These go to the Part 4 triggers (operational, week 9, p.54)
-- or, for the "at least one" rules, to Part 6.