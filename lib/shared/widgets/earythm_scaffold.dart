import 'package:flutter/material.dart';

import '../../core/theme/earythm_colors.dart';
import '../../core/theme/earythm_spacing.dart';

/// Standard screen frame: base background, safe area and screen padding.
class EarythmScaffold extends StatelessWidget {
  const EarythmScaffold({
    super.key,
    required this.child,
    this.appBar,
    this.padding = const EdgeInsets.symmetric(
      horizontal: EarythmSpacing.screenPadding,
    ),
    this.bottomNavigationBar,
  });

  final Widget child;
  final PreferredSizeWidget? appBar;
  final EdgeInsetsGeometry padding;
  final Widget? bottomNavigationBar;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: EarythmColors.bgBase,
      appBar: appBar,
      bottomNavigationBar: bottomNavigationBar,
      body: SafeArea(
        child: Padding(padding: padding, child: child),
      ),
    );
  }
}
