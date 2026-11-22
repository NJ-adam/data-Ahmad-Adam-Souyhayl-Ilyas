# Lab 7 - Part 5: program (tasks 3 to 6)
# The stored routines are created by 5_routines.sql.
# Run: DB_PASSWORD=... python3 lab7_part5_app.py   (asks for the password otherwise)

import os
import getpass
import mysql.connector

password = os.environ.get("DB_PASSWORD")
if password is None:
    password = getpass.getpass("MySQL password: ")

conn = mysql.connector.connect(
    host="localhost",
    user=os.environ.get("DB_USER", "root"),
    password=password,
    database="lab6"
)
cursor = conn.cursor()


def run_tasks():
    # Task 3: parameterized query by laboratory name
    lab_name = "Physics Laboratory"
    q3 = (
        "SELECT eu.serialNo, em.commercialName "
        "FROM EquipmentUnit eu, EquipmentModel em, Laboratory l "
        "WHERE eu.modelId = em.modelId "
        "AND eu.labId = l.labId "
        "AND l.name = %s "
        "AND eu.status = 'InService'"
    )
    cursor.execute(q3, (lab_name,))
    print("=== Task 3: InService units in", lab_name, "===")
    for row in cursor.fetchall():
        print("Serial:", row[0], "| Model:", row[1])


    # Task 4: LOW rows of the LaboratoryStockSummary view
    q4 = (
        "SELECT labName, consumableName, quantityOnHand, reorderThreshold, stockLevel "
        "FROM LaboratoryStockSummary "
        "WHERE stockLevel = 'LOW'"
    )
    cursor.execute(q4)
    print("\n=== Task 4: LOW stock ===")
    for row in cursor.fetchall():
        print("Lab:", row[0], "| Consumable:", row[1], "| On hand:", row[2], "| Threshold:", row[3])


    # Task 5: call RestockLab through the stored-procedure interface
    result = cursor.callproc("RestockLab", (1, 1, 15.00, 0))
    conn.commit()
    print("\n=== Task 5: RestockLab(1, 1, 15) ===")
    print("Returned newQuantity:", result[3])


    # Task 6: an INSERT rejected by the certification trigger
    print("\n=== Task 6: certification trigger ===")
    try:
        cursor.execute("INSERT INTO Reserves (resId, serialNo) VALUES (706, 'MIC-001')")
        conn.commit()
        print("Insert accepted (unexpected)")
    except mysql.connector.Error as e:
        print("Insert rejected:", e.msg)


# An unexpected database error stops the program with a short message
try:
    run_tasks()
except mysql.connector.Error as e:
    print("\nProgram stopped by a database error:", e)

cursor.close()
conn.close()
print("\nDone.")
