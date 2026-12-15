package com.roomsync.dao;

import com.roomsync.model.Booking;
import com.roomsync.util.DBConnection;
import java.sql.*;
import java.util.ArrayList;
import java.util.List;

public class BookingDAO {

    public boolean insertBooking(Booking b) {
        String sql = "INSERT INTO booking (booking_date, pax, purpose, start_time, end_time, booking_status, user_id, room_id) " +
                     "VALUES (?, ?, ?, ?, ?, 'CONFIRMED', ?, ?)";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setDate(1, b.getBookingDate());
            ps.setInt(2, b.getPax());
            ps.setString(3, b.getPurpose());
            ps.setTime(4, b.getStartTime());
            ps.setTime(5, b.getEndTime());
            ps.setInt(6, b.getUserId());
            ps.setInt(7, b.getRoomId());
            return ps.executeUpdate() > 0;
        } catch (SQLException | ClassNotFoundException e) {
            e.printStackTrace();
            return false;
        }
    }

    public List<Booking> getBookingsByUserId(int userId) {
        List<Booking> list = new ArrayList<>();
        String sql = "SELECT b.*, r.room_name FROM booking b JOIN room r ON b.room_id = r.room_id " +
                     "WHERE b.user_id = ? ORDER BY b.booking_date DESC, b.start_time DESC";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, userId);
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    Booking b = mapBooking(rs);
                    b.setRoomName(rs.getString("room_name"));
                    list.add(b);
                }
            }
        } catch (SQLException | ClassNotFoundException e) {
            e.printStackTrace();
        }
        return list;
    }

    public List<Booking> getConfirmedBookingsByRoomId(int roomId) {
        List<Booking> list = new ArrayList<>();
        String sql = "SELECT b.*, r.room_name FROM booking b JOIN room r ON b.room_id = r.room_id " +
                     "WHERE b.room_id = ? AND b.booking_status = 'CONFIRMED' " +
                     "ORDER BY b.booking_date ASC, b.start_time ASC";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, roomId);
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    Booking b = mapBooking(rs);
                    b.setRoomName(rs.getString("room_name"));
                    list.add(b);
                }
            }
        } catch (SQLException | ClassNotFoundException e) {
            e.printStackTrace();
        }
        return list;
    }

    public boolean hasTimeConflict(int roomId, Date bookingDate, Time startTime, Time endTime) {
        String sql = "SELECT 1 FROM booking WHERE room_id = ? AND booking_date = ? " +
                     "AND booking_status = 'CONFIRMED' AND (start_time < ? AND end_time > ?)";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, roomId);
            ps.setDate(2, bookingDate);
            ps.setTime(3, endTime);
            ps.setTime(4, startTime);
            try (ResultSet rs = ps.executeQuery()) {
                return rs.next();
            }
        } catch (SQLException | ClassNotFoundException e) {
            e.printStackTrace();
            return false;
        }
    }

    public List<Booking> getAllBookings() {
        List<Booking> list = new ArrayList<>();
        String sql = "SELECT b.*, r.room_name, u.full_name FROM booking b " +
                     "JOIN room r ON b.room_id = r.room_id " +
                     "JOIN users u ON b.user_id = u.user_id " +
                     "ORDER BY b.booking_date DESC, b.start_time ASC";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {
            while (rs.next()) {
                Booking b = mapBooking(rs);
                b.setRoomName(rs.getString("room_name"));
                b.setUserName(rs.getString("full_name")); // Pastikan getUserName() / setUserName() wujud dalam Booking.java
                list.add(b);
            }
        } catch (SQLException | ClassNotFoundException e) {
            e.printStackTrace();
        }
        return list;
    }

    public boolean cancelBooking(int bookingId) {
        String sql = "UPDATE booking SET booking_status = 'CANCELLED' WHERE booking_id = ?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, bookingId);
            return ps.executeUpdate() > 0;
        } catch (SQLException | ClassNotFoundException e) {
            e.printStackTrace();
            return false;
        }
    }

    private Booking mapBooking(ResultSet rs) throws SQLException {
        Booking b = new Booking();
        b.setBookingId(rs.getInt("booking_id"));
        b.setBookingDate(rs.getDate("booking_date"));
        b.setPax(rs.getInt("pax"));
        b.setPurpose(rs.getString("purpose"));
        b.setStartTime(rs.getTime("start_time"));
        b.setEndTime(rs.getTime("end_time"));
        b.setBookingStatus(rs.getString("booking_status"));
        b.setUserId(rs.getInt("user_id"));
        b.setRoomId(rs.getInt("room_id"));
        return b;
    }
}