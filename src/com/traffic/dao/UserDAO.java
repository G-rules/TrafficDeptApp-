package com.traffic.dao;

import com.traffic.model.User;
import com.traffic.util.DBConnection;
import org.mindrot.jbcrypt.BCrypt;

import java.sql.*;
import java.util.ArrayList;
import java.util.List;

public class UserDAO {

    // =====================================================
    // AUTO-GENERATE USER ID
    // =====================================================

    private String generateNextUserId(Connection c) throws SQLException {
        String sql = "SELECT user_id FROM user ORDER BY user_id DESC LIMIT 1";
        try (PreparedStatement ps = c.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {
            if (rs.next()) {
                int number = Integer.parseInt(rs.getString("user_id").substring(1));
                return "U" + String.format("%03d", number + 1);
            }
            return "U001";
        }
    }

    // =====================================================
    // AUTHENTICATE (login)
    // =====================================================

    /**
     * Returns the User if username exists, password matches, and account is active.
     * Returns null otherwise.
     */
    public User authenticate(String username, String plainPassword) throws SQLException {
        String sql = "SELECT * FROM user WHERE username = ? AND active = TRUE";
        try (Connection c = DBConnection.getConnection();
             PreparedStatement ps = c.prepareStatement(sql)) {
            ps.setString(1, username);
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    String hash = rs.getString("password");
                    if (BCrypt.checkpw(plainPassword, hash)) {
                        return mapUser(rs);
                    }
                }
            }
        }
        return null;
    }

    // =====================================================
    // GET ALL USERS
    // =====================================================

    public List<User> getAllUsers() throws SQLException {
        List<User> list = new ArrayList<>();
        String sql = "SELECT * FROM user ORDER BY role, full_name";
        try (Connection c = DBConnection.getConnection();
             PreparedStatement ps = c.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {
            while (rs.next()) list.add(mapUser(rs));
        }
        return list;
    }

    // =====================================================
    // GET USER BY ID
    // =====================================================

    public User getUserById(String userId) throws SQLException {
        String sql = "SELECT * FROM user WHERE user_id = ?";
        try (Connection c = DBConnection.getConnection();
             PreparedStatement ps = c.prepareStatement(sql)) {
            ps.setString(1, userId);
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) return mapUser(rs);
            }
        }
        return null;
    }

    // =====================================================
    // FIND BY USERNAME
    // =====================================================

    public User findByUsername(String username) {
        String sql = "SELECT username, password, full_name, driver_id, " +
                     "security_question, security_answer " +
                     "FROM user WHERE username = ? LIMIT 1";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setString(1, username);
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    User u = new User();
                    u.setUsername(rs.getString("username"));
                    u.setPassword(rs.getString("password"));
                    u.setFullName(rs.getString("full_name"));
                    u.setDriverId(rs.getString("driver_id"));
                    u.setSecurityQuestion(rs.getString("security_question"));
                    u.setSecurityAnswer(rs.getString("security_answer"));
                    return u;
                }
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return null;
    }

    // =====================================================
    // CHECK USERNAME DUPLICATE
    // =====================================================

    private boolean isUsernameTaken(Connection c, String username, String excludeUserId)
            throws SQLException {
        String sql = excludeUserId == null
                ? "SELECT COUNT(*) FROM user WHERE username = ?"
                : "SELECT COUNT(*) FROM user WHERE username = ? AND user_id <> ?";
        try (PreparedStatement ps = c.prepareStatement(sql)) {
            ps.setString(1, username);
            if (excludeUserId != null) ps.setString(2, excludeUserId);
            try (ResultSet rs = ps.executeQuery()) {
                rs.next();
                return rs.getInt(1) > 0;
            }
        }
    }

    // =====================================================
    // ADD USER
    // =====================================================

    public void addUser(User u, String plainPassword) throws SQLException {
        validateUser(u, plainPassword, true);

        try (Connection c = DBConnection.getConnection()) {
            if (isUsernameTaken(c, u.getUsername(), null)) {
                throw new SQLException("Username '" + u.getUsername() + "' is already taken");
            }

            // Role-based validation rules for cross-reference IDs
            if ("DRIVER".equalsIgnoreCase(u.getRole())) {
                if (u.getDriverId() == null || u.getDriverId().trim().isEmpty()) {
                    throw new SQLException("A Driver account must be linked to a Driver ID");
                }
            } else {
                // Force null clear for non-driver accounts (Admins, Managers, Officers)
                u.setDriverId(null);
            }

            String newId = generateNextUserId(c);
            u.setUserId(newId);

            String hash = BCrypt.hashpw(plainPassword, BCrypt.gensalt());

            String sql = "INSERT INTO user (user_id, username, password, role, driver_id, full_name, active) " +
                         "VALUES (?,?,?,?,?,?,?)";
            try (PreparedStatement ps = c.prepareStatement(sql)) {
                ps.setString(1, u.getUserId());
                ps.setString(2, u.getUsername());
                ps.setString(3, hash);
                ps.setString(4, u.getRole().toUpperCase());
                ps.setString(5, u.getDriverId());
                ps.setString(6, u.getFullName());
                ps.setBoolean(7, true);
                ps.executeUpdate();
            }
        }
    }

    // =====================================================
    // UPDATE USER (no password change here)
    // =====================================================

    public void updateUser(User u) throws SQLException {
        validateUser(u, null, false);

        try (Connection c = DBConnection.getConnection()) {
            if (isUsernameTaken(c, u.getUsername(), u.getUserId())) {
                throw new SQLException("Username '" + u.getUsername() + "' is already taken");
            }

            // Role-based validation rules during updates
            if ("DRIVER".equalsIgnoreCase(u.getRole())) {
                if (u.getDriverId() == null || u.getDriverId().trim().isEmpty()) {
                    throw new SQLException("A Driver account must be linked to a Driver ID");
                }
            } else {
                // Ensure field resets to null if a user's role is updated away from DRIVER
                u.setDriverId(null);
            }

            String sql = "UPDATE user SET username=?, role=?, driver_id=?, full_name=?, active=? " +
                         "WHERE user_id=?";
            try (PreparedStatement ps = c.prepareStatement(sql)) {
                ps.setString(1, u.getUsername());
                ps.setString(2, u.getRole().toUpperCase());
                ps.setString(3, u.getDriverId());
                ps.setString(4, u.getFullName());
                ps.setBoolean(5, u.isActive());
                ps.setString(6, u.getUserId());
                ps.executeUpdate();
            }
        }
    }

    // =====================================================
    // CHANGE PASSWORD
    // =====================================================

    public void changePassword(String userId, String newPlainPassword) throws SQLException {
        if (newPlainPassword == null || newPlainPassword.length() < 6) {
            throw new SQLException("Password must be at least 6 characters");
        }
        String hash = BCrypt.hashpw(newPlainPassword, BCrypt.gensalt());
        String sql = "UPDATE user SET password=? WHERE user_id=?";
        try (Connection c = DBConnection.getConnection();
             PreparedStatement ps = c.prepareStatement(sql)) {
            ps.setString(1, hash);
            ps.setString(2, userId);
            ps.executeUpdate();
        }
    }

    // =====================================================
    // UPDATE PASSWORD BY USERNAME  (for password-reset flow)
    // =====================================================

    public boolean updatePassword(String username, String newPassword) {
        String sql = "UPDATE user SET password = ? WHERE username = ?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {

            // Hash the password before saving — same as registration
            String hashed = BCrypt.hashpw(newPassword, BCrypt.gensalt());

            ps.setString(1, hashed);
            ps.setString(2, username);
            return ps.executeUpdate() > 0;

        } catch (SQLException e) {
            e.printStackTrace();
            return false;
        }
    }

    // =====================================================
    // TOGGLE ACTIVE
    // =====================================================

    public void setActive(String userId, boolean active) throws SQLException {
        String sql = "UPDATE user SET active=? WHERE user_id=?";
        try (Connection c = DBConnection.getConnection();
             PreparedStatement ps = c.prepareStatement(sql)) {
            ps.setBoolean(1, active);
            ps.setString(2, userId);
            ps.executeUpdate();
        }
    }

    // =====================================================
    // VERIFY DRIVER DATE OF BIRTH
    // =====================================================

    public boolean verifyDriverDob(String driverId, String dateOfBirth) {
        String sql = "SELECT COUNT(*) FROM driver WHERE driver_id = ? AND date_of_birth = ?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {

            ps.setString(1, driverId);
            ps.setString(2, dateOfBirth);  // "yyyy-MM-dd" matches MySQL DATE format

            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) return rs.getInt(1) > 0;
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return false;
    }

    // =====================================================
    // VALIDATION
    // =====================================================

    private void validateUser(User u, String password, boolean isNew) throws SQLException {
        if (u.getUsername() == null || u.getUsername().trim().isEmpty()) {
            throw new SQLException("Username is required");
        }
        if (!u.getUsername().matches("^[A-Za-z0-9._]{3,50}$")) {
            throw new SQLException("Username must be 3–50 characters: letters, numbers, dots, underscores only");
        }
        if (u.getFullName() == null || u.getFullName().trim().isEmpty()) {
            throw new SQLException("Full name is required");
        }
        if (!isValidRole(u.getRole())) {
            throw new SQLException("Role must be ADMIN, MANAGER, OFFICER, or DRIVER");
        }
        if (isNew) {
            if (password == null || password.length() < 6) {
                throw new SQLException("Password must be at least 6 characters");
            }
        }
    }

    private boolean isValidRole(String role) {
        if (role == null) return false;
        return role.toUpperCase().matches("^(ADMIN|MANAGER|OFFICER|DRIVER)$");
    }

    // =====================================================
    // MAPPER
    // =====================================================

    private User mapUser(ResultSet rs) throws SQLException {
        return new User(
            rs.getString("user_id"),
            rs.getString("username"),
            rs.getString("password"),
            rs.getString("role"),
            rs.getString("driver_id"),
            rs.getString("full_name"),
            rs.getBoolean("active")
        );
    }
}