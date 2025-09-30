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

@WebServlet("/removeFriend")
public class RemoveFriendServlet extends HttpServlet {
    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        HttpSession session = request.getSession(false);
        if (session == null || session.getAttribute("username") == null) {
            response.sendRedirect("login.jsp");
            return;
        }

        String username = (String) session.getAttribute("username");
        String friendUsername = request.getParameter("friendUsername");
        if (friendUsername == null || friendUsername.trim().isEmpty()) {
            request.setAttribute("error", "Friend username is required.");
            reloadUserData(request, username);
            request.getRequestDispatcher("profile.jsp").forward(request, response);
            return;
        }
        friendUsername = friendUsername.trim();

        MongoDatabase database = MongoDBConnection.getDatabase();
        MongoCollection<Document> users = database.getCollection("users");

        // Check if friend is in friends list
        Document user = users.find(new Document("username", username)).first();
        List<String> friends = user.getList("friends", String.class, new ArrayList<>());
        if (!friends.contains(friendUsername)) {
            request.setAttribute("error", friendUsername + " is not your friend.");
            reloadUserData(request, username);
            request.getRequestDispatcher("profile.jsp").forward(request, response);
            return;
        }

        // Remove mutual friendship
        users.updateOne(new Document("username", username),
                new Document("$pull", new Document("friends", friendUsername)));
        users.updateOne(new Document("username", friendUsername),
                new Document("$pull", new Document("friends", username)));

        request.setAttribute("success", "Removed " + friendUsername + " from friends.");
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
            request.setAttribute("friends", user.getList("friends", String.class, new ArrayList<>()));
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