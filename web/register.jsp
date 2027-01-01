<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%@taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core"%>
<!DOCTYPE html>
<html lang="en">
<head>
    <title>Register - RoomSync</title>
    <link rel="icon" type="image/svg+xml" href="data:image/svg+xml,<svg xmlns='http://www.w3.org/2000/svg' viewBox='0 0 16 16' fill='%230d6efd'><path d='M1.5 15a.5.5 0 0 0 0 1h13a.5.5 0 0 0 0-1H13V2.5A1.5 1.5 0 0 0 11.5 1H11V.5a.5.5 0 0 0-.57-.495l-7 1A.5.5 0 0 0 3 1.5V15zM11 2h.5a.5.5 0 0 1 .5.5V15h-1zm-2.5 8c-.276 0-.5-.448-.5-1s.224-1 .5-1 .5.448.5 1-.224 1-.5 1'/></svg>">
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <!-- Bootstrap 5 CSS -->
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/css/bootstrap.min.css" rel="stylesheet">
    <!-- Bootstrap Icons -->
    <link href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.3/font/bootstrap-icons.min.css" rel="stylesheet">
    <!-- Main Group Stylesheet -->
    <link rel="stylesheet" href="${pageContext.request.contextPath}/assets/css/style.css">
</head>
<body class="d-flex flex-column min-vh-100 auth-bg">

    <!-- Main Register Section -->
    <main class="container my-auto py-5">
        <div class="row justify-content-center">
            <div class="col-md-8 col-lg-6 col-xl-5">

                <!-- Logo and System Title -->
                <div class="text-center mb-4">
                    <a href="${pageContext.request.contextPath}/index.jsp" class="text-decoration-none d-inline-flex align-items-center justify-content-center mb-2">
                        <i class="bi bi-door-open-fill text-primary fs-2 me-2"></i>
                        <span class="fs-3 fw-bold text-white">RoomSync</span>
                    </a>
                    <p class="text-white-50 small mb-0">Create your Library Space Account</p>
                </div>

                <!-- Register Form Card -->
                <div class="card card-roomsync p-4">
                    <h5 class="fw-bold mb-1">Student &amp; Staff Registration</h5>
                    <p class="text-muted small mb-4">Fill in your details below to access library room reservations.</p>

                    <!-- Error Message Box from Servlet -->
                    <c:if test="${not empty errorMessage}">
                        <div id="errorAlert" class="alert alert-danger py-2 small" role="alert">
                            <i class="bi bi-exclamation-circle me-1"></i>${errorMessage}
                        </div>
                    </c:if>

                    <!-- Registration Form -->
                    <form action="${pageContext.request.contextPath}/RegisterServlet" method="POST" id="registerForm">
                        <div class="row g-3">
                            <!-- Full Name Input (auto ALL CAPS as user types) -->
                            <div class="col-12">
                                <label for="fullName" class="form-label fw-medium small">Full Name</label>
                                <input type="text" class="form-control" id="fullName" name="fullName" placeholder="e.g. AHMAD DANIEL BIN RAZAK" required>
                            </div>

                            <!-- Student or Staff ID Input -->
                            <div class="col-md-6">
                                <label for="userId" class="form-label fw-medium small">Student / Staff ID</label>
                                <input type="text" class="form-control" id="userId" name="userId" placeholder="e.g. 2024123456" required>
                            </div>

                            <!-- Account Role Dropdown -->
                            <div class="col-md-6">
                                <label for="role" class="form-label fw-medium small">Account Role</label>
                                <select class="form-select" id="role" name="role" required>
                                    <option value="Student" selected>Student</option>
                                    <option value="Librarian">Librarian</option>
                                </select>
                            </div>

                            <!-- University Email Input (placeholder updates based on role) -->
                            <div class="col-12">
                                <label for="email" class="form-label fw-medium small">University Email</label>
                                <input type="email" class="form-control" id="email" name="email" placeholder="e.g. 2024123456@student.uitm.edu.my" required>
                            </div>

                            <!-- Faculty or Department Input -->
                            <div class="col-12">
                                <label for="faculty" class="form-label fw-medium small">Faculty / Department</label>
                                <input type="text" class="form-control" id="faculty" name="faculty" placeholder="e.g. College of Computing, Informatics and Mathematics" required>
                            </div>

                            <!-- Password Input -->
                            <div class="col-md-6">
                                <label for="password" class="form-label fw-medium small">Password</label>
                                <div class="input-group">
                                    <input type="password" class="form-control border-end-0" id="password" name="password" placeholder="Create password" required>
                                    <span class="input-group-text bg-white border-start-0" style="cursor: pointer;" onclick="togglePassword('password', 'togglePasswordIcon')" role="button" aria-label="Show or hide password">
                                        <i class="bi bi-eye text-muted" id="togglePasswordIcon"></i>
                                    </span>
                                </div>
                            </div>

                            <!-- Confirm Password Input -->
                            <div class="col-md-6">
                                <label for="confirmPassword" class="form-label fw-medium small">Confirm Password</label>
                                <div class="input-group">
                                    <input type="password" class="form-control border-end-0" id="confirmPassword" name="confirmPassword" placeholder="Repeat password" required>
                                    <span class="input-group-text bg-white border-start-0" style="cursor: pointer;" onclick="togglePassword('confirmPassword', 'toggleConfirmIcon')" role="button" aria-label="Show or hide confirm password">
                                        <i class="bi bi-eye text-muted" id="toggleConfirmIcon"></i>
                                    </span>
                                </div>
                            </div>
                        </div>

                        <!-- Agreement Checkbox -->
                        <div class="form-check my-4">
                            <input class="form-check-input" type="checkbox" id="agreeTerms" required>
                            <label class="form-check-label small text-muted" for="agreeTerms">
                                I agree to abide by the library study room rules and the 6-hour weekly booking quota policy.
                            </label>
                        </div>

                        <!-- Submit Button -->
                        <div class="d-grid">
                            <button type="submit" class="btn btn-primary-roomsync">
                                <i class="bi bi-person-plus me-1"></i> Create Account
                            </button>
                        </div>
                    </form>

                    <hr class="my-4">

                    <!-- Link to Login Page -->
                    <p class="text-center small text-muted mb-0">
                        Already have an account?
                        <a href="${pageContext.request.contextPath}/login.jsp" class="fw-semibold text-decoration-none">Sign in here</a>
                    </p>
                </div>

                <!-- Back to Home Link -->
                <div class="text-center mt-3">
                    <a href="${pageContext.request.contextPath}/index.jsp" class="text-decoration-none text-white-50 small">
                        <i class="bi bi-arrow-left me-1"></i> Back to Home
                    </a>
                </div>

            </div>
        </div>
    </main>

    <!-- Page Footer -->
    <footer class="py-3 text-center">
        <div class="container">
            <span>&copy; 2026 RoomSync - Library Space Reservation and Management System</span>
        </div>
    </footer>

    <!-- Bootstrap JS and Main Group Script -->
    <script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/js/bootstrap.bundle.min.js"></script>
    <script src="${pageContext.request.contextPath}/assets/js/script.js"></script>
    <script>
        // Auto-uppercase Full Name to ALL CAPS as the user types
        document.getElementById('fullName').addEventListener('input', function () {
            const start = this.selectionStart;
            const end = this.selectionEnd;
            this.value = this.value.toUpperCase();
            this.setSelectionRange(start, end);
        });

        // Change email placeholder based on selected role
        const roleSelect = document.getElementById('role');
        const emailInput = document.getElementById('email');

        function updateEmailPlaceholder() {
            if (roleSelect.value === 'Librarian') {
                emailInput.placeholder = 'e.g. 2024123456@uitm.edu.my';
            } else {
                emailInput.placeholder = 'e.g. 2024123456@student.uitm.edu.my';
            }
        }

        roleSelect.addEventListener('change', updateEmailPlaceholder);
        updateEmailPlaceholder();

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