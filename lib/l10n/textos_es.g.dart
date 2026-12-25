// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'textos.g.dart';

// ignore_for_file: type=lint

/// The translations for Spanish Castilian (`es`).
class TextosEs extends Textos {
  TextosEs([String locale = 'es']) : super(locale);

  @override
  String get errorAlAbrir => 'No se pudo abrir tu información';

  @override
  String errorAlAbrirDetalle(String detalle) {
    return 'El archivo no se modificó. Detalle: $detalle';
  }

  @override
  String get reintentar => 'Reintentar';

  @override
  String get navInicio => 'Inicio';

  @override
  String get navHistorial => 'Historial';

  @override
  String get navRegistrar => 'Registrar';

  @override
  String get navAnalisis => 'Análisis';

  @override
  String get navConsumo => 'Consumo';

  @override
  String get navMoto => 'Moto';

  @override
  String get guardar => 'Guardar';

  @override
  String get cancelar => 'Cancelar';

  @override
  String get continuar => 'Continuar';

  @override
  String get corregir => 'Corregir';

  @override
  String corregirTipo(String tipo) {
    return 'Corregir $tipo';
  }

  @override
  String get cambioGuardado => 'Cambio guardado';

  @override
  String get masDatos => 'Más datos';

  @override
  String get opcional => 'Opcional';

  @override
  String get obligatorio => 'Este dato es obligatorio';

  @override
  String get revisaEsteDato => 'Revisa este dato';

  @override
  String get revisaLosDatos => 'Revisa los datos marcados';

  @override
  String get numeroIlegible => 'No se entiende este número';

  @override
  String seEntendio(String valor) {
    return 'Se entendió $valor';
  }

  @override
  String get fecha => 'Fecha';

  @override
  String get hoy => 'hoy';

  @override
  String get galones => 'gal';

  @override
  String get litros => 'L';

  @override
  String get odometro => 'Odómetro';

  @override
  String get bienvenida => '¿Qué moto tienes?';

  @override
  String get bienvenidaDetalle =>
      'Todo queda en este teléfono. Sin cuentas y sin conexión.';

  @override
  String get nuevaMoto => 'Nueva moto';

  @override
  String get editarFicha => 'Corregir la ficha';

  @override
  String get editarFichaDetalle =>
      'Para datos mal escritos. Si cambiaste el tablero, usa «Cambié el tablero».';

  @override
  String get apodo => 'Nombre';

  @override
  String get apodoAyuda => 'Como la llamas';

  @override
  String get marca => 'Marca';

  @override
  String get modelo => 'Modelo';

  @override
  String get odometroActual => 'Odómetro actual';

  @override
  String get anio => 'Año';

  @override
  String get cilindraje => 'Cilindraje';

  @override
  String get transmision => 'Transmisión';

  @override
  String get transmisionAyuda =>
      'Para no mostrarte mantenimientos que tu moto no lleva';

  @override
  String get transmisionCadena => 'Cadena';

  @override
  String get transmisionCorrea => 'Correa a la vista';

  @override
  String get transmisionCardan => 'Cardán';

  @override
  String get transmisionAutomatica => 'Automática de scooter';

  @override
  String get transmisionOtra => 'Otra';

  @override
  String get alimentacion => 'Alimentación';

  @override
  String get alimentacionCarburador => 'Carburador';

  @override
  String get alimentacionInyeccion => 'Inyección';

  @override
  String get alimentacionElectrica => 'Es eléctrica';

  @override
  String get alimentacionOtra => 'Otra';

  @override
  String get noLoSe => 'No lo sé';

  @override
  String get capacidadTanque => 'Capacidad del tanque';

  @override
  String get capacidadAyuda =>
      'Hace falta para la autonomía y para detectar errores';

  @override
  String get reserva => 'Reserva';

  @override
  String get reservaAyuda => 'Menor que la capacidad del tanque';

  @override
  String get cambiarDeMoto => 'Cambiar de moto';

  @override
  String get motos => 'Tus motos';

  @override
  String get agregarMoto => 'Agregar otra moto';

  @override
  String get tanque => 'Tanque';

  @override
  String get sinDato => 'Sin dato';

  @override
  String get cambieElTablero => 'Cambié el tablero';

  @override
  String get cambieElTableroDetalle =>
      'La distancia real de la moto se conserva';

  @override
  String get tableros => 'Tableros';

  @override
  String tableroN(int n) {
    return 'Tablero $n';
  }

  @override
  String tableroDesde(String fecha) {
    return 'desde $fecha';
  }

  @override
  String tableroEnUso(String lectura) {
    return 'en uso, instalado con $lectura';
  }

  @override
  String tableroRetirado(String inicio, String fin) {
    return 'de $inicio a $fin';
  }

  @override
  String paso(int n, int total) {
    return '$n de $total';
  }

  @override
  String get fechaDelCambio => 'Fecha del cambio';

  @override
  String get queOcurrio => '¿Qué ocurrió?';

  @override
  String get motivoReemplazo => 'Lo cambié';

  @override
  String get motivoVuelta => 'Dio la vuelta';

  @override
  String get ultimaLecturaViejo => 'Última lectura del tablero viejo';

  @override
  String get lecturaInicialNuevo => 'Lectura inicial del nuevo';

  @override
  String get rodasteSinTablero => '¿Rodaste sin tablero?';

  @override
  String get saltoNo => 'No';

  @override
  String get saltoEstimado => 'Sí, unos kilómetros';

  @override
  String get saltoDesconocido => 'Sí, pero no sé cuánto';

  @override
  String get distanciaSinTablero => 'Distancia sin tablero';

  @override
  String get saltoDesconocidoAviso =>
      'El tanque que cruza este cambio no tendrá consumo, y la distancia total quedará corta.';

  @override
  String resultadoCambio(String total) {
    return 'Al instalarlo, la moto tenía $total reales.';
  }

