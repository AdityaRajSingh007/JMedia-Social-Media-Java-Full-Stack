package com.socialmedia.servlet;

import com.mongodb.client.MongoCollection;
import com.mongodb.client.MongoDatabase;
import com.mongodb.client.model.Updates;
import com.socialmedia.util.MongoDBConnection;
import org.bson.Document;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import java.io.IOException;
import java.util.ArrayList;
import java.util.List;

@WebServlet("/forgot-password")
public class ForgotPasswordServlet extends HttpServlet {
    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        MongoDatabase database = MongoDBConnection.getDatabase();
        MongoCollection<Document> users = database.getCollection("users");

        String email = request.getParameter("email");
        String securityAnswer = request.getParameter("securityAnswer");
        String newPassword = request.getParameter("newPassword");

        if (securityAnswer == null) {
            // Step 1: Check if email exists and get security question
            Document query = new Document("email", email);
            Document user = users.find(query).first();

            if (user != null) {
                request.setAttribute("securityQuestion", user.getString("securityQuestion"));
                request.setAttribute("email", email);
                request.getRequestDispatcher("forgot-password.jsp").forward(request, response);
            } else {
                request.setAttribute("error", "Email not found.");
                request.getRequestDispatcher("forgot-password.jsp").forward(request, response);
            }
        } else {
            // Step 2: Verify security answer and validate new password
            List<String> errors = new ArrayList<>();

            // Normalize securityAnswer to lowercase
            String normalizedAnswer = securityAnswer != null ? securityAnswer.toLowerCase() : "";
            Document query = new Document("email", email)
                    .append("securityAnswer", normalizedAnswer);
            Document user = users.find(query).first();

            if (user == null) {
                errors.add("Incorrect security answer.");
            }

            // Validate newPassword: 8+ chars, 1 uppercase, 1 special char
            if (newPassword == null || !newPassword.matches("^(?=.*[A-Z])(?=.*[!@#$%^&*]).{8,}$")) {
                errors.add("Password must be 8+ characters, with 1 uppercase and 1 special character.");
            }

            if (!errors.isEmpty()) {
                request.setAttribute("errors", errors);
                request.setAttribute("securityQuestion", users.find(new Document("email", email)).first().getString("securityQuestion"));
                request.setAttribute("email", email);
                request.getRequestDispatcher("forgot-password.jsp").forward(request, response);
                return;
            }

            // Update password
            users.updateOne(
                    new Document("email", email),
                    Updates.set("password", newPassword)
            );

            // Redirect to login with success message
            request.getSession().setAttribute("success", "Password reset successful! Please log in.");
            response.sendRedirect("login.jsp");
        }
    }
}