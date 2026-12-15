/*
 * Click nbfs://nbhost/SystemFileSystem/Templates/Licenses/license-default.txt to change this license
 * Click nbfs://nbhost/SystemFileSystem/Templates/Classes/Class.java to edit this template
 */
package com.roomsync.dao;

import com.roomsync.model.RoomStatusHistory;
import com.roomsync.util.DBConnection;
import java.sql.*;
import java.util.ArrayList;
import java.util.List;

public class RoomStatusHistoryDAO {

    public boolean insertHistory(RoomStatusHistory h) {
        String sql = "INSERT INTO roomstatushistory (old_status, new_status, reason, room_id, changed_by) VALUES (?, ?, ?, ?, ?)";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setString(1, h.getOldStatus());
            ps.setString(2, h.getNewStatus());
            ps.setString(3, h.getReason());
            ps.setInt(4, h.getRoomId());
            ps.setInt(5, h.getChangedBy());
            return ps.executeUpdate() > 0;
        } catch (SQLException | ClassNotFoundException e) {
            e.printStackTrace();
            return false;
        }
    }

    public List<RoomStatusHistory> getAllHistory() {
        List<RoomStatusHistory> list = new ArrayList<>();
        String sql = "SELECT h.*, r.room_name, u.full_name FROM roomstatushistory h " +
                     "JOIN room r ON h.room_id = r.room_id " +
                     "JOIN users u ON h.changed_by = u.user_id " +
                     "ORDER BY h.changed_at DESC";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {
            while (rs.next()) {
                RoomStatusHistory h = new RoomStatusHistory();
                h.setHistoryId(rs.getInt("history_id"));
                h.setOldStatus(rs.getString("old_status"));
                h.setNewStatus(rs.getString("new_status"));
                h.setReason(rs.getString("reason"));
                h.setChangedAt(rs.getTimestamp("changed_at"));
                h.setRoomId(rs.getInt("room_id"));
                h.setChangedBy(rs.getInt("changed_by"));
                h.setRoomName(rs.getString("room_name"));
                h.setChangedByName(rs.getString("full_name"));
                list.add(h);
            }
        } catch (SQLException | ClassNotFoundException e) {
            e.printStackTrace();
        }
        return list;
    }
}