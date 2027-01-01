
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
import java.time.LocalDate;
import java.time.format.DateTimeFormatter;
import java.util.ArrayList;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;

@WebServlet("/BookingServlet")
public class BookingServlet extends HttpServlet {

    private static final double WEEKLY_QUOTA_LIMIT = 6.0;

    private final BookingDAO bookingDAO = new BookingDAO();
    private final RoomDAO roomDAO = new RoomDAO();

    @Override
    protected void doGet(HttpServletRequest request,
                         HttpServletResponse response)
            throws ServletException, IOException {

        HttpSession session = request.getSession(false);

        if (session == null || session.getAttribute("currentUser") == null) {
            response.sendRedirect(request.getContextPath() + "/login.jsp");
            return;
        }

        User currentUser = (User) session.getAttribute("currentUser");

        String userId = currentUser.getUserId();
        String action = request.getParameter("action");

        // Automatically update expired bookings in the database.
        bookingDAO.updateExpiredBookings();

        // LIBRARIAN ROUTES
        if ("LIBRARIAN".equalsIgnoreCase(currentUser.getRole())) {

            if ("dashboard".equalsIgnoreCase(action)) {

                showLibrarianDashboard(request, response);

            } else if ("schedule".equalsIgnoreCase(action)) {

                request.setAttribute("roomList", roomDAO.getAllRooms());
                request.setAttribute("bookingList", bookingDAO.getAllBookings());

                request.getRequestDispatcher("/librarian/daily_schedule.jsp")
                       .forward(request, response);

            } else if ("analytics".equalsIgnoreCase(action)) {

                showBookingAnalytics(request, response);

            } else {

                showLibrarianDashboard(request, response);

            }

            return;
        }

        // AJAX: GET CONFIRMED BOOKED SLOTS
        if ("bookedSlots".equalsIgnoreCase(action)) {

            response.setContentType("application/json");
            response.setCharacterEncoding("UTF-8");

            String roomIdParam = request.getParameter("roomId");
            String dateParam = request.getParameter("date");

            StringBuilder json = new StringBuilder("[");

            if (roomIdParam != null && dateParam != null
                    && !roomIdParam.isEmpty() && !dateParam.isEmpty()) {

                try {
                    int roomId = Integer.parseInt(roomIdParam);
                    Date bookingDate = Date.valueOf(dateParam);

                    List<String[]> slots =
                            bookingDAO.getBookedSlots(roomId, bookingDate);

                    for (int i = 0; i < slots.size(); i++) {

                        if (i > 0) {
                            json.append(",");
                        }

                        json.append("{\"start\":\"")
                            .append(slots.get(i)[0])
                            .append("\",\"end\":\"")
                            .append(slots.get(i)[1])
                            .append("\"}");
                    }

                } catch (IllegalArgumentException ignored) {
                    // Return empty JSON array for invalid parameters.
                }
            }

            json.append("]");

            response.getWriter().write(json.toString());
            return;
        }

        // CANCEL BOOKING
        if ("cancel".equalsIgnoreCase(action)) {

            String bookingIdParam = request.getParameter("bookingId");

            if (bookingIdParam != null && !bookingIdParam.trim().isEmpty()) {

                try {
                    int bookingId = Integer.parseInt(bookingIdParam);
                    bookingDAO.cancelBooking(bookingId);

                } catch (NumberFormatException ignored) {
                    // Ignore invalid booking ID.
                }
            }

            response.sendRedirect(
                request.getContextPath()
                + "/BookingServlet?action=my&status=cancelled"
            );

            return;
        }

        // STUDENT WEEKLY QUOTA
        attachQuotaAttributes(request, userId);

        // STUDENT DASHBOARD
        if ("dashboard".equalsIgnoreCase(action)) {

            List<Booking> myBookings =
                    bookingDAO.getBookingsByUserId(userId);

            List<Room> allRooms = roomDAO.getAllRooms();

            int activeCount = 0;
            int availableRoomsCount = 0;

            Booking nextBooking = null;

            for (Booking b : myBookings) {

                if ("CONFIRMED".equalsIgnoreCase(b.getBookingStatus())) {

                    activeCount++;

                    if (nextBooking == null) {
                        nextBooking = b;
                    }
                }
            }

            for (Room r : allRooms) {

                if ("AVAILABLE".equalsIgnoreCase(r.getRoomStatus())) {
                    availableRoomsCount++;
                }
            }

            double usedHours =
                    bookingDAO.getWeeklyUsedHours(userId);

            int quotaPercent = (int) Math.min(
                    100,
                    Math.round((usedHours / WEEKLY_QUOTA_LIMIT) * 100)
            );

            request.setAttribute("bookingList", myBookings);
            request.setAttribute("activeCount", activeCount);
            request.setAttribute("nextBooking", nextBooking);
            request.setAttribute("quotaPercent", quotaPercent);
            request.setAttribute("availableRoomsCount", availableRoomsCount);
            request.setAttribute("totalRoomsCount", allRooms.size());

            request.getRequestDispatcher(
                    "/student/student_dashboard.jsp"
            ).forward(request, response);

            return;
        }

        // MY BOOKINGS
        if ("my".equalsIgnoreCase(action)
                || "myBookings".equalsIgnoreCase(action)
                || "list".equalsIgnoreCase(action)) {

            List<Booking> myBookings =
                    bookingDAO.getBookingsByUserId(userId);

            request.setAttribute("bookingList", myBookings);

            request.getRequestDispatcher(
                    "/student/my_bookings.jsp"
            ).forward(request, response);

            return;
        }

        // DEFAULT: BOOKING FORM
        List<Room> roomList = roomDAO.getAllRooms();

        request.setAttribute("roomList", roomList);

        String roomIdParam = request.getParameter("room_id");

        if (roomIdParam != null && !roomIdParam.trim().isEmpty()) {

            try {
                request.setAttribute(
                    "selectedRoomId",
                    Integer.parseInt(roomIdParam)
                );

            } catch (NumberFormatException ignored) {
                // Ignore invalid room ID.
            }
        }

        request.getRequestDispatcher(
                "/student/booking_form.jsp"
        ).forward(request, response);
    }

