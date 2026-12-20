package com.roomsync.controller;

import com.roomsync.dao.RoomDAO;
import com.roomsync.dao.RoomStatusHistoryDAO;
import com.roomsync.model.Room;
import com.roomsync.model.RoomStatusHistory;
import com.roomsync.model.User;
import java.io.IOException;
import java.util.List;
import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;

@WebServlet("/AdminRoomServlet")
public class AdminRoomServlet extends HttpServlet {

    private final RoomDAO roomDAO = new RoomDAO();
    private final RoomStatusHistoryDAO historyDAO = new RoomStatusHistoryDAO();

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        HttpSession session = request.getSession(false);
        if (session == null || session.getAttribute("currentUser") == null) {
            response.sendRedirect(request.getContextPath() + "/login.jsp");
            return;
        }

        List<Room> rooms = roomDAO.getAllRooms();
        List<RoomStatusHistory> statusLogs = historyDAO.getRecentLogs();

        request.setAttribute("rooms", rooms);
        request.setAttribute("statusLogs", statusLogs);
        request.getRequestDispatcher("/librarian/update_room_status.jsp").forward(request, response);
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        HttpSession session = request.getSession(false);
        if (session == null || session.getAttribute("currentUser") == null) {
            response.sendRedirect(request.getContextPath() + "/login.jsp");
            return;
        }

        String action = request.getParameter("action");
        if ("updateStatus".equals(action)) {
            User currentUser = (User) session.getAttribute("currentUser");
            int roomId = Integer.parseInt(request.getParameter("roomId"));
            String newStatus = request.getParameter("newStatus");
            String reason = request.getParameter("reason");

            boolean updated = roomDAO.updateRoomStatus(roomId, newStatus);
            if (updated) {
                RoomStatusHistory log = new RoomStatusHistory();
                log.setRoomId(roomId);
                log.setNewStatus(newStatus);
                log.setReason(reason);
                log.setChangedBy(currentUser.getUserId());
                historyDAO.insertLog(log);

                request.setAttribute("successMessage", "Room status updated successfully.");
            } else {
                request.setAttribute("errorMessage", "Failed to update room status. Please try again.");
            }
        }

        // Reload fresh rooms and logs for the JSP view
        List<Room> rooms = roomDAO.getAllRooms();
        List<RoomStatusHistory> statusLogs = historyDAO.getRecentLogs();
        request.setAttribute("rooms", rooms);
        request.setAttribute("statusLogs", statusLogs);
        request.getRequestDispatcher("/librarian/update_room_status.jsp").forward(request, response);
    }
}