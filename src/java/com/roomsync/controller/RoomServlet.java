package com.roomsync.controller;

import com.roomsync.dao.BookingDAO;
import com.roomsync.dao.RoomDAO;
import com.roomsync.model.Booking;
import com.roomsync.model.Room;
import com.roomsync.model.RoomStatusHistory;
import com.roomsync.model.User;
import java.io.IOException;
import java.util.ArrayList;
import java.util.List;
import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;

@WebServlet(name = "RoomServlet", urlPatterns = {"/RoomServlet"})
public class RoomServlet extends HttpServlet {

    private final RoomDAO roomDAO = new RoomDAO();
    private final BookingDAO bookingDAO = new BookingDAO();

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        String action = request.getParameter("action");

        if ("details".equalsIgnoreCase(action)) {
            String roomIdParam = request.getParameter("room_id");

            if (roomIdParam != null && !roomIdParam.trim().isEmpty()) {
                try {
                    int roomId = Integer.parseInt(roomIdParam.trim());
                    Room room = roomDAO.getRoomById(roomId);
                    List<Booking> roomBookings =
                            bookingDAO.getConfirmedBookingsByRoomId(roomId);

                    request.setAttribute("room", room);
                    request.setAttribute("roomBookings", roomBookings);
                } catch (NumberFormatException e) {
                    response.sendError(HttpServletResponse.SC_BAD_REQUEST,
                            "Invalid room ID.");
                    return;
                }
            }

            request.getRequestDispatcher("/student/room_details.jsp")
                    .forward(request, response);

        } else if ("manage".equalsIgnoreCase(action)) {
            if (!isLibrarian(request, response)) {
                return;
            }

            loadManageRoomsPage(request, response);

        } else if ("statusForm".equalsIgnoreCase(action)) {
            if (!isLibrarian(request, response)) {
                return;
            }

            List<Room> rooms = roomDAO.getAllRooms();
            List<RoomStatusHistory> logs = roomDAO.getRecentStatusHistory();

            String roomIdParam = request.getParameter("roomId");
            if (roomIdParam != null && !roomIdParam.trim().isEmpty()) {
                try {
                    request.setAttribute("selectedRoomId",
                            Integer.parseInt(roomIdParam.trim()));
                } catch (NumberFormatException e) {
                    response.sendError(HttpServletResponse.SC_BAD_REQUEST,
                            "Invalid room ID.");
                    return;
                }
            }

            request.setAttribute("roomList", rooms);
            request.setAttribute("statusLogs", logs);

            request.getRequestDispatcher("/librarian/update_room_status.jsp")
                    .forward(request, response);

        } else {
            HttpSession session = request.getSession(false);
            User user = (session != null)
                    ? (User) session.getAttribute("currentUser") : null;

            if (user != null
                    && "LIBRARIAN".equalsIgnoreCase(user.getRole())) {
                loadManageRoomsPage(request, response);
                return;
            }

            // Filter logic for student Browse Rooms.
            String statusFilter = request.getParameter("room_status");
            String capacityParam = request.getParameter("capacity");
            int minCapacity = 0;

            if (capacityParam != null && !capacityParam.trim().isEmpty()) {
                try {
                    minCapacity = Integer.parseInt(capacityParam.trim());
                } catch (NumberFormatException e) {
                    response.sendError(HttpServletResponse.SC_BAD_REQUEST,
                            "Invalid capacity value.");
                    return;
                }
            }

            List<Room> allRooms = roomDAO.getAllRooms();
            List<Room> filteredRooms = new ArrayList<>();

            for (Room room : allRooms) {
                boolean matchesStatus = true;

                if (statusFilter != null && !statusFilter.trim().isEmpty()) {
                    matchesStatus = statusFilter.trim()
                            .equalsIgnoreCase(room.getRoomStatus());
                }

                boolean matchesCapacity = minCapacity <= 0
                        || room.getCapacity() >= minCapacity;

                if (matchesStatus && matchesCapacity) {
                    filteredRooms.add(room);
                }
            }

            System.out.println("[RoomServlet] Loaded rooms count: "
                    + filteredRooms.size());

            request.setAttribute("roomList", filteredRooms);
            request.getRequestDispatcher("/student/room_list.jsp")
                    .forward(request, response);
        }
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        request.setCharacterEncoding("UTF-8");
        String action = request.getParameter("action");

        if (!isLibrarian(request, response)) {
            return;
        }

        HttpSession session = request.getSession(false);
        User librarian = (User) session.getAttribute("currentUser");

