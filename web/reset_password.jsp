<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%@taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core"%>
<!DOCTYPE html>
<html lang="en">
<head>
    <title>Reset Password - RoomSync</title>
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
<body class="d-flex flex-column min-vh-100 auth-bg">

    <main class="container my-auto py-5">
        <div class="row justify-content-center">
            <div class="col-md-6 col-lg-5 col-xl-4">

                <!-- Brand Header -->
                <div class="text-center mb-4">
                    <a href="${pageContext.request.contextPath}/index.jsp" class="text-decoration-none d-inline-flex align-items-center justify-content-center mb-2">
                        <i class="bi bi-door-open-fill text-primary fs-2 me-2"></i>
                        <span class="fs-3 fw-bold text-white">RoomSync</span>
                    </a>
                    <p class="text-white-50 small mb-0">Reset your Library Space Account password</p>
                </div>

                <!-- Reset Password Card -->
                <div class="card card-roomsync p-4">
                    <h5 class="fw-bold mb-1">Reset Password</h5>
                    <p class="text-muted small mb-4">Enter your Student/Admin ID and choose a new password.</p>

                    <c:if test="${not empty errorMessage}">
                        <div class="alert alert-danger py-2 small" role="alert">
                            <i class="bi bi-exclamation-circle me-1"></i>${errorMessage}
                        </div>
                    </c:if>

                    <form action="${pageContext.request.contextPath}/LoginServlet?action=resetPassword" method="POST" id="resetPasswordForm">
                        <!-- Student / Admin ID -->
                        <div class="mb-3">
                            <label for="userId" class="form-label fw-medium small">Student / Admin ID</label>
                            <div class="input-group">
                                <span class="input-group-text bg-white"><i class="bi bi-person-badge text-muted"></i></span>
                                <input type="text" class="form-control border-start-0" id="userId" name="userId" placeholder="e.g. 2024123456" required>
                            </div>
                        </div>

                        <!-- New Password -->
                        <div class="mb-3">
                            <label for="newPassword" class="form-label fw-medium small">New Password</label>
                            <div class="input-group">
                                <span class="input-group-text bg-white"><i class="bi bi-lock text-muted"></i></span>
                                <input type="password" class="form-control border-start-0 border-end-0" id="newPassword" name="newPassword" placeholder="Enter new password" required>
                                <span class="input-group-text bg-white border-start-0" style="cursor: pointer;" onclick="togglePassword('newPassword', 'toggleNewIcon')" role="button" aria-label="Show or hide new password">
                                    <i class="bi bi-eye text-muted" id="toggleNewIcon"></i>
                                </span>
                            </div>
                        </div>

                        <!-- Confirm Password -->
                        <div class="mb-4">
                            <label for="confirmPassword" class="form-label fw-medium small">Confirm Password</label>
                            <div class="input-group">
                                <span class="input-group-text bg-white"><i class="bi bi-lock-fill text-muted"></i></span>
                                <input type="password" class="form-control border-start-0 border-end-0" id="confirmPassword" name="confirmPassword" placeholder="Repeat new password" required>
                                <span class="input-group-text bg-white border-start-0" style="cursor: pointer;" onclick="togglePassword('confirmPassword', 'toggleConfirmIcon')" role="button" aria-label="Show or hide confirm password">
                                    <i class="bi bi-eye text-muted" id="toggleConfirmIcon"></i>
                                </span>
                            </div>
                            <div id="matchFeedback" class="small mt-1 text-danger d-none">Passwords do not match.</div>
                        </div>

                        <div class="d-grid">
                            <button type="submit" class="btn btn-primary-roomsync">
                                <i class="bi bi-key me-1"></i> Reset Password
                            </button>
                        </div>
                    </form>

                    <hr class="my-4">

                    <p class="text-center small text-muted mb-0">
                        Remember your password?
                        <a href="${pageContext.request.contextPath}/login.jsp" class="fw-semibold text-decoration-none">Back to Sign In</a>
                    </p>
                </div>

                <!-- Back to Landing Page -->
                <div class="text-center mt-3">
                    <a href="${pageContext.request.contextPath}/index.jsp" class="text-decoration-none text-white-50 small">
                        <i class="bi bi-arrow-left me-1"></i> Back to Home
                    </a>
                </div>

            </div>
        </div>
    </main>

    <footer class="py-3 text-center">
        <div class="container">
            <span>&copy; 2026 RoomSync - Library Space Reservation and Management System</span>
        </div>
    </footer>

    <script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/js/bootstrap.bundle.min.js"></script>
    <script>
        function togglePassword(inputId, iconId) {
            const input = document.getElementById(inputId);
            const icon = document.getElementById(iconId);
            if (input.type === 'password') {
                input.type = 'text';
                icon.classList.remove('bi-eye');
                icon.classList.add('bi-eye-slash');
            } else {
                input.type = 'password';
                icon.classList.remove('bi-eye-slash');
                icon.classList.add('bi-eye');
            }
        }

        document.getElementById('resetPasswordForm').addEventListener('submit', function (e) {
            const newPwd = document.getElementById('newPassword').value;
            const confirmPwd = document.getElementById('confirmPassword').value;
            const feedback = document.getElementById('matchFeedback');
            if (newPwd !== confirmPwd) {
                e.preventDefault();
                feedback.classList.remove('d-none');
            } else {
                feedback.classList.add('d-none');
            }
        });
    </script>
</body>
</html>