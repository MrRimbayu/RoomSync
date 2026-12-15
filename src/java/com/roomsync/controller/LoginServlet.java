/*
 * Click nbfs://nbhost/SystemFileSystem/Templates/Licenses/license-default.txt to change this license
 * Click nbfs://nbhost/SystemFileSystem/Templates/Classes/Class.java to edit this template
 */
package com.roomsync.controller;

import com.roomsync.dao.UserDAO;
import com.roomsync.model.User;
import java.io.IOException;
import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.*;

@WebServlet(name = "LoginServlet", urlPatterns = {"/LoginServlet"})
public class LoginServlet extends HttpServlet {
    private final UserDAO userDAO = new UserDAO();

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        request.setCharacterEncoding("UTF-8");

        String loginId = request.getParameter("userId");   // Padan dengan name="userId" dalam login.jsp
        String password = request.getParameter("password"); // Padan dengan name="password" dalam login.jsp
        String role = request.getParameter("role");         // Padan dengan name="role" dalam login.jsp

        if (loginId == null || loginId.trim().isEmpty() || password == null || password.isEmpty()) {
            request.setAttribute("errorMessage", "Sila masukkan Student/Admin ID dan kata laluan.");
            request.getRequestDispatcher("/login.jsp").forward(request, response);
            return;
        }

        User user = userDAO.loginUser(loginId, password, role);
        if (user != null) {
            HttpSession session = request.getSession();
            session.setAttribute("currentUser", user);
            session.setAttribute("user_id", user.getUserId());
            session.setAttribute("role", user.getRole());

            if ("LIBRARIAN".equalsIgnoreCase(user.getRole())) {
                response.sendRedirect(request.getContextPath() + "/BookingServlet?action=dashboard");
            } else {
                response.sendRedirect(request.getContextPath() + "/student/student_dashboard.jsp");
            }
        } else {
            request.setAttribute("errorMessage", "ID, kata laluan atau peranan tidak sah!");
            request.getRequestDispatcher("/login.jsp").forward(request, response);
        }
    }
}