-- Lab 7 - Part 5, task 7: schema change
-- Run each step separately, with the program run in between.

USE lab6;

-- Step 1 (a): rename the column, then run the program unchanged
ALTER TABLE Consumable RENAME COLUMN name TO designation;

-- Step 2 (b): fix the view, then run the program again
-- The view keeps the column name consumableName, now read from c.designation.
CREATE OR REPLACE VIEW LaboratoryStockSummary AS
SELECT
    l.labId,
    l.name AS labName,
    c.consId,
    c.designation AS consumableName,
    c.unitOfMeasure,
    s.quantityOnHand,
    c.reorderThreshold,
    s.technicalPid,
    s.monitoringSince,
    CASE
        WHEN s.quantityOnHand <= c.reorderThreshold THEN 'LOW'
        ELSE 'OK'
    END AS stockLevel
FROM Stocks s
JOIN Laboratory l ON l.labId = s.labId
JOIN Consumable c ON c.consId = s.consId;

-- Step 3 (d): rename the column back and re-create the original view
ALTER TABLE Consumable RENAME COLUMN designation TO name;
CREATE OR REPLACE VIEW LaboratoryStockSummary AS
SELECT
    l.labId,
    l.name AS labName,
    c.consId,
    c.name AS consumableName,
    c.unitOfMeasure,
    s.quantityOnHand,
    c.reorderThreshold,
    s.technicalPid,
    s.monitoringSince,
    CASE
        WHEN s.quantityOnHand <= c.reorderThreshold THEN 'LOW'
        ELSE 'OK'
    END AS stockLevel
FROM Stocks s
JOIN Laboratory l
    ON l.labId = s.labId
JOIN Consumable c
    ON c.consId = s.consId;
