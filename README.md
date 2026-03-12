# Stroke Rehab EMG App with Firebase Integration

This is a Flutter application for stroke rehabilitation using EMG signals, now integrated with Firebase for authentication and data storage.

## Features

- User Authentication (Doctors and Patients) using Firebase Authentication.
- Doctor Registration with email and password.
- Patient data management using Firebase Firestore.
- Role-based access (Doctor/Patient).

## Setup and Installation

To run this project, you need to have Flutter and Firebase CLI installed.

### 1. Clone the repository (or use the provided project folder)

```bash
git clone <repository_url>
cd stroke_rehab_emg_app
```

### 2. Firebase Project Setup

1.  **Create a Firebase Project**: Go to the [Firebase Console](https://console.firebase.google.com/) and create a new project.
2.  **Add Flutter App to Firebase**: Follow the instructions to add a Flutter app to your Firebase project. This will involve installing `flutterfire_cli` and running `flutterfire configure`.
    ```bash
    dart pub global activate flutterfire_cli
    flutterfire configure
    ```
3.  **Enable Authentication**: In the Firebase Console, navigate to **Authentication** -> **Sign-in method** and enable **Email/Password** provider.
4.  **Setup Firestore Database**: In the Firebase Console, navigate to **Firestore Database**.
    -   Create a new database.
    -   Set up security rules (for development, you can start with permissive rules, but secure them for production):
        ```firestore
        rules_version = '2';
        service cloud.firestore {
          match /databases/{database}/documents {
            match /{document=**} {
              allow read, write: if request.auth != null;
            }
          }
        }
        ```
    -   Ensure you have `doctors` and `patients` collections. The `AuthService` and `AuthViewModel` will handle adding doctors upon registration.

### 3. Install Dependencies

```bash
flutter pub get
```

### 4. Run the Application

```bash
flutter run
```

## Project Structure (Key Files)

- `lib/main.dart`: Main entry point, Firebase initialization.
- `lib/services/firebase_service.dart`: Handles Firebase initialization and provides access to Auth and Firestore instances.
- `lib/services/auth_service.dart`: Manages user authentication (login, register, logout) with Firebase Auth.
- `lib/models/doctor_model.dart`: Doctor data model, adapted for Firestore.
- `lib/models/patient_model.dart`: Patient data model, adapted for Firestore.
- `lib/viewmodels/auth_viewmodel.dart`: Manages authentication state and interacts with `AuthService`.
- `lib/viewmodels/patient_viewmodel.dart`: Manages patient data and interacts with Firestore.
- `lib/views/login_view.dart`: Login screen, now includes a link to doctor registration.
- `lib/views/auth/doctor_registration_view.dart`: New screen for doctor registration.

## Important Notes

- This project assumes you have a basic understanding of Flutter and Firebase.
- Security rules for Firestore should be reviewed and strengthened for production environments.
- Patient data handling in `patient_viewmodel.dart` is now integrated with Firestore. You might need to adjust existing patient data logic to fully utilize Firestore capabilities.