  @override
  String registrosQuePasan(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n registros posteriores pasan al tablero nuevo.',
      one: '1 registro posterior pasa al tablero nuevo.',
      zero: 'Ningún registro cambia de tablero.',
    );
    return '$_temp0';
  }

  @override
  String get distanciaRealCambia => 'Distancia real que cambia';

  @override
  String antesYDespues(String antes, String despues) {
    return '$antes → $despues';
  }

  @override
  String get confirmarCambio => 'Confirmar el cambio';

  @override
  String get noSePuedeAplicar => 'Así no se puede aplicar';

  @override
  String get conflictoFechaAnterior =>
      'Ya hay un cambio de tablero posterior a esa fecha.';

  @override
  String get conflictoFinalMenor =>
      'La última lectura es menor que la inicial de ese mismo tablero.';

  @override
  String get conflictoSuperanFinal =>
      'Hay registros anteriores al cambio con más kilómetros que la última lectura.';

  @override
  String get conflictoMenoresInicial =>
      'Hay registros posteriores al cambio con menos kilómetros que la lectura inicial del nuevo.';

  @override
  String get conflictoRetrocede =>
      'Los registros posteriores al cambio retroceden entre sí.';

  @override
  String get tableroCambiado => 'Tablero cambiado';

  @override
  String get actualizadoHoy => 'actualizado hoy';

  @override
  String actualizadoHace(int dias) {
    String _temp0 = intl.Intl.pluralLogic(
      dias,
      locale: localeName,
      other: 'actualizado hace $dias días',
      one: 'actualizado ayer',
    );
    return '$_temp0';
  }

  @override
  String get distanciaReal => 'Distancia real';

  @override
  String get primeraTanqueada => 'Registra tu primera tanqueada';

  @override
  String get primeraTanqueadaDetalle =>
      'Con dos tanques llenos sabrás cuánto consume.';

  @override
  String get esteMes => 'Este mes';

  @override
  String loPagado(String mes) {
    return 'lo pagado en $mes';
  }

  @override
  String get costoPorKm => 'Costo por km';

  @override
  String costoPorKmDetalle(String mes) {
    return 'operativo de $mes';
  }

  @override
  String costoPorKmBaja(String mes) {
    return 'operativo de $mes, con datos incompletos';
  }

  @override
  String faltanKmDelMes(String mes) {
    return 'Faltan kilómetros de $mes para calcularlo';
  }

  @override
  String get acumulado => 'Acumulado';

  @override
  String desdeFecha(String fecha) {
    return 'desde el $fecha';
  }

  @override
  String get soloOdometro => 'Solo odómetro';

  @override
  String get soloOdometroDetalle => 'Anota los kilómetros de hoy';

  @override
  String desdeLaUltima(String distancia) {
    return '+$distancia desde el registro anterior';
  }

  @override
  String get tipoTanqueada => 'Tanqueada';

  @override
  String get tipoMantenimiento => 'Mantenimiento';

  @override
  String get tipoAditivo => 'Aditivo';

  @override
  String get tipoLavada => 'Lavada';

  @override
  String get tipoGasto => 'Gasto';

  @override
  String get tipoFalla => 'Falla';

  @override
  String get tipoLectura => 'Odómetro';

  @override
  String get historialVacio => 'Aquí aparecerá todo lo que registres.';

  @override
  String get loQueMarcaba => 'Marcaba el tablero';

  @override
  String get importe => 'Importe';

  @override
  String get nota => 'Nota';

  @override
  String get borrar => 'Borrar';

  @override
  String get registroBorrado => 'Registro borrado';

  @override
  String get registroGuardado => 'Registro guardado';

  @override
  String get deshacer => 'Deshacer';

  @override
  String get guardarDeTodosModos => 'Guardar de todos modos';

  @override
  String get revisaAntesDeGuardar => 'Revisa antes de guardar';

  @override
  String get porRevisar => 'Por revisar';

  @override
  String porRevisarN(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n registros por revisar',
      one: '1 registro por revisar',
    );
    return '$_temp0';
  }

  @override
  String get porRevisarDetalle => 'Los guardaste aunque algo no cuadraba';

  @override
  String porRevisarFiltro(int n) {
    return 'Por revisar ($n)';
  }

  @override
  String get estaBienAsi => 'Está bien así';

  @override
  String get marcaQuitada => 'Ya no está por revisar';

  @override
  String get hallazgoFechaFutura => 'La fecha todavía no ha llegado.';

  @override
  String get hallazgoNegativo =>
      'Un importe negativo solo se admite como reembolso.';

  @override
  String get hallazgoVolumen => 'La cantidad debe ser mayor que cero.';

  @override
  String get hallazgoTanque =>
      'Es más de lo que cabe en el tanque. ¿La capacidad de la ficha está mal o llenaste también un bidón?';

  @override
  String get hallazgoTotal =>
      'El total no coincide con cantidad por precio. Se guardará lo que pagaste.';

  @override
  String get hallazgoPrecio =>
      'El precio se aleja mucho de los que has pagado. ¿Es por litro y no por galón?';

  @override
  String get hallazgoRetrocede =>
      'El odómetro no cuadra con los registros anteriores o posteriores a esa fecha.';

  @override
  String get hallazgoSinAvance =>
      'El odómetro es igual al del registro anterior.';

  @override
  String get hallazgoSalto =>
      'Son más de 1.000 km por día respecto a los registros cercanos. ¿Falta o sobra un dígito?';

  @override
  String get hallazgoRepetido => 'Ya hay un registro igual en esa fecha.';

  @override
  String get hallazgoVuelta => 'El contador pudo haber dado la vuelta.';

  @override
  String get tanqueadaDetalle => 'Combustible, total y odómetro';

  @override
  String get pagaste => 'Pagaste';

  @override
  String get precio => 'Precio';

  @override
  String get cantidad => 'Cantidad';

  @override
  String get calculado => 'calculado';

  @override
  String get porGalon => '/gal';

  @override
  String get porLitro => '/L';

  @override
  String get escribeDos =>
      'Escribe dos de los tres valores y el otro se calcula';

  @override
  String get llenasteElTanque => '¿Llenaste el tanque?';

  @override
  String get lleno => 'Sí, lleno';

  @override
  String get parcial => 'Parcial';

  @override
  String get nivelDespues => '¿Hasta dónde quedó? Opcional';

  @override
  String get olvideUnaAnterior => 'Olvidé registrar una anterior';

  @override
  String get olvideUnaAnteriorDetalle =>
      'Este tanque no dará consumo, para no mostrar uno falso';

  @override
  String get masTanqueada => 'Más: estación, nota y fotos';

  @override
  String get estacion => 'Estación';

  @override
  String get sinOdometroAviso =>
      'Sin odómetro cuenta el dinero, pero no el consumo.';

  @override
  String resultadoVentana(String consumo, String distancia) {
    return '$consumo km/gal en $distancia';
  }

  @override
  String get parcialGuardada => 'Guardada. Contará en el próximo tanque lleno.';

  @override
  String get primerLleno =>
      'Primer tanque lleno guardado. El próximo dará tu consumo.';

  @override
  String get kmPorGalon => 'km/gal';

  @override
  String get consumoPromedio => 'Consumo promedio';

  @override
  String otrasUnidades(String kmL, String l100) {
    return '$kmL km/L · $l100 L/100 km';
  }

  @override
  String tanquesValidos(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n tanques válidos',
      one: '1 tanque válido',
    );
    return '$_temp0';
  }

  @override
  String get faltaPrimerLleno =>
      'Registra un tanque lleno con odómetro para empezar a medir.';

  @override
  String get faltaOtroLleno =>
      'Te falta 1 tanque lleno para calcular el consumo.';

  @override
  String get faltaCapacidad =>
      'Falta la capacidad del tanque para saber qué tanques sirven de medida.';

  @override
  String get agregarCapacidad => 'Agregar la capacidad';

  @override
  String get faltaVentanaConfiable =>
      'Todavía no hay un tanque confiable. Abajo está el motivo de cada uno.';

  @override
  String get autonomia => 'Autonomía';

  @override
  String autonomiaValor(String lleno) {
    return '$lleno con el tanque lleno';
  }

  @override
  String autonomiaReserva(String lleno, String reserva) {
    return '$lleno con el tanque lleno, $reserva hasta la reserva';
  }

  @override
  String get combustiblePorKm => 'Combustible por km';

  @override
  String get tanqueEnCurso => 'Tanque en curso';

  @override
  String tanqueEnCursoDetalle(String cantidad) {
    return '$cantidad desde el último lleno. Dará consumo al llenar.';
  }

  @override
  String tanqueEnCursoEstimado(String consumo) {
    return 'Cerca de $consumo km/gal, según el nivel que anotaste';
  }

  @override
  String get tanques => 'Tanques';

  @override
  String get calidadDefinitiva => 'Definitivo';

  @override
  String get calidadBaja => 'Baja confianza';

  @override
  String get calidadEstimada => 'Estimado';

  @override
  String get calidadInvalida => 'Sin cálculo';

  @override
  String get marcaFaltaTanqueada => 'olvidaste registrar una tanqueada';

  @override
  String get marcaSaltoEstimado =>
      'rodaste sin tablero una distancia aproximada';

  @override
  String get marcaSaltoDesconocido =>
      'rodaste sin tablero una distancia desconocida';

  @override
  String get marcaLlenoSinOdometro => 'un tanque lleno quedó sin odómetro';

  @override
  String get marcaDistanciaNoPositiva =>
      'no hay distancia entre los dos llenados';

  @override
  String get marcaDistanciaCorta => 'muy poca distancia para medir bien';

  @override
  String get marcaVolumenBajo => 'muy poco combustible para medir bien';

  @override
  String get marcaSinCapacidad => 'falta la capacidad del tanque';

  @override
  String get comoSeCalculo => 'Cómo se calculó';

  @override
  String sumaDeCargas(String suma) {
    return 'Combustible: $suma';
  }

  @override
  String distanciaEntreLlenos(String distancia) {
    return 'Distancia entre los dos llenados: $distancia';
  }

  @override
  String division(String distancia, String cantidad, String consumo) {
    return '$distancia ÷ $cantidad = $consumo km/gal';
  }

  @override
  String get ocurrioTanqueada => '¿Esta tanqueada ocurrió?';

  @override
  String get ocurrioTanqueadaDetalle =>
      'De eso depende el consumo de los tanques vecinos.';

  @override
  String get noOcurrio => 'No, la anoté por error';

  @override
  String get siOcurrio => 'Sí, pero el dato no sirve';

  @override
  String get gastoDetalle => 'Parqueadero, SOAT, repuestos…';

  @override
  String get lavadaDetalle => 'Lavado y su costo';

  @override
  String get aditivoDetalle => 'Producto, cantidad y costo';

  @override
  String get cuantoFue => '¿Cuánto fue?';

  @override
  String get ceroSiFueGratis => 'Escribe 0 si fue gratis o en garantía';

  @override
  String get categoria => 'Categoría';

  @override
  String get tipoDeLavado => 'Tipo de lavado';

  @override
  String get producto => 'Producto';

  @override
  String get aplicadoA => 'Se aplicó a';

  @override
  String get aplicadoCombustible => 'Combustible';

  @override
  String get aplicadoAceite => 'Aceite';

  @override
  String get aplicadoRefrigerante => 'Refrigerante';

  @override
  String get aplicadoOtro => 'Otro';

  @override
  String get cantidadOpcional => 'Cantidad (opcional)';

  @override
  String get odometroOpcional => 'Odómetro (opcional)';

  @override
  String get descripcion => 'Descripción';

  @override
  String get masGasto => 'Más: descripción, fotos, periodo y reembolso';

  @override
  String get esReembolso => 'Es un reembolso';

  @override
  String get esReembolsoDetalle => 'Te devolvieron este dinero: resta';

  @override
  String get esExtraordinario => 'Es un gasto extraordinario';

  @override
  String get esExtraordinarioDetalle => 'No se espera que se repita';

  @override
  String get cubreUnPeriodo => 'Cubre varios meses';

  @override
  String get cubreUnPeriodoDetalle =>
      'Como el SOAT: se reparte en el costo por km, no en lo pagado';

  @override
  String get cubreDesde => 'Desde';

  @override
  String get cubreHasta => 'Hasta';

  @override
  String get periodoAlReves => 'Debe terminar después de empezar';

  @override
  String get mantenimientoDetalle =>
      'Servicio, reparación o revisión, con repuestos y facturas';

  @override
  String get fallaDetalle =>
      'Algo que no va bien, aunque todavía no lo arregles';

  @override
  String get quePasa => '¿Qué le pasa?';

  @override
  String get quePasaAyuda => 'Por ejemplo: se apaga en los semáforos';

  @override
  String get gravedadFalla => '¿Qué tan grave es?';

  @override
  String get gravedadLeve => 'Leve: se puede usar igual';

  @override
  String get gravedadModerada => 'Hay que revisarla pronto';

  @override
  String get gravedadDetiene => 'Así no se puede usar';

  @override
  String get parteDeMoto => 'Parte de la moto (opcional)';

  @override
  String get parteMotor => 'Motor';

  @override
  String get parteCombustible => 'Combustible';

  @override
  String get parteTransmision => 'Transmisión y embrague';

  @override
  String get parteFrenos => 'Frenos';

  @override
  String get parteRuedas => 'Llantas y ruedas';

  @override
  String get parteDireccion => 'Dirección y suspensión';

  @override
  String get parteElectrico => 'Batería y eléctrico';

  @override
  String get parteCarroceria => 'Chasis y carrocería';

  @override
  String get fallaGuardada =>
      'Falla guardada. Queda pendiente hasta que la arregles.';

  @override
  String get fallaPendiente => 'Sin arreglar';

  @override
  String get fallaArreglada => 'Arreglada';

  @override
  String fallaArregladaCon(String que, String fecha) {
    return '$que, $fecha';
  }

  @override
  String get yaSeArreglo => 'Ya se arregló';

  @override
  String get siguePendiente => 'Sigue sin arreglar';

  @override
  String get fallaResuelta => 'Falla arreglada';

  @override
  String get fallaReabierta => 'Vuelve a estar pendiente';

  @override
  String fallasFiltro(int n) {
    return 'Fallas sin arreglar ($n)';
  }

  @override
  String fallasPendientes(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n fallas sin arreglar',
      one: '1 falla sin arreglar',
    );
    return '$_temp0';
  }

  @override
  String get comoSeArreglo => '¿Cómo se arregló?';

  @override
  String get registrarReparacion => 'Registrar la reparación';

  @override
  String get registrarReparacionDetalle =>
      'Lo que se hizo, los repuestos y el costo';

  @override
  String get yaAnotado => 'Un mantenimiento que ya anotaste';

  @override
  String arreglaFalla(String sintoma) {
    return 'Arregla la falla: $sintoma';
  }

  @override
  String porKm(String importe) {
    return '$importe /km';
  }

  @override
  String get grupoCombustible => 'Combustible';

  @override
  String get grupoMantenimiento => 'Mantenimiento';

  @override
  String get grupoOperacion => 'Operación';

  @override
  String get grupoPropiedad => 'SOAT, impuestos, accesorios…';

  @override
  String get rangoMes => 'Mes';

  @override
  String get rangoTrimestre => 'Trimestre';

  @override
  String get rangoAnio => 'Año';

  @override
  String get rangoTodo => 'Todo';

  @override
  String entreFechas(String desde, String hasta) {
    return '$desde a $hasta';
  }

  @override
  String get periodoAnterior => 'Periodo anterior';

  @override
  String get periodoSiguiente => 'Periodo siguiente';

  @override
  String get baseCaja => 'Caja';

  @override
  String get baseCausado => 'Causado';

  @override
  String get baseCajaDetalle => 'Lo que pagaste en esas fechas.';

  @override
  String get baseCausadoDetalle =>
      'Lo que le corresponde a esas fechas: un SOAT se reparte entre los meses que cubre.';

  @override
  String get rodastePoco => 'Rodaste muy poco para calcular el costo por km.';

  @override
  String get faltanLecturas => 'Faltan lecturas del odómetro en estas fechas.';

  @override
  String operativoDe(String total, String distancia, int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n pagos',
      one: '1 pago',
    );
    return '$total en $distancia · $_temp0';
  }

  @override
  String soloMedido(String fechas) {
    return 'Medido de $fechas, donde hay lecturas del odómetro.';
  }

  @override
  String totalOperativo(String total) {
    return 'En total: $total';
  }

  @override
  String sinContar(String que) {
    return 'Sin contar: $que';
  }

  @override
  String get propiedadAparte => 'Tener la moto';

  @override
  String get propiedadAparteDetalle =>
      'Va aparte: no suma en el costo de arriba.';

  @override
  String get queSeCuenta => 'Qué se cuenta';

  @override
  String get recurrentes => 'Recurrentes';

  @override
  String get extraordinarios => 'Extraordinarios';

  @override
  String get compararCon => 'Comparar con';

  @override
  String get contraAnterior => 'El periodo anterior';

  @override
  String get contraAnioPasado => 'Hace un año';

  @override
  String get sinPeriodoAnterior => 'Entonces todavía no anotabas nada.';

  @override
  String mismosDias(String fechas) {
    return 'Los mismos días: $fechas';
  }

  @override
  String noSeCompara(String motivo) {
    return 'No se puede comparar. $motivo';
  }

  @override
  String get casiIgual => 'Casi igual por km';

  @override
  String masPorKm(String pct) {
    return '$pct más por km';
  }

  @override
  String menosPorKm(String pct) {
    return '$pct menos por km';
  }

  @override
  String diferenciaPorKm(String importe) {
    return '$importe por km';
  }

  @override
  String queElAnterior(String delta) {
    return '$delta frente a los mismos días del trimestre anterior';
  }

  @override
  String get noEsTendencia =>
      'Es la diferencia entre dos periodos. Con dos no se puede decir que algo mejora o empeora.';

  @override
  String get costoTotal => 'Costo total de propiedad';

  @override
  String get costoTotalDetalle => 'Lo que perdió de valor más todo lo gastado';

  @override
  String get sinDepreciacion => 'Sin depreciación: solo lo que has anotado';

  @override
  String get conDepreciacion => 'Con lo que perdió de valor';

  @override
  String get faltaPrecioDeCompra =>
      'Falta lo que te costó la moto y lo que vale hoy.';

  @override
  String get faltaValorActual => 'Falta lo que vale la moto hoy.';

  @override
  String get faltaOdometroDeCompra =>
      'Falta el odómetro que marcaba al comprarla, o no cuadra con tus registros.';

  @override
  String get agregarCompra => 'Agregar la compra';

  @override
  String get cambiarCompra => 'Cambiar la compra o el valor';

  @override
  String get loQuePerdio => 'Perdió de valor';

  @override
  String get gastosAnotados => 'Gastos anotados';

  @override
  String get total => 'Total';

  @override
  String rodadoDesde(String fecha) {
    return 'Rodado desde el $fecha';
  }

  @override
  String get compraNoSeSuma =>
      'El precio de compra no se suma aparte: lo que perdió de valor ya es la parte de la compra que gastaste.';

  @override
  String faltanGastosAntes(String fecha) {
    return 'Empezaste a anotar el $fecha: los gastos de antes no están.';
  }

  @override
  String get compraYValor => 'Compra y valor';

  @override
  String get compraYValorResumen => 'Para saber cuánto cuesta tenerla';

  @override
  String get compraYValorDetalle =>
      'Todo es opcional. Sirve para el costo total de propiedad.';

  @override
  String get precioDeCompra => 'Precio de compra';

  @override
  String get precioDeCompraAyuda =>
      'No la anotes también como gasto: se contaría dos veces.';

  @override
  String get fechaDeCompra => 'Fecha de compra';

  @override
  String get odometroDeCompra => 'Odómetro al comprarla';

  @override
  String get odometroDeCompraAyuda => '0 si era nueva';

  @override
  String get valorActual => 'Vale hoy';

  @override
  String get valorActualAyuda =>
      'Lo que crees que te darían por ella. Rodaje no lo estima.';

  @override
  String valorActualDel(String fecha) {
    return 'Vale hoy, según lo que dijiste el $fecha';
  }

  @override
  String get alertas => 'Alertas';

  @override
  String alertasPorRevisar(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n alertas por revisar',
      one: '1 alerta por revisar',
    );
    return '$_temp0';
  }

  @override
  String get nadaFueraDeLoHabitual =>
      'Nada fuera de lo habitual en lo que se puede revisar.';

  @override
  String consumoSeRevisaDesde(int desde, int n) {
    return 'El consumo se revisa desde el tanque válido número $desde; llevas $n.';
  }

  @override
  String get alertasNuevas => 'Por revisar';

  @override
  String get alertasConfirmadas => 'Confirmadas';

  @override
  String alertasAnteriores(int n) {
    return 'Anteriores ($n)';
  }

  @override
  String get queSeRevisa => 'Qué se revisa';

  @override
  String revisaConsumo(int desde) {
    return 'Consumo: cada tanque frente a los 8 anteriores, desde el tanque válido número $desde.';
  }

  @override
  String revisaTendencia(int n) {
    return 'Tendencia del consumo: los últimos $n tanques.';
  }

  @override
  String get revisaPiezas =>
      'Repuestos: si uno dura menos de la mitad de su plan o de lo que duró antes.';

  @override
  String revisaReparaciones(String reciente, String previo) {
    return 'Reparaciones: los últimos $reciente frente a los $previo anteriores.';
  }

  @override
  String get revisaMantenimiento => 'Mantenimientos vencidos según tus planes.';

  @override
  String revisaGasto(int n) {
    return 'Gasto: el último mes completo frente a los anteriores, con al menos $n meses.';
  }

  @override
  String get noEsDiagnostico =>
      'Es una diferencia estadística, no un diagnóstico.';

  @override
  String detectadaEl(String fecha) {
    return 'detectada el $fecha';
  }

  @override
  String get alertaNoEsta => 'Esta alerta ya no está.';

  @override
  String get nivelInformativo => 'Para tener en cuenta';

  @override
  String get nivelAdvertencia => 'Advertencia';

  @override
  String get nivelPrioritaria => 'Atención prioritaria';

  @override
  String get estadoNueva => 'Por revisar';

  @override
  String get estadoConfirmada => 'Es real';

  @override
  String get estadoConfirmadaPasada => 'Es real; ya no se cumple';

  @override
  String get estadoDescartada => 'Descartada';

  @override
  String estadoDescartadaPor(String razon) {
    return 'Descartada: $razon';
  }

  @override
  String get estadoResuelta => 'Resuelta';

  @override
  String get estadoObsoleta => 'Ya no se cumple';

  @override
  String get razonTrafico => 'Tráfico';

  @override
  String get razonTerreno => 'Montaña o destapado';

  @override
  String get razonClima => 'Clima';

  @override
  String get razonCarga => 'Carga o parrillero';

  @override
  String get razonRegistroErrado => 'Un registro está mal';

  @override
  String get razonOtra => 'Otra razón';

  @override
  String get alertaPico => 'Consumo por encima de lo habitual';

  @override
  String get alertaTendencia => 'El consumo viene subiendo';

  @override
  String alertaPieza(String pieza) {
    return '$pieza dura menos de lo esperado';
  }

  @override
  String get alertaCorrectivos => 'Más reparaciones que antes';

  @override
  String alertaOmitido(String trabajo) {
    return 'Vencido: $trabajo';
  }

  @override
  String alertaGasto(String mes) {
    return 'Gastaste más que de costumbre en $mes';
  }

  @override
  String detectadoPico(String observado, String habitual, String pct) {
    return 'El último tanque rindió $observado km/gal; lo habitual en tu moto son $habitual. Gasta un $pct más por km.';
  }

  @override
  String tanquesSeguidos(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Pasó en $n tanques seguidos.',
      one: 'Pasó en un tanque.',
    );
    return '$_temp0';
  }

  @override
  String comparadoConTanques(int n) {
    return 'Comparado con tus $n tanques anteriores.';
  }

  @override
  String detectadoTendencia(int n, String pct) {
    return 'En tus últimos $n tanques el consumo subió de forma sostenida, cerca de un $pct en total.';
  }

  @override
  String porAzar(String p) {
    return 'Si nada hubiera cambiado, algo así saldría por azar un $p de las veces.';
  }

  @override
  String detectadoPieza(String duracion, String esperada) {
    return 'La última duró $duracion; se esperaban unos $esperada.';
  }

  @override
  String vecesSeguidas(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Pasó $n veces seguidas.',
      one: 'Pasó una vez.',
    );
    return '$_temp0';
  }

  @override
  String detectadoCorrectivos(
    int recientes,
    String kmRecientes,
    int previos,
    String kmPrevios,
  ) {
    return '$recientes reparaciones en los últimos $kmRecientes; antes, $previos en $kmPrevios.';
  }

  @override
  String detectadoOmitido(String pct) {
    return 'Se pasó un $pct de su intervalo.';
  }

  @override
  String pasadoKm(String km) {
    return 'Lleva $km de más.';
  }

  @override
  String pasadoDias(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Lleva $n días de más.',
      one: 'Lleva 1 día de más.',
    );
    return '$_temp0';
  }

  @override
  String detectadoGasto(
    String mes,
    String importe,
    String habitual,
    String pct,
  ) {
    return 'En $mes lo recurrente sumó $importe, un $pct más que lo habitual ($habitual).';
  }

  @override
  String comparadoConMeses(int n) {
    return 'Comparado con $n meses anteriores, en costo causado y sin extraordinarios.';
  }

  @override
  String get queSeDetecto => 'Qué se detectó';

  @override
  String get registrosDeLaAlerta => 'Registros';

  @override
  String comparadoConRegistros(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Comparado con $n registros',
      one: 'Comparado con 1 registro',
    );
    return '$_temp0';
  }

  @override
  String get causasPosibles => 'Causas posibles';

  @override
  String get causasSinOrden =>
      'Sin orden de probabilidad: no hay datos para estimarla.';

  @override
  String get queInspeccionar => 'Qué inspeccionar';

  @override
  String get queHacer => 'Qué hacer';

  @override
  String get esReal => 'Es real';

  @override
  String get hayUnaRazon => 'Hay una razón';

  @override
  String get listo => 'Listo';

  @override
  String get cualRazon => '¿Qué lo explica?';

  @override
  String get causaPresion => 'Llantas con poca presión';

  @override
  String get causaFiltroAire => 'Filtro de aire sucio';

  @override
  String get causaFreno => 'Un freno que roza';

  @override
  String get causaCadena => 'Cadena seca o muy tensa';

  @override
  String get causaBujia => 'Bujía gastada';

  @override
  String get causaMezcla => 'Mezcla o inyección desajustada';

  @override
  String get causaTrafico => 'Tráfico, clima o carga';

  @override
  String get causaDeFondo => 'Una causa de fondo sin resolver';

  @override
  String get causaCalidad => 'La calidad del repuesto';

  @override
  String get causaInstalacion => 'La instalación o el ajuste';

  @override
  String get causaCondiciones => 'Las condiciones de uso';

  @override
  String get causaDesgaste => 'Desgaste general';

  @override
  String get causaPreventivo => 'Poco mantenimiento preventivo';

  @override
  String get causaUso => 'Un uso más exigente';

  @override
  String get componenteLlantas => 'Llantas';

  @override
  String get componenteFiltroAire => 'Filtro de aire';

  @override
  String get componenteFrenos => 'Frenos';

  @override
  String get componenteCadena => 'Cadena';

  @override
  String get componenteBujia => 'Bujía';

  @override
  String get hacerPresion => 'Mide la presión de las llantas en frío.';

  @override
  String get hacerFiltroAire => 'Revisa el filtro de aire.';

  @override
  String get hacerRueda => 'Levanta cada rueda y gírala: debe girar libre.';

  @override
  String get hacerRegistros => 'Revisa que los registros estén bien.';

  @override
  String get hacerSistema => 'Revisa todo el sistema, no solo la pieza.';

  @override
  String get hacerMarca =>
      'Compara la marca y la referencia con las anteriores.';

  @override
  String get hacerRevision => 'Haz una revisión general.';

  @override
  String get hacerPlanes => 'Revisa tus planes de mantenimiento.';

  @override
  String get hacerProgramar => 'Programa el mantenimiento.';

  @override
  String get hacerRegistrar => 'Si ya lo hiciste, regístralo.';

  @override
  String get hacerGastos => 'Revisa los gastos del mes.';

  @override
  String get consejos => 'Consejos';

  @override
  String get consejosResumen => 'Según la ficha de la moto y cómo la usas';

  @override
  String get comoLaUsas => '¿Cómo usas la moto?';

  @override
  String get faltaFichaConsejos =>
      'Completa la transmisión y la alimentación en la ficha para ver los consejos que le aplican.';

  @override
  String get mandaElManual =>
      'Son consejos generales. Si el manual de tu moto dice otra cosa, manda el manual.';

  @override
  String get verConsejo => 'Ver el consejo';

  @override
  String get usoCiudad => 'Ciudad';

  @override
  String get usoCarretera => 'Carretera';

  @override
  String get usoDestapado => 'Destapado';

  @override
  String get usoLluvia => 'Lluvia';

  @override
  String get usoCosta => 'Costa';

  @override
  String get usoCarga => 'Con carga o parrillero';

  @override
  String get usoPocoUso => 'Pasa días quieta';

  @override
  String get porQueGeneral => 'Para todas las motos';

  @override
  String porQueTransmision(String transmision) {
    return 'Porque tu moto tiene $transmision';
  }

  @override
  String porQueAlimentacion(String alimentacion) {
    return 'Porque tu moto tiene $alimentacion';
  }

  @override
  String porQueUso(String usos) {
    return 'Porque la usas: $usos';
  }

  @override
  String get consejoPresion => 'Presión de las llantas';

  @override
  String get consejoPresionTexto =>
      'Mídela en frío, antes de rodar, y compárala con la del manual o la etiqueta de la moto. Con poca presión la moto gasta más, frena peor y la llanta se gasta por los bordes.';

  @override
  String get consejoRuedaLibre => 'Una rueda que no gira libre';

  @override
  String get consejoRuedaLibreTexto =>
      'Con la moto en el soporte, levanta cada rueda y gírala con la mano. Si se frena sola, puede ser un freno que roza o un rodamiento: hace gastar más y calienta el freno.';

  @override
  String get consejoFiltroAire => 'Filtro de aire';

  @override
  String get consejoFiltroAireTexto =>
      'Un filtro sucio ahoga el motor y sube el consumo. Revísalo cuando lo indique el manual, y más seguido si ruedas con polvo.';

  @override
  String get consejoLlenado => 'Llenar siempre igual';

  @override
  String get consejoLlenadoTexto =>
      'Llena el tanque hasta el mismo punto cada vez y anota el odómetro: así el consumo que calcula Rodaje se acerca más al real.';

  @override
  String get consejoCadenaLubricar => 'Lubricar la cadena';

  @override
  String get consejoCadenaLubricarTexto =>
      'Lubrícala limpia y tibia, después de rodar o de lavarla, y quita el exceso para que no recoja tierra. Una cadena seca se estira y gasta los piñones.';

  @override
  String get consejoCadenaHolgura => 'Holgura de la cadena';

  @override
  String get consejoCadenaHolguraTexto =>
      'Mide la holgura como indica el manual. Muy tensa castiga los rodamientos y los piñones; muy floja puede saltarse. Al ajustarla, revisa que la rueda quede alineada.';

  @override
  String get consejoCadenaBarro => 'Cadena con barro o lluvia';

  @override
  String get consejoCadenaBarroTexto =>
      'El agua y el barro le quitan el lubricante. Después de rodar así, límpiala y vuelve a lubricarla.';

  @override
  String get consejoCorrea => 'Correa de transmisión';

  @override
  String get consejoCorreaTexto =>
      'Revisa su tensión y que no tenga grietas ni dientes dañados cuando lo indique el manual. Una piedra atrapada puede cortarla.';

  @override
  String get consejoCardan => 'Cardán';

  @override
  String get consejoCardanTexto =>
      'No lleva cadena que lubricar, pero su aceite tiene su propio cambio en el manual. Una fuga o un ruido nuevo al acelerar merecen revisión.';

  @override
  String get consejoVariador => 'Variador';

  @override
  String get consejoVariadorTexto =>
      'La correa y los rodillos del variador se gastan con el uso. Revísalos cuando lo indique el manual, o antes si la moto patina, vibra al arrancar o acelera menos.';

  @override
  String get consejoCarburadorQuieta => 'Carburador y moto quieta';

  @override
  String get consejoCarburadorQuietaTexto =>
      'El combustible que se queda en el carburador se daña con el tiempo y tapa sus conductos. Usa la moto con regularidad, o sigue lo que dice el manual para guardarla.';

  @override
  String get consejoBateriaQuieta => 'Batería y moto quieta';

  @override
  String get consejoBateriaQuietaTexto =>
      'Quieta, la batería se descarga sola. Enciende y rueda la moto con regularidad, o usa un cargador de mantenimiento.';

  @override
  String get consejoCarga => 'Con carga o parrillero';

  @override
  String get consejoCargaTexto =>
      'El manual suele dar otra presión de llantas para ir cargado; úsala. Si la suspensión trasera se puede ajustar, ajústala también.';

  @override
  String get consejoLluvia => 'Con lluvia';

  @override
  String get consejoLluviaTexto =>
      'Frena antes y con más suavidad, y cuidado con las líneas pintadas y las tapas. Después, limpia el barro de frenos y cadena.';

  @override
  String get consejoCosta => 'Cerca del mar';

  @override
  String get consejoCostaTexto =>
      'El aire salino oxida. Lava la moto con agua dulce con frecuencia y protege las partes metálicas expuestas.';

  @override
  String get consejoCiudadEmbrague => 'Embrague en la ciudad';

  @override
  String get consejoCiudadEmbragueTexto =>
      'En el tráfico el embrague trabaja mucho. Revisa el juego de la palanca como indica el manual; si patina, no lo dejes pasar.';

  @override
  String get consejoViaje => 'Antes de un viaje';

  @override
  String get consejoViajeTexto =>
      'Revisa llantas, frenos, luces, aceite y la cadena o la correa. Lleva lo básico para una llanta pinchada.';

  @override
  String get consejoDestapado => 'En destapado';

  @override
  String get consejoDestapadoTexto =>
      'Las vibraciones aflojan tornillos y rayos. Revisa la tornillería con más frecuencia, y el filtro de aire si hay polvo.';

  @override
  String get tipoIntervencion => 'Tipo';

  @override
  String get tipoPreventivo => 'Preventivo: para que no falle';

  @override
  String get tipoCorrectivo => 'Correctivo: para arreglar algo';

  @override
  String get tipoRevisionGeneral => 'Revisión general';

  @override
  String get accionRevisar => 'Revisar';

  @override
  String get accionLimpiar => 'Limpiar';

  @override
  String get accionAjustar => 'Ajustar';

  @override
  String get accionLubricar => 'Lubricar';

  @override
  String get accionCambiar => 'Cambiar';

  @override
  String get odometroParaPlanes =>
      'Sin él no se puede calcular cuándo toca la próxima por kilómetros.';

  @override
  String get queSeHizo => 'Qué se hizo';

  @override
  String get agregarTrabajo => 'Agregar trabajo';

  @override
  String get buscarTrabajo => 'Buscar';

  @override
  String crearTrabajo(String nombre) {
    return 'Crear «$nombre»';
  }

  @override
  String queSeLeHace(String nombre) {
    return '$nombre: ¿qué se le hace?';
  }

  @override
  String get trabajosDeLaMoto => 'Mantenimientos que aplican';

  @override
  String get trabajosDeLaMotoDetalle => 'Oculta los que tu moto no lleva';

  @override
  String get trabajosDeLaMotoAyuda =>
      'Apaga los que tu moto no lleva para que no aparezcan al registrar un mantenimiento o un plan. Lo que ya anotaste se conserva.';

  @override
  String get trabajosOcultos => 'No aplican a esta moto';

  @override
  String trabajosOcultosN(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n ocultos porque no aplican',
      one: '1 oculto porque no aplica',
    );
    return '$_temp0';
  }

  @override
  String get ocultoPorFicha => 'Tu moto no lo lleva, según su ficha';

  @override
  String get ocultoPorTi => 'Lo ocultaste';

  @override
  String get faltaQueSeHizo =>
      'Agrega un trabajo, un repuesto o una descripción';

  @override
  String get anotarHallazgo => 'Toca para anotar qué se encontró';

  @override
  String get queSeEncontro => 'Qué se encontró';

  @override
  String get queSeEncontroAyuda => 'Por ejemplo: pastillas al 30 %';

  @override
  String quitar(String que) {
    return 'Quitar $que';
  }

  @override
  String get repuesto => 'Repuesto';

  @override
  String get repuestos => 'Repuestos';

  @override
  String get agregarRepuesto => 'Agregar repuesto';

  @override
  String get nombreRepuesto => 'Nombre del repuesto';

  @override
  String get costoOpcional => 'Costo (opcional)';

  @override
  String get costoRepuestoAyuda => 'El total de este repuesto, no por unidad.';

  @override
  String get cuentaComo => 'Cuenta como';

  @override
  String get claseRepuesto => 'Repuesto';

  @override
  String get claseLubricante => 'Aceite o lubricante';

  @override
  String get claseLlanta => 'Llanta';

  @override
  String get unidad => 'Unidad';

  @override
  String get unidadUnidades => 'unidades';

  @override
  String get marcaOpcional => 'Marca del repuesto (opcional)';

  @override
  String get referenciaOpcional => 'Referencia (opcional)';

  @override
  String get ladoOpcional => 'Lado (opcional)';

  @override
  String get ladoNoAplica => 'No aplica';

  @override
  String get ladoDelantero => 'Delantero';

  @override
  String get ladoTrasero => 'Trasero';

  @override
  String get ladoIzquierdo => 'Izquierdo';

  @override
  String get ladoDerecho => 'Derecho';

  @override
  String get manoDeObra => 'Mano de obra';

  @override
  String get manoDeObraAyuda =>
      'Si no tienes el desglose, escribe aquí el total.';

  @override
  String totalTaller(String total) {
    return 'Total: $total';
  }

  @override
  String get fotos => 'Fotos';

  @override
  String get fotosDetalle =>
      'Del recibo, la factura o la moto. Se guardan sin la ubicación ni los datos del teléfono.';

  @override
  String get tomarFoto => 'Tomar foto';

  @override
  String get elegirFotos => 'Elegir fotos';

  @override
  String get quitarFoto => 'Quitar foto';

  @override
  String fotoN(int n) {
    return 'Foto $n';
  }

  @override
  String get fotoPerdida => 'Esta foto no está en el teléfono';

  @override
  String get fotoNoAdmitida =>
      'Ese formato no se puede limpiar de datos personales. Usa una foto JPEG o PNG.';

  @override
  String get fotoFallida => 'No se pudo agregar la foto.';

  @override
  String get masTaller => 'Taller y notas';

  @override
  String get taller => 'Taller';

  @override
  String get mecanico => 'Mecánico';

  @override
  String get mecanicoAyuda =>
      'Dato personal: no sale en los informes salvo que lo pidas.';

  @override
  String get planes => 'Planes de mantenimiento';

  @override
  String get planesDetalle => 'Qué toca, cuándo y cada cuánto';

  @override
  String get planesVacio =>
      'Aquí verás qué le toca a tu moto. Agrega cada cuánto se hace algo: el manual lo dice. Rodaje no inventa intervalos.';

  @override
  String get nuevoPlan => 'Nuevo plan';

  @override
  String get corregirPlan => 'Corregir plan';

  @override
  String get planGuardado => 'Plan guardado';

  @override
  String get planQuitado => 'Plan quitado';

  @override
  String get quitarPlan => 'Quitar plan';

  @override
  String get estadoVencido => 'Vencido';

  @override
  String get estadoProximo => 'Próximo';

  @override
  String get estadoPendiente => 'Pendiente';

  @override
  String get estadoSinBase => 'Sin base';

  @override
  String get sinBaseDetalle => 'Falta saber cuándo se hizo por última vez';

  @override
  String get cuandoFueLaUltima => '¿Cuándo fue la última?';

  @override
  String get yaLoHice => 'Ya lo hice';

  @override
  String vencidoHace(String cuanto) {
    return 'Vencido hace $cuanto';
  }

  @override
  String get yTambien => ' y ';

  @override
  String faltan(String cuanto) {
    return 'Faltan $cuanto';
  }

  @override
  String venceEl(String fecha) {
    return 'Vence el $fecha';
  }

  @override
  String haciaEl(String fecha) {
    return 'Hacia el $fecha, a tu ritmo';
  }

  @override
  String cada(String intervalo) {
    return 'Cada $intervalo';
  }

  @override
  String cadaLoPrimero(String km, String tiempo) {
    return 'Cada $km o $tiempo, lo primero que ocurra';
  }

  @override
  String cadaAmbos(String km, String tiempo) {
    return 'Cada $km y $tiempo, cuando se cumplan los dos';
  }

  @override
  String nDias(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n días',
      one: '1 día',
    );
    return '$_temp0';
  }

  @override
  String nSemanas(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n semanas',
      one: '1 semana',
    );
    return '$_temp0';
  }

  @override
  String nMeses(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n meses',
      one: '1 mes',
    );
    return '$_temp0';
  }

  @override
  String nAnios(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n años',
      one: '1 año',
    );
    return '$_temp0';
  }

  @override
  String get queToca => 'Qué se hace';

  @override
  String get planRepetido => 'Ya hay un plan para esto';

  @override
  String get cadaCuanto => 'Cada cuánto';

  @override
  String get cadaCuantoDetalle => 'Por kilómetros, por tiempo o ambos.';

  @override
  String get porKilometros => 'Por kilómetros';

  @override
  String get porTiempo => 'Por tiempo';

  @override
  String get unidadDeTiempo => 'Unidad de tiempo';

  @override
  String get unidadDias => 'Días';

  @override
  String get unidadSemanas => 'Semanas';

  @override
  String get unidadMeses => 'Meses';

  @override
  String get unidadAnios => 'Años';

  @override
  String get numeroEntero => 'Escribe un número entero';

  @override
  String get faltaIntervalo => 'Escribe los kilómetros, el tiempo o ambos';

  @override
  String get cuandoVence => 'Cuándo vence';

  @override
  String get conLoPrimero => 'Con lo primero que se cumpla';

  @override
  String get conAmbos => 'Cuando se cumplan los dos';

  @override
  String get loDiceElManual => 'Lo dice el manual';

  @override
  String get loDiceElManualDetalle => 'Si no, queda como un intervalo tuyo';

  @override
  String get paginaDelManual => 'Página o sección del manual';

  @override
  String get ultimaDetalle =>
      'Si no lo sabes, déjalo vacío: contará desde la próxima vez que lo registres.';

  @override
  String ultimaRegistrada(String cuando) {
    return 'La última registrada es del $cuando. Cuenta la más reciente.';
  }

  @override
  String get fechaOpcional => 'Fecha (opcional)';

  @override
  String get quitarFecha => 'Quitar la fecha';

  @override
  String get baseNoCuadra => 'No cuadra con las demás lecturas de esa fecha';

  @override
  String get proximoMantenimiento => 'Próximo mantenimiento';

  @override
  String get sinPlanes =>
      'Agrega cada cuánto se cambia el aceite, se lubrica la cadena…';

  @override
  String yOtros(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Y $n más por atender',
      one: 'Y 1 más por atender',
    );
    return '$_temp0';
  }

  @override
  String avisoMantenimiento(String moto) {
    return '$moto: mantenimiento';
  }

  @override
  String avisoSeAcerca(String que) {
    return 'Se acerca: $que';
  }

  @override
  String avisoToca(String que) {
    return 'Ya toca: $que';
  }

  @override
  String avisoVencido(String que) {
    return 'Vencido: $que';
  }

  @override
  String avisoLectura(String moto) {
    return '¿Cuánto marca $moto?';
  }

  @override
  String get avisoLecturaDetalle =>
      'Hace días que no anotas el odómetro. Sin él no se sabe si algún mantenimiento ya venció.';

  @override
  String get avisos => 'Avisos';

  @override
  String get avisosDetalle => 'Qué recordar y cómo';

  @override
  String get canalDeAvisos => 'Recordatorios';

  @override
  String get avisosEnTelefono => 'Avisar con notificaciones';

  @override
  String get avisosEnTelefonoDetalle =>
      'Llegan hacia las 9 de la mañana aunque la app esté cerrada. Salen de este teléfono, sin Internet.';

  @override
  String get avisosBloqueados =>
      'Android los tiene bloqueados. Actívalos en Ajustes → Aplicaciones → Rodaje → Notificaciones.';

  @override
  String get recordarRespaldo => 'Recordar el respaldo';

  @override
  String get cadaNunca => 'Nunca';

  @override
  String get cadaSemana => 'Cada semana';

  @override
  String get cadaMes => 'Cada mes';

  @override
  String get cadaTrimestre => 'Cada 3 meses';

  @override
  String get recordarRespaldoDetalle =>
      'Solo si hay algo nuevo que guardar. También lo verás en Inicio.';

  @override
  String ultimoRespaldo(String fecha) {
    return 'Último respaldo: $fecha';
  }

  @override
  String get sinRespaldo => 'Todavía no has guardado un respaldo';

  @override
  String get avisoRespaldo => 'Haz un respaldo de tu moto';

  @override
  String get avisoRespaldoDetalle =>
      'Hay registros que solo están en este teléfono. Si se pierde, se pierden con él.';

  @override
  String respaldoHace(int dias) {
    String _temp0 = intl.Intl.pluralLogic(
      dias,
      locale: localeName,
      other: 'Tu último respaldo es de hace $dias días',
      one: 'Tu último respaldo es de ayer',
    );
    return '$_temp0';
  }

  @override
  String get respaldo => 'Respaldo';

  @override
  String get respaldoDetalle => 'Guardar o recuperar toda tu información';

  @override
  String get crearRespaldo => 'Crear respaldo';

  @override
  String get crearRespaldoDetalle =>
      'Un archivo con todas tus motos y registros. Guárdalo fuera de este teléfono.';

  @override
  String get contrasena => 'Contraseña';

  @override
  String get contrasenaAyuda =>
      'Al menos 8 caracteres. Rodaje no la guarda: si la olvidas, el respaldo no se puede abrir.';

  @override
  String get repiteContrasena => 'Repite la contraseña';

  @override
  String get contrasenaCorta => 'Usa al menos 8 caracteres';

  @override
  String get contrasenaDistinta => 'Las contraseñas no coinciden';

  @override
  String get mostrarContrasena => 'Mostrar la contraseña';

  @override
  String get ocultarContrasena => 'Ocultar la contraseña';

  @override
  String get sinCifrar => 'Sin contraseña';

  @override
  String get sinCifrarDetalle => 'Cualquiera que tenga el archivo podrá leerlo';

  @override
  String get sinCifrarPregunta => '¿Crear un respaldo sin contraseña?';

  @override
  String get sinCifrarAviso =>
      'Incluye notas, estaciones y todos tus gastos, a la vista de quien tenga el archivo.';

  @override
  String get crearSinCifrar => 'Crear sin contraseña';

  @override
  String get respaldoGuardado => 'Respaldo comprobado y guardado';

  @override
  String get venderOCompartir => 'Vender o compartir';

  @override
  String get informeDeVenta => 'Informe de venta';

  @override
  String get informeDeVentaResumen =>
      'Un PDF con lo que elijas compartir de la moto';

  @override
  String get informeTitulo => 'Informe de la moto';

  @override
  String get informeIncluir => 'Incluir';

  @override
  String get resumenGeneral => 'Marca, modelo, año y kilometraje';

  @override
  String resumenMantenimiento(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n mantenimientos',
      one: '1 mantenimiento',
      zero: 'Sin mantenimientos anotados',
    );
    return '$_temp0';
  }

  @override
  String get resumenConsumo =>
      'Promedio en km/galón, tanques válidos, periodo y autonomía';

  @override
  String get resumenConsumoSinMuestra =>
      'Todavía no hay una muestra suficiente: el PDF lo dirá sin dar una cifra.';

  @override
  String get incluirTablaTanqueadas => 'Incluir la tabla de tanqueadas';

  @override
  String get incluirTablaTanqueadasDetalle =>
      'Fecha, km, cantidad y si llenaste el tanque. Sin estación, precio ni notas.';

  @override
  String get resumenFinanciero => 'Lo pagado cada año y en total, por grupo';

  @override
  String resumenPendientes(int fallas, int planes) {
    return 'Fallas sin arreglar: $fallas. Mantenimientos vencidos: $planes.';
  }

  @override
  String resumenFotos(int elegidas, int total) {
    return '$elegidas de $total elegidas';
  }

  @override
  String get sinFotosGuardadas => 'No hay fotos en los registros de esta moto.';

  @override
  String get seOmitira => 'El PDF dirá que omitiste esta sección.';

  @override
  String get valoracionNoIncluida =>
      'El PDF solo dirá que no incluye valoración.';

  @override
  String valoracionBloqueada(String motivo) {
    return 'No se puede incluir todavía. $motivo';
  }

  @override
  String avisoRangoCompleto(String rango) {
    return 'El comprador verá el rango completo: $rango.';
  }

  @override
  String get avisoDescripciones =>
      'La descripción de cada mantenimiento es texto libre y se comparte tal como la escribiste. Revisa que no diga nada privado.';

  @override
  String get avisoSintomas =>
      'El síntoma de cada falla es texto libre y se comparte tal como lo escribiste. Revisa que no diga nada privado.';

  @override
  String get avisoObservaciones =>
      'Lo que anotaste que se encontró en los trabajos no sale. El PDF dirá que hay observaciones que no se muestran, sin decir cuáles.';

  @override
  String get esFactura => 'Es una factura';

  @override
  String get esFacturaDetalle =>
      'En el PDF va sola y a todo el ancho, para que se pueda leer.';

  @override
  String get avisoFotos =>
      'Las fotos, sobre todo las facturas, pueden mostrar la placa, tu nombre, el taller o una dirección. Revisa cada una antes de compartirla.';

  @override
  String get elegirTodas => 'Elegir todas';

  @override
  String get quitarTodas => 'Quitar todas';

  @override
  String get ocultoPorPrivacidad => 'Oculto por privacidad';

  @override
  String get placaYVin => 'Placa y VIN';

  @override
  String get estacionesYDirecciones =>
      'Estaciones, talleres, mecánicos y direcciones';

  @override
  String get nuncaEnInforme =>
      'El informe no los incluye, pero una foto o un texto tuyo puede mostrarlos.';

  @override
  String get incluirNotasMantenimiento =>
      'Incluir las notas de los mantenimientos';

  @override
  String get notasSoloSiIncluyes => 'Son privadas: solo van si las incluyes.';

  @override
  String get informeAvisoPie =>
      'El PDF aclara que los datos los anotaste tú y que nadie más los verificó.';

  @override
  String get exportarPdf => 'Exportar PDF';

  @override
  String get compartir => 'Compartir';

  @override
  String get noSeCompartio =>
      'No se pudo abrir el menú para compartir. Puedes guardar el archivo.';

  @override
  String get preparandoInforme => 'Preparando el informe…';

  @override
  String get informeNoSePreparo => 'No se pudo preparar el informe.';

  @override
  String get vistaPreviaExacta => 'Esto es exactamente lo que se comparte.';

  @override
  String informeGenerado(String fecha) {
    return 'Generado con Rodaje el $fecha.';
  }

  @override
  String get informeDeclarado =>
      'Los datos fueron anotados por el propietario y no están verificados por terceros.';

  @override
  String get informeNoIncluyeNunca =>
      'Por privacidad no se incluyen los datos anotados como placa, VIN, estaciones, talleres, mecánicos ni direcciones.';

  @override
  String get informeSinNotas => 'Tampoco las notas del propietario.';

  @override
  String get informeTextoLibre =>
      'Las descripciones y los demás textos del propietario salen tal como los escribió y pueden mencionar esos datos.';

  @override
  String get informeConFotos =>
      'Esa exclusión cubre los datos escritos, no el contenido de las imágenes: una foto o una factura puede mostrarlos.';

  @override
  String get informeSinValoracion => 'Este informe no incluye valoración.';

  @override
  String informeOmitidas(String secciones) {
    return 'El propietario no incluyó: $secciones.';
  }

  @override
  String get seccionOmitida => 'El propietario omitió esta sección.';

  @override
  String get seccionGeneral => 'Información general';

  @override
  String get seccionMantenimiento => 'Historial de mantenimiento';

  @override
  String get seccionConsumo => 'Consumo';

  @override
  String get seccionFinanciero => 'Historial financiero';

  @override
  String get seccionPendientes => 'Reparaciones pendientes';

  @override
  String get seccionValoracion => 'Valoración';

  @override
  String get seccionFotos => 'Fotos y facturas';

  @override
  String get informeResumen => 'Resumen';

  @override
  String get filaPeriodo => 'Periodo registrado';

  @override
  String get filaUltimoMantenimiento => 'Último mantenimiento';

  @override
  String get sinDatosAnotados => 'No hay datos anotados';

  @override
  String get sinPlanesAnotados => 'Sin planes anotados';

  @override
  String resumenVencidos(int n, int m) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n vencidos',
      one: '1 vencido',
    );
    String _temp1 = intl.Intl.pluralLogic(
      m,
      locale: localeName,
      other: 'de $m planes faltan datos',
      one: 'de 1 plan faltan datos',
    );
    return '$_temp0; $_temp1';
  }

  @override
  String vencidosSinBase(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'De $n planes faltan datos',
      one: 'De 1 plan faltan datos',
    );
    return '$_temp0';
  }

  @override
  String distanciaLeida(String km, String fecha) {
    return '$km · última lectura: $fecha';
  }

  @override
  String desdeConKm(String fecha, String km) {
    return '$fecha, con $km';
  }

  @override
  String get filaMarcaModelo => 'Marca y modelo';

  @override
  String get filaAnio => 'Año';

  @override
  String get filaCilindraje => 'Cilindraje';

  @override
  String get filaTransmision => 'Transmisión final';

  @override
  String get filaAlimentacion => 'Alimentación';

  @override
  String get filaDistancia => 'Distancia recorrida';

  @override
  String get filaTablero => 'Marca el tablero';

  @override
  String get filaTableros => 'Tableros usados';

  @override
  String get filaDesde => 'Registros desde';

  @override
  String get filaRegistros => 'Registros anotados';

  @override
  String get filaMantenimientos => 'Mantenimientos anotados';

  @override
  String get distanciaConTableros =>
      'La distancia recorrida suma lo que marcaron los tableros anteriores.';

  @override
  String get sinMantenimientos => 'No hay mantenimientos anotados.';

  @override
  String get colKm => 'Km';

  @override
  String get colQueSeHizo => 'Qué se hizo';

  @override
  String get informePreventivo => 'Preventivo';

  @override
  String get informeCorrectivo => 'Correctivo';

  @override
  String referenciaDe(String referencia) {
    return 'ref. $referencia';
  }

  @override
  String get unaUnidad => '1 unidad';

  @override
  String get posicionAdelante => 'adelante';

  @override
  String get posicionAtras => 'atrás';

  @override
  String get informeObservaciones =>
      'El propietario anotó observaciones en algunos trabajos que no se muestran en este informe.';

  @override
  String get informeSinTanqueadas => 'No hay tanqueadas anotadas.';

  @override
  String get informeSinMuestra =>
      'Muestra insuficiente: todavía no hay un tanque completo que sirva de medida, así que no se da una cifra.';

  @override
  String get filaTanquesValidos => 'Tanques válidos';

  @override
  String get filaPeriodoMedido => 'Periodo medido';

  @override
  String get filaCalidad => 'Calidad del cálculo';

  @override
  String calidadDelPeriodo(String calidad) {
    return '$calidad para el periodo medido';
  }

  @override
  String consumoMedidoHasta(String fecha, String km) {
    return 'Medido hasta el $fecha, a los $km. No hay mediciones posteriores.';
  }

  @override
  String consumoInformeDespues(String dias) {
    return 'El informe se generó $dias días después.';
  }

  @override
  String get filaAutonomia => 'Autonomía estimada';

  @override
  String get informeConsumoDetalle =>
      'Solo cuentan los tanques medidos entre dos llenados completos con odómetro, sin datos dudosos.';

  @override
  String get informeTanqueadas => 'Tanqueadas';

  @override
  String get colTanqueLleno => 'Tanque lleno';

  @override
  String get informeSinTablaTanqueadas =>
      'El propietario no incluyó la tabla de tanqueadas.';

  @override
  String get informeSinFallas => 'No hay fallas sin arreglar anotadas.';

  @override
  String get informeSinPlanes =>
      'No hay planes de mantenimiento anotados: no se puede saber si alguno está vencido.';

  @override
  String get informeNadaVencido =>
      'Ningún mantenimiento planeado está vencido.';

  @override
  String informePlanesSinBase(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n planes no tienen datos suficientes para saber si vencieron.',
      one: '1 plan no tiene datos suficientes para saber si venció.',
    );
    return '$_temp0';
  }

  @override
  String get informeSinFotos => 'No hay fotos anotadas.';

  @override
  String get informeFallas => 'Fallas sin arreglar';

  @override
  String get planesVencidos => 'Mantenimientos vencidos';

  @override
  String informeVencidoHace(String cuanto) {
    return 'vencido hace $cuanto';
  }

  @override
  String diasN(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n días',
      one: '1 día',
    );
    return '$_temp0';
  }

  @override
  String get financieroDetalle => 'Lo pagado cada año, en la fecha del pago.';

  @override
  String get colAnio => 'Año';

  @override
  String anunciosEntre(int n, String desde, String hasta) {
    return 'Según $n anuncios vistos entre el $desde y el $hasta.';
  }

  @override
  String informeAjustadoPorKm(String km) {
    return 'Cada precio se llevó a los $km de esta moto.';
  }

  @override
  String get informeConAjustes => 'Con los ajustes del propietario';

  @override
  String informeInvertidoDetalle(String fecha) {
    return 'Lo que el propietario anotó como pagado desde que empezó a anotar, el $fecha. Es aparte del valor comercial: lo invertido no sube el precio por sí solo.';
  }

  @override
  String get gastoSinAnotar => 'Sin anotar';

  @override
  String get informeSinCompra => 'No incluye lo que pagó al comprarla.';

  @override
  String fotoDe(String tipo, String fecha) {
    return '$tipo del $fecha';
  }

  @override
  String facturaDe(String tipo, String fecha) {
    return 'Factura: $tipo del $fecha';
  }

  @override
  String get fotoIlegible => 'Esta foto no se pudo incluir.';

  @override
  String paginaDe(int n, int total) {
    return 'Página $n de $total';
  }

  @override
  String get cifrado => 'Cifrado de los datos';

  @override
  String get cifradoActivado =>
      'Activado: tus registros y fotos están cifrados en este teléfono';

  @override
  String get cifradoDesactivado => 'Desactivado';

  @override
  String get cifradoExplicacion =>
      'Cifra tus registros y fotos en este teléfono con una clave que se guarda en el almacén seguro de Android. No tienes que recordar ninguna contraseña.';

  @override
  String get cifrarLaBase => 'Cifrar mis registros y fotos';

  @override
  String get cifradoFotos =>
      'Las fotos también se cifran, después de quitarles la ubicación y los datos de la cámara.';

  @override
  String get cifradoPerderClave =>
      'Si el teléfono pierde la clave, por ejemplo al restablecerlo, los registros y fotos cifrados no se pueden abrir. Guarda un respaldo con contraseña.';

  @override
  String get cifradoRespaldos =>
      'Los respaldos no usan esta clave: se protegen con su propia contraseña.';

  @override
  String get hacerRespaldo => 'Hacer un respaldo';

  @override
  String get cifrarPregunta => '¿Cifrar tus registros y fotos?';

  @override
  String get descifrarPregunta => '¿Quitar el cifrado?';

  @override
  String get descifrarDetalle =>
      'Tus registros y fotos quedarán sin cifrar en este teléfono.';

  @override
  String get cifrar => 'Cifrar';

  @override
  String get descifrar => 'Quitar el cifrado';

  @override
  String get cifrando => 'Cifrando tus registros y fotos. No cierres la app.';

  @override
  String get descifrando => 'Quitando el cifrado. No cierres la app.';

  @override
  String get baseCifrada => 'Tus registros y fotos quedaron cifrados';

  @override
  String get baseDescifrada => 'Tus registros y fotos quedaron sin cifrar';

  @override
  String get cifradoFallo =>
      'No se pudo cambiar el cifrado. Tus registros y fotos siguen como estaban.';

  @override
  String get exportarCsv => 'Exportar a CSV';

  @override
  String get exportarCsvResumen =>
      'Historial, gastos o tanqueadas, para abrir en una hoja de cálculo';

  @override
  String csvDetalle(String moto) {
    return 'Un archivo para cualquier hoja de cálculo: separado por comas y con punto decimal. Con los datos de $moto.';
  }

  @override
  String conjuntoHistorial(int n) {
    return 'Todo el historial ($n)';
  }

  @override
  String conjuntoGastos(int n) {
    return 'Gastos ($n)';
  }

  @override
  String conjuntoTanqueadas(int n) {
    return 'Tanqueadas ($n)';
  }

  @override
  String get queExportar => 'Qué exportar';

  @override
  String get incluirNotas => 'Incluir las notas';

  @override
  String get incluirEstaciones => 'Incluir las estaciones';

  @override
  String get privadasFuera =>
      'Son privadas: quedan fuera salvo que las incluyas.';

  @override
  String get vistaPrevia => 'Vista previa';

  @override
  String get vistaPreviaDetalle =>
      'Así empieza el archivo, tal como se guardará.';

  @override
  String filasMas(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Y $n filas más.',
      one: 'Y 1 fila más.',
    );
    return '$_temp0';
  }

  @override
  String get exportar => 'Exportar';

  @override
  String get archivoGuardado => 'Archivo guardado';

  @override
  String get si => 'sí';

  @override
  String get no => 'no';

  @override
  String get colFecha => 'Fecha';

  @override
  String get colTipo => 'Tipo';

  @override
  String get colOdometro => 'Odómetro (km)';

  @override
  String get colDistanciaTotal => 'Distancia total (km)';

  @override
  String get colTitulo => 'Título';

  @override
  String get colDetalle => 'Detalle';

  @override
  String get colImporte => 'Importe (\$)';

  @override
  String get colCategoria => 'Categoría';

  @override
  String get colGrupo => 'Grupo';

  @override
  String get colRecurrente => 'Recurrente';

  @override
  String get colLlena => 'Llena';

  @override
  String get colLitros => 'Litros';

  @override
  String get colGalones => 'Galones';

  @override
  String get colPrecioUnitario => 'Precio por unidad (\$)';

  @override
  String get colUnidadPrecio => 'Unidad del precio';

  @override
  String get colTotal => 'Total (\$)';

  @override
  String get colNivelDespues => 'Nivel después (%)';

  @override
  String get colFaltoAnterior => 'Faltó anotar la anterior';

  @override
  String get colNota => 'Nota';

  @override
  String get colEstacion => 'Estación';

  @override
  String get importarCsv => 'Importar desde CSV';

  @override
  String get importarCsvResumen =>
      'Tanqueadas, gastos o lecturas de Rodaje o de otra app';

  @override
  String get importarExplicacion =>
      'Trae tanqueadas, gastos o lecturas del odómetro a la moto activa, desde el CSV que exporta Rodaje o desde otra app u hoja de cálculo. Antes de guardar ves qué entra y qué no.';

  @override
  String get csvDeRodaje => 'Exportación de Rodaje';

  @override
  String get csvDeOtraApp => 'De otra app u hoja de cálculo';

  @override
  String filasEnArchivo(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n filas',
      one: '1 fila',
    );
    return '$_temp0';
  }

  @override
  String get csvVacio => 'El archivo está vacío.';

  @override
  String get csvComillas =>
      'El archivo tiene comillas sin cerrar y no se puede leer.';

  @override
  String get csvMuyGrande =>
      'El archivo es demasiado grande para un historial de motos.';

  @override
  String get csvNoReconocido =>
      'No se encontró una columna de fecha. La primera fila debe tener los nombres de las columnas.';

  @override
  String get queContiene => 'Qué contiene';

  @override
  String get claseTanqueadas => 'Tanqueadas';

  @override
  String get claseGastos => 'Gastos';

  @override
  String get claseLecturas => 'Lecturas';

  @override
  String get columnasDelArchivo => 'Columnas del archivo';

  @override
  String get ningunaColumna => 'Ninguna';

  @override
  String get separadorDecimal => 'Separador decimal';

  @override
  String get decimalComa => 'Coma: 1.234,5';

  @override
  String get decimalPunto => 'Punto: 1,234.5';

  @override
  String get ordenFecha => 'Orden de la fecha';

  @override
  String get fechaDiaMes => 'Día/mes: 20/04';

  @override
  String get fechaMesDia => 'Mes/día: 04/20';

  @override
  String get llenaSiNoDice =>
      'Si una fila no lo dice, tomarla como tanque lleno';

  @override
  String get faltaColumnaFecha => 'Elige la columna de la fecha.';

  @override
  String get faltaColumnaOdometro => 'Elige la columna del odómetro.';

  @override
  String get faltaColumnaImporte => 'Elige la columna del valor.';

  @override
  String get faltaDosDeTres =>
      'Elige dos de estas: volumen, precio por unidad o total.';

  @override
  String get antesDeImportar => 'Antes de importar';

  @override
  String seImportaranN(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Se importarán $n registros',
      one: 'Se importará 1 registro',
      zero: 'No hay filas para importar',
    );
    return '$_temp0';
  }

  @override
  String conAdvertenciasN(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n con advertencias: quedarán por revisar',
      one: '1 con advertencias: quedará por revisar',
    );
    return '$_temp0';
  }

  @override
  String duplicadasN(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other:
          '$n posibles duplicados: ya están anotados o se repiten en el archivo',
      one: '1 posible duplicado: ya está anotado o se repite en el archivo',
    );
    return '$_temp0';
  }

  @override
  String get importarDuplicados => 'Importar también los posibles duplicados';

  @override
  String get importarDuplicadosDetalle => 'Quedarán por revisar.';

  @override
  String conErroresN(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n con errores: no se importan',
      one: '1 con errores: no se importa',
    );
    return '$_temp0';
  }

  @override
  String omitidasN(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n omitidas',
      one: '1 omitida',
    );
    return '$_temp0';
  }

  @override
  String get asiQuedan => 'Así quedan las primeras';

  @override
  String get filasConProblemas => 'Filas que no entran o se revisan';

  @override
  String filaN(int n) {
    return 'Fila $n';
  }

  @override
  String problemaFalta(String columna) {
    return 'Falta $columna';
  }

  @override
  String problemaNoEsNumero(String columna, String texto) {
    return '$columna: «$texto» no es un número';
  }

  @override
  String problemaFechaIlegible(String texto) {
    return 'No se entiende la fecha «$texto»';
  }

  @override
  String problemaFechaInexistente(String texto) {
    return 'La fecha $texto no existe';
  }

  @override
  String problemaValorDesconocido(String columna, String texto) {
    return '$columna: no se entiende «$texto»';
  }

  @override
  String problemaFueraDeRango(String columna, String texto) {
    return '$columna: «$texto» no puede ser';
  }

  @override
  String get problemaSinCalcular =>
      'Faltan cifras: se necesitan dos de volumen, precio por unidad y total';

  @override
  String get omitidaTanqueada =>
      'Es una tanqueada: impórtala desde el CSV de tanqueadas';

  @override
  String get omitidaGasto => 'Es un gasto: impórtalo desde el CSV de gastos';

  @override
  String get omitidaNoSeImporta =>
      'El CSV no trae sus detalles: anótalo desde su formulario';

  @override
  String get categoriaComoOtros =>
      'Categoría desconocida: se guarda como Otros';

  @override
  String importarN(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Importar $n registros',
      one: 'Importar 1 registro',
    );
    return '$_temp0';
  }

  @override
  String get importando => 'Importando…';

  @override
  String importadosN(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Se importaron $n registros',
      one: 'Se importó 1 registro',
    );
    return '$_temp0';
  }

  @override
  String get importacionFallo =>
      'No se importó nada. Tu información sigue como estaba.';

  @override
  String get venderOCompartirResumen =>
      'Valoración, informe de venta y exportar tus datos';

  @override
  String get valoracion => 'Valoración para la venta';

  @override
  String get valoracionResumen =>
      'Un rango de precio a partir de anuncios de motos como la tuya';

  @override
  String get valorComercial => 'Valor comercial estimado';

  @override
  String get datosInsuficientes => 'Datos insuficientes';

  @override
  String anunciosVigentes(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n anuncios vigentes.',
      one: '1 anuncio vigente.',
      zero: 'Ningún anuncio vigente.',
    );
    return '$_temp0';
  }

  @override
  String faltanAnuncios(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Faltan $n para estimar un rango.',
      one: 'Falta 1 para estimar un rango.',
    );
    return '$_temp0';
  }

  @override
  String rangoMinMax(int n) {
    return 'Mínimo y máximo de $n anuncios. Baja confianza: con 5 o más se usan los percentiles 25 y 75.';
  }

  @override
  String rangoPercentiles(int n) {
    return 'Percentiles 25 y 75 de $n anuncios.';
  }

  @override
  String ajustadoPorKm(String km) {
    return 'Cada precio se llevó a los $km de tu moto.';
  }

  @override
  String get deMercado => 'Según los anuncios';

  @override
  String get conTusAjustes => 'Con tus ajustes';

  @override
  String get preciosPedidos =>
      'Son precios pedidos en anuncios, no lo que se pagó.';

  @override
  String get ajustesDeclarados => 'Ajustes que declaras';

  @override
  String get ajustesDeclaradosDetalle =>
      'Estado, accesorios o reparaciones pendientes, en porcentaje. Se muestran aparte del rango.';

  @override
  String get agregarAjuste => 'Agregar ajuste';

  @override
  String get ajusteQue => 'Qué es';

  @override
  String get ajustePorcentaje => 'Porcentaje';

  @override
  String get ajustePorcentajeAyuda =>
      'Negativo si baja el valor, como −5 por una llanta por cambiar. Entre −50 y 50.';

  @override
  String get ajusteInvalido =>
      'Escribe qué es y un porcentaje entre −50 y 50, distinto de cero';

  @override
  String quitarAjuste(String que) {
    return 'Quitar $que';
  }

  @override
  String ajusteDe(String que, String pct) {
    return '$que, $pct';
  }

  @override
  String get dineroInvertido => 'Dinero invertido';

  @override
  String get dineroInvertidoDetalle =>
      'Lo que has pagado por la moto y en ella no sube su valor por sí solo.';

  @override
  String get compra => 'Compra';

  @override
  String get sinGastosAnotados => 'Todavía no hay gastos anotados.';

  @override
  String anunciosN(int n) {
    return 'Anuncios ($n)';
  }

  @override
  String get agregarAnuncio => 'Agregar anuncio';

  @override
  String get anuncio => 'Anuncio';

  @override
  String get precioPedido => 'Precio pedido';

  @override
  String get vistoEl => 'Visto el';

  @override
  String get anioDelModelo => 'Año del modelo';

  @override
  String get kilometrajeDelAnuncio => 'Kilometraje';

  @override
  String get dondeLoViste => 'Dónde lo viste';

  @override
  String get dondeLoVisteAyuda => 'Solo para ti: no sale en el informe.';

  @override
  String get escribePrecio => 'Escribe el precio';

  @override
  String get escribeDonde => 'Escribe dónde lo viste';

  @override
  String get fechaNoFutura => 'La fecha no puede ser futura';

  @override
  String get anioFueraDeRango => 'Escribe un año entre 1900 y 2100';

  @override
  String get noCuentaFuturo => 'No cuenta: la fecha es futura';

  @override
  String get noCuentaVencido => 'No cuenta: tiene más de 180 días';

  @override
  String get noCuentaOtroAnio =>
      'No cuenta: más de 2 años de diferencia con tu moto';

  @override
  String get anuncioBorrado => 'Anuncio borrado';

  @override
  String get borrarAnuncio => 'Borrar anuncio';

  @override
  String pasoDe(int n, int total) {
    return 'Paso $n de $total';
  }

  @override
  String get respaldoPuedeTardar =>
      'En un teléfono lento puede tardar cerca de un minuto. No cierres la app.';

  @override
  String get etapaLeer => 'Leyendo tus datos';

  @override
  String get etapaFotos => 'Juntando las fotos';

  @override
  String get etapaArmar => 'Armando el archivo';

  @override
  String get etapaCifrar => 'Cifrando con tu contraseña';

  @override
  String get etapaComprobar => 'Comprobando que el respaldo se puede abrir';

  @override
  String get etapaAbrir => 'Abriendo el respaldo';

  @override
  String get etapaCargar => 'Cargando los datos y las fotos';

  @override
  String get etapaRevisar => 'Comprobando los datos';

  @override
  String get etapaReemplazar => 'Reemplazando tus datos';

  @override
  String get restaurarRespaldo => 'Restaurar un respaldo';

  @override
  String get restaurarRespaldoDetalle =>
      'Se comprueba completo antes de reemplazar lo que tienes ahora.';

  @override
  String get elegirArchivo => 'Elegir archivo';

  @override
  String get respaldoConContrasena => 'Este respaldo tiene contraseña';

  @override
  String get abrir => 'Abrir';

  @override
  String respaldoDel(String fecha) {
    return 'Respaldo del $fecha';
  }

  @override
  String get respaldoVacio => 'No tiene motos';

  @override
  String registrosEntre(int n, String desde, String hasta) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n registros, del $desde al $hasta',
      one: '1 registro, del $desde',
      zero: 'Sin registros',
    );
    return '$_temp0';
  }

  @override
  String fotosEnRespaldo(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n fotos',
      one: '1 foto',
    );
    return '$_temp0';
  }

  @override
  String fotosFaltantes(int n, String fechas) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other:
          'Faltan $n fotos, de registros del $fechas. Lo demás está completo.',
      one: 'Falta 1 foto, de un registro del $fechas. Lo demás está completo.',
    );
    return '$_temp0';
  }

  @override
  String get reemplazaTodo =>
      'Reemplazará todo lo que hay ahora en este teléfono. Se conserva una copia de lo actual.';

  @override
  String get reemplazar => 'Reemplazar';

  @override
  String get respaldoRestaurado => 'Respaldo restaurado';

  @override
  String get errorNoEsRespaldo => 'Ese archivo no es un respaldo de Rodaje.';

  @override
  String get errorContrasena =>
      'La contraseña no es correcta o el archivo está dañado.';

  @override
  String get errorRespaldoNuevo =>
      'Lo creó una versión más nueva. Actualiza Rodaje y vuelve a intentarlo.';

  @override
  String errorRespaldoDanado(String motivo) {
    return 'El respaldo está dañado: $motivo. No se cambió nada.';
  }

  @override
  String get errorRespaldoOtro =>
      'No se pudo completar. Tu información sigue como estaba.';

  @override
  String get documentosYMultas => 'Documentos y multas';

  @override
  String get documentosYMultasDetalle => 'SOAT, tecnomecánica y comparendos';

  @override
  String get docVigente => 'Vigente';

  @override
  String get docPorVencer => 'Por vencer';

  @override
  String get docVencido => 'Vencido';

  @override
  String get docSinRegistrar => 'Sin registrar';

  @override
  String docVenceEnDias(int dias) {
    String _temp0 = intl.Intl.pluralLogic(
      dias,
      locale: localeName,
      other: 'Vence en $dias días',
      one: 'Vence mañana',
      zero: 'Vence hoy',
    );
    return '$_temp0';
  }

  @override
  String docVencioHace(int dias) {
    String _temp0 = intl.Intl.pluralLogic(
      dias,
      locale: localeName,
      other: 'Venció hace $dias días',
      one: 'Venció ayer',
    );
    return '$_temp0';
  }

  @override
  String docCubreHasta(String fecha) {
    return 'Cubre hasta el $fecha';
  }

  @override
  String docEmpieza(String fecha) {
    return 'El nuevo empieza el $fecha';
  }

  @override
  String get docSinCobertura => 'Sin cobertura hoy';

  @override
  String get docSinVencimiento => 'Sin fecha de vencimiento';

  @override
  String docLinea(String documento, String estado) {
    return '$documento: $estado';
  }

  @override
  String get docRegistrar => 'Registrar';

  @override
  String get docRenovar => 'Renovar';

  @override
  String get docOtro => 'Otro documento';

  @override
  String get docOtrosTitulo => 'Otros documentos';

  @override
  String get docHistorial => 'Anteriores';

  @override
  String get docManual =>
      'Todo lo anotas tú: la app no consulta a ninguna entidad ni usa Internet.';

  @override
  String get docNombre => 'Nombre del documento';

  @override
  String get docDesde => 'Vigente desde';

  @override
  String get docDesdeAyuda =>
      'El día en que empieza a cubrir. Si el documento no lo dice, el de expedición.';

  @override
  String get docVence => 'Vence el';

  @override
  String get docVenceAyuda => 'El último día que cubre, como dice el documento';

  @override
  String get docVenceAntes => 'Vence antes de empezar';

  @override
  String get docFaltaFecha => 'Anota al menos una de las dos fechas';

  @override
  String get docEntidad => 'Entidad';

  @override
  String get docAseguradora => 'Aseguradora';

  @override
  String get docCda => 'Centro de diagnóstico (CDA)';

  @override
  String get docNumero => 'Número de póliza o certificado';

  @override
  String get docPrivado =>
      'Privado: no sale en el informe ni en las exportaciones';

  @override
  String get docAnotarPago => 'Anotar lo pagado';

  @override
  String get docAnotarPagoDetalle =>
      'Va a los gastos, repartido entre los días que cubre';

  @override
  String get docFechaPago => 'Fecha del pago';

  @override
  String docPagado(String valor, String fecha) {
    return 'Pagado: $valor el $fecha. Se corrige en la bitácora.';
  }

  @override
  String get docGuardado => 'Documento guardado';

  @override
  String get docBorrarPregunta => '¿Borrar este documento?';

  @override
  String get docBorrarDetalle =>
      'También se quita de los gastos lo pagado que se anotó con él.';

  @override
  String get docBorrado => 'Documento borrado';

  @override
  String get multasTitulo => 'Multas';

  @override
  String get multaSinRegistradas => 'Sin multas registradas';

  @override
  String get multaSinPendientes => 'Sin multas pendientes';

  @override
  String multaPendientes(int n, String valor) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n pendientes por $valor',
      one: '1 pendiente por $valor',
    );
    return '$_temp0';
  }

  @override
  String multaSinValor(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n sin valor anotado',
      one: '1 sin valor anotado',
    );
    return '$_temp0';
  }

  @override
  String multaImpugnadas(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n impugnadas',
      one: '1 impugnada',
    );
    return '$_temp0';
  }

  @override
  String get multaRegistrar => 'Registrar multa';

  @override
  String get multa => 'Multa';

  @override
  String get multaFecha => 'Fecha del comparendo';

  @override
  String get multaMotivo => 'Código o motivo';

  @override
  String get multaNumero => 'Número de comparendo u orden';

  @override
  String get multaValor => 'Valor';

  @override
  String get multaEstado => 'Estado';

  @override
  String get multaPendiente => 'Pendiente';

  @override
  String get multaPagada => 'Pagada';

  @override
  String get multaImpugnada => 'Impugnada';

  @override
  String get multaAnulada => 'Anulada';

  @override
  String get multaCuantoPagaste => 'Cuánto pagaste';

  @override
  String get multaPagoAntes => 'No puede ser antes del comparendo';

  @override
  String get multaSinDinero => 'Impugnada o anulada no suma nada a los gastos';

  @override
  String get multaGuardada => 'Multa guardada';

  @override
  String get multaBorrarPregunta => '¿Borrar esta multa?';

  @override
  String get multaBorrarDetalle =>
      'Si la anotaste pagada, también se quita de los gastos.';

  @override
  String get multaBorrada => 'Multa borrada';

  @override
  String get multaSinMotivo => 'Sin motivo anotado';

  @override
  String avisoDocumento(String moto, String documento) {
    return '$moto: $documento';
  }

  @override
  String avisoDocVence(int dias, String fecha) {
    String _temp0 = intl.Intl.pluralLogic(
      dias,
      locale: localeName,
      other: 'Vence en $dias días, el $fecha',
      one: 'Vence mañana',
      zero: 'Vence hoy',
    );
    return '$_temp0';
  }

  @override
  String avisoDocVencido(String fecha) {
    return 'Venció el $fecha. Si ya lo renovaste, anótalo.';
  }

  @override
  String get seccionDocumentos => 'Documentos y multas';

  @override
  String get resumenDocumentos =>
      'Vigencias y si hay multas pendientes, sin números de póliza ni de comparendo';

  @override
  String get informeDocumentosDeclarado =>
      'Declarado por el propietario: Rodaje no consulta a ninguna entidad. No incluye números de póliza, de certificado ni de comparendo.';

  @override
  String get informeMultasPendientes => 'Multas pendientes';

  @override
  String informeMultasN(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Sí, $n declaradas',
      one: 'Sí, 1 declarada',
      zero: 'Ninguna declarada',
    );
    return '$_temp0';
  }

  @override
  String informeDocHasta(String estado, String fecha) {
    return '$estado, hasta el $fecha';
  }

  @override
  String get informeDocSinDeclarar => 'Sin vigencia declarada';

  @override
  String get colDocumento => 'Documento';

  @override
  String get colDesde => 'Desde';

  @override
  String get colVence => 'Vence';

  @override
  String get colEntidad => 'Entidad';

  @override
  String get colMotivo => 'Motivo';

  @override
  String get colValor => 'Valor (\$)';

  @override
  String get colEstado => 'Estado';

  @override
  String get colFechaPago => 'Fecha de pago';

  @override
  String get colNumero => 'Número';

  @override
  String conjuntoDocumentos(int n) {
    return 'Documentos ($n)';
  }

  @override
  String conjuntoMultas(int n) {
    return 'Multas ($n)';
  }

  @override
  String get incluirNumerosYNotas =>
      'Incluir números de póliza o comparendo y notas';

  @override
  String get claseDocumentos => 'Documentos';

  @override
  String get claseMultas => 'Multas';

  @override
  String get pagoVinculado =>
      'El pago ya estaba en tus gastos: se vincula sin anotarlo otra vez';
}
