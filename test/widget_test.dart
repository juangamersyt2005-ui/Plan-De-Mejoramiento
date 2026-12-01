import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_application_1/main.dart';

void main() {
  testWidgets('muestra las secciones principales del taller', (tester) async {
    await tester.pumpWidget(const AplicacionTaller());

    expect(find.text('Taller de motocicletas'), findsOneWidget);
    expect(find.text('Clientes'), findsOneWidget);
    expect(find.text('Motos'), findsOneWidget);
    expect(find.text('Servicios'), findsOneWidget);
    expect(find.text('Repuestos'), findsOneWidget);
  });
}