    /**
 * Loads librarian dashboard data from the database.
 */
private void showLibrarianDashboard(HttpServletRequest request,
                                    HttpServletResponse response)
        throws ServletException, IOException {

    List<Room> allRooms = roomDAO.getAllRooms();

    List<Booking> allBookings = bookingDAO.getAllBookings();

    int totalBookingsToday =
            bookingDAO.getTotalBookingsToday();

    // Get daily booking counts for the past 7 days.
    List<Integer> dailyBookingCounts =
            bookingDAO.getDailyBookingCounts();

    // Prepare date labels for the chart.
    List<String> bookingDateLabels = new ArrayList<>();

    LocalDate today = LocalDate.now();
    LocalDate startDate = today.minusDays(6);

    DateTimeFormatter formatter =
            DateTimeFormatter.ofPattern("dd MMM");

    for (int i = 0; i < 7; i++) {

        LocalDate currentDate = startDate.plusDays(i);

        bookingDateLabels.add(
                currentDate.format(formatter)
        );
    }

    request.setAttribute("roomList", allRooms);
    request.setAttribute("bookingList", allBookings);

    request.setAttribute(
            "totalBookingsToday",
            totalBookingsToday
    );

    request.setAttribute(
            "dailyBookingCounts",
            dailyBookingCounts
    );

    request.setAttribute(
            "bookingDateLabels",
            bookingDateLabels
    );

    request.getRequestDispatcher(
            "/librarian/librarian_dashboard.jsp"
    ).forward(request, response);
}

    /**
     * Loads booking analytics data from the database.
     */
    private void showBookingAnalytics(HttpServletRequest request,
                                      HttpServletResponse response)
            throws ServletException, IOException {

        request.setAttribute("roomList", roomDAO.getAllRooms());
        request.setAttribute("bookingList", bookingDAO.getAllBookings());

        request.getRequestDispatcher(
                "/librarian/booking_analytics.jsp"
        ).forward(request, response);
    }

