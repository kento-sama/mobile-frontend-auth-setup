import 'package:material_ui/material_ui.dart';

abstract final class BootstrapBreakpoints {
  static const sm = 576.0;
  static const md = 768.0;
  static const lg = 992.0;
  static const xl = 1200.0;
}

class ResponsiveLayout extends StatelessWidget {
  const ResponsiveLayout({
    required this.mobileBuilder,
    required this.wideBuilder,
    this.breakpoint = BootstrapBreakpoints.md,
    super.key,
  });

  final WidgetBuilder mobileBuilder;
  final WidgetBuilder wideBuilder;
  final double breakpoint;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) => constraints.maxWidth < breakpoint
        ? mobileBuilder(context)
        : wideBuilder(context),
  );
}

class ResponsiveFormLayout extends StatelessWidget {
  const ResponsiveFormLayout({
    required this.child,
    this.maxWidth = 640,
    super.key,
  });

  final Widget child;
  final double maxWidth;

  @override
  Widget build(BuildContext context) => ResponsiveLayout(
    mobileBuilder: (_) =>
        Padding(padding: const EdgeInsets.all(16), child: child),
    wideBuilder: (_) => Center(
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: maxWidth),
        child: Padding(padding: const EdgeInsets.all(24), child: child),
      ),
    ),
  );
}
