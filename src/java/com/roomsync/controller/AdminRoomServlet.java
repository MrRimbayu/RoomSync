package com.roomsync.controller;

import com.roomsync.dao.RoomDAO;
import com.roomsync.dao.RoomStatusHistoryDAO;
import com.roomsync.model.Room;
import com.roomsync.model.RoomStatusHistory;
import com.roomsync.model.User;
import java.io.IOException;
import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.*;

@WebServlet(name = "AdminRoomServlet", urlPatterns = {"/AdminRoomServlet"})
public class AdminRoomServlet extends HttpServlet {
    private RoomDAO roomDAO = new RoomDAO();
    private RoomStatusHistoryDAO historyDAO = new RoomStatusHistoryDAO();

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        String action = request.getParameter("action");
        request.setAttribute("roomList", roomDAO.getAllRooms());

        if ("statusPage".equals(action)) {
            request.setAttribute("historyList", historyDAO.getAllHistory());
            request.getRequestDispatcher("/librarian/update_room_status.jsp").forward(request, response);
        } else {
            request.getRequestDispatcher("/librarian/manage_rooms.jsp").forward(request, response);
        }
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        request.setCharacterEncoding("UTF-8");
        String action = request.getParameter("action");

        HttpSession session = request.getSession(false);
        User currentUser = (session != null) ? (User) session.getAttribute("currentUser") : null;
        int librarianId = (currentUser != null)
                ? currentUser.getUserId()
                : ((session != null && session.getAttribute("user_id") != null)
                        ? (int) session.getAttribute("user_id") : 1);

        if ("addRoom".equals(action)) {
            Room r = new Room();
            r.setRoomName(request.getParameter("room_name"));
            r.setCapacity(Integer.parseInt(request.getParameter("capacity")));
            r.setFacilities(request.getParameter("facilities"));
            r.setRoomStatus("AVAILABLE");
            roomDAO.addRoom(r, librarianId);
            response.sendRedirect(request.getContextPath() + "/AdminRoomServlet?action=manage");

        } else if ("deleteRoom".equals(action)) {
            int roomId = Integer.parseInt(request.getParameter("room_id"));
            roomDAO.deleteRoom(roomId);
            response.sendRedirect(request.getContextPath() + "/AdminRoomServlet?action=manage");

        } else if ("updateStatus".equals(action)) {
            int roomId = Integer.parseInt(request.getParameter("room_id"));
            String newStatus = request.getParameter("roomStatus").toUpperCase();
            String reason = request.getParameter("reason");

            Room existing = roomDAO.getRoomById(roomId);
            String oldStatus = existing != null ? existing.getRoomStatus() : "AVAILABLE";

            if (roomDAO.updateRoomStatus(roomId, newStatus)) {
                RoomStatusHistory h = new RoomStatusHistory();
                h.setOldStatus(oldStatus);
                h.setNewStatus(newStatus);
                h.setReason(reason);
                h.setRoomId(roomId);
                h.setChangedBy(librarianId);
                historyDAO.insertHistory(h);
            }
            response.sendRedirect(request.getContextPath() + "/AdminRoomServlet?action=statusPage");
        }
    }
}