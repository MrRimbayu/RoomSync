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
    <title>Student Dashboard - RoomSync</title>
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
                    <h5 class="fw-bold mb-0">Student Dashboard</h5>
                </div>
                <div class="d-flex align-items-center gap-2">
                    <span class="badge bg-primary-subtle text-primary px-3 py-2 rounded-pill">
                        <i class="bi bi-person-circle me-1"></i> ${sessionScope.currentUser.fullName}
                    </span>
                </div>
            </header>

            <!-- Page Body -->
            <main class="container-fluid p-4">
                
                <!-- Welcome Banner -->
                <div class="d-flex flex-column flex-md-row justify-content-between align-items-md-center mb-4 gap-3">
                    <div>
                        <h3 class="fw-bold mb-1">Welcome back, ${sessionScope.currentUser.fullName}</h3>
                        <p class="text-muted mb-0">Library Space Discussion Room &amp; Presentation Lab Portal</p>
                    </div>
                </div>

                <!-- Summary Cards Row -->
                <div class="row g-4 mb-4">
                    <!-- Card 1: Weekly Quota Enforcement -->
                    <div class="col-md-4">
                        <div class="card card-roomsync p-3 h-100">
                            <div class="d-flex align-items-center justify-content-between mb-2">
                                <span class="text-muted fw-medium">Weekly Booking Quota</span>
                                <div class="stat-icon bg-primary bg-opacity-10 text-primary">
                                    <i class="bi bi-hourglass-split"></i>
                                </div>
                            </div>
                            <h3 class="fw-bold mb-1">${usedHours != null ? usedHours : '0.0'} <span class="fs-6 fw-normal text-muted">/ 6.0 hrs used</span></h3>
                            <div class="progress mt-2" style="height: 8px;">
                                <div class="progress-bar bg-primary" role="progressbar" style="width: ${quotaPercent != null ? quotaPercent : 0}%;"></div>
                            </div>
                            <small class="text-success mt-2 d-block">
                                <i class="bi bi-check-circle me-1"></i>${remainingHours != null ? remainingHours : '6.0'} hours remaining for this week
                            </small>
                        </div>
                    </div>

                    <!-- Card 2: Active Reservations -->
                    <div class="col-md-4">
                        <div class="card card-roomsync p-3 h-100">
                            <div class="d-flex align-items-center justify-content-between mb-2">
                                <span class="text-muted fw-medium">Active Reservations</span>
                                <div class="stat-icon bg-success bg-opacity-10 text-success">
                                    <i class="bi bi-calendar-check"></i>
                                </div>
                            </div>
                            <h3 class="fw-bold mb-1">${activeCount != null ? activeCount : 0} <span class="fs-6 fw-normal text-muted">bookings</span></h3>
                            <small class="text-muted mt-2 d-block">
                                <c:choose>
                                    <c:when test="${not empty nextBooking}">
                                        Next: <strong>${nextBooking.roomName}</strong> (${nextBooking.bookingDate}, ${nextBooking.startTime})
                                    </c:when>
                                    <c:otherwise>
                                        No upcoming confirmed reservations
                                    </c:otherwise>
                                </c:choose>
                            </small>
                        </div>
                    </div>

                    <!-- Card 3: Available Study Spaces -->
                    <div class="col-md-4">
                        <div class="card card-roomsync p-3 h-100">
                            <div class="d-flex align-items-center justify-content-between mb-2">
                                <span class="text-muted fw-medium">Available Rooms Today</span>
                                <div class="stat-icon bg-info bg-opacity-10 text-info">
                                    <i class="bi bi-door-open"></i>
                                </div>
                            </div>
                            <h3 class="fw-bold mb-1">${availableRoomsCount != null ? availableRoomsCount : 0} <span class="fs-6 fw-normal text-muted">/ ${totalRoomsCount != null ? totalRoomsCount : 0} rooms</span></h3>
                            <a href="${pageContext.request.contextPath}/RoomServlet?action=list" class="small text-decoration-none mt-2 d-inline-block">
                                Browse available rooms <i class="bi bi-arrow-right"></i>
                            </a>
                        </div>
                    </div>
                </div>

                <!-- Quick Action Cards -->
                <div class="row g-3 mb-4">
                    <div class="col-6 col-md-3">
                        <a href="${pageContext.request.contextPath}/RoomServlet?action=list" class="text-decoration-none">
                            <div class="card card-roomsync card-hover p-3 text-center h-100">
                                <i class="bi bi-grid-3x3-gap fs-3 text-primary mb-2"></i>
                                <h6 class="fw-bold text-dark mb-1">View Rooms</h6>
                                <small class="text-muted">Check capacity &amp; status</small>
                            </div>
                        </a>
                    </div>
                    <div class="col-6 col-md-3">
                        <a href="${pageContext.request.contextPath}/BookingServlet?action=form&from=student_dashboard" class="text-decoration-none">
                            <div class="card card-roomsync card-hover p-3 text-center h-100">
                                <i class="bi bi-calendar-plus fs-3 text-success mb-2"></i>
                                <h6 class="fw-bold text-dark mb-1">Create Booking</h6>
                                <small class="text-muted">Reserve a study slot</small>
                            </div>
                        </a>
                    </div>
                    <div class="col-6 col-md-3">
                        <a href="${pageContext.request.contextPath}/BookingServlet?action=my" class="text-decoration-none">
                            <div class="card card-roomsync card-hover p-3 text-center h-100">
                                <i class="bi bi-journal-text fs-3 text-info mb-2"></i>
                                <h6 class="fw-bold text-dark mb-1">View Bookings</h6>
                                <small class="text-muted">Manage your schedule</small>
                            </div>
                        </a>
                    </div>
                    <div class="col-6 col-md-3">
                        <a href="${pageContext.request.contextPath}/BookingServlet?action=my" class="text-decoration-none">
                            <div class="card card-roomsync card-hover p-3 text-center h-100">
                                <i class="bi bi-calendar-x fs-3 text-danger mb-2"></i>
                                <h6 class="fw-bold text-dark mb-1">Cancel Booking</h6>
                                <small class="text-muted">Release unused quota</small>
                            </div>
                        </a>
                    </div>
                </div>

                <!-- Upcoming Reservations Table -->
                <div class="card card-roomsync p-4">
                    <div class="d-flex justify-content-between align-items-center mb-3">
                        <div>
                            <h5 class="fw-bold mb-0">Upcoming Reservations</h5>
                            <small class="text-muted">Your scheduled library room sessions from database</small>
                        </div>
                        <a href="${pageContext.request.contextPath}/BookingServlet?action=my" class="btn btn-sm btn-outline-secondary">Manage All</a>
                    </div>
                    
                    <div class="table-responsive">
                        <table class="table table-hover align-middle mb-0">
                            <thead class="table-light">
                                <tr>
                                    <th>Room Name</th>
                                    <th>Date</th>
                                    <th>Time Slot</th>
                                    <th>Pax</th>
                                    <th>Status</th>
                                    <th class="text-end">Actions</th>
                                </tr>
                            </thead>
                            <tbody>
                                <c:choose>
                                    <c:when test="${not empty bookingList}">
                                        <c:forEach var="b" items="${bookingList}">
                                            <tr>
                                                <td class="fw-semibold">${b.roomName}</td>
                                                <td>${b.bookingDate}</td>
                                                <td>${b.startTime} - ${b.endTime}</td>
                                                <td>${b.pax} Students</td>
                                                <td>
                                                    <c:choose>
                                                        <c:when test="${b.bookingStatus == 'CANCELLED'}">
                                                            <span class="badge bg-secondary-subtle text-secondary px-2 py-1 rounded-pill">Cancelled</span>
                                                        </c:when>
                                                        <c:otherwise>
                                                            <span class="badge badge-confirmed px-2 py-1 rounded-pill">${b.bookingStatus}</span>
                                                        </c:otherwise>
                                                    </c:choose>
                                                </td>
                                                <td class="text-end">
                                                    <a href="${pageContext.request.contextPath}/RoomServlet?action=details&room_id=${b.roomId}" class="btn btn-sm btn-light border me-1">Details</a>
                                                    <c:if test="${b.bookingStatus == 'CONFIRMED'}">
                                                        <a href="${pageContext.request.contextPath}/BookingServlet?action=cancel&bookingId=${b.bookingId}" 
                                                           class="btn btn-sm btn-outline-danger"
                                                           onclick="return confirm('Cancel this reservation?');">Cancel</a>
                                                    </c:if>
                                                </td>
                                            </tr>
                                        </c:forEach>
                                    </c:when>
                                    <c:otherwise>
                                        <tr>
                                            <td colspan="6" class="text-center text-muted py-4">
                                                No reservations found in database. Click <strong>Create Booking</strong> to reserve a room.
                                            </td>
                                        </tr>
                                    </c:otherwise>
                                </c:choose>
                            </tbody>
                        </table>
                    </div>
                </div>

            </main>

            <!-- Shared Footer -->
            <footer class="py-3 text-center">
                <div class="container">
                    <span>&copy; 2026 RoomSync - Library Space Reservation and Management System</span>
                </div>
            </footer>
        </div>
    </div>

    <!-- JAVASCRIPT SCRIPTS -->
    <script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/js/bootstrap.bundle.min.js"></script>
    <script src="${pageContext.request.contextPath}/assets/js/components.js"></script>
    <script src="${pageContext.request.contextPath}/assets/js/script.js"></script>
    
</body>
</html>