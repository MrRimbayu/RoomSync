<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>RoomSync | Update Room Status</title>

    <!-- Bootstrap 5 CSS & Bootstrap Icons -->
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/css/bootstrap.min.css" rel="stylesheet">
    <link href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.3/font/bootstrap-icons.min.css" rel="stylesheet">

    <!-- RoomSync Global Stylesheet -->
    <link rel="stylesheet" href="${pageContext.request.contextPath}/assets/css/style.css">
</head>
<body>

<div class="wrapper">
    <!-- Sidebar injected by sidebar_librarian.js -->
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
                    <h5 class="mb-0 fw-bold">Update Room Status</h5>
                    <small class="text-muted">Manage availability and maintenance logs</small>
                </div>
            </div>

            <div class="d-flex align-items-center gap-3">
                <span class="badge bg-light text-dark border px-3 py-2 d-none d-sm-inline-block">
                    <i class="bi bi-person-badge me-1 text-primary"></i>
                    <c:out value="${sessionScope.currentUser.fullName}" default="Librarian"/>
                </span>
                <a href="${pageContext.request.contextPath}/LogoutServlet" id="topLogoutBtn" class="btn btn-outline-danger btn-sm">
                    <i class="bi bi-box-arrow-right me-1"></i> Logout
                </a>
            </div>
        </header>

        <!-- Page Body -->
        <main class="container-fluid p-4">
            <!-- Back Button -->
            <div class="mb-3">
                <a href="${pageContext.request.contextPath}/librarian/manage_rooms.jsp" class="btn btn-outline-secondary btn-sm">
                    <i class="bi bi-arrow-left me-1"></i> Back to Manage Rooms
                </a>
            </div>

            <!-- Feedback Alerts -->
            <c:if test="${not empty successMessage}">
                <div class="alert alert-success alert-dismissible fade show" role="alert">
                    <i class="bi bi-check-circle-fill me-2"></i>
                    <c:out value="${successMessage}"/>
                    <button type="button" class="btn-close" data-bs-dismiss="alert" aria-label="Close"></button>
                </div>
            </c:if>

            <c:if test="${not empty errorMessage}">
                <div class="alert alert-danger alert-dismissible fade show" role="alert">
                    <i class="bi bi-exclamation-triangle-fill me-2"></i>
                    <c:out value="${errorMessage}"/>
                    <button type="button" class="btn-close" data-bs-dismiss="alert" aria-label="Close"></button>
                </div>
            </c:if>

            <div class="row g-4">
                <!-- Update Room Status Form -->
                <div class="col-12 col-lg-7">
                    <div class="card-roomsync p-4 h-100">
                        <h6 class="fw-bold mb-1">Change Room Status</h6>
                        <p class="text-muted small mb-4">Select a library room and assign its updated operational status.</p>

                        <form action="${pageContext.request.contextPath}/AdminRoomServlet" method="post" id="updateStatusForm">
                            <input type="hidden" name="action" value="updateStatus">

                            <!-- Select Room -->
                            <div class="mb-3">
                                <label for="roomId" class="form-label fw-semibold small">Select Room</label>
                                <select class="form-select" id="roomId" name="roomId" required>
                                    <option value="" disabled <c:if test="${empty param.roomId}">selected</c:if>>-- Choose a room --</option>
                                    <c:forEach var="room" items="${rooms}">
                                        <option value="${room.roomId}" <c:if test="${param.roomId eq room.roomId}">selected</c:if>>
                                            RM-${room.roomId} — <c:out value="${room.roomName}"/> (<c:out value="${room.status}"/>)
                                        </option>
                                    </c:forEach>
                                </select>
                            </div>

                            <!-- New Status -->
                            <div class="mb-3">
                                <label class="form-label fw-semibold small d-block">New Status</label>
                                <div class="d-flex flex-wrap gap-3">
                                    <div class="form-check">
                                        <input class="form-check-input" type="radio" name="newStatus" id="statusAvailable" value="AVAILABLE" checked>
                                        <label class="form-check-label" for="statusAvailable">
                                            <span class="badge badge-available rounded-pill px-3 py-1">Available</span>
                                        </label>
                                    </div>
                                    <div class="form-check">
                                        <input class="form-check-input" type="radio" name="newStatus" id="statusMaintenance" value="MAINTENANCE">
                                        <label class="form-check-label" for="statusMaintenance">
                                            <span class="badge badge-maintenance rounded-pill px-3 py-1">Maintenance</span>
                                        </label>
                                    </div>
                                    <div class="form-check">
                                        <input class="form-check-input" type="radio" name="newStatus" id="statusReserved" value="RESERVED">
                                        <label class="form-check-label" for="statusReserved">
                                            <span class="badge badge-confirmed rounded-pill px-3 py-1">Reserved</span>
                                        </label>
                                    </div>
                                </div>
                            </div>

                            <!-- Reason / Remarks -->
                            <div class="mb-4">
                                <label for="reason" class="form-label fw-semibold small">Reason / Remarks</label>
                                <textarea class="form-control" id="reason" name="reason" rows="3"
                                          placeholder="Enter the reason for this status change (e.g., projector maintenance, scheduled cleaning, or reopened for booking)..." required></textarea>
                            </div>

                            <div class="d-flex justify-content-end gap-2">
                                <button type="reset" class="btn btn-outline-secondary btn-sm px-3">
                                    <i class="bi bi-arrow-counterclockwise me-1"></i> Reset
                                </button>
                                <button type="submit" class="btn btn-primary-roomsync btn-sm px-4">
                                    <i class="bi bi-save me-1"></i> Update Status
                                </button>
                            </div>
                        </form>
                    </div>
                </div>

                <!-- Recent Status Updates Log -->
                <div class="col-12 col-lg-5">
                    <div class="card-roomsync p-4 h-100">
                        <div class="d-flex justify-content-between align-items-center mb-3">
                            <div>
                                <h6 class="fw-bold mb-0">Recent Status Updates</h6>
                                <small class="text-muted">Latest 5 room status changes</small>
                            </div>
                        </div>

                        <div class="list-group list-group-flush" id="recentLogsList">
                            <c:choose>
                                <c:when test="${not empty statusLogs}">
                                    <c:forEach var="log" items="${statusLogs}" end="4">
                                        <div class="list-group-item px-0 py-2 border-bottom">
                                            <div class="d-flex justify-content-between align-items-center mb-1">
                                                <span class="fw-bold">RM-${log.roomId} &mdash; <c:out value="${log.roomName}"/></span>
                                                <c:choose>
                                                    <c:when test="${log.newStatus eq 'AVAILABLE'}">
                                                        <span class="badge badge-available rounded-pill">Available</span>
                                                    </c:when>
                                                    <c:when test="${log.newStatus eq 'MAINTENANCE'}">
                                                        <span class="badge badge-maintenance rounded-pill">Maintenance</span>
                                                    </c:when>
                                                    <c:otherwise>
                                                        <span class="badge badge-confirmed rounded-pill"><c:out value="${log.newStatus}"/></span>
                                                    </c:otherwise>
                                                </c:choose>
                                            </div>
                                            <p class="text-muted mb-1"><c:out value="${log.reason}"/></p>
                                            <small class="text-muted">
                                                <i class="bi bi-clock me-1"></i>
                                                <fmt:formatDate value="${log.changedAt}" pattern="dd MMM yyyy, hh:mm a"/> &bull; By <c:out value="${log.changedByName}" default="Librarian"/>
                                            </small>
                                        </div>
                                    </c:forEach>
                                </c:when>
                                <c:otherwise>
                                    <div class="text-center text-muted py-4">
                                        <i class="bi bi-clock-history fs-4 d-block mb-1"></i>
                                        <small>No status update logs found.</small>
                                    </div>
                                </c:otherwise>
                            </c:choose>
                        </div>
                    </div>
                </div>
            </div>
        </main>

        <!-- Footer -->
        <footer class="py-3 px-4 text-center text-md-start">
            <div class="d-flex flex-column flex-md-row justify-content-between align-items-center">
                <span>&copy; 2026 <strong>RoomSync</strong> &mdash; Library Room Booking System</span>
                <span>Librarian Portal</span>
            </div>
        </footer>
    </div>
</div>

<!-- Bootstrap JS & Shared Scripts -->
<script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/js/bootstrap.bundle.min.js"></script>
<script src="${pageContext.request.contextPath}/assets/js/sidebar_librarian.js"></script>
<script src="${pageContext.request.contextPath}/assets/js/script.js"></script>

</body>
</html>