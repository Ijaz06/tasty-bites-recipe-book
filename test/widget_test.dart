import 'package:flutter_test/flutter_test.dart';
import 'package:recipe_book_app/main.dart';

void main() {
  testWidgets('Recipe Book app loads', (WidgetTester tester) async {
    await tester.pumpWidget(const RecipeBookApp());
    await tester.pumpAndSettle();

    expect(find.text('TASTY BITES'), findsOneWidget);
  });
}