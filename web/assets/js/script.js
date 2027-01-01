/*
- RoomSync Global UI & Page Scripts (Java Web MVC + JavaDB Edition)
- Combines all UI functions for Student and Librarian pages without DOM conflicts.
 */


document.addEventListener("DOMContentLoaded", function () {
    // 1. Global Functions
    setupSidebarToggle();
    setupLogoutButtons();
    setupPasswordToggles();
    setupMinBookingDate();
    setupTableLiveSearch();
    setupBackForwardCacheGuard();
    setupIdleAutoLogout();

    // 2. Student Page: booking_form.jsp
    setupStudentBookingForm();

    // 3. Librarian Page: librarian_dashboard.jsp
    setupLibrarianDashboard();

    // 4. Librarian Page: manage_rooms.jsp
    setupManageRoomsPage();

    // 5. Librarian Page: update_room_status.jsp
    setupUpdateRoomStatusPage();

    // 6. Librarian Page: daily_schedule.jsp
    setupDailySchedulePage();

    // 7. Librarian Page: booking_analytics.jsp
    setupBookingAnalyticsPage();
});

/* ==========================================================================
1. GLOBAL FUNCTIONS (LOGOUT, LOGIN, REGISTER, MIN DATE & TABLE SEARCH)
   ========================================================================== */

/**
- Clears client-side session storage when any logout button is clicked
- so the redirect to LogoutServlet cleanly ends both client and server sessions.
 */
function setupLogoutButtons() {
    const logoutElements = document.querySelectorAll("#topLogoutBtn, #logoutBtn, .logout-btn");
    logoutElements.forEach((el) => {
        el.addEventListener("click", function () {
            sessionStorage.removeItem("roomSyncCurrentUser");
            sessionStorage.clear();
        });
    });
}

/**
- Toggles the sidebar open/closed on both desktop and mobile views
- matching the rules in style.css (.sidebar.collapsed, .main-content.expanded, .sidebar.show).
 */
function setupSidebarToggle() {
    document.addEventListener("click", function (e) {
        const toggleBtn = e.target.closest("#sidebarToggle");
        if (!toggleBtn) return;

        const sidebar = document.getElementById("sidebar");
        const mainContent = document.querySelector(".main-content");
        if (!sidebar) return;

        if (window.innerWidth <= 991.98) {
            // Mobile view
            sidebar.classList.toggle("show");
        } else {
            // Desktop view
            sidebar.classList.toggle("collapsed");
            if (mainContent) {
                mainContent.classList.toggle("expanded");
            }
        }
    });
}

/**
- Toggles password input visibility on login and registration forms.
 */
function setupPasswordToggles() {
    const toggleButtons = document.querySelectorAll("[data-toggle-password]");
    toggleButtons.forEach((btn) => {
        btn.addEventListener("click", function () {
            const targetId = this.getAttribute("data-toggle-password");
            const input = document.getElementById(targetId);
            if (!input) return;

            const isPassword = input.type === "password";
            input.type = isPassword ? "text" : "password";

            const icon = this.querySelector("i");
            if (icon) {
                icon.classList.toggle("bi-eye", !isPassword);
                icon.classList.toggle("bi-eye-slash", isPassword);
            }
        });
    });
}

/**
- Restricts booking date inputs to today or future dates.
 */
function setupMinBookingDate() {
    const dateInputs = document.querySelectorAll('input[type="date"]#bookingDate');
    if (dateInputs.length === 0) return;

    const today = new Date();
    const yyyy = today.getFullYear();
    const mm = String(today.getMonth() + 1).padStart(2, "0");
    const dd = String(today.getDate()).padStart(2, "0");
    const todayStr = `${yyyy}-${mm}-${dd}`;

    dateInputs.forEach((input) => {
        if (!input.min) {
            input.min = todayStr;
        }
    });
}

/**
- Filters table rows dynamically based on live search input.
 */
function setupTableLiveSearch() {
    const searchInput = document.getElementById("tableSearchInput");
    const tableBody = document.getElementById("bookingTableBody") || document.getElementById("roomTableBody");
    if (!searchInput || !tableBody) return;

    searchInput.addEventListener("input", function () {
        const keyword = this.value.trim().toLowerCase();
        const rows = tableBody.querySelectorAll("tr");

        rows.forEach((row) => {
            const text = row.textContent.toLowerCase();
            row.style.display = text.includes(keyword) ? "" : "none";
        });
    });
}

/**
 * Forces a page reload if restored from browser back-forward cache (bfcache)
 * so logged-out users cannot view stale protected pages using arrow buttons.
 */
function setupBackForwardCacheGuard() {
    window.addEventListener("pageshow", function (event) {
        if (event.persisted) {
            window.location.reload();
        }
    });
}

/**
 * Automatically logs out the user after a period of inactivity.
 * Only runs on protected pages (ignores login, register, reset password, and index).
 */
