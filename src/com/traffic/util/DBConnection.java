package com.traffic.util;

import java.sql.Connection;
import java.sql.DriverManager;
import java.sql.SQLException;

public class DBConnection {
 //   private static final String HOST     = "localhost";   
   // private static final String PORT     = "3306";
    //private static final String DATABASE = "trafficdepartmentmanagementdb";
   private static final String URL = "jdbc:mysql://localhost:3306/traffic_dept?zeroDateTimeBehavior=CONVERT_TO_NULL"
   
    + "&useSSL=false"
    + "&serverTimezone=UTC"
    + "&allowPublicKeyRetrieval=true";
    private static final String USER     = "root";
    private static final String PASSWORD = "system";
    // ─────────────────────────────────────────────────────────────────────

   

    public static Connection getConnection() throws SQLException {
        try {
            Class.forName("com.mysql.cj.jdbc.Driver");
        } catch (ClassNotFoundException e) {
            throw new SQLException("MySQL JDBC Driver not found. Add mysql-connector-j.jar to WEB-INF/lib", e);
        }
        return DriverManager.getConnection(URL, USER, PASSWORD);
    }
}
