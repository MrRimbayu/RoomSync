package com.roomsync.dao;

import com.roomsync.model.Booking;
import com.roomsync.util.DBConnection;
import java.sql.Connection;
import java.sql.Date;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.sql.Time;
import java.time.DayOfWeek;
import java.time.LocalDate;
import java.time.temporal.TemporalAdjusters;
import java.util.ArrayList;
import java.util.List;

public class BookingDAO {

    /**
     * Inserts a new confirmed booking record into the database.
     */
    public boolean insertBooking(Booking b) {
        String sql = "INSERT INTO booking (booking_date, pax, purpose, start_time, end_time, booking_status, user_id, room_id) "
                   + "VALUES (?, ?, ?, ?, ?, 'CONFIRMED', ?, ?)";

        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {

            ps.setDate(1, b.getBookingDate());
            ps.setInt(2, b.getPax());
            ps.setString(3, b.getPurpose());
            ps.setTime(4, b.getStartTime());
            ps.setTime(5, b.getEndTime());
            ps.setString(6, b.getUserId());
            ps.setInt(7, b.getRoomId());

            return ps.executeUpdate() > 0;

        } catch (SQLException | ClassNotFoundException e) {
            e.printStackTrace();
            return false;
        }
    }

    /**
     * Retrieves all bookings made by a specific user.
     */
    public List<Booking> getBookingsByUserId(String userId) {
        List<Booking> list = new ArrayList<>();
        String sql = "SELECT b.*, r.room_name FROM booking b JOIN room r ON b.room_id = r.room_id "
                   + "WHERE b.user_id = ? ORDER BY b.booking_date DESC, b.start_time DESC";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setString(1, userId);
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

    /**
     * Retrieves all confirmed bookings for a specific room.
     */
    public List<Booking> getConfirmedBookingsByRoomId(int roomId) {
        List<Booking> list = new ArrayList<>();
        String sql = "SELECT b.*, r.room_name FROM booking b JOIN room r ON b.room_id = r.room_id "
                   + "WHERE b.room_id = ? AND b.booking_status = 'CONFIRMED' "
                   + "ORDER BY b.booking_date ASC, b.start_time ASC";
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

    /**
     * Checks if a requested time slot overlaps with an existing confirmed booking.
     */
    public boolean hasTimeConflict(int roomId, Date bookingDate, Time startTime, Time endTime) {
        String sql = "SELECT 1 FROM booking WHERE room_id = ? AND booking_date = ? "
                   + "AND booking_status = 'CONFIRMED' AND (start_time < ? AND end_time > ?)";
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

    /**
     * Fetch confirmed booking time ranges for a specific room and date.
     */
    public List<String[]> getBookedSlots(int roomId, Date bookingDate) {
        List<String[]> slots = new ArrayList<>();
        String sql = "SELECT start_time, end_time FROM booking "
                   + "WHERE room_id = ? AND booking_date = ? AND booking_status = 'CONFIRMED' "
                   + "ORDER BY start_time ASC";

        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, roomId);
            ps.setDate(2, bookingDate);
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    // Format HH:mm
                    String start = rs.getTime("start_time").toString().substring(0, 5);
                    String end = rs.getTime("end_time").toString().substring(0, 5);
                    slots.add(new String[]{start, end});
                }
            }
        } catch (SQLException | ClassNotFoundException e) {
            e.printStackTrace();
        }
        return slots;
    }

    /**
     * Retrieves all bookings along with room name and user full name.
     */
    public List<Booking> getAllBookings() {
        List<Booking> list = new ArrayList<>();
        String sql = "SELECT b.*, r.room_name, u.full_name FROM booking b "
                   + "JOIN room r ON b.room_id = r.room_id "
                   + "JOIN users u ON b.user_id = u.user_id "
                   + "ORDER BY b.booking_date DESC, b.start_time ASC";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {
            while (rs.next()) {
                Booking b = mapBooking(rs);
                b.setRoomName(rs.getString("room_name"));
                b.setUserName(rs.getString("full_name"));
                list.add(b);
            }
        } catch (SQLException | ClassNotFoundException e) {
            e.printStackTrace();
        }
        return list;
    }

    /**
     * Cancels a booking by updating its status to CANCELLED.
     */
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

    /**
     * Calculates total confirmed booking hours used by a specific user
     * in the current week (Monday to Sunday).
     */
    public double getWeeklyUsedHours(String userId) {
        double usedHours = 0.0;

        LocalDate today = LocalDate.now();
        LocalDate weekStart = today.with(TemporalAdjusters.previousOrSame(DayOfWeek.MONDAY));
        LocalDate weekEnd = today.with(TemporalAdjusters.nextOrSame(DayOfWeek.SUNDAY));

        String sql = "SELECT start_time, end_time FROM booking "
                   + "WHERE user_id = ? "
                   + "AND booking_status = 'CONFIRMED' "
                   + "AND booking_date >= ? "
                   + "AND booking_date <= ?";

        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setString(1, userId);
            ps.setDate(2, Date.valueOf(weekStart));
            ps.setDate(3, Date.valueOf(weekEnd));

            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    Time start = rs.getTime("start_time");
                    Time end = rs.getTime("end_time");
                    if (start != null && end != null) {
                        long diffMillis = end.getTime() - start.getTime();
                        if (diffMillis > 0) {
                            usedHours += diffMillis / (1000.0 * 60.0 * 60.0);
                        }
                    }
                }
            }
        } catch (SQLException | ClassNotFoundException e) {
            e.printStackTrace();
        }
        return usedHours;
    }

    /**
     * Returns the remaining weekly booking quota (in hours) for a specific user.
     */
    public double getRemainingWeeklyQuota(String userId, double weeklyLimit) {
        double usedHours = getWeeklyUsedHours(userId);
        return Math.max(0.0, weeklyLimit - usedHours);
    }

    /**
     * Checks whether the user has enough weekly quota remaining for the requested duration.
     */
    public boolean hasSufficientQuota(String userId, double requestedHours, double weeklyLimit) {
        double usedHours = getWeeklyUsedHours(userId);
        return (usedHours + requestedHours) <= weeklyLimit;
    }

    /**
     * Automatically updates expired confirmed bookings to COMPLETED.
     */
    public void updateExpiredBookings() {
        String sql = "UPDATE booking "
                   + "SET booking_status = 'COMPLETED' "
                   + "WHERE booking_status = 'CONFIRMED' "
                   + "AND (booking_date < CURRENT_DATE "
                   + "OR (booking_date = CURRENT_DATE "
                   + "AND end_time <= CURRENT_TIME))";

        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {

            ps.executeUpdate();

        } catch (SQLException | ClassNotFoundException e) {
            e.printStackTrace();
        }
    }

    /**
     * Retrieves the total number of bookings for the past 7 days.
     */
    public List<Integer> getDailyBookingCounts() {
        List<Integer> dailyCounts = new ArrayList<>();

        LocalDate today = LocalDate.now();
        LocalDate startDate = today.minusDays(6);

        String sql = "SELECT COUNT(*) AS total "
                   + "FROM booking "
                   + "WHERE booking_date = ?";

        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {

            for (int i = 0; i < 7; i++) {
                LocalDate currentDate = startDate.plusDays(i);
                ps.setDate(1, Date.valueOf(currentDate));

                try (ResultSet rs = ps.executeQuery()) {
                    if (rs.next()) {
                        dailyCounts.add(rs.getInt("total"));
                    } else {
                        dailyCounts.add(0);
                    }
                }
            }

        } catch (SQLException | ClassNotFoundException e) {
            e.printStackTrace();
        }

        return dailyCounts;
    }

    /**
     * Retrieves the total number of bookings for today.
     */
    public int getTotalBookingsToday() {
        int total = 0;

        String sql = "SELECT COUNT(*) AS total "
                   + "FROM booking "
                   + "WHERE booking_date = CURRENT_DATE";

        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {

            if (rs.next()) {
                total = rs.getInt("total");
            }

        } catch (SQLException | ClassNotFoundException e) {
            e.printStackTrace();
        }

        return total;
    }

    /**
     * Maps a ResultSet row to a Booking model object.
     */
    private Booking mapBooking(ResultSet rs) throws SQLException {
        Booking b = new Booking();
        b.setBookingId(rs.getInt("booking_id"));
        b.setBookingDate(rs.getDate("booking_date"));
        b.setPax(rs.getInt("pax"));
        b.setPurpose(rs.getString("purpose"));
        b.setStartTime(rs.getTime("start_time"));
        b.setEndTime(rs.getTime("end_time"));
        b.setBookingStatus(rs.getString("booking_status"));
        b.setUserId(rs.getString("user_id"));
        b.setRoomId(rs.getInt("room_id"));
        return b;
    }
}