-- Lab 7 - Part 5: stored routines (tasks 1 and 2)
-- Run after 0_baseline.sql, 2_views.sql and 4_triggers.sql

USE lab6;

-- Task 1: availableUnits(mId) = number of InService units of model mId
DROP FUNCTION IF EXISTS availableUnits;

DELIMITER //
CREATE FUNCTION availableUnits(mId INT)
RETURNS INT
DETERMINISTIC
READS SQL DATA
BEGIN
    DECLARE u_count INT;
    SELECT COUNT(*) INTO u_count
    FROM EquipmentUnit
    WHERE modelId = mId AND status = 'InService';
    RETURN u_count;
END //
DELIMITER ;

-- Demo: every model with its number of available units
SELECT commercialName, availableUnits(modelId) AS availableUnits
FROM EquipmentModel;


-- Task 2: RestockLab(labId, consId, qty, OUT newQuantity)
DROP PROCEDURE IF EXISTS RestockLab;

DELIMITER //
CREATE PROCEDURE RestockLab(
    IN p_labId INT,
    IN p_consId INT,
    IN p_qty DECIMAL(12,2),
    OUT newQuantity DECIMAL(12,2)
)
MODIFIES SQL DATA
BEGIN
    DECLARE s_count INT;

    IF p_qty <= 0 THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Quantity must be strictly positive.';
    END IF;

    SELECT COUNT(*) INTO s_count
    FROM Stocks
    WHERE labId = p_labId AND consId = p_consId;

    IF s_count = 0 THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Stock occurrence does not exist.';
    END IF;

    UPDATE Stocks
    SET quantityOnHand = quantityOnHand + p_qty,
        lastRestockDate = CURDATE()
    WHERE labId = p_labId AND consId = p_consId;

    SELECT quantityOnHand INTO newQuantity
    FROM Stocks
    WHERE labId = p_labId AND consId = p_consId;
END //
DELIMITER ;

-- Demo 1: valid call (lab 1, consumable 1)
CALL RestockLab(1, 1, 20.00, @new_qty);
SELECT @new_qty AS newQuantity;

-- Demo 2: rejected, quantity is not positive
CALL RestockLab(1, 1, 0.00, @new_qty);

-- Demo 3: rejected, lab 2 does not stock consumable 1
CALL RestockLab(2, 1, 10.00, @new_qty);
