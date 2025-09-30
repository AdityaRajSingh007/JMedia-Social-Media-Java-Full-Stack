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

@WebServlet("/login")
public class LoginServlet extends HttpServlet {
    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        String email = request.getParameter("email");
        String password = request.getParameter("password");

        MongoDatabase database = MongoDBConnection.getDatabase();
        MongoCollection<Document> users = database.getCollection("users");

        Document query = new Document("email", email).append("password", password);
        Document user = users.find(query).first();

        if (user != null) {
            HttpSession session = request.getSession();
            session.setAttribute("username", user.getString("username"));
            response.sendRedirect("home.jsp"); // We’ll create home.jsp later
        } else {
            request.setAttribute("error", "Invalid email or password.");
            request.getRequestDispatcher("login.jsp").forward(request, response);
        }
    }
}