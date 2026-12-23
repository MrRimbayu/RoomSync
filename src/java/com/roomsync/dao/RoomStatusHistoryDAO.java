package com.roomsync.dao;

import com.roomsync.model.RoomStatusHistory;
import com.roomsync.util.DBConnection;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.util.ArrayList;
import java.util.List;

public class RoomStatusHistoryDAO {

    /**
     * Inserts a new room status change log into the database.
     */
    public boolean insertLog(RoomStatusHistory log) {
        String sql = "INSERT INTO roomstatushistory (room_id, new_status, reason, changed_by) "
                   + "VALUES (?, ?, ?, ?)";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, log.getRoomId());
            ps.setString(2, log.getNewStatus());
            ps.setString(3, log.getReason());
            ps.setString(4, log.getChangedBy());
            return ps.executeUpdate() > 0;
        } catch (SQLException | ClassNotFoundException e) {
            e.printStackTrace();
            return false;
        }
    }

    /**
     * Retrieves the most recent room status update logs along with room name
     * and the name of the librarian who made the change.
     */
    public List<RoomStatusHistory> getRecentLogs() {
        List<RoomStatusHistory> list = new ArrayList<>();
        String sql = "SELECT h.*, r.room_name, u.full_name AS changed_by_name "
                   + "FROM roomstatushistory h "
                   + "JOIN room r ON h.room_id = r.room_id "
                   + "LEFT JOIN users u ON h.changed_by = u.user_id "
                   + "ORDER BY h.changed_at DESC";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {
            while (rs.next()) {
                RoomStatusHistory log = new RoomStatusHistory();
                log.setHistoryId(rs.getInt("history_id"));
                log.setRoomId(rs.getInt("room_id"));
                log.setRoomName(rs.getString("room_name"));
                log.setNewStatus(rs.getString("new_status"));
                log.setReason(rs.getString("reason"));
                log.setChangedBy(rs.getString("changed_by"));
                log.setChangedByName(rs.getString("changed_by_name"));
                log.setChangedAt(rs.getTimestamp("changed_at"));
                list.add(log);
            }
        } catch (SQLException | ClassNotFoundException e) {
            e.printStackTrace();
        }
        return list;
    }
}