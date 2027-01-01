<%
    response.setHeader("Cache-Control", "no-cache, no-store, must-revalidate"); // HTTP 1.1
    response.setHeader("Pragma", "no-cache"); // HTTP 1.0
    response.setDateHeader("Expires", 0); // Proxies
%>
<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%@taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core"%>
<%@taglib prefix="fn" uri="http://java.sun.com/jsp/jstl/functions"%>
<c:if test="${empty sessionScope.currentUser || sessionScope.currentUser.role ne 'LIBRARIAN'}">
    <c:redirect url="/login.jsp"/>
</c:if>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Booking Analytics - RoomSync</title>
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
                    <h5 class="mb-0 fw-bold">Booking Analytics</h5>
                    <small class="text-muted">Room reservation analysis, utilization &amp; peak usage trends</small>
                </div>
            </div>

            <div class="d-flex flex-wrap align-items-center gap-2">
                <a href="${pageContext.request.contextPath}/BookingServlet?action=dashboard" class="btn btn-outline-secondary btn-sm">
                    <i class="bi bi-arrow-left me-1"></i> Back to Dashboard
                </a>
                <a href="${pageContext.request.contextPath}/BookingServlet?action=schedule" class="btn btn-primary-roomsync btn-sm">
                    <i class="bi bi-calendar-week me-1"></i> View Daily Schedule
                </a>
            </div>
        </header>

        <!-- Page Body -->
        <main class="container-fluid p-4">
            <!-- Filter Bar (Start Date, End Date, Room Filter) -->
            <div class="card-roomsync p-3 mb-4">
                <div class="row g-3 align-items-end">
                    <div class="col-12 col-sm-6 col-md-3">
                        <label class="form-label small text-muted fw-semibold mb-1">Start Date</label>
                        <input type="date" id="startDate" class="form-control form-control-sm">
                    </div>
                    <div class="col-12 col-sm-6 col-md-3">
                        <label class="form-label small text-muted fw-semibold mb-1">End Date</label>
                        <input type="date" id="endDate" class="form-control form-control-sm">
                    </div>
                    <div class="col-12 col-sm-6 col-md-3">
                        <label class="form-label small text-muted fw-semibold mb-1">Room / Space</label>
                        <select id="roomFilter" class="form-select form-select-sm">
                            <option value="all" selected>All Library Rooms (${fn:length(roomList)})</option>
                            <c:forEach var="r" items="${roomList}">
                                <option value="${r.roomId}"><c:out value="${r.roomName}"/></option>
                            </c:forEach>
                        </select>
                    </div>
                    <div class="col-12 col-sm-6 col-md-3 d-flex gap-2">
                        <button type="button" id="applyFilterBtn" class="btn btn-primary-roomsync btn-sm w-100">
                            <i class="bi bi-funnel me-1"></i> Apply Filter
                        </button>
                        <button type="button" id="resetFilterBtn" class="btn btn-outline-secondary btn-sm">
                            Reset
                        </button>
                    </div>
                </div>
            </div>

            <!-- Top KPI Summary Strip -->
            <div class="row g-3 mb-4">
                <div class="col-6 col-lg-3">
                    <div class="card-roomsync p-3 h-100">
                        <span class="text-muted small fw-medium">Total Reservations</span>
                        <h3 class="fw-bold my-1" id="kpiReservations">0</h3>
                        <span class="badge badge-confirmed rounded-pill px-2 py-1" id="kpiConfirmedSub">0 Active</span>
                    </div>
                </div>

                <div class="col-6 col-lg-3">
                    <div class="card-roomsync p-3 h-100">
                        <span class="text-muted small fw-medium">Room Utilization Rate</span>
                        <h3 class="fw-bold my-1 text-primary" id="kpiUtilization">0.0%</h3>
                        <span class="small text-muted" id="kpiAvgDuration">Avg. 0.0 hrs per booking</span>
                    </div>
                </div>

                <div class="col-6 col-lg-3">
                    <div class="card-roomsync p-3 h-100">
                        <span class="text-muted small fw-medium">Peak Booking Hours</span>
                        <h3 class="fw-bold my-1 text-warning" id="kpiPeakHour">-</h3>
                        <span class="small text-muted" id="kpiBusiestDay">Busiest day: -</span>
                    </div>
                </div>

                <div class="col-6 col-lg-3">
                    <div class="card-roomsync p-3 h-100">
                        <span class="text-muted small fw-medium">Top Utilized Room</span>
                        <h3 class="fw-bold my-1 text-success" id="kpiTopRoom">-</h3>
                        <span class="small text-muted" id="kpiTopRoomCount">0 bookings</span>
                    </div>
                </div>
            </div>

            <!-- Row 1: Total Bookings by Room & Room Utilization Percentage -->
            <div class="row g-4 mb-4">
                <!-- Total Bookings by Room -->
                <div class="col-12 col-lg-7">
                    <div class="card-roomsync p-4 h-100">
                        <div class="d-flex justify-content-between align-items-center mb-3">
                            <div>
                                <h6 class="fw-bold mb-0">Total Bookings by Room</h6>
                                <small class="text-muted">Comparison of total reservations across library rooms</small>
                            </div>
                            <span class="badge bg-light text-dark border">Live Data</span>
                        </div>
                        <div style="height: 300px;">
                            <canvas id="bookingsByRoomChart"></canvas>
                        </div>
                    </div>
                </div>

                <!-- Room Utilization Percentage -->
                <div class="col-12 col-lg-5">
                    <div class="card-roomsync p-4 h-100">
                        <div class="d-flex justify-content-between align-items-center mb-3">
                            <div>
                                <h6 class="fw-bold mb-0">Room Utilization Percentage</h6>
                                <small class="text-muted">Occupancy share by library room</small>
                            </div>
                        </div>

                        <div style="height: 185px;" class="mb-3">
                            <canvas id="utilizationDoughnutChart"></canvas>
                        </div>

                        <!-- Progress Breakdown (Dijana secara dinamik oleh script.js) -->
                        <div class="small" id="roomShareBreakdown"></div>
                    </div>
                </div>
            </div>

            <!-- Row 2: Booking Heatmap & Peak Booking Hours -->
            <div class="row g-4">
                <!-- Booking Heatmap -->
                <div class="col-12 col-lg-6">
                    <div class="card-roomsync p-4 h-100">
                        <div class="d-flex flex-wrap justify-content-between align-items-center gap-2 mb-3">
                            <div>
                                <h6 class="fw-bold mb-0">Booking Heatmap</h6>
                                <small class="text-muted">Reservation count density by day &amp; time slot</small>
                            </div>
                            <!-- Heatmap Legend -->
                            <div class="d-flex align-items-center gap-3 small">
                                <span><span class="legend-box heat-low me-1"></span>0</span>
                                <span><span class="legend-box heat-mid me-1"></span>1</span>
                                <span><span class="legend-box heat-high me-1"></span>2+</span>
                            </div>
                        </div>

                        <div class="table-responsive">
                            <table class="table table-borderless heatmap-table align-middle mb-0">
                                <thead>
                                    <tr>
                                        <th class="text-start">Time</th>
                                        <th>Mon</th>
                                        <th>Tue</th>
                                        <th>Wed</th>
                                        <th>Thu</th>
                                        <th>Fri</th>
                                        <th>Sat</th>
                                        <th>Sun</th>
                                    </tr>
                                </thead>
                                <tbody id="heatmapBody"></tbody>
                            </table>
                        </div>
                    </div>
                </div>

                <!-- Peak Booking Hours -->
                <div class="col-12 col-lg-6">
                    <div class="card-roomsync p-4 h-100">
                        <div class="d-flex justify-content-between align-items-center mb-3">
                            <div>
                                <h6 class="fw-bold mb-0">Peak Booking Hours</h6>
                                <small class="text-muted">Hourly reservation volume across operating hours (8 AM – 8 PM)</small>
                            </div>
                            <span class="badge badge-maintenance rounded-pill px-2 py-1" id="peakBadge">Peak: -</span>
                        </div>
                        <div style="height: 310px;">
                            <canvas id="peakHoursChart"></canvas>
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

