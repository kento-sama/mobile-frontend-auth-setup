import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mobile_app/core/presentation/responsive_layout.dart';

void main() {
  testWidgets('ResponsiveLayout chooses a layout from width', (tester) async {
    await tester.binding.setSurfaceSize(const Size(500, 800));
    await tester.pumpWidget(
      MaterialApp(
        home: ResponsiveLayout(
          mobileBuilder: (_) => const Text('mobile'),
          wideBuilder: (_) => const Text('wide'),
        ),
      ),
    );
    expect(find.text('mobile'), findsOneWidget);

    await tester.binding.setSurfaceSize(const Size(1000, 800));
    await tester.pumpAndSettle();
    expect(find.text('wide'), findsOneWidget);
  });
}
