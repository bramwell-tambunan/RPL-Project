
import 'package:flutter_test/flutter_test.dart';
import 'package:the_dewis/main.dart';

void main() {
  testWidgets('THE DEWIS app test', (WidgetTester tester) async {
    await tester.pumpWidget(const DewisApp());

    expect(find.text('THE DEWIS'), findsOneWidget);
  });
}
