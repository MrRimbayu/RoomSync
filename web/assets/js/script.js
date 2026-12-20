/*
 * RoomSync Global UI & Page Scripts (Java Web MVC + JavaDB Edition)
 * Combines all UI functions for Student and Librarian pages without DOM conflicts.
 */

document.addEventListener("DOMContentLoaded", function () {
    // 1. Global Functions (Logout, Login, Register, Booking Form, Tables)
    setupLogoutButtons();
    setupPasswordToggles();
    setupMinBookingDate();
    setupTableLiveSearch();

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
 * Clears client-side session storage when any logout button is clicked
 * so the redirect to LogoutServlet cleanly ends both client and server sessions.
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
 * Toggles password input visibility on login and registration forms.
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
 * Restricts booking date inputs to today or future dates.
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
 * Filters table rows dynamically based on live search input.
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

/* ==========================================================================
   2. STUDENT: BOOKING FORM (booking_form.jsp)
   ========================================================================== */

function setupStudentBookingForm() {
    const bookingForm = document.getElementById("bookingForm");
    const roomSelect = document.getElementById("roomSelect");
    const summaryTitle = document.getElementById("summaryRoomTitle");
    if (!bookingForm || !roomSelect || !summaryTitle) return;

    function updateRoomSummaryCard() {
        const opt = roomSelect.options[roomSelect.selectedIndex];
        if (opt && opt.value) {
            const text = opt.text.split(" (")[0];
            const cap = opt.getAttribute("data-capacity");
            const fac = opt.getAttribute("data-facilities");
            summaryTitle.textContent = text;
            document.getElementById("summaryRoomMeta").innerHTML =
                '<i class="bi bi-people me-1"></i>Max Capacity: <strong>' + cap + " Students</strong>";
            document.getElementById("summaryFacilities").innerHTML =
                "<strong>Facilities:</strong><br>" + fac;
            const paxInput = document.getElementById("pax");
            if (paxInput && cap) paxInput.max = cap;
        }
    }

    roomSelect.addEventListener("change", updateRoomSummaryCard);
    updateRoomSummaryCard();
}

/* ==========================================================================
   3. LIBRARIAN: DASHBOARD (librarian_dashboard.jsp)
   ========================================================================== */

function setupLibrarianDashboard() {
    const chartCanvas = document.getElementById("bookingStatsChart");
    const kpiTodayEl = document.getElementById("kpiBookingsToday");
    if (!chartCanvas && !kpiTodayEl) return;

    const data = window.ROOMSYNC_DATA || {};
    const dbBookings = data.bookings || [];

    if (kpiTodayEl) {
        const todayStr = new Date().toISOString().split("T")[0];
        const todayCount = dbBookings.filter(b => b.date === todayStr && b.status !== "CANCELLED").length;
        kpiTodayEl.textContent = todayCount;
    }

    if (chartCanvas && typeof Chart !== "undefined") {
        const labels = [];
        const counts = [];
        for (let i = 6; i >= 0; i--) {
            const d = new Date();
            d.setDate(d.getDate() - i);
            const iso = d.toISOString().split("T")[0];
            labels.push(d.toLocaleDateString("en-MY", { day: "2-digit", month: "short" }));
            counts.push(dbBookings.filter(b => b.date === iso && b.status !== "CANCELLED").length);
        }

        new Chart(chartCanvas, {
            type: "bar",
            data: {
                labels: labels,
                datasets: [{
                    label: "Active Bookings",
                    data: counts,
                    backgroundColor: "#2563eb",
                    borderRadius: 6
                }]
            },
            options: {
                responsive: true,
                maintainAspectRatio: false,
                plugins: { legend: { display: false } },
                scales: { y: { beginAtZero: true, ticks: { precision: 0 } } }
            }
        });
    }
}

/* ==========================================================================
   4. LIBRARIAN: MANAGE ROOMS (manage_rooms.jsp)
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
   5. LIBRARIAN: UPDATE ROOM STATUS (update_room_status.jsp)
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
   6. LIBRARIAN: DAILY SCHEDULE (daily_schedule.jsp)
   ========================================================================== */

function setupDailySchedulePage() {
    const timelineBody = document.getElementById("timelineBody");
    const dateInput = document.getElementById("scheduleDateInput");
    if (!timelineBody || !dateInput) return;

    const data = window.ROOMSYNC_DATA || {};
    const dbRooms = data.rooms || [];
    const dbBookings = data.bookings || [];
    const hoursList = [8, 9, 10, 11, 12, 13, 14, 15, 16, 17, 18];

    function formatTimeLabel(timeStr) {
        if (!timeStr) return "-";
        const parts = timeStr.split(":");
        let h = parseInt(parts[0], 10);
        const m = parts[1] || "00";
        const ampm = h >= 12 ? "PM" : "AM";
        h = h % 12 === 0 ? 12 : h % 12;
        return `${String(h).padStart(2, "0")}:${m} ${ampm}`;
    }

    function openDetailsModal(booking) {
        document.getElementById("modalBookingId").textContent = "BK-" + booking.id;
        document.getElementById("modalStudentName").textContent = booking.studentName || "-";
        document.getElementById("modalStudentId").textContent = booking.userId || "-";
        document.getElementById("modalRoomName").textContent = booking.roomName || "-";
        document.getElementById("modalBookingDate").textContent = booking.date || "-";
        document.getElementById("modalTimeSlot").textContent =
            `${formatTimeLabel(booking.startTime)} – ${formatTimeLabel(booking.endTime)} (${booking.pax} Pax)`;
        document.getElementById("modalPurpose").textContent = booking.purpose || "-";

        const statusBadge = document.getElementById("modalBookingStatus");
        statusBadge.textContent = booking.status;
        statusBadge.className = "badge rounded-pill px-3 py-2 " +
            (booking.status === "CANCELLED" ? "bg-secondary-subtle text-secondary" : "bg-success-subtle text-success");

        const modal = new bootstrap.Modal(document.getElementById("bookingDetailsModal"));
        modal.show();
    }

    function renderSchedule() {
        const selectedDate = dateInput.value;
        const searchEl = document.getElementById("timelineRoomSearch");
        const searchKeyword = searchEl ? searchEl.value.trim().toLowerCase() : "";

        if (selectedDate) {
            const dObj = new Date(selectedDate + "T00:00:00");
            document.getElementById("formattedDateLabel").textContent =
                dObj.toLocaleDateString("en-MY", { weekday: "short", day: "2-digit", month: "short", year: "numeric" });
        }

        const dayBookings = dbBookings.filter(b => b.date === selectedDate);
        timelineBody.innerHTML = "";

        const filteredRooms = dbRooms.filter(r => r.name.toLowerCase().includes(searchKeyword));
        filteredRooms.forEach(room => {
            const tr = document.createElement("tr");
            let rowHtml = `<td class="room-col fw-semibold">${room.name}<br><small class="text-muted fw-normal">Max ${room.capacity} Pax</small></td>`;

            hoursList.forEach(hour => {
                if (room.status === "MAINTENANCE") {
                    rowHtml += `<td><div class="slot-cell slot-unavailable" title="Under Maintenance">Maint.</div></td>`;
                    return;
                }

                const match = dayBookings.find(b => {
                    if (b.roomId !== room.id || b.status === "CANCELLED") return false;
                    const sH = parseInt(b.startTime.split(":")[0], 10);
                    const eH = parseInt(b.endTime.split(":")[0], 10);
                    return hour >= sH && hour < eH;
                });

                if (match) {
                    const isCompleted = match.status === "COMPLETED";
                    const slotClass = isCompleted ? "slot-completed" : "slot-booked";
                    const firstName = (match.studentName || "Booked").split(" ")[0];
                    rowHtml += `<td>
                        <div class="slot-cell ${slotClass} cursor-pointer" data-booking-id="${match.id}" title="${match.studentName} (${match.purpose})">
                            ${firstName}
                        </div>
                    </td>`;
                } else {
                    rowHtml += `<td><div class="slot-cell slot-available" title="Available"></div></td>`;
                }
            });

            tr.innerHTML = rowHtml;
            timelineBody.appendChild(tr);
        });

        timelineBody.querySelectorAll("[data-booking-id]").forEach(el => {
            el.style.cursor = "pointer";
            el.addEventListener("click", () => {
                const bId = parseInt(el.getAttribute("data-booking-id"), 10);
                const found = dayBookings.find(item => item.id === bId);
                if (found) openDetailsModal(found);
            });
        });

        const tableBody = document.getElementById("bookingTableBody");
        if (!tableBody) return;
        tableBody.innerHTML = "";
        document.getElementById("totalBookingsCount").textContent = `${dayBookings.length} Bookings Found`;

        if (dayBookings.length === 0) {
            tableBody.innerHTML = `<tr><td colspan="7" class="text-center text-muted py-4">No reservations found for ${selectedDate}.</td></tr>`;
            return;
        }

        dayBookings.forEach(b => {
            const badgeClass = b.status === "CANCELLED"
                ? "bg-secondary-subtle text-secondary border border-secondary-subtle"
                : "bg-success-subtle text-success border border-success-subtle";

            const tr = document.createElement("tr");
            tr.innerHTML = `
                <td class="fw-semibold">BK-${b.id}</td>
                <td>${b.studentName || "-"}</td>
                <td>${b.roomName || "-"}</td>
                <td>${b.date}</td>
                <td>${formatTimeLabel(b.startTime)} – ${formatTimeLabel(b.endTime)}</td>
                <td><span class="badge ${badgeClass} rounded-pill px-3 py-1">${b.status}</span></td>
                <td class="text-end">
                    <button type="button" class="btn btn-outline-primary btn-sm view-detail-btn" data-id="${b.id}">
                        <i class="bi bi-eye me-1"></i> Details
                    </button>
                </td>
            `;
            tableBody.appendChild(tr);
        });

        tableBody.querySelectorAll(".view-detail-btn").forEach(btn => {
            btn.addEventListener("click", () => {
                const bId = parseInt(btn.getAttribute("data-id"), 10);
                const found = dayBookings.find(item => item.id === bId);
                if (found) openDetailsModal(found);
            });
        });
    }

    function shiftDate(days) {
        const current = dateInput.value ? new Date(dateInput.value + "T00:00:00") : new Date();
        current.setDate(current.getDate() + days);
        dateInput.value = current.toISOString().split("T")[0];
        renderSchedule();
    }

    dateInput.value = new Date().toISOString().split("T")[0];
    renderSchedule();

    document.getElementById("todayBtn").addEventListener("click", () => {
        dateInput.value = new Date().toISOString().split("T")[0];
        renderSchedule();
    });
    document.getElementById("prevDateBtn").addEventListener("click", () => shiftDate(-1));
    document.getElementById("nextDateBtn").addEventListener("click", () => shiftDate(1));
    document.getElementById("filterDateBtn").addEventListener("click", renderSchedule);
    dateInput.addEventListener("change", renderSchedule);
    document.getElementById("timelineRoomSearch").addEventListener("input", renderSchedule);
}

/* ==========================================================================
   7. LIBRARIAN: BOOKING ANALYTICS (booking_analytics.jsp)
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
        dbRooms.forEach(r => roomCounts[r.name] = 0);
        activeBookings.forEach(b => {
            roomCounts[b.roomName] = (roomCounts[b.roomName] || 0) + 1;
        });

        let topRoom = "-";
        let topCount = 0;
        Object.entries(roomCounts).forEach(([name, count]) => {
            if (count > topCount) {
                topCount = count;
                topRoom = name;
            }
        });
        document.getElementById("kpiTopRoom").textContent = topRoom;
        document.getElementById("kpiTopRoomCount").textContent = topCount + " active bookings";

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
        const roomLabels = Object.keys(roomCounts);
        const roomValues = Object.values(roomCounts);
        if (barChartInstance) barChartInstance.destroy();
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
                plugins: { legend: { display: false } },
                scales: { y: { beginAtZero: true, ticks: { precision: 0 } } }
            }
        });

        // 6. Doughnut Chart & Progress Bars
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
                plugins: { legend: { position: "right", labels: { boxWidth: 12, font: { size: 11 } } } }
            }
        });

        const breakdownEl = document.getElementById("roomShareBreakdown");
        const totalActive = Math.max(1, activeBookings.length);
        breakdownEl.innerHTML = roomLabels.slice(0, 4).map((name, i) => {
            const pct = Math.round((roomValues[i] / totalActive) * 100);
            return `
                <div class="mb-2">
                    <div class="d-flex justify-content-between mb-1">
                        <span class="fw-medium">${name}</span>
                        <span class="fw-bold text-primary">${pct}% (${roomValues[i]})</span>
                    </div>
                    <div class="progress" style="height: 6px;">
                        <div class="progress-bar" style="width: ${pct}%; background-color: ${colors[i % colors.length]}"></div>
                    </div>
                </div>`;
        }).join("");

        // 7. Heatmap Table
        const heatmapBody = document.getElementById("heatmapBody");
        heatmapBody.innerHTML = hourLabels.map((lbl, rIdx) => {
            const cells = heatmapMatrix[rIdx].map(cnt => {
                const cls = cnt === 0 ? "heat-low" : (cnt === 1 ? "heat-mid" : "heat-high");
                return `<td><div class="heatmap-cell ${cls}">${cnt}</div></td>`;
            }).join("");
            return `<tr><td class="time-col">${lbl}</td>${cells}</tr>`;
        }).join("");

        // 8. Line Chart (Peak Booking Hours)
        if (peakChartInstance) peakChartInstance.destroy();
        peakChartInstance = new Chart(document.getElementById("peakHoursChart"), {
            type: "line",
            data: {
                labels: hourLabels,
                datasets: [{
                    label: "Reservations",
                    data: hourlyCounts,
                    borderColor: "#f59e0b",
                    backgroundColor: "rgba(245, 158, 11, 0.15)",
                    fill: true,
                    tension: 0.35
                }]
            },
            options: {
                responsive: true,
                maintainAspectRatio: false,
                plugins: { legend: { display: false } },
                scales: { y: { beginAtZero: true, ticks: { precision: 0 } } }
            }
        });
    }

    document.getElementById("applyFilterBtn").addEventListener("click", renderAnalytics);
    document.getElementById("resetFilterBtn").addEventListener("click", () => {
        document.getElementById("startDate").value = "";
        document.getElementById("endDate").value = "";
        document.getElementById("roomFilter").value = "all";
        renderAnalytics();
    });

    renderAnalytics();
}