function setupIdleAutoLogout() {
    const path = window.location.pathname.toLowerCase();
    const isPublicPage = path.endsWith("/login.jsp") ||
                         path.endsWith("/register.jsp") ||
                         path.endsWith("/reset_password.jsp") ||
                         path.endsWith("/index.jsp") ||
                         path.endsWith("/roomsync/");
    if (isPublicPage) return;

    // Set idle timeout in milliseconds (e.g., 10 minutes = 10 * 60 * 1000)
    // For quick testing, temporarily change this to 10000 (10 seconds)
    const IDLE_TIMEOUT = 10 * 60 * 1000;
    let idleTimer;

    function getLogoutUrl() {
        const pathParts = window.location.pathname.split("/");
        const contextPath = pathParts.length > 1 ? "/" + pathParts[1] : "";
        return contextPath + "/LogoutServlet";
    }

    function resetIdleTimer() {
        clearTimeout(idleTimer);
        idleTimer = setTimeout(function () {
            sessionStorage.removeItem("roomSyncCurrentUser");
            sessionStorage.clear();
            alert("Your session has expired due to inactivity.");
            window.location.href = getLogoutUrl();
        }, IDLE_TIMEOUT);
    }

    const events = ["mousemove", "mousedown", "keypress", "scroll", "touchstart", "click"];
    events.forEach(function (event) {
        document.addEventListener(event, resetIdleTimer, true);
    });

    resetIdleTimer();
}


/* ==========================================================================
1. STUDENT: BOOKING FORM (booking_form.jsp)
   ========================================================================== */

function setupStudentBookingForm() {
    const bookingForm = document.getElementById("bookingForm");
    const roomSelect = document.getElementById("roomSelect");
    const summaryTitle = document.getElementById("summaryRoomTitle");
    const summaryMeta = document.getElementById("summaryRoomMeta");
    const summaryFacilities = document.getElementById("summaryFacilities");
    const summaryBadge = document.getElementById("summaryStatusBadge");
    const paxInput = document.getElementById("pax");
    const startTimeSelect = document.getElementById("startTime");
    const durationSelect = document.getElementById("duration");

    if (!bookingForm || !roomSelect || !summaryTitle) return;

    function getTodayLocalDate() {
        const today = new Date();
        const yyyy = today.getFullYear();
        const mm = String(today.getMonth() + 1).padStart(2, "0");
        const dd = String(today.getDate()).padStart(2, "0");
        return `${yyyy}-${mm}-${dd}`;
    }

    // Disable past dates in the booking date picker
    const dateInput = document.getElementById("bookingDate");
    if (dateInput) {
        const minDate = getTodayLocalDate();
        dateInput.setAttribute("min", minDate);

        // Set today's date as the default value if no date is selected
        if (!dateInput.value) {
            dateInput.value = minDate;
        }
    }

    // Store the latest booked slots to check for updates every 30 seconds without repeated fetching
    let currentBookedSlots = [];

    // Update the room summary card and maximum capacity
    function updateRoomSummary() {
        const selectedOption = roomSelect.options[roomSelect.selectedIndex];
        if (!selectedOption || !selectedOption.value) return;

        const roomName = selectedOption.getAttribute("data-room-name") || "Selected Room";
        const capacity = selectedOption.getAttribute("data-capacity") || "30";
        const facilities = selectedOption.getAttribute("data-facilities") || "Standard study amenities.";
        const status = selectedOption.getAttribute("data-status") || "AVAILABLE";

        summaryTitle.textContent = roomName;
        if (summaryMeta) summaryMeta.textContent = "Maximum capacity: " + capacity + " student(s).";
        if (summaryFacilities) summaryFacilities.textContent = facilities;
        if (summaryBadge) summaryBadge.textContent = status.charAt(0) + status.slice(1).toLowerCase();
        if (paxInput) paxInput.max = capacity;
    }

    function toMinutes(hhmm) {
        const parts = hhmm.split(":");
        return parseInt(parts[0], 10) * 60 + parseInt(parts[1], 10);
    }

    // Check both past time slots and booked time slots
    function applySlotStates() {
        if (!startTimeSelect) return;

        const now = new Date();
        const currentHour = now.getHours(); // Example: 1:58 PM = 13, 2:00 PM = 14
        const todayStr = getTodayLocalDate();
        const isToday = !dateInput || !dateInput.value || dateInput.value === todayStr;

        const durationHours = durationSelect ? parseFloat(durationSelect.value || "1") : 1;
        const durationMins = durationHours * 60;

        Array.from(startTimeSelect.options).forEach(opt => {
            if (!opt.value) return;

            // Store the original text once so it can be restored later
            if (!opt.dataset.originalText) {
                opt.dataset.originalText = opt.textContent;
            }

            const slotHour = parseInt(opt.value.substring(0, 2), 10); // Example: "13:00:00" = 13
            const slotStart = toMinutes(opt.value.substring(0, 5));
            const slotEnd = slotStart + durationMins;

            const isPast = isToday && slotHour < currentHour;
            const isOverlapping = currentBookedSlots.some(b => {
                const bookedStart = toMinutes(b.start);
                const bookedEnd = toMinutes(b.end);
                return slotStart < bookedEnd && slotEnd > bookedStart;
            });

            if (isOverlapping) {
                // Already booked (append "(Booked)" next to the time and disable it)
                opt.disabled = true;
                opt.textContent = opt.dataset.originalText + " (Booked)";
            } else if (isPast) {
                // Time has passed and not booked (disable only, without adding any "Past" label)
                opt.disabled = true;
                opt.textContent = opt.dataset.originalText;
            } else {
                // Still available and not booked
                opt.disabled = false;
                opt.textContent = opt.dataset.originalText;
            }
        });

        // Clear the selected option if its time slot becomes disabled
        if (startTimeSelect.selectedOptions[0] && startTimeSelect.selectedOptions[0].disabled) {
            startTimeSelect.value = "";
        }
    }

    function checkAndDisableBookedSlots() {
        // Update the time slots first, even if no room has been selected
        applySlotStates();

        if (!dateInput || !startTimeSelect || !roomSelect.value || !dateInput.value) return;

        const ctx = (typeof getContextPath === "function") ? getContextPath() : "";
        const url = `${ctx}/BookingServlet?action=bookedSlots&roomId=${encodeURIComponent(roomSelect.value)}&date=${encodeURIComponent(dateInput.value)}`;

        fetch(url)
            .then(res => res.json())
            .then(bookedSlots => {
                currentBookedSlots = bookedSlots || [];
                applySlotStates();
            })
            .catch(err => console.error("Error loading booked slots:", err));
    }

    roomSelect.addEventListener("change", updateRoomSummary);
    roomSelect.addEventListener("change", checkAndDisableBookedSlots);
    if (dateInput) dateInput.addEventListener("change", checkAndDisableBookedSlots);
    if (durationSelect) durationSelect.addEventListener("change", applySlotStates);

    // Run when the page first loads
    updateRoomSummary();
    checkAndDisableBookedSlots();

    // Automatically update every 30 seconds to disable past time slots
    setInterval(applySlotStates, 30000);
}


