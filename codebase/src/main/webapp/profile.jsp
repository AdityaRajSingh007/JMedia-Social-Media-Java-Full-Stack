<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="com.mongodb.client.MongoCollection, com.mongodb.client.MongoDatabase, com.socialmedia.util.MongoDBConnection, org.bson.Document, java.util.List, java.util.ArrayList, java.text.SimpleDateFormat" %>
<html>
<head>
    <title>Profile - Social Media App</title>
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/css/bootstrap.min.css" rel="stylesheet">
    <link rel="stylesheet" href="style.css">
    <script src="https://cdnjs.cloudflare.com/ajax/libs/moment.js/2.29.4/moment.min.js"></script>
</head>
<body>
    <div class="container">
        <div class="row justify-content-center mt-5">
            <div class="col-md-8">
                <!-- Profile Details -->
                <div class="card shadow profile-card mb-4">
                    <div class="card-body">
                        <h2 class="card-title text-center mb-4">Your Profile</h2>
                        <% if (request.getAttribute("error") != null) { %>
                            <div class="alert alert-danger" role="alert">
                                <%= request.getAttribute("error") %>
                            </div>
                        <% } %>
                        <% if (request.getAttribute("success") != null) { %>
                            <div class="alert alert-success" role="alert">
                                <%= request.getAttribute("success") %>
                            </div>
                        <% } %>
                        <form action="updateProfile" method="post">
                            <div class="mb-3">
                                <label class="form-label">Name</label>
                                <p class="form-control-static"><%= request.getAttribute("username") %></p>
                            </div>
                            <div class="mb-3">
                                <label for="mobile" class="form-label">Mobile Number</label>
                                <input type="text" class="form-control" id="mobile" name="mobile" value="<%= request.getAttribute("mobile") != null ? request.getAttribute("mobile") : "" %>" pattern="[6-9]\\d{9}" placeholder="7878457246">
                            </div>
                            <div class="mb-3">
                                <label for="email" class="form-label">Email</label>
                                <input type="email" class="form-control" id="email" value="<%= request.getAttribute("email") %>" disabled>
                            </div>
                            <div class="mb-3">
                                <a href="forgot-password.jsp" class="btn btn-outline-primary">Change Password</a>
                            </div>
                            <button type="submit" class="btn btn-primary w-100">Save Changes</button>
                        </form>
                        <div class="text-center mt-3">
                            <a href="home.jsp" class="btn btn-outline-primary">Back to Home</a>
                        </div>
                    </div>
                </div>

                <!-- Friends -->
                <h3 class="section-header mb-3">Friends</h3>
                <div class="card shadow profile-card mb-4">
                    <div class="card-body">
                        <form action="addFriend" method="post" class="mb-3">
                            <div class="input-group">
                                <input type="text" class="form-control" name="friendUsername" placeholder="Enter username to add as friend" required>
                                <button type="submit" class="btn btn-primary">Add Friend</button>
                            </div>
                        </form>
                        <%
                            List<String> friends = (List<String>) request.getAttribute("friends");
                            if (friends == null || friends.isEmpty()) {
                        %>
                            <p class="text-muted">No friends yet.</p>
                        <% } else { %>
                            <ul class="list-group">
                                <% for (String friend : friends) { %>
                                    <li class="list-group-item d-flex justify-content-between align-items-center">
                                        <%= friend %>
                                        <form action="removeFriend" method="post" class="m-0">
                                            <input type="hidden" name="friendUsername" value="<%= friend %>">
                                            <button type="submit" class="btn btn-outline-danger btn-sm">Unfriend</button>
                                        </form>
                                    </li>
                                <% } %>
                            </ul>
                        <% } %>
                    </div>
                </div>

                <!-- My Posts -->
                <h3 class="section-header mb-3">My Posts</h3>
                <%
                    SimpleDateFormat isoFormat = new SimpleDateFormat("yyyy-MM-dd'T'HH:mm:ss'Z'");
                    isoFormat.setTimeZone(java.util.TimeZone.getTimeZone("UTC"));
                    List<Document> myPosts = (List<Document>) request.getAttribute("myPosts");
                    String currentUsername = (String) session.getAttribute("username");
                    if (myPosts.isEmpty()) {
                %>
                    <p class="text-muted">No posts yet.</p>
                <% } else { %>
                    <% for (Document post : myPosts) {
                        String postId = post.getObjectId("_id").toString();
                        List<String> likes = post.getList("likes", String.class, new ArrayList<>());
                        List<Document> comments = post.getList("comments", Document.class, new ArrayList<>());
                        List<String> favorites = post.getList("favorites", String.class, new ArrayList<>());
                        boolean hasLiked = likes.contains(currentUsername);
                        boolean hasFavorited = favorites.contains(currentUsername);
                        boolean isAuthor = post.getString("author").equals(currentUsername);
                        String isoDate = isoFormat.format(post.getDate("createdAt"));
                    %>
                        <div class="card shadow post-card mb-4">
                            <div class="card-body">
                                <h5 class="card-title"><%= post.getString("author") %></h5>
                                <p class="text-muted timestamp" data-timestamp="<%= isoDate %>"></p>
                                <p class="card-text"><%= post.getString("content") %></p>
                                <% if (post.getString("image") != null) { %>
                                    <img src="data:image/jpeg;base64,<%= post.getString("image") %>" class="img-fluid rounded mb-3" alt="Post Image">
                                <% } %>
                                <div class="d-flex justify-content-between mb-2">
                                    <span><%= likes.size() %> Like<%= likes.size() == 1 ? "" : "s" %></span>
                                    <span><%= comments.size() %> Comment<%= comments.size() == 1 ? "" : "s" %></span>
                                    <span><%= favorites.size() %> Favorite<%= favorites.size() == 1 ? "" : "s" %></span>
                                </div>
                                <div class="d-flex gap-2 mb-3">
                                    <form action="likePost" method="post" class="m-0">
                                        <input type="hidden" name="postId" value="<%= postId %>">
                                        <input type="hidden" name="redirectTo" value="profile">
                                        <button type="submit" class="btn btn-outline-primary btn-sm">
                                            <i class="fas fa-heart <%= hasLiked ? "text-danger" : "" %>"></i> <%= hasLiked ? "Unlike" : "Like" %>
                                        </button>
                                    </form>
                                    <button class="btn btn-outline-primary btn-sm toggle-comments" data-post-id="<%= postId %>">
                                        <i class="fas fa-comment"></i> Comment
                                    </button>
                                    <form action="favoritePost" method="post" class="m-0">
                                        <input type="hidden" name="postId" value="<%= postId %>">
                                        <input type="hidden" name="redirectTo" value="profile">
                                        <button type="submit" class="btn btn-outline-primary btn-sm">
                                            <i class="fas fa-star <%= hasFavorited ? "text-warning" : "" %>"></i> <%= hasFavorited ? "Unfavorite" : "Favorite" %>
                                        </button>
                                    </form>
                                    <% if (isAuthor) { %>
                                        <form action="deletePost" method="post" class="m-0">
                                            <input type="hidden" name="postId" value="<%= postId %>">
                                            <input type="hidden" name="redirectTo" value="profile">
                                            <button type="submit" class="btn btn-outline-danger btn-sm">
                                                <i class="fas fa-trash"></i> Delete
                                            </button>
                                        </form>
                                    <% } %>
                                </div>
                                <!-- Comment Form -->
                                <div class="comment-section d-none" id="comments-<%= postId %>">
                                    <form action="commentPost" method="post" class="mb-3">
                                        <input type="hidden" name="postId" value="<%= postId %>">
                                        <input type="hidden" name="redirectTo" value="profile">
                                        <div class="input-group">
                                            <input type="text" class="form-control" name="commentContent" placeholder="Write a comment..." required>
                                            <button type="submit" class="btn btn-primary">Comment</button>
                                        </div>
                                    </form>
                                    <!-- Comments List -->
                                    <% for (Document comment : comments) {
                                        String commentIsoDate = isoFormat.format(comment.getDate("createdAt"));
                                    %>
                                        <div class="comment mb-2">
                                            <strong><%= comment.getString("username") %></strong>
                                            <span class="text-muted timestamp ms-2" data-timestamp="<%= commentIsoDate %>"></span>
                                            <p class="mb-0"><%= comment.getString("content") %></p>
                                        </div>
                                    <% } %>
                                </div>
                            </div>
                        </div>
                    <% } %>
                <% } %>

                <!-- Favorited Posts -->
                <h3 class="section-header mb-3">Favorited Posts</h3>
                <%
                    List<Document> favoritedPosts = (List<Document>) request.getAttribute("favoritedPosts");
                    if (favoritedPosts.isEmpty()) {
                %>
                    <p class="text-muted">No favorited posts yet.</p>
                <% } else { %>
                    <% for (Document post : favoritedPosts) {
                        String postId = post.getObjectId("_id").toString();
                        List<String> likes = post.getList("likes", String.class, new ArrayList<>());
                        List<Document> comments = post.getList("comments", Document.class, new ArrayList<>());
                        List<String> favorites = post.getList("favorites", String.class, new ArrayList<>());
                        boolean hasLiked = likes.contains(currentUsername);
                        boolean hasFavorited = favorites.contains(currentUsername);
                        boolean isAuthor = post.getString("author").equals(currentUsername);
                        String isoDate = isoFormat.format(post.getDate("createdAt"));
                    %>
                        <div class="card shadow post-card mb-4">
                            <div class="card-body">
                                <h5 class="card-title"><%= post.getString("author") %></h5>
                                <p class="text-muted timestamp" data-timestamp="<%= isoDate %>"></p>
                                <p class="card-text"><%= post.getString("content") %></p>
                                <% if (post.getString("image") != null) { %>
                                    <img src="data:image/jpeg;base64,<%= post.getString("image") %>" class="img-fluid rounded mb-3" alt="Post Image">
                                <% } %>
                                <div class="d-flex justify-content-between mb-2">
                                    <span><%= likes.size() %> Like<%= likes.size() == 1 ? "" : "s" %></span>
                                    <span><%= comments.size() %> Comment<%= comments.size() == 1 ? "" : "s" %></span>
                                    <span><%= favorites.size() %> Favorite<%= favorites.size() == 1 ? "" : "s" %></span>
                                </div>
                                <div class="d-flex gap-2 mb-3">
                                    <form action="likePost" method="post" class="m-0">
                                        <input type="hidden" name="postId" value="<%= postId %>">
                                        <input type="hidden" name="redirectTo" value="profile">
                                        <button type="submit" class="btn btn-outline-primary btn-sm">
                                            <i class="fas fa-heart <%= hasLiked ? "text-danger" : "" %>"></i> <%= hasLiked ? "Unlike" : "Like" %>
                                        </button>
                                    </form>
                                    <button class="btn btn-outline-primary btn-sm toggle-comments" data-post-id="<%= postId %>">
                                        <i class="fas fa-comment"></i> Comment
                                    </button>
                                    <form action="favoritePost" method="post" class="m-0">
                                        <input type="hidden" name="postId" value="<%= postId %>">
                                        <input type="hidden" name="redirectTo" value="profile">
                                        <button type="submit" class="btn btn-outline-primary btn-sm">
                                            <i class="fas fa-star <%= hasFavorited ? "text-warning" : "" %>"></i> <%= hasFavorited ? "Unfavorite" : "Favorite" %>
                                        </button>
                                    </form>
                                    <% if (isAuthor) { %>
                                        <form action="deletePost" method="post" class="m-0">
                                            <input type="hidden" name="postId" value="<%= postId %>">
                                            <button type="submit" class="btn btn-outline-danger btn-sm">
                                                <i class="fas fa-trash"></i> Delete
                                            </button>
                                        </form>
                                    <% } %>
                                </div>
                                <!-- Comment Form -->
                                <div class="comment-section d-none" id="comments-<%= postId %>">
                                    <form action="commentPost" method="post" class="mb-3">
                                        <input type="hidden" name="postId" value="<%= postId %>">
                                        <input type="hidden" name="redirectTo" value="profile">
                                        <div class="input-group">
                                            <input type="text" class="form-control" name="commentContent" placeholder="Write a comment..." required>
                                            <button type="submit" class="btn btn-primary">Comment</button>
                                        </div>
                                    </form>
                                    <!-- Comments List -->
                                    <% for (Document comment : comments) {
                                        String commentIsoDate = isoFormat.format(comment.getDate("createdAt"));
                                    %>
                                        <div class="comment mb-2">
                                            <strong><%= comment.getString("username") %></strong>
                                            <span class="text-muted timestamp ms-2" data-timestamp="<%= commentIsoDate %>"></span>
                                            <p class="mb-0"><%= comment.getString("content") %></p>
                                        </div>
                                    <% } %>
                                </div>
                            </div>
                        </div>
                    <% } %>
                <% } %>
            </div>
        </div>
    </div>

    <script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/js/bootstrap.bundle.min.js"></script>
    <script src="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.2/js/all.min.js"></script>
    <script>
        document.addEventListener('DOMContentLoaded', function() {
            // Relative Timestamps
            document.querySelectorAll('.timestamp').forEach(function(element) {
                const timestamp = element.getAttribute('data-timestamp');
                if (timestamp && moment(timestamp).isValid()) {
                    element.textContent = moment(timestamp).fromNow();
                } else {
                    element.textContent = 'Just now';
                }
            });

            // Toggle Comments
            document.querySelectorAll('.toggle-comments').forEach(function(button) {
                button.addEventListener('click', function() {
                    const postId = this.getAttribute('data-post-id');
                    const commentSection = document.getElementById('comments-' + postId);
                    if (commentSection) {
                        commentSection.classList.toggle('d-none');
                    } else {
                        console.error('Comment section not found for postId: ' + postId);
                    }
                });
            });
        });
    </script>
</body>
</html>