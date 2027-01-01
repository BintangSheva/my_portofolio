import 'package:finmate_client/main.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  testWidgets('Shows login screen when no token is stored', (tester) async {
    SharedPreferences.setMockInitialValues({});
    await tester.pumpWidget(const FinMateApp());
    await tester.pumpAndSettle();

    expect(find.text('Masuk ke FinMate'), findsOneWidget);
    expect(find.text('Masuk'), findsOneWidget);
  });
}
