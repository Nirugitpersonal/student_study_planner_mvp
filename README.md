# Student Study Planner MVP

A Flutter + Firebase starter project for a **Student Study Planner** app.

## Included in this zip

- Flutter app structure
- Firebase-ready architecture
- Firestore data models
- Firebase Auth integration
- Firestore repositories for assignments, exams, and study sessions
- Dashboard
- Assignments CRUD
- Exams CRUD
- Auto study planner generation
- Pomodoro timer
- Settings
- Firebase Cloud Functions starter
- Firestore security rules and indexes

## Important note

This project is intentionally created as a **solid MVP starter**.
It gives you a working codebase structure that you can open in VS Code and extend quickly.

Because Firebase app IDs, Stripe keys, and platform files are unique to your account, you still need to run the Firebase setup steps locally.

## Local setup

### 1) Create the Flutter project shell if needed
If you want to regenerate native folders:

```bash
flutter create .
```

### 2) Install packages
```bash
flutter pub get
```

### 3) Configure Firebase
Follow the official FlutterFire setup flow:

```bash
firebase login
dart pub global activate flutterfire_cli
flutterfire configure
```

### 4) Enable Firebase products
In Firebase console, enable:
- Authentication
- Cloud Firestore
- Cloud Messaging

### 5) Deploy rules and indexes
```bash
firebase deploy --only firestore
```

### 6) Optional: Deploy Cloud Functions
```bash
cd functions
npm install
npm run build
firebase deploy --only functions
```

### 7) Run the app
```bash
flutter run
```

## Stripe note

This project includes the app architecture for premium/payments, but the actual Stripe payment sheet and webhook flow is left as a next step because it requires your own Stripe account, publishable key, secret key, products, prices, and webhook secrets.
