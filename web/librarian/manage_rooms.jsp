<%
    response.setHeader("Cache-Control", "no-cache, no-store, must-revalidate"); // HTTP 1.1
    response.setHeader("Pragma", "no-cache"); // HTTP 1.0
    response.setDateHeader("Expires", 0); // Proxies
%>
<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%@taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core"%>
<%@taglib prefix="fn" uri="http://java.sun.com/jsp/jstl/functions"%>
<%@taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt"%>

<c:if test="${empty sessionScope.currentUser || sessionScope.currentUser.role ne 'LIBRARIAN'}">
    <c:redirect url="/login.jsp"/>
</c:if>

<c:if test="${roomList == null}">
    <c:redirect url="/RoomServlet?action=manage"/>
</c:if>

<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Manage Rooms - RoomSync</title>
    <link rel="icon" type="image/svg+xml" href="data:image/svg+xml,<svg xmlns='http://www.w3.org/2000/svg' viewBox='0 0 16 16' fill='%230d6efd'><path d='M1.5 15a.5.5 0 0 0 0 1h13a.5.5 0 0 0 0-1H13V2.5A1.5 1.5 0 0 0 11.5 1H11V.5a.5.5 0 0 0-.57-.495l-7 1A.5.5 0 0 0 3 1.5V15zM11 2h.5a.5.5 0 0 1 .5.5V15h-1zm-2.5 8c-.276 0-.5-.448-.5-1s.224-1 .5-1 .5.448.5 1-.224 1-.5 1'/></svg>">

    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/css/bootstrap.min.css" rel="stylesheet">
    <link href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.3/font/bootstrap-icons.min.css" rel="stylesheet">

    <link rel="stylesheet" href="${pageContext.request.contextPath}/assets/css/style.css?v=3">
</head>

<body>