    @Override
    protected void doPost(HttpServletRequest request,
                          HttpServletResponse response)
            throws ServletException, IOException {

        HttpSession session = request.getSession(false);

        if (session == null || session.getAttribute("currentUser") == null) {
            response.sendRedirect(request.getContextPath() + "/login.jsp");
            return;
        }

        User currentUser = (User) session.getAttribute("currentUser");

        String userId = currentUser.getUserId();

        try {

            int roomId = Integer.parseInt(
                    request.getParameter("roomId")
            );

            Date bookingDate = Date.valueOf(
                    request.getParameter("bookingDate")
            );

            // Reject past booking dates.
            Date today = new Date(System.currentTimeMillis());

            if (bookingDate.toLocalDate().isBefore(today.toLocalDate())) {

                reloadFormWithError(
                    request,
                    response,
                    userId,
                    roomId,
                    "You cannot book a room for a past date. Please select today or a future date."
                );

                return;
            }

            String startTimeParam =
                    request.getParameter("startTime");

            double requestedHours = Double.parseDouble(
                    request.getParameter("duration")
            );

            int pax = Integer.parseInt(
                    request.getParameter("pax")
            );

            String purpose = request.getParameter("purpose");

            // Normalize HH:mm to HH:mm:ss.
            if (startTimeParam != null && startTimeParam.length() == 5) {
                startTimeParam += ":00";
            }

            Time startTime = Time.valueOf(startTimeParam);

            long durationMillis =
                    (long) (requestedHours * 60 * 60 * 1000);

            Time endTime = new Time(
                    startTime.getTime() + durationMillis
            );

            if (requestedHours <= 0) {

                reloadFormWithError(
                    request,
                    response,
                    userId,
                    roomId,
                    "Booking duration must be greater than zero."
                );

                return;
            }

            // 1. Check weekly quota.
            double remainingQuota =
                    bookingDAO.getRemainingWeeklyQuota(
                            userId,
                            WEEKLY_QUOTA_LIMIT
                    );

            if (!bookingDAO.hasSufficientQuota(
                    userId,
                    requestedHours,
                    WEEKLY_QUOTA_LIMIT)) {

                reloadFormWithError(
                    request,
                    response,
                    userId,
                    roomId,
                    "Weekly quota exceeded. You have "
                    + String.format("%.1f", remainingQuota)
                    + " hour(s) remaining this week. Please wait until next Monday for your quota reset."
                );

                return;
            }

            // 2. Check overlapping confirmed bookings.
            if (bookingDAO.hasTimeConflict(
                    roomId,
                    bookingDate,
                    startTime,
                    endTime)) {

                reloadFormWithError(
                    request,
                    response,
                    userId,
                    roomId,
                    "This room is already booked during the selected time slot. Please choose another time."
                );

                return;
            }

            // 3. Insert booking.
            Booking booking = new Booking();

            booking.setRoomId(roomId);
            booking.setUserId(userId);
            booking.setBookingDate(bookingDate);
            booking.setStartTime(startTime);
            booking.setEndTime(endTime);
            booking.setPax(pax);
            booking.setPurpose(purpose);

            // Get the selected room name.
            List<Room> roomList = roomDAO.getAllRooms();

            for (int i = 0; i < roomList.size(); i++) {

                Room room = roomList.get(i);

                if (room.getRoomId() == roomId) {
                    booking.setRoomName(room.getRoomName());
                    break;
                }
            }

            boolean success = bookingDAO.insertBooking(booking);

            if (success) {

                response.sendRedirect(
                    request.getContextPath()
                    + "/BookingServlet?action=my&status=booked"
                );

            } else {

                reloadFormWithError(
                    request,
                    response,
                    userId,
                    roomId,
                    "Failed to save your booking. Please try again."
                );
            }

        } catch (IllegalArgumentException | NullPointerException e) {

            reloadFormWithError(
                request,
                response,
                userId,
                null,
                "Invalid booking input. Please verify all fields and try again."
            );
        }
    }

    /**
     * Attaches weekly quota attributes.
     */
    private void attachQuotaAttributes(HttpServletRequest request,
                                       String userId) {

        double usedHours =
                bookingDAO.getWeeklyUsedHours(userId);

        double remainingQuota =
                bookingDAO.getRemainingWeeklyQuota(
                        userId,
                        WEEKLY_QUOTA_LIMIT
                );

        request.setAttribute("weeklyLimit", WEEKLY_QUOTA_LIMIT);
        request.setAttribute("usedHours", usedHours);
        request.setAttribute("remainingQuota", remainingQuota);
        request.setAttribute("remainingHours", remainingQuota);
    }

    /**
     * Reloads booking form with error message.
     */
    private void reloadFormWithError(HttpServletRequest request,
                                     HttpServletResponse response,
                                     String userId,
                                     Integer selectedRoomId,
                                     String message)
            throws ServletException, IOException {

        attachQuotaAttributes(request, userId);

        request.setAttribute(
                "roomList",
                roomDAO.getAllRooms()
        );

        if (selectedRoomId != null) {
            request.setAttribute(
                    "selectedRoomId",
                    selectedRoomId
            );
        }

        request.setAttribute("errorMessage", message);

        request.getRequestDispatcher(
                "/student/booking_form.jsp"
        ).forward(request, response);
    }
}
