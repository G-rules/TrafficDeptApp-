package com.traffic.dao;

import com.traffic.model.*;
import com.traffic.util.DBConnection;
import com.traffic.model.Driver;
import java.sql.*;
import java.time.LocalDate;
import java.time.Period;
import java.util.*;
import java.util.Date;
import java.util.Calendar;
import com.traffic.model.Fine;

public class TrafficDAO {

    private static final String PLATE_REGEX =
        "^[A-Za-z0-9]{6}-(GP|NW|EC|ZN|L|MP|WC|NC|FS)$";

    // =====================================================
    // DRIVER ID AUTO GENERATION
    // =====================================================

    private String generateNextDriverId(Connection c) throws SQLException {
        String sql = "SELECT driver_id FROM driver ORDER BY driver_id DESC LIMIT 1";
        try (PreparedStatement ps = c.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {
            if (rs.next()) {
                String lastId = rs.getString("driver_id");
                int number = Integer.parseInt(lastId.substring(1));
                return "D" + String.format("%03d", number + 1);
            }
            return "D001";
        }
    }

    // =====================================================
    // PHONE NUMBER DUPLICATE CHECK
    // =====================================================

    private boolean isPhoneDuplicate(Connection c,
                                     String phone,
                                     String excludeDriverId) throws SQLException {
        String sql = excludeDriverId == null
                ? "SELECT COUNT(*) FROM driver WHERE phone_number = ?"
                : "SELECT COUNT(*) FROM driver WHERE phone_number = ? AND driver_id <> ?";
        try (PreparedStatement ps = c.prepareStatement(sql)) {
            ps.setString(1, phone);
            if (excludeDriverId != null) ps.setString(2, excludeDriverId);
            try (ResultSet rs = ps.executeQuery()) {
                rs.next();
                return rs.getInt(1) > 0;
            }
        }
    }

    // =====================================================
    // DRIVER METHODS
    // =====================================================

    public List<Driver> getAllDrivers() throws SQLException {
        List<Driver> list = new ArrayList<>();
        String sql = "SELECT * FROM driver ORDER BY last_name, first_name";
        try (Connection c = DBConnection.getConnection();
             PreparedStatement ps = c.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {
            while (rs.next()) list.add(mapDriver(rs));
        }
        return list;
    }

    public Driver getDriverById(String id) throws SQLException {
        String sql = "SELECT * FROM driver WHERE driver_id = ?";
        try (Connection c = DBConnection.getConnection();
             PreparedStatement ps = c.prepareStatement(sql)) {
            ps.setString(1, id);
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) return mapDriver(rs);
            }
        }
        return null;
    }

    public Driver searchDriverById(String id) throws SQLException {
        return getDriverById(id);
    }

