# 💊 DoseMate – Smart Medication Organizer

DoseMate is a Flutter mobile application designed to help users organize their medications, manage daily doses, and receive reminders to take their medicine on time.

## ✨ Features

- **Medication Management:** Add, edit, view, and delete medicines.
- **Daily Reminders:** Schedule local notifications for medication doses.
- **Medicine Search:** Search for medication information using the OpenFDA API.
- **Dose Tracking:** Mark doses as taken and keep track of medication history.
- **History Management:** View and manage previously recorded doses.
- **Local Storage:** Save medication data locally using SQLite.
- **User-Friendly Interface:** Simple and organized navigation.

## 🛠️ Technologies Used

- Flutter
- Dart
- GetX – State Management
- SQLite (sqflite) – Local Database
- Dio – API Requests
- OpenFDA API – Medicine Information
- Flutter Local Notifications – Reminders
- Timezone – Notification Scheduling

## 📁 Project Structure

```text
lib/
├── main.dart
├── core/
│   ├── database/
│   │   └── database_helper.dart
│   └── services/
│       └── notification_service.dart
└── features/
    └── medicines/
        ├── models/
        ├── controllers/
        ├── services/
        └── views/
```

## 🚀 Getting Started

### Prerequisites

- Flutter SDK
- Dart SDK
- Android Studio or VS Code
- Android Emulator or a physical Android device

### Installation

1. Clone the repository:

```bash
git clone https://github.com/adelyousif552-art/DoseMate.git
```

2. Navigate to the project directory:

```bash
cd DoseMate
```

3. Install dependencies:

```bash
flutter pub get
```

4. Run the application:

```bash
flutter run
```

## 💾 Database

DoseMate uses SQLite for local data storage.

The database stores:
- Medication information.
- Medication history.
- Dose tracking records.

## 🌐 API Integration

The application integrates with the OpenFDA API to search for medication-related information.

API information: https://open.fda.gov/

## 🔔 Notifications

DoseMate uses local notifications to remind users about their scheduled medication doses.

Notification scheduling uses timezone configuration to handle the device's local timezone.

## 🎯 Project Objective

The main objective of DoseMate is to help users organize their medication schedules, remember their doses, and maintain a record of their medication activity.

---

**DoseMate – Stay Organized, Stay on Track!**

