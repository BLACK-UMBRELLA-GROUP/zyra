import '../dev/zyra_app_copy.dart';
// LOCK52 §1: short Profile routes retain the shell's existing route ownership.
import 'package:flutter/material.dart';
import '../theme/zyra_colors.dart';
import '../theme/zyra_text.dart';

class ZyraProfileSheetScope extends InheritedWidget {
  const ZyraProfileSheetScope({super.key, required super.child});
  static bool of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<ZyraProfileSheetScope>() !=
      null;
  @override
  bool updateShouldNotify(ZyraProfileSheetScope oldWidget) => false;
}

class ZyraProfileSheetBody extends StatelessWidget {
  const ZyraProfileSheetBody({
    super.key,
    required this.title,
    required this.children,
    this.scrollKey,
    this.sourceCopy = false,
  });
  final bool sourceCopy;
  final String title;
  final List<Widget> children;
  final Key? scrollKey;
  @override
  Widget build(BuildContext context) => SingleChildScrollView(
    key: scrollKey,
    child: Padding(
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Semantics(
            header: true,
            child: sourceCopy
                ? ZyraAppText(title, style: ZyraText.heading(size: 20))
                : Text(title, style: ZyraText.heading(size: 20)),
          ),
          const SizedBox(height: 16),
          ...children,
        ],
      ),
    ),
  );
}

class ZyraProfileContentSheet extends StatelessWidget {
  const ZyraProfileContentSheet({
    super.key,
    required this.backdrop,
    required this.child,
    required this.onDismiss,
  });
  final Widget backdrop, child;
  final VoidCallback onDismiss;
  @override
  Widget build(BuildContext context) {
    var drag = 0.0;
    return Stack(
      fit: StackFit.expand,
      children: [
        ExcludeFocus(
          child: ExcludeSemantics(child: IgnorePointer(child: backdrop)),
        ),
        ModalBarrier(
          color: const Color(0x611E1610),
          dismissible: true,
          onDismiss: onDismiss,
        ),
        Align(
          alignment: Alignment.bottomCenter,
          child: Padding(
            padding: EdgeInsets.only(
              bottom: MediaQuery.viewInsetsOf(context).bottom,
            ),
            child: ConstrainedBox(
              constraints: BoxConstraints(
                maxHeight:
                    (MediaQuery.sizeOf(context).height * .9 -
                            MediaQuery.viewInsetsOf(context).bottom)
                        .clamp(0.0, double.infinity),
              ),
              child: Semantics(
                scopesRoute: true,
                explicitChildNodes: true,
                child: DecoratedBox(
                  decoration: const BoxDecoration(
                    borderRadius: BorderRadius.vertical(
                      top: Radius.circular(26),
                    ),
                    boxShadow: ZyraColors.sheetShadows,
                  ),
                  child: Material(
                    color: ZyraColors.confirmSheetSurface,
                    borderRadius: const BorderRadius.vertical(
                      top: Radius.circular(26),
                    ),
                    clipBehavior: Clip.antiAlias,
                    child: SafeArea(
                      top: false,
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          GestureDetector(
                            behavior: HitTestBehavior.opaque,
                            onVerticalDragStart: (_) => drag = 0,
                            onVerticalDragUpdate: (d) =>
                                drag += d.primaryDelta ?? 0,
                            onVerticalDragEnd: (d) {
                              if (drag > 48 || (d.primaryVelocity ?? 0) > 700) {
                                onDismiss();
                              }
                            },
                            child: Padding(
                              padding: const EdgeInsets.fromLTRB(0, 10, 0, 16),
                              child: Center(
                                child: Container(
                                  key: const ValueKey(
                                    'profile_content_sheet_handle',
                                  ),
                                  width: 40,
                                  height: 4,
                                  decoration: BoxDecoration(
                                    color: ZyraColors.warmOverlay.withValues(
                                      alpha: .18,
                                    ),
                                    borderRadius: BorderRadius.circular(2),
                                  ),
                                ),
                              ),
                            ),
                          ),
                          Flexible(child: ZyraProfileSheetScope(child: child)),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
