import 'package:campuslife/app.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('CampusLife app smoke test renders onboarding',
      (WidgetTester tester) async {
    await tester.pumpWidget(
      const ProviderScope(
        child: CampusLifeApp(),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('خوش‌آمدگویی به کمپس‌لایف'), findsOneWidget);
  });
}
