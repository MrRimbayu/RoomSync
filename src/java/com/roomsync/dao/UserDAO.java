/*
 * Click nbfs://nbhost/SystemFileSystem/Templates/Licenses/license-default.txt to change this license
 * Click nbfs://nbhost/SystemFileSystem/Templates/Classes/Class.java to edit this template
 */
package com.roomsync.dao;

import com.roomsync.model.User;
import com.roomsync.util.DBConnection;
import java.security.MessageDigest;
import java.sql.*;

public class UserDAO {

    public static String hashPassword(String password) {
        try {
            MessageDigest md = MessageDigest.getInstance("SHA-256");
            byte[] hash = md.digest(password.getBytes("UTF-8"));
            StringBuilder sb = new StringBuilder();
            for (byte b : hash) {
                String hex = Integer.toHexString(0xff & b);
                if (hex.length() == 1) sb.append('0');
                sb.append(hex);
            }
            return sb.toString();
        } catch (Exception e) {
            throw new RuntimeException(e);
        }
    }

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

    // Kept for backward compatibility if other files call the 2-parameter method
    public User loginUser(String loginId, String plainPassword) {
        return loginUser(loginId, plainPassword, null);
    }

    // Direct login using user_id, password, and role
    public User loginUser(String loginId, String plainPassword, String role) {
        String cleanId = loginId.trim();
        String sql = "SELECT * FROM users WHERE LOWER(user_id) = LOWER(?) AND password_hash = ?";
        if (role != null && !role.trim().isEmpty()) {
            sql += " AND UPPER(role) = UPPER(?)";
        }

        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setString(1, cleanId);
            ps.setString(2, hashPassword(plainPassword));
            if (role != null && !role.trim().isEmpty()) {
                ps.setString(3, role.trim());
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
}