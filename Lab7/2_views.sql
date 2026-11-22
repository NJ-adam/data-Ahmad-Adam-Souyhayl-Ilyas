USE lab6;

-- Question 1
CREATE OR REPLACE VIEW UpcomingApprovedReservationsByLab AS
SELECT
    l.labId,
    l.name AS labName,
    DATE(r.plannedStart) AS reservationDate,
    COUNT(DISTINCT r.resId) AS approvedReservationCount
FROM Reservation r
JOIN Reserves rs
    ON rs.resId = r.resId
JOIN EquipmentUnit eu
    ON eu.serialNo = rs.serialNo
JOIN Laboratory l
    ON l.labId = eu.labId
WHERE r.status = 'Approved'
  AND r.plannedStart >= CURDATE()
  AND r.plannedStart < DATE_ADD(CURDATE(), INTERVAL 14 DAY)
GROUP BY
    l.labId,
    l.name,
    DATE(r.plannedStart);

SELECT *
FROM UpcomingApprovedReservationsByLab
ORDER BY reservationDate, labId;

-- It encapsulates the number of upcoming approved reservations for each lab and date over the next 14 days,
-- it's useful to look up what labs are already reserved in the next 14 days.

-- Question 2

CREATE OR REPLACE VIEW EquipmentInventoryByLab AS
SELECT
    l.labId,
    l.name AS labName,
    em.modelId,
    em.commercialName,
    em.category,
    COUNT(*) AS totalUnits,
    SUM(CASE WHEN eu.status = 'InService' THEN 1 ELSE 0 END) AS inServiceUnits,
    SUM(CASE WHEN eu.status = 'UnderMaintenance' THEN 1 ELSE 0 END) AS underMaintenanceUnits
FROM EquipmentUnit eu
JOIN Laboratory l
    ON l.labId = eu.labId
JOIN EquipmentModel em
    ON em.modelId = eu.modelId
GROUP BY
    l.labId,
    l.name,
    em.modelId,
    em.commercialName,
    em.category;


SELECT *
FROM EquipmentInventoryByLab
WHERE underMaintenanceUnits > 0
ORDER BY labId, modelId;

-- It encapsulates the equipment inventory of each lab by model, with the number of units in service and under maintenance.
-- It's useful to look up what is available or under maintenance (modelId) and where (labId).

-- Question 3
CREATE OR REPLACE VIEW PersonReservationSummary AS
SELECT
    p.pid,
    p.firstName,
    p.lastName,
    COUNT(r.resId) AS totalReservations,
    SUM(CASE WHEN r.status = 'Approved' THEN 1 ELSE 0 END) AS approvedReservations,
    SUM(CASE WHEN r.status = 'Pending' THEN 1 ELSE 0 END) AS pendingReservations,
    SUM(CASE WHEN r.status = 'Cancelled' THEN 1 ELSE 0 END) AS cancelledReservations
FROM Person p
LEFT JOIN Reservation r
    ON r.madeByPid = p.pid
GROUP BY
    p.pid,
    p.firstName,
    p.lastName;

SELECT pid, firstName, lastName, totalReservations, approvedReservations, pendingReservations, cancelledReservations
FROM PersonReservationSummary
ORDER BY pid;

-- It encapsulates the number of reservations made by each person (total, approved, pending, cancelled), including people with none.
-- It's useful to check what each person (pid) reserved, whether approved, pending or cancelled.

-- Question 4

CREATE OR REPLACE VIEW ProjectReservationSummary AS
SELECT
    rp.code AS projectCode,
    rp.title AS projectTitle,
    rp.status AS projectStatus,
    COUNT(r.resId) AS totalReservations,
    SUM(CASE WHEN r.status = 'Approved' THEN 1 ELSE 0 END) AS approvedReservations,
    MIN(CASE
        WHEN r.status = 'Approved' AND r.plannedStart >= NOW()
        THEN r.plannedStart
    END) AS nextApprovedReservationStart
FROM ResearchProject rp
LEFT JOIN Reservation r
    ON r.projectCode = rp.code
GROUP BY
    rp.code,
    rp.title,
    rp.status;

SELECT *
FROM ProjectReservationSummary
ORDER BY projectCode;

-- It encapsulates the reservation activity of every project: total and approved reservations and the date of its next approved one.
-- It's useful to check which projects have reservations coming up and which have none.

-- Question 5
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

SELECT labId, labName, consId, consumableName, quantityOnHand, reorderThreshold, stockLevel
FROM LaboratoryStockSummary
WHERE stockLevel = 'LOW'
ORDER BY labId, consId;

-- It encapsulates the stock data summary of every consumable in every lab, with a LOW/OK stock level.
-- It's useful to check low stock flags and restock labs as needed.
