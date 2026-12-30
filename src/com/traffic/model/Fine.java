package com.traffic.model;

public class Fine {

    private String fineId;
    private String violationId;
    private double amount;
    private String paymentStatus;
    private String dueDate;
    private String violationDate;

    public String getViolationDate() {
        return violationDate;
    }

    public void setViolationDate(String violationDate) {
        this.violationDate = violationDate;
    }

    // Additional fields for display
    private String violationType;
    private String driverName;
    private String driverId;

    public Fine() {}

    public Fine(String fineId, String violationId, double amount, String paymentStatus,
                String dueDate, String violationDate, String violationType,
                String driverName, String driverId) {
        this.fineId         = fineId;
        this.violationId    = violationId;
        this.amount         = amount;
        this.paymentStatus  = paymentStatus;
        this.dueDate        = dueDate;
        this.violationDate  = violationDate;
        this.violationType  = violationType;
        this.driverName     = driverName;
        this.driverId       = driverId;
    }

    // Getters
    public String getFineId()        { return fineId; }
    public String getViolationId()   { return violationId; }
    public double getAmount()        { return amount; }
    public String getPaymentStatus() { return paymentStatus; }
    public String getDueDate()       { return dueDate; }
    public String getViolationType() { return violationType; }
    public String getDriverName()    { return driverName; }
    public String getDriverId()      { return driverId; }

    // Setters
    public void setFineId(String id)              { fineId = id; }
    public void setViolationId(String id)         { violationId = id; }
    public void setAmount(double amount)          { this.amount = amount; }
    public void setPaymentStatus(String status)   { paymentStatus = status; }
    public void setDueDate(String date)           { dueDate = date; }
    public void setViolationType(String type)     { violationType = type; }
    public void setDriverName(String name)        { driverName = name; }
    public void setDriverId(String id)            { driverId = id; }

    public boolean isPaid() {
        return "PAID".equalsIgnoreCase(paymentStatus);
    }

    @Override
    public String toString() {
        return "Fine{" +
                "fineId='"        + fineId        + '\'' +
                ", violationId='" + violationId   + '\'' +
                ", amount="       + amount         +
                ", paymentStatus='" + paymentStatus + '\'' +
                ", dueDate='"     + dueDate        + '\'' +
                '}';
    }
}