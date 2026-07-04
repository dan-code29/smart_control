import 'package:flutter_test/flutter_test.dart';
import 'package:smart_control/main.dart';

void main() {
  testWidgets('renders the main smart control dashboard', (tester) async {
    await tester.pumpWidget(SmartControlApp());

    expect(find.text('TABLEAU DE BORD'), findsWidgets);
    expect(find.text('Analyse IA temps réel'), findsAtLeastNWidgets(1));
  });
}
