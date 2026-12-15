<c:forEach var="log" items="${statusLogs}" end="4">
    <div class="list-group-item px-0 py-2 border-bottom">
        <div class="d-flex justify-content-between align-items-center mb-1">
            <span class="fw-bold">RM-${log.roomId} ? <c:out value="${log.roomName}"/></span>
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
            <fmt:formatDate value="${log.changedAt}" pattern="dd MMM yyyy, hh:mm a"/> ? By <c:out value="${log.changedByName}" default="Librarian"/>
        </small>
    </div>
</c:forEach>