<%
    response.setHeader("Cache-Control", "no-cache, no-store, must-revalidate"); // HTTP 1.1
    response.setHeader("Pragma", "no-cache"); // HTTP 1.0
    response.setDateHeader("Expires", 0); // Proxies
%>
<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%@taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt"%>
<%@taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core"%>
<%@taglib prefix="fn" uri="http://java.sun.com/jsp/jstl/functions"%>

<c:if test="${empty sessionScope.currentUser || sessionScope.currentUser.role ne 'LIBRARIAN'}">
    <c:redirect url="/login.jsp"/>
</c:if>

<c:if test="${roomList == null && bookingList == null}">
    <c:redirect url="/BookingServlet?action=dashboard"/>
</c:if>

<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">

    <title>Librarian Dashboard - RoomSync</title>
    <link rel="icon" type="image/svg+xml" href="data:image/svg+xml,<svg xmlns='http://www.w3.org/2000/svg' viewBox='0 0 16 16' fill='%230d6efd'><path d='M1.5 15a.5.5 0 0 0 0 1h13a.5.5 0 0 0 0-1H13V2.5A1.5 1.5 0 0 0 11.5 1H11V.5a.5.5 0 0 0-.57-.495l-7 1A.5.5 0 0 0 3 1.5V15zM11 2h.5a.5.5 0 0 1 .5.5V15h-1zm-2.5 8c-.276 0-.5-.448-.5-1s.224-1 .5-1 .5.448.5 1-.224 1-.5 1'/></svg>">

    <!-- Bootstrap CSS & Icons -->
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/css/bootstrap.min.css" rel="stylesheet">
    <link href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.3/font/bootstrap-icons.min.css" rel="stylesheet">

    <!-- RoomSync Stylesheet -->
    <link rel="stylesheet" href="${pageContext.request.contextPath}/assets/css/style.css">
</head>

<body>

