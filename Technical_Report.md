# تقرير فني: دمج Firebase وإضافة ميزة تسجيل الأطباء في تطبيق Flutter

## المقدمة

يهدف هذا التقرير إلى توضيح التعديلات التي تم إجراؤها على مشروع Flutter الحالي لدمج خدمات Firebase، وتحديداً Firebase Authentication لإدارة المستخدمين و Cloud Firestore لتخزين البيانات. كما يتضمن التقرير تفاصيل حول إضافة ميزة تسجيل الأطباء بشكل احترافي.

## التعديلات الرئيسية

تم إجراء التعديلات التالية على هيكل المشروع وملفاته:

### 1. تحديث `pubspec.yaml`

تم إضافة التبعيات (dependencies) التالية إلى ملف `pubspec.yaml` لتمكين استخدام Firebase:

-   `firebase_core`: للتهيئة الأساسية لـ Firebase.
-   `firebase_auth`: لإدارة مصادقة المستخدمين (تسجيل الدخول، التسجيل، تسجيل الخروج).
-   `cloud_firestore`: لتخزين واسترجاع البيانات من قاعدة بيانات Firestore.

```yaml
dependencies:
  flutter:
    sdk: flutter
  cupertino_icons: ^1.0.5
  provider: ^6.1.1
  google_fonts: ^6.2.1
  intl: ^0.18.1
  firebase_core: ^2.25.4
  firebase_auth: ^4.17.4
  cloud_firestore: ^4.15.4
```

### 2. تهيئة Firebase (`lib/services/firebase_service.dart`)

تم إنشاء ملف `firebase_service.dart` لتجميع منطق تهيئة Firebase وتوفير وصول سهل إلى مثيلات `FirebaseAuth` و `FirebaseFirestore`.

```dart
import 'package:firebase_core/firebase_core.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class FirebaseService {
  static Future<void> initializeFirebase() async {
    await Firebase.initializeApp();
  }

  static FirebaseAuth get auth => FirebaseAuth.instance;
  static FirebaseFirestore get firestore => FirebaseFirestore.instance;
}
```

### 3. تعديل `main.dart`

تم تعديل ملف `main.dart` لضمان تهيئة Firebase عند بدء تشغيل التطبيق، وذلك باستدعاء `FirebaseService.initializeFirebase()` قبل تشغيل `runApp()`.

```dart
import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:stroke_rehab_emg_app/services/firebase_service.dart';
// ... باقي الـ imports

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await FirebaseService.initializeFirebase();
  runApp(
    // ...
  );
}
```

### 4. خدمة المصادقة (`lib/services/auth_service.dart`)

تم إنشاء `AuthService` للتعامل مع جميع عمليات المصادقة باستخدام Firebase Authentication، بما في ذلك تسجيل الدخول وتسجيل المستخدمين الجدد (الأطباء) وتسجيل الخروج.

```dart
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class AuthService {
  final FirebaseAuth _firebaseAuth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  Future<UserCredential?> signInWithEmailAndPassword(String email, String password) async { /* ... */ }
  Future<UserCredential?> registerDoctor(String name, String email, String password) async { /* ... */ }
  Future<void> signOut() async { /* ... */ }
  Stream<User?> get user => _firebaseAuth.authStateChanges();
}
```

### 5. نماذج البيانات (`lib/models/doctor_model.dart` و `lib/models/patient_model.dart`)

تم تعديل نماذج `Doctor` و `Patient` لتشمل `uid` (معرف المستخدم الفريد من Firebase) وتوفير وظائف `fromFirestore` و `toFirestore` لتسهيل التعامل مع بيانات Firestore.

**`doctor_model.dart`:**

```dart
import 'package:cloud_firestore/cloud_firestore.dart';

class Doctor {
  final String uid;
  final String name;
  final String email;

  Doctor({required this.uid, required this.name, required this.email});

  factory Doctor.fromFirestore(DocumentSnapshot doc) { /* ... */ }
  Map<String, dynamic> toFirestore() { /* ... */ }
}
```

**`patient_model.dart`:**

```dart
import 'package:cloud_firestore/cloud_firestore.dart';

class Patient {
  final String uid;
  final String name;
  final String email;
  final List<String> feedback;

  Patient({required this.uid, required this.name, required this.email, this.feedback = const []});

  factory Patient.fromFirestore(DocumentSnapshot doc) { /* ... */ }
  Map<String, dynamic> toFirestore() { /* ... */ }
}
```

### 6. نموذج عرض المصادقة (`lib/viewmodels/auth_viewmodel.dart`)

تم تحديث `AuthViewModel` لاستخدام `AuthService` للتفاعل مع Firebase Authentication. كما تم إضافة منطق للتحقق من دور المستخدم (طبيب/مريض) بعد تسجيل الدخول، وحفظ بيانات الطبيب في Firestore عند التسجيل.

```dart
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/doctor_model.dart';
import '../models/patient_model.dart';
import '../services/auth_service.dart';
import '../services/firebase_service.dart';

class AuthViewModel extends ChangeNotifier {
  final AuthService _authService = AuthService();
  // ...

  AuthViewModel() {
    _authService.user.listen((user) { /* ... */ });
  }

  Future<void> _checkUserRole(String uid) async { /* ... */ }
  Future<bool> login(String email, String password) async { /* ... */ }
  Future<bool> registerDoctor(String name, String email, String password) async { /* ... */ }
  Future<void> logout() async { /* ... */ }
}
```

### 7. نموذج عرض المرضى (`lib/viewmodels/patient_viewmodel.dart`)

تم تعديل `PatientViewModel` لاستخدام Cloud Firestore لإدارة بيانات المرضى. يتم الآن جلب قائمة المرضى من Firestore وتحديثها تلقائيًا عند حدوث تغييرات.

```dart
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/patient_model.dart';
import '../services/firebase_service.dart';

class PatientViewModel extends ChangeNotifier {
  final FirebaseFirestore _firestore = FirebaseService.firestore;
  // ...

  PatientViewModel() {
    _listenToPatients();
  }

  void _listenToPatients() { /* ... */ }
  Future<void> addPatient(Patient patient) async { /* ... */ }
  Future<void> addFeedback(String feedbackText) async { /* ... */ }
}
```

### 8. شاشة تسجيل الأطباء (`lib/views/auth/doctor_registration_view.dart`)

تم إنشاء شاشة جديدة `DoctorRegistrationView` تسمح للأطباء بإنشاء حسابات جديدة. تتضمن هذه الشاشة حقول الاسم والبريد الإلكتروني وكلمة المرور وتأكيد كلمة المرور، وتتفاعل مع `AuthViewModel` لتسجيل الطبيب في Firebase Authentication وحفظ بياناته في Firestore.

### 9. تعديل شاشة تسجيل الدخول (`lib/views/login_view.dart`)

تم تعديل شاشة `LoginView` لإضافة زر 
