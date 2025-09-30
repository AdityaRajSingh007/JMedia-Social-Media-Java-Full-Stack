<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="com.mongodb.client.MongoCollection, com.mongodb.client.MongoDatabase, com.socialmedia.util.MongoDBConnection, org.bson.Document, java.util.List, java.util.ArrayList, java.text.SimpleDateFormat" %>
<html>
<head>
    <title>Welcome - Social Media App</title>
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/css/bootstrap.min.css" rel="stylesheet">
    <link rel="stylesheet" href="style.css">
    <script src="https://cdnjs.cloudflare.com/ajax/libs/moment.js/2.29.4/moment.min.js"></script>
</head>
<body>
    <div class="container">
        <div class="row justify-content-center mt-5">
            <div class="col-md-8">
                <div class="card shadow mb-4">
                    <div class="card-body">
                        <h2 class="card-title text-center mb-4">Welcome, <%= session.getAttribute("username") %>!</h2>
                        <% if (request.getAttribute("error") != null) { %>
                            <div class="alert alert-danger" role="alert">
                                <%= request.getAttribute("error") %>
                            </div>
                        <% } %>
                        <form action="createPost" method="post" enctype="multipart/form-data">
                            <div class="mb-3">
                                <textarea class="form-control" name="content" rows="4" placeholder="What's on your mind?" required><%= request.getAttribute("content") != null ? request.getAttribute("content") : "" %></textarea>
                            </div>
                            <div class="mb-3">
                                <label for="image" class="form-label">Add Image (JPEG/PNG, max 5MB)</label>
                                <input type="file" class="form-control" id="image" name="image" accept="image/jpeg,image/png">
                                <img id="imagePreview" class="preview-image d-none mt-2" src="" alt="Image Preview">
                            </div>
                            <button type="submit" class="btn btn-primary w-100">Post</button>
                        </form>
                        <div class="text-center mt-3">
                            <a href="profile" class="btn btn-outline-primary me-2">Profile</a>
                            <a href="logout" class="btn btn-outline-primary">Logout</a>
                        </div>
                    </div>
                </div>

                <!-- Post Feed -->
                <%
                    SimpleDateFormat isoFormat = new SimpleDateFormat("yyyy-MM-dd'T'HH:mm:ss'Z'");
                    isoFormat.setTimeZone(java.util.TimeZone.getTimeZone("UTC"));
                    MongoDatabase database = MongoDBConnection.getDatabase();
                    MongoCollection<Document> posts = database.getCollection("posts");
                    List<Document> postList = posts.find().sort(new Document("createdAt", -1)).into(new ArrayList<>());
                    String currentUsername = (String) session.getAttribute("username");
                    for (Document post : postList) {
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
                                <input type="hidden" name="redirectTo" value="home">
                                <button type="submit" class="btn btn-outline-primary btn-sm">
                                    <i class="fas fa-heart <%= hasLiked ? "text-danger" : "" %>"></i> <%= hasLiked ? "Unlike" : "Like" %>
                                </button>
                                </form>
                                <button class="btn btn-outline-primary btn-sm toggle-comments" data-post-id="<%= postId %>">
                                    <i class="fas fa-comment"></i> Comment
                                </button>
                                <form action="favoritePost" method="post" class="m-0">
                                <input type="hidden" name="postId" value="<%= postId %>">
                                <input type="hidden" name="redirectTo" value="home">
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
                            <div class="comment-section d-none" id="comments-<%= postId %>">
                                <form action="commentPost" method="post" class="mb-3">
                                    <input type="hidden" name="postId" value="<%= postId %>">
                                    <div class="input-group">
                                        <input type="text" class="form-control" name="commentContent" placeholder="Write a comment..." required>
                                        <button type="submit" class="btn btn-primary">Comment</button>
                                    </div>
                                </form>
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
            </div>
        </div>
    </div>

    <script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/js/bootstrap.bundle.min.js"></script>
    <script src="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.2/js/all.min.js"></script>
    <script>
        document.getElementById('image').addEventListener('change', function(event) {
            const preview = document.getElementById('imagePreview');
            const file = event.target.files[0];
            if (file) {
                preview.src = URL.createObjectURL(file);
                preview.classList.remove('d-none');
            } else {
                preview.classList.add('d-none');
            }
        });

        document.querySelectorAll('.timestamp').forEach(function(element) {
            const timestamp = element.getAttribute('data-timestamp');
            if (timestamp && moment(timestamp).isValid()) {
                element.textContent = moment(timestamp).fromNow();
            } else {
                element.textContent = 'Just now';
            }
        });

        document.querySelectorAll('.toggle-comments').forEach(function(button) {
            button.addEventListener('click', function() {
                const postId = this.getAttribute('data-post-id');
                const commentSection = document.getElementById('comments-' + postId);
                commentSection.classList.toggle('d-none');
            });
        });
    </script>
</body>
</html>