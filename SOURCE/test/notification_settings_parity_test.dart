import 'package:flutter_test/flutter_test.dart';
import 'package:zyra/services/zyra_notification_prefs_service.dart';
import 'package:zyra/services/zyra_internal_preview_client.dart';

void main() {
  test(
    'local preview has safe defaults and mutable isolated preferences',
    () async {
      ZyraInternalPreviewClient.beginPreview();
      addTearDown(ZyraInternalPreviewClient.finishSignOut);

      final initial = await ZyraNotificationPrefsService.fetch();
      expect(initial, isNotNull);
      expect(initial![ZyraNotifyCategory.matchesJourneys], isTrue);
      expect(initial[ZyraNotifyCategory.marketingEmails], isFalse);

      expect(
        await ZyraNotificationPrefsService.set(
          ZyraNotifyCategory.marketingEmails,
          true,
        ),
        isTrue,
      );
      final changed = await ZyraNotificationPrefsService.fetch();
      expect(changed![ZyraNotifyCategory.marketingEmails], isTrue);
    },
  );
}
