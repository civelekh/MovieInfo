import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tvandmovie/main.dart';

void main() {
  testWidgets('App launches and shows home screen', (WidgetTester tester) async {
    await tester.pumpWidget(const TvAndMovieApp());
    // Give the async DB init a moment
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.text('Collection Studio'), findsOneWidget);
  });
}
