import 'dart:ui' show Size;

import 'package:fidkoos1/main.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('login and register forms appear together', (tester) async {
    tester.view.physicalSize = const Size(1200, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const AuthApp());

    final loginTitle = find.text('Sign in to your account');
    final registerTitle = find.text('Create your account');

    expect(loginTitle, findsOneWidget);
    expect(registerTitle, findsOneWidget);
    expect(find.text('Full Name'), findsOneWidget);
    expect(find.byType(TextFormField), findsNWidgets(5));

    final loginPosition = tester.getTopLeft(loginTitle);
    final registerPosition = tester.getTopLeft(registerTitle);
    expect(registerPosition.dx, greaterThan(loginPosition.dx));
  });
}
