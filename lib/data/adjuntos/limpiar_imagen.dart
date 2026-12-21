import 'dart:typed_data';

/// La imagen no es JPEG ni PNG, o está incompleta. No se guarda: no se podría
/// asegurar que quedó sin datos personales.
class ImagenNoAdmitida implements Exception {
  const ImagenNoAdmitida(this.motivo);
  final String motivo;
  @override
  String toString() => 'La imagen no se puede usar: $motivo';
}

typedef ImagenLimpia = ({Uint8List bytes, String mime});

/// Quita de una foto todo lo que no hace falta para verla: lugar, fecha, modelo
/// del teléfono, miniaturas, comentarios y lo que venga pegado al final, como
/// el video de una foto en movimiento.
///
/// Trabaja con una lista de lo que se conserva, así que un tipo de metadato
/// desconocido también se quita. Los píxeles no se vuelven a comprimir.
ImagenLimpia limpiarImagen(Uint8List b) {
  try {
    if (b.length > 3 && b[0] == 0xFF && b[1] == 0xD8) {
      return (bytes: _jpeg(b), mime: 'image/jpeg');
    }
    if (b.length > 8 && _empieza(b, 0, _firmaPng)) {
      return (bytes: _png(b), mime: 'image/png');
    }
  } on RangeError {
    throw const ImagenNoAdmitida('está incompleta');
  }
  throw const ImagenNoAdmitida('no es JPEG ni PNG');
}

bool _empieza(Uint8List b, int en, List<int> con) {
  if (en + con.length > b.length) return false;
  for (var i = 0; i < con.length; i++) {
    if (b[en + i] != con[i]) return false;
  }
  return true;
}

final _jfif = 'JFIF\x00'.codeUnits;
final _exif = 'Exif\x00\x00'.codeUnits;
final _icc = 'ICC_PROFILE\x00'.codeUnits;
final _adobe = 'Adobe'.codeUnits;

Uint8List _jpeg(Uint8List b) {
  final imagen = BytesBuilder(copy: false);
  Uint8List? jfif;
  var orientacion = 1;
  var i = 2, tieneDatos = false;
  while (true) {
    if (b[i] != 0xFF) throw const ImagenNoAdmitida('está dañada');
    while (b[i] == 0xFF) {
      i++;
    }
    final marca = b[i++];
    if (marca == 0xD9) break;
    if (marca == 0x01 || (marca >= 0xD0 && marca <= 0xD7)) continue;

    final largo = b[i] << 8 | b[i + 1];
    if (largo < 2) throw const ImagenNoAdmitida('está dañada');
    final fin = i + largo, datos = i + 2;
    final segmento = Uint8List.sublistView(b, i - 2, fin);
    switch (marca) {
      case 0xE0 when _empieza(b, datos, _jfif) && largo >= 16:
        // Hasta la densidad: lo que sigue sería una miniatura.
        jfif = Uint8List.fromList([
          0xFF, 0xE0, 0, 16, ...b.sublist(datos, datos + 12), 0, 0, //
        ]);
      case 0xE1 when _empieza(b, datos, _exif):
        orientacion = _orientacion(Uint8List.sublistView(b, datos + 6, fin));
      case 0xE2 when _empieza(b, datos, _icc):
      case 0xEE when _empieza(b, datos, _adobe):
      // Tablas, dimensiones y reinicios.
      case 0xDB || 0xDC || 0xDD:
      case >= 0xC0 && <= 0xCF:
        imagen.add(segmento);
      case 0xDA:
        // Los datos comprimidos llegan hasta la siguiente marca de verdad.
        var j = fin;
        while (b[j] != 0xFF ||
            b[j + 1] == 0 ||
            (b[j + 1] >= 0xD0 && b[j + 1] <= 0xD7)) {
          j++;
        }
        imagen
          ..add(segmento)
          ..add(Uint8List.sublistView(b, fin, j));
        tieneDatos = true;
        i = j;
        continue;
    }
    i = fin;
  }
  if (!tieneDatos) throw const ImagenNoAdmitida('está incompleta');
  return (BytesBuilder(copy: false)
        ..add(const [0xFF, 0xD8])
        ..add(jfif ?? const [])
        ..add(orientacion == 1 ? const [] : _soloOrientacion(orientacion))
        ..add(imagen.takeBytes())
        ..add(const [0xFF, 0xD9]))
      .takeBytes();
}

/// Cómo hay que girar la foto. 1, sin girar, si no se puede saber.
int _orientacion(Uint8List tiff) {
  if (tiff.length < 14) return 1;
  final orden = tiff[0] == 0x49 ? Endian.little : Endian.big;
  final d = ByteData.sublistView(tiff);
  final tabla = d.getUint32(4, orden);
  if (tabla + 2 > tiff.length) return 1;
  final cuantos = d.getUint16(tabla, orden);
  for (var n = 0; n < cuantos; n++) {
    final e = tabla + 2 + n * 12;
    if (e + 12 > tiff.length) return 1;
    if (d.getUint16(e, orden) != 0x0112) continue;
    final valor = d.getUint16(e + 8, orden);
    return valor >= 1 && valor <= 8 ? valor : 1;
  }
  return 1;
}

/// Un bloque EXIF con ese único dato. Sin él, muchas fotos se verían acostadas.
List<int> _soloOrientacion(int valor) => [
  0xFF, 0xE1, 0, 34, ..._exif, //
  0x4D, 0x4D, 0, 42, 0, 0, 0, 8, // TIFF, big-endian
  0, 1, 0x01, 0x12, 0, 3, 0, 0, 0, 1, 0, valor, 0, 0, //
  0, 0, 0, 0,
];

const _firmaPng = [0x89, 0x50, 0x4E, 0x47, 0x0D, 0x0A, 0x1A, 0x0A];
const _trozosPng = {
  'IHDR', 'PLTE', 'IDAT', 'IEND', 'tRNS', //
  'gAMA', 'cHRM', 'sRGB', 'iCCP', 'sBIT', 'bKGD', 'pHYs',
};

Uint8List _png(Uint8List b) {
  final salida = BytesBuilder(copy: false)..add(_firmaPng);
  final d = ByteData.sublistView(b);
  var i = 8;
  while (true) {
    final fin = i + 12 + d.getUint32(i);
    final tipo = String.fromCharCodes(b, i + 4, i + 8);
    if (_trozosPng.contains(tipo)) {
      salida.add(Uint8List.sublistView(b, i, fin));
    }
    if (tipo == 'IEND') return salida.takeBytes();
    i = fin;
  }
}
