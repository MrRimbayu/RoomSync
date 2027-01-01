<%
    response.setHeader("Cache-Control", "no-cache, no-store, must-revalidate"); // HTTP 1.1
    response.setHeader("Pragma", "no-cache"); // HTTP 1.0
    response.setDateHeader("Expires", 0); // Proxies
%>
<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%@taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core"%>
<c:if test="${empty sessionScope.currentUser}">
    <c:redirect url="/login.jsp"/>
</c:if>
<!DOCTYPE html>
<html lang="en">
<head>
    <title>Room Details - RoomSync</title>
    <link rel="icon" type="image/svg+xml" href="data:image/svg+xml,<svg xmlns='http://www.w3.org/2000/svg' viewBox='0 0 16 16' fill='%230d6efd'><path d='M1.5 15a.5.5 0 0 0 0 1h13a.5.5 0 0 0 0-1H13V2.5A1.5 1.5 0 0 0 11.5 1H11V.5a.5.5 0 0 0-.57-.495l-7 1A.5.5 0 0 0 3 1.5V15zM11 2h.5a.5.5 0 0 1 .5.5V15h-1zm-2.5 8c-.276 0-.5-.448-.5-1s.224-1 .5-1 .5.448.5 1-.224 1-.5 1'/></svg>">
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <!-- Bootstrap 5 CSS -->
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/css/bootstrap.min.css" rel="stylesheet">
    <!-- Bootstrap Icons -->
    <link href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.3/font/bootstrap-icons.min.css" rel="stylesheet">
    <!-- Shared Group Stylesheet -->
    <link rel="stylesheet" href="${pageContext.request.contextPath}/assets/css/style.css">
