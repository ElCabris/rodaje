import 'package:flutter_test/flutter_test.dart';
import 'package:motor/motor.dart';
import 'package:rodaje/features/documents/domain/documentos.dart';
import 'package:rodaje/features/expenses/domain/gasto.dart';

void main() {
  test('qué le falta a un documento', () {
    expect(
      revisarDocumento(const BorradorDocumento(tipo: codigoDocumentoPropio)),
      {FaltaEnDocumento.nombre, FaltaEnDocumento.fecha},
    );
    expect(
      revisarDocumento(
        BorradorDocumento(
          tipo: 'soat',
          desde: Fecha(2026, 3, 2),
          vence: Fecha(2026, 3, 1),
        ),
      ),
      {FaltaEnDocumento.venceAntes},
    );
    expect(
      revisarDocumento(
        BorradorDocumento(tipo: 'rtm', vence: Fecha(2027, 1, 1)),
      ),
      isEmpty,
    );
  });

  group('el pago de un documento', () {
    BorradorGasto pago(BorradorDocumento d, Fecha fecha) => gastoDeDocumento(
      d,
      fecha: fecha,
      importe: 100,
      categoria: 'insurance',
      descripcion: 'SOAT',
    );

    test('se reparte entre los días que cubre, el último incluido', () {
      final g = pago(
        BorradorDocumento(
          tipo: 'soat',
          desde: Fecha(2026, 1, 15),
          vence: Fecha(2027, 1, 14),
        ),
        Fecha(2025, 12, 20),
      );
      expect(g.cubre, Periodo(Fecha(2026, 1, 15), Fecha(2027, 1, 15)));
      expect(g.fecha, Fecha(2025, 12, 20), reason: 'se pagó antes de empezar');
      expect((g.detalle as GastoGeneral).categoria, 'insurance');
      expect(g.recurrente, isTrue);
    });

    test('sin inicio, desde el pago; si ya venció, sin reparto', () {
      final soloVence = BorradorDocumento(
        tipo: 'soat',
        vence: Fecha(2026, 6, 30),
      );
      expect(
        pago(soloVence, Fecha(2026, 1, 1)).cubre,
        Periodo(Fecha(2026, 1, 1), Fecha(2026, 7, 1)),
      );
      expect(pago(soloVence, Fecha(2026, 7, 1)).cubre, isNull);
      expect(
        pago(
          BorradorDocumento(tipo: 'soat', desde: Fecha(2026, 1, 1)),
          Fecha(2026, 1, 1),
        ).cubre,
        isNull,
      );
    });
  });

  test('una multa pagada va a multas y no se repite', () {
    final g = gastoDeMulta(
      fecha: Fecha(2026, 4, 1),
      importe: 100,
      descripcion: 'Multa',
    );
    expect((g.detalle as GastoGeneral).categoria, categoriaMultas);
    expect(g.recurrente, isFalse);
    expect(g.cubre, isNull);
  });
}