/* ==========================================================================
2. LIBRARIAN: DASHBOARD (librarian_dashboard.jsp)
   ========================================================================== */

function setupLibrarianDashboard() {

    const chartCanvas = document.getElementById("bookingStatsChart");
    const kpiTodayEl = document.getElementById("kpiBookingsToday");

    if (!chartCanvas && !kpiTodayEl) return;

    const data = window.ROOMSYNC_DATA || {};

    // Display total bookings for today
    if (kpiTodayEl) {
        const totalToday = data.totalBookingsToday || 0;
        kpiTodayEl.textContent = totalToday;
    }

    // Initialize Booking Statistics Chart
    if (chartCanvas) {

        if (typeof Chart === "undefined") {
            console.error("Chart.js was not loaded.");
            return;
        }

        if (!window.ROOMSYNC_DATA) {
            console.error("RoomSync booking data was not found.");
            return;
        }

        const chartLabels = data.labels || [];
        const chartCounts = data.dailyBookingCounts || [];

        new Chart(chartCanvas, {

            type: "line",

            data: {

                labels: chartLabels,

                datasets: [{

                    label: "Total Bookings",

                    data: chartCounts,

                    borderColor: "#0d6efd",

                    backgroundColor: "rgba(13, 110, 253, 0.15)",

                    borderWidth: 3,

                    tension: 0.4,

                    fill: true,

                    pointBackgroundColor: "#0d6efd",

                    pointBorderColor: "#ffffff",

                    pointBorderWidth: 2,

                    pointRadius: 5,

                    pointHoverRadius: 7

                }]

            },

            options: {

                responsive: true,

                maintainAspectRatio: false,

                plugins: {

                    legend: {
                        display: true,
                        position: "top"
                    },

                    tooltip: {
                        enabled: true
                    }

                },

                scales: {

                    y: {

                        beginAtZero: true,

                        ticks: {
                            precision: 0,
                            stepSize: 1
                        },

                        title: {
                            display: true,
                            text: "Number of Bookings"
                        }

                    },

                    x: {

                        title: {
                            display: true,
                            text: "Date"
                        }

                    }

                }

            }

        });
    }
}

/* ==========================================================================
3. LIBRARIAN: MANAGE ROOMS (manage_rooms.jsp)
   ========================================================================== */

