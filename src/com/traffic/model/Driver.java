package com.traffic.model;

import java.text.ParseException;
import java.text.SimpleDateFormat;
import java.util.Date;

public class Driver {
    private String driverId;
    private String firstName;
    private String lastName;
    private String dateOfBirth;
    private String phoneNumber;

    // Licence Fields
    private String licenceNumber;
    private Date licenceIssueDate;
    private Date licenceExpiryDate;
    private String licenceStatus;   // Valid, Expired, Suspended

    private static final SimpleDateFormat DATE_FORMAT = new SimpleDateFormat("yyyy-MM-dd");

    // Default constructor
    public Driver() {
    }

    // Parameterized constructor
    public Driver(String driverId, String firstName, String lastName,
                  String dateOfBirth, String phoneNumber) {
        this.driverId = driverId;
        this.firstName = firstName;
        this.lastName = lastName;
        this.dateOfBirth = dateOfBirth;
        this.phoneNumber = phoneNumber;
    }

    // =========================
    // GETTERS
    // =========================
    public String getDriverId()    { return driverId; }
    public String getFirstName()   { return firstName; }
    public String getLastName()    { return lastName; }
    public String getDateOfBirth() { return dateOfBirth; }
    public String getPhoneNumber() { return phoneNumber; }

    public String getFullName() {
        String first = firstName == null ? "" : firstName;
        String last  = lastName  == null ? "" : lastName;
        return (first + " " + last).trim();
    }

    public String getLicenceNumber()    { return licenceNumber; }
    public Date   getLicenceIssueDate() { return licenceIssueDate; }
    public Date   getLicenceExpiryDate(){ return licenceExpiryDate; }
    public String getLicenceStatus()    { return licenceStatus; }

    /** Returns licence issue date as "yyyy-MM-dd" string, or null */
    public String getLicenceIssueDateStr() {
        return licenceIssueDate != null ? DATE_FORMAT.format(licenceIssueDate) : null;
    }

    /** Returns licence expiry date as "yyyy-MM-dd" string, or null */
    public String getLicenceExpiryDateStr() {
        return licenceExpiryDate != null ? DATE_FORMAT.format(licenceExpiryDate) : null;
    }

    // =========================
    // SETTERS
    // =========================
    public void setDriverId(String v)    { this.driverId = v; }
    public void setFirstName(String v)   { this.firstName   = (v != null) ? v.trim() : null; }
    public void setLastName(String v)    { this.lastName    = (v != null) ? v.trim() : null; }
    public void setDateOfBirth(String v) { this.dateOfBirth = (v != null) ? v.trim() : null; }
    public void setPhoneNumber(String v) { this.phoneNumber = (v != null) ? v.trim() : null; }

    public void setLicenceNumber(String licenceNumber) {
        this.licenceNumber = (licenceNumber != null) ? licenceNumber.trim() : null;
    }

    /**
     * Accepts a "yyyy-MM-dd" string from servlet request parameters.
     * Parses it internally so MainServlet can call this directly with
     * req.getParameter("licence_issue_date") without a type mismatch.
     */
    public void setLicenceIssueDate(String s) {
        if (s == null || s.trim().isEmpty()) {
            this.licenceIssueDate = null;
            return;
        }
        try {
            this.licenceIssueDate = DATE_FORMAT.parse(s.trim());
        } catch (ParseException e) {
            this.licenceIssueDate = null;
        }
    }
    
    public void setLicenceIssueDate(Date date) {
    this.licenceIssueDate = date;
}
    
    

    /**
     * Accepts a "yyyy-MM-dd" string from servlet request parameters.
     */
    public void setLicenceExpiryDate(String s) {
        if (s == null || s.trim().isEmpty()) {
            this.licenceExpiryDate = null;
            return;
        }
        try {
            this.licenceExpiryDate = DATE_FORMAT.parse(s.trim());
        } catch (ParseException e) {
            this.licenceExpiryDate = null;
        }
    }
    
    public void setLicenceExpiryDate(Date date) {
    this.licenceExpiryDate = date;
}

    public void setLicenceStatus(String licenceStatus) {
        this.licenceStatus = licenceStatus;
    }

    // =========================
    // HELPER METHOD
    // =========================
    public boolean isLicenceValid() {
        if (licenceExpiryDate == null) return false;
        return licenceExpiryDate.after(new Date());
    }

    @Override
    public String toString() {
        return "Driver{" +
                "driverId='"      + driverId       + '\'' +
                ", fullName='"    + getFullName()   + '\'' +
                ", licenceNumber='"+ licenceNumber  + '\'' +
                ", licenceStatus='"+ licenceStatus  + '\'' +
                '}';
    }
}