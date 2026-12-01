// Account controls are informative only; every synthetic HTTP request is denied.
import 'package:flutter_test/flutter_test.dart';
import 'package:zyra/main.dart' show supabase;
import 'package:zyra/services/zyra_account_state.dart';
import 'package:zyra/services/zyra_auth.dart';
import 'package:zyra/services/zyra_profile_service.dart';

import 'support/zyra_profile_pause_fixture.dart';

ProfilePauseFixture registerAccountAdvancedLifetimeFixture() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final fixture = ProfilePauseFixture();
  setUpAll(fixture.initialize);
  tearDownAll(fixture.dispose);
  setUp(fixture.reset);
  tearDown(fixture.afterEach);

  return fixture;
}

void main() {
  final fixture = registerAccountAdvancedLifetimeFixture();

  test(
    'held service methods do not perform cleanup, RPC, logout or account changes',
    () async {
      final generation = ZyraAccountState.generation;
      expect(
        (await ZyraProfileService.resetProfile()).outcome,
        ZyraResetOutcome.refused,
      );
      expect(await ZyraAuth.deleteAccount(), isFalse);
      expect(fixture.requests, isEmpty);
      expect(supabase.auth.currentUser!.id, pauseOwnerA);
      expect(ZyraAccountState.generation, generation);
    },
  );
}
