import 'package:flutter_test/flutter_test.dart';
import 'package:motor/motor.dart';
import 'package:rodaje/features/expenses/domain/gasto.dart';
import 'package:rodaje/features/fuel/domain/tanqueada.dart';
import 'package:rodaje/features/report/domain/csv.dart';
import 'package:rodaje/features/timeline/domain/registro.dart';

// Datos ficticios.
void main() {
  final fecha = Fecha(2026, 3, 1);
  const nota = 'NOTA-PRIVADA';
  const estacion = 'ESTACION-PRIVADA';

  test('el historial deja la nota fuera salvo que se pida', () {
    final linea = [
      Registro(
        id: 'r1',
        tipo: TipoRegistro.gasto,
        fecha: fecha,
        orden: 1000,
        lecturaM: 10500300,
        totalM: 10500300,
        titulo: 'SOAT',
        detalle: 'Seguro obligatorio',
        nota: nota,
        importe: 36500000,
      ),
    ];
    final sin = tablaHistorial(linea);
    expect(sin.columnas, isNot(contains(ColumnaCsv.nota)));
    expect(sin.filas.expand((f) => f), isNot(contains(nota)));
    expect(sin.filas.single, [
      const Cifra('2026-03-01'),
      TipoRegistro.gasto,
      const Cifra('10500.3'),
      const Cifra('10500.3'),
      'SOAT',
      'Seguro obligatorio',
      const Cifra('365000'),
    ]);
    final con = tablaHistorial(linea, conPrivados: true);
    expect((con.columnas.last, con.filas.single.last), (ColumnaCsv.nota, nota));
  });

  test('las tanqueadas, en litros y galones, sin la estación salvo que se '
      'pida', () {
    final t = [
      RegistroTanqueada(
        id: 't1',
        fecha: fecha,
        ml: 4542,
        completa: true,
        total: 6800000,
        precioUnitario: 1500000,
        lecturaM: 10500000,
        totalM: 10500000,
        estacion: estacion,
      ),
    ];
    final sin = tablaTanqueadas(t);
    expect(sin.filas.expand((f) => f), isNot(contains(estacion)));
    expect(sin.filas.single, [
      const Cifra('2026-03-01'),
      const Cifra('10500'),
      const Cifra('10500'),
      true,
      const Cifra('4.542'),
      const Cifra('1.2'),
      const Cifra('15000'),
      UnidadVolumen.galon,
      const Cifra('68000'),
      null,
      false,
    ]);
    expect(tablaTanqueadas(t, conPrivados: true).filas.single.last, estacion);
  });

  test('los gastos con el nombre de su categoría; un reembolso, negativo', () {
    final tabla = tablaGastos(
      [
        LineaCosto(
          id: 'l1',
          fecha: fecha,
          categoria: 'soat',
          grupo: GrupoCosto.propiedad,
          importe: 36500000,
        ),
        LineaCosto(
          id: 'l2',
          fecha: fecha,
          categoria: 'misteriosa',
          grupo: GrupoCosto.operacion,
          importe: -5000000,
          recurrente: false,
        ),
      ],
      {'soat': const CategoriaGasto('soat', 'SOAT', GrupoCosto.propiedad)},
    );
    expect(tabla.filas, [
      [
        const Cifra('2026-03-01'),
        'SOAT',
        GrupoCosto.propiedad,
        const Cifra('365000'),
        true,
      ],
      [
        const Cifra('2026-03-01'),
        'misteriosa',
        GrupoCosto.operacion,
        const Cifra('-50000'),
        false,
      ],
    ]);
  });
}
