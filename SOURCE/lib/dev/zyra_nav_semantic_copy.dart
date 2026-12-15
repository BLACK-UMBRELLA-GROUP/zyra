// LOCK54 explicit source-owned accessibility copy for planned navigation.
import 'package:flutter/material.dart';
import '../widgets/floating_nav_bar.dart';
import 'zyra_app_copy.dart';
import 'zyra_nav_semantic_copy_keys.dart';

String? zyraNavSemanticValue(BuildContext context, FloatingNavItem item) =>
    item.badge > 0
    ? zyraAppCopy(
        context,
        ZyraNavSemanticCopy.k3f6459da541f,
        arguments: {'0': zyraAppArgument(context, item.badge)},
      )
    : item.dot
    ? zyraAppCopy(context, ZyraNavSemanticCopy.kf7573bf001d5)
    : null;
