import 'package:coffeeshopp_/main.dart';
import 'package:coffeeshopp_/managers/session_manager.dart';
import 'package:coffeeshopp_/models/app_user.dart';
import 'package:coffeeshopp_/services/firebase_service.dart';
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:firebase_auth_mocks/firebase_auth_mocks.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

late FakeFirebaseFirestore db;

// Uses a fake Firebase in memory, so the tests never go online
void useFakeFirebase() {
  db = FakeFirebaseFirestore();
  FirebaseService.instance.db = db;
  FirebaseService.instance.auth = MockFirebaseAuth(
    mockUser: MockUser(uid: 'u1', email: 'test@example.com'),
  );
  SessionManager.instance.user = null;
  TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
      .setMockMethodCallHandler(
        const MethodChannel('PonnamKarthik/fluttertoast'),
        (call) async => true,
      );
}

Future<void> logInAs(String role) async {
  final user = AppUser(
    id: 'u1',
    name: 'Test User',
    email: 'test@example.com',
    role: role,
    phone: '03001234567',
    address: 'Street 1, Multan',
  );
  await db.collection('users').doc('u1').set(user.toMap());
  await SessionManager.instance.start(user);
}

Future<void> openApp(WidgetTester tester) async {
  tester.view.physicalSize = const Size(1080, 2280);
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(const CoffeeShopApp());
  await tester.pumpAndSettle();
}

Future<void> tap(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder.last);
  await tester.pumpAndSettle();
  await tester.tap(finder.last);
  await tester.pumpAndSettle();
}

Future<void> tapText(WidgetTester tester, String text) {
  return tap(tester, find.text(text));
}

// Writes in the text box that has this label
Future<void> write(WidgetTester tester, String label, String text) async {
  final box = find.descendant(
    of: find
        .ancestor(of: find.text(label), matching: find.byType(Column))
        .first,
    matching: find.byType(TextField),
  );
  await tester.enterText(box, text);
  await tester.pumpAndSettle();
}

Future<void> finishToasts(WidgetTester tester) {
  return tester.pump(const Duration(seconds: 5));
}
