import 'package:flutter_test/flutter_test.dart';
import 'package:meteo_risque/main.dart';

void main() {
  testWidgets('Sans profil, le questionnaire s\'affiche', (WidgetTester tester) async {
    await tester.pumpWidget(const MeteoApp(profile: null));
    expect(find.text('Bienvenue 👋'), findsOneWidget);
  });
}
