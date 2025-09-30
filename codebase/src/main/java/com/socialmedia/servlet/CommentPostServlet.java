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
import java.util.Date;

@WebServlet("/commentPost")
public class CommentPostServlet extends HttpServlet {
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
        String commentContent = request.getParameter("commentContent");

        if (commentContent == null || commentContent.trim().isEmpty()) {
            response.sendRedirect("home.jsp");
            return;
        }

        MongoDatabase database = MongoDBConnection.getDatabase();
        MongoCollection<Document> posts = database.getCollection("posts");
        Document comment = new Document()
                .append("username", username)
                .append("content", commentContent.trim())
                .append("createdAt", new Date());

        posts.updateOne(
                new Document("_id", new ObjectId(postId)),
                new Document("$push", new Document("comments", comment))
        );

        response.sendRedirect("home.jsp");
    }
}