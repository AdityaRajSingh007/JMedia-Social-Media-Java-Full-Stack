<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="java.util.List" %>
<html>
<head>
    <title>Forgot Password - Social Media App</title>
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
                        <h2 class="card-title text-center mb-4">Reset Your Password</h2>
                        <%
                            String singleError = (String) request.getAttribute("error");
                            List<String> errors = (List<String>) request.getAttribute("errors");
                            if (singleError != null) {
                        %>
                            <div class="alert alert-danger" role="alert">
                                <%= singleError %>
                            </div>
                        <%
                            } else if (errors != null) {
                                for (String error : errors) {
                        %>
                            <div class="alert alert-danger" role="alert">
                                <%= error %>
                            </div>
                        <%
                                }
                            }
                        %>
                        <% if (request.getAttribute("securityQuestion") != null) { %>
                            <form action="forgot-password" method="post">
                                <div class="mb-3">
                                    <label class="form-label">Security Question</label>
                                    <p class="text-muted"><%= request.getAttribute("securityQuestion") %></p>
                                    <input type="hidden" name="email" value="<%= request.getParameter("email") %>">
                                </div>
                                <div class="mb-3">
                                    <label for="securityAnswer" class="form-label">Answer</label>
                                    <input type="text" class="form-control" id="securityAnswer" name="securityAnswer" required>
                                </div>
                                <div class="mb-3">
                                    <label for="newPassword" class="form-label">New Password</label>
                                    <input type="password" class="form-control" id="newPassword" name="newPassword" required>
                                </div>
                                <button type="submit" class="btn btn-primary w-100">Reset Password</button>
                            </form>
                        <% } else { %>
                            <form action="forgot-password" method="post">
                                <div class="mb-3">
                                    <label for="email" class="form-label">Email</label>
                                    <input type="email" class="form-control" id="email" name="email" required>
                                </div>
                                <button type="submit" class="btn btn-primary w-100">Next</button>
                            </form>
                        <% } %>
                        <div class="text-center mt-3">
                            <a href="login.jsp">Back to Login</a>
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