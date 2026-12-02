import 'package:flutter_test/flutter_test.dart';
import 'package:zyra/models/zyra_supportive_dashboard.dart';

void main() {
  test(
    'activity defaults false independently of notification unread state',
    () {
      const plain = SupportiveCard(
        id: 'plain',
        section: SupportiveSection.changed,
        title: 'An existing update',
      );
      const unread = SupportiveCard(
        id: 'unread',
        section: SupportiveSection.changed,
        title: 'An unread notification',
        isUnread: true,
      );
      const activity = SupportiveCard(
        id: 'activity',
        section: SupportiveSection.changed,
        title: 'New local activity',
        hasNewActivity: true,
      );
      expect(plain.hasNewActivity, isFalse);
      expect(plain.isUnread, isNull);
      expect(unread.hasNewActivity, isFalse);
      expect(unread.isUnread, isTrue);
      expect(activity.hasNewActivity, isTrue);
      expect(activity.isUnread, isNull);
    },
  );
}
