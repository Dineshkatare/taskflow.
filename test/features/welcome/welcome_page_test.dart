import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:taskflow/features/welcome/presentation/welcome_page.dart';

void main() {
  testWidgets('shows the app name and tagline', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: WelcomePage()));

    expect(find.text('TaskFlow'), findsOneWidget);
    expect(find.text('Plan, track and finish work together.'), findsOneWidget);
  });
}
