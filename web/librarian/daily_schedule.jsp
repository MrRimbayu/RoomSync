<%
    response.setHeader("Cache-Control", "no-cache, no-store, must-revalidate"); // HTTP 1.1
    response.setHeader("Pragma", "no-cache"); // HTTP 1.0
    response.setDateHeader("Expires", 0); // Proxies
%>
<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%@taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core"%>
<c:if test="${empty sessionScope.currentUser || sessionScope.currentUser.role ne 'LIBRARIAN'}">
    <c:redirect url="/login.jsp"/>
</c:if>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Daily Booking Schedule - RoomSync</title>
    <link rel="icon" type="image/svg+xml" href="data:image/svg+xml,<svg xmlns='http://www.w3.org/2000/svg' viewBox='0 0 16 16' fill='%230d6efd'><path d='M1.5 15a.5.5 0 0 0 0 1h13a.5.5 0 0 0 0-1H13V2.5A1.5 1.5 0 0 0 11.5 1H11V.5a.5.5 0 0 0-.57-.495l-7 1A.5.5 0 0 0 3 1.5V15zM11 2h.5a.5.5 0 0 1 .5.5V15h-1zm-2.5 8c-.276 0-.5-.448-.5-1s.224-1 .5-1 .5.448.5 1-.224 1-.5 1'/></svg>">

    <!-- Bootstrap 5 CSS & Bootstrap Icons -->
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/css/bootstrap.min.css" rel="stylesheet">
    <link href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.3/font/bootstrap-icons.min.css" rel="stylesheet">

    <!-- RoomSync Global Stylesheet -->
    <link rel="stylesheet" href="${pageContext.request.contextPath}/assets/css/style.css">
</head>
<body>

<div class="wrapper">
    <aside class="sidebar" id="sidebar"></aside>

    <!-- ==================== MAIN CONTENT ==================== -->
    <div class="main-content" id="mainContent">
        <!-- Topbar -->
        <header class="topbar">
            <div class="d-flex align-items-center gap-3">
                <button class="btn btn-outline-secondary btn-sm" id="sidebarToggle" type="button" aria-label="Toggle Sidebar">
                    <i class="bi bi-list fs-5"></i>
                </button>
                <div>
                    <h5 class="mb-0 fw-bold">Daily Booking Schedule</h5>
                    <small class="text-muted">View all room reservations and hourly availability by date</small>
                </div>
            </div>

            <div class="d-flex align-items-center gap-2">
                <a href="${pageContext.request.contextPath}/librarian/librarian_dashboard.jsp" class="btn btn-outline-secondary btn-sm">
                    <i class="bi bi-arrow-left me-1"></i> Dashboard
                </a>
            </div>
        </header>

        <!-- Page Body -->
        <main class="container-fluid p-4">
            <!-- Date Filter & Legend Bar -->
            <div class="card-roomsync p-3 mb-4">
                <div class="row g-3 align-items-center justify-content-between">
                    <!-- Date Controls -->
                    <div class="col-12 col-lg-7">
                        <div class="d-flex flex-wrap align-items-center gap-2">
                            <button type="button" id="todayBtn" class="btn btn-outline-dark btn-sm fw-semibold">
                                Today
                            </button>
                            <div class="btn-group btn-group-sm" role="group">
                                <button type="button" id="prevDateBtn" class="btn btn-outline-secondary" title="Previous Day">
                                    <i class="bi bi-chevron-left"></i>
                                </button>
                                <button type="button" id="nextDateBtn" class="btn btn-outline-secondary" title="Next Day">
                                    <i class="bi bi-chevron-right"></i>
                                </button>
                            </div>
                            <input type="date" id="scheduleDateInput" class="form-control form-control-sm" style="width: 165px;">
                            <span class="badge bg-light text-dark border py-2 px-3 ms-md-1" id="formattedDateLabel"></span>
                        </div>
                    </div>

                    <!-- Legend -->
                    <div class="col-12 col-lg-5">
                        <div class="d-flex flex-wrap align-items-center justify-content-lg-end gap-3 small">
                            <span class="d-flex align-items-center gap-1">
                                <span class="legend-swatch slot-available"></span> Available
                            </span>
                            <span class="d-flex align-items-center gap-1">
                                <span class="legend-swatch slot-booked"></span> Booked
                            </span>
                            <span class="d-flex align-items-center gap-1">
                                <span class="legend-swatch slot-completed"></span> Completed
                            </span>
                            <span class="d-flex align-items-center gap-1">
                                <span class="legend-swatch slot-cancelled"></span> Cancelled
                            </span>
                            <span class="d-flex align-items-center gap-1">
                                <span class="legend-swatch slot-unavailable"></span> Maintenance
                            </span>
                        </div>
                    </div>
                </div>
            </div>

            <!-- Visual Hourly Room Timeline Grid -->
            <div class="card-roomsync p-3 mb-4">
                <div class="d-flex flex-wrap justify-content-between align-items-center gap-2 mb-3">
                    <div class="input-group input-group-sm" style="max-width: 280px;">
                        <span class="input-group-text bg-light border-end-0 text-muted">
                            <i class="bi bi-search"></i>
                        </span>
                        <input type="text" id="timelineRoomSearch" class="form-control border-start-0 bg-light" placeholder="Search room name...">
                    </div>
                    <small class="text-muted">
                        <i class="bi bi-info-circle me-1"></i> Click on any colored booking block to view details
                    </small>
                </div>

                <div class="table-responsive rounded-3 border">
                    <table class="timeline-table w-100 mb-0">
                        <thead>
                            <tr>
                                <th class="room-col">Room / Capacity</th>
                                <th>08:00 AM</th>
                                <th>09:00 AM</th>
                                <th>10:00 AM</th>
                                <th>11:00 AM</th>
                                <th>12:00 PM</th>
                                <th>01:00 PM</th>
                                <th>02:00 PM</th>
                                <th>03:00 PM</th>
                                <th>04:00 PM</th>
                                <th>05:00 PM</th>
                                <th>06:00 PM</th>
                            </tr>
                        </thead>
                        <tbody id="timelineBody">
                            <!-- Dynamically generated by script.js. -->
                        </tbody>
                    </table>
                </div>
            </div>

            <!-- Detailed Booking Schedule List Table -->
            <div class="card-roomsync p-4">
                <div class="d-flex flex-wrap justify-content-between align-items-center gap-2 mb-3">
                    <div>
                        <h6 class="fw-bold mb-0">Scheduled Bookings List</h6>
                        <small class="text-muted">Complete booking records for the selected date</small>
                    </div>
                    <span class="badge badge-confirmed rounded-pill px-3 py-2" id="totalBookingsCount">
                        0 Bookings Found
                    </span>
                </div>

                <div class="table-responsive">
                    <table class="table table-hover align-middle mb-0">
                        <thead class="table-light">
                            <tr class="small text-muted">
                                <th>Booking ID</th>
                                <th>Student Name</th>
                                <th>Room Name</th>
                                <th>Booking Date</th>
                                <th>Start &amp; End Time</th>
                                <th>Booking Status</th>
                                <th class="text-end">Action</th>
                            </tr>
                        </thead>
                        <tbody id="bookingTableBody" class="small">
                            <!-- Dynamically generated by script.js. -->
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

