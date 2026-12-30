package com.traffic.model;

public class User {

    private String  userId;
    private String  username;
    private String  password;   // BCrypt hash
    private String  role;       // ADMIN, MANAGER, OFFICER, DRIVER
    private String  driverId;   // linked driver (nullable for staff)
    private String  fullName;
    private boolean active;
    private String  securityQuestion;
    private String  securityAnswer;

    public User() {}

    public User(String userId, String username, String password,
                String role, String driverId, String fullName, boolean active) {
        this.userId   = userId;
        this.username = username;
        this.password = password;
        this.role     = role;
        this.driverId = driverId;
        this.fullName = fullName;
        this.active   = active;
    }

    // Getters
    public String  getUserId()           { return userId; }
    public String  getUsername()         { return username; }
    public String  getPassword()         { return password; }
    public String  getRole()             { return role; }
    public String  getDriverId()         { return driverId; }
    public String  getFullName()         { return fullName; }
    public boolean isActive()            { return active; }
    public String  getSecurityQuestion() { return securityQuestion; }
    public String  getSecurityAnswer()   { return securityAnswer; }

    // Setters
    public void setUserId(String v)           { userId           = v; }
    public void setUsername(String v)         { username         = v; }
    public void setPassword(String v)         { password         = v; }
    public void setRole(String v)             { role             = v; }
    public void setDriverId(String v)         { driverId         = v; }
    public void setFullName(String v)         { fullName         = v; }
    public void setActive(boolean v)          { active           = v; }
    public void setSecurityQuestion(String v) { securityQuestion = v; }
    public void setSecurityAnswer(String v)   { securityAnswer   = v; }

    // Role helpers — use these everywhere instead of string comparisons
    public boolean isAdmin()   { return "ADMIN".equalsIgnoreCase(role); }
    public boolean isManager() { return "MANAGER".equalsIgnoreCase(role); }
    public boolean isOfficer() { return "OFFICER".equalsIgnoreCase(role); }
    public boolean isDriver()  { return "DRIVER".equalsIgnoreCase(role); }

    @Override
    public String toString() {
        return "User{userId='" + userId + "', username='" + username +
               "', role='" + role + "', fullName='" + fullName + "'}";
    }
}