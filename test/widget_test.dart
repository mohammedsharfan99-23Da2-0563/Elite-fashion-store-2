import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:fashion_store/main.dart';

void main() {
  testWidgets('Fashion store app renders login route', (tester) async {
    await tester.pumpWidget(const FashionStoreApp());
    await tester.pumpAndSettle();

    expect(find.byType(MaterialApp), findsOneWidget);
    expect(find.text('Login'), findsWidgets);
  });
}
