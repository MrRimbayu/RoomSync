<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%@taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core"%>
<!DOCTYPE html>
<!--
Click nbfs://nbhost/SystemFileSystem/Templates/Licenses/license-default.txt to change this license
Click nbfs://nbhost/SystemFileSystem/Templates/JSP_Servlet/Html.html to edit this template
-->
<html lang="en">
<head>
    <title>RoomSync - Library Space Reservation and Management System</title>
    <link rel="icon" type="image/svg+xml" href="data:image/svg+xml,<svg xmlns='http://www.w3.org/2000/svg' viewBox='0 0 16 16' fill='%230d6efd'><path d='M1.5 15a.5.5 0 0 0 0 1h13a.5.5 0 0 0 0-1H13V2.5A1.5 1.5 0 0 0 11.5 1H11V.5a.5.5 0 0 0-.57-.495l-7 1A.5.5 0 0 0 3 1.5V15zM11 2h.5a.5.5 0 0 1 .5.5V15h-1zm-2.5 8c-.276 0-.5-.448-.5-1s.224-1 .5-1 .5.448.5 1-.224 1-.5 1'/></svg>">
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/css/bootstrap.min.css" rel="stylesheet">
    <link href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.3/font/bootstrap-icons.min.css" rel="stylesheet">
    <link rel="stylesheet" href="assets/css/style.css">
</head>
<body class="bg-light d-flex flex-column min-vh-100">

    <!-- Navigation Bar -->
    <nav class="navbar navbar-expand-lg bg-white border-bottom shadow-sm">
        <div class="container py-1">
            <a class="navbar-brand fw-bold text-dark d-flex align-items-center" href="index.jsp">
                <i class="bi bi-door-open-fill text-primary me-2"></i>RoomSync
            </a>
        </div>
    </nav>

    <!-- Main Section -->
    <main class="container my-auto py-5">
        <div class="row justify-content-center text-center mb-5">
            <div class="col-lg-8">
                <span class="badge bg-primary-subtle text-primary px-3 py-2 rounded-pill mb-3">
                    <i class="bi bi-building me-1"></i>Library Space Management Portal
                </span>
                <h1 class="display-6 fw-bold text-dark mb-3">
                    Reserve Library Discussion Rooms Easily with RoomSync
                </h1>
                <p class="text-muted mb-4">
                    A centralized space reservation and management system designed for students to check room availability, book study spaces, and track reservations seamlessly.
                </p>
                <div class="d-flex justify-content-center gap-3 flex-wrap">
                    <a href="login.jsp" class="btn btn-primary-roomsync px-4 py-2">
                        Get Started (Login)
                    </a>
                    <a href="register.jsp" class="btn btn-outline-secondary px-4 py-2">
                        Create an Account
                    </a>
                </div>
            </div>
        </div>

        <!-- Main Features -->
        <div class="row g-4">
            <div class="col-md-4">
                <div class="card card-roomsync p-4 h-100">
                    <div class="text-primary fs-3 mb-2">
                        <i class="bi bi-grid-3x3-gap"></i>
                    </div>
                    <h6 class="fw-bold text-dark">Browse Available Rooms</h6>
                    <p class="text-muted small mb-0">
                        View discussion rooms, study pods, and facilities along with seating capacity and room status.
                    </p>
                </div>
            </div>
            <div class="col-md-4">
                <div class="card card-roomsync p-4 h-100">
                    <div class="text-primary fs-3 mb-2">
                        <i class="bi bi-calendar-plus"></i>
                    </div>
                    <h6 class="fw-bold text-dark">Quick Space Booking</h6>
                    <p class="text-muted small mb-0">
                        Select your preferred date, start time, duration, and group size to confirm your booking smoothly.
                    </p>
                </div>
            </div>
            <div class="col-md-4">
                <div class="card card-roomsync p-4 h-100">
                    <div class="text-primary fs-3 mb-2">
                        <i class="bi bi-journal-check"></i>
                    </div>
                    <h6 class="fw-bold text-dark">Manage My Bookings</h6>
                    <p class="text-muted small mb-0">
                        Review confirmed room reservations and cancel bookings whenever your schedule changes.
                    </p>
                </div>
            </div>
        </div>
    </main>

    <!-- Footer Section -->
    <footer class="py-3 text-center border-top bg-white">
        <div class="container">
            <span class="text-muted small">&copy; 2026 RoomSync - Library Space Reservation and Management System</span>
        </div>
    </footer>

    <script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/js/bootstrap.bundle.min.js"></script>
</body>
</html>