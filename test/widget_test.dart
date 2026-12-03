import 'package:bitte_genau_diese_zusammensetzun/main.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('SchichtZeit home shows brand', (tester) async {
    await tester.pumpWidget(const ProviderScope(child: FlutterGoApp()));
    await tester.pump(const Duration(seconds: 2));
    expect(find.textContaining('SchichtZeit'), findsWidgets);
  });
}
