# Campus Find – Flutter MVP

A university lost-and-found mobile application built for **Kisii University**.

---

## 📱 Features

- **Splash Screen** with campus background image and animated logo
- **Login Screen** with simulated Google Sign-In (no real auth)
- **Profile Setup** – name, email, course, student ID saved locally
- **Home Feed** – browse Lost & Found items with category filters
- **Post Item** – bottom-sheet form with proof-of-ownership upload (lost items)
- **Item Detail** – full view with claim, appeal, comparison flows
- **Double Comparison** – match confidence UI to compare lost vs found items
- **Search** – full-text filter across all items with type/category filters
- **Chat System** – real-time-feel chat with simulated auto-replies
- **Notifications** – local notifications with badge count, random simulated alerts
- **Profile Screen** – user stats, my posts, security office verification panel
- **My Posts** – tabbed view of personal lost/found listings
- **Other User Profile** – view any poster's profile and message them
- **Claim & Appeal Flows** – full bottom-sheet workflows

---

## 🏗️ Architecture

```
lib/
├── core/
│   ├── app_colors.dart      # All colors (never inline)
│   ├── app_typography.dart  # Urbanist font + size scale
│   └── theme.dart           # ThemeData + AppShadows
├── models/
│   └── models.dart          # UserProfile, Item, Chat, Notification
├── services/
│   └── local_storage_service.dart  # SharedPreferences persistence
├── screens/                 # All screen files
├── widgets/
│   └── shared_widgets.dart  # Reusable components
└── main.dart
```

---

## 🚀 Run Instructions

### Prerequisites
- Flutter SDK **3.x** or newer ([install](https://flutter.dev/docs/get-started/install))
- An Android emulator, iOS simulator, or physical device
- Internet connection (network images loaded from pinimg.com)

### Steps

```bash
# 1. Navigate into the project
cd campus_find

# 2. Get dependencies
flutter pub get

# 3. Run the app
flutter run

# For a specific platform
flutter run -d android
flutter run -d ios
flutter run -d chrome    # (web – limited SharedPreferences support)
```

---

## 📦 Dependencies

| Package | Purpose |
|---|---|
| `google_fonts` | Urbanist font |
| `shared_preferences` | Local data persistence |
| `path_provider` | File system paths |
| `uuid` | Unique IDs for items, messages, etc. |
| `image_picker` | Simulated proof upload |
| `fluttertoast` | Toast notifications |
| `intl` | Date formatting |
| `cached_network_image` | Efficient network image loading with shimmer |
| `shimmer` | Loading skeleton effect |

---

## 🎨 Design System

- **Colors**: `app_colors.dart` – white background, black text, blue primary, red danger
- **Typography**: Urbanist font (via Google Fonts) at 12/14/16/18/20/24/28/32px
- **Shadows**: Card, button, bottom-sheet, floating (defined in `theme.dart`)
- **Bottom Sheets**: Used for forms, item details, claim/appeal flows

---

## ⚠️ Notes

- **No backend** – everything stored in SharedPreferences
- Network images require internet connection
- Proof of ownership upload is simulated (no actual file I/O shown)
- Chat replies are randomly selected from a preset list
- Notification pop-ups trigger every ~45 seconds automatically