<!-- Bootstrap JS & Chart.js -->
<script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/js/bootstrap.bundle.min.js"></script>
<script src="https://cdn.jsdelivr.net/npm/chart.js@4.4.3/dist/chart.umd.min.js"></script>
<script src="${pageContext.request.contextPath}/assets/js/sidebar_librarian.js"></script>

<script>
    // Suntik data sebenar dari JavaDB untuk dibaca oleh script.js
    window.ROOMSYNC_DATA = {
        rooms: [
            <c:forEach var="r" items="${roomList}" varStatus="st">
            {
                id: ${r.roomId},
                name: "<c:out value='${r.roomName}'/>",
                capacity: ${r.capacity},
                status: "<c:out value='${r.roomStatus}'/>"
            }${!st.last ? ',' : ''}
            </c:forEach>
        ],
        bookings: [
            <c:forEach var="b" items="${bookingList}" varStatus="st">
            {
                id: ${b.bookingId},
                roomId: ${b.roomId},
                roomName: "<c:out value='${b.roomName}'/>",
                date: "${b.bookingDate}",
                startTime: "${b.startTime}",
                endTime: "${b.endTime}",
                pax: ${b.pax},
                status: "${b.bookingStatus}"
            }${!st.last ? ',' : ''}
            </c:forEach>
        ]
    };
</script>
<script src="${pageContext.request.contextPath}/assets/js/script.js"></script>
<script>
(function () {
    const start = document.getElementById('startDate');
    const end = document.getElementById('endDate');

    // format yyyy-mm-dd ikut waktu tempatan
    function format(d) {
        return d.getFullYear() + '-' +
               String(d.getMonth() + 1).padStart(2, '0') + '-' +
               String(d.getDate()).padStart(2, '0');
    }

    end.disabled = true;    // disabled selagi start date belum dipilih

    start.addEventListener('change', function () {
        end.disabled = !start.value;
        if (!start.value) {
            end.value = '';
            return;
        }
        const next = new Date(start.value + 'T00:00:00');
        next.setDate(next.getDate() + 1);
        end.min = format(next);   // end date mesti selepas start date
        if (end.value && end.value < end.min) end.value = '';
    });

    // kalau user taip end date secara manual
    end.addEventListener('blur', function () {
        if (end.value && end.value < end.min) end.value = '';
    });

    document.getElementById('resetFilterBtn').addEventListener('click', function () {
        start.value = '';
        end.value = '';
        end.disabled = true;
    });
})();
</script>
</body>
</html>