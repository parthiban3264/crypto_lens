# CryptoLens – Flutter Cryptocurrency App

A modern cryptocurrency market tracking and research application built using **Flutter and Dart**.

CryptoLens provides real-time cryptocurrency market information, coin search, interactive price charts, personalized watchlists, and secure user authentication through a clean and responsive mobile interface.

The application follows the **MVVM architecture** with Provider for state management and Dio for REST API communication.

---

## 📱 Application Overview

CryptoLens helps users explore cryptocurrency market information through an intuitive mobile application.

### Key Highlights

- Built with Flutter and Dart.
- MVVM architecture for clean code organization.
- Provider for state management.
- REST API integration using Dio.
- Email OTP and Google authentication.
- Cryptocurrency market data and search.
- Interactive price charts.
- Personalized watchlist.
- Secure JWT token storage.
- Premium dark-themed user interface.

---

## ✨ Features

### 1. Authentication

- Email-based OTP authentication.
- OTP verification.
- Google Sign-In integration.
- JWT-based session management.
- Automatic login session checking.
- User profile retrieval.
- Logout functionality.

### 2. Cryptocurrency Market

- Browse cryptocurrency market listings.
- Display coin name, symbol, logo, and current price.
- Market capitalization ranking.
- 24-hour price change percentage.
- Pull-to-refresh functionality.
- Loading and error states.

### 3. Search & Sorting

- Search cryptocurrencies by name or symbol.
- Search API integration.
- Debounced search input.
- Sort coins by market capitalization.
- Sort by price (high to low / low to high).
- Identify top gainers and losers.

### 4. Coin Details

- Detailed cryptocurrency information.
- Current market price.
- 24-hour price change.
- Market statistics.
- Market capitalization.
- Circulating, total, and maximum supply information.
- Interactive price charts.
- Historical price visualization.
- Coin description and additional information.

### 5. Watchlist

- Add coins to personal watchlist.
- Remove coins from watchlist.
- Retrieve saved cryptocurrencies.
- User-specific watchlist synchronization.
- Watchlist updates without restarting the application.

### 6. Profile Management

- Display authenticated user information.
- Retrieve profile information from backend.
- Secure logout.
- Authentication session management.

### 7. UI / UX

- Premium dark-themed interface.
- Orange accent color system.
- Custom animated splash screen.
- Smooth page transitions.
- Responsive layouts.
- Custom loading indicators.
- Empty and error states.
- Floating notifications.
- Reusable UI components.

---

## 🛠️ Technology Stack

| Technology             | Purpose                               |
| ---------------------- | ------------------------------------- |
| Flutter                | Cross-platform mobile development     |
| Dart                   | Application programming language      |
| MVVM                   | Application architecture              |
| Provider               | State management                      |
| Dio                    | HTTP client and REST API integration  |
| Google Sign-In         | Google authentication                 |
| JWT                    | Authentication and session management |
| Flutter Secure Storage | Secure token storage                  |
| fl_chart               | Interactive cryptocurrency charts     |
| Material Design        | UI components                         |
| Android Studio         | Android development                   |
| Git & GitHub           | Version control                       |

---

## 🏗️ Application Architecture

CryptoLens follows the Model-View-ViewModel (MVVM) architecture to separate UI, business logic, and data operations.

### Architecture Layers

**1. Views**

- Login Screen
- OTP Screen
- Splash Screen
- Market Screen
- Coin Details Screen
- Watchlist Screen
- Profile Screen

Responsible for displaying UI and handling user interactions.

**2. ViewModels**

- AuthViewModel
- CryptoViewModel
- CoinDetailViewModel
- WatchlistViewModel
- ProfileViewModel

Responsible for managing application state, handling business logic, and communicating with repositories.

**3. Repositories**

Responsible for managing data operations and connecting ViewModels with API services.

**4. Core Layer**

Contains shared application infrastructure such as:

- API Client
- API Routes
- API Constants
- Token Storage
- Network Configuration

### Architecture Flow

```text
             Flutter UI
                 |
                 v
              View
                 |
                 v
             ViewModel
                 |
                 v
             Repository
                 |
                 v
              Dio API
                 |
                 v
          NestJS Backend
                 |
          +------+------+
          |             |
          v             v
        MySQL       CoinGecko API
```

---

## 📂 Project Structure

```text
lib/
│
├── core/
│   ├── constants/
│   ├── network/
│   ├── routes/
│   └── storage/
│
├── data/
│   ├── models/
│   └── repositories/
│
├── viewmodels/
│   ├── auth_viewmodel.dart
│   ├── crypto_viewmodel.dart
│   ├── coin_detail_viewmodel.dart
│   ├── watchlist_viewmodel.dart
│   └── profile_viewmodel.dart
│
├── views/
│   ├── splash_screen.dart
│   ├── login_screen.dart
│   ├── otp_screen.dart
│   ├── market_screen.dart
│   ├── coin_detail_screen.dart
│   ├── watchlist_screen.dart
│   └── profile_screen.dart
│
├── widgets/
│   └── main_navigation_screen.dart
│
└── main.dart
```

