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
                int roomId = Integer.parseInt(roomIdParam);
                Room room = roomDAO.getRoomById(roomId);
                List<Booking> roomBookings = bookingDAO.getConfirmedBookingsByRoomId(roomId);
                request.setAttribute("room", room);
                request.setAttribute("roomBookings", roomBookings);
            }
            request.getRequestDispatcher("/student/room_details.jsp").forward(request, response);

        } else if ("manage".equalsIgnoreCase(action)) {
            if (!isLibrarian(request, response)) return;

            List<Room> rooms = roomDAO.getAllRooms();
            request.setAttribute("roomList", rooms);
            request.getRequestDispatcher("/librarian/manage_rooms.jsp").forward(request, response);

        } else if ("statusForm".equalsIgnoreCase(action)) {
            if (!isLibrarian(request, response)) return;

            List<Room> rooms = roomDAO.getAllRooms();
            List<RoomStatusHistory> logs = roomDAO.getRecentStatusHistory();

            String roomIdParam = request.getParameter("roomId");
            if (roomIdParam != null && !roomIdParam.isEmpty()) {
                try {
                    request.setAttribute("selectedRoomId", Integer.parseInt(roomIdParam));
                } catch (NumberFormatException ignored) {
                }
            }

            request.setAttribute("roomList", rooms);
            request.setAttribute("statusLogs", logs);
            request.getRequestDispatcher("/librarian/update_room_status.jsp").forward(request, response);

        } else {
            HttpSession session = request.getSession(false);
            User user = (session != null) ? (User) session.getAttribute("currentUser") : null;
            if (user != null && "LIBRARIAN".equalsIgnoreCase(user.getRole())) {
                List<Room> rooms = roomDAO.getAllRooms();
                request.setAttribute("roomList", rooms);
                request.getRequestDispatcher("/librarian/manage_rooms.jsp").forward(request, response);
                return;
            }

            // --- FILTER LOGIC FOR STUDENT BROWSE ROOMS ---
            String statusFilter = request.getParameter("room_status");
            String capacityParam = request.getParameter("capacity");
            int minCapacity = 0;

            if (capacityParam != null && !capacityParam.trim().isEmpty()) {
                try {
                    minCapacity = Integer.parseInt(capacityParam.trim());
                } catch (NumberFormatException ignored) {
                }
            }

            List<Room> allRooms = roomDAO.getAllRooms();
            List<Room> filteredRooms = new ArrayList<>();

            for (Room r : allRooms) {
                boolean matchesStatus = true;
                if (statusFilter != null && !statusFilter.trim().isEmpty()) {
                    matchesStatus = statusFilter.trim().equalsIgnoreCase(r.getRoomStatus());
                }

                boolean matchesCapacity = true;
                if (minCapacity > 0) {
                    matchesCapacity = r.getCapacity() >= minCapacity;
                }

                if (matchesStatus && matchesCapacity) {
                    filteredRooms.add(r);
                }
            }

            System.out.println("[RoomServlet] Loaded rooms count: " + filteredRooms.size());
            request.setAttribute("roomList", filteredRooms);
            request.getRequestDispatcher("/student/room_list.jsp").forward(request, response);
        }
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        request.setCharacterEncoding("UTF-8");
        String action = request.getParameter("action");

        if (!isLibrarian(request, response)) return;

        HttpSession session = request.getSession(false);
        User librarian = (User) session.getAttribute("currentUser");

        try {
            if ("addRoom".equalsIgnoreCase(action)) {
                Room r = new Room();
                r.setRoomName(request.getParameter("roomName").trim());
                r.setCapacity(Integer.parseInt(request.getParameter("capacity")));
                r.setFacilities(request.getParameter("facilities") != null ? request.getParameter("facilities").trim() : "");
                String status = request.getParameter("roomStatus");
                r.setRoomStatus((status != null && !status.isEmpty()) ? status : "AVAILABLE");

                if (roomDAO.addRoom(r, librarian.getUserId())) {
                    response.sendRedirect(request.getContextPath() + "/RoomServlet?action=manage&status=added");
                } else {
                    response.sendRedirect(request.getContextPath() + "/RoomServlet?action=manage&status=error");
                }

            } else if ("updateRoom".equalsIgnoreCase(action)) {
                Room r = new Room();
                r.setRoomId(Integer.parseInt(request.getParameter("roomId")));
                r.setRoomName(request.getParameter("roomName").trim());
                r.setCapacity(Integer.parseInt(request.getParameter("capacity")));
                r.setFacilities(request.getParameter("facilities") != null ? request.getParameter("facilities").trim() : "");
                r.setRoomStatus(request.getParameter("roomStatus"));

                if (roomDAO.updateRoom(r, librarian.getUserId())) {
                    response.sendRedirect(request.getContextPath() + "/RoomServlet?action=manage&status=updated");
                } else {
                    response.sendRedirect(request.getContextPath() + "/RoomServlet?action=manage&status=error");
                }

            } else if ("deleteRoom".equalsIgnoreCase(action)) {
                int roomId = Integer.parseInt(request.getParameter("roomId"));
                if (roomDAO.deleteRoom(roomId)) {
                    response.sendRedirect(request.getContextPath() + "/RoomServlet?action=manage&status=deleted");
                } else {
                    response.sendRedirect(request.getContextPath() + "/RoomServlet?action=manage&status=delete_error");
                }

            } else if ("updateStatus".equalsIgnoreCase(action)) {
                int roomId = Integer.parseInt(request.getParameter("roomId"));
                String newStatus = request.getParameter("roomStatus");
                String reasonCategory = request.getParameter("reasonCategory");
                String remarks = request.getParameter("remarks");

                String combinedNote = (remarks != null && !remarks.trim().isEmpty())
                        ? reasonCategory + " — " + remarks.trim()
                        : reasonCategory;

                boolean updated = roomDAO.updateRoomStatus(
                        roomId,
                        newStatus,
                        combinedNote,
                        librarian.getUserId()
                );

                if (updated) {
                    response.sendRedirect(request.getContextPath()
                            + "/RoomServlet?action=statusForm&roomId=" + roomId + "&status=updated");
                } else {
                    request.setAttribute("errorMessage", "Failed to update room status in the database.");
                    doGet(request, response);
                }
            } else {
                response.sendRedirect(request.getContextPath() + "/RoomServlet?action=manage");
            }
        } catch (Exception e) {
            e.printStackTrace();
            response.sendRedirect(request.getContextPath() + "/RoomServlet?action=manage&status=error");
        }
    }

    private boolean isLibrarian(HttpServletRequest request, HttpServletResponse response) throws IOException {
        HttpSession session = request.getSession(false);
        User user = (session != null) ? (User) session.getAttribute("currentUser") : null;
        if (user == null || !"LIBRARIAN".equalsIgnoreCase(user.getRole())) {
            response.sendRedirect(request.getContextPath() + "/login.jsp");
            return false;
        }
        return true;
    }
}