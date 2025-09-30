package com.socialmedia.servlet;

import com.mongodb.client.MongoCollection;
import com.mongodb.client.MongoDatabase;
import com.socialmedia.util.MongoDBConnection;
import org.bson.Document;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import java.io.IOException;
import java.util.HashMap;
import java.util.Map;

@WebServlet("/register")
public class RegisterServlet extends HttpServlet {
    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        String name = request.getParameter("name");
        String mobile = request.getParameter("mobile");
        String email = request.getParameter("email");
        String password = request.getParameter("password");
        String confirmPassword = request.getParameter("confirmPassword");
        String securityQuestion = request.getParameter("securityQuestion");
        String securityAnswer = request.getParameter("securityAnswer");

        // Validation
        Map<String, String> errors = new HashMap<>();

        // Name: Letters and spaces only
        if (name == null || !name.matches("^[A-Za-z\\s]+$")) {
            errors.put("name", "Name can only contain letters and spaces.");
        }

        // Mobile: 10 digits, starts with 6-9
        if (mobile == null || !mobile.matches("^[6-9]\\d{9}$")) {
            errors.put("mobile", "Mobile must be 10 digits and start with 6, 7, 8, or 9.");
        }

        // Email: Basic format
        if (email == null || !email.matches("^[^\\s@]+@[^\\s@]+\\.[^\\s@]+$")) {
            errors.put("email", "Invalid email format.");
        }

        // Password: 8+ chars, 1 uppercase, 1 special char
        if (password == null || !password.matches("^(?=.*[A-Z])(?=.*[!@#$%^&*]).{8,}$")) {
            errors.put("password", "Password must be 8+ characters, with 1 uppercase and 1 special character.");
        }

        // Confirm Password: Matches password
        if (confirmPassword == null || !confirmPassword.equals(password)) {
            errors.put("confirmPassword", "Passwords do not match.");
        }

        // Security Question and Answer
        if (securityQuestion == null || securityQuestion.trim().isEmpty()) {
            errors.put("securityQuestion", "Security question is required.");
        }
        if (securityAnswer == null || securityAnswer.trim().isEmpty()) {
            errors.put("securityAnswer", "Security answer is required.");
        }

        // Check for duplicate email
        MongoDatabase database = MongoDBConnection.getDatabase();
        MongoCollection<Document> users = database.getCollection("users");
        Document existingUser = users.find(new Document("email", email)).first();
        if (existingUser != null) {
            errors.put("email", "Email is already registered.");
        }

        // If errors, forward back to register.jsp
        if (!errors.isEmpty()) {
            request.setAttribute("errors", errors);
            request.setAttribute("name", name);
            request.setAttribute("mobile", mobile);
            request.setAttribute("email", email);
            request.setAttribute("securityQuestion", securityQuestion);
            request.setAttribute("securityAnswer", securityAnswer);
            request.getRequestDispatcher("register.jsp").forward(request, response);
            return;
        }

        // Store user in MongoDB
        Document user = new Document()
                .append("username", name.trim())
                .append("email", email)
                .append("password", password)
                .append("mobile", mobile)
                .append("securityQuestion", securityQuestion.trim())
                .append("securityAnswer", securityAnswer.trim().toLowerCase());
        users.insertOne(user);

        // Redirect to login with success message
        request.getSession().setAttribute("success", "Registration successful! Please log in.");
        response.sendRedirect("login.jsp");
    }
}