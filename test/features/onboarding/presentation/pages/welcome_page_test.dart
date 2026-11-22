import 'package:flutter_test/flutter_test.dart';
import 'package:lingo_leap/features/onboarding/presentation/pages/welcome_page.dart';

import '../../../../helpers/pump_app.dart';

void main() {
  testWidgets('renders wordmark and both buttons', (tester) async {
    await tester.pumpApp(const WelcomePage());
    expect(find.text('Lingo Leap'), findsOneWidget);
    expect(find.text('GET STARTED'), findsOneWidget);
    expect(find.text('I ALREADY HAVE AN ACCOUNT'), findsOneWidget);
  });

  testWidgets('account button shows the coming soon snackbar', (tester) async {
    await tester.pumpApp(const WelcomePage());
    await tester.tap(find.text('I ALREADY HAVE AN ACCOUNT'));
    await tester.pump();
    expect(
      find.text('Accounts are coming soon. Start as a guest for now.'),
      findsOneWidget,
    );
  });
}
