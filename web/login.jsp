<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%@taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core"%>
<!DOCTYPE html>
<html lang="en">
<head>
    <title>Login - RoomSync</title>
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

    <!-- Main Centered Login Container -->
    <main class="container my-auto py-5">
        <div class="row justify-content-center">
            <div class="col-md-6 col-lg-5 col-xl-4">

                <!-- Brand Header -->
                <div class="text-center mb-4">
                    <a href="${pageContext.request.contextPath}/index.jsp" class="text-decoration-none d-inline-flex align-items-center justify-content-center mb-2">
                        <i class="bi bi-door-open-fill text-primary fs-2 me-2"></i>
                        <span class="fs-3 fw-bold text-white">RoomSync</span>
                    </a>
                    <p class="text-white-50 small mb-0">Library Space Reservation System</p>
                </div>

                <!-- Login Card -->
                <div class="card card-roomsync p-4">
                    <h5 class="fw-bold mb-1">Welcome Back</h5>
                    <p class="text-muted small mb-4">Sign in with your university ID and password.</p>

                    <!-- Alert Messages from Servlet -->
                    <c:if test="${not empty errorMessage}">
                        <div id="errorAlert" class="alert alert-danger py-2 small" role="alert">
                            <i class="bi bi-exclamation-circle me-1"></i>${errorMessage}
                        </div>
                    </c:if>
                    <c:if test="${param.status == 'registered'}">
                        <div class="alert alert-success py-2 small" role="alert">
                            <i class="bi bi-check-circle me-1"></i>Account created! Please sign in.
                        </div>
                    </c:if>
                    <c:if test="${param.status == 'loggedout'}">
                        <div class="alert alert-info py-2 small" role="alert">
                            <i class="bi bi-info-circle me-1"></i>You have been logged out successfully.
                        </div>
                    </c:if>
                    <c:if test="${param.status == 'password_reset'}">
                        <div class="alert alert-success py-2 small" role="alert">
                            <i class="bi bi-check-circle me-1"></i>Password reset successfully! Please sign in with your new password.
                        </div>
                    </c:if>

                    <form action="${pageContext.request.contextPath}/LoginServlet" method="POST" id="loginForm">
                        <!-- Role Selector -->
                        <div class="mb-3">
                            <label for="userRole" class="form-label fw-medium small">Login As</label>
                            <select class="form-select" id="userRole" name="role">
                                <option value="Student" selected>Student</option>
                                <option value="Librarian">Librarian / Admin</option>
                            </select>
                        </div>

                        <!-- Student / Staff ID -->
                        <div class="mb-3">
                            <label for="userId" class="form-label fw-medium small">Student / Admin ID</label>
                            <div class="input-group">
                                <span class="input-group-text bg-white"><i class="bi bi-person-badge text-muted"></i></span>
                                <input type="text" class="form-control border-start-0" id="userId" name="userId" placeholder="e.g. 2024123456" required>
                            </div>
                        </div>

                        <!-- Password -->
                        <div class="mb-3">
                            <div class="d-flex justify-content-between align-items-center">
                                <label for="password" class="form-label fw-medium small mb-1">Password</label>
                                <a href="${pageContext.request.contextPath}/reset_password.jsp" class="small text-decoration-none">Forgot password?</a>
                            </div>
                            <div class="input-group">
                                <span class="input-group-text bg-white"><i class="bi bi-lock text-muted"></i></span>
                                <input type="password" class="form-control border-start-0 border-end-0" id="password" name="password" placeholder="Enter your password" required>
                                <span class="input-group-text bg-white border-start-0" style="cursor: pointer;" onclick="togglePassword('password', 'togglePasswordIcon')" role="button" aria-label="Show or hide password">
                                    <i class="bi bi-eye text-muted" id="togglePasswordIcon"></i>
                                </span>
                            </div>
                        </div>

                        <!-- Remember Me -->
                        <div class="form-check mb-4">
                            <input class="form-check-input" type="checkbox" id="rememberMe" name="rememberMe">
                            <label class="form-check-label small text-muted" for="rememberMe">
                                Keep me signed in
                            </label>
                        </div>

                        <!-- Submit Button -->
                        <div class="d-grid">
                            <button type="submit" class="btn btn-primary-roomsync">
                                <i class="bi bi-box-arrow-in-right me-1"></i> Sign In
                            </button>
                        </div>
                    </form>

                    <hr class="my-4">

                    <p class="text-center small text-muted mb-0">
                        Don't have an account yet?
                        <a href="${pageContext.request.contextPath}/register.jsp" class="fw-semibold text-decoration-none">Register here</a>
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

    <!-- Footer Section -->
    <footer class="py-3 text-center">
        <div class="container">
            <span>&copy; 2026 RoomSync - Library Space Reservation and Management System</span>
        </div>
    </footer>

    <!-- JAVASCRIPT SCRIPT -->
    <script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/js/bootstrap.bundle.min.js"></script>
    <script src="${pageContext.request.contextPath}/assets/js/script.js"></script>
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
    </script>
</body>
</html>