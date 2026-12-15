/*
 * Click nbfs://nbhost/SystemFileSystem/Templates/Licenses/license-default.txt to change this license
 * Click nbfs://nbhost/SystemFileSystem/Templates/Classes/Class.java to edit this template
 */
package com.roomsync.controller;

import com.roomsync.dao.BookingDAO;
import com.roomsync.dao.RoomDAO;
import com.roomsync.model.Booking;
import com.roomsync.model.Room;
import com.roomsync.model.User;
import java.io.IOException;
import java.sql.Date;
import java.sql.Time;
import java.util.List;
import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.*;

@WebServlet(name = "BookingServlet", urlPatterns = {"/BookingServlet"})
public class BookingServlet extends HttpServlet {
    private BookingDAO bookingDAO = new BookingDAO();
    private RoomDAO roomDAO = new RoomDAO();

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        // Verify active user session before processing any request
        HttpSession session = request.getSession(false);
        User currentUser = (session != null) ? (User) session.getAttribute("currentUser") : null;
        if (currentUser == null) {
            response.sendRedirect(request.getContextPath() + "/login.jsp");
            return;
        }

        String action = request.getParameter("action");
        if (action == null) {
            action = "myBookings";
        }

        switch (action) {
            case "form": {
                // Load available rooms and calculate remaining weekly quota for the booking form
                List<Booking> bookings = bookingDAO.getBookingsByUserId(currentUser.getUserId());
                double remaining = calculateRemainingHours(bookings);
                request.setAttribute("roomList", roomDAO.getAllRooms());
                request.setAttribute("selectedRoomId", request.getParameter("room_id"));
                request.setAttribute("remainingHours", String.format("%.1f", remaining));
                request.getRequestDispatcher("/student/booking_form.jsp").forward(request, response);
                break;
            }
            case "cancel": {
                // Cancel an existing reservation by booking ID
                String idParam = request.getParameter("bookingId");
                if (idParam == null) {
                    idParam = request.getParameter("booking_id");
                }
                if (idParam != null) {
                    bookingDAO.cancelBooking(Integer.parseInt(idParam));
                }
                response.sendRedirect(request.getContextPath() + "/BookingServlet?action=myBookings&status=cancelled");
                break;
            }
            case "schedule": {
                // Load all bookings and rooms for the librarian daily schedule view
                request.setAttribute("bookingList", bookingDAO.getAllBookings());
                request.setAttribute("roomList", roomDAO.getAllRooms());
                request.getRequestDispatcher("/librarian/daily_schedule.jsp").forward(request, response);
                break;
            }
            case "analytics": {
                // Load all bookings and rooms for the librarian booking analytics view
                request.setAttribute("bookingList", bookingDAO.getAllBookings());
                request.setAttribute("roomList", roomDAO.getAllRooms());
                request.getRequestDispatcher("/librarian/booking_analytics.jsp").forward(request, response);
                break;
            }
            case "myBookings":
            default: {
                // Load the logged-in student's reservation history and remaining weekly quota
                List<Booking> bookings = bookingDAO.getBookingsByUserId(currentUser.getUserId());
                double remaining = calculateRemainingHours(bookings);
                request.setAttribute("bookingList", bookings);
                request.setAttribute("remainingHours", String.format("%.1f", remaining));
                request.getRequestDispatcher("/student/my_bookings.jsp").forward(request, response);
                break;
            }
            case "dashboard": {
                // Load all bookings and rooms for the librarian dashboard view
                request.setAttribute("bookingList", bookingDAO.getAllBookings());
                request.setAttribute("roomList", roomDAO.getAllRooms());
                request.getRequestDispatcher("/librarian/librarian_dashboard.jsp").forward(request, response);
                break;
            }
        }
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        // Verify active user session before processing form submission
        HttpSession session = request.getSession(false);
        User currentUser = (session != null) ? (User) session.getAttribute("currentUser") : null;
        if (currentUser == null) {
            response.sendRedirect(request.getContextPath() + "/login.jsp");
            return;
        }

        String action = request.getParameter("action");

        // Handle POST cancellation request if submitted via form
        if ("cancel".equals(action)) {
            String idParam = request.getParameter("bookingId");
            if (idParam == null) {
                idParam = request.getParameter("booking_id");
            }
            if (idParam != null) {
                bookingDAO.cancelBooking(Integer.parseInt(idParam));
            }
            response.sendRedirect(request.getContextPath() + "/BookingServlet?action=myBookings&status=cancelled");
            return;
        }

