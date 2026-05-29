# Elite Fashion Store - Flutter App

## 📁 Project Structure
```
lib/
├── main.dart
├── models/
│   ├── product_model.dart
│   ├── user_model.dart
│   ├── cart_model.dart
│   └── order_model.dart
├── screens/
│   ├── auth/
│   │   ├── login_screen.dart
│   │   └── register_screen.dart
│   ├── home/
│   │   └── home_screen.dart
│   ├── product/
│   │   └── product_details_screen.dart
│   ├── cart/
│   │   ├── cart_screen.dart
│   │   └── checkout_screen.dart
│   ├── profile/
│   │   └── profile_screen.dart
│   └── orders/
│       └── order_history_screen.dart
├── widgets/
│   ├── custom_button.dart
│   ├── custom_textfield.dart
│   ├── product_card.dart
│   ├── category_card.dart
│   └── cart_item.dart
├── services/
│   ├── auth_service.dart
│   └── database_service.dart
├── providers/
│   ├── auth_provider.dart
│   └── cart_provider.dart
├── core/constants/
│   ├── colors.dart
│   ├── strings.dart
│   └── styles.dart
└── utils/
    ├── validators.dart
    └── helpers.dart
```

## 🚀 Setup
1. `flutter pub get`
2. Add Firebase `google-services.json` to `android/app/`
3. Update Firebase config in `main.dart`
4. `flutter run`

## 🔥 Firebase
- Authentication: Email/Password
- Database: Cloud Firestore
- Collections: products, users, orders
