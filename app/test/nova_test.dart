import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:arman_vpn/ui/nova.dart';

void main() {
  test('NOVA uses the required visual palette', () {
    expect(NovaColors.midnight, const Color(0xFF080D18));
    expect(NovaColors.glassNavy, const Color(0xFF151E30));
    expect(NovaColors.electricBlue, const Color(0xFF258BFF));
    expect(NovaColors.iceCyan, const Color(0xFF65C7FF));
    expect(NovaColors.violet, const Color(0xFF9B8CFF));
  });

  testWidgets('glass cards keep ListTile rows inside a Material', (
    tester,
  ) async {
    var rowTapped = false;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: GlassPanel(
            padding: EdgeInsets.zero,
            child: ListTile(
              onTap: () => rowTapped = true,
              title: const Text('NOVA row'),
            ),
          ),
        ),
      ),
    );

    expect(find.text('NOVA row'), findsOneWidget);
    await tester.tap(find.text('NOVA row'));
    expect(rowTapped, isTrue);
    expect(tester.takeException(), isNull);
  });

  testWidgets('a tappable glass card still handles taps', (tester) async {
    var tapped = false;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: GlassPanel(
            onTap: () => tapped = true,
            child: const Text('NOVA action'),
          ),
        ),
      ),
    );

    await tester.tap(find.text('NOVA action'));
    expect(tapped, isTrue);
    expect(tester.takeException(), isNull);
  });
}
