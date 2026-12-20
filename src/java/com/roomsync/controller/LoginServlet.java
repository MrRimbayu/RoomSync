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

        String loginId = request.getParameter("userId");    // Matches name="userId" in login.jsp
        String password = request.getParameter("password"); // Matches name="password" in login.jsp
        String role = request.getParameter("role");         // Matches name="role" in login.jsp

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
                // Redirect students through BookingServlet so dashboard loads live DB data
                response.sendRedirect(request.getContextPath() + "/BookingServlet?action=dashboard");
            }
        } else {
            request.setAttribute("errorMessage", "Invalid ID, password, or role!");
            request.getRequestDispatcher("/login.jsp").forward(request, response);
        }
    }
}