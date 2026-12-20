# 📸 Instagram Clone — Flutter & Firebase

A feature-rich Instagram-inspired social media application built using **Flutter, Firebase, and Cloudinary**. This project replicates essential Instagram functionalities, including authentication, posts, likes, comments, stories, user profiles, search, and post sharing.

The application is designed with a responsive interface to support both mobile and web layouts.

---

## ✨ Features

### 🔐 Authentication
- User Sign Up and Login
- Firebase Authentication integration
- Authentication state management
- Automatic navigation based on login status
- Logout functionality

### 🏠 Home Feed
- Display posts from users
- Real-time posts using Cloud Firestore
- Instagram-style feed layout
- Responsive feed design

### 🖼️ Posts
- Upload images using Cloudinary
- Add captions to posts
- Store post information in Cloud Firestore
- Display uploaded posts in the feed

### ❤️ Likes & Saved Posts
- Like and unlike posts
- Store likes in Firestore
- Save posts
- View saved posts separately

### 💬 Comments
- Add comments to posts
- Display comments
- Show user information with comments
- Firestore integration for comment management

### 👤 User Profiles
- View user profiles
- Display profile information and posts
- Edit profile details
- Update username, full name, bio, and profile picture
- Follow and unfollow users
- View followers and following lists

### 📖 Stories
- Stories interface
- Add stories
- Story viewer screen
- Story data management using Firestore
- Story image handling

### 🔎 Search
- Search users by username
- Search users by full name
- Display matching user results
- Navigate to user profiles from search results

### 📤 Share Posts
- Open the share screen from a post
- Display suggested users
- Search for users
- Select multiple recipients
- Share posts with selected users
- Store shared post records in Firestore
- Success and error feedback

### 📱 Responsive UI
- Mobile screen layout
- Web screen layout
- Responsive navigation
- Web-friendly feed width and layout

### ⚙️ Error Handling
- Loading indicators
- Image loading fallbacks
- Firestore error handling
- Retry functionality where applicable
- Safe Firebase data parsing

---

## 🛠️ Technologies Used

| Technology | Purpose |
|---|---|
| Flutter | Frontend development |
| Dart | Programming language |
| Firebase Authentication | User authentication |
| Cloud Firestore | Database |
| Cloudinary | Image storage and uploads |
| Provider | State management |
| Image Picker | Image selection |
| VS Code | Development environment |
| Git & GitHub | Version control |

---

## 📂 Project Structure

```text
lib/
│
├── models/
│   ├── post.dart
│   ├── user.dart
│   ├── comment.dart
│   └── story.dart
│
├── providers/
│   └── user_provider.dart
│
├── resources/
│   ├── auth_methods.dart
│   ├── post_methods.dart
│   ├── storage_methods.dart
│   ├── comment_methods.dart
│   ├── follow_methods.dart
│   ├── story_methods.dart
│   └── share_methods.dart
│
├── responsive/
│   ├── mobile_screen_layout.dart
│   ├── responsive_layout_screen.dart
│   └── web_screen_layout.dart
│
├── screens/
│   ├── add_post_screen.dart
│   ├── feed_screen.dart
│   ├── login_screen.dart
│   ├── sign_up_screen.dart
│   ├── saved_posts_screen.dart
│   ├── comments_screen.dart
│   ├── profile_screen.dart
│   ├── followers_screen.dart
│   ├── following_screen.dart
│   ├── edit_profile_screen.dart
│   ├── add_story_screen.dart
│   ├── story_viewer_screen.dart
│   ├── search_screen.dart
│   └── share_post_screen.dart
│
├── utils/
│   ├── colors.dart
│   └── utils.dart
│
├── widgets/
│   ├── bottom_navigation.dart
│   ├── post_card.dart
│   ├── stories.dart
│   ├── text_field.dart
│   ├── follow_button.dart
│   └── comment_card.dart
│
├── auth_wrapper.dart
├── dimensions.dart
└── main.dart
```

---

## 🚀 Getting Started

Follow these steps to run the project locally.

### 1. Clone the Repository

```bash
git clone YOUR_GITHUB_REPOSITORY_URL
```

### 2. Open the Project

```bash
cd instagram
```

### 3. Install Dependencies

```bash
flutter pub get
```

### 4. Configure Firebase

- Create a Firebase project.
- Enable Firebase Authentication.
- Configure Cloud Firestore.
- Add the required Firebase configuration for your platform.
- Ensure the Firebase initialization is configured correctly.

### 5. Configure Cloudinary

- Create a Cloudinary account.
- Configure an upload preset.
- Add your Cloudinary cloud name and upload preset to the project configuration.

**Note:** Do not commit private credentials, API secrets, or sensitive configuration files to GitHub.

### 6. Run the Application

For Chrome:

```bash
flutter run -d chrome
```

For an available mobile device:

```bash
flutter run
```

---

## 🗺️ Project Progress

- [x] Authentication
- [x] Home Feed
- [x] Post Upload
- [x] Likes
- [x] Saved Posts
- [x] Comments
- [x] User Profiles
- [x] Edit Profile
- [x] Follow / Unfollow
- [x] Followers & Following
- [x] Stories
- [x] Responsive UI
- [x] Web Compatibility Improvements
- [x] Search Users
- [x] Share Posts
- [ ] Final Application Testing
- [ ] Final Bug Fixes
- [ ] Firebase Security Rules Configuration

---

## 🔒 Security

Firebase security rules and production-level access restrictions still need final configuration before deployment.

Never expose private credentials or API secrets in a public repository.

---

## 🎯 Project Goal

The main goal of this project is to strengthen practical Flutter development skills by building a real-world social media application.

Through this project, I am learning and implementing:

- Flutter UI development
- Firebase Authentication
- Cloud Firestore database operations
- State management with Provider
- Image uploads using Cloudinary
- Responsive application development
- CRUD operations
- Git and GitHub version control
- Real-world application architecture

---

## 👨‍💻 Developer

**Flutter & Firebase Learning Project**

Built with ❤️ using Flutter and Firebase.

---

*This project is continuously being improved. More features, testing, and optimizations will be added as development progresses.*