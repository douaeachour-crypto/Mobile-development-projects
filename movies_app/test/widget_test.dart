import 'package:flutter_test/flutter_test.dart';
import 'package:movies_app/main.dart';

void main() {
  testWidgets('La page de connexion s\'affiche', (WidgetTester tester) async {
    await tester.pumpWidget(const MoviesApp());
    expect(find.text('Login'), findsOneWidget);
  });
}