<div class="wrapper">

    <aside class="sidebar" id="sidebar"></aside>

    <!-- MAIN CONTENT -->
    <div class="main-content" id="mainContent">

        <!-- TOPBAR -->
        <header class="topbar">

            <div class="d-flex align-items-center gap-3">

                <button class="btn btn-outline-secondary btn-sm"
                        id="sidebarToggle"
                        type="button"
                        aria-label="Toggle Sidebar">

                    <i class="bi bi-list fs-5"></i>

                </button>

                <div>
                    <h5 class="mb-0 fw-bold">Librarian Dashboard</h5>
                    <small class="text-muted">
                        Library Room Management Overview
                    </small>
                </div>

            </div>

            <div class="d-flex align-items-center gap-3">

                <span class="badge bg-light text-dark border px-3 py-2 d-none d-sm-inline-block">

                    <i class="bi bi-person-badge me-1 text-primary"></i>

                    <c:out value="${sessionScope.currentUser.fullName}"
                           default="Librarian"/>

                </span>
            </div>

        </header>

        <!-- PAGE BODY -->
        <main class="container-fluid p-4">

            <!-- WELCOME & QUICK ACTIONS -->
            <div class="d-flex flex-wrap justify-content-between align-items-center gap-2 mb-4">

                <div>

                    <h6 class="fw-semibold mb-0">

                        Welcome back,

                        <c:out value="${sessionScope.currentUser.fullName}"
                               default="Librarian"/>

                    </h6>

                    <small class="text-muted">
                        Here is today's summary of library discussion &amp; study rooms.
                    </small>

                </div>

                <div class="d-flex flex-wrap gap-2">

                    <a href="${pageContext.request.contextPath}/RoomServlet?action=manage"
                       class="btn btn-primary-roomsync btn-sm">

                        <i class="bi bi-building-gear me-1"></i>
                        Manage Rooms

                    </a>

                    <a href="${pageContext.request.contextPath}/BookingServlet?action=schedule"
                       class="btn btn-outline-primary btn-sm rounded-3">

                        <i class="bi bi-calendar3 me-1"></i>
                        Daily Schedule

                    </a>

                    <a href="${pageContext.request.contextPath}/BookingServlet?action=analytics"
                       class="btn btn-outline-secondary btn-sm rounded-3">

                        <i class="bi bi-graph-up me-1"></i>
                        Analytics

                    </a>

                </div>

            </div>

            <!-- ROOM STATISTICS -->
            <c:set var="totalRooms" value="${fn:length(roomList)}"/>
            <c:set var="availableRooms" value="0"/>
            <c:set var="maintenanceRooms" value="0"/>

            <c:forEach var="r" items="${roomList}">

                <c:if test="${r.roomStatus eq 'AVAILABLE'}">
                    <c:set var="availableRooms" value="${availableRooms + 1}"/>
                </c:if>

                <c:if test="${r.roomStatus eq 'MAINTENANCE'}">
                    <c:set var="maintenanceRooms" value="${maintenanceRooms + 1}"/>
                </c:if>

            </c:forEach>

            <!-- SUMMARY CARDS -->
            <div class="row g-3 mb-4">

                <!-- TOTAL ROOMS -->
                <div class="col-12 col-sm-6 col-xl-3">

                    <div class="card-roomsync card-hover p-3 h-100">

                        <div class="d-flex justify-content-between align-items-start">

                            <div>

                                <p class="text-muted small mb-1 fw-medium">
                                    Total Rooms
                                </p>

                                <h3 class="fw-bold mb-1">
                                    ${totalRooms}
                                </h3>

                                <span class="small text-muted">
                                    Library discussion &amp; study rooms
                                </span>

                            </div>

                            <div class="stat-icon bg-primary bg-opacity-10 text-primary">
                                <i class="bi bi-door-closed"></i>
                            </div>

                        </div>

                    </div>

                </div>

                <!-- TOTAL BOOKINGS TODAY -->
                <div class="col-12 col-sm-6 col-xl-3">

                    <div class="card-roomsync card-hover p-3 h-100">

                        <div class="d-flex justify-content-between align-items-start">

                            <div>

                                <p class="text-muted small mb-1 fw-medium">
                                    Total Bookings Today
                                </p>

                                <h3 class="fw-bold mb-1" id="kpiBookingsToday">
                                    ${totalBookingsToday}
                                </h3>

                                <span class="badge badge-confirmed rounded-pill px-2 py-1"
                                      id="kpiTotalBookingsAll">

                                    ${fn:length(bookingList)} Total Records

                                </span>

                            </div>

                            <div class="stat-icon bg-info bg-opacity-10 text-info">
                                <i class="bi bi-calendar2-check"></i>
                            </div>

                        </div>

                    </div>

                </div>

                <!-- AVAILABLE ROOMS -->
                <div class="col-12 col-sm-6 col-xl-3">

                    <div class="card-roomsync card-hover p-3 h-100">

                        <div class="d-flex justify-content-between align-items-start">

                            <div>

                                <p class="text-muted small mb-1 fw-medium">
                                    Available Rooms
                                </p>

                                <h3 class="fw-bold mb-1">
                                    ${availableRooms}
                                </h3>

                                <span class="badge badge-available rounded-pill px-2 py-1">
                                    Ready for booking
                                </span>

                            </div>

                            <div class="stat-icon bg-success bg-opacity-10 text-success">
                                <i class="bi bi-check-circle"></i>
                            </div>

                        </div>

                    </div>

                </div>

                <!-- MAINTENANCE ROOMS -->
                <div class="col-12 col-sm-6 col-xl-3">

                    <div class="card-roomsync card-hover p-3 h-100">

                        <div class="d-flex justify-content-between align-items-start">

                            <div>

                                <p class="text-muted small mb-1 fw-medium">
                                    Rooms Under Maintenance
                                </p>

                                <h3 class="fw-bold mb-1">
                                    ${maintenanceRooms}
                                </h3>

                                <span class="badge badge-maintenance rounded-pill px-2 py-1">
                                    Temporarily closed
                                </span>

                            </div>

                            <div class="stat-icon bg-danger bg-opacity-10 text-danger">
                                <i class="bi bi-tools"></i>
                            </div>

                        </div>

                    </div>

                </div>

            </div>

            <!-- BOOKING STATISTICS & ROOM STATUS -->
            <div class="row g-4">

                <!-- BOOKING STATISTICS CHART -->
                <div class="col-12 col-lg-7">

                    <div class="card-roomsync p-4 h-100">

                        <div class="d-flex justify-content-between align-items-center mb-3">

                            <div>

                                <h6 class="fw-bold mb-0">
                                    Booking Statistics
                                </h6>

                                <small class="text-muted">
                                    Daily room bookings over the past 7 days
                                </small>

                            </div>

                            <a href="${pageContext.request.contextPath}/BookingServlet?action=analytics"
                               class="btn btn-sm btn-outline-primary rounded-3">

                                Full Report
                                <i class="bi bi-arrow-right ms-1"></i>

                            </a>

                        </div>

                        <div style="height: 280px; position: relative;">

                            <canvas id="bookingStatsChart"></canvas>

                        </div>

                    </div>

                </div>

                <!-- ROOM STATUS SNAPSHOT -->
                <div class="col-12 col-lg-5">

                    <div class="card-roomsync p-4 h-100">

                        <div class="d-flex justify-content-between align-items-center mb-3">

                            <div>

                                <h6 class="fw-bold mb-0">
                                    Room Status Snapshot
                                </h6>

                                <small class="text-muted">
                                    Live status of library rooms
                                </small>

                            </div>

                            <a href="${pageContext.request.contextPath}/RoomServlet?action=manage"
                               class="text-decoration-none small fw-semibold">

                                View All

                            </a>

                        </div>

                        <div class="table-responsive">

                            <table class="table table-hover align-middle mb-0">

                                <thead class="table-light">

                                    <tr class="small text-muted">
                                        <th>Room</th>
                                        <th>Capacity</th>
                                        <th>Status</th>
                                    </tr>

                                </thead>

                                <tbody class="small">

                                    <c:choose>

                                        <c:when test="${empty roomList}">

                                            <tr>
                                                <td colspan="3"
                                                    class="text-center text-muted py-4">

                                                    No rooms found in database.

                                                </td>
                                            </tr>

                                        </c:when>

                                        <c:otherwise>

                                            <c:forEach var="r" items="${roomList}" end="5">

                                                <tr>

                                                    <td class="fw-semibold">
                                                        <c:out value="${r.roomName}"/>
                                                    </td>

                                                    <td>
                                                        ${r.capacity} Pax
                                                    </td>

                                                    <td>

                                                        <c:choose>

                                                            <c:when test="${r.roomStatus eq 'AVAILABLE'}">

                                                                <span class="badge badge-available rounded-pill px-2 py-1">
                                                                    Available
                                                                </span>

                                                            </c:when>

                                                            <c:when test="${r.roomStatus eq 'MAINTENANCE'}">

                                                                <span class="badge badge-maintenance rounded-pill px-2 py-1">
                                                                    Maintenance
                                                                </span>

                                                            </c:when>

                                                            <c:otherwise>

                                                                <span class="badge badge-confirmed rounded-pill px-2 py-1">
                                                                    <c:out value="${r.roomStatus}"/>
                                                                </span>

                                                            </c:otherwise>

                                                        </c:choose>

                                                    </td>

                                                </tr>

                                            </c:forEach>

                                        </c:otherwise>

                                    </c:choose>

                                </tbody>

                            </table>

                        </div>

                    </div>

                </div>

            </div>

        </main>

        <!-- FOOTER -->
        <footer class="py-3 text-center">

            <div class="container">

                <span>
                    &copy; 2026 RoomSync - Library Space Reservation and Management System
                </span>

            </div>

        </footer>

    </div>

