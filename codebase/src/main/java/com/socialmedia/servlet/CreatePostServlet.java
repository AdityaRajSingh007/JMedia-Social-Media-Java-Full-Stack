package com.socialmedia.servlet;

import com.mongodb.client.MongoCollection;
import com.mongodb.client.MongoDatabase;
import com.socialmedia.util.MongoDBConnection;
import org.bson.Document;

import javax.servlet.ServletException;
import javax.servlet.annotation.MultipartConfig;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.*;
import java.io.ByteArrayOutputStream;
import java.io.IOException;
import java.io.InputStream;
import java.util.Base64;
import java.util.Date;

@WebServlet("/createPost")
@MultipartConfig(maxFileSize = 5 * 1024 * 1024) // 5MB max
public class CreatePostServlet extends HttpServlet {
    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        HttpSession session = request.getSession(false);
        if (session == null || session.getAttribute("username") == null) {
            response.sendRedirect("login.jsp");
            return;
        }

        String username = (String) session.getAttribute("username");
        String content = request.getParameter("content");
        Part imagePart = request.getPart("image");

        // Validation
        String error = null;
        String imageBase64 = null;

        if (content == null || content.trim().isEmpty()) {
            error = "Post content is required.";
        } else if (imagePart != null && imagePart.getSize() > 0) {
            String contentType = imagePart.getContentType();
            if (!contentType.equals("image/jpeg") && !contentType.equals("image/png")) {
                error = "Only JPEG or PNG images are allowed.";
            } else {
                // Read InputStream manually (Java 8 compatible)
                InputStream inputStream = imagePart.getInputStream();
                ByteArrayOutputStream outputStream = new ByteArrayOutputStream();
                byte[] buffer = new byte[4096];
                int bytesRead;
                while ((bytesRead = inputStream.read(buffer)) != -1) {
                    outputStream.write(buffer, 0, bytesRead);
                }
                byte[] imageBytes = outputStream.toByteArray();
                imageBase64 = Base64.getEncoder().encodeToString(imageBytes);
                inputStream.close();
                outputStream.close();
            }
        }

        if (error != null) {
            request.setAttribute("error", error);
            request.setAttribute("content", content);
            request.getRequestDispatcher("home.jsp").forward(request, response);
            return;
        }

        // Store post
        MongoDatabase database = MongoDBConnection.getDatabase();
        MongoCollection<Document> posts = database.getCollection("posts");
        Document post = new Document()
                .append("content", content.trim())
                .append("image", imageBase64)
                .append("author", username)
                .append("createdAt", new Date())
                .append("likes", new java.util.ArrayList<String>())
                .append("comments", new java.util.ArrayList<Document>())
                .append("favorites", new java.util.ArrayList<String>());
        posts.insertOne(post);

        response.sendRedirect("home.jsp");
    }
}