<div class="wrapper">

    <!-- SIDEBAR -->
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
                    <h5 class="mb-0 fw-bold">Manage Rooms</h5>
                    <small class="text-muted">
                        Add, edit, or manage library discussion &amp; study rooms
                    </small>
                </div>
            </div>

            <div class="d-flex align-items-center gap-2">
                <button type="button"
                        class="btn btn-primary-roomsync btn-sm"
                        data-bs-toggle="modal"
                        data-bs-target="#addRoomModal">
                    <i class="bi bi-plus-lg me-1"></i> Add Room
                </button>
            </div>
        </header>

        <!-- PAGE BODY -->
        <main class="container-fluid p-4">

            <!-- SUCCESS / ERROR MESSAGES -->
            <c:if test="${param.status == 'added'}">
                <div class="alert alert-success alert-dismissible fade show small" role="alert">
                    <i class="bi bi-check-circle me-1"></i>
                    New room has been added successfully!
                    <button type="button" class="btn-close" data-bs-dismiss="alert"></button>
                </div>
            </c:if>

            <c:if test="${param.status == 'updated'}">
                <div class="alert alert-success alert-dismissible fade show small" role="alert">
                    <i class="bi bi-check-circle me-1"></i>
                    Room details have been updated!
                    <button type="button" class="btn-close" data-bs-dismiss="alert"></button>
                </div>
            </c:if>

            <c:if test="${param.status == 'deleted'}">
                <div class="alert alert-info alert-dismissible fade show small" role="alert">
                    <i class="bi bi-trash me-1"></i>
                    Room has been deleted from the database.
                    <button type="button" class="btn-close" data-bs-dismiss="alert"></button>
                </div>
            </c:if>

            <c:if test="${param.status == 'delete_error'}">
                <div class="alert alert-danger alert-dismissible fade show small" role="alert">
                    <i class="bi bi-exclamation-triangle me-1"></i>
                    Unable to delete room because it has existing booking or history records.
                    Please edit the room and set its status to Maintenance instead.
                    <button type="button" class="btn-close" data-bs-dismiss="alert"></button>
                </div>
            </c:if>

            <c:if test="${param.status == 'error'}">
                <div class="alert alert-danger alert-dismissible fade show small" role="alert">
                    <i class="bi bi-exclamation-circle me-1"></i>
                    Failed to process room request. Please verify all fields and try again.
                    <button type="button" class="btn-close" data-bs-dismiss="alert"></button>
                </div>
            </c:if>

            <!-- ROOM STATISTICS -->
            <c:set var="totalCount" value="${fn:length(roomList)}"/>
            <c:set var="availCount" value="0"/>
            <c:set var="maintCount" value="0"/>

            <c:forEach var="r" items="${roomList}">
                <c:if test="${r.roomStatus eq 'AVAILABLE'}">
                    <c:set var="availCount" value="${availCount + 1}"/>
                </c:if>

                <c:if test="${r.roomStatus eq 'MAINTENANCE'}">
                    <c:set var="maintCount" value="${maintCount + 1}"/>
                </c:if>
            </c:forEach>

            <!-- SUMMARY CARDS -->
            <div class="row g-3 mb-4">

                <div class="col-12 col-md-4">
                    <div class="card-roomsync card-hover p-3 h-100">
                        <div class="d-flex justify-content-between align-items-center">
                            <div>
                                <p class="text-muted small mb-1 fw-medium">
                                    Total Library Rooms
                                </p>
                                <h3 class="fw-bold mb-0">${totalCount}</h3>
                            </div>

                            <div class="stat-icon bg-primary bg-opacity-10 text-primary">
                                <i class="bi bi-door-closed"></i>
                            </div>
                        </div>
                    </div>
                </div>

                <div class="col-12 col-md-4">
                    <div class="card-roomsync card-hover p-3 h-100">
                        <div class="d-flex justify-content-between align-items-center">
                            <div>
                                <p class="text-muted small mb-1 fw-medium">
                                    Available Rooms
                                </p>
                                <h3 class="fw-bold mb-0 text-success">${availCount}</h3>
                            </div>

                            <div class="stat-icon bg-success bg-opacity-10 text-success">
                                <i class="bi bi-check-circle"></i>
                            </div>
                        </div>
                    </div>
                </div>

                <div class="col-12 col-md-4">
                    <div class="card-roomsync card-hover p-3 h-100">
                        <div class="d-flex justify-content-between align-items-center">
                            <div>
                                <p class="text-muted small mb-1 fw-medium">
                                    Under Maintenance
                                </p>
                                <h3 class="fw-bold mb-0 text-danger">${maintCount}</h3>
                            </div>

                            <div class="stat-icon bg-danger bg-opacity-10 text-danger">
                                <i class="bi bi-tools"></i>
                            </div>
                        </div>
                    </div>
                </div>

            </div>

            <!-- ROOMS TABLE -->
            <div class="card-roomsync p-4">

                <div class="row g-3 align-items-center mb-4">

                    <!-- SEARCH -->
                    <div class="col-12 col-xl-4">
                        <div class="input-group">
                            <span class="input-group-text bg-white border-end-0">
                                <i class="bi bi-search text-muted"></i>
                            </span>

                            <input type="text"
                                   id="roomSearchInput"
                                   class="form-control border-start-0"
                                   placeholder="Search room name, ID, or facility...">
                        </div>
                    </div>

                    <!-- STATUS FILTER -->
                    <div class="col-12 col-xl-5">
                        <div class="d-flex flex-wrap align-items-center gap-2"
                             id="statusPillGroup"
                             role="group"
                             aria-label="Filter by status">

                            <button type="button"
                                    class="badge rounded-pill border-0 px-3 py-2 fw-semibold status-pill-btn pill-all active"
                                    data-status="ALL"
                                    style="font-size:0.84rem; cursor:pointer;">
                                All
                            </button>

                            <button type="button"
                                    class="badge rounded-pill border-0 px-3 py-2 fw-semibold status-pill-btn pill-available"
                                    data-status="AVAILABLE"
                                    style="font-size:0.84rem; cursor:pointer;">
                                Available
                            </button>

                            <button type="button"
                                    class="badge rounded-pill border-0 px-3 py-2 fw-semibold status-pill-btn pill-occupied"
                                    data-status="OCCUPIED"
                                    style="font-size:0.84rem; cursor:pointer;">
                                Occupied
                            </button>

                            <button type="button"
                                    class="badge rounded-pill border-0 px-3 py-2 fw-semibold status-pill-btn pill-maintenance"
                                    data-status="MAINTENANCE"
                                    style="font-size:0.84rem; cursor:pointer;">
                                Maintenance
                            </button>

                        </div>
                    </div>

                    <!-- ROOM COUNT -->
                    <div class="col-12 col-xl-3 text-xl-end">
                        <span class="text-muted small">
                            Showing
                            <strong class="text-dark" id="visibleCount">${totalCount}</strong>
                            of
                            <strong class="text-dark">${totalCount}</strong>
                            rooms
                        </span>
                    </div>

                </div>

                <!-- TABLE -->
                <div class="table-responsive">
                    <table class="table table-hover align-middle mb-0" id="roomsTable">

                        <thead class="table-light">
                            <tr>
                                <th>Room ID</th>
                                <th>Room Name</th>
                                <th>Capacity</th>
                                <th>Facilities</th>
                                <th>Status</th>
                                <th class="text-end">Actions</th>
                            </tr>
                        </thead>

                        <tbody>

                            <c:choose>

                                <c:when test="${empty roomList}">
                                    <tr>
                                        <td colspan="6" class="text-center text-muted py-5">
                                            <i class="bi bi-inbox fs-3 d-block mb-2"></i>
                                            No rooms found in database.
                                            Click <strong>Add Room</strong> to create one.
                                        </td>
                                    </tr>
                                </c:when>

                                <c:otherwise>

                                    <c:forEach var="r" items="${roomList}">

                                        <tr class="room-item-row"
                                            data-id="rm-${r.roomId}"
                                            data-name="${fn:toLowerCase(r.roomName)}"
                                            data-facilities="${fn:toLowerCase(r.facilities)}"
                                            data-status="${fn:toUpperCase(r.roomStatus)}">

                                            <td class="fw-bold text-primary">
                                                RM-${r.roomId}
                                            </td>

                                            <td class="fw-semibold">
                                                <c:out value="${r.roomName}"/>
                                            </td>

                                            <td>
                                                <span class="badge bg-light text-dark border">
                                                    <i class="bi bi-people me-1"></i>
                                                    ${r.capacity} Pax
                                                </span>
                                            </td>

                                            <td>
                                                <c:forEach var="fac"
                                                           items="${fn:split(r.facilities, ',')}">
                                                    <span class="badge bg-light text-secondary border me-1 mb-1">
                                                        <c:out value="${fn:trim(fac)}"/>
                                                    </span>
                                                </c:forEach>
                                            </td>

                                            <td>
                                                <c:choose>
                                                    <c:when test="${r.roomStatus eq 'AVAILABLE'}">
                                                        <span class="badge badge-available rounded-pill px-3 py-1">
                                                            Available
                                                        </span>
                                                    </c:when>

                                                    <c:when test="${r.roomStatus eq 'MAINTENANCE'}">
                                                        <span class="badge badge-maintenance rounded-pill px-3 py-1">
                                                            Maintenance
                                                        </span>
                                                    </c:when>

                                                    <c:otherwise>
                                                        <span class="badge badge-confirmed rounded-pill px-3 py-1">
                                                            <c:out value="${r.roomStatus}"/>
                                                        </span>
                                                    </c:otherwise>
                                                </c:choose>
                                            </td>

                                            <td class="text-end">

                                                <button type="button"
                                                        class="btn btn-sm btn-outline-primary me-1 btn-edit-modal"
                                                        data-bs-toggle="modal"
                                                        data-bs-target="#editRoomModal"
                                                        data-id="${r.roomId}"
                                                        data-name="<c:out value='${r.roomName}'/>"
                                                        data-capacity="${r.capacity}"
                                                        data-facilities="<c:out value='${r.facilities}'/>"
                                                        data-status="${r.roomStatus}">
                                                    <i class="bi bi-pencil-square me-1"></i>
                                                    Edit
                                                </button>

                                                <button type="button"
                                                        class="btn btn-sm btn-outline-danger btn-delete-modal"
                                                        data-bs-toggle="modal"
                                                        data-bs-target="#deleteRoomModal"
                                                        data-id="${r.roomId}"
                                                        data-name="<c:out value='${r.roomName}'/>">
                                                    <i class="bi bi-trash"></i>
                                                </button>

                                            </td>
                                        </tr>

                                    </c:forEach>

                                    <tr id="emptyFilterRow" style="display:none;">
                                        <td colspan="6" class="text-center text-muted py-4">
                                            <i class="bi bi-filter-circle fs-4 d-block mb-1"></i>
                                            No rooms found for this status filter.
                                        </td>
                                    </tr>

                                </c:otherwise>

                            </c:choose>

                        </tbody>
                    </table>
                </div>
            </div>

            <!-- RECENT STATUS UPDATES - FULL WIDTH -->
            <div class="row mt-4">
                <div class="col-12">

                    <div class="card-roomsync p-4">

                        <div class="d-flex justify-content-between align-items-center mb-3">

                            <div>
                                <h5 class="fw-bold mb-1">
                                    <i class="bi bi-clock-history me-2"></i>
                                    Recent Status Updates
                                </h5>

                                <small class="text-muted">
                                    Latest 5 room status changes
                                </small>
                            </div>

                            <a href="${pageContext.request.contextPath}/RoomServlet?action=statusForm"
                               class="btn btn-outline-primary btn-sm">
                                View All
                                <i class="bi bi-arrow-right ms-1"></i>
                            </a>

                        </div>

                        <div class="table-responsive">

                            <table class="table table-hover align-middle mb-0">

                                <thead class="table-light">
                                    <tr>
                                        <th>Room</th>
                                        <th>New Status</th>
                                        <th>Reason</th>
                                        <th>Date &amp; Time</th>
                                        <th>Updated By</th>
                                    </tr>
                                </thead>

                                <tbody>

                                    <c:choose>

                                        <c:when test="${not empty statusLogs}">

                                            <c:forEach var="log"
                                                       items="${statusLogs}"
                                                       end="4">

                                                <tr>

                                                    <td>
                                                        <span class="fw-bold text-primary">
                                                            RM-${log.roomId}
                                                        </span>
                                                        <br>
                                                        <span class="fw-semibold">
                                                            <c:out value="${log.roomName}"/>
                                                        </span>
                                                    </td>

                                                    <td>
                                                        <c:choose>

                                                            <c:when test="${log.newStatus eq 'AVAILABLE'}">
                                                                <span class="badge badge-available rounded-pill px-3 py-2">
                                                                    Available
                                                                </span>
                                                            </c:when>

                                                            <c:when test="${log.newStatus eq 'MAINTENANCE'}">
                                                                <span class="badge badge-maintenance rounded-pill px-3 py-2">
                                                                    Maintenance
                                                                </span>
                                                            </c:when>

                                                            <c:otherwise>
                                                                <span class="badge badge-confirmed rounded-pill px-3 py-2">
                                                                    <c:out value="${log.newStatus}"/>
                                                                </span>
                                                            </c:otherwise>

                                                        </c:choose>
                                                    </td>

                                                    <td>
                                                        <c:out value="${log.reason}" default="-"/>
                                                    </td>

                                                    <td>
                                                        <small class="text-muted">
                                                            <i class="bi bi-calendar3 me-1"></i>
                                                            <fmt:formatDate
                                                                value="${log.changedAt}"
                                                                pattern="dd MMM yyyy"/>
                                                            <br>

                                                            <i class="bi bi-clock me-1"></i>
                                                            <fmt:formatDate
                                                                value="${log.changedAt}"
                                                                pattern="hh:mm a"/>
                                                        </small>
                                                    </td>

                                                    <td>
                                                        <i class="bi bi-person-circle me-1 text-muted"></i>
                                                        <c:out value="${log.changedByName}"
                                                               default="Librarian"/>
                                                    </td>

                                                </tr>

                                            </c:forEach>

                                        </c:when>

                                        <c:otherwise>

                                            <tr>
                                                <td colspan="5"
                                                    class="text-center text-muted py-5">

                                                    <i class="bi bi-clock-history fs-3 d-block mb-2"></i>

                                                    <strong>No status update logs found.</strong>

                                                    <br>

                                                    <small>
                                                        Room status changes will appear here.
                                                    </small>

                                                </td>
                                            </tr>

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

