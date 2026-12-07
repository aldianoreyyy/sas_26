import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:camp/main.dart';

void main() {
  testWidgets('shows the CAMP splash screen', (tester) async {
    SharedPreferences.setMockInitialValues({});
    await tester.pumpWidget(const CampApp());
    expect(find.text('CAMP HUB'), findsOneWidget);

    await tester.pump(const Duration(milliseconds: 2800));
    await tester.pump(const Duration(milliseconds: 500));
  });
}