    public List<Driver> searchDrivers(String term) throws SQLException {
        List<Driver> list = new ArrayList<>();
        String sql = "SELECT * FROM driver " +
                "WHERE first_name LIKE ? OR last_name LIKE ? OR driver_id LIKE ? " +
                "ORDER BY last_name";
        try (Connection c = DBConnection.getConnection();
             PreparedStatement ps = c.prepareStatement(sql)) {
            String t = "%" + term + "%";
            ps.setString(1, t); ps.setString(2, t); ps.setString(3, t);
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) list.add(mapDriver(rs));
            }
        }
        return list;
    }

    // =====================================================
    // ADD DRIVER WITH FULL VALIDATION
    // =====================================================

  public void addDriver(Driver d) throws SQLException {

    try (Connection c = DBConnection.getConnection()) {

    d.setDriverId(generateNextDriverId(c));

    // Auto-generate licence details
    d.setLicenceNumber(generateLicenceNumber(c));

    Date issueDate = new Date();

    Calendar cal = Calendar.getInstance();
    cal.setTime(issueDate);
    cal.add(Calendar.YEAR, 10);

    Date expiryDate = cal.getTime();

    d.setLicenceIssueDate(issueDate);
    d.setLicenceExpiryDate(expiryDate);
    d.setLicenceStatus("Valid");

    // validation code continues...

        // Generate Licence Number Automatically
        d.setLicenceNumber(generateLicenceNumber(c));

        // Licence Issue Date = Today
        d.setLicenceIssueDate(LocalDate.now().toString());

        // Licence Expiry Date = 10 Years Later
        d.setLicenceExpiryDate(java.sql.Date.valueOf(LocalDate.now().plusYears(10)));

        // Licence Status
        d.setLicenceStatus("Valid");

        // Validation
        if (d.getFirstName() == null ||
            !d.getFirstName().matches("^[A-Za-z]+$")) {
            throw new SQLException("First name must contain letters only");
        }

        if (d.getLastName() == null ||
            !d.getLastName().matches("^[A-Za-z]+$")) {
            throw new SQLException("Last name must contain letters only");
        }

        if (d.getPhoneNumber() == null ||
            !d.getPhoneNumber().matches("^0\\d{9}$")) {
            throw new SQLException(
                "Phone number must start with 0 and be exactly 10 digits"
            );
        }

        if (isPhoneDuplicate(c, d.getPhoneNumber(), null)) {
            throw new SQLException("Phone number already exists");
        }

        LocalDate dob;

        try {
            dob = LocalDate.parse(d.getDateOfBirth());
        } catch (Exception e) {
            throw new SQLException("Invalid date format");
        }

        if (Period.between(dob, LocalDate.now()).getYears() < 18) {
            throw new SQLException(
                "Driver must be at least 18 years old"
            );
        }

 
String sql =
    "INSERT INTO driver " +
    "(driver_id, first_name, last_name, date_of_birth, phone_number, " +
    "licence_number, licence_issue_date, licence_expiry_date, licence_status) " +
    "VALUES (?,?,?,?,?,?,?,?,?)";
    try (PreparedStatement ps = c.prepareStatement(sql)) {

    ps.setString(1, d.getDriverId());
    ps.setString(2, d.getFirstName());
    ps.setString(3, d.getLastName());
    ps.setString(4, d.getDateOfBirth());
    ps.setString(5, d.getPhoneNumber());

    ps.setString(6, d.getLicenceNumber());

    ps.setDate(7,
        new java.sql.Date(d.getLicenceIssueDate().getTime()));

    ps.setDate(8,
        new java.sql.Date(d.getLicenceExpiryDate().getTime()));

    ps.setString(9, d.getLicenceStatus());

    ps.executeUpdate();
}
    
    
    }
}
    // =====================================================
    // GET LATEST DRIVER ID BY PHONE
    // =====================================================

    public String getLatestDriverIdByPhone(String phone) throws SQLException {
        String sql = "SELECT driver_id FROM driver WHERE phone_number = ? LIMIT 1";
        try (Connection c = DBConnection.getConnection();
             PreparedStatement ps = c.prepareStatement(sql)) {
            ps.setString(1, phone);
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) return rs.getString("driver_id");
            }
        }
        return null;
    }

    // =====================================================
    // UPDATE DRIVER WITH FULL VALIDATION
    // =====================================================

    public void updateDriver(Driver d) throws SQLException {
        if (!d.getFirstName().matches("^[A-Za-z]+$"))
            throw new SQLException("First name must contain letters only");
        if (!d.getLastName().matches("^[A-Za-z]+$"))
            throw new SQLException("Last name must contain letters only");
        if (!d.getPhoneNumber().matches("^0\\d{9}$"))
            throw new SQLException("Phone number must start with 0 and be exactly 10 digits");

        LocalDate dob = LocalDate.parse(d.getDateOfBirth());
        if (Period.between(dob, LocalDate.now()).getYears() < 18)
            throw new SQLException("Driver must be at least 18 years old");

        try (Connection c = DBConnection.getConnection()) {
            if (isPhoneDuplicate(c, d.getPhoneNumber(), d.getDriverId()))
                throw new SQLException("Phone number already exists");

            String sql =
                "UPDATE driver SET first_name=?, last_name=?, date_of_birth=?, " +
                "phone_number=?, licence_expiry_date=?, licence_status=? WHERE driver_id=?";
            try (PreparedStatement ps = c.prepareStatement(sql)) {
                ps.setString(1, d.getFirstName());
                ps.setString(2, d.getLastName());
                ps.setString(3, d.getDateOfBirth());
                ps.setString(4, d.getPhoneNumber());
                ps.setDate(5, d.getLicenceExpiryDate() != null
                        ? new java.sql.Date(d.getLicenceExpiryDate().getTime()) : null);
                ps.setString(6, d.getLicenceStatus());
                ps.setString(7, d.getDriverId());
                ps.executeUpdate();
            }
        }
    }

    public void deleteDriver(String driverId) throws SQLException {
        String sql = "DELETE FROM driver WHERE driver_id=?";
        try (Connection c = DBConnection.getConnection();
             PreparedStatement ps = c.prepareStatement(sql)) {
            ps.setString(1, driverId);
            ps.executeUpdate();
        }
    }

    public Driver searchDriver(String term) throws SQLException {
        String sql =
            "SELECT * FROM driver " +
            "WHERE driver_id=? OR phone_number=? OR first_name LIKE ? OR last_name LIKE ? LIMIT 1";
        try (Connection c = DBConnection.getConnection();
             PreparedStatement ps = c.prepareStatement(sql)) {
            ps.setString(1, term); ps.setString(2, term);
            ps.setString(3, "%" + term + "%"); ps.setString(4, "%" + term + "%");
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) return mapDriver(rs);
            }
        }
        return null;
    }

    // =====================================================
    // VEHICLE METHODS
    // =====================================================

    public List<Vehicle> getAllVehicles() throws SQLException {
        List<Vehicle> list = new ArrayList<>();
        String sql = "SELECT v.*, CONCAT(d.first_name,' ',d.last_name) AS driver_name " +
                "FROM vehicle v JOIN driver d ON v.driver_id = d.driver_id ORDER BY v.plate_number";
        try (Connection c = DBConnection.getConnection();
             PreparedStatement ps = c.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {
            while (rs.next()) {
                Vehicle v = mapVehicle(rs);
                v.setDriverName(rs.getString("driver_name"));
                list.add(v);
            }
        }
        return list;
    }

    private boolean isValidPlateNumber(String plate) {
        if (plate == null) return false;
        return plate.toUpperCase().matches("^[A-Za-z0-9]{6}-(GP|NW|EC|ZN|L|MP|WC|NC|FS)$");
    }

    public void addVehicle(Vehicle v) throws SQLException {
        if (!isValidPlateNumber(v.getPlateNumber()))
            throw new IllegalArgumentException(
                "Invalid plate number format. Required format: XXXXXX-Province (e.g., ABC123-GP)");
        String sql = "INSERT INTO vehicle (vehicle_id, plate_number, model, driver_id) VALUES (?,?,?,?)";
        try (Connection c = DBConnection.getConnection();
             PreparedStatement ps = c.prepareStatement(sql)) {
            ps.setString(1, v.getVehicleId()); ps.setString(2, v.getPlateNumber());
            ps.setString(3, v.getModel());     ps.setString(4, v.getDriverId());
            ps.executeUpdate();
        }
    }

    public void updateVehicle(Vehicle v) throws SQLException {
        if (!isValidPlateNumber(v.getPlateNumber()))
            throw new IllegalArgumentException("Invalid plate number format. Required format: XXXXXX-Province (e.g., ABC123-GP)");
        String sql = "UPDATE vehicle SET plate_number=?, model=?, driver_id=? WHERE vehicle_id=?";
        try (Connection c = DBConnection.getConnection();
             PreparedStatement ps = c.prepareStatement(sql)) {
            ps.setString(1, v.getPlateNumber()); ps.setString(2, v.getModel());
            ps.setString(3, v.getDriverId());    ps.setString(4, v.getVehicleId());
            ps.executeUpdate();
        }
    }

    public void deleteVehicle(String vehicleId) throws SQLException {
        String sql = "DELETE FROM vehicle WHERE vehicle_id=?";
        try (Connection c = DBConnection.getConnection();
             PreparedStatement ps = c.prepareStatement(sql)) {
            ps.setString(1, vehicleId);
            ps.executeUpdate();
        }
    }

    public List<Vehicle> searchVehicles(String term) throws SQLException {
        List<Vehicle> list = new ArrayList<>();
        String sql =
            "SELECT v.*, CONCAT(d.first_name,' ',d.last_name) AS driver_name " +
            "FROM vehicle v JOIN driver d ON v.driver_id = d.driver_id " +
            "WHERE v.vehicle_id LIKE ? OR v.plate_number LIKE ? OR v.model LIKE ? " +
            "OR d.first_name LIKE ? OR d.last_name LIKE ? ORDER BY v.plate_number";
        try (Connection c = DBConnection.getConnection();
             PreparedStatement ps = c.prepareStatement(sql)) {
            String t = "%" + term.trim() + "%";
            ps.setString(1, t); ps.setString(2, t); ps.setString(3, t);
            ps.setString(4, t); ps.setString(5, t);
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    Vehicle v = mapVehicle(rs);
                    v.setDriverName(rs.getString("driver_name"));
                    list.add(v);
                }
            }
        }
        return list;
    }

    public List<Vehicle> getVehiclesByDriver(String driverId) throws SQLException {

    List<Vehicle> list = new ArrayList<>();

    String sql =
        "SELECT * FROM vehicle WHERE driver_id=?";

    try (
        Connection c = DBConnection.getConnection();
        PreparedStatement ps = c.prepareStatement(sql)
    ) {

        ps.setString(1, driverId);

        try (ResultSet rs = ps.executeQuery()) {

            while (rs.next()) {

                Vehicle v = new Vehicle(
                    rs.getString("vehicle_id"),
                    rs.getString("plate_number"),
                    rs.getString("model"),
                    rs.getString("driver_id")
                );

                list.add(v);
            }
        }
    }

    return list;
}

    // =====================================================
    // VIOLATION METHODS
    // =====================================================

    public List<Violation> getAllViolations() throws SQLException {
        List<Violation> list = new ArrayList<>();
        String sql =
            "SELECT v.*, d.first_name, d.last_name " +
            "FROM violation v LEFT JOIN driver d ON v.driver_id = d.driver_id " +
            "ORDER BY v.violation_date DESC";
        try (Connection c = DBConnection.getConnection();
             PreparedStatement ps = c.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {
            while (rs.next()) {
                Violation v = mapViolation(rs);
                v.setDriverName(rs.getString("first_name") + " " + rs.getString("last_name"));
                list.add(v);
            }
        }
        return list;
    }

    public Violation getViolationById(String violationId) throws SQLException {
        String sql =
            "SELECT v.*, d.first_name, d.last_name " +
            "FROM violation v LEFT JOIN driver d ON v.driver_id = d.driver_id " +
            "WHERE v.violation_id = ?";
        try (Connection c = DBConnection.getConnection();
             PreparedStatement ps = c.prepareStatement(sql)) {
            ps.setString(1, violationId);
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    Violation v = mapViolation(rs);
                    v.setDriverName(rs.getString("first_name") + " " + rs.getString("last_name"));
                    return v;
                }
            }
        }
        return null;
    }

    public Violation findSingleViolation(String keyword) throws SQLException {
        if (keyword == null || keyword.trim().isEmpty()) return null;
        String sql =
            "SELECT v.*, d.first_name, d.last_name " +
            "FROM violation v LEFT JOIN driver d ON v.driver_id = d.driver_id " +
            "WHERE v.violation_id=? OR v.driver_id=? " +
            "OR v.violation_type LIKE ? OR d.first_name LIKE ? OR d.last_name LIKE ? LIMIT 1";
        try (Connection c = DBConnection.getConnection();
             PreparedStatement ps = c.prepareStatement(sql)) {
            String like = "%" + keyword.trim() + "%";
            ps.setString(1, keyword.trim()); ps.setString(2, keyword.trim());
            ps.setString(3, like); ps.setString(4, like); ps.setString(5, like);
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    Violation v = mapViolation(rs);
                    v.setDriverName(rs.getString("first_name") + " " + rs.getString("last_name"));
                    return v;
                }
            }
        }
        return null;
    }

    public List<Violation> getViolationsByDriver(String driverId) throws SQLException {
        List<Violation> list = new ArrayList<>();
        String sql =
            "SELECT v.*, d.first_name, d.last_name " +
            "FROM violation v LEFT JOIN driver d ON v.driver_id = d.driver_id " +
            "WHERE v.driver_id=? ORDER BY v.violation_date DESC";
        try (Connection c = DBConnection.getConnection();
             PreparedStatement ps = c.prepareStatement(sql)) {
            ps.setString(1, driverId);
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    Violation v = mapViolation(rs);
                    v.setDriverName(rs.getString("first_name") + " " + rs.getString("last_name"));
                    list.add(v);
                }
            }
        }
        return list;
    }

    public List<Violation> searchViolations(String keyword) throws SQLException {
        List<Violation> list = new ArrayList<>();
        if (keyword == null || keyword.trim().isEmpty()) return list;
        String sql =
            "SELECT v.*, d.first_name, d.last_name " +
            "FROM violation v LEFT JOIN driver d ON v.driver_id = d.driver_id " +
            "WHERE v.violation_id LIKE ? OR v.driver_id LIKE ? OR v.violation_type LIKE ? " +
            "OR d.first_name LIKE ? OR d.last_name LIKE ? ORDER BY v.violation_date DESC";
        try (Connection c = DBConnection.getConnection();
             PreparedStatement ps = c.prepareStatement(sql)) {
            String t = "%" + keyword.trim() + "%";
            ps.setString(1, t); ps.setString(2, t); ps.setString(3, t);
            ps.setString(4, t); ps.setString(5, t);
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    Violation v = mapViolation(rs);
                    v.setDriverName(rs.getString("first_name") + " " + rs.getString("last_name"));
                    list.add(v);
                }
            }
        }
        return list;
    }

    // =====================================================
    // ADD VIOLATION  +  AUTO-GENERATE FINE  (single transaction)
    // =====================================================

    public void addViolation(Violation v) throws SQLException {
        Connection c = null;
        try {
            c = DBConnection.getConnection();
            c.setAutoCommit(false);

            // ── 1. Validate driver exists ────────────────────────────
            if (!driverExists(c, v.getDriverId()))
                throw new SQLException("Driver ID '" + v.getDriverId() + "' does not exist.");

            // ── 2. Resolve "Other" type → use description ────────────
            String type = v.getViolationType();
            if ("Other".equalsIgnoreCase(type)
                    && v.getDescription() != null
                    && !v.getDescription().trim().isEmpty()) {
                type = v.getDescription().trim();
                v.setViolationType(type);
            }

            // ── 3. Generate violation ID (e.g. VL001, VL002 …) ──────
            String violationId = generateNextViolationId(c);
            v.setViolationId(violationId);

            // ── 4. Insert violation ───────────────────────────────────
           String insertViolation =
    "INSERT INTO violation " +
    "(violation_id, driver_id, violation_type, violation_date, officer_name) " +
    "VALUES (?,?,?,?,?)";
            try (PreparedStatement ps = c.prepareStatement(insertViolation)) {
          ps.setString(1, violationId);
ps.setString(2, v.getDriverId());
ps.setString(3, type);
ps.setString(4, v.getViolationDate());
ps.setString(5, v.getOfficerName());
       ps.executeUpdate(); 
            }

            // ── 5. Generate fine ID  (e.g. FVL001) ───────────────────
            String fineId    = "F" + violationId;          // FVL001, FVL002 …
            double amount    = fineAmount(type);
            String dueDate   = LocalDate.parse(v.getViolationDate()).plusDays(32).toString();       // 30-day payment window

            String insertFine =
                "INSERT INTO fine (fine_id, violation_id, amount, payment_status, due_date) " +
                "VALUES (?,?,?,'UNPAID',?)";
            try (PreparedStatement ps = c.prepareStatement(insertFine)) {
                ps.setString(1, fineId);
                ps.setString(2, violationId);
                ps.setDouble(3, amount);
                ps.setString(4, dueDate);
                ps.executeUpdate();
            }

            c.commit();

        } catch (SQLException e) {
            if (c != null) { try { c.rollback(); } catch (SQLException ignored) {} }
            throw e;
        } finally {
            if (c != null) {
                try { c.setAutoCommit(true); c.close(); } catch (SQLException ignored) {}
            }
        }
    }

    // =====================================================
    // UPDATE VIOLATION
    // =====================================================

    public void updateViolation(Violation v) throws SQLException {
        if (v.getViolationId() == null || v.getViolationId().trim().isEmpty())
            throw new SQLException("Violation ID is required");
        if (v.getDriverId() == null || v.getDriverId().trim().isEmpty())
            throw new SQLException("Driver ID is required");
        if (v.getViolationType() == null || v.getViolationType().trim().isEmpty())
            throw new SQLException("Violation type is required");
        if (v.getViolationDate() == null || v.getViolationDate().trim().isEmpty())
            throw new SQLException("Violation date is required");

        // Resolve "Other" type
        String type = v.getViolationType();
        if ("Other".equalsIgnoreCase(type)
                && v.getDescription() != null
                && !v.getDescription().trim().isEmpty()) {
            type = v.getDescription().trim();
        }

        // Date must not be in the future
        if (LocalDate.parse(v.getViolationDate()).isAfter(LocalDate.now()))
            throw new SQLException("Violation date cannot be in the future");

        String sql =
            "UPDATE violation SET driver_id=?, violation_type=?, violation_date=? " +
            "WHERE violation_id=?";
        try (Connection c = DBConnection.getConnection();
             PreparedStatement ps = c.prepareStatement(sql)) {
            ps.setString(1, v.getDriverId());
            ps.setString(2, type);
            ps.setString(3, v.getViolationDate());
            ps.setString(4, v.getViolationId());
            ps.executeUpdate();
        }
    }

    // =====================================================
    // FINE METHODS
    // =====================================================

    public List<Fine> getAllFines() throws SQLException {
        List<Fine> list = new ArrayList<>();
        String sql =
            "SELECT f.*, v.violation_type, v.violation_date, " +
            "CONCAT(d.first_name,' ',d.last_name) AS driver_name " +
            "FROM fine f " +
            "JOIN violation v ON f.violation_id = v.violation_id " +
            "JOIN driver d ON v.driver_id = d.driver_id " +
            "ORDER BY f.fine_id DESC";
        try (Connection c = DBConnection.getConnection();
             PreparedStatement ps = c.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {
            while (rs.next()) {
                Fine f = mapFine(rs);
                f.setDriverName(rs.getString("driver_name"));
                f.setViolationType(rs.getString("violation_type"));
                f.setViolationDate(rs.getString("violation_date"));
                list.add(f);
            }
        }
        return list;
    }

    public List<Fine> getFinesByDriver(String driverId) throws SQLException {
        List<Fine> list = new ArrayList<>();
        String sql =
            "SELECT f.*, v.violation_type, v.violation_date, " +
            "CONCAT(d.first_name,' ',d.last_name) AS driver_name " +
            "FROM fine f " +
            "JOIN violation v ON f.violation_id = v.violation_id " +
            "JOIN driver d ON v.driver_id = d.driver_id " +
            "WHERE v.driver_id=? ORDER BY f.fine_id DESC";
        try (Connection c = DBConnection.getConnection();
             PreparedStatement ps = c.prepareStatement(sql)) {
            ps.setString(1, driverId);
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    Fine f = mapFine(rs);
                    f.setDriverName(rs.getString("driver_name"));
                    f.setViolationType(rs.getString("violation_type"));
                    f.setViolationDate(rs.getString("violation_date"));
                    list.add(f);
                }
            }
        }
        return list;
    }

    public Fine findSingleFine(String keyword) throws SQLException {
        if (keyword == null || keyword.trim().isEmpty()) return null;
        String sql =
            "SELECT f.*, v.violation_type, v.violation_date, " +
            "CONCAT(d.first_name,' ',d.last_name) AS driver_name " +
            "FROM fine f " +
            "JOIN violation v ON f.violation_id = v.violation_id " +
            "JOIN driver d ON v.driver_id = d.driver_id " +
            "WHERE f.fine_id=? OR f.payment_status=? OR d.driver_id=? " +
            "OR d.first_name LIKE ? OR d.last_name LIKE ? LIMIT 1";
        try (Connection c = DBConnection.getConnection();
             PreparedStatement ps = c.prepareStatement(sql)) {
            String value = keyword.trim();
            String like  = "%" + value + "%";
            ps.setString(1, value); ps.setString(2, value); ps.setString(3, value);
            ps.setString(4, like);  ps.setString(5, like);
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    Fine f = mapFine(rs);
                    f.setDriverName(rs.getString("driver_name"));
                    f.setViolationType(rs.getString("violation_type"));
                    f.setViolationDate(rs.getString("violation_date"));
                    return f;
                }
            }
        }
        return null;
    }

    public void addFine(Fine f) throws SQLException {
        String sql = "INSERT INTO fine (fine_id, violation_id, amount, payment_status, due_date) VALUES (?,?,?,?,?)";
        try (Connection c = DBConnection.getConnection();
             PreparedStatement ps = c.prepareStatement(sql)) {
            ps.setString(1, f.getFineId());
            ps.setString(2, f.getViolationId());
            ps.setDouble(3, f.getAmount());
            ps.setString(4, f.getPaymentStatus());
            ps.setString(5, f.getDueDate());
            ps.executeUpdate();
        }
    }

    public void updateFineStatus(String fineId, String status) throws SQLException {
        String sql = "UPDATE fine SET payment_status=? WHERE fine_id=?";
        try (Connection c = DBConnection.getConnection();
             PreparedStatement ps = c.prepareStatement(sql)) {
            ps.setString(1, status);
            ps.setString(2, fineId);
            ps.executeUpdate();
        }
    }

    // =====================================================
    // REPORT SUMMARY
    // =====================================================

    public Map<String, Object> getReportSummary() throws SQLException {
        Map<String, Object> map = new HashMap<>();
        try (Connection con = DBConnection.getConnection()) {
            ResultSet rs;

            rs = con.createStatement().executeQuery("SELECT COUNT(*) FROM driver");
            rs.next(); map.put("totalDrivers", rs.getInt(1));

            rs = con.createStatement().executeQuery("SELECT COUNT(*) FROM vehicle");
            rs.next(); map.put("totalVehicles", rs.getInt(1));

            rs = con.createStatement().executeQuery("SELECT COUNT(*) FROM violation");
            rs.next(); map.put("totalViolations", rs.getInt(1));

            rs = con.createStatement().executeQuery("SELECT COUNT(*) FROM fine");
            rs.next(); map.put("totalFines", rs.getInt(1));

            rs = con.createStatement().executeQuery("SELECT COALESCE(SUM(amount),0) FROM fine");
            rs.next(); map.put("totalFineAmount", rs.getDouble(1));

            rs = con.createStatement().executeQuery("SELECT COUNT(*) FROM fine WHERE LOWER(payment_status)='paid'");
            rs.next(); map.put("paidFines", rs.getInt(1));

            rs = con.createStatement().executeQuery("SELECT COUNT(*) FROM fine WHERE LOWER(payment_status)='unpaid'");
            rs.next(); map.put("unpaidFines", rs.getInt(1));

            rs = con.createStatement().executeQuery("SELECT COUNT(*) FROM fine WHERE LOWER(payment_status)='pending'");
            rs.next(); map.put("pendingFines", rs.getInt(1));

            List<Map<String, Object>> topViolations = new ArrayList<>();
            rs = con.createStatement().executeQuery(
                "SELECT violation_type, COUNT(*) AS cnt FROM violation GROUP BY violation_type ORDER BY cnt DESC LIMIT 5");
            while (rs.next()) {
                Map<String, Object> row = new HashMap<>();
                row.put("type",  rs.getString("violation_type"));
                row.put("count", rs.getInt("cnt"));
                topViolations.add(row);
            }
            map.put("topViolations", topViolations);

            List<Map<String, Object>> topOffenders = new ArrayList<>();
            rs = con.createStatement().executeQuery(
                "SELECT CONCAT(d.first_name,' ',d.last_name) AS name, COUNT(*) AS cnt " +
                "FROM violation v JOIN driver d ON v.driver_id = d.driver_id " +
                "GROUP BY v.driver_id ORDER BY cnt DESC LIMIT 5");
            while (rs.next()) {
                Map<String, Object> row = new HashMap<>();
                row.put("name",  rs.getString("name"));
                row.put("count", rs.getInt("cnt"));
                topOffenders.add(row);
            }
            map.put("topOffenders", topOffenders);
        }
        return map;
    }

    // =====================================================
    // PRIVATE HELPERS
    // =====================================================

    private boolean driverExists(Connection c, String driverId) throws SQLException {
        String sql = "SELECT COUNT(*) FROM driver WHERE driver_id=?";
        try (PreparedStatement ps = c.prepareStatement(sql)) {
            ps.setString(1, driverId);
            try (ResultSet rs = ps.executeQuery()) { rs.next(); return rs.getInt(1) > 0; }
        }
    }

    private String generateNextViolationId(Connection c) throws SQLException {
        String sql = "SELECT violation_id FROM violation ORDER BY violation_id DESC LIMIT 1";
        try (PreparedStatement ps = c.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {
            if (rs.next()) {
                String lastId = rs.getString("violation_id");           // e.g. VL007
                int number = Integer.parseInt(lastId.replaceAll("[^0-9]", ""));
                return "VL" + String.format("%03d", number + 1);
            }
            return "VL001";
        }
    }

    /** Maps violation type to fine amount in Rands. */
    private double fineAmount(String type) {
        if (type == null) return 800.00;
        switch (type.trim()) {
            case "Speeding":                  return 1500.00;
            case "Running Red Light":         return 2000.00;
            case "Illegal Parking":           return  500.00;
            case "Driving Without Seatbelt":  return  750.00;
            case "Drunk Driving":             return 5000.00;
            case "Using Phone While Driving": return 1000.00;
            default:                          return  800.00;
        }
    }

    // =====================================================
    // MAPPERS
    // =====================================================

private Driver mapDriver(ResultSet rs) throws SQLException {

    Driver d = new Driver(
        rs.getString("driver_id"),
        rs.getString("first_name"),
        rs.getString("last_name"),
        rs.getString("date_of_birth"),
        rs.getString("phone_number")
    );

    d.setLicenceNumber(rs.getString("licence_number"));

    if (rs.getDate("licence_issue_date") != null) {
        d.setLicenceIssueDate(
            rs.getDate("licence_issue_date").toString()
        );
    }

    d.setLicenceExpiryDate(
        rs.getDate("licence_expiry_date")
    );

    d.setLicenceStatus(rs.getString("licence_status"));

    return d;
}

    private Vehicle mapVehicle(ResultSet rs) throws SQLException {
        return new Vehicle(
            rs.getString("vehicle_id"),
            rs.getString("plate_number"),
            rs.getString("model"),
            rs.getString("driver_id")
        );
    }

  private Violation mapViolation(ResultSet rs) throws SQLException {

    Violation v = new Violation(
        rs.getString("violation_id"),
        rs.getString("driver_id"),
        rs.getString("violation_type"),
        rs.getString("violation_date")
    );

    v.setOfficerName(rs.getString("officer_name"));
    v.setDescription(rs.getString("description"));
    v.setLocation(rs.getString("location"));

    return v;
}

private Fine mapFine(ResultSet rs) throws SQLException {
    Fine f = new Fine();
    f.setFineId(rs.getString("fine_id"));
    f.setViolationId(rs.getString("violation_id"));
    f.setAmount(rs.getDouble("amount"));
    f.setPaymentStatus(rs.getString("payment_status"));
    f.setDueDate(rs.getString("due_date"));   // ← ADD THIS LINE
    return f;
}
public String getMaxVehicleId() throws SQLException {
    String sql = "SELECT vehicle_id FROM vehicle ORDER BY vehicle_id DESC LIMIT 1";
    try (Connection conn = DBConnection.getConnection();
         Statement stmt = conn.createStatement();
         ResultSet rs = stmt.executeQuery(sql)) {
        return rs.next() ? rs.getString("vehicle_id") : null;
    }
}
    public List<Fine> searchFines(String keyword) throws SQLException {
    List<Fine> results = new ArrayList<>();
    String sql = "SELECT f.*, v.driver_id, v.violation_type, v.violation_date, " +
                 "d.first_name, d.last_name " +
                 "FROM fine f " +
                 "JOIN violation v ON f.violation_id = v.violation_id " +
                 "LEFT JOIN driver d ON v.driver_id = d.driver_id " +
                 "WHERE f.fine_id LIKE ? " +
                 "OR d.first_name LIKE ? " +
                 "OR d.last_name LIKE ? " +
                 "OR f.payment_status LIKE ?";
    try (Connection conn = DBConnection.getConnection();
         PreparedStatement ps = conn.prepareStatement(sql)) {
        String like = "%" + keyword + "%";
        ps.setString(1, like);
        ps.setString(2, like);
        ps.setString(3, like);
        ps.setString(4, like);
        try (ResultSet rs = ps.executeQuery()) {
            while (rs.next()) {
                Fine f = new Fine();
                f.setFineId(rs.getString("fine_id"));
                f.setViolationId(rs.getString("violation_id"));
                f.setAmount(rs.getDouble("amount"));
                f.setPaymentStatus(rs.getString("payment_status"));
                f.setViolationType(rs.getString("violation_type"));
                f.setViolationDate(rs.getString("violation_date"));
                f.setDriverId(rs.getString("driver_id"));
                String firstName = rs.getString("first_name");
                String lastName = rs.getString("last_name");
                if (firstName != null || lastName != null) {
                    f.setDriverName((firstName != null ? firstName : "") + " " + (lastName != null ? lastName : ""));
                }
                results.add(f);
            }
        }
    }
    return results;
}
    private String generateLicenceNumber(Connection c) throws SQLException {

    String sql =
        "SELECT licence_number " +
        "FROM driver " +
        "WHERE licence_number IS NOT NULL " +
        "ORDER BY licence_number DESC LIMIT 1";

    try (PreparedStatement ps = c.prepareStatement(sql);
         ResultSet rs = ps.executeQuery()) {

        if (rs.next()) {

            String last = rs.getString("licence_number");

            String digits = last.replaceAll("[^0-9]", "");

            int next = Integer.parseInt(digits) + 1;

            return "GP" + String.format("%06d", next);
        }

        return "GP000001";
    }
    }
}