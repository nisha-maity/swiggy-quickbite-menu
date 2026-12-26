# 🍔 Swiggy QuickBite

**Good food. Great mood.**

Swiggy QuickBite is a Flutter-based food ordering application that allows users to explore restaurants, browse menus, search for dishes, manage favourites, and place food orders through a simple and attractive interface.

The application includes Firebase Email/Password Authentication and account-wise local data persistence for cart items and favourite restaurants.

---

## 📱 Overview

QuickBite provides a convenient food ordering experience with restaurant discovery, dish browsing, search and filtering, and a shopping cart with automatic bill calculation.

The application is developed using Flutter and Dart, with Firebase Authentication for user login and registration.

## 📸 Screenshots

### Home Screen
![Home Screen](screenshots/home.jpeg)

### Restaurant Listings
![Restaurant Listings](screenshots/home-restaurants.jpeg)

### Restaurant Menu
![Restaurant Menu](screenshots/menu.jpeg)

### Cart Screen
![Cart Screen](screenshots/cart.jpeg)

### Favourites Screen
![Favourites Screen](screenshots/favourites.jpeg)

## ✨ Features

### 1. User Authentication
- User registration with email and password.
- Existing user login.
- Forgot password functionality.
- Logout functionality.
- Firebase Authentication integration.

### 2. Home Screen
- Displays restaurant listings.
- Restaurant details including name, cuisine, rating and other available information.
- Search restaurants, cuisines and dishes.
- Veg, Non-Veg and 4.0+ rating filters.
- Combined search and filter functionality.
- Clear filters option.

### 3. Restaurant Menu
- Browse restaurant menus.
- View dish names, descriptions, prices and images.
- Veg and Non-Veg indicators.
- Add dishes to the cart.

### 4. Cart Management
- Add and remove dishes.
- Increase and decrease item quantities.
- Maximum quantity limit of 10 per dish.
- Supports one restaurant per cart.
- Displays a replacement confirmation when adding items from another restaurant.
- Automatically calculates item total, delivery fee, GST and final payable amount.

### 5. Favourites
- Add and remove favourite restaurants.
- Dedicated favourites screen.
- Favourite restaurants remain saved after restarting the application.

### 6. Data Persistence
- Cart data is stored separately for each authenticated user.
- Favourite restaurants are stored separately for each authenticated user.
- Cart and favourites remain available after closing and reopening the application.
- Different accounts have separate cart and favourite data.

### 7. Additional Screens
- Splash screen.
- User profile.
- My Orders.
- Help & Support.
- About QuickBite.

## 🛠️ Technology Stack

| Technology | Purpose |
|---|---|
| Flutter | Cross-platform application development |
| Dart | Programming language |
| Firebase Authentication | User registration and login |
| Provider | State management |
| SharedPreferences | Local data persistence |
| Cached Network Image | Loading and caching network images |
| Android Studio / VS Code | Development environment |

### Why Flutter?

Flutter was selected because it allows developers to build attractive cross-platform applications using a single codebase. Its widget-based architecture also makes UI development and maintenance easier.

## 🚀 How to Run

### Prerequisites

- Flutter SDK
- Dart SDK
- Android Studio or VS Code
- Android device or emulator
- Firebase project configured for Android

### Installation

**1. Clone the repository**

```bash
git clone https://github.com/nisha-maity/swiggy-quickbite-menu.git
```

**2. Navigate to the project directory**

```bash
cd swiggy-quickbite-menu
```

**3. Install dependencies**

```bash
flutter pub get
```

**4. Configure Firebase**

Configure your own Firebase project for the Android application using FlutterFire CLI.

Ensure the required Firebase configuration files and generated options are available.

**5. Run the application**

```bash
flutter run
```

## 📂 Folder Structure

The project follows a modular structure to separate screens, models, providers, data and reusable components.

```text
lib/
│
├── data/
│
├── models/
│
├── providers/
│
├── screens/
│
├── widgets/
│
├── auth_gate.dart
├── firebase_options.dart
└── main.dart
│
├── assets/
│   └── images/
│
├── android/
│
├── test/
│
├── pubspec.yaml
└── README.md
```

## 🛒 Cart Calculation Rules

The application follows these billing rules:

| Condition | Delivery Fee |
|---|---:|
| Empty cart | ₹0 |
| Item total below ₹199 | ₹40 |
| Item total from ₹199 to ₹498.99 | ₹30 |
| Item total ₹499 or above | Free |

**GST:** 5% of the item total, rounded to the nearest paisa.

**Final Amount:**

```text
To Pay = Item Total + Delivery Fee + GST
```

### Cart Test Cases

| Test | Item Total | Delivery | GST | To Pay |
|---|---:|---:|---:|---:|
| T1 – Empty cart | ₹0 | ₹0 | ₹0 | ₹0 |
| T2 – 1 × Masala Dosa (₹90) | ₹90 | ₹40 | ₹4.50 | ₹134.50 |
| T3 – 1 × Chicken 65 (₹199) | ₹199 | ₹30 | ₹9.95 | ₹238.95 |
| T4 – Mixed dishes | ₹647 | ₹0 | ₹32.35 | ₹679.35 |
| T5 – 10 × Masala Dosa | ₹900 | ₹0 | ₹45 | ₹945 |

*Note: The table above reproduces the specified PRD test cases. Actual menu prices may differ. During manual testing, Chicken 65 was priced at ₹219, so the corresponding expected totals were adjusted.*

## ⚠️ Known Limitations

- The application requires an internet connection for Firebase Authentication and network-based restaurant or dish images.
- Restaurant and menu information is currently provided through the application's configured menu data.
- The application is a project implementation and does not currently integrate a real restaurant payment gateway or live food delivery service.

## Screen Recording

Watch the complete demonstration of the Swiggy QuickBite application, showcasing authentication, restaurant browsing, search and filters, menu exploration, cart management, billing calculations, favourites and profile functionality.

**[▶ Watch Swiggy QuickBite – App Demonstration](https://youtu.be/2dabzh2MeDA)**

## Download APK

Download the latest Android release of Swiggy QuickBite.

**[⬇ Download Swiggy QuickBite v1.0.0](https://github.com/nisha-maity/swiggy-quickbite-menu/releases/tag/v1.0.0)**

## 👩‍💻 Developed By

**Nisha Maity**

Project: Swiggy QuickBite  
Technology: Flutter & Dart

---

*Built with Flutter ❤️*
