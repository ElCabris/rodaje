import 'package:flutter_test/flutter_test.dart';
import 'package:motor/motor.dart';
import 'package:rodaje/features/documents/domain/avisos_documentos.dart';
import 'package:rodaje/features/documents/domain/documentos.dart';

void main() {
  Documento doc(String tipo, Fecha? desde, Fecha? vence, {String? nombre}) =>
      Documento(
        id: '$tipo$vence',
        motoId: 'v1',
        tipo: tipo,
        nombrePropio: nombre,
        desde: desde,
        vence: vence,
      );

  List<(Fecha, String, MotivoAvisoDocumento)> avisos(
    List<Documento> ds,
    Fecha hoy,
  ) => [
    for (final a in avisosDeDocumentos(
      situacionLegal(ds, const [], perfil: perfilColombia, hoy: hoy),
      hoy,
    ))
      (a.dia, a.nombre, a.motivo),
  ];

  final soat = doc('soat', Fecha(2026, 1, 15), Fecha(2027, 1, 14));

  test('vigente: al entrar en el margen, el día que vence y el siguiente', () {
    expect(avisos([soat], Fecha(2026, 6, 1)), [
      (Fecha(2026, 12, 15), 'SOAT', MotivoAvisoDocumento.seAcerca),
      (Fecha(2027, 1, 14), 'SOAT', MotivoAvisoDocumento.venceHoy),
      (Fecha(2027, 1, 15), 'SOAT', MotivoAvisoDocumento.vencido),
    ]);
  });

  test('ya en el margen, solo lo que falta, siempre después de hoy', () {
    expect(avisos([soat], Fecha(2026, 12, 15)), [
      (Fecha(2027, 1, 14), 'SOAT', MotivoAvisoDocumento.venceHoy),
      (Fecha(2027, 1, 15), 'SOAT', MotivoAvisoDocumento.vencido),
    ]);
    expect(avisos([soat], Fecha(2027, 1, 14)), [
      (Fecha(2027, 1, 15), 'SOAT', MotivoAvisoDocumento.vencido),
    ]);
  });

  test('vencido: cada semana desde el primer día sin cobertura', () {
    expect(avisos([soat], Fecha(2027, 1, 15)), [
      (Fecha(2027, 1, 22), 'SOAT', MotivoAvisoDocumento.vencido),
    ]);
    expect(avisos([soat], Fecha(2027, 1, 22)), [
      (Fecha(2027, 1, 29), 'SOAT', MotivoAvisoDocumento.vencido),
    ]);
  });

  test('renovado, avisa de la renovación y no del anterior', () {
    final nuevo = doc('soat', Fecha(2027, 1, 15), Fecha(2028, 1, 14));
    expect(avisos([soat, nuevo], Fecha(2027, 1, 10)).first, (
      Fecha(2027, 12, 15),
      'SOAT',
      MotivoAvisoDocumento.seAcerca,
    ));
  });

  test('sin registrar o sin vencimiento no avisa', () {
    expect(avisos(const [], Fecha(2026, 6, 1)), isEmpty);
    expect(
      avisos([
        doc('custom', Fecha(2026, 1, 1), null, nombre: 'Permiso ficticio'),
      ], Fecha(2026, 6, 1)),
      isEmpty,
    );
  });

  test('también los propios y la tecnomecánica, en orden de fecha', () {
    final todos = avisos([
      soat,
      doc('rtm', Fecha(2026, 3, 1), Fecha(2027, 2, 28)),
      doc('custom', null, Fecha(2026, 7, 1), nombre: 'Permiso ficticio'),
    ], Fecha(2026, 6, 1));
    expect(todos.first, (
      Fecha(2026, 7, 1),
      'Permiso ficticio',
      MotivoAvisoDocumento.venceHoy,
    ));
    expect(
      {for (final a in todos) a.$2},
      {'SOAT', 'Tecnomecánica', 'Permiso ficticio'},
    );
    expect([
      for (final a in todos) a.$1,
    ], [for (final a in todos) a.$1]..sort());
  });
}
