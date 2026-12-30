
CREATE DATABASE traffic_dept ;
USE traffic_dept ;

CREATE TABLE Drivers (
    driver_id VARCHAR(10) PRIMARY KEY,
    first_name VARCHAR(50),
    last_name VARCHAR(50),
    date_of_birth DATE,
    phone_number VARCHAR(13)
);

CREATE TABLE Vehicles (
    vehicle_id VARCHAR(10) PRIMARY KEY,
    plate_number VARCHAR(20),
    model VARCHAR(50),
    driver_id VARCHAR(10),
    FOREIGN KEY (driver_id) REFERENCES Drivers(driver_id)
);

CREATE TABLE Violations (
    violation_id VARCHAR(10) PRIMARY KEY,
    driver_id VARCHAR(10),
    violation_type VARCHAR(50),
    violation_date DATE,
    FOREIGN KEY (driver_id) REFERENCES Drivers(driver_id)
);



 CREATE TABLE TrafficOfficers(
         officer_id VARCHAR(10) PRIMARY KEY,
		 first_name VARCHAR(50),
         last_name VARCHAR(50),
		 badge_number VARCHAR(10)
 );
 
 
CREATE TABLE Fines(
    fine_id VARCHAR(10) PRIMARY KEY,
    violation_id VARCHAR(10),
    amount DECIMAL(10,2),
    payment_status VARCHAR(50),
    FOREIGN KEY (violation_id) REFERENCES Violations(violation_id)
);