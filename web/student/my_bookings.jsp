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
    <title>My Bookings - RoomSync</title>
    <link rel="icon" type="image/svg+xml" href="data:image/svg+xml,<svg xmlns='http://www.w3.org/2000/svg' viewBox='0 0 16 16' fill='%230d6efd'><path d='M1.5 15a.5.5 0 0 0 0 1h13a.5.5 0 0 0 0-1H13V2.5A1.5 1.5 0 0 0 11.5 1H11V.5a.5.5 0 0 0-.57-.495l-7 1A.5.5 0 0 0 3 1.5V15zM11 2h.5a.5.5 0 0 1 .5.5V15h-1zm-2.5 8c-.276 0-.5-.448-.5-1s.224-1 .5-1 .5.448.5 1-.224 1-.5 1'/></svg>">
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/css/bootstrap.min.css" rel="stylesheet">
    <link href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.3/font/bootstrap-icons.min.css" rel="stylesheet">
    <link rel="stylesheet" href="${pageContext.request.contextPath}/assets/css/style.css">
</head>
<body>

    <!-- MAIN WRAPPER -->
    <div class="wrapper">
        
        <!-- SIDEBAR (from components.js) -->
        <div id="sidebarContainer"></div>

        <!-- MAIN CONTENT AREA -->
        <div class="main-content">
            
            <!-- Topbar with Collapsible Toggle Button -->
            <header class="topbar">
                <div class="d-flex align-items-center gap-3">
                    <button class="btn btn-light border" id="sidebarToggle" title="Toggle Sidebar">
                        <i class="bi bi-list"></i>
                    </button>
                    <h5 class="fw-bold mb-0">My Bookings Management</h5>
                </div>
                <div class="d-flex align-items-center gap-2">
                    <span class="badge bg-primary-subtle text-primary px-3 py-2 rounded-pill">
                        <i class="bi bi-person-circle me-1"></i> ${sessionScope.currentUser.fullName}
                    </span>
                </div>
            </header>

            <!-- MY BOOKINGS CONTENT -->
            <main class="container py-4 flex-grow-1">
                
                <!-- Status Alerts from Servlet -->
                <c:if test="${param.status == 'booked'}">
                    <div class="alert alert-success alert-dismissible fade show small" role="alert">
                        <i class="bi bi-check-circle me-1"></i> Your room reservation has been confirmed and saved!
                        <button type="button" class="btn-close" data-bs-dismiss="alert"></button>
                    </div>
                </c:if>
                <c:if test="${param.status == 'cancelled'}">
                    <div class="alert alert-info alert-dismissible fade show small" role="alert">
                        <i class="bi bi-info-circle me-1"></i> Your booking has been cancelled and weekly quota released.
                        <button type="button" class="btn-close" data-bs-dismiss="alert"></button>
                    </div>
                </c:if>

                <!-- Page Header, Quota Indicator & New Booking Button -->
                <div class="d-flex flex-column flex-md-row justify-content-between align-items-md-center gap-3 mb-4">
                    <div>
                        <h3 class="fw-bold mb-1 text-dark">My Bookings</h3>
                        <p class="text-muted small mb-0">View your previous and current room bookings.</p>
                    </div>
                    <div class="d-flex flex-wrap align-items-center gap-2">
                        <div class="bg-white border rounded-3 px-3 py-2 small">
                            <span class="text-muted">Remaining Weekly Quota:</span>
                            <strong class="text-primary ms-1">${remainingHours != null ? remainingHours : '6.0'} / 6.0 hrs</strong>
                        </div>
                        <a href="${pageContext.request.contextPath}/BookingServlet?action=form" class="btn btn-primary-roomsync">
                            <i class="bi bi-plus-lg me-1"></i> New Booking
                        </a>
                    </div>
                </div>

                <!-- Booking History Table Card -->
                <div class="card card-roomsync p-4">
                    <h5 class="fw-bold mb-3 text-dark">Booking History</h5>

                    <div class="table-responsive">
                        <table class="table table-hover align-middle mb-0" id="bookingTable">
                            <thead class="table-light">
                                <tr>
                                    <th>No.</th>
                                    <th>Room Name</th>
                                    <th>Booking Date</th>
                                    <th>Start Time</th>
                                    <th>End Time</th>
                                    <th>Pax</th>
                                    <th>Purpose</th>
                                    <th>Status</th>
                                    <th class="text-end">Action</th>
                                </tr>
                            </thead>
                            <tbody>
                                <c:choose>
                                    <c:when test="${not empty bookingList}">
                                        <c:forEach var="b" items="${bookingList}" varStatus="loop">
                                            <tr>
                                                <td>${loop.count}</td>
                                                <td class="fw-semibold">${b.roomName}</td>
                                                <td>${b.bookingDate}</td>
                                                <td>${b.startTime}</td>
                                                <td>${b.endTime}</td>
                                                <td>${b.pax}</td>
                                                <td>${b.purpose}</td>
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
                                                    <c:choose>
                                                        <c:when test="${b.bookingStatus == 'CONFIRMED'}">
                                                            <a href="${pageContext.request.contextPath}/BookingServlet?action=cancel&bookingId=${b.bookingId}" 
                                                               class="btn btn-sm btn-outline-danger"
                                                               onclick="return confirm('Are you sure you want to cancel this booking?');">
                                                                <i class="bi bi-x-circle me-1"></i> Cancel
                                                            </a>
                                                        </c:when>
                                                        <c:otherwise>
                                                            <span class="text-muted small">-</span>
                                                        </c:otherwise>
                                                    </c:choose>
                                                </td>
                                            </tr>
                                        </c:forEach>
                                    </c:when>
                                    <c:otherwise>
                                        <tr>
                                            <td colspan="9" class="text-center text-muted py-4">
                                                You have no room bookings yet. Click <strong>New Booking</strong> to reserve a study space.
                                            </td>
                                        </tr>
                                    </c:otherwise>
                                </c:choose>
                            </tbody>
                        </table>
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

    <!-- JAVASCRIPT SCRIPTS -->
    <script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/js/bootstrap.bundle.min.js"></script>
    <script src="${pageContext.request.contextPath}/assets/js/components.js"></script>
    <script src="${pageContext.request.contextPath}/assets/js/script.js"></script>
</body>
</html>