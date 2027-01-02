<%
    response.setHeader("Cache-Control", "no-cache, no-store, must-revalidate"); // HTTP 1.1
    response.setHeader("Pragma", "no-cache"); // HTTP 1.0
    response.setDateHeader("Expires", 0); // Proxies
%>
<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%@taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core"%>
<%@taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt"%>
<%@taglib prefix="fn" uri="http://java.sun.com/jsp/jstl/functions"%>
<c:if test="${empty sessionScope.currentUser}">
    <c:redirect url="/login.jsp"/>
</c:if>
<!DOCTYPE html>
<html lang="en">
<head>
    <title>Book a Room - RoomSync</title>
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

        <!-- MAIN CONTENT AREA -->
        <div class="main-content">

            <!-- Topbar with Collapsible Toggle Button -->
            <header class="topbar">
                <div class="d-flex align-items-center gap-3">
                    <button class="btn btn-light border" id="sidebarToggle" title="Toggle Sidebar" type="button">
                        <i class="bi bi-list"></i>
                    </button>
                    <h5 class="fw-bold mb-0">Book a Room</h5>
                </div>
                <div class="d-flex align-items-center gap-2">
                    <span class="badge bg-primary-subtle text-primary px-3 py-2 rounded-pill" id="topbarUserBadge">
                        <i class="bi bi-person-circle me-1"></i> ${sessionScope.currentUser.fullName}
                    </span>
                </div>
            </header>

            <!-- Page Body -->
            <main class="container-fluid p-4">

                <!-- Back Navigation -->
                <div class="mb-3">
                    <a href="${pageContext.request.contextPath}/RoomServlet?action=list" class="text-decoration-none text-muted small">
                        <i class="bi bi-arrow-left me-1"></i> Back to Browse Rooms
                    </a>
                </div>

                <!-- Error Message from Servlet -->
                <c:set var="displayError" value="${not empty errorMessage ? errorMessage : error}"/>
                <c:if test="${not empty displayError}">
                    <div class="alert alert-danger py-2 small" role="alert">
                        <i class="bi bi-exclamation-circle me-1"></i><c:out value="${displayError}"/>
                    </div>
                </c:if>

                <!-- Page Header & Quota Indicator -->
                <div class="d-flex flex-column flex-md-row justify-content-between align-items-md-center mb-4 gap-3">
                    <div>
                        <h3 class="fw-bold mb-1">Room Reservation Form</h3>
                        <p class="text-muted mb-0">Complete the details below to reserve your library study space.</p>
                    </div>
                    <div class="bg-white border rounded-3 px-3 py-2 small">
                        <span class="text-muted">Remaining Weekly Quota:</span>
                        <strong class="text-primary ms-1">
                            <c:choose>
                                <c:when test="${remainingQuota != null}">
                                    <fmt:formatNumber value="${remainingQuota}" minFractionDigits="1" maxFractionDigits="1"/>
                                </c:when>
                                <c:when test="${remainingHours != null}">
                                    <fmt:formatNumber value="${remainingHours}" minFractionDigits="1" maxFractionDigits="1"/>
                                </c:when>
                                <c:otherwise>6.0</c:otherwise>
                            </c:choose>
                            / <fmt:formatNumber value="${weeklyLimit != null ? weeklyLimit : 6.0}" minFractionDigits="1" maxFractionDigits="1"/> hrs
                        </strong>
                    </div>
                </div>

                <div class="row g-4">
                    <!-- Left Column: Reservation Form -->
                    <div class="col-lg-8">
                        <div class="card card-roomsync p-4">
                            <h5 class="fw-bold mb-3">Reservation Details</h5>
                            <form action="${pageContext.request.contextPath}/BookingServlet" method="POST" id="bookingForm">
                                <div class="row g-3">
                                    <div class="col-md-6">
                                        <label for="studentName" class="form-label fw-medium small">Student Name</label>
                                        <input type="text" class="form-control bg-light" id="studentName" value="${sessionScope.currentUser.fullName}" readonly>
                                    </div>
                                    <div class="col-md-6">
                                        <!-- Display the derived Student ID from the user's email -->
                                        <label for="studentId" class="form-label fw-medium small">Student ID</label>
                                        <input type="text" class="form-control bg-light" id="studentId"
                                               value="${sessionScope.currentUser.studentId}" readonly>
                                    </div>
                                    <div class="col-md-12">
                                        <label for="roomSelect" class="form-label fw-medium small">Select Study Space</label>
                                        <select class="form-select" id="roomSelect" name="roomId" required>
                                            <option value="" disabled ${empty selectedRoomId ? 'selected' : ''}>Choose a room...</option>
                                            <c:forEach var="r" items="${roomList}">
                                                <c:if test="${r.roomStatus != 'MAINTENANCE'}">
                                                    <option value="${r.roomId}"
                                                            data-room-name="${r.roomName}"
                                                            data-capacity="${r.capacity}"
                                                            data-facilities="${r.facilities}"
                                                            data-status="${r.roomStatus}"
                                                            ${selectedRoomId == r.roomId ? 'selected' : ''}>
                                                        ${r.roomName} (Max ${r.capacity} Students - ${r.roomStatus})
                                                    </option>
                                                </c:if>
                                            </c:forEach>
                                        </select>
                                    </div>
                                    <div class="col-md-4">
                                        <label for="bookingDate" class="form-label fw-medium small">Reservation Date</label>
                                        <input type="date" id="bookingDate" name="bookingDate" class="form-control" required>
                                    </div>
                                    <div class="col-md-4">
                                    <label for="startTime" class="form-label fw-medium small">Start Time</label>
                                        <select class="form-select" id="startTime" name="startTime" required>
                                            <option value="" selected disabled>Choose timeslot...</option>
                                            <option value="08:00:00" data-hour="8">08:00 AM</option>
                                            <option value="09:00:00" data-hour="9">09:00 AM</option>
                                            <option value="10:00:00" data-hour="10">10:00 AM</option>
                                            <option value="11:00:00" data-hour="11">11:00 AM</option>
                                            <option value="12:00:00" data-hour="12">12:00 PM</option>
                                            <option value="13:00:00" data-hour="13">01:00 PM</option>
                                            <option value="14:00:00" data-hour="14">02:00 PM</option>
                                            <option value="15:00:00" data-hour="15">03:00 PM</option>
                                            <option value="16:00:00" data-hour="16">04:00 PM</option>
                                        </select>
                                    </div>
                                    <div class="col-md-4">
                                        <label for="duration" class="form-label fw-medium small">Duration</label>
                                        <select class="form-select" id="duration" name="duration" required>
                                            <option value="1">1.0 Hour</option>
                                            <option value="2" selected>2.0 Hours</option>
                                            <option value="3">3.0 Hours</option>
                                            <option value="4">4.0 Hours</option>
                                        </select>
                                    </div>
                                    <div class="col-md-4">
                                        <label for="pax" class="form-label fw-medium small">Number of Attendees</label>
                                        <input type="number" class="form-control" id="pax" name="pax" min="1" max="30" placeholder="e.g. 4" required>
                                    </div>
                                    <div class="col-md-8">
                                        <label for="purpose" class="form-label fw-medium small">Purpose of Booking</label>
                                        <input type="text" class="form-control" id="purpose" name="purpose" placeholder="e.g. CSC584 Group Project Discussion" required>
                                    </div>
                                </div>

                                <hr class="my-4">

                                <div class="d-flex justify-content-end gap-2">
                                    <a href="${pageContext.request.contextPath}/RoomServlet?action=list" class="btn btn-light border">Cancel</a>
                                    <button type="submit" class="btn btn-primary-roomsync"
                                            <c:if test="${(remainingQuota != null && remainingQuota <= 0) || (remainingHours != null && remainingHours <= 0)}">disabled</c:if>>
                                        <i class="bi bi-check-circle me-1"></i> Confirm Booking
                                    </button>
                                </div>
                            </form>
                        </div>
                    </div>

                    <!-- Right Column: Selected Room Summary & Rules -->
                    <div class="col-lg-4">
                        <div class="card card-roomsync p-4 mb-3">
                            <div class="d-flex justify-content-between align-items-start mb-3">
                                <div class="stat-icon bg-primary bg-opacity-10 text-primary">
                                    <i class="bi bi-people-fill"></i>
                                </div>
                                <span class="badge badge-available px-3 py-2 rounded-pill" id="summaryStatusBadge">Ready to Book</span>
                            </div>
                            <h5 class="fw-bold mb-1" id="summaryRoomTitle">Select a Study Room</h5>
                            <p class="text-muted small mb-3" id="summaryRoomMeta">
                                Choose a room from the dropdown to view its capacity and facilities.
                            </p>
                            <div class="p-3 bg-light rounded-3 small mb-0" id="summaryFacilities">
                                Facilities will appear here when a room is selected.
                            </div>
                        </div>

                        <div class="alert alert-info border-0 small mb-0">
                            <i class="bi bi-info-circle-fill me-2"></i>
                            <strong>Reminder:</strong> Please check in at the library counter within 15 minutes of your start time to avoid automatic cancellation.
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

    <!-- JAVASCRIPT SCRIPTS -->
    <script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/js/bootstrap.bundle.min.js"></script>
    <script src="${pageContext.request.contextPath}/assets/js/components.js"></script>
    <script src="${pageContext.request.contextPath}/assets/js/script.js"></script>
</body>
</html>