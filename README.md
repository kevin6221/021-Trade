# 021 Trade 📈

A premium, high-performance stock trading application built with Flutter. **021 Trade** provides real-time market data, dynamic stock tracking, and a sleek, modern user interface designed for today's active traders.

## ✨ Features

- **🚀 Live Dynamic Header**: Real-time market indices and top-performing stocks from your watchlist displayed in a sleek, animated header.
- **📋 Feature-Driven Watchlist**: Advanced modular architecture for managing stocks, optimized for performance and scalability.
- **↔️ Drag-and-Drop Reordering**: Personalize your trading view with intuitive gesture-based reordering.
- **🔍 Smart Search & Filtering**: Instant search results with professional "Not Found" states and easy-reset functionality.
- **🌐 Professional Localization**: Full support for English and Hindi using a JSON-based localization engine and clean extension methods.
- **🎨 Premium UI/UX**: Powered by **Google Fonts (Inter)**, **Shimmer effect** loaders, and a consistent modern design system.
- **🛡️ Resilience & Offline Support**: Intelligent caching fallback to handle network errors or API rate limits (HTTP 429).
- **⚡ Real-Time Prices**: Low-latency live price updates powered by WebSockets.

## 🛠️ Tech Stack

- **Framework**: [Flutter](https://flutter.dev)
- **State Management**: [flutter_bloc](https://pub.dev/packages/flutter_bloc) with [Equatable](https://pub.dev/packages/equatable)
- **Dependency Injection**: [GetIt](https://pub.dev/packages/get_it)
- **Networking**: [Dio](https://pub.dev/packages/dio) (API) & [web_socket_channel](https://pub.dev/packages/web_socket_channel) (Real-time)
- **Navigation**: [GoRouter](https://pub.dev/packages/go_router) (Navigator 2.0)
- **Theming**: [Provider](https://pub.dev/packages/provider) for dynamic theme/language switching
- **Typography**: [Google Fonts (Inter)](https://pub.dev/packages/google_fonts)

## 📦 Project Structure (Feature-Driven Architecture)

```text
lib/app/
├── core/                # Global configurations & shared components
│   ├── controller/      # Global state (Theme, Language)
│   ├── models/          # Shared data models (Stock)
│   └── widgets/         # Reusable UI (Shimmer, NoDataView)
├── modules/             # Feature-based organization
│   └── watchlist/       # Watchlist Feature
│       ├── model/       # Repositories & Data Logic
│       ├── view/        # UI Pages & Sub-widgets
│       └── view_model/  # Logic Layer (BLoCs)
└── utils/               # Infrastructure & Helper functions
    ├── constants/       # API endpoints, assets, routes
    ├── extensions/      # BuildContext & Iterable extensions
    └── manager/         # Di, API, Storage & Nav managers
```

## 🚀 Getting Started

### Prerequisites

- Flutter SDK (^3.35.4)
- A CoinGecko API key (optional, default uses free tier)

### Installation

1. **Clone the repository:**
   ```bash
   git clone https://github.com/your-username/021trade.git
   cd trade_021
   ```

2. **Install dependencies:**
   ```bash
   flutter pub get
   ```

3. **Run the application:**
   ```bash
   flutter run
   ```

## 🌍 Localization

The app uses a custom JSON-based localization system. Translations are stored in `assets/lang/` and can be accessed anywhere in the UI using:
```dart
context.tr('key_name')
```

## 📄 License

This project is licensed under the MIT License.
