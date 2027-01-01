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
    <title>Browse Rooms - RoomSync</title>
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
        
        <!-- SIDEBAR (Rendered dynamically from components.js) -->
        <div id="sidebarContainer"></div>

        <!-- RIGHT MAIN AREA -->
        <div class="main-content">
            
            <!-- Topbar with Collapsible Toggle Button -->
            <header class="topbar">
                <div class="d-flex align-items-center gap-3">
                    <button class="btn btn-light border" id="sidebarToggle" title="Toggle Sidebar">
                        <i class="bi bi-list"></i>
                    </button>
                    <h5 class="fw-bold mb-0">Browse Rooms</h5>
                </div>
                <div class="d-flex align-items-center gap-2">
                    <span class="badge bg-primary-subtle text-primary px-3 py-2 rounded-pill">
                        <i class="bi bi-person-circle me-1"></i> ${sessionScope.currentUser.fullName}
                    </span>
                </div>
            </header>

            <!-- Page Body -->
            <main class="container-fluid p-4">

                <div class="d-flex flex-column flex-md-row justify-content-between align-items-md-center mb-4 gap-3">
                    <div>
                        <h3 class="fw-bold mb-1">Library Study &amp; Discussion Rooms</h3>
                        <p class="text-muted mb-0">Check room capacity, status, and facilities before booking.</p>
                    </div>
                    <a href="${pageContext.request.contextPath}/BookingServlet?action=form&from=room_list" class="btn btn-primary-roomsync">
                        <i class="bi bi-plus-circle me-1"></i> Book a Room
                    </a>
                </div>

                <!-- Filter Bar -->
                <div class="card card-roomsync p-3 mb-4">
                    <form id="roomFilterForm" action="${pageContext.request.contextPath}/RoomServlet" method="GET" class="row g-3 align-items-end">
                        <input type="hidden" name="action" value="list">
                        <div class="col-md-4">
                            <label for="filter_status" class="form-label small fw-medium mb-1">Room Status</label>
                            <select class="form-select" id="filter_status" name="room_status">
                                <option value="">All Statuses</option>
                                <option value="AVAILABLE" ${param.room_status == 'AVAILABLE' ? 'selected' : ''}>Available</option>
                                <option value="OCCUPIED" ${param.room_status == 'OCCUPIED' ? 'selected' : ''}>Occupied</option>
                                <option value="MAINTENANCE" ${param.room_status == 'MAINTENANCE' ? 'selected' : ''}>Maintenance</option>
                            </select>
                        </div>
                        <div class="col-md-4">
                            <label for="filter_capacity" class="form-label small fw-medium mb-1">Minimum Capacity</label>
                            <select class="form-select" id="filter_capacity" name="capacity">
                                <option value="">Any Capacity</option>
                                <option value="4" ${param.capacity == '4' ? 'selected' : ''}>4+ Students</option>
                                <option value="6" ${param.capacity == '6' ? 'selected' : ''}>6+ Students</option>
                                <option value="10" ${param.capacity == '10' ? 'selected' : ''}>10+ Students</option>
                            </select>
                        </div>
                        <div class="col-md-4 d-grid">
                            <button type="submit" class="btn btn-primary-roomsync">
                                <i class="bi bi-funnel me-1"></i> Filter Rooms
                            </button>
                        </div>
                    </form>
                </div>

                <!-- Rooms Grid from JavaDB -->
                <div class="row g-4" id="roomsGridContainer">
                    <c:choose>
                        <c:when test="${not empty roomList}">
                            <c:forEach var="r" items="${roomList}">
                                <div class="col-md-6 col-lg-4 room-card-item">
                                    <div class="card card-roomsync card-hover p-4 h-100 d-flex flex-column ${r.roomStatus == 'MAINTENANCE' ? 'opacity-75' : ''}">
                                        <div class="d-flex justify-content-between align-items-start mb-3">
                                            <c:choose>
                                                <c:when test="${r.roomStatus == 'MAINTENANCE'}">
                                                    <div class="stat-icon bg-danger bg-opacity-10 text-danger">
                                                        <i class="bi bi-tools"></i>
                                                    </div>
                                                    <span class="badge bg-danger-subtle text-danger px-3 py-2 rounded-pill">Maintenance</span>
                                                </c:when>
                                                <c:when test="${r.roomStatus == 'OCCUPIED'}">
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

                                        <h5 class="fw-bold mb-1">${r.roomName}</h5>
                                        <p class="text-muted small mb-3">
                                            <i class="bi bi-people me-1"></i>Capacity: <strong>${r.capacity} Students</strong>
                                        </p>

                                        <div class="bg-light rounded-3 p-3 small mb-4">
                                            <div class="fw-semibold text-dark mb-1">Facilities:</div>
                                            <div class="text-secondary">${r.facilities}</div>
                                        </div>

                                        <div class="mt-auto d-flex gap-2">
                                            <a href="${pageContext.request.contextPath}/RoomServlet?action=details&room_id=${r.roomId}" class="btn btn-light border flex-fill">Details</a>
                                            <c:choose>
                                                <c:when test="${r.roomStatus == 'MAINTENANCE'}">
                                                    <button type="button" class="btn btn-secondary flex-fill" disabled>Unavailable</button>
                                                </c:when>
                                                <c:when test="${r.roomStatus == 'OCCUPIED'}">
                                                    <a href="${pageContext.request.contextPath}/BookingServlet?action=form&room_id=${r.roomId}&from=room_list" class="btn btn-outline-primary flex-fill">Book Later Slot</a>
                                                </c:when>
                                                <c:otherwise>
                                                    <a href="${pageContext.request.contextPath}/BookingServlet?action=form&room_id=${r.roomId}&from=room_list" class="btn btn-primary-roomsync flex-fill">Book Now</a>
                                                </c:otherwise>
                                            </c:choose>
                                        </div>
                                    </div>
                                </div>
                            </c:forEach>
                        </c:when>
                        <c:otherwise>
                            <div class="col-12">
                                <div class="alert alert-light border text-center text-muted py-4 mb-0">
                                    <i class="bi bi-search me-1"></i> No rooms match the selected status and capacity criteria.
                                </div>
                            </div>
                        </c:otherwise>
                    </c:choose>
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