</head>
<body>

    <div class="wrapper">
        
        <!-- SIDEBAR (from components.js) -->
        <div id="sidebarContainer"></div>

        <!-- RIGHT MAIN AREA -->
        <div class="main-content">
            
            <!-- Topbar with Collapsible Toggle Button -->
            <header class="topbar">
                <div class="d-flex align-items-center gap-3">
                    <button class="btn btn-light border" id="sidebarToggle" title="Toggle Sidebar">
                        <i class="bi bi-list"></i>
                    </button>
                    <h5 class="fw-bold mb-0">Room Details</h5>
                </div>
                <div class="d-flex align-items-center gap-2">
                    <span class="badge bg-primary-subtle text-primary px-3 py-2 rounded-pill">
                        <i class="bi bi-person-circle me-1"></i> ${sessionScope.currentUser.fullName}
                    </span>
                </div>
            </header>

            <!-- Page Body -->
            <main class="container-fluid p-4">

                <div class="mb-3">
                    <a href="${pageContext.request.contextPath}/RoomServlet?action=list" class="text-decoration-none text-muted small">
                        <i class="bi bi-arrow-left me-1"></i> Back to Browse Rooms
                    </a>
                </div>

                <div class="row g-4">
                    <!-- Left Column: ROOM Entity Details -->
                    <div class="col-lg-5">
                        <div class="card card-roomsync p-4 h-100">
                            <div class="d-flex justify-content-between align-items-start mb-3">
                                <c:choose>
                                    <c:when test="${room.roomStatus == 'MAINTENANCE'}">
                                        <div class="stat-icon bg-danger bg-opacity-10 text-danger">
                                            <i class="bi bi-tools"></i>
                                        </div>
                                        <span class="badge bg-danger-subtle text-danger px-3 py-2 rounded-pill">Maintenance</span>
                                    </c:when>
                                    <c:when test="${room.roomStatus == 'OCCUPIED'}">
                                        <div class="stat-icon bg-secondary bg-opacity-10 text-secondary">
                                            <i class="bi bi-door-closed-fill"></i>
                                        </div>
                                        <span class="badge bg-warning-subtle text-warning px-3 py-2 rounded-pill">Occupied</span>
                                    </c:when>
                                    <c:otherwise>
                                        <div class="stat-icon bg-primary bg-opacity-10 text-primary">
                                            <i class="bi bi-door-open-fill"></i>
                                        </div>
                                        <span class="badge badge-available px-3 py-2 rounded-pill">Available</span>
                                    </c:otherwise>
                                </c:choose>
                            </div>

                            <small class="text-muted">Room ID: #${room.roomId}</small>
                            <h3 class="fw-bold mb-3">${room.roomName}</h3>

                            <table class="table table-borderless table-sm small mb-4">
                                <tbody>
                                    <tr>
                                        <td class="text-muted py-2"><i class="bi bi-people me-2"></i>Capacity:</td>
                                        <td class="fw-semibold text-end py-2">${room.capacity} Students</td>
                                    </tr>
                                    <tr>
                                        <td class="text-muted py-2"><i class="bi bi-info-circle me-2"></i>Room Status:</td>
                                        <td class="fw-semibold text-end py-2 ${room.roomStatus == 'AVAILABLE' ? 'text-success' : (room.roomStatus == 'MAINTENANCE' ? 'text-danger' : 'text-warning')}">
                                            ${room.roomStatus}
                                        </td>
                                    </tr>
                                </tbody>
                            </table>

                            <div class="bg-light rounded-3 p-3 mb-4">
                                <div class="fw-semibold small text-dark mb-1">
                                    <i class="bi bi-pc-display-horizontal text-primary me-1"></i> Facilities
                                </div>
                                <p class="small text-secondary mb-0">
                                    ${room.facilities}
                                </p>
                            </div>

                            <div class="mt-auto d-grid">
                                <c:choose>
                                    <c:when test="${room.roomStatus == 'MAINTENANCE'}">
                                        <button type="button" class="btn btn-secondary" disabled>
                                            <i class="bi bi-slash-circle me-1"></i> Under Maintenance
                                        </button>
                                    </c:when>
                                    <c:otherwise>
                                        <a href="${pageContext.request.contextPath}/BookingServlet?action=form&room_id=${room.roomId}&from=room_details" class="btn btn-primary-roomsync">
                                            <i class="bi bi-calendar-plus me-1"></i> Book This Room
                                        </a>
                                    </c:otherwise>
                                </c:choose>
                            </div>
                        </div>
                    </div>

                    <!-- Right Column: BOOKING Schedule for This Room -->
                    <div class="col-lg-7">
                        <div class="card card-roomsync p-4 h-100">
                            <div class="d-flex justify-content-between align-items-center mb-3">
                                <div>
                                    <h5 class="fw-bold mb-0">Booked Time Slots</h5>
                                    <small class="text-muted">Existing reservations for ${room.roomName}</small>
                                </div>
                                <span class="badge bg-light text-dark border">Library Hours: 08:00 AM - 06:00 PM</span>
                            </div>

                            <div class="table-responsive">
                                <table class="table table-hover align-middle mb-0">
                                    <thead class="table-light">
                                        <tr>
                                            <th>Booking Date</th>
                                            <th>Start Time</th>
                                            <th>End Time</th>
                                            <th>Booking Status</th>
                                        </tr>
                                    </thead>
                                    <tbody>
                                        <c:choose>
                                            <c:when test="${not empty roomBookings}">
                                                <c:forEach var="b" items="${roomBookings}">
                                                    <tr>
                                                        <td class="fw-medium">${b.bookingDate}</td>
                                                        <td>${b.startTime}</td>
                                                        <td>${b.endTime}</td>
                                                        <td>
                                                            <span class="badge badge-confirmed px-2 py-1 rounded-pill">${b.bookingStatus}</span>
                                                        </td>
                                                    </tr>
                                                </c:forEach>
                                            </c:when>
                                            <c:otherwise>
                                                <tr>
                                                    <td colspan="4" class="text-center text-muted py-4">
                                                        No active reservations for this room yet. All time slots are open!
                                                    </td>
                                                </tr>
                                            </c:otherwise>
                                        </c:choose>
                                    </tbody>
                                </table>
                            </div>

                            <div class="alert alert-light border small mt-4 mb-0">
                                <i class="bi bi-clock text-primary me-1"></i>
                                Any time slot outside the confirmed schedule above is open for booking.
                            </div>
                        </div>
                    </div>
                </div>

            </main>

            <!-- FOOTER -->
            <footer class="py-3 text-center">
                <div class="container">
                    <span>&copy; 2026 RoomSync - Library Space Reservation and Management System</span>
                </div>
            </footer>
        </div>
    </div>

    <!-- SCRIPT JAVASCRIPT -->
    <script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/js/bootstrap.bundle.min.js"></script>
    <script src="${pageContext.request.contextPath}/assets/js/components.js"></script>
    <script src="${pageContext.request.contextPath}/assets/js/script.js"></script>
</body>
</html>