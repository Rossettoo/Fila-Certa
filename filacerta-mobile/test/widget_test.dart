import 'package:filacerta_mobile/main.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:filacerta_mobile/core/services/notification_service.dart';

void main() {
  testWidgets('mostra titulo da home', (tester) async {
    await tester.pumpWidget(
      FilaCertaApp(notificationService: NotificationService()),
    );

    expect(find.text('FilaCerta'), findsOneWidget);
    expect(find.text('Minhas Inscrições'), findsOneWidget);
  });
}
