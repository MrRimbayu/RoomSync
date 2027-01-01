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
    <title>RoomSync - Booking Confirmation</title>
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
                    <h5 class="fw-bold mb-0">Booking Confirmation</h5>
                </div>
                <div class="d-flex align-items-center gap-2">
                    <span class="badge bg-primary-subtle text-primary px-3 py-2 rounded-pill">
                        <i class="bi bi-person-circle me-1"></i> ${sessionScope.currentUser.fullName}
                    </span>
                </div>
            </header>

            <!-- BOOKING CONFIRMATION CONTENT -->
            <main class="container py-4 flex-grow-1">
                <div class="row justify-content-center">
                    <div class="col-md-8 col-lg-7">

                        <!-- Success Alert -->
                        <div class="alert alert-success d-flex align-items-center gap-3 p-3 mb-4 shadow-sm" role="alert">
                            <i class="bi bi-check-circle-fill fs-3 text-success"></i>
                            <div>
                                <h6 class="fw-bold mb-0">Booking Confirmed Successfully!</h6>
                                <small>Your room reservation has been recorded in the database. Please review your details below.</small>
                            </div>
                        </div>

                        <!-- Main Booking Summary Card -->
                        <div class="card card-roomsync p-4 mb-4">
                            <div class="d-flex justify-content-between align-items-center border-bottom pb-3 mb-3">
                                <h5 class="fw-bold mb-0 text-dark">Booking Confirmation</h5>
                                <span class="badge bg-success-subtle text-success border border-success-subtle px-3 py-2 rounded-pill">
                                    <i class="bi bi-check-circle-fill me-1"></i> ${not empty booking.bookingStatus ? booking.bookingStatus : 'CONFIRMED'}
                                </span>
                            </div>

                            <!-- Section 1: Room Information -->
                            <h6 class="text-uppercase text-muted small fw-bold mb-2">Room Information</h6>
                            <div class="bg-light rounded-3 p-3 mb-4">
                                <div class="row g-2 small">
                                    <div class="col-5 text-muted">Room Name:</div>
                                    <div class="col-7 fw-semibold">${not empty room ? room.roomName : '-'}</div>

                                    <div class="col-5 text-muted">Facilities:</div>
                                    <div class="col-7 fw-semibold">${not empty room ? room.facilities : '-'}</div>

                                    <div class="col-5 text-muted">Max Capacity:</div>
                                    <div class="col-7 fw-semibold">${not empty room ? room.capacity : '-'} Students</div>
                                </div>
                            </div>

                            <!-- Section 2: Student Booking Details -->
                            <h6 class="text-uppercase text-muted small fw-bold mb-2">Your Booking Details</h6>
                            <div class="bg-light rounded-3 p-3 mb-4">
                                <div class="row g-2 small">
                                    <div class="col-5 text-muted">Booking Date:</div>
                                    <div class="col-7 fw-semibold">${not empty booking ? booking.bookingDate : '-'}</div>

                                    <div class="col-5 text-muted">Start Time:</div>
                                    <div class="col-7 fw-semibold">${not empty booking ? booking.startTime : '-'}</div>

                                    <div class="col-5 text-muted">End Time:</div>
                                    <div class="col-7 fw-semibold">${not empty booking ? booking.endTime : '-'}</div>

                                    <div class="col-5 text-muted">Number of Students (Pax):</div>
                                    <div class="col-7 fw-semibold">${not empty booking ? booking.pax : '-'} Students</div>

                                    <div class="col-5 text-muted">Purpose:</div>
                                    <div class="col-7 fw-semibold">${not empty booking ? booking.purpose : '-'}</div>
                                </div>
                            </div>

                            <!-- Approval Status Note -->
                            <div class="border-top pt-3 mb-4">
                                <p class="small text-muted mb-0">
                                    <i class="bi bi-info-circle me-1 text-success"></i>
                                    <strong>Booking Status:</strong> Your booking is confirmed and ready for use. Please arrive on time.
                                </p>
                            </div>

                            <!-- Action Buttons -->
                            <div class="d-flex flex-column flex-sm-row justify-content-end gap-2">
                                <a href="${pageContext.request.contextPath}/StudentDashboardServlet" class="btn btn-outline-secondary px-4">Back to Dashboard</a>
                                <a href="${pageContext.request.contextPath}/BookingServlet?action=myBookings" class="btn btn-primary-roomsync px-4">View My Bookings</a>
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

    <!-- JAVASCRIPT SCRIPTS -->
    <script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/js/bootstrap.bundle.min.js"></script>
    <script src="${pageContext.request.contextPath}/assets/js/components.js"></script>
    <script src="${pageContext.request.contextPath}/assets/js/script.js"></script>
</body>
</html>