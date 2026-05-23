import 'package:flutter_test/flutter_test.dart';

import 'package:yogadrishti_app/main.dart';
import 'package:yogadrishti_app/src/yogadrishti_store.dart';

void main() {
  testWidgets('dashboard renders application title', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      YogadrishtiApp(store: YogadrishtiStore(), cameras: const []),
    );

    expect(find.text('YOGADRISHTI'), findsOneWidget);
    expect(
      find.textContaining('AI-assisted yoga competition judging'),
      findsOneWidget,
    );
  });
}
