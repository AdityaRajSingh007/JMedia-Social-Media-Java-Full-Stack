package com.socialmedia.servlet;

import com.mongodb.client.MongoCollection;
import com.mongodb.client.MongoDatabase;
import com.socialmedia.util.MongoDBConnection;
import org.bson.Document;
import org.bson.types.ObjectId;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;
import java.io.IOException;
import java.util.ArrayList;
import java.util.List;

@WebServlet("/favoritePost")
public class FavoritePostServlet extends HttpServlet {
    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        HttpSession session = request.getSession(false);
        if (session == null || session.getAttribute("username") == null) {
            response.sendRedirect("login.jsp");
            return;
        }

        String username = (String) session.getAttribute("username");
        String postId = request.getParameter("postId");
        String redirectTo = request.getParameter("redirectTo");

        MongoDatabase database = MongoDBConnection.getDatabase();
        MongoCollection<Document> posts = database.getCollection("posts");
        Document post = posts.find(new Document("_id", new ObjectId(postId))).first();
        if (post != null) {
            List<String> favorites = post.getList("favorites", String.class, new ArrayList<>());
            if (favorites.contains(username)) {
                favorites.remove(username);
            } else {
                favorites.add(username);
            }
            posts.updateOne(new Document("_id", new ObjectId(postId)),
                    new Document("$set", new Document("favorites", favorites)));
        }

        // Redirect based on origin
        if (redirectTo.equals("profile")) {
            response.sendRedirect("profile");
        } else {
            response.sendRedirect("home.jsp");
        }
    }
}