<!-- MODAL 1: ADD ROOM -->
<div class="modal fade" id="addRoomModal" tabindex="-1"
     aria-labelledby="addRoomModalLabel" aria-hidden="true">

    <div class="modal-dialog modal-dialog-centered">
        <div class="modal-content">

            <form action="${pageContext.request.contextPath}/RoomServlet"
                  method="POST">

                <input type="hidden" name="action" value="addRoom">

                <div class="modal-header">
                    <h5 class="modal-title fw-bold" id="addRoomModalLabel">
                        <i class="bi bi-plus-circle text-primary me-2"></i>
                        Add New Room
                    </h5>

                    <button type="button" class="btn-close"
                            data-bs-dismiss="modal"></button>
                </div>

                <div class="modal-body">

                    <div class="mb-3">
                        <label for="addRoomName" class="form-label fw-medium small">
                            Room Name
                        </label>

                        <input type="text"
                               class="form-control"
                               id="addRoomName"
                               name="roomName"
                               placeholder="e.g. Discussion Room A3"
                               required>
                    </div>

                    <div class="row g-3 mb-3">

                        <div class="col-md-6">
                            <label for="addCapacity" class="form-label fw-medium small">
                                Capacity (Pax)
                            </label>

                            <input type="number"
                                   class="form-control"
                                   id="addCapacity"
                                   name="capacity"
                                   min="1"
                                   max="50"
                                   value="6"
                                   required>
                        </div>

                        <div class="col-md-6">
                            <label for="addRoomStatus" class="form-label fw-medium small">
                                Initial Status
                            </label>

                            <select class="form-select"
                                    id="addRoomStatus"
                                    name="roomStatus">

                                <option value="AVAILABLE" selected>Available</option>
                                <option value="MAINTENANCE">Maintenance</option>

                            </select>
                        </div>

                    </div>

                    <div class="mb-2">
                        <label for="addFacilities" class="form-label fw-medium small">
                            Facilities
                        </label>

                        <input type="text"
                               class="form-control"
                               id="addFacilities"
                               name="facilities"
                               placeholder="e.g. Whiteboard, Smart TV, Wi-Fi, Air-Cond"
                               required>

                        <div class="form-text">
                            Separate multiple facilities with commas.
                        </div>
                    </div>

                </div>

                <div class="modal-footer">

                    <button type="button"
                            class="btn btn-outline-secondary btn-sm"
                            data-bs-dismiss="modal">
                        Cancel
                    </button>

                    <button type="submit"
                            class="btn btn-primary-roomsync btn-sm">
                        <i class="bi bi-check-lg me-1"></i>
                        Save Room
                    </button>

                </div>

            </form>
        </div>
    </div>