        // Default POST action: Validate and create a new room reservation
        try {
            String roomIdParam = request.getParameter("roomId");
            if (roomIdParam == null) {
                roomIdParam = request.getParameter("room_id");
            }
            int roomId = Integer.parseInt(roomIdParam);

            String dateParam = request.getParameter("bookingDate");
            if (dateParam == null) {
                dateParam = request.getParameter("booking_date");
            }
            Date bookingDate = Date.valueOf(dateParam);

            int pax = Integer.parseInt(request.getParameter("pax"));
            String purpose = request.getParameter("purpose");

            String startStr = request.getParameter("startTime");
            if (startStr == null) {
                startStr = request.getParameter("start_time");
            }
            if (startStr.length() == 5) {
                startStr += ":00";
            }
            Time startTime = Time.valueOf(startStr);

            // Calculate endTime using duration (in hours) or direct endTime parameter
            Time endTime;
            String durationParam = request.getParameter("duration");
            if (durationParam != null && !durationParam.isEmpty()) {
                int durationHours = Integer.parseInt(durationParam);
                endTime = new Time(startTime.getTime() + (durationHours * 3600L * 1000L));
            } else {
                String endStr = request.getParameter("endTime");
                if (endStr == null) {
                    endStr = request.getParameter("end_time");
                }
                if (endStr.length() == 5) {
                    endStr += ":00";
                }
                endTime = Time.valueOf(endStr);
            }

            // Validate room existence and operational status
            Room selectedRoom = roomDAO.getRoomById(roomId);
            if (selectedRoom == null || "MAINTENANCE".equalsIgnoreCase(selectedRoom.getRoomStatus())) {
                forwardWithError(request, response, roomId, "Selected room is currently unavailable.");
                return;
            }

            // Validate attendee count against maximum room capacity
            if (pax > selectedRoom.getCapacity()) {
                forwardWithError(request, response, roomId,
                        "Attendees (" + pax + ") exceed room capacity (" + selectedRoom.getCapacity() + ").");
                return;
            }

            // Validate requested hours against the student's 6.0-hour weekly quota
            double requestedHours = (endTime.getTime() - startTime.getTime()) / (1000.0 * 60 * 60);
            double remaining = calculateRemainingHours(bookingDAO.getBookingsByUserId(currentUser.getUserId()));
            if (requestedHours <= 0 || requestedHours > remaining) {
                forwardWithError(request, response, roomId,
                        "Invalid duration or exceeds remaining weekly quota (" + String.format("%.1f", remaining) + " hrs left).");
                return;
            }

            // Check for overlapping confirmed reservations on the same room and date
            if (bookingDAO.hasTimeConflict(roomId, bookingDate, startTime, endTime)) {
                forwardWithError(request, response, roomId,
                        "Selected time slot conflicts with an existing confirmed reservation for this room.");
                return;
            }

            // Populate Booking model and persist to JavaDB
            Booking b = new Booking();
            b.setRoomId(roomId);
            b.setBookingDate(bookingDate);
            b.setPax(pax);
            b.setPurpose(purpose != null ? purpose.trim() : "");
            b.setStartTime(startTime);
            b.setEndTime(endTime);
            b.setBookingStatus("CONFIRMED");
            b.setUserId(currentUser.getUserId());

            if (bookingDAO.insertBooking(b)) {
                request.setAttribute("booking", b);
                request.setAttribute("room", selectedRoom);
                request.getRequestDispatcher("/student/booking_confirmation.jsp").forward(request, response);
            } else {
                forwardWithError(request, response, roomId, "Failed to save reservation into JavaDB.");
            }
        } catch (Exception e) {
            e.printStackTrace();
            forwardWithError(request, response, 0, "Invalid input format: " + e.getMessage());
        }
    }

    // Calculate remaining weekly booking quota (maximum 6.0 hours per student)
    private double calculateRemainingHours(List<Booking> bookings) {
        double usedHours = 0.0;
        for (Booking b : bookings) {
            if ("CONFIRMED".equalsIgnoreCase(b.getBookingStatus())) {
                usedHours += (b.getEndTime().getTime() - b.getStartTime().getTime()) / (1000.0 * 60 * 60);
            }
        }
        return Math.max(0.0, 6.0 - usedHours);
    }

    // Forward back to the booking form with an error message and preserved room list
    private void forwardWithError(HttpServletRequest request, HttpServletResponse response, int roomId, String msg)
            throws ServletException, IOException {
        request.setAttribute("roomList", roomDAO.getAllRooms());
        if (roomId > 0) {
            request.setAttribute("selectedRoomId", roomId);
        }
        request.setAttribute("errorMessage", msg);
        request.getRequestDispatcher("/student/booking_form.jsp").forward(request, response);
    }
}