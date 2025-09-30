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
import javax.servlet.http.HttpSession;
import java.io.IOException;
import java.util.ArrayList;
import java.util.List;

@WebServlet("/updateProfile")
public class UpdateProfileServlet extends HttpServlet {
    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        HttpSession session = request.getSession(false);
        if (session == null || session.getAttribute("username") == null) {
            response.sendRedirect("login.jsp");
            return;
        }

        String username = (String) session.getAttribute("username");
        String mobile = request.getParameter("mobile").trim();

        // Validation (same as registration)
        String error = null;
        if (!mobile.trim().isEmpty() && !mobile.matches("^[6-9]\\d{9}$")) {
            error = "Invalid Mobile Number";
        }

        if (error != null) {
            request.setAttribute("error", error);
            reloadUserData(request, username);
            request.getRequestDispatcher("profile.jsp").forward(request, response);
            return;
        }

        // Update mobile
        MongoDatabase database = MongoDBConnection.getDatabase();
        MongoCollection<Document> users = database.getCollection("users");
        Document update = new Document("$set", new Document("mobile", mobile != null && !mobile.trim().isEmpty() ? mobile.trim() : null));
        users.updateOne(new Document("username", username), update);

        request.setAttribute("success", "Profile updated successfully!");
        reloadUserData(request, username);
        request.getRequestDispatcher("profile.jsp").forward(request, response);
    }

    private void reloadUserData(HttpServletRequest request, String username) {
        MongoDatabase database = MongoDBConnection.getDatabase();
        MongoCollection<Document> users = database.getCollection("users");
        Document user = users.find(new Document("username", username)).first();
        if (user != null) {
            request.setAttribute("username", user.getString("username"));
            request.setAttribute("email", user.getString("email"));
            request.setAttribute("mobile", user.getString("mobile"));
        }
        MongoCollection<Document> posts = database.getCollection("posts");
        List<Document> myPosts = posts.find(new Document("author", username))
                .sort(new Document("createdAt", -1))
                .into(new ArrayList<>());
        request.setAttribute("myPosts", myPosts);
        List<Document> favoritedPosts = posts.find(new Document("favorites", username))
                .sort(new Document("createdAt", -1))
                .into(new ArrayList<>());
        request.setAttribute("favoritedPosts", favoritedPosts);
    }
}