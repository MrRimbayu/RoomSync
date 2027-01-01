/* =========================================
   JS FOR STUDENT SIDEBAR (JSP & SERVLET)
   ========================================= */
function getContextPath() {
    const pathParts = window.location.pathname.split('/');
    // Example: /RoomSync/student/student_dashboard.jsp -> /RoomSync
    return pathParts.length > 1 && pathParts[1] ? '/' + pathParts[1] : '';
}

function renderSidebar() {
    const sidebarContainer = document.getElementById('sidebarContainer');
    const ctx = getContextPath();

    // 1. Inject sidebar HTML into <div id="sidebarContainer">
    if (sidebarContainer) {
        sidebarContainer.innerHTML = `
            <aside class="sidebar" id="sidebar">
                <a href="${ctx}/BookingServlet?action=dashboard" class="sidebar-brand">
                    <i class="bi bi-door-open-fill text-primary me-2"></i>
                    <span>RoomSync</span>
                </a>

                <div class="sidebar-nav">
                    <div class="sidebar-label">Student Menu</div>
                    <nav class="nav flex-column">
                        <a href="${ctx}/BookingServlet?action=dashboard" class="nav-link" data-page="dashboard">
                            <i class="bi bi-speedometer2"></i>
                            <span>Dashboard</span>
                        </a>
                        <a href="${ctx}/RoomServlet?action=list" class="nav-link" data-page="rooms">
                            <i class="bi bi-grid-3x3-gap"></i>
                            <span>Browse Rooms</span>
                        </a>
                        <a href="${ctx}/BookingServlet?action=form" class="nav-link" data-page="book">
                            <i class="bi bi-calendar-plus"></i>
                            <span>Book a Room</span>
                        </a>
                        <a href="${ctx}/BookingServlet?action=my" class="nav-link" data-page="bookings">
                            <i class="bi bi-journal-check"></i>
                            <span>My Bookings</span>
                        </a>
                    </nav>
                </div>

                <div class="sidebar-footer">
                    <a href="${ctx}/LogoutServlet" class="nav-link text-danger" onclick="logoutUser(); return false;">
                        <i class="bi bi-box-arrow-left"></i>
                        <span>Logout</span>
                    </a>
                </div>
            </aside>
        `;

        // 2. Highlight active menu item based on current JSP or Servlet action
        const pathname = window.location.pathname;
        const params = new URLSearchParams(window.location.search);
        const action = params.get('action') || '';
        let activeKey = 'dashboard';

        if (pathname.includes('room_list.jsp') || pathname.includes('room_details.jsp') ||
            (pathname.includes('RoomServlet') && (action === 'list' || action === 'details' || action === ''))) {
            activeKey = 'rooms';
        } else if (pathname.includes('booking_form.jsp') || pathname.includes('booking_confirmation.jsp') ||
            (pathname.includes('BookingServlet') && action === 'form')) {
            activeKey = 'book';
        } else if (pathname.includes('my_bookings.jsp') ||
            (pathname.includes('BookingServlet') && (action === 'my' || action === 'myBookings' || action === 'list' || action === ''))) {
            activeKey = 'bookings';
        } else if (pathname.includes('student_dashboard.jsp') ||
            (pathname.includes('BookingServlet') && action === 'dashboard')) {
            activeKey = 'dashboard';
        }

        sidebarContainer.querySelectorAll('.nav-link[data-page]').forEach(function (link) {
            if (link.getAttribute('data-page') === activeKey) {
                link.classList.add('active');
            }
        });
    }
}

// 3. Logout handler (clears server session via LogoutServlet and client session storage)
function logoutUser() {
    sessionStorage.removeItem('roomSyncCurrentUser');
    const ctx = getContextPath();
    window.location.href = `${ctx}/LogoutServlet`;
}

document.addEventListener('DOMContentLoaded', function () {
    renderSidebar();
});

window.addEventListener('pageshow', function (event) {
    if (event.persisted) {
        window.location.reload();
    }
});