function setupManageRoomsPage() {
    const roomsTable = document.getElementById("roomsTable");
    if (!roomsTable) return;

    // 1. Populate Edit Modal when Edit button is clicked
    document.querySelectorAll(".btn-edit-modal").forEach(function (btn) {
        btn.addEventListener("click", function () {
            document.getElementById("editRoomId").value = this.dataset.id;
            document.getElementById("editRoomName").value = this.dataset.name;
            document.getElementById("editCapacity").value = this.dataset.capacity;
            document.getElementById("editFacilities").value = this.dataset.facilities;
            document.getElementById("editRoomStatus").value = this.dataset.status;
        });
    });

    // 2. Populate Delete Modal when Delete button is clicked
    document.querySelectorAll(".btn-delete-modal").forEach(function (btn) {
        btn.addEventListener("click", function () {
            document.getElementById("deleteRoomId").value = this.dataset.id;
            document.getElementById("deleteRoomLabel").textContent =
                "RM-" + this.dataset.id + " (" + this.dataset.name + ")";
        });
    });

    // 3. Search Filter and Status Pill Buttons on the table
    const searchInput = document.getElementById("roomSearchInput");
    const pillButtons = document.querySelectorAll(".status-pill-btn");
    const rows = document.querySelectorAll(".room-item-row");
    const visibleCount = document.getElementById("visibleCount");
    const emptyFilterRow = document.getElementById("emptyFilterRow");
    let activeStatus = "ALL";

    function applyFilters() {
        const q = (searchInput && searchInput.value ? searchInput.value : "").toLowerCase().trim();
        let count = 0;

        rows.forEach(function (row) {
            const matchText =
                (row.dataset.id || "").includes(q) ||
                (row.dataset.name || "").includes(q) ||
                (row.dataset.facilities || "").includes(q);
            const matchStatus = (activeStatus === "ALL") || (row.dataset.status === activeStatus);

            if (matchText && matchStatus) {
                row.style.display = "";
                count++;
            } else {
                row.style.display = "none";
            }
        });

        if (visibleCount) {
            visibleCount.textContent = count;
        }
        if (emptyFilterRow) {
            emptyFilterRow.style.display = (rows.length > 0 && count === 0) ? "" : "none";
        }
    }

    pillButtons.forEach(function (pill) {
        pill.addEventListener("click", function () {
            pillButtons.forEach(function (b) {
                b.classList.remove("active");
            });
            this.classList.add("active");
            activeStatus = this.getAttribute("data-status") || "ALL";
            applyFilters();
        });
    });

    if (searchInput) {
        searchInput.addEventListener("input", applyFilters);
    }
}

/* ==========================================================================
4. LIBRARIAN: UPDATE ROOM STATUS (update_room_status.jsp)
   ========================================================================== */

function setupUpdateRoomStatusPage() {
    const updateForm = document.getElementById("updateStatusForm");
    const select = document.getElementById("roomSelect");
    if (!updateForm || !select) return;

    const effectiveDateInput = document.getElementById("effectiveDate");
    if (effectiveDateInput && !effectiveDateInput.value) {
        effectiveDateInput.value = new Date().toISOString().split("T")[0];
    }

    function updateRoomPreview() {
        if (select.selectedIndex === -1) return;

        const opt = select.options[select.selectedIndex];
        const code = opt.getAttribute("data-code") || "-";
        const name = opt.getAttribute("data-name") || "-";
        const capacity = opt.getAttribute("data-capacity") || "-";
        const status = opt.getAttribute("data-status") || "AVAILABLE";
        const facilities = opt.getAttribute("data-facilities") || "-";
        const desc = opt.getAttribute("data-desc") || "-";

        document.getElementById("previewCode").textContent = code;
        document.getElementById("previewIdVal").textContent = code;
        document.getElementById("previewName").textContent = name;
        document.getElementById("previewCapacity").textContent = capacity;
        document.getElementById("previewFacilities").textContent = facilities;
        document.getElementById("previewNote").textContent = desc;

        const badge = document.getElementById("previewBadge");
        badge.textContent = status;
        badge.className = "badge rounded-pill px-3 py-2 " +
            (status === "AVAILABLE" ? "badge-available" :
            (status === "MAINTENANCE" ? "badge-maintenance" : "badge-confirmed"));

        if (status === "MAINTENANCE") {
            document.getElementById("statusMaintenance").checked = true;
        } else if (status === "BOOKED") {
            document.getElementById("statusReserved").checked = true;
        } else {
            document.getElementById("statusAvailable").checked = true;
        }
    }

    updateRoomPreview();
    select.addEventListener("change", updateRoomPreview);
}


/* ==========================================================================
5. LIBRARIAN: DAILY SCHEDULE (daily_schedule.jsp)
   ========================================================================== */

