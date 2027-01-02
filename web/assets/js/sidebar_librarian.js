/* =========================================
   JS FOR LIBRARIAN SIDEBAR (Java Web MVC Edition)
   ========================================= */

function getContextPath() {
    if (window.ROOMSYNC_DATA && window.ROOMSYNC_DATA.contextPath !== undefined) {
        return window.ROOMSYNC_DATA.contextPath;
    }
    const pathParts = window.location.pathname.split('/');
    const firstSegment = pathParts[1] || '';
    const rootEndpoints = [
        'RoomServlet', 'BookingServlet', 'LoginServlet',
        'RegisterServlet', 'LogoutServlet', 'AdminRoomServlet',
        'librarian', 'student', 'assets', 'index.jsp', 'login.jsp', 'register.jsp'
    ];
    if (firstSegment && !rootEndpoints.includes(firstSegment)) {
        return '/' + firstSegment;
    }
    return '';
}

function renderSidebar() {
    const sidebar = document.getElementById('sidebar');
    if (!sidebar) return;

    const ctx = getContextPath();

    sidebar.innerHTML = `
        <a href="${ctx}/BookingServlet?action=dashboard" class="sidebar-brand">
            <i class="bi bi-door-open-fill text-primary me-2"></i>
            <span>RoomSync</span>
        </a>

        <div class="sidebar-nav">
            <div class="sidebar-label">Librarian Menu</div>
            <nav class="nav flex-column">
                <a href="${ctx}/BookingServlet?action=dashboard" class="nav-link" data-menu="dashboard">
                    <i class="bi bi-speedometer2"></i>
                    <span>Dashboard</span>
                </a>
                <a href="${ctx}/RoomServlet?action=manage" class="nav-link" data-menu="manage">
                    <i class="bi bi-building-gear"></i>
                    <span>Manage Rooms</span>
                </a>
                <a href="${ctx}/BookingServlet?action=schedule" class="nav-link" data-menu="schedule"><i class="bi bi-calendar-check"></i>
                    <span>Daily Schedule</span>
                </a>
                <a href="${ctx}/BookingServlet?action=analytics" class="nav-link" data-menu="analytics">
                    <i class="bi bi-bar-chart-line"></i>
                    <span>Analytics</span>
                </a>
            </nav>
        </div>

        <div class="sidebar-footer">
            <a href="${ctx}/LogoutServlet" class="nav-link text-danger">
                <i class="bi bi-box-arrow-left"></i>
                <span>Logout</span>
            </a>
        </div>
    `;

    // Activate the menu item based on the URL parameter (?action=...) or the .jsp page name
    const params = new URLSearchParams(window.location.search);
    const action = params.get('action') || '';
    const pageName = window.location.pathname.split('/').pop() || '';

    let activeMenu = 'dashboard';
    if (action === 'manage' || action === 'statusForm' || pageName === 'manage_rooms.jsp' || pageName === 'update_room_status.jsp') {
        activeMenu = 'manage';
    } else if (action === 'schedule' || pageName === 'daily_schedule.jsp') {
        activeMenu = 'schedule';
    } else if (action === 'analytics' || pageName === 'booking_analytics.jsp' || pageName === 'booking.analytics.jsp') {
        activeMenu = 'analytics';
    } else if (action === 'dashboard' || pageName === 'librarian_dashboard.jsp') {
        activeMenu = 'dashboard';
    }

    sidebar.querySelectorAll('.nav-link[data-menu]').forEach(function (link) {
        if (link.getAttribute('data-menu') === activeMenu) {
            link.classList.add('active');
        }
    });

    /* Attach the sidebar toggle function to the button #sidebarToggle
    const toggleBtn = document.getElementById('sidebarToggle');
    if (toggleBtn) {
        toggleBtn.addEventListener('click', function () {
            sidebar.classList.toggle('collapsed');
            const mainContent = document.getElementById('mainContent');
            if (mainContent) {
                mainContent.classList.toggle('expanded');
            }
        });
    }*/
}

document.addEventListener('DOMContentLoaded', function () {
    renderSidebar();
});

window.addEventListener('pageshow', function (event) {
    if (event.persisted) {
        window.location.reload();
    }
});
