package com.roomsync.dao;

import com.roomsync.model.User;
import com.roomsync.util.DBConnection;
import java.security.MessageDigest;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;

public class UserDAO {

    /**
     * Hashes a plain-text password using SHA-256.
     */
    public static String hashPassword(String password) {
        try {
            MessageDigest md = MessageDigest.getInstance("SHA-256");
            byte[] hash = md.digest(password.getBytes("UTF-8"));
            StringBuilder sb = new StringBuilder();
            for (byte b : hash) {
                String hex = Integer.toHexString(0xff & b);
                if (hex.length() == 1) {
                    sb.append('0');
                }
                sb.append(hex);
            }
            return sb.toString();
        } catch (Exception e) {
            throw new RuntimeException(e);
        }
    }

    /**
     * Registers a new user account in Apache Derby.
     */
    public boolean registerUser(User user) {
        String sql = "INSERT INTO users (user_id, full_name, email, faculty, password_hash, role) VALUES (?, ?, ?, ?, ?, ?)";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setString(1, user.getUserId());
            ps.setString(2, user.getFullName());
            ps.setString(3, user.getEmail());
            ps.setString(4, user.getFaculty());
            ps.setString(5, hashPassword(user.getPasswordHash()));
            ps.setString(6, user.getRole().toUpperCase());
            return ps.executeUpdate() > 0;
        } catch (SQLException | ClassNotFoundException e) {
            e.printStackTrace();
            return false;
        }
    }

    /**
     * Kept for compatibility if other classes call loginUser with 2 parameters.
     */
    public User loginUser(String loginId, String plainPassword) {
        return loginUser(loginId, plainPassword, null);
    }

    /**
     * Authenticates a user using either their ID prefix (before '@') or full email,
     * along with plain-text password and optional role filter.
     */
    public User loginUser(String loginId, String plainPassword, String role) {
        String cleanId = loginId.trim();
        String sql = "SELECT * FROM users WHERE (LOWER(email) LIKE LOWER(?) OR LOWER(email) = LOWER(?)) AND password_hash = ?";
        if (role != null && !role.trim().isEmpty()) {
            sql += " AND UPPER(role) = UPPER(?)";
        }

        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setString(1, cleanId + "@%");
            ps.setString(2, cleanId);
            ps.setString(3, hashPassword(plainPassword));
            if (role != null && !role.trim().isEmpty()) {
                ps.setString(4, role.trim());
            }

            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    User u = new User();
                    u.setUserId(rs.getString("user_id"));
                    u.setFullName(rs.getString("full_name"));
                    u.setEmail(rs.getString("email"));
                    u.setFaculty(rs.getString("faculty"));
                    u.setRole(rs.getString("role"));
                    return u;
                }
            }
        } catch (SQLException | ClassNotFoundException e) {
            e.printStackTrace();
        }
        return null;
    }

    /**
     * Updates a user's password hash in Apache Derby using their Student/Admin ID
     * (email prefix before '@') or full email address.
     */
    public boolean resetPassword(String loginId, String newPlainPassword) {
        String cleanId = loginId.trim();
        String sql = "UPDATE users SET password_hash = ? "
                   + "WHERE LOWER(email) LIKE LOWER(?) OR LOWER(email) = LOWER(?)";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setString(1, hashPassword(newPlainPassword));
            ps.setString(2, cleanId + "@%");
            ps.setString(3, cleanId);
            return ps.executeUpdate() > 0;
        } catch (SQLException | ClassNotFoundException e) {
            e.printStackTrace();
            return false;
        }
    }
}