<!-- ==================== VIEW DETAILS MODAL ==================== -->
<div class="modal fade" id="bookingDetailsModal" tabindex="-1" aria-labelledby="bookingDetailsModalLabel" aria-hidden="true">
    <div class="modal-dialog modal-dialog-centered">
        <div class="modal-content">
            <div class="modal-header">
                <div>
                    <h5 class="modal-title fw-bold mb-1" id="bookingDetailsModalLabel">
                        <i class="bi bi-calendar2-check me-2 text-primary"></i>Booking Details
                    </h5>
                    <small id="modalBookingSubtitle">Reservation Information</small>
                </div>
                <button type="button" class="btn-close" data-bs-dismiss="modal" aria-label="Close"></button>
            </div>
            <div class="modal-body">
                <div class="booking-reference">
                    <div>
                        <span class="booking-reference-label">Booking Reference</span>
                        <span class="booking-reference-id" id="modalBookingId">-</span>
                    </div>
                    <div class="text-end">
                        <span class="booking-reference-label">Current Status</span>
                        <span id="modalBookingStatus" class="badge rounded-pill booking-status px-3 py-2">-</span>
                    </div>
                </div>
                <div class="detail-grid">
                    <div class="detail-item">
                        <span class="detail-label"><i class="bi bi-person"></i>Student Name</span>
                        <span class="detail-value" id="modalStudentName">-</span>
                    </div>
                    <div class="detail-item">
                        <span class="detail-label"><i class="bi bi-card-text"></i>User ID</span>
                        <span class="detail-value" id="modalStudentId">-</span>
                    </div>
                    <div class="detail-item">
                        <span class="detail-label"><i class="bi bi-door-open"></i>Room</span>
                        <span class="detail-value" id="modalRoomName">-</span>
                    </div>
                    <div class="detail-item">
                        <span class="detail-label"><i class="bi bi-calendar3"></i>Booking Date</span>
                        <span class="detail-value" id="modalBookingDate">-</span>
                    </div>
                    <div class="detail-item" style="grid-column: 1 / -1;">
                        <span class="detail-label"><i class="bi bi-clock"></i>Time Slot</span>
                        <span class="detail-value" id="modalTimeSlot">-</span>
                    </div>
                </div>
                <div class="purpose-panel">
                    <span class="detail-label"><i class="bi bi-chat-left-text"></i>Booking Purpose / Notes</span>
                    <span class="detail-value" id="modalPurpose">-</span>
                </div>
            </div>
            <div class="modal-footer">
                <button type="button" class="btn btn-outline-secondary btn-sm" data-bs-dismiss="modal">Close</button>
            </div>
        </div>
    </div>
</div>

<!-- Bootstrap JS & Custom Script -->
<script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/js/bootstrap.bundle.min.js"></script>
<script src="${pageContext.request.contextPath}/assets/js/sidebar_librarian.js"></script>

<script>
    window.ROOMSYNC_DATA = {
        rooms: [
            <c:forEach var="r" items="${roomList}" varStatus="st">
            { id: ${r.roomId}, name: "<c:out value='${r.roomName}'/>", capacity: ${r.capacity}, status: "<c:out value='${r.roomStatus}'/>" }${!st.last ? ',' : ''}
            </c:forEach>
        ],
        bookings: [
            <c:forEach var="b" items="${bookingList}" varStatus="st">
            {
                id: ${b.bookingId},
                userId: "<c:out value='${b.userId}'/>",
                studentName: "<c:out value='${b.userName}'/>",
                roomId: ${b.roomId},
                roomName: "<c:out value='${b.roomName}'/>",
                date: "${b.bookingDate}",
                startTime: "${b.startTime}",
                endTime: "${b.endTime}",
                pax: ${b.pax},
                purpose: `<c:out value='${b.purpose}'/>`,
                status: "${b.bookingStatus}"
            }${!st.last ? ',' : ''}
            </c:forEach>
        ]
    };
</script>
<script src="${pageContext.request.contextPath}/assets/js/script.js"></script>
</body>
</html>
