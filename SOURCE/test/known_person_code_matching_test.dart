import 'dart:io';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('staged RPC keeps known-person matching behind every hard gate', () {
    final sql = File(
      'supabase/migrations/'
      '20260918145126_oa295_known_person_code_matching.sql',
    ).readAsStringSync();

    expect(sql, contains('STAGED ONLY'));
    expect(sql, contains("c.role_context = 'seeker'"));
    expect(sql, contains('private.zyra_identity_verification_allows_user'));
    expect(sql, contains('public.zyra_can_view_profile(v_owner)'));
    expect(sql, contains('public.zyra_can_match(v_me, v_owner)'));
    expect(sql, contains('on conflict (liker_id, liked_id) do nothing'));
    expect(
      sql,
      contains(
        'does not create a Match without an existing reciprocal Consider',
      ),
    );
    expect(
      sql,
      contains(
        'revoke execute on function public.zyra_preview_match_code(text)',
      ),
    );
    expect(
      sql,
      contains(
        'revoke execute on function public.zyra_consider_match_code(text)',
      ),
    );
  });

}
