<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="java.util.Map" %>
<html>
<head>
    <title>Register - Social Media App</title>
    <!-- Bootstrap CSS -->
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/css/bootstrap.min.css" rel="stylesheet">
    <link rel="stylesheet" href="style.css">
</head>
<body>
    <div class="container">
        <div class="row justify-content-center mt-5">
            <div class="col-md-6">
                <div class="card shadow">
                    <div class="card-body">
                        <h2 class="card-title text-center mb-4">Create Your Account</h2>
                        <%
                            Map<String, String> errors = (Map<String, String>) request.getAttribute("errors");
                            if (errors != null) {
                                for (String error : errors.values()) {
                        %>
                            <div class="alert alert-danger" role="alert">
                                <%= error %>
                            </div>
                        <%
                                }
                            }
                        %>
                        <form action="register" method="post">
                            <div class="mb-3">
                                <label for="name" class="form-label">Name</label>
                                <input type="text" class="form-control" id="name" name="name"
                                       value="<%= request.getAttribute("name") != null ? request.getAttribute("name") : "" %>" required>
                            </div>
                            <div class="mb-3">
                                <label for="mobile" class="form-label">Mobile Number</label>
                                <input type="text" class="form-control" id="mobile" name="mobile"
                                       value="<%= request.getAttribute("mobile") != null ? request.getAttribute("mobile") : "" %>" required>
                            </div>
                            <div class="mb-3">
                                <label for="email" class="form-label">Email</label>
                                <input type="email" class="form-control" id="email" name="email"
                                       value="<%= request.getAttribute("email") != null ? request.getAttribute("email") : "" %>" required>
                            </div>
                            <div class="mb-3">
                                <label for="password" class="form-label">Password</label>
                                <input type="password" class="form-control" id="password" name="password" required>
                            </div>
                            <div class="mb-3">
                                <label for="confirmPassword" class="form-label">Confirm Password</label>
                                <input type="password" class="form-control" id="confirmPassword" name="confirmPassword" required>
                            </div>
                            <div class="mb-3">
                                <label for="securityQuestion" class="form-label">Security Question</label>
                                <input type="text" class="form-control" id="securityQuestion" name="securityQuestion"
                                       value="<%= request.getAttribute("securityQuestion") != null ? request.getAttribute("securityQuestion") : "" %>"
                                       placeholder="E.g., What is your favorite color?" required>
                            </div>
                            <div class="mb-3">
                                <label for="securityAnswer" class="form-label">Security Answer</label>
                                <input type="text" class="form-control" id="securityAnswer" name="securityAnswer"
                                       value="<%= request.getAttribute("securityAnswer") != null ? request.getAttribute("securityAnswer") : "" %>" required>
                            </div>
                            <button type="submit" class="btn btn-primary w-100">Register</button>
                        </form>
                        <div class="text-center mt-3">
                            <a href="login.jsp">Already have an account? Login</a>
                        </div>
                    </div>
                </div>
            </div>
        </div>
    </div>
    <!-- Bootstrap JS -->
    <script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/js/bootstrap.bundle.min.js"></script>
</body>
</html>