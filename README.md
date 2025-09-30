## JMedia — Java Servlet Social Media App (MongoDB)

Modern social media web app built with Java Servlets/JSP, MongoDB, and Bootstrap. Users can register, log in, create posts with optional images, like/comment/favorite posts, manage friends, and update profile details.

### Highlights
- **Auth**: Register, login, logout, password reset via security question
- **Posts**: Create text posts with optional JPEG/PNG image upload (5MB)
- **Engagement**: Like, comment, favorite, and delete own posts
- **Profile**: View/update profile, change password, list/manage friends
- **Tech**: Java 8+, Servlets 4.0, JSP, MongoDB, Bootstrap 5

### Screenshots
These images are included in the repository root and auto-render on GitHub.

![Login](login.png)

![Home / Post Feed](post.png)

![Comment UI](comment.png)

![Profile](profile.png)

![Profile Dashboard](profile-dashboard.png)

---

## Tech Stack
- **Java**: Servlets/JSP (Servlet API 4.0.1)
- **Web**: JSP, Bootstrap 5, Font Awesome
- **Database**: MongoDB (mongodb-driver-sync 5.x)
- **Build**: Maven (WAR packaging)
- **App Server**: Tomcat 9+ (or any Servlet 4.0–compatible container)

Key dependencies are declared in `codebase/pom.xml` and the final WAR name is `untitled1.war`.

---

## Project Structure

```
codebase/
  pom.xml
  src/main/java/com/socialmedia/
    util/MongoDBConnection.java
    model/User.java
    servlet/
      LoginServlet.java
      RegisterServlet.java
      LogoutServlet.java
      ForgotPasswordServlet.java
      CreatePostServlet.java
      LikePostServlet.java
      CommentPostServlet.java
      FavoritePostServlet.java
      DeletePostServlet.java
      ProfileServlet.java
      AddFriendServlet.java
      RemoveFriendServlet.java
      UpdateProfileServlet.java
  src/main/webapp/
    login.jsp
    register.jsp
    home.jsp
    profile.jsp
    forgot-password.jsp
    style.css
    WEB-INF/web.xml
```

---

## Features in Detail

- **Authentication**
  - Registration with validation: name, mobile, email, password, security QA
  - Session-based login/logout
  - Forgot password flow using security question/answer

- **Posting & Feed**
  - Create text posts with optional image (JPEG/PNG, max 5MB)
  - Global feed (`home.jsp`) ordered by `createdAt` descending
  - Relative timestamps rendered via Moment.js

- **Interactions**
  - Like/unlike posts
  - Comment on posts
  - Favorite/unfavorite posts
  - Authors can delete their own posts

- **Profile**
  - View profile (name, email, mobile)
  - Update mobile
  - Change password via `forgot-password.jsp`
  - Manage friends: add/unfriend
  - View own posts and favorited posts

---

## Endpoints (Servlet Routes)

- `POST /login` → `LoginServlet` — authenticate user
- `POST /register` → `RegisterServlet` — create account
- `GET /logout` → `LogoutServlet` — end session
- `POST /forgot-password` → `ForgotPasswordServlet` — 2-step reset flow
- `POST /createPost` → `CreatePostServlet` — create new post
- `POST /likePost` → `LikePostServlet` — like/unlike a post
- `POST /commentPost` → `CommentPostServlet` — add a comment
- `POST /favoritePost` → `FavoritePostServlet` — favorite/unfavorite
- `POST /deletePost` → `DeletePostServlet` — delete own post
- `GET /profile` → `ProfileServlet` — profile page
- `POST /addFriend` → `AddFriendServlet` — add mutual friendship
- `POST /removeFriend` → `RemoveFriendServlet` — remove friendship
- `POST /updateProfile` → `UpdateProfileServlet` — update mobile

JSP routes:
- `login.jsp` (welcome page)
- `register.jsp`
- `home.jsp`
- `profile.jsp`
- `forgot-password.jsp`

---

## Database

Connection: `mongodb://localhost:27017` (see `MongoDBConnection.java`), database: `socialmedia_db`.

Collections used:
- `users`
  - Example fields: `username` (String), `email` (String), `password` (String, plaintext — see note), `mobile` (String|null), `securityQuestion` (String), `securityAnswer` (normalized lowercase String), `friends` (Array<String>)
- `posts`
  - Example fields: `content` (String), `image` (Base64 String|null), `author` (String), `createdAt` (Date), `likes` (Array<String>), `comments` (Array<{ username, content, createdAt }>), `favorites` (Array<String>)

Indexes are not explicitly created in code; for production, add indexes on `users.email`, `users.username`, `posts.createdAt`.

---

## Prerequisites
- Java 8 or newer (JDK)
- Maven 3.8+
- MongoDB 5+
- Apache Tomcat 9+ (or any Servlet 4.0 compatible container)

---

## Local Setup (Windows/macOS/Linux)

1) Start MongoDB locally:
```bash
mongod
```

2) Build the WAR:
```bash
mvn -f codebase/pom.xml clean package
```

3) Deploy to Tomcat:
- Copy `codebase/target/untitled1.war` to your Tomcat `webapps/` directory
- Start Tomcat and wait for deployment

4) Open the app:
- `http://localhost:8080/untitled1/login.jsp` (welcome file points to `login.jsp`)

If you prefer a different context path, rename the WAR or adjust your server configuration.

---

## Configuration

The MongoDB URI and database name are hardcoded in `MongoDBConnection.java`:
- URI: `mongodb://localhost:27017`
- DB: `socialmedia_db`

To change this, update `codebase/src/main/java/com/socialmedia/util/MongoDBConnection.java` and rebuild.

---

## Development Notes and Caveats

- Passwords are currently stored in plaintext for simplicity. For any non-demo use, hash with BCrypt/Argon2 and add salt.
- Input validation exists for registration/profile updates but not exhaustively across all flows.
- File uploads are limited to JPEG/PNG up to 5MB; images are stored as Base64 in the `posts` collection (sufficient for demo but not optimal for production).
- No CSRF tokens or advanced auth flows are implemented; session-based only.
- Consider adding MongoDB indexes and proper error handling/logging for production.

---

## How to Run Tests

There are no automated tests yet. Suggested next steps: add JUnit/Jakarta Servlet mocks for servlets and integration tests with an in-memory Mongo emulator or test container.

---

## Roadmap Ideas
- Password hashing and email verification
- Image storage in object storage (S3/MinIO) with CDN
- Pagination and infinite scroll for feed
- Profile pictures and richer user settings
- Notifications and real-time updates (WebSocket)
- Docker Compose for app + MongoDB

---

## License

This project is provided as-is for educational/demo purposes. Add your preferred license if publishing publicly.


