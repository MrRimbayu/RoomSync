package com.roomsync.controller;

import com.roomsync.dao.UserDAO;
import com.roomsync.model.User;
import java.io.IOException;
import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;

@WebServlet(name = "RegisterServlet", urlPatterns = {"/RegisterServlet"})
public class RegisterServlet extends HttpServlet {

    private final UserDAO userDAO = new UserDAO();

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        request.setCharacterEncoding("UTF-8");
        String userId = request.getParameter("userId");
        String fullName = request.getParameter("fullName");
        String email = request.getParameter("email");
        String faculty = request.getParameter("faculty");
        String password = request.getParameter("password");
        String role = request.getParameter("role");

        if (userId == null || userId.trim().isEmpty()
                || fullName == null || fullName.trim().isEmpty()
                || email == null || email.trim().isEmpty()
                || password == null || password.isEmpty()) {
            request.setAttribute("errorMessage", "Please complete all required fields.");
            request.getRequestDispatcher("/register.jsp").forward(request, response);
            return;
        }

        if (role == null || role.trim().isEmpty()) {
            role = "STUDENT";
        }

        User user = new User();
        user.setUserId(userId.trim());
        user.setFullName(fullName.trim().toUpperCase());
        user.setEmail(email.trim().toLowerCase());
        user.setFaculty(faculty != null ? faculty.trim() : "");
        user.setPasswordHash(password);
        user.setRole(role.trim().toUpperCase());

        boolean registered = userDAO.registerUser(user);
        if (registered) {
            response.sendRedirect(request.getContextPath() + "/login.jsp?status=registered");
        } else {
            request.setAttribute("errorMessage", "Registration failed. The ID or email may already be in use.");
            request.getRequestDispatcher("/register.jsp").forward(request, response);
        }
    }
}