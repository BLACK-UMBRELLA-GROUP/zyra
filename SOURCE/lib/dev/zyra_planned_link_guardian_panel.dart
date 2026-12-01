import 'package:flutter/material.dart';

import 'zyra_planned_zyra_code_screen.dart';

/// Seeker entry point for permanent ZYRA Codes.
class LinkGuardianScreen extends StatelessWidget {
  final VoidCallback onLinked;
  final String? gender;
  final ZyraCodeLocalPreview? localPreview;
  final Widget? previewLeading;

  const LinkGuardianScreen({
    super.key,
    required this.onLinked,
    this.gender,
    this.localPreview,
    this.previewLeading,
  });

  @override
  Widget build(BuildContext context) {
    return ZyraCodeScreen(
      asGuardian: false,
      onLinked: onLinked,
      localPreview: localPreview,
      previewLeading: previewLeading,
    );
  }
}
