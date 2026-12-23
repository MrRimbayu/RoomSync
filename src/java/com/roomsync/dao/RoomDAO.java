package com.roomsync.dao;

import com.roomsync.model.Room;
import com.roomsync.model.RoomStatusHistory;
import com.roomsync.util.DBConnection;
import java.sql.*;
import java.util.ArrayList;
import java.util.List;

public class RoomDAO {

    public List<Room> getAllRooms() {
        List<Room> list = new ArrayList<>();
        String sql = "SELECT * FROM room ORDER BY room_id ASC";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {
            while (rs.next()) {
                Room r = new Room();
                r.setRoomId(rs.getInt("room_id"));
                r.setRoomName(rs.getString("room_name"));
                r.setCapacity(rs.getInt("capacity"));
                r.setFacilities(rs.getString("facilities"));
                r.setRoomStatus(rs.getString("room_status"));
                list.add(r);
            }
        } catch (SQLException | ClassNotFoundException e) {
            e.printStackTrace();
        }
        return list;
    }

    public Room getRoomById(int roomId) {
        String sql = "SELECT * FROM room WHERE room_id = ?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, roomId);
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    Room r = new Room();
                    r.setRoomId(rs.getInt("room_id"));
                    r.setRoomName(rs.getString("room_name"));
                    r.setCapacity(rs.getInt("capacity"));
                    r.setFacilities(rs.getString("facilities"));
                    r.setRoomStatus(rs.getString("room_status"));
                    return r;
                }
            }
        } catch (SQLException | ClassNotFoundException e) {
            e.printStackTrace();
        }
        return null;
    }

    // Overload untuk keserasian dengan AdminRoomServlet (guna ID admin lalai jika perlu)
    public boolean addRoom(Room r) {
        return addRoom(r, "ADMIN");
    }

    // Tambah bilik baharu + terus rekod ke dalam roomstatushistory
    public boolean addRoom(Room r, String changedBy) {
        String sql = "INSERT INTO room (room_name, capacity, facilities, room_status) VALUES (?, ?, ?, ?)";
        String logSql = "INSERT INTO roomstatushistory (old_status, new_status, reason, room_id, changed_by) VALUES (?, ?, ?, ?, ?)";
        String initialStatus = (r.getRoomStatus() != null && !r.getRoomStatus().isEmpty())
                ? r.getRoomStatus() : "AVAILABLE";

        try (Connection conn = DBConnection.getConnection()) {
            conn.setAutoCommit(false);

            try (PreparedStatement ps = conn.prepareStatement(sql, Statement.RETURN_GENERATED_KEYS)) {
                ps.setString(1, r.getRoomName());
                ps.setInt(2, r.getCapacity());
                ps.setString(3, r.getFacilities());
                ps.setString(4, initialStatus);

                int affected = ps.executeUpdate();
                if (affected == 0) {
                    conn.rollback();
                    return false;
                }

                int newRoomId = -1;
                try (ResultSet keys = ps.getGeneratedKeys()) {
                    if (keys.next()) {
                        newRoomId = keys.getInt(1);
                    }
                }

                if (newRoomId > 0) {
                    try (PreparedStatement psLog = conn.prepareStatement(logSql)) {
                        psLog.setString(1, "NONE");
                        psLog.setString(2, initialStatus);
                        psLog.setString(3, "New Room Added — " + r.getRoomName() + " (" + r.getCapacity() + " Pax)");
                        psLog.setInt(4, newRoomId);
                        psLog.setString(5, changedBy);
                        psLog.executeUpdate();
                    }
                }

                conn.commit();
                return true;
            } catch (SQLException e) {
                conn.rollback();
                throw e;
            }
        } catch (SQLException | ClassNotFoundException e) {
            e.printStackTrace();
            return false;
        }
    }

    // Overload untuk keserasian dengan AdminRoomServlet (guna ID admin lalai jika perlu)
    public boolean updateRoom(Room r) {
        return updateRoom(r, "ADMIN");
    }

    // Kemas kini maklumat/status bilik dari Manage Rooms + terus rekod ke roomstatushistory
    public boolean updateRoom(Room r, String changedBy) {
        String selectOldSql = "SELECT room_name, capacity, facilities, room_status FROM room WHERE room_id = ?";
        String updateSql = "UPDATE room SET room_name = ?, capacity = ?, facilities = ?, room_status = ? WHERE room_id = ?";
        String logSql = "INSERT INTO roomstatushistory (old_status, new_status, reason, room_id, changed_by) VALUES (?, ?, ?, ?, ?)";

        try (Connection conn = DBConnection.getConnection()) {
            conn.setAutoCommit(false);

            String oldStatus = "AVAILABLE";
            int oldCap = 0;

            try (PreparedStatement psOld = conn.prepareStatement(selectOldSql)) {
                psOld.setInt(1, r.getRoomId());
                try (ResultSet rs = psOld.executeQuery()) {
                    if (rs.next()) {
                        oldStatus = rs.getString("room_status");
                        oldCap = rs.getInt("capacity");
                    }
                }
            }

            try (PreparedStatement psUpdate = conn.prepareStatement(updateSql);
                 PreparedStatement psLog = conn.prepareStatement(logSql)) {

                psUpdate.setString(1, r.getRoomName());
                psUpdate.setInt(2, r.getCapacity());
                psUpdate.setString(3, r.getFacilities());
                psUpdate.setString(4, r.getRoomStatus());
                psUpdate.setInt(5, r.getRoomId());
                int rowsAffected = psUpdate.executeUpdate();

                if (rowsAffected > 0) {
                    String reason;
                    if (!oldStatus.equalsIgnoreCase(r.getRoomStatus())) {
                        reason = "Room Edited (Status: " + oldStatus + " → " + r.getRoomStatus() + ") — "
                               + r.getRoomName() + " (" + r.getCapacity() + " Pax)";
                    } else {
                        reason = "Room Details Updated — " + r.getRoomName()
                               + " (Cap: " + oldCap + " → " + r.getCapacity() + " Pax)";
                    }

                    psLog.setString(1, oldStatus);
                    psLog.setString(2, r.getRoomStatus());
                    psLog.setString(3, reason);
                    psLog.setInt(4, r.getRoomId());
                    psLog.setString(5, changedBy);
                    psLog.executeUpdate();
                }

                conn.commit();
                return rowsAffected > 0;
            } catch (SQLException e) {
                conn.rollback();
                throw e;
            }
        } catch (SQLException | ClassNotFoundException e) {
            e.printStackTrace();
            return false;
        }
    }

    public boolean deleteRoom(int roomId) {
        String sql = "DELETE FROM room WHERE room_id = ?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, roomId);
            return ps.executeUpdate() > 0;
        } catch (SQLException | ClassNotFoundException e) {
            e.printStackTrace();
            return false;
        }
    }

    public boolean updateRoomStatus(int roomId, String newStatus) {
        String sql = "UPDATE room SET room_status = ? WHERE room_id = ?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setString(1, newStatus);
            ps.setInt(2, roomId);
            return ps.executeUpdate() > 0;
        } catch (SQLException | ClassNotFoundException e) {
            e.printStackTrace();
            return false;
        }
    }

    // Kemas kini status bilik dari halaman Status Log & rekod sejarah ke dalam jadual roomstatushistory
    public boolean updateRoomStatus(int roomId, String newStatus, String reason, String changedBy) {
        String selectOldSql = "SELECT room_status FROM room WHERE room_id = ?";
        String updateSql = "UPDATE room SET room_status = ? WHERE room_id = ?";
        String logSql = "INSERT INTO roomstatushistory (old_status, new_status, reason, room_id, changed_by) VALUES (?, ?, ?, ?, ?)";

        try (Connection conn = DBConnection.getConnection()) {
            conn.setAutoCommit(false);

            String oldStatus = "AVAILABLE";
            try (PreparedStatement psOld = conn.prepareStatement(selectOldSql)) {
                psOld.setInt(1, roomId);
                try (ResultSet rs = psOld.executeQuery()) {
                    if (rs.next()) {
                        oldStatus = rs.getString("room_status");
                    }
                }
            }

            try (PreparedStatement psUpdate = conn.prepareStatement(updateSql);
                 PreparedStatement psLog = conn.prepareStatement(logSql)) {

                psUpdate.setString(1, newStatus);
                psUpdate.setInt(2, roomId);
                int rowsAffected = psUpdate.executeUpdate();

                psLog.setString(1, oldStatus);
                psLog.setString(2, newStatus);
                psLog.setString(3, reason);
                psLog.setInt(4, roomId);
                psLog.setString(5, changedBy);
                psLog.executeUpdate();

                conn.commit();
                return rowsAffected > 0;
            } catch (SQLException e) {
                conn.rollback();
                throw e;
            }
        } catch (SQLException | ClassNotFoundException e) {
            e.printStackTrace();
            return false;
        }
    }

    // Dapatkan sejarah perubahan terkini daripada jadual roomstatushistory
    public List<RoomStatusHistory> getRecentStatusHistory() {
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
                log.setOldStatus(rs.getString("old_status"));
                log.setNewStatus(rs.getString("new_status"));
                log.setReason(rs.getString("reason"));
                log.setChangedAt(rs.getTimestamp("changed_at"));
                log.setRoomId(rs.getInt("room_id"));
                log.setChangedBy(rs.getString("changed_by"));
                log.setRoomName(rs.getString("room_name"));
                log.setChangedByName(rs.getString("changed_by_name"));
                list.add(log);
            }
        } catch (SQLException | ClassNotFoundException e) {
            e.printStackTrace();
        }
        return list;
    }
}