        try {
            if ("addRoom".equalsIgnoreCase(action)) {
                Room room = new Room();
                room.setRoomName(request.getParameter("roomName").trim());
                room.setCapacity(Integer.parseInt(
                        request.getParameter("capacity")));
                room.setFacilities(request.getParameter("facilities") != null
                        ? request.getParameter("facilities").trim() : "");

                String status = request.getParameter("roomStatus");
                room.setRoomStatus(status != null && !status.trim().isEmpty()
                        ? status.trim() : "AVAILABLE");

                if (roomDAO.addRoom(room, librarian.getUserId())) {
                    response.sendRedirect(request.getContextPath()
                            + "/RoomServlet?action=manage&status=added");
                } else {
                    response.sendRedirect(request.getContextPath()
                            + "/RoomServlet?action=manage&status=error");
                }

            } else if ("updateRoom".equalsIgnoreCase(action)) {
                Room room = new Room();
                room.setRoomId(Integer.parseInt(
                        request.getParameter("roomId")));
                room.setRoomName(request.getParameter("roomName").trim());
                room.setCapacity(Integer.parseInt(
                        request.getParameter("capacity")));
                room.setFacilities(request.getParameter("facilities") != null
                        ? request.getParameter("facilities").trim() : "");
                room.setRoomStatus(request.getParameter("roomStatus"));

                if (roomDAO.updateRoom(room, librarian.getUserId())) {
                    response.sendRedirect(request.getContextPath()
                            + "/RoomServlet?action=manage&status=updated");
                } else {
                    response.sendRedirect(request.getContextPath()
                            + "/RoomServlet?action=manage&status=error");
                }

            } else if ("deleteRoom".equalsIgnoreCase(action)) {
                int roomId = Integer.parseInt(
                        request.getParameter("roomId"));

                if (roomDAO.deleteRoom(roomId)) {
                    response.sendRedirect(request.getContextPath()
                            + "/RoomServlet?action=manage&status=deleted");
                } else {
                    response.sendRedirect(request.getContextPath()
                            + "/RoomServlet?action=manage&status=delete_error");
                }

            } else if ("updateStatus".equalsIgnoreCase(action)) {
                int roomId = Integer.parseInt(
                        request.getParameter("roomId"));
                String newStatus = request.getParameter("roomStatus");
                String reasonCategory = request.getParameter("reasonCategory");
                String remarks = request.getParameter("remarks");

                if (newStatus == null || newStatus.trim().isEmpty()
                        || reasonCategory == null
                        || reasonCategory.trim().isEmpty()) {
                    response.sendRedirect(request.getContextPath()
                            + "/RoomServlet?action=statusForm&roomId="
                            + roomId + "&status=error");
                    return;
                }

                String combinedNote =
                        (remarks != null && !remarks.trim().isEmpty())
                        ? reasonCategory.trim() + " — " + remarks.trim()
                        : reasonCategory.trim();

                boolean updated = roomDAO.updateRoomStatus(
                        roomId,
                        newStatus.trim(),
                        combinedNote,
                        librarian.getUserId()
                );

                if (updated) {
                    response.sendRedirect(request.getContextPath()
                            + "/RoomServlet?action=statusForm&roomId="
                            + roomId + "&status=updated");
                } else {
                    response.sendRedirect(request.getContextPath()
                            + "/RoomServlet?action=statusForm&roomId="
                            + roomId + "&status=error");
                }

            } else {
                response.sendRedirect(request.getContextPath()
                        + "/RoomServlet?action=manage");
            }

        } catch (NumberFormatException e) {
            e.printStackTrace();
            response.sendRedirect(request.getContextPath()
                    + "/RoomServlet?action=manage&status=error");
        } catch (Exception e) {
            e.printStackTrace();
            response.sendRedirect(request.getContextPath()
                    + "/RoomServlet?action=manage&status=error");
        }
    }

    /**
     * Loads the librarian Manage Rooms page, including recent status history.
     */
    private void loadManageRoomsPage(HttpServletRequest request,
            HttpServletResponse response)
            throws ServletException, IOException {

        List<Room> rooms = roomDAO.getAllRooms();
        List<RoomStatusHistory> logs = roomDAO.getRecentStatusHistory();

        request.setAttribute("roomList", rooms);
        request.setAttribute("statusLogs", logs);

        request.getRequestDispatcher("/librarian/manage_rooms.jsp")
                .forward(request, response);
    }

    private boolean isLibrarian(HttpServletRequest request,
            HttpServletResponse response) throws IOException {

        HttpSession session = request.getSession(false);
        User user = (session != null)
                ? (User) session.getAttribute("currentUser") : null;

        if (user == null
                || !"LIBRARIAN".equalsIgnoreCase(user.getRole())) {
            response.sendRedirect(request.getContextPath() + "/login.jsp");
            return false;
        }

        return true;
    }
}