</div>

<!-- MODAL 2: EDIT ROOM -->
<div class="modal fade" id="editRoomModal" tabindex="-1"
     aria-labelledby="editRoomModalLabel" aria-hidden="true">

    <div class="modal-dialog modal-dialog-centered">
        <div class="modal-content">

            <form action="${pageContext.request.contextPath}/RoomServlet"
                  method="POST">

                <input type="hidden" name="action" value="updateRoom">
                <input type="hidden" id="editRoomId" name="roomId">

                <div class="modal-header">
                    <h5 class="modal-title fw-bold" id="editRoomModalLabel">
                        <i class="bi bi-pencil-square text-primary me-2"></i>
                        Edit Room
                    </h5>

                    <button type="button" class="btn-close"
                            data-bs-dismiss="modal"></button>
                </div>

                <div class="modal-body">

                    <div class="mb-3">
                        <label for="editRoomName" class="form-label fw-medium small">
                            Room Name
                        </label>

                        <input type="text"
                               class="form-control"
                               id="editRoomName"
                               name="roomName"
                               required>
                    </div>

                    <div class="row g-3 mb-3">

                        <div class="col-md-6">
                            <label for="editCapacity" class="form-label fw-medium small">
                                Capacity (Pax)
                            </label>

                            <input type="number"
                                   class="form-control"
                                   id="editCapacity"
                                   name="capacity"
                                   min="1"
                                   max="50"
                                   required>
                        </div>

                        <div class="col-md-6">
                            <label for="editRoomStatus" class="form-label fw-medium small">
                                Status
                            </label>

                            <select class="form-select"
                                    id="editRoomStatus"
                                    name="roomStatus">

                                <option value="AVAILABLE">Available</option>
                                <option value="OCCUPIED">Occupied</option>
                                <option value="MAINTENANCE">Maintenance</option>

                            </select>
                        </div>

                    </div>

                    <div class="mb-2">
                        <label for="editFacilities" class="form-label fw-medium small">
                            Facilities
                        </label>

                        <input type="text"
                               class="form-control"
                               id="editFacilities"
                               name="facilities"
                               required>

                        <div class="form-text">
                            Separate multiple facilities with commas.
                        </div>
                    </div>

                </div>

                <div class="modal-footer">

                    <button type="button"
                            class="btn btn-outline-secondary btn-sm"
                            data-bs-dismiss="modal">
                        Cancel
                    </button>

                    <button type="submit"
                            class="btn btn-primary-roomsync btn-sm">
                        <i class="bi bi-save me-1"></i>
                        Save Changes
                    </button>

                </div>

            </form>
        </div>
    </div>