function setupDailySchedulePage() {

    const timelineBody = document.getElementById("timelineBody");
    const dateInput = document.getElementById("scheduleDateInput");

    if (!timelineBody || !dateInput) return;

    const data = window.ROOMSYNC_DATA || {};
    const dbRooms = data.rooms || [];
    const dbBookings = data.bookings || [];

    const hoursList = [8, 9, 10, 11, 12, 13, 14, 15, 16, 17, 18];

    if (dateInput.dataset.initialized === "true") return;
    dateInput.dataset.initialized = "true";

    // Get local date
    function getLocalDate(date) {
        const year = date.getFullYear();
        const month = String(date.getMonth() + 1).padStart(2, "0");
        const day = String(date.getDate()).padStart(2, "0");

        return `${year}-${month}-${day}`;
    }

    // Convert HH:mm:ss into minutes
    function toMinutes(timeStr) {
        if (!timeStr) return 0;

        const parts = timeStr.split(":");
        return Number(parts[0]) * 60 + Number(parts[1] || 0);
    }

    // Check whether a booking occupies the selected hour
    function bookingOccupiesHour(booking, hour) {
        const bookingStart = toMinutes(booking.startTime);
        const bookingEnd = toMinutes(booking.endTime);

        const slotStart = hour * 60;
        const slotEnd = slotStart + 60;

        return bookingStart < slotEnd && bookingEnd > slotStart;
    }

    // Format time into AM/PM
    function formatTimeLabel(timeStr) {
        if (!timeStr) return "-";

        const parts = timeStr.split(":");
        let hour = parseInt(parts[0], 10);
        const minute = parts[1] || "00";

        const ampm = hour >= 12 ? "PM" : "AM";
        hour = hour % 12 || 12;

        return `${String(hour).padStart(2, "0")}:${minute} ${ampm}`;
    }

    // Open booking details modal
    function openDetailsModal(booking) {

        document.getElementById("modalBookingId").textContent =
            "BK-" + booking.id;

        document.getElementById("modalStudentName").textContent =
            booking.studentName || "-";

        document.getElementById("modalStudentId").textContent =
            booking.userId || "-";

        document.getElementById("modalRoomName").textContent =
            booking.roomName || "-";

        document.getElementById("modalBookingDate").textContent =
            booking.date || "-";

        document.getElementById("modalTimeSlot").textContent =
            `${formatTimeLabel(booking.startTime)} – ${formatTimeLabel(booking.endTime)} (${booking.pax || "-"} Pax)`;

        document.getElementById("modalPurpose").textContent =
            booking.purpose || "-";

        document.getElementById("modalBookingSubtitle").textContent =
            "Reservation Information";

        const statusBadge = document.getElementById("modalBookingStatus");
        const status = String(booking.status || "").toUpperCase();

        statusBadge.textContent = status;

        statusBadge.className =
            "badge rounded-pill px-3 py-2 booking-status " +
            (status === "CANCELLED"
                ? "bg-danger text-white"
                : status === "COMPLETED"
                    ? "bg-success-subtle text-success"
                    : "bg-primary-subtle text-primary");

        const modalElement = document.getElementById("bookingDetailsModal");

        if (modalElement && typeof bootstrap !== "undefined") {
            bootstrap.Modal.getOrCreateInstance(modalElement).show();
        }
    }

    // Render schedule
    function renderSchedule() {

        const selectedDate = dateInput.value;
        if (!selectedDate) return;

        const formattedDateLabel =
            document.getElementById("formattedDateLabel");

        const searchEl =
            document.getElementById("timelineRoomSearch");

        const searchKeyword = searchEl
            ? searchEl.value.trim().toLowerCase()
            : "";

        if (formattedDateLabel) {
            const dateObj = new Date(selectedDate + "T00:00:00");

            formattedDateLabel.textContent =
                dateObj.toLocaleDateString("en-MY", {
                    weekday: "short",
                    day: "2-digit",
                    month: "short",
                    year: "numeric"
                });
        }

        // Get bookings for selected date
        const dayBookings = dbBookings.filter(b =>
            String(b.date || "").trim().substring(0, 10) === selectedDate
        );

        timelineBody.innerHTML = "";

        // Filter rooms
        const filteredRooms = dbRooms.filter(room =>
            String(room.name || "").toLowerCase().includes(searchKeyword)
        );

        filteredRooms.forEach(room => {

            const tr = document.createElement("tr");

            let rowHtml = `
                <td class="room-col fw-semibold">
                    ${room.name || "-"}
                    <br>
                    <small class="text-muted fw-normal">
                        Max ${room.capacity || "-"} Pax
                    </small>
                </td>
            `;

            hoursList.forEach(hour => {

                // Maintenance room
                if (String(room.status || "").toUpperCase() === "MAINTENANCE") {

                    rowHtml += `
                        <td>
                            <div class="slot-cell slot-unavailable"
                                 title="Under Maintenance">
                                Maint.
                            </div>
                        </td>
                    `;

                    return;
                }

                // Find all bookings occupying this hour
                // CANCELLED bookings are included.
                const roomHourBookings = dayBookings.filter(b =>
                    Number(b.roomId) === Number(room.id) &&
                    bookingOccupiesHour(b, hour)
                );

                // Prefer active booking if bookings overlap.
                // If only cancelled booking exists, display it.
                const match =
                    roomHourBookings.find(b =>
                        String(b.status || "").toUpperCase() !== "CANCELLED"
                    ) || roomHourBookings[0];

                if (match) {

                    const status =
                        String(match.status || "").toUpperCase();

                    const slotClass =
                        status === "CANCELLED"
                            ? "slot-cancelled"
                            : status === "COMPLETED"
                                ? "slot-completed"
                                : "slot-booked";

                    const firstName =
                        (match.studentName || "Booked").split(" ")[0];

                    rowHtml += `
                        <td>
                            <div class="slot-cell ${slotClass} cursor-pointer"
                                 data-booking-id="${match.id}"
                                 title="${status}: ${match.studentName || "Booked"}">
                                ${firstName}
                            </div>
                        </td>
                    `;

                } else {

                    rowHtml += `
                        <td>
                            <div class="slot-cell slot-available"
                                 title="Available">
                            </div>
                        </td>
                    `;
                }

            });

            tr.innerHTML = rowHtml;
            timelineBody.appendChild(tr);
        });

        // Timeline booking click event
        timelineBody.querySelectorAll("[data-booking-id]").forEach(el => {

            el.style.cursor = "pointer";

            el.addEventListener("click", function () {

                const bookingId = Number(this.getAttribute("data-booking-id"));

                const found = dayBookings.find(b =>
                    Number(b.id) === bookingId
                );

                if (found) openDetailsModal(found);
            });
        });

        // Booking list
        const tableBody = document.getElementById("bookingTableBody");
        const totalBookingsCount =
            document.getElementById("totalBookingsCount");

        if (!tableBody) return;

        tableBody.innerHTML = "";

        if (totalBookingsCount) {
            totalBookingsCount.textContent =
                `${dayBookings.length} Bookings Found`;
        }

        if (dayBookings.length === 0) {
            tableBody.innerHTML = `
                <tr>
                    <td colspan="7" class="text-center text-muted py-4">
                        No reservations found for ${selectedDate}.
                    </td>
                </tr>
            `;
            return;
        }

        dayBookings.forEach(b => {

            const status = String(b.status || "").toUpperCase();

            let badgeClass = "";

            if (status === "CANCELLED") {
                badgeClass = "bg-danger text-white border border-danger";
            } else if (status === "COMPLETED") {
                badgeClass =
                    "bg-success-subtle text-success border border-success-subtle";
            } else {
                badgeClass =
                    "bg-primary-subtle text-primary border border-primary-subtle";
            }

            const tr = document.createElement("tr");

            tr.innerHTML = `
                <td class="fw-semibold">BK-${b.id}</td>
                <td>${b.studentName || "-"}</td>
                <td>${b.roomName || "-"}</td>
                <td>${b.date || "-"}</td>
                <td>
                    ${formatTimeLabel(b.startTime)}
                    –
                    ${formatTimeLabel(b.endTime)}
                </td>
                <td>
                    <span class="badge ${badgeClass} rounded-pill px-3 py-1">
                        ${status}
                    </span>
                </td>
                <td class="text-end">
                    <button type="button"
                            class="btn btn-outline-primary btn-sm view-detail-btn"
                            data-id="${b.id}">
                        <i class="bi bi-eye me-1"></i>
                        Details
                    </button>
                </td>
            `;

            tableBody.appendChild(tr);
        });

        // Details button event
        tableBody.querySelectorAll(".view-detail-btn").forEach(btn => {

            btn.addEventListener("click", function () {

                const bookingId = Number(this.dataset.id);

                const found = dayBookings.find(b =>
                    Number(b.id) === bookingId
                );

                if (found) openDetailsModal(found);
            });
        });
    }

    // Change date
    function shiftDate(days) {

        const currentDate = dateInput.value
            ? new Date(dateInput.value + "T00:00:00")
            : new Date();

        currentDate.setDate(currentDate.getDate() + days);
        dateInput.value = getLocalDate(currentDate);

        renderSchedule();
    }

    // Initialize date
    if (!dateInput.value) {
        dateInput.value = getLocalDate(new Date());
    }

    renderSchedule();

    // Today button
    const todayBtn = document.getElementById("todayBtn");

    if (todayBtn) {
        todayBtn.addEventListener("click", function () {
            dateInput.value = getLocalDate(new Date());
            renderSchedule();
        });
    }

    // Previous day
    const prevDateBtn = document.getElementById("prevDateBtn");

    if (prevDateBtn) {
        prevDateBtn.addEventListener("click", function () {
            shiftDate(-1);
        });
    }

    // Next day
    const nextDateBtn = document.getElementById("nextDateBtn");

    if (nextDateBtn) {
        nextDateBtn.addEventListener("click", function () {
            shiftDate(1);
        });
    }

    // Manual date selection
    dateInput.addEventListener("change", renderSchedule);

    // Room search
    const roomSearch = document.getElementById("timelineRoomSearch");

    if (roomSearch) {
        roomSearch.addEventListener("input", renderSchedule);
    }
}



