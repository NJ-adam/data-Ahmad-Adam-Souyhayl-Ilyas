-- Lab 7 — Part 1: Advanced queries (Adam)
-- Run after the Lab 6 baseline (database lab6).

USE lab6;


-- Q1 :
 
SELECT T1.firstName AS EmployeeFirstName, T1.lastName AS EmployeeLastName, T2.firstName AS SupervisorFirstName, T2.lastName AS SupervisorLastName
FROM (SELECT P1.firstName,P1.lastName,E1.supervisorPid FROM Employee E1 JOIN Person P1 ON E1.pid=P1.pid ) AS T1 LEFT OUTER JOIN (SELECT P2.firstName, P2.lastName, E2.pid FROM Employee E2 JOIN Person P2 ON E2.pid=P2.pid) AS T2 ON T1.supervisorPid =T2.pid;



-- Q2 : 


SELECT R.resId, P.firstName AS ApproverFirstName, P.lastName AS ApproverLastName
FROM Reservation R LEFT OUTER JOIN Person P ON R.approverPid=P.pid;


-- Q3 : 


SELECT  U1.serialNo, U2.serialNo
FROM EquipmentUnit U1 JOIN EquipmentUnit U2 on (U1.modelId=U2.modelId and U1.labId < U2.labId);


-- Q4 :

SELECT M.commercialName, COUNT(U.modelId) as number
FROM EquipmentModel M LEFT OUTER JOIN EquipmentUnit U ON M.ModelId=U.ModelId
GROUP BY M.commercialName;

-- Q5 : 

SELECT L.labId, U.serialNo
FROM Laboratory L JOIN EquipmentUnit U ON L.labId = U.labId
WHERE U.purchaseCost >= ALL (SELECT U2.purchaseCost
                       FROM EquipmentUnit U2
                       WHERE U2.labId = L.labId
                       );

-- Q6 : 

SELECT L.labId
FROM Laboratory L JOIN Stocks S ON L.labId = S.labId
GROUP BY L.labId
HAVING sum(S.quantityOnHand) > (SELECT avg(T.total)
                                  FROM (SELECT L.labId, sum(S.quantityOnHand) AS total
                                         FROM Laboratory L JOIN Stocks S ON L.labId = S.labId
                                         GROUP BY L.labId) AS T);


-- Q7 :


SELECT C.consId
FROM Consumable C
WHERE NOT EXISTS
  ((SELECT L.labId
    FROM Laboratory L)
    EXCEPT
    (SELECT S.labId 
      FROM Stocks S
      WHERE S.consId=C.consId      
      ));



