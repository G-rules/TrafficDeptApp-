package com.traffic.model;

public class Violation {

    private String violationId;
    private String driverId;
    private String violationType;
    private String violationDate;
    private String driverName;
    private String officerName;
    private String description;
    private String location;

    public Violation() {
    }

    public Violation(String violationId,
                     String driverId,
                     String violationType,
                     String violationDate) {

        this.violationId = violationId;
        this.driverId = driverId;
        this.violationType = violationType;
        this.violationDate = violationDate;
    }

    public Violation(String violationId,
                     String driverId,
                     String violationType,
                     String violationDate,
                     String description,
                     String location) {

        this.violationId = violationId;
        this.driverId = driverId;
        this.violationType = violationType;
        this.violationDate = violationDate;
        this.description = description;
        this.location = location;
    }

    public String getViolationId() {
        return violationId;
    }

    public void setViolationId(String violationId) {
        this.violationId = violationId;
    }

    public String getDriverId() {
        return driverId;
    }

    public void setDriverId(String driverId) {
        this.driverId = driverId;
    }

    public String getViolationType() {
        return violationType;
    }

    public void setViolationType(String violationType) {
        this.violationType = violationType;
    }

    public String getViolationDate() {
        return violationDate;
    }

    public void setViolationDate(String violationDate) {
        this.violationDate = violationDate;
    }

    public String getDriverName() {
        return driverName;
    }

    public void setDriverName(String driverName) {
        this.driverName = driverName;
    }

    public String getOfficerName() {
        return officerName;
    }

    public void setOfficerName(String officerName) {
        this.officerName = officerName;
    }

    public String getDescription() {
        return description;
    }

    public void setDescription(String description) {
        this.description = description;
    }

    public String getLocation() {
        return location;
    }

    public void setLocation(String location) {
        this.location = location;
    }

    @Override
    public String toString() {
        return "Violation{" +
                "violationId='" + violationId + '\'' +
                ", driverId='" + driverId + '\'' +
                ", violationType='" + violationType + '\'' +
                ", violationDate='" + violationDate + '\'' +
                ", driverName='" + driverName + '\'' +
                ", officerName='" + officerName + '\'' +
                ", description='" + description + '\'' +
                ", location='" + location + '\'' +
                '}';
    }
}