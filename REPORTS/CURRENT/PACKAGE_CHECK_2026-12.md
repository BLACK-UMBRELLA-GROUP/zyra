# ZYRA monthly package check — December 2026

- Checked 1 December 2026. Flutter: **3.44.2**, matching `.flutter-version`, `sdk_pins.json` and the protected driver check (all three agree).
- Outdated direct hosted packages: **17 distinct names** (17 main, 0 development). Outdated hosted transitive packages: **70**.
- Observed discontinued packages: none. Observed retracted versions in use: none. Missing flags are **not reported**, as detailed below; absence is not an observed “No”.
- Security advisories affecting locked versions: **0**. Unclassifiable or missing advisory records: none. Flagged direct packages requiring a Fable QUESTION: none.
- Retrieved **167 hosted package records and 167 advisory responses**, using **334 sequential HTTPS GET attempts**; **0 failures**, 0 transport failures, 0 HTTP failures, 0 retries. Retrieval window: 2026-12-01T08:49:02.153431+00:00 to 2026-12-01T08:53:46.995656+00:00 (UTC).

**Not reported / incomplete fields (Q251):**
- `isDiscontinued`: absent for **all 167 hosted packages named in the table below**. Each corresponding package record in `PUB_OBSERVATIONS.json` records the absent field.
- `locked version retracted`: absent for **all 167 hosted packages named in the table below**. Each corresponding package record in `PUB_OBSERVATIONS.json` records the absent field.
- `replacedBy`: absent for **all 167 hosted packages named in the table below**. Each corresponding package record in `PUB_OBSERVATIONS.json` records the absent field.

All `latest.version` fields and unique locked version records were present; all advisory responses contained an explicit `advisories` list. The optional `isDiscontinued`, locked-version `retracted` and `replacedBy` fields were absent, so discontinuation, retraction and replacement remain not reported for every hosted package. No replacement is inferred. An explicit `true` is an observed positive, an explicit `false` is an observed negative, and absence/null/invalid data is not reported. An explicit empty advisory list is an observed negative for returned advisories; nonempty lists are matched to the exact package and locked version.

The lockfile contains **171 packages: 167 hosted + 4 SDK**. Hosted = **24 direct (21 main + 3 development) + 143 transitive**. SDK = **2 direct + 2 transitive** (`flutter`, `flutter_test`, `flutter_web_plugins`, `sky_engine`); those four are excluded from Pub requests. Across all sources there are **26 direct + 145 transitive**, which explains Q251’s totals. Counts come from the lockfile rather than assuming all 171 are hosted.

**Since November:** the prior report used default `flutter pub outdated --json` filtering: 92 rows comprising 17 direct, 70 installed transitive and 5 candidate-only entries. December lists all 167 installed hosted packages and no candidate-only entries; the row totals are not like for like. Among the 87 installed package rows shared with November, 10 in-use/newest pairs changed. The 17 outdated direct names are the same named subset as November’s 17. November’s “No” flags cannot establish December negatives because this check preserves absent registry fields as not reported.

Newest-version changes in the shared installed rows: `cli_util` 0.6.0 → 0.6.2; `google_sign_in_android` 7.2.19 → 7.2.20; `image_picker_ios` 0.8.13+15 → 0.8.13+16; `jni` 1.1.2 → 1.2.1; `jni_flutter` 1.0.4+1 → 1.1.0; `local_auth_android` 2.3.0 → 2.3.1; `octo_image` 2.1.5 → 2.3.0; `url_launcher_android` 6.3.33 → 6.3.35; `video_player_android` 2.12.4 → 2.13.0; `video_player_avfoundation` 2.12.4 → 2.12.5. All 87 shared in-use versions are unchanged.

