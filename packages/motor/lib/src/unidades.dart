/// Conversión entre lo que escribe el usuario y los enteros que se guardan:
/// metros, mililitros y centésimas de moneda.
library;

/// Mililitros de un galón estadounidense, el que se usa en Colombia. Es exacto.
const double mlPorGalon = 3785.411784;

enum UnidadVolumen {
  galon(mlPorGalon),
  litro(1000);

  const UnidadVolumen(this.ml);
  final double ml;
}

int galonesAMl(num galones) => (galones * mlPorGalon).round();
double mlAGalones(int ml) => ml / mlPorGalon;

int litrosAMl(num litros) => (litros * 1000).round();
double mlALitros(int ml) => ml / 1000;

int kmAMetros(num km) => (km * 1000).round();
double metrosAKm(num metros) => metros / 1000;

int aCentesimas(num importe) => (importe * 100).round();
double deCentesimas(num centesimas) => centesimas / 100;

/// División entera hacia menos infinito. `~/` trunca hacia cero, y con
/// reembolsos (importes negativos) repartiría distinto que la especificación.
int divisionPiso(int a, int b) {
  final cociente = a ~/ b;
  return (a % b != 0 && (a < 0) != (b < 0)) ? cociente - 1 : cociente;
}