</div>

<!-- BOOTSTRAP JS -->
<script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/js/bootstrap.bundle.min.js"></script>

<!-- CHART.JS -->
<script src="https://cdn.jsdelivr.net/npm/chart.js@4.4.3/dist/chart.umd.min.js"></script>

<!-- LIBRARIAN SIDEBAR JS -->
<script src="${pageContext.request.contextPath}/assets/js/sidebar_librarian.js"></script>


<!-- INJECT DATABASE DATA -->
<script>

    window.ROOMSYNC_DATA = {

        bookings: [

            <c:forEach var="b" items="${bookingList}" varStatus="st">

            {
                id: ${b.bookingId},
                date: "<fmt:formatDate value='${b.bookingDate}' pattern='yyyy-MM-dd'/>",
                status: "<c:out value='${b.bookingStatus}'/>"
            }${!st.last ? ',' : ''}

            </c:forEach>

        ],

        labels: [

            <c:forEach var="date" items="${bookingDateLabels}" varStatus="st">

            "<c:out value='${date}'/>"${!st.last ? ',' : ''}

            </c:forEach>

        ],

        dailyBookingCounts: [

            <c:forEach var="count" items="${dailyBookingCounts}" varStatus="st">

            ${count}${!st.last ? ',' : ''}

            </c:forEach>

        ],

        totalBookingsToday: ${empty totalBookingsToday ? 0 : totalBookingsToday}

    };

</script>


<!-- MAIN JAVASCRIPT -->
<script src="${pageContext.request.contextPath}/assets/js/script.js"></script>

</body>
</html>