</div>

<!-- MODAL 3: DELETE ROOM -->
<div class="modal fade" id="deleteRoomModal" tabindex="-1"
     aria-labelledby="deleteRoomModalLabel" aria-hidden="true">

    <div class="modal-dialog modal-dialog-centered modal-sm">
        <div class="modal-content">

            <form action="${pageContext.request.contextPath}/RoomServlet"
                  method="POST">

                <input type="hidden" name="action" value="deleteRoom">
                <input type="hidden" id="deleteRoomId" name="roomId">

                <div class="modal-header">
                    <h6 class="modal-title fw-bold text-danger"
                        id="deleteRoomModalLabel">
                        <i class="bi bi-exclamation-triangle me-1"></i>
                        Delete Room
                    </h6>

                    <button type="button" class="btn-close"
                            data-bs-dismiss="modal"></button>
                </div>

                <div class="modal-body small">
                    Are you sure you want to delete
                    <strong id="deleteRoomLabel">this room</strong>?
                    This action cannot be undone.
                </div>

                <div class="modal-footer">

                    <button type="button"
                            class="btn btn-outline-secondary btn-sm"
                            data-bs-dismiss="modal">
                        Cancel
                    </button>

                    <button type="submit"
                            class="btn btn-danger btn-sm">
                        Delete
                    </button>

                </div>

            </form>
        </div>
    </div>
</div>

<!-- JAVASCRIPT -->
<script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/js/bootstrap.bundle.min.js"></script>

<script src="${pageContext.request.contextPath}/assets/js/sidebar_librarian.js"></script>

<script src="${pageContext.request.contextPath}/assets/js/script.js?v=3"></script>

</body>
</html>
