<%-- 
    Document   : update_room_status
    Created on : 1 Jan 2027, 12:39:02 pm
    Author     : ASUS
--%>
<%
    response.setHeader("Cache-Control", "no-cache, no-store, must-revalidate"); // HTTP 1.1
    response.setHeader("Pragma", "no-cache"); // HTTP 1.0
    response.setDateHeader("Expires", 0); // Proxies
%>
<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%@taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core"%>
<%@taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt"%>

<c:if test="${empty sessionScope.currentUser || sessionScope.currentUser.role ne 'LIBRARIAN'}">
    <c:redirect url="/login.jsp"/>
</c:if>

<c:if test="${roomList == null || statusLogs == null}">
    <c:redirect url="/RoomServlet?action=statusForm"/>
</c:if>

<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Room Status Updates - RoomSync</title>
    <link rel="icon" type="image/svg+xml" href="data:image/svg+xml,<svg xmlns='http://www.w3.org/2000/svg' viewBox='0 0 16 16' fill='%230d6efd'><path d='M1.5 15a.5.5 0 0 0 0 1h13a.5.5 0 0 0 0-1H13V2.5A1.5 1.5 0 0 0 11.5 1H11V.5a.5.5 0 0 0-.57-.495l-7 1A.5.5 0 0 0 3 1.5V15zM11 2h.5a.5.5 0 0 1 .5.5V15h-1zm-2.5 8c-.276 0-.5-.448-.5-1s.224-1 .5-1 .5.448.5 1-.224 1-.5 1'/></svg>">

    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/css/bootstrap.min.css" rel="stylesheet">
    <link href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.3/font/bootstrap-icons.min.css" rel="stylesheet">
    <link rel="stylesheet" href="${pageContext.request.contextPath}/assets/css/style.css?v=3">

    <style>
        .status-card {
            background: #fff;
            border: 1px solid #e9ecef;
            border-radius: 12px;
            box-shadow: 0 2px 8px rgba(25, 42, 70, .04);
        }
        .status-pill {
            display: inline-block;
            border-radius: 30px;
            padding: 5px 12px;
            font-size: .78rem;
            font-weight: 600;
            white-space: nowrap;
        }
        .status-available { background: #dcfce7; color: #166534; }
        .status-occupied { background: #dbeafe; color: #1e40af; }
        .status-maintenance { background: #fee2e2; color: #991b1b; }
        .table thead th { white-space: nowrap; }
        .empty-state { padding: 55px 15px; text-align: center; color: #6c757d; }
    </style>
</head>

<body>
<div class="wrapper">

    <!-- LIBRARIAN SIDEBAR -->
    <aside class="sidebar" id="sidebar"></aside>

    <div class="main-content" id="mainContent">

        <!-- TOPBAR -->
        <header class="topbar">
            <div class="d-flex align-items-center gap-3">
                <button class="btn btn-outline-secondary btn-sm"
                        id="sidebarToggle" type="button" aria-label="Toggle Sidebar">
                    <i class="bi bi-list fs-5"></i>
                </button>
                <div>
                    <h5 class="mb-0 fw-bold">Room Status Updates</h5>
                    <small class="text-muted">Update room availability and view status change history</small>
                </div>
            </div>

            <a href="${pageContext.request.contextPath}/RoomServlet?action=manage"
               class="btn btn-outline-primary btn-sm">
                <i class="bi bi-arrow-left me-1"></i> Back to Manage Rooms
            </a>
        </header>

        <main class="container-fluid p-4">

            <!-- RESULT MESSAGES -->
            <c:if test="${param.status == 'updated'}">
                <div class="alert alert-success alert-dismissible fade show small" role="alert">
                    <i class="bi bi-check-circle me-1"></i>
                    Room status has been updated and the change has been recorded.
                    <button type="button" class="btn-close" data-bs-dismiss="alert" aria-label="Close"></button>
                </div>
            </c:if>

            <c:if test="${not empty errorMessage}">
                <div class="alert alert-danger alert-dismissible fade show small" role="alert">
                    <c:out value="${errorMessage}"/>
                    <button type="button" class="btn-close" data-bs-dismiss="alert" aria-label="Close"></button>
                </div>
            </c:if>

            <!-- UPDATE STATUS FORM -->
            <section class="status-card p-4 mb-4">
                <div class="mb-3">
                    <h5 class="fw-bold mb-1">
                        <i class="bi bi-pencil-square me-2"></i>Update Room Status
                    </h5>
                    <small class="text-muted">Select a room and record the reason for the status change.</small>
                </div>

                <form action="${pageContext.request.contextPath}/RoomServlet" method="POST">
                    <input type="hidden" name="action" value="updateStatus">

                    <div class="row g-3">
                        <div class="col-md-4">
                            <label for="roomId" class="form-label fw-semibold small">Room</label>
                            <select class="form-select" id="roomId" name="roomId" required>
                                <option value="">Select room</option>
                                <c:forEach var="room" items="${roomList}">
                                    <option value="${room.roomId}"
                                        <c:if test="${selectedRoomId == room.roomId}">selected</c:if>>
                                        RM-${room.roomId} - <c:out value="${room.roomName}"/> (Current: <c:out value="${room.roomStatus}"/>)
                                    </option>
                                </c:forEach>
                            </select>
                        </div>

                        <div class="col-md-3">
                            <label for="roomStatus" class="form-label fw-semibold small">New Status</label>
                            <select class="form-select" id="roomStatus" name="roomStatus" required>
                                <option value="">Select status</option>
                                <option value="AVAILABLE">Available</option>
                                <option value="OCCUPIED">Occupied</option>
                                <option value="MAINTENANCE">Maintenance</option>
                            </select>
                        </div>

                        <div class="col-md-5">
                            <label for="reasonCategory" class="form-label fw-semibold small">Reason</label>
                            <select class="form-select" id="reasonCategory" name="reasonCategory" required>
                                <option value="">Select reason</option>
                                <option value="Routine status update">Routine status update</option>
                                <option value="Room booking">Room booking</option>
                                <option value="Maintenance work">Maintenance work</option>
                                <option value="Equipment issue">Equipment issue</option>
                                <option value="Other">Other</option>
                            </select>
                        </div>

                        <div class="col-12">
                            <label for="remarks" class="form-label fw-semibold small">Remarks <span class="text-muted fw-normal">(optional)</span></label>
                            <textarea class="form-control" id="remarks" name="remarks" rows="2"
                                      maxlength="500" placeholder="Add further details about this status change..."></textarea>
                        </div>

                        <div class="col-12 d-flex justify-content-end">
                            <button type="submit" class="btn btn-primary-roomsync btn-sm">
                                <i class="bi bi-save me-1"></i> Save Status Update
                            </button>
                        </div>
                    </div>
                </form>
            </section>

            <!-- COMPLETE STATUS HISTORY -->
            <section class="status-card p-4">
                <div class="d-flex flex-wrap justify-content-between align-items-center gap-2 mb-3">
                    <div>
                        <h5 class="fw-bold mb-1">
                            <i class="bi bi-clock-history me-2"></i>Status Update History
                        </h5>
                        <small class="text-muted">All recorded room status changes, newest first</small>
                    </div>
                    <span class="badge bg-light text-dark border">
                        ${statusLogs.size()} record(s)
                    </span>
                </div>

                <div class="table-responsive">
                    <table class="table table-hover align-middle mb-0">
                        <thead class="table-light">
                            <tr>
                                <th>Room</th>
                                <th>Previous Status</th>
                                <th>New Status</th>
                                <th>Reason</th>
                                <th>Date &amp; Time</th>
                                <th>Updated By</th>
                            </tr>
                        </thead>
                        <tbody>
                            <c:choose>
                                <c:when test="${not empty statusLogs}">
                                    <c:forEach var="log" items="${statusLogs}">
                                        <tr>
                                            <td>
                                                <span class="fw-bold text-primary">RM-${log.roomId}</span><br>
                                                <span class="small fw-semibold"><c:out value="${log.roomName}"/></span>
                                            </td>
                                            <td>
                                                <c:choose>
                                                    <c:when test="${log.oldStatus eq 'AVAILABLE'}">
                                                        <span class="status-pill status-available">Available</span>
                                                    </c:when>
                                                    <c:when test="${log.oldStatus eq 'OCCUPIED'}">
                                                        <span class="status-pill status-occupied">Occupied</span>
                                                    </c:when>
                                                    <c:when test="${log.oldStatus eq 'MAINTENANCE'}">
                                                        <span class="status-pill status-maintenance">Maintenance</span>
                                                    </c:when>
                                                    <c:otherwise><c:out value="${log.oldStatus}" default="-"/></c:otherwise>
                                                </c:choose>
                                            </td>
                                            <td>
                                                <c:choose>
                                                    <c:when test="${log.newStatus eq 'AVAILABLE'}">
                                                        <span class="status-pill status-available">Available</span>
                                                    </c:when>
                                                    <c:when test="${log.newStatus eq 'OCCUPIED'}">
                                                        <span class="status-pill status-occupied">Occupied</span>
                                                    </c:when>
                                                    <c:when test="${log.newStatus eq 'MAINTENANCE'}">
                                                        <span class="status-pill status-maintenance">Maintenance</span>
                                                    </c:when>
                                                    <c:otherwise><c:out value="${log.newStatus}" default="-"/></c:otherwise>
                                                </c:choose>
                                            </td>
                                            <td><c:out value="${log.reason}" default="-"/></td>
                                            <td class="small text-muted">
                                                <c:choose>
                                                    <c:when test="${not empty log.changedAt}">
                                                        <fmt:formatDate value="${log.changedAt}" pattern="dd MMM yyyy"/>
                                                        <br>
                                                        <fmt:formatDate value="${log.changedAt}" pattern="hh:mm a"/>
                                                    </c:when>
                                                    <c:otherwise>-</c:otherwise>
                                                </c:choose>
                                            </td>
                                            <td><c:out value="${log.changedByName}" default="${log.changedBy}"/></td>
                                        </tr>
                                    </c:forEach>
                                </c:when>
                                <c:otherwise>
                                    <tr>
                                        <td colspan="6">
                                            <div class="empty-state">
                                                <i class="bi bi-clock-history fs-1 d-block mb-2"></i>
                                                <div class="fw-semibold">No status update logs found.</div>
                                                <small>Room status changes will appear here after they are recorded.</small>
                                            </div>
                                        </td>
                                    </tr>
                                </c:otherwise>
                            </c:choose>
                        </tbody>
                    </table>
                </div>
            </section>

        </main>

        <footer class="text-center text-muted small py-3">
            © 2026 RoomSync - Library Space Reservation and Management System
        </footer>
    </div>
</div>

<script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/js/bootstrap.bundle.min.js"></script>
<script src="${pageContext.request.contextPath}/assets/js/sidebar_librarian.js"></script>
<script src="${pageContext.request.contextPath}/assets/js/script.js?v=3"></script>
</body>
</html>