/* ==========================================================================
6. LIBRARIAN: BOOKING ANALYTICS (booking_analytics.jsp)
   ========================================================================== */

function setupBookingAnalyticsPage() {
    const barCanvas = document.getElementById("bookingsByRoomChart");
    if (!barCanvas) return;

    const data = window.ROOMSYNC_DATA || {};
    const dbRooms = data.rooms || [];
    const dbBookings = data.bookings || [];

    let barChartInstance = null;
    let doughnutChartInstance = null;
    let peakChartInstance = null;

    function parseHours(startStr, endStr) {
        if (!startStr || !endStr) return 1;
        const s = startStr.split(":").map(Number);
        const e = endStr.split(":").map(Number);
        return Math.max(0.5, (e[0] + e[1] / 60) - (s[0] + s[1] / 60));
    }

    function renderAnalytics() {
        const startDate = document.getElementById("startDate").value;
        const endDate = document.getElementById("endDate").value;
        const roomFilter = document.getElementById("roomFilter").value;

        const filtered = dbBookings.filter(b => {
            if (startDate && b.date < startDate) return false;
            if (endDate && b.date > endDate) return false;
            if (roomFilter !== "all" && String(b.roomId) !== roomFilter) return false;
            return true;
        });

        const activeBookings = filtered.filter(b => b.status !== "CANCELLED");

        // 1. KPI: Total Reservations
        document.getElementById("kpiReservations").textContent = filtered.length;
        document.getElementById("kpiConfirmedSub").textContent = activeBookings.length + " Active / Confirmed";

        // 2. KPI: Utilization Rate & Average Duration
        let totalHours = 0;
        activeBookings.forEach(b => totalHours += parseHours(b.startTime, b.endTime));
        const avgDur = activeBookings.length > 0 ? (totalHours / activeBookings.length) : 0;
        const roomCount = roomFilter === "all" ? Math.max(1, dbRooms.length) : 1;
        const utilPct = Math.min(100, (totalHours / (roomCount * 84)) * 100);
        document.getElementById("kpiUtilization").textContent = utilPct.toFixed(1) + "%";
        document.getElementById("kpiAvgDuration").textContent = "Avg. " + avgDur.toFixed(1) + " hrs per booking";

        // 3. Booking Count by Room
        const roomCounts = {};

        dbRooms.forEach(room => {
            roomCounts[String(room.id)] = 0;
        });

        // Count bookings using roomId
        activeBookings.forEach(b => {
            const roomId = String(b.roomId);

            if (Object.prototype.hasOwnProperty.call(roomCounts, roomId)) {
                roomCounts[roomId]++;
            }
        });

        let topRoom = "-";
        let topCount = 0;

        dbRooms.forEach(room => {
            const count = roomCounts[String(room.id)] || 0;

            if (count > topCount) {
                topCount = count;
                topRoom = room.name;
            }
        });

        document.getElementById("kpiTopRoom").textContent = topRoom;
        document.getElementById("kpiTopRoomCount").textContent =topCount + " active bookings";
    
        // 4. Peak Hours & Busiest Day
        const hourSlots = [8, 10, 12, 14, 16, 18, 20];
        const hourLabels = ["08:00 AM", "10:00 AM", "12:00 PM", "02:00 PM", "04:00 PM", "06:00 PM", "08:00 PM"];
        const hourlyCounts = new Array(hourSlots.length).fill(0);
        const dayNames = ["Sun", "Mon", "Tue", "Wed", "Thu", "Fri", "Sat"];
        const dayCounts = [0, 0, 0, 0, 0, 0, 0];
        const heatmapMatrix = Array.from({ length: hourSlots.length }, () => [0, 0, 0, 0, 0, 0, 0]);

        activeBookings.forEach(b => {
            const startH = parseInt(b.startTime.split(":")[0], 10);
            const dObj = new Date(b.date + "T00:00:00");
            const jsDay = dObj.getDay();
            dayCounts[jsDay]++;

            let slotIdx = hourSlots.findIndex(h => startH >= h && startH < h + 2);
            if (slotIdx === -1) slotIdx = 0;
            hourlyCounts[slotIdx]++;

            const monFirstIdx = (jsDay === 0) ? 6 : jsDay - 1;
            heatmapMatrix[slotIdx][monFirstIdx]++;
        });

        let maxHourIdx = 0;
        hourlyCounts.forEach((c, idx) => { if (c > hourlyCounts[maxHourIdx]) maxHourIdx = idx; });
        const peakLabel = hourlyCounts[maxHourIdx] > 0 ? hourLabels[maxHourIdx] : "No Data";
        document.getElementById("kpiPeakHour").textContent = peakLabel;
        document.getElementById("peakBadge").textContent = "Peak: " + peakLabel;

        let maxDayIdx = 0;
        dayCounts.forEach((c, idx) => { if (c > dayCounts[maxDayIdx]) maxDayIdx = idx; });
        document.getElementById("kpiBusiestDay").textContent = "Busiest day: " + (dayCounts[maxDayIdx] > 0 ? dayNames[maxDayIdx] : "-");

        // 5. Bar Chart (Total Bookings by Room)

        // Labels and values follow the same room order
        const roomLabels = dbRooms.map(room => room.name);

        const roomValues = dbRooms.map(room =>
            roomCounts[String(room.id)] || 0
        );

        if (barChartInstance) {
            barChartInstance.destroy();
        }

        barChartInstance = new Chart(barCanvas, {
            type: "bar",

            data: {
                labels: roomLabels,

                datasets: [{
                    label: "Bookings",
                    data: roomValues,
                    backgroundColor: "#2563eb",
                    borderRadius: 6
                }]
            },

            options: {
                responsive: true,
                maintainAspectRatio: false,

                plugins: {
                    legend: {
                        display: false
                    }
                },

                scales: {
                    y: {
                        beginAtZero: true,
                        ticks: {
                            precision: 0
                        }
                    }
                }
            }
        });

        /// 6. Doughnut Chart & Progress Bars
        const colors = ["#2563eb", "#0dcaf0", "#198754", "#ffc107", "#6f42c1", "#fd7e14"];
        if (doughnutChartInstance) doughnutChartInstance.destroy();
        doughnutChartInstance = new Chart(document.getElementById("utilizationDoughnutChart"), {
            type: "doughnut",
            data: {
                labels: roomLabels,
                datasets: [{
                    data: roomValues,
                    backgroundColor: colors.slice(0, roomLabels.length)
                }]
            },
            options: {
                responsive: true,
                maintainAspectRatio: false,
                plugins: {
                    tooltip: {
                        callbacks: {
                            label: function (context) {
                                const label = context.label || "";
                                const value = Number(context.raw) || 0;
                                const values = context.dataset.data || [];
                                const total = values.reduce((sum, v) => sum + (Number(v) || 0), 0);
                                const pct = total > 0 ? ((value / total) * 100).toFixed(1) : "0.0";
                                return `${label}: ${pct}% (${value})`;
                            }
                        }
                    }
                }
            }
        });
                // 7. Booking Heatmap
        const heatmapBody = document.getElementById("heatmapBody");

        const timeLabels = [
            "08:00 AM - 10:00 AM",
            "10:00 AM - 12:00 PM",
            "12:00 PM - 02:00 PM",
            "02:00 PM - 04:00 PM",
            "04:00 PM - 06:00 PM",
            "06:00 PM - 08:00 PM",
            "08:00 PM - 10:00 PM"
        ];

        const weekdays = ["Mon", "Tue", "Wed", "Thu", "Fri", "Sat", "Sun"];

        heatmapBody.innerHTML = "";

        for (let i = 0; i < hourSlots.length; i++) {

            let row = `<tr>
                <td class="time-col">${timeLabels[i]}</td>`;

            for (let j = 0; j < 7; j++) {

                const count = heatmapMatrix[i][j];

                let heatClass = "heat-low";

                if (count === 1) {
                    heatClass = "heat-mid";
                } else if (count >= 2) {
                    heatClass = "heat-high";
                }

                row += `
                    <td class="text-center">
                        <div class="heatmap-cell ${heatClass}">
                            ${count}
                        </div>
                    </td>`;
            }

            row += "</tr>";

            heatmapBody.innerHTML += row;
        }
                // 8. Peak Booking Hours Chart
        const peakCanvas = document.getElementById("peakHoursChart");

        if (peakChartInstance) {
            peakChartInstance.destroy();
        }

        peakChartInstance = new Chart(peakCanvas, {
            type: "bar",

            data: {
                labels: hourLabels,

                datasets: [{
                    label: "Number of Bookings",
                    data: hourlyCounts,
                    backgroundColor: "#2563eb",
                    borderRadius: 6
                }]
            },

            options: {
                responsive: true,
                maintainAspectRatio: false,

                plugins: {
                    legend: {
                        display: false
                    }
                },

                scales: {
                    y: {
                        beginAtZero: true,

                        ticks: {
                            precision: 0
                        },

                        title: {
                            display: true,
                            text: "Number of Bookings"
                        }
                    },

                    x: {
                        title: {
                            display: true,
                            text: "Booking Time"
                        }
                    }
                }
            }
        });
        
    }

        // Display analytics when the page loads.
    renderAnalytics();

    // Apply selected filters.
    document.getElementById("applyFilterBtn")
        .addEventListener("click", function () {
            renderAnalytics();
        });

    // Reset filters and display all booking data.
    const resetFilterBtn = document.getElementById("resetFilterBtn");

if (resetFilterBtn) {
    resetFilterBtn.addEventListener("click", function () {

        document.getElementById("startDate").value = "";
        document.getElementById("endDate").value = "";
        document.getElementById("endDate").disabled = true;
        document.getElementById("roomFilter").value = "all";

        renderAnalytics();
    });
    }
    
    window.addEventListener('pageshow', function (event) {
    if (event.persisted) {
        window.location.reload();
    }
});
}