*The structure above represents the main architectural organization. Individual files and folders may vary in the repository.*

---

## 🔌 Backend Integration

CryptoLens Flutter communicates with a NestJS REST API backend.

### Backend Technologies

- NestJS
- TypeScript
- MySQL
- TypeORM
- JWT Authentication
- Google OAuth 2.0
- CoinGecko API

### Integrated API Functionalities

| Feature      | Integration                     |
| ------------ | ------------------------------- |
| Email OTP    | Send and verify OTP             |
| Google Login | Google ID token authentication  |
| User Profile | Retrieve authenticated user     |
| Market Data  | Cryptocurrency market listings  |
| Search       | Search cryptocurrencies         |
| Coin Details | Cryptocurrency information      |
| Price Charts | Historical price data           |
| Watchlist    | Add, remove, and retrieve coins |

**Backend Repository:** Add your CryptoLens backend GitHub repository link here.

---

## 🎨 UI Design

The application uses a premium dark visual theme designed for cryptocurrency market monitoring.

### Color Palette

| Color           | Hex Code  | Usage                  |
| --------------- | --------- | ---------------------- |
| Background      | `#101114` | Main background        |
| Card Background | `#1B1D22` | Cards and surfaces     |
| Primary Accent  | `#F7931A` | Buttons and highlights |
| Secondary Text  | `#92959F` | Supporting text        |

---

## ⚙️ Installation & Setup

### Prerequisites

- Flutter SDK
- Dart SDK
- Android Studio or VS Code
- Android Emulator or Physical Android Device
- Running CryptoLens Backend API

### 1. Clone Repository

```bash
git clone https://github.com/parthiban3264/crypto_lens
```

### 2. Navigate to Project

```bash
cd crypto_lens
```

### 3. Install Dependencies

```bash
flutter pub get
```

### 4. Configure Backend API URL

Update the API base URL in your API configuration file.

For Android Emulator:

```dart
static const String baseUrl = 'http://10.0.2.2:3000';
```

For a physical Android device, use your computer's local network IP address:

```dart
static const String baseUrl = 'http://YOUR_LOCAL_IP:3000';
```

Make sure the backend server is running and accessible.

### 5. Configure Google Sign-In

Configure your Google OAuth credentials for Android.

- Register the Android application package name.
- Configure the Android SHA-1 certificate fingerprint.
- Configure the Web OAuth Client ID.
- Set up the appropriate Google Sign-In configuration.

Do not commit private OAuth credentials or secrets.

### 6. Run Application

```bash
flutter run
```

### 7. Build APK

```bash
flutter build apk --release
```

Generated APK:

```text
build/app/outputs/flutter-apk/app-release.apk
```

---

## 🧪 Development Practices

- MVVM architecture.
- Separation of concerns.
- Repository pattern.
- Reusable Flutter widgets.
- Asynchronous API handling.
- Loading, error, and empty-state management.
- Secure authentication token storage.
- Git-based version control.
- Modular application structure.

---

## 📈 What I Learned

Through developing CryptoLens, I gained practical experience in:

- Building Flutter applications using MVVM architecture.
- Implementing state management with Provider.
- Integrating REST APIs using Dio.
- Implementing OTP and Google authentication.
- Managing JWT authentication sessions.
- Working with cryptocurrency market APIs.
- Building interactive charts.
- Managing user-specific data through backend APIs.
- Handling API errors and asynchronous operations.
- Designing modern mobile application interfaces.
- Integrating Flutter applications with NestJS and MySQL backends.

---

## 👨‍💻 Developer

**Parthiban R.**

Flutter Developer | Software Developer

- GitHub: [https://github.com/parthiban3264](https://github.com/parthiban3264)
- LinkedIn: [https://linkedin.com/in/parthiban-r-dev](https://linkedin.com/in/parthiban-r-dev)
- Portfolio: [https://parthiban-portfolio-3264.netlify.app/](https://parthiban-portfolio-3264.netlify.app/)

---

## 📌 Project Information

| Detail           | Information                                  |
| ---------------- | -------------------------------------------- |
| Project Name     | CryptoLens                                   |
| Platform         | Android                                      |
| Frontend         | Flutter                                      |
| Language         | Dart                                         |
| Architecture     | MVVM                                         |
| State Management | Provider                                     |
| Backend          | NestJS                                       |
| Database         | MySQL                                        |
| Project Type     | Cryptocurrency Market & Research Application |

---

**CryptoLens – Explore the Crypto Universe.**
