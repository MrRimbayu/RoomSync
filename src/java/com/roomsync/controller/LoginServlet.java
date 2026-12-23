package com.roomsync.controller;

import com.roomsync.dao.UserDAO;
import com.roomsync.model.User;
import java.io.IOException;
import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;

@WebServlet(name = "LoginServlet", urlPatterns = {"/LoginServlet"})
public class LoginServlet extends HttpServlet {
    private final UserDAO userDAO = new UserDAO();

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        request.setCharacterEncoding("UTF-8");

        String action = request.getParameter("action");

        // --- RESET PASSWORD HANDLER ---
        if ("resetPassword".equalsIgnoreCase(action)) {
            String loginId = request.getParameter("userId");
            String newPassword = request.getParameter("newPassword");
            String confirmPassword = request.getParameter("confirmPassword");

            if (loginId == null || loginId.trim().isEmpty()
                    || newPassword == null || newPassword.isEmpty()
                    || confirmPassword == null || confirmPassword.isEmpty()) {
                request.setAttribute("errorMessage", "Please fill in all fields.");
                request.getRequestDispatcher("/reset_password.jsp").forward(request, response);
                return;
            }

            if (!newPassword.equals(confirmPassword)) {
                request.setAttribute("errorMessage", "New Password and Confirm Password do not match.");
                request.getRequestDispatcher("/reset_password.jsp").forward(request, response);
                return;
            }

            boolean updated = userDAO.resetPassword(loginId.trim(), newPassword);
            if (updated) {
                response.sendRedirect(request.getContextPath() + "/login.jsp?status=password_reset");
            } else {
                request.setAttribute("errorMessage", "No account found matching that Student/Admin ID.");
                request.getRequestDispatcher("/reset_password.jsp").forward(request, response);
            }
            return;
        }

        // --- NORMAL LOGIN HANDLER ---
        String loginId = request.getParameter("userId");
        String password = request.getParameter("password");
        String role = request.getParameter("role");

        if (loginId == null || loginId.trim().isEmpty() || password == null || password.isEmpty()) {
            request.setAttribute("errorMessage", "Please enter your Student/Admin ID and password.");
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
                response.sendRedirect(request.getContextPath() + "/librarian/librarian_dashboard.jsp");
            } else {
                response.sendRedirect(request.getContextPath() + "/BookingServlet?action=dashboard");
            }
        } else {
            request.setAttribute("errorMessage", "Invalid ID, password, or role!");
            request.getRequestDispatcher("/login.jsp").forward(request, response);
        }
    }
}