**Outdated direct names:** `cached_network_image`, `crop_your_image`, `crypto`, `cupertino_icons`, `flutter_cache_manager`, `flutter_secure_storage`, `google_fonts`, `image`, `image_picker`, `mobile_scanner`, `package_info_plus`, `share_plus`, `shared_preferences`, `sign_in_with_apple`, `supabase_flutter`, `url_launcher`, `video_player`.

“Newest” is exactly Pub’s `latest.version`, whether or not compatible with current project constraints; this is a version comparison, not a compatible-resolution or upgrade recommendation. Pub version ordering includes numeric build suffixes. No dependency resolution, install or upgrade ran.

| Package | In use | Newest | Discontinued or retracted | Direct or transitive |
|---|---|---|---|---|
| [`ansicolor`](https://pub.dev/api/packages/ansicolor) | 2.0.3 | 2.0.3 | not reported | Transitive |
| [`app_links`](https://pub.dev/api/packages/app_links) | 7.2.1 | 7.2.2 | not reported | Transitive |
| [`app_links_linux`](https://pub.dev/api/packages/app_links_linux) | 1.0.3 | 1.0.5 | not reported | Transitive |
| [`app_links_platform_interface`](https://pub.dev/api/packages/app_links_platform_interface) | 2.0.4 | 2.0.4 | not reported | Transitive |
| [`app_links_web`](https://pub.dev/api/packages/app_links_web) | 1.0.4 | 1.0.5 | not reported | Transitive |
| [`archive`](https://pub.dev/api/packages/archive) | 4.0.9 | 4.7.1 | not reported | Transitive |
| [`args`](https://pub.dev/api/packages/args) | 2.7.0 | 2.7.0 | not reported | Transitive |
| [`async`](https://pub.dev/api/packages/async) | 2.13.1 | 2.13.1 | not reported | Transitive |
| [`boolean_selector`](https://pub.dev/api/packages/boolean_selector) | 2.1.2 | 2.1.2 | not reported | Transitive |
| [`cached_network_image`](https://pub.dev/api/packages/cached_network_image) | 3.4.1 | 4.0.7 | not reported | Direct (main) |
| [`cached_network_image_platform_interface`](https://pub.dev/api/packages/cached_network_image_platform_interface) | 4.1.1 | 5.0.4 | not reported | Transitive |
| [`cached_network_image_web`](https://pub.dev/api/packages/cached_network_image_web) | 1.3.1 | 2.0.5 | not reported | Transitive |
| [`characters`](https://pub.dev/api/packages/characters) | 1.4.1 | 1.4.1 | not reported | Transitive |
| [`checked_yaml`](https://pub.dev/api/packages/checked_yaml) | 2.0.4 | 2.0.4 | not reported | Transitive |
| [`cli_util`](https://pub.dev/api/packages/cli_util) | 0.4.2 | 0.6.2 | not reported | Transitive |
| [`clock`](https://pub.dev/api/packages/clock) | 1.1.2 | 1.1.3 | not reported | Transitive |
| [`code_assets`](https://pub.dev/api/packages/code_assets) | 1.2.1 | 2.2.0 | not reported | Transitive |
| [`collection`](https://pub.dev/api/packages/collection) | 1.19.1 | 1.19.1 | not reported | Transitive |
| [`convert`](https://pub.dev/api/packages/convert) | 3.1.2 | 3.1.2 | not reported | Transitive |
| [`crop_your_image`](https://pub.dev/api/packages/crop_your_image) | 2.0.0 | 2.0.1 | not reported | Direct (main) |
| [`cross_file`](https://pub.dev/api/packages/cross_file) | 0.3.5+4 | 0.4.0 | not reported | Transitive |
| [`crypto`](https://pub.dev/api/packages/crypto) | 3.0.7 | 3.0.8 | not reported | Direct (main) |
| [`csslib`](https://pub.dev/api/packages/csslib) | 1.0.2 | 1.0.2 | not reported | Transitive |
| [`cupertino_icons`](https://pub.dev/api/packages/cupertino_icons) | 1.0.9 | 2.0.0 | not reported | Direct (main) |
| [`dart_jsonwebtoken`](https://pub.dev/api/packages/dart_jsonwebtoken) | 3.4.1 | 3.4.1 | not reported | Transitive |
| [`fake_async`](https://pub.dev/api/packages/fake_async) | 1.3.3 | 1.3.3 | not reported | Transitive |
| [`ffi`](https://pub.dev/api/packages/ffi) | 2.2.0 | 2.2.0 | not reported | Transitive |
| [`ffi_leak_tracker`](https://pub.dev/api/packages/ffi_leak_tracker) | 0.1.2 | 0.1.2 | not reported | Transitive |
| [`file`](https://pub.dev/api/packages/file) | 7.0.1 | 7.0.1 | not reported | Transitive |
| [`file_selector_linux`](https://pub.dev/api/packages/file_selector_linux) | 0.9.4 | 0.9.4+1 | not reported | Transitive |
| [`file_selector_macos`](https://pub.dev/api/packages/file_selector_macos) | 0.9.5 | 0.9.5+2 | not reported | Transitive |
| [`file_selector_platform_interface`](https://pub.dev/api/packages/file_selector_platform_interface) | 2.7.0 | 2.7.0 | not reported | Transitive |
| [`file_selector_windows`](https://pub.dev/api/packages/file_selector_windows) | 0.9.3+5 | 0.9.3+6 | not reported | Transitive |
| [`fixnum`](https://pub.dev/api/packages/fixnum) | 1.1.1 | 1.1.1 | not reported | Transitive |
| [`flutter_cache_manager`](https://pub.dev/api/packages/flutter_cache_manager) | 3.4.2 | 3.5.0 | not reported | Direct (main) |
| [`flutter_launcher_icons`](https://pub.dev/api/packages/flutter_launcher_icons) | 0.14.4 | 0.14.4 | not reported | Direct (development) |
| [`flutter_lints`](https://pub.dev/api/packages/flutter_lints) | 6.0.0 | 6.0.0 | not reported | Direct (development) |
| [`flutter_native_splash`](https://pub.dev/api/packages/flutter_native_splash) | 2.4.8 | 2.4.8 | not reported | Direct (development) |
| [`flutter_plugin_android_lifecycle`](https://pub.dev/api/packages/flutter_plugin_android_lifecycle) | 2.0.35 | 2.0.35 | not reported | Transitive |
| [`flutter_secure_storage`](https://pub.dev/api/packages/flutter_secure_storage) | 11.1.1 | 11.2.0 | not reported | Direct (main) |
| [`flutter_secure_storage_darwin`](https://pub.dev/api/packages/flutter_secure_storage_darwin) | 0.4.2 | 0.4.3 | not reported | Transitive |
| [`flutter_secure_storage_linux`](https://pub.dev/api/packages/flutter_secure_storage_linux) | 3.0.3 | 3.0.3 | not reported | Transitive |
| [`flutter_secure_storage_platform_interface`](https://pub.dev/api/packages/flutter_secure_storage_platform_interface) | 2.1.0 | 2.1.1 | not reported | Transitive |
| [`flutter_secure_storage_web`](https://pub.dev/api/packages/flutter_secure_storage_web) | 2.1.1 | 2.1.1 | not reported | Transitive |
| [`flutter_secure_storage_windows`](https://pub.dev/api/packages/flutter_secure_storage_windows) | 4.2.2 | 4.2.2 | not reported | Transitive |
| [`functions_client`](https://pub.dev/api/packages/functions_client) | 2.6.4 | 2.7.1 | not reported | Transitive |
| [`google_fonts`](https://pub.dev/api/packages/google_fonts) | 6.3.3 | 9.0.0 | not reported | Direct (main) |
| [`google_identity_services_web`](https://pub.dev/api/packages/google_identity_services_web) | 0.3.3+1 | 0.3.3+1 | not reported | Transitive |
| [`google_sign_in`](https://pub.dev/api/packages/google_sign_in) | 7.2.0 | 7.2.0 | not reported | Direct (main) |
| [`google_sign_in_android`](https://pub.dev/api/packages/google_sign_in_android) | 7.2.16 | 7.2.20 | not reported | Transitive |
| [`google_sign_in_ios`](https://pub.dev/api/packages/google_sign_in_ios) | 6.3.0 | 6.4.0 | not reported | Transitive |
| [`google_sign_in_platform_interface`](https://pub.dev/api/packages/google_sign_in_platform_interface) | 3.1.0 | 3.1.0 | not reported | Transitive |
| [`google_sign_in_web`](https://pub.dev/api/packages/google_sign_in_web) | 1.1.3 | 1.1.3 | not reported | Transitive |
| [`gotrue`](https://pub.dev/api/packages/gotrue) | 2.26.0 | 2.27.3 | not reported | Transitive |
| [`gtk`](https://pub.dev/api/packages/gtk) | 2.2.0 | 2.2.0 | not reported | Transitive |
| [`hooks`](https://pub.dev/api/packages/hooks) | 2.0.2 | 2.2.0 | not reported | Transitive |
| [`html`](https://pub.dev/api/packages/html) | 0.15.6 | 0.15.7 | not reported | Transitive |
| [`http`](https://pub.dev/api/packages/http) | 1.6.0 | 1.6.0 | not reported | Direct (main) |
| [`http_parser`](https://pub.dev/api/packages/http_parser) | 4.1.2 | 4.1.2 | not reported | Transitive |
| [`image`](https://pub.dev/api/packages/image) | 4.9.1 | 4.13.1 | not reported | Direct (main) |
| [`image_picker`](https://pub.dev/api/packages/image_picker) | 1.2.3 | 1.2.4 | not reported | Direct (main) |
| [`image_picker_android`](https://pub.dev/api/packages/image_picker_android) | 0.8.13+19 | 0.8.13+25 | not reported | Transitive |
| [`image_picker_for_web`](https://pub.dev/api/packages/image_picker_for_web) | 3.1.1 | 3.1.1 | not reported | Transitive |
| [`image_picker_ios`](https://pub.dev/api/packages/image_picker_ios) | 0.8.13+6 | 0.8.13+16 | not reported | Transitive |
| [`image_picker_linux`](https://pub.dev/api/packages/image_picker_linux) | 0.2.2 | 0.2.2 | not reported | Transitive |
| [`image_picker_macos`](https://pub.dev/api/packages/image_picker_macos) | 0.2.2+1 | 0.2.2+1 | not reported | Transitive |
| [`image_picker_platform_interface`](https://pub.dev/api/packages/image_picker_platform_interface) | 2.11.1 | 2.11.2 | not reported | Transitive |
| [`image_picker_windows`](https://pub.dev/api/packages/image_picker_windows) | 0.2.2 | 0.2.2 | not reported | Transitive |
| [`intl`](https://pub.dev/api/packages/intl) | 0.20.3 | 0.20.3 | not reported | Transitive |
| [`jni`](https://pub.dev/api/packages/jni) | 1.0.0 | 1.2.1 | not reported | Transitive |
| [`jni_flutter`](https://pub.dev/api/packages/jni_flutter) | 1.0.1 | 1.1.0 | not reported | Transitive |
| [`json_annotation`](https://pub.dev/api/packages/json_annotation) | 4.12.0 | 4.12.0 | not reported | Transitive |
| [`jwt_decode`](https://pub.dev/api/packages/jwt_decode) | 0.3.1 | 0.3.1 | not reported | Transitive |
| [`leak_tracker`](https://pub.dev/api/packages/leak_tracker) | 11.0.2 | 11.0.2 | not reported | Transitive |
| [`leak_tracker_flutter_testing`](https://pub.dev/api/packages/leak_tracker_flutter_testing) | 3.0.10 | 3.0.10 | not reported | Transitive |
| [`leak_tracker_testing`](https://pub.dev/api/packages/leak_tracker_testing) | 3.0.2 | 3.0.2 | not reported | Transitive |
| [`lints`](https://pub.dev/api/packages/lints) | 6.1.0 | 6.1.0 | not reported | Transitive |
| [`local_auth`](https://pub.dev/api/packages/local_auth) | 3.0.2 | 3.0.2 | not reported | Direct (main) |
| [`local_auth_android`](https://pub.dev/api/packages/local_auth_android) | 2.0.9 | 2.3.1 | not reported | Transitive |
| [`local_auth_darwin`](https://pub.dev/api/packages/local_auth_darwin) | 2.0.3 | 2.0.5 | not reported | Transitive |
| [`local_auth_platform_interface`](https://pub.dev/api/packages/local_auth_platform_interface) | 1.1.0 | 1.1.0 | not reported | Transitive |
| [`local_auth_windows`](https://pub.dev/api/packages/local_auth_windows) | 2.0.1 | 2.0.2 | not reported | Transitive |
| [`logging`](https://pub.dev/api/packages/logging) | 1.3.0 | 1.3.0 | not reported | Transitive |
| [`matcher`](https://pub.dev/api/packages/matcher) | 0.12.19 | 0.12.20 | not reported | Transitive |
| [`material_color_utilities`](https://pub.dev/api/packages/material_color_utilities) | 0.13.0 | 0.13.1 | not reported | Transitive |
| [`meta`](https://pub.dev/api/packages/meta) | 1.18.0 | 1.19.0 | not reported | Transitive |
| [`mime`](https://pub.dev/api/packages/mime) | 2.0.0 | 2.1.0 | not reported | Transitive |
| [`mobile_scanner`](https://pub.dev/api/packages/mobile_scanner) | 7.4.2 | 7.5.0 | not reported | Direct (main) |
| [`objective_c`](https://pub.dev/api/packages/objective_c) | 9.4.1 | 9.6.4 | not reported | Transitive |
| [`octo_image`](https://pub.dev/api/packages/octo_image) | 2.1.0 | 2.3.0 | not reported | Transitive |
| [`package_config`](https://pub.dev/api/packages/package_config) | 2.2.0 | 3.0.0 | not reported | Transitive |
| [`package_info_plus`](https://pub.dev/api/packages/package_info_plus) | 10.2.1 | 10.2.2 | not reported | Direct (main) |
| [`package_info_plus_platform_interface`](https://pub.dev/api/packages/package_info_plus_platform_interface) | 4.1.0 | 4.1.0 | not reported | Transitive |
| [`passkeys_platform_interface`](https://pub.dev/api/packages/passkeys_platform_interface) | 2.9.0 | 2.11.0 | not reported | Transitive |
| [`path`](https://pub.dev/api/packages/path) | 1.9.1 | 1.9.1 | not reported | Transitive |
| [`path_provider`](https://pub.dev/api/packages/path_provider) | 2.1.6 | 2.1.6 | not reported | Transitive |
| [`path_provider_android`](https://pub.dev/api/packages/path_provider_android) | 2.3.1 | 2.3.1 | not reported | Transitive |
| [`path_provider_foundation`](https://pub.dev/api/packages/path_provider_foundation) | 2.6.0 | 2.6.0 | not reported | Transitive |
| [`path_provider_linux`](https://pub.dev/api/packages/path_provider_linux) | 2.2.2 | 2.2.2 | not reported | Transitive |
| [`path_provider_platform_interface`](https://pub.dev/api/packages/path_provider_platform_interface) | 2.1.3 | 2.1.3 | not reported | Transitive |
| [`path_provider_windows`](https://pub.dev/api/packages/path_provider_windows) | 2.3.0 | 2.3.0 | not reported | Transitive |
| [`petitparser`](https://pub.dev/api/packages/petitparser) | 7.0.2 | 7.1.0 | not reported | Transitive |
| [`platform`](https://pub.dev/api/packages/platform) | 3.1.6 | 3.2.0 | not reported | Transitive |
| [`plugin_platform_interface`](https://pub.dev/api/packages/plugin_platform_interface) | 2.1.8 | 2.1.8 | not reported | Transitive |
| [`pointycastle`](https://pub.dev/api/packages/pointycastle) | 4.0.0 | 4.0.0 | not reported | Transitive |
| [`posix`](https://pub.dev/api/packages/posix) | 6.5.0 | 6.5.4 | not reported | Transitive |
| [`postgrest`](https://pub.dev/api/packages/postgrest) | 2.8.0 | 2.9.1 | not reported | Transitive |
| [`pub_semver`](https://pub.dev/api/packages/pub_semver) | 2.2.0 | 2.2.1 | not reported | Transitive |
| [`qr`](https://pub.dev/api/packages/qr) | 3.0.2 | 4.0.1 | not reported | Transitive |
| [`qr_flutter`](https://pub.dev/api/packages/qr_flutter) | 4.1.0 | 4.1.0 | not reported | Direct (main) |
| [`realtime_client`](https://pub.dev/api/packages/realtime_client) | 2.11.0 | 2.13.2 | not reported | Transitive |
| [`record_use`](https://pub.dev/api/packages/record_use) | 0.6.0 | 1.1.1 | not reported | Transitive |
| [`retry`](https://pub.dev/api/packages/retry) | 3.1.2 | 3.1.2 | not reported | Transitive |
| [`rxdart`](https://pub.dev/api/packages/rxdart) | 0.28.0 | 0.28.0 | not reported | Transitive |
| [`share_plus`](https://pub.dev/api/packages/share_plus) | 13.3.0 | 13.3.1 | not reported | Direct (main) |
| [`share_plus_platform_interface`](https://pub.dev/api/packages/share_plus_platform_interface) | 7.2.0 | 7.2.0 | not reported | Transitive |
| [`shared_preferences`](https://pub.dev/api/packages/shared_preferences) | 2.5.5 | 2.5.6 | not reported | Direct (main) |
| [`shared_preferences_android`](https://pub.dev/api/packages/shared_preferences_android) | 2.4.27 | 2.5.5 | not reported | Transitive |
| [`shared_preferences_foundation`](https://pub.dev/api/packages/shared_preferences_foundation) | 2.5.6 | 2.6.2 | not reported | Transitive |
| [`shared_preferences_linux`](https://pub.dev/api/packages/shared_preferences_linux) | 2.4.1 | 2.4.1 | not reported | Transitive |
| [`shared_preferences_platform_interface`](https://pub.dev/api/packages/shared_preferences_platform_interface) | 2.4.2 | 2.4.2 | not reported | Transitive |
| [`shared_preferences_web`](https://pub.dev/api/packages/shared_preferences_web) | 2.4.3 | 2.4.3 | not reported | Transitive |
| [`shared_preferences_windows`](https://pub.dev/api/packages/shared_preferences_windows) | 2.4.1 | 2.4.1 | not reported | Transitive |
| [`sign_in_with_apple`](https://pub.dev/api/packages/sign_in_with_apple) | 8.1.0 | 8.2.0 | not reported | Direct (main) |
| [`sign_in_with_apple_platform_interface`](https://pub.dev/api/packages/sign_in_with_apple_platform_interface) | 2.0.0 | 2.0.0 | not reported | Transitive |
| [`sign_in_with_apple_web`](https://pub.dev/api/packages/sign_in_with_apple_web) | 3.0.0 | 3.0.0 | not reported | Transitive |
| [`source_span`](https://pub.dev/api/packages/source_span) | 1.10.2 | 1.10.2 | not reported | Transitive |
| [`sqflite`](https://pub.dev/api/packages/sqflite) | 2.4.3 | 2.4.6 | not reported | Transitive |
| [`sqflite_android`](https://pub.dev/api/packages/sqflite_android) | 2.4.3 | 2.4.6 | not reported | Transitive |
| [`sqflite_common`](https://pub.dev/api/packages/sqflite_common) | 2.5.11 | 2.5.17 | not reported | Transitive |
| [`sqflite_darwin`](https://pub.dev/api/packages/sqflite_darwin) | 2.4.3+1 | 2.4.6 | not reported | Transitive |
| [`sqflite_platform_interface`](https://pub.dev/api/packages/sqflite_platform_interface) | 2.4.1 | 2.4.4 | not reported | Transitive |
| [`stack_trace`](https://pub.dev/api/packages/stack_trace) | 1.12.1 | 1.12.2 | not reported | Transitive |
| [`storage_client`](https://pub.dev/api/packages/storage_client) | 2.6.0 | 2.8.1 | not reported | Transitive |
| [`stream_channel`](https://pub.dev/api/packages/stream_channel) | 2.1.4 | 2.1.4 | not reported | Transitive |
| [`string_scanner`](https://pub.dev/api/packages/string_scanner) | 1.4.1 | 1.4.1 | not reported | Transitive |
| [`supabase`](https://pub.dev/api/packages/supabase) | 2.14.0 | 2.16.5 | not reported | Transitive |
| [`supabase_flutter`](https://pub.dev/api/packages/supabase_flutter) | 2.16.0 | 2.18.3 | not reported | Direct (main) |
| [`synchronized`](https://pub.dev/api/packages/synchronized) | 3.4.1+1 | 3.6.1+1 | not reported | Transitive |
| [`term_glyph`](https://pub.dev/api/packages/term_glyph) | 1.2.2 | 1.2.2 | not reported | Transitive |
| [`test_api`](https://pub.dev/api/packages/test_api) | 0.7.11 | 0.7.15 | not reported | Transitive |
| [`typed_data`](https://pub.dev/api/packages/typed_data) | 1.4.0 | 1.4.0 | not reported | Transitive |
| [`universal_io`](https://pub.dev/api/packages/universal_io) | 2.3.1 | 2.3.1 | not reported | Transitive |
| [`url_launcher`](https://pub.dev/api/packages/url_launcher) | 6.3.2 | 6.3.3 | not reported | Direct (main) |
| [`url_launcher_android`](https://pub.dev/api/packages/url_launcher_android) | 6.3.32 | 6.3.35 | not reported | Transitive |
| [`url_launcher_ios`](https://pub.dev/api/packages/url_launcher_ios) | 6.4.1 | 6.4.2 | not reported | Transitive |
| [`url_launcher_linux`](https://pub.dev/api/packages/url_launcher_linux) | 3.2.2 | 3.2.3 | not reported | Transitive |
| [`url_launcher_macos`](https://pub.dev/api/packages/url_launcher_macos) | 3.2.5 | 3.2.6 | not reported | Transitive |
| [`url_launcher_platform_interface`](https://pub.dev/api/packages/url_launcher_platform_interface) | 2.3.2 | 2.3.2 | not reported | Transitive |
| [`url_launcher_web`](https://pub.dev/api/packages/url_launcher_web) | 2.4.3 | 2.4.3 | not reported | Transitive |
| [`url_launcher_windows`](https://pub.dev/api/packages/url_launcher_windows) | 3.1.5 | 3.1.6 | not reported | Transitive |
| [`uuid`](https://pub.dev/api/packages/uuid) | 4.6.0 | 4.6.0 | not reported | Transitive |
| [`vector_math`](https://pub.dev/api/packages/vector_math) | 2.2.0 | 2.4.4 | not reported | Transitive |
| [`video_player`](https://pub.dev/api/packages/video_player) | 2.11.1 | 2.14.1 | not reported | Direct (main) |
| [`video_player_android`](https://pub.dev/api/packages/video_player_android) | 2.9.5 | 2.13.0 | not reported | Transitive |
| [`video_player_avfoundation`](https://pub.dev/api/packages/video_player_avfoundation) | 2.9.4 | 2.12.5 | not reported | Transitive |
| [`video_player_platform_interface`](https://pub.dev/api/packages/video_player_platform_interface) | 6.6.0 | 6.9.0 | not reported | Transitive |
| [`video_player_web`](https://pub.dev/api/packages/video_player_web) | 2.4.0 | 2.4.0 | not reported | Transitive |
| [`vm_service`](https://pub.dev/api/packages/vm_service) | 15.2.0 | 15.4.0 | not reported | Transitive |
| [`web`](https://pub.dev/api/packages/web) | 1.1.1 | 1.1.2 | not reported | Transitive |
| [`web_socket`](https://pub.dev/api/packages/web_socket) | 1.0.1 | 1.0.1 | not reported | Transitive |
| [`web_socket_channel`](https://pub.dev/api/packages/web_socket_channel) | 3.0.3 | 3.0.3 | not reported | Transitive |
| [`win32`](https://pub.dev/api/packages/win32) | 6.4.0 | 6.4.0 | not reported | Transitive |
| [`xdg_directories`](https://pub.dev/api/packages/xdg_directories) | 1.1.0 | 1.1.0 | not reported | Transitive |
| [`xml`](https://pub.dev/api/packages/xml) | 7.0.1 | 7.1.0 | not reported | Transitive |
| [`yaml`](https://pub.dev/api/packages/yaml) | 3.1.3 | 3.1.4 | not reported | Transitive |
| [`yet_another_json_isolate`](https://pub.dev/api/packages/yet_another_json_isolate) | 2.1.1 | 2.1.1 | not reported | Transitive |

**Advisory matching:** exact `affected.package.ecosystem = Pub` and exact package name; explicit affected versions and structured `ECOSYSTEM`/`SEMVER` ranges are checked against the locked version. Introduced is inclusive, fixed and limit are exclusive, last_affected is inclusive; withdrawn advisories are excluded. Pub ordering applies to ecosystem ranges; SemVer ranges ignore build metadata. Missing or unclassifiable records would be listed above. This is a registry check, with no live-service contact.

- [`archive` advisories](https://pub.dev/api/packages/archive/advisories): GHSA-9v85-q87q-g4vg, GHSA-r285-q736-9v95. Locked 4.0.9 is outside the returned affected ranges; details and event boundaries are retained in `CLASSIFICATION.json`.
- [`http` advisories](https://pub.dev/api/packages/http/advisories): GHSA-4rgh-jx4f-qfcq. Locked 1.6.0 is outside the returned affected ranges; details and event boundaries are retained in `CLASSIFICATION.json`.
- [`shared_preferences_android` advisories](https://pub.dev/api/packages/shared_preferences_android/advisories): GHSA-3hpf-ff72-j67p. Locked 2.4.27 is outside the returned affected ranges; details and event boundaries are retained in `CLASSIFICATION.json`.

Pub returned 4 advisory records in total; none affects a locked version. They are not counted as current flags solely because they are associated with a package.

**Official sources and proof:** every package name links to its official Pub metadata endpoint. For the same name, the advisory URL is `https://pub.dev/api/packages/<name>/advisories`; all exact URLs, retrieval times, HTTP statuses and response hashes are in `PRODUCT/APPROVED/PACKAGES/BUILT/LINE158/PUB_REQUESTS.json`. Selected field observations, classification and before/after SHA-256 proof are alongside it. The report’s table contains one row per hosted lockfile package.

**Actions (OA-ZYRA-386):** no observed direct discontinuation, retraction or affecting advisory requires a new QUESTION. Missing optional flags are recorded above under Q251; they are not claimed to be clean. No fixes or upgrades are proposed in this line.
