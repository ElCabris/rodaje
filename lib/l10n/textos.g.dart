import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'textos_es.g.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of Textos
/// returned by `Textos.of(context)`.
///
/// Applications need to include `Textos.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/textos.g.dart';
///
/// return MaterialApp(
///   localizationsDelegates: Textos.localizationsDelegates,
///   supportedLocales: Textos.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the Textos.supportedLocales
/// property.
abstract class Textos {
  Textos(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static Textos of(BuildContext context) {
    return Localizations.of<Textos>(context, Textos)!;
  }

  static const LocalizationsDelegate<Textos> delegate = _TextosDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[Locale('es')];

  /// No description provided for @errorAlAbrir.
  ///
  /// In es, this message translates to:
  /// **'No se pudo abrir tu información'**
  String get errorAlAbrir;

  /// No description provided for @errorAlAbrirDetalle.
  ///
  /// In es, this message translates to:
  /// **'El archivo no se modificó. Detalle: {detalle}'**
  String errorAlAbrirDetalle(String detalle);

  /// No description provided for @reintentar.
  ///
  /// In es, this message translates to:
  /// **'Reintentar'**
  String get reintentar;

  /// No description provided for @navInicio.
  ///
  /// In es, this message translates to:
  /// **'Inicio'**
  String get navInicio;

  /// No description provided for @navHistorial.
  ///
  /// In es, this message translates to:
  /// **'Historial'**
  String get navHistorial;

  /// No description provided for @navRegistrar.
  ///
  /// In es, this message translates to:
  /// **'Registrar'**
  String get navRegistrar;

  /// No description provided for @navAnalisis.
  ///
  /// In es, this message translates to:
  /// **'Análisis'**
  String get navAnalisis;

  /// No description provided for @navConsumo.
  ///
  /// In es, this message translates to:
  /// **'Consumo'**
  String get navConsumo;

  /// No description provided for @navMoto.
  ///
  /// In es, this message translates to:
  /// **'Moto'**
  String get navMoto;

  /// No description provided for @guardar.
  ///
  /// In es, this message translates to:
  /// **'Guardar'**
  String get guardar;

  /// No description provided for @cancelar.
  ///
  /// In es, this message translates to:
  /// **'Cancelar'**
  String get cancelar;

  /// No description provided for @continuar.
  ///
  /// In es, this message translates to:
  /// **'Continuar'**
  String get continuar;

  /// No description provided for @corregir.
  ///
  /// In es, this message translates to:
  /// **'Corregir'**
  String get corregir;

  /// No description provided for @corregirTipo.
  ///
  /// In es, this message translates to:
  /// **'Corregir {tipo}'**
  String corregirTipo(String tipo);

  /// No description provided for @cambioGuardado.
  ///
  /// In es, this message translates to:
  /// **'Cambio guardado'**
  String get cambioGuardado;

  /// No description provided for @masDatos.
  ///
  /// In es, this message translates to:
  /// **'Más datos'**
  String get masDatos;

  /// No description provided for @opcional.
  ///
  /// In es, this message translates to:
  /// **'Opcional'**
  String get opcional;

  /// No description provided for @obligatorio.
  ///
  /// In es, this message translates to:
  /// **'Este dato es obligatorio'**
  String get obligatorio;

  /// No description provided for @revisaEsteDato.
  ///
  /// In es, this message translates to:
  /// **'Revisa este dato'**
  String get revisaEsteDato;

  /// No description provided for @revisaLosDatos.
  ///
  /// In es, this message translates to:
  /// **'Revisa los datos marcados'**
  String get revisaLosDatos;

  /// No description provided for @numeroIlegible.
  ///
  /// In es, this message translates to:
  /// **'No se entiende este número'**
  String get numeroIlegible;

  /// No description provided for @seEntendio.
  ///
  /// In es, this message translates to:
  /// **'Se entendió {valor}'**
  String seEntendio(String valor);

  /// No description provided for @fecha.
  ///
  /// In es, this message translates to:
  /// **'Fecha'**
  String get fecha;

  /// No description provided for @hoy.
  ///
  /// In es, this message translates to:
  /// **'hoy'**
  String get hoy;

  /// No description provided for @galones.
  ///
  /// In es, this message translates to:
  /// **'gal'**
  String get galones;

  /// No description provided for @litros.
  ///
  /// In es, this message translates to:
  /// **'L'**
  String get litros;

  /// No description provided for @odometro.
  ///
  /// In es, this message translates to:
  /// **'Odómetro'**
  String get odometro;

  /// No description provided for @bienvenida.
  ///
  /// In es, this message translates to:
  /// **'¿Qué moto tienes?'**
  String get bienvenida;

  /// No description provided for @bienvenidaDetalle.
  ///
  /// In es, this message translates to:
  /// **'Todo queda en este teléfono. Sin cuentas y sin conexión.'**
  String get bienvenidaDetalle;

  /// No description provided for @nuevaMoto.
  ///
  /// In es, this message translates to:
  /// **'Nueva moto'**
  String get nuevaMoto;

  /// No description provided for @editarFicha.
  ///
  /// In es, this message translates to:
  /// **'Corregir la ficha'**
  String get editarFicha;

  /// No description provided for @editarFichaDetalle.
  ///
  /// In es, this message translates to:
  /// **'Para datos mal escritos. Si cambiaste el tablero, usa «Cambié el tablero».'**
  String get editarFichaDetalle;

  /// No description provided for @apodo.
  ///
  /// In es, this message translates to:
  /// **'Nombre'**
  String get apodo;

  /// No description provided for @apodoAyuda.
  ///
  /// In es, this message translates to:
  /// **'Como la llamas'**
  String get apodoAyuda;

  /// No description provided for @marca.
  ///
  /// In es, this message translates to:
  /// **'Marca'**
  String get marca;

  /// No description provided for @modelo.
  ///
  /// In es, this message translates to:
  /// **'Modelo'**
  String get modelo;

  /// No description provided for @odometroActual.
  ///
  /// In es, this message translates to:
  /// **'Odómetro actual'**
  String get odometroActual;

  /// No description provided for @anio.
  ///
  /// In es, this message translates to:
  /// **'Año'**
  String get anio;

  /// No description provided for @cilindraje.
  ///
  /// In es, this message translates to:
  /// **'Cilindraje'**
  String get cilindraje;

  /// No description provided for @transmision.
  ///
  /// In es, this message translates to:
  /// **'Transmisión'**
  String get transmision;

  /// No description provided for @transmisionAyuda.
  ///
  /// In es, this message translates to:
  /// **'Para no mostrarte mantenimientos que tu moto no lleva'**
  String get transmisionAyuda;

  /// No description provided for @transmisionCadena.
  ///
  /// In es, this message translates to:
  /// **'Cadena'**
  String get transmisionCadena;

  /// No description provided for @transmisionCorrea.
  ///
  /// In es, this message translates to:
  /// **'Correa a la vista'**
  String get transmisionCorrea;

  /// No description provided for @transmisionCardan.
  ///
  /// In es, this message translates to:
  /// **'Cardán'**
  String get transmisionCardan;

  /// No description provided for @transmisionAutomatica.
  ///
  /// In es, this message translates to:
  /// **'Automática de scooter'**
  String get transmisionAutomatica;

  /// No description provided for @transmisionOtra.
  ///
  /// In es, this message translates to:
  /// **'Otra'**
  String get transmisionOtra;

  /// No description provided for @alimentacion.
  ///
  /// In es, this message translates to:
  /// **'Alimentación'**
  String get alimentacion;

  /// No description provided for @alimentacionCarburador.
  ///
  /// In es, this message translates to:
  /// **'Carburador'**
  String get alimentacionCarburador;

  /// No description provided for @alimentacionInyeccion.
  ///
  /// In es, this message translates to:
  /// **'Inyección'**
  String get alimentacionInyeccion;

  /// No description provided for @alimentacionElectrica.
  ///
  /// In es, this message translates to:
  /// **'Es eléctrica'**
  String get alimentacionElectrica;

  /// No description provided for @alimentacionOtra.
  ///
  /// In es, this message translates to:
  /// **'Otra'**
  String get alimentacionOtra;

  /// No description provided for @noLoSe.
  ///
  /// In es, this message translates to:
  /// **'No lo sé'**
  String get noLoSe;

  /// No description provided for @capacidadTanque.
  ///
  /// In es, this message translates to:
  /// **'Capacidad del tanque'**
  String get capacidadTanque;

  /// No description provided for @capacidadAyuda.
  ///
  /// In es, this message translates to:
  /// **'Hace falta para la autonomía y para detectar errores'**
  String get capacidadAyuda;

  /// No description provided for @reserva.
  ///
  /// In es, this message translates to:
  /// **'Reserva'**
  String get reserva;

  /// No description provided for @reservaAyuda.
  ///
  /// In es, this message translates to:
  /// **'Menor que la capacidad del tanque'**
  String get reservaAyuda;

  /// No description provided for @cambiarDeMoto.
  ///
  /// In es, this message translates to:
  /// **'Cambiar de moto'**
  String get cambiarDeMoto;

  /// No description provided for @motos.
  ///
  /// In es, this message translates to:
  /// **'Tus motos'**
  String get motos;

  /// No description provided for @agregarMoto.
  ///
  /// In es, this message translates to:
  /// **'Agregar otra moto'**
  String get agregarMoto;

  /// No description provided for @tanque.
  ///
  /// In es, this message translates to:
  /// **'Tanque'**
  String get tanque;

  /// No description provided for @sinDato.
  ///
  /// In es, this message translates to:
  /// **'Sin dato'**
  String get sinDato;

  /// No description provided for @cambieElTablero.
  ///
  /// In es, this message translates to:
  /// **'Cambié el tablero'**
  String get cambieElTablero;

  /// No description provided for @cambieElTableroDetalle.
  ///
  /// In es, this message translates to:
  /// **'La distancia real de la moto se conserva'**
  String get cambieElTableroDetalle;

  /// No description provided for @tableros.
  ///
  /// In es, this message translates to:
  /// **'Tableros'**
  String get tableros;

  /// No description provided for @tableroN.
  ///
  /// In es, this message translates to:
  /// **'Tablero {n}'**
  String tableroN(int n);

  /// No description provided for @tableroDesde.
  ///
  /// In es, this message translates to:
  /// **'desde {fecha}'**
  String tableroDesde(String fecha);

  /// No description provided for @tableroEnUso.
  ///
  /// In es, this message translates to:
  /// **'en uso, instalado con {lectura}'**
  String tableroEnUso(String lectura);

  /// No description provided for @tableroRetirado.
  ///
  /// In es, this message translates to:
  /// **'de {inicio} a {fin}'**
  String tableroRetirado(String inicio, String fin);

  /// No description provided for @paso.
  ///
  /// In es, this message translates to:
  /// **'{n} de {total}'**
  String paso(int n, int total);

  /// No description provided for @fechaDelCambio.
  ///
  /// In es, this message translates to:
  /// **'Fecha del cambio'**
  String get fechaDelCambio;

  /// No description provided for @queOcurrio.
  ///
  /// In es, this message translates to:
  /// **'¿Qué ocurrió?'**
  String get queOcurrio;

  /// No description provided for @motivoReemplazo.
  ///
  /// In es, this message translates to:
  /// **'Lo cambié'**
  String get motivoReemplazo;

  /// No description provided for @motivoVuelta.
  ///
  /// In es, this message translates to:
  /// **'Dio la vuelta'**
  String get motivoVuelta;

  /// No description provided for @ultimaLecturaViejo.
  ///
  /// In es, this message translates to:
  /// **'Última lectura del tablero viejo'**
  String get ultimaLecturaViejo;

  /// No description provided for @lecturaInicialNuevo.
  ///
  /// In es, this message translates to:
  /// **'Lectura inicial del nuevo'**
  String get lecturaInicialNuevo;

  /// No description provided for @rodasteSinTablero.
  ///
  /// In es, this message translates to:
  /// **'¿Rodaste sin tablero?'**
  String get rodasteSinTablero;

  /// No description provided for @saltoNo.
  ///
  /// In es, this message translates to:
  /// **'No'**
  String get saltoNo;

  /// No description provided for @saltoEstimado.
  ///
  /// In es, this message translates to:
  /// **'Sí, unos kilómetros'**
  String get saltoEstimado;

  /// No description provided for @saltoDesconocido.
  ///
  /// In es, this message translates to:
  /// **'Sí, pero no sé cuánto'**
  String get saltoDesconocido;

  /// No description provided for @distanciaSinTablero.
  ///
  /// In es, this message translates to:
  /// **'Distancia sin tablero'**
  String get distanciaSinTablero;

  /// No description provided for @saltoDesconocidoAviso.
  ///
  /// In es, this message translates to:
  /// **'El tanque que cruza este cambio no tendrá consumo, y la distancia total quedará corta.'**
  String get saltoDesconocidoAviso;

  /// No description provided for @resultadoCambio.
  ///
  /// In es, this message translates to:
  /// **'Al instalarlo, la moto tenía {total} reales.'**
  String resultadoCambio(String total);

  /// No description provided for @registrosQuePasan.
  ///
  /// In es, this message translates to:
  /// **'{n, plural, =0{Ningún registro cambia de tablero.} =1{1 registro posterior pasa al tablero nuevo.} other{{n} registros posteriores pasan al tablero nuevo.}}'**
  String registrosQuePasan(int n);

  /// No description provided for @distanciaRealCambia.
  ///
  /// In es, this message translates to:
  /// **'Distancia real que cambia'**
  String get distanciaRealCambia;

  /// No description provided for @antesYDespues.
  ///
  /// In es, this message translates to:
  /// **'{antes} → {despues}'**
  String antesYDespues(String antes, String despues);

  /// No description provided for @confirmarCambio.
  ///
  /// In es, this message translates to:
  /// **'Confirmar el cambio'**
  String get confirmarCambio;

  /// No description provided for @noSePuedeAplicar.
  ///
  /// In es, this message translates to:
  /// **'Así no se puede aplicar'**
  String get noSePuedeAplicar;

  /// No description provided for @conflictoFechaAnterior.
  ///
  /// In es, this message translates to:
  /// **'Ya hay un cambio de tablero posterior a esa fecha.'**
  String get conflictoFechaAnterior;

  /// No description provided for @conflictoFinalMenor.
  ///
  /// In es, this message translates to:
  /// **'La última lectura es menor que la inicial de ese mismo tablero.'**
  String get conflictoFinalMenor;

  /// No description provided for @conflictoSuperanFinal.
  ///
  /// In es, this message translates to:
  /// **'Hay registros anteriores al cambio con más kilómetros que la última lectura.'**
  String get conflictoSuperanFinal;

  /// No description provided for @conflictoMenoresInicial.
  ///
  /// In es, this message translates to:
  /// **'Hay registros posteriores al cambio con menos kilómetros que la lectura inicial del nuevo.'**
  String get conflictoMenoresInicial;

  /// No description provided for @conflictoRetrocede.
  ///
  /// In es, this message translates to:
  /// **'Los registros posteriores al cambio retroceden entre sí.'**
  String get conflictoRetrocede;

  /// No description provided for @tableroCambiado.
  ///
  /// In es, this message translates to:
  /// **'Tablero cambiado'**
  String get tableroCambiado;

  /// No description provided for @actualizadoHoy.
  ///
  /// In es, this message translates to:
  /// **'actualizado hoy'**
  String get actualizadoHoy;

  /// No description provided for @actualizadoHace.
  ///
  /// In es, this message translates to:
  /// **'{dias, plural, =1{actualizado ayer} other{actualizado hace {dias} días}}'**
  String actualizadoHace(int dias);

  /// No description provided for @distanciaReal.
  ///
  /// In es, this message translates to:
  /// **'Distancia real'**
  String get distanciaReal;

  /// No description provided for @primeraTanqueada.
  ///
  /// In es, this message translates to:
  /// **'Registra tu primera tanqueada'**
  String get primeraTanqueada;

  /// No description provided for @primeraTanqueadaDetalle.
  ///
  /// In es, this message translates to:
  /// **'Con dos tanques llenos sabrás cuánto consume.'**
  String get primeraTanqueadaDetalle;

  /// No description provided for @esteMes.
  ///
  /// In es, this message translates to:
  /// **'Este mes'**
  String get esteMes;

  /// No description provided for @loPagado.
  ///
  /// In es, this message translates to:
  /// **'lo pagado en {mes}'**
  String loPagado(String mes);

  /// No description provided for @costoPorKm.
  ///
  /// In es, this message translates to:
  /// **'Costo por km'**
  String get costoPorKm;

  /// No description provided for @costoPorKmDetalle.
  ///
  /// In es, this message translates to:
  /// **'operativo de {mes}'**
  String costoPorKmDetalle(String mes);

  /// No description provided for @costoPorKmBaja.
  ///
  /// In es, this message translates to:
  /// **'operativo de {mes}, con datos incompletos'**
  String costoPorKmBaja(String mes);

  /// No description provided for @faltanKmDelMes.
  ///
  /// In es, this message translates to:
  /// **'Faltan kilómetros de {mes} para calcularlo'**
  String faltanKmDelMes(String mes);

  /// No description provided for @acumulado.
  ///
  /// In es, this message translates to:
  /// **'Acumulado'**
  String get acumulado;

  /// No description provided for @desdeFecha.
  ///
  /// In es, this message translates to:
  /// **'desde el {fecha}'**
  String desdeFecha(String fecha);

  /// No description provided for @soloOdometro.
  ///
  /// In es, this message translates to:
  /// **'Solo odómetro'**
  String get soloOdometro;

  /// No description provided for @soloOdometroDetalle.
  ///
  /// In es, this message translates to:
  /// **'Anota los kilómetros de hoy'**
  String get soloOdometroDetalle;

  /// No description provided for @desdeLaUltima.
  ///
  /// In es, this message translates to:
  /// **'+{distancia} desde el registro anterior'**
  String desdeLaUltima(String distancia);

  /// No description provided for @tipoTanqueada.
  ///
  /// In es, this message translates to:
  /// **'Tanqueada'**
  String get tipoTanqueada;

  /// No description provided for @tipoMantenimiento.
  ///
  /// In es, this message translates to:
  /// **'Mantenimiento'**
  String get tipoMantenimiento;

  /// No description provided for @tipoAditivo.
  ///
  /// In es, this message translates to:
  /// **'Aditivo'**
  String get tipoAditivo;

  /// No description provided for @tipoLavada.
  ///
  /// In es, this message translates to:
  /// **'Lavada'**
  String get tipoLavada;

  /// No description provided for @tipoGasto.
  ///
  /// In es, this message translates to:
  /// **'Gasto'**
  String get tipoGasto;

  /// No description provided for @tipoFalla.
  ///
  /// In es, this message translates to:
  /// **'Falla'**
  String get tipoFalla;

  /// No description provided for @tipoLectura.
  ///
  /// In es, this message translates to:
  /// **'Odómetro'**
  String get tipoLectura;

  /// No description provided for @historialVacio.
  ///
  /// In es, this message translates to:
  /// **'Aquí aparecerá todo lo que registres.'**
  String get historialVacio;

  /// No description provided for @loQueMarcaba.
  ///
  /// In es, this message translates to:
  /// **'Marcaba el tablero'**
  String get loQueMarcaba;

  /// No description provided for @importe.
  ///
  /// In es, this message translates to:
  /// **'Importe'**
  String get importe;

  /// No description provided for @nota.
  ///
  /// In es, this message translates to:
  /// **'Nota'**
  String get nota;

  /// No description provided for @borrar.
  ///
  /// In es, this message translates to:
  /// **'Borrar'**
  String get borrar;

  /// No description provided for @registroBorrado.
  ///
  /// In es, this message translates to:
  /// **'Registro borrado'**
  String get registroBorrado;

  /// No description provided for @registroGuardado.
  ///
  /// In es, this message translates to:
  /// **'Registro guardado'**
  String get registroGuardado;

  /// No description provided for @deshacer.
  ///
  /// In es, this message translates to:
  /// **'Deshacer'**
  String get deshacer;

  /// No description provided for @guardarDeTodosModos.
  ///
  /// In es, this message translates to:
  /// **'Guardar de todos modos'**
  String get guardarDeTodosModos;

  /// No description provided for @revisaAntesDeGuardar.
  ///
  /// In es, this message translates to:
  /// **'Revisa antes de guardar'**
  String get revisaAntesDeGuardar;

  /// No description provided for @porRevisar.
  ///
  /// In es, this message translates to:
  /// **'Por revisar'**
  String get porRevisar;

  /// No description provided for @porRevisarN.
  ///
  /// In es, this message translates to:
  /// **'{n, plural, =1{1 registro por revisar} other{{n} registros por revisar}}'**
  String porRevisarN(int n);

  /// No description provided for @porRevisarDetalle.
  ///
  /// In es, this message translates to:
  /// **'Los guardaste aunque algo no cuadraba'**
  String get porRevisarDetalle;

  /// No description provided for @porRevisarFiltro.
  ///
  /// In es, this message translates to:
  /// **'Por revisar ({n})'**
  String porRevisarFiltro(int n);

  /// No description provided for @estaBienAsi.
  ///
  /// In es, this message translates to:
  /// **'Está bien así'**
  String get estaBienAsi;

  /// No description provided for @marcaQuitada.
  ///
  /// In es, this message translates to:
  /// **'Ya no está por revisar'**
  String get marcaQuitada;

  /// No description provided for @hallazgoFechaFutura.
  ///
  /// In es, this message translates to:
  /// **'La fecha todavía no ha llegado.'**
  String get hallazgoFechaFutura;

  /// No description provided for @hallazgoNegativo.
  ///
  /// In es, this message translates to:
  /// **'Un importe negativo solo se admite como reembolso.'**
  String get hallazgoNegativo;

  /// No description provided for @hallazgoVolumen.
  ///
  /// In es, this message translates to:
  /// **'La cantidad debe ser mayor que cero.'**
  String get hallazgoVolumen;

  /// No description provided for @hallazgoTanque.
  ///
  /// In es, this message translates to:
  /// **'Es más de lo que cabe en el tanque. ¿La capacidad de la ficha está mal o llenaste también un bidón?'**
  String get hallazgoTanque;

  /// No description provided for @hallazgoTotal.
  ///
  /// In es, this message translates to:
  /// **'El total no coincide con cantidad por precio. Se guardará lo que pagaste.'**
  String get hallazgoTotal;

  /// No description provided for @hallazgoPrecio.
  ///
  /// In es, this message translates to:
  /// **'El precio se aleja mucho de los que has pagado. ¿Es por litro y no por galón?'**
  String get hallazgoPrecio;

  /// No description provided for @hallazgoRetrocede.
  ///
  /// In es, this message translates to:
  /// **'El odómetro no cuadra con los registros anteriores o posteriores a esa fecha.'**
  String get hallazgoRetrocede;

  /// No description provided for @hallazgoSinAvance.
  ///
  /// In es, this message translates to:
  /// **'El odómetro es igual al del registro anterior.'**
  String get hallazgoSinAvance;

  /// No description provided for @hallazgoSalto.
  ///
  /// In es, this message translates to:
  /// **'Son más de 1.000 km por día respecto a los registros cercanos. ¿Falta o sobra un dígito?'**
  String get hallazgoSalto;

  /// No description provided for @hallazgoRepetido.
  ///
  /// In es, this message translates to:
  /// **'Ya hay un registro igual en esa fecha.'**
  String get hallazgoRepetido;

  /// No description provided for @hallazgoVuelta.
  ///
  /// In es, this message translates to:
  /// **'El contador pudo haber dado la vuelta.'**
  String get hallazgoVuelta;

  /// No description provided for @tanqueadaDetalle.
  ///
  /// In es, this message translates to:
  /// **'Combustible, total y odómetro'**
  String get tanqueadaDetalle;

  /// No description provided for @pagaste.
  ///
  /// In es, this message translates to:
  /// **'Pagaste'**
  String get pagaste;

  /// No description provided for @precio.
  ///
  /// In es, this message translates to:
  /// **'Precio'**
  String get precio;

  /// No description provided for @cantidad.
  ///
  /// In es, this message translates to:
  /// **'Cantidad'**
  String get cantidad;

  /// No description provided for @calculado.
  ///
  /// In es, this message translates to:
  /// **'calculado'**
  String get calculado;

  /// No description provided for @porGalon.
  ///
  /// In es, this message translates to:
  /// **'/gal'**
  String get porGalon;

  /// No description provided for @porLitro.
  ///
  /// In es, this message translates to:
  /// **'/L'**
  String get porLitro;

  /// No description provided for @escribeDos.
  ///
  /// In es, this message translates to:
  /// **'Escribe dos de los tres valores y el otro se calcula'**
  String get escribeDos;

  /// No description provided for @llenasteElTanque.
  ///
  /// In es, this message translates to:
  /// **'¿Llenaste el tanque?'**
  String get llenasteElTanque;

  /// No description provided for @lleno.
  ///
  /// In es, this message translates to:
  /// **'Sí, lleno'**
  String get lleno;

  /// No description provided for @parcial.
  ///
  /// In es, this message translates to:
  /// **'Parcial'**
  String get parcial;

  /// No description provided for @nivelDespues.
  ///
  /// In es, this message translates to:
  /// **'¿Hasta dónde quedó? Opcional'**
  String get nivelDespues;

  /// No description provided for @olvideUnaAnterior.
  ///
  /// In es, this message translates to:
  /// **'Olvidé registrar una anterior'**
  String get olvideUnaAnterior;

  /// No description provided for @olvideUnaAnteriorDetalle.
  ///
  /// In es, this message translates to:
  /// **'Este tanque no dará consumo, para no mostrar uno falso'**
  String get olvideUnaAnteriorDetalle;

  /// No description provided for @masTanqueada.
  ///
  /// In es, this message translates to:
  /// **'Más: estación, nota y fotos'**
  String get masTanqueada;

  /// No description provided for @estacion.
  ///
  /// In es, this message translates to:
  /// **'Estación'**
  String get estacion;

  /// No description provided for @sinOdometroAviso.
  ///
  /// In es, this message translates to:
  /// **'Sin odómetro cuenta el dinero, pero no el consumo.'**
  String get sinOdometroAviso;

  /// No description provided for @resultadoVentana.
  ///
  /// In es, this message translates to:
  /// **'{consumo} km/gal en {distancia}'**
  String resultadoVentana(String consumo, String distancia);

  /// No description provided for @parcialGuardada.
  ///
  /// In es, this message translates to:
  /// **'Guardada. Contará en el próximo tanque lleno.'**
  String get parcialGuardada;

  /// No description provided for @primerLleno.
  ///
  /// In es, this message translates to:
  /// **'Primer tanque lleno guardado. El próximo dará tu consumo.'**
  String get primerLleno;

  /// No description provided for @kmPorGalon.
  ///
  /// In es, this message translates to:
  /// **'km/gal'**
  String get kmPorGalon;

  /// No description provided for @consumoPromedio.
  ///
  /// In es, this message translates to:
  /// **'Consumo promedio'**
  String get consumoPromedio;

  /// No description provided for @otrasUnidades.
  ///
  /// In es, this message translates to:
  /// **'{kmL} km/L · {l100} L/100 km'**
  String otrasUnidades(String kmL, String l100);

  /// No description provided for @tanquesValidos.
  ///
  /// In es, this message translates to:
  /// **'{n, plural, =1{1 tanque válido} other{{n} tanques válidos}}'**
  String tanquesValidos(int n);

  /// No description provided for @faltaPrimerLleno.
  ///
  /// In es, this message translates to:
  /// **'Registra un tanque lleno con odómetro para empezar a medir.'**
  String get faltaPrimerLleno;

  /// No description provided for @faltaOtroLleno.
  ///
  /// In es, this message translates to:
  /// **'Te falta 1 tanque lleno para calcular el consumo.'**
  String get faltaOtroLleno;

  /// No description provided for @faltaCapacidad.
  ///
  /// In es, this message translates to:
  /// **'Falta la capacidad del tanque para saber qué tanques sirven de medida.'**
  String get faltaCapacidad;

  /// No description provided for @agregarCapacidad.
  ///
  /// In es, this message translates to:
  /// **'Agregar la capacidad'**
  String get agregarCapacidad;

  /// No description provided for @faltaVentanaConfiable.
  ///
  /// In es, this message translates to:
  /// **'Todavía no hay un tanque confiable. Abajo está el motivo de cada uno.'**
  String get faltaVentanaConfiable;

  /// No description provided for @autonomia.
  ///
  /// In es, this message translates to:
  /// **'Autonomía'**
  String get autonomia;

  /// No description provided for @autonomiaValor.
  ///
  /// In es, this message translates to:
  /// **'{lleno} con el tanque lleno'**
  String autonomiaValor(String lleno);

  /// No description provided for @autonomiaReserva.
  ///
  /// In es, this message translates to:
  /// **'{lleno} con el tanque lleno, {reserva} hasta la reserva'**
  String autonomiaReserva(String lleno, String reserva);

  /// No description provided for @combustiblePorKm.
  ///
  /// In es, this message translates to:
  /// **'Combustible por km'**
  String get combustiblePorKm;

  /// No description provided for @tanqueEnCurso.
  ///
  /// In es, this message translates to:
  /// **'Tanque en curso'**
  String get tanqueEnCurso;

  /// No description provided for @tanqueEnCursoDetalle.
  ///
  /// In es, this message translates to:
  /// **'{cantidad} desde el último lleno. Dará consumo al llenar.'**
  String tanqueEnCursoDetalle(String cantidad);

  /// No description provided for @tanqueEnCursoEstimado.
  ///
  /// In es, this message translates to:
  /// **'Cerca de {consumo} km/gal, según el nivel que anotaste'**
  String tanqueEnCursoEstimado(String consumo);

  /// No description provided for @tanques.
  ///
  /// In es, this message translates to:
  /// **'Tanques'**
  String get tanques;

  /// No description provided for @calidadDefinitiva.
  ///
  /// In es, this message translates to:
  /// **'Definitivo'**
  String get calidadDefinitiva;

  /// No description provided for @calidadBaja.
  ///
  /// In es, this message translates to:
  /// **'Baja confianza'**
  String get calidadBaja;

  /// No description provided for @calidadEstimada.
  ///
  /// In es, this message translates to:
  /// **'Estimado'**
  String get calidadEstimada;

  /// No description provided for @calidadInvalida.
  ///
  /// In es, this message translates to:
  /// **'Sin cálculo'**
  String get calidadInvalida;

  /// No description provided for @marcaFaltaTanqueada.
  ///
  /// In es, this message translates to:
  /// **'olvidaste registrar una tanqueada'**
  String get marcaFaltaTanqueada;

  /// No description provided for @marcaSaltoEstimado.
  ///
  /// In es, this message translates to:
  /// **'rodaste sin tablero una distancia aproximada'**
  String get marcaSaltoEstimado;

  /// No description provided for @marcaSaltoDesconocido.
  ///
  /// In es, this message translates to:
  /// **'rodaste sin tablero una distancia desconocida'**
  String get marcaSaltoDesconocido;

  /// No description provided for @marcaLlenoSinOdometro.
  ///
  /// In es, this message translates to:
  /// **'un tanque lleno quedó sin odómetro'**
  String get marcaLlenoSinOdometro;

  /// No description provided for @marcaDistanciaNoPositiva.
  ///
  /// In es, this message translates to:
  /// **'no hay distancia entre los dos llenados'**
  String get marcaDistanciaNoPositiva;

  /// No description provided for @marcaDistanciaCorta.
  ///
  /// In es, this message translates to:
  /// **'muy poca distancia para medir bien'**
  String get marcaDistanciaCorta;

  /// No description provided for @marcaVolumenBajo.
  ///
  /// In es, this message translates to:
  /// **'muy poco combustible para medir bien'**
  String get marcaVolumenBajo;

  /// No description provided for @marcaSinCapacidad.
  ///
  /// In es, this message translates to:
  /// **'falta la capacidad del tanque'**
  String get marcaSinCapacidad;

  /// No description provided for @comoSeCalculo.
  ///
  /// In es, this message translates to:
  /// **'Cómo se calculó'**
  String get comoSeCalculo;

  /// No description provided for @sumaDeCargas.
  ///
  /// In es, this message translates to:
  /// **'Combustible: {suma}'**
  String sumaDeCargas(String suma);

  /// No description provided for @distanciaEntreLlenos.
  ///
  /// In es, this message translates to:
  /// **'Distancia entre los dos llenados: {distancia}'**
  String distanciaEntreLlenos(String distancia);

  /// No description provided for @division.
  ///
  /// In es, this message translates to:
  /// **'{distancia} ÷ {cantidad} = {consumo} km/gal'**
  String division(String distancia, String cantidad, String consumo);

  /// No description provided for @ocurrioTanqueada.
  ///
  /// In es, this message translates to:
  /// **'¿Esta tanqueada ocurrió?'**
  String get ocurrioTanqueada;

  /// No description provided for @ocurrioTanqueadaDetalle.
  ///
  /// In es, this message translates to:
  /// **'De eso depende el consumo de los tanques vecinos.'**
  String get ocurrioTanqueadaDetalle;

  /// No description provided for @noOcurrio.
  ///
  /// In es, this message translates to:
  /// **'No, la anoté por error'**
  String get noOcurrio;

  /// No description provided for @siOcurrio.
  ///
  /// In es, this message translates to:
  /// **'Sí, pero el dato no sirve'**
  String get siOcurrio;

  /// No description provided for @gastoDetalle.
  ///
  /// In es, this message translates to:
  /// **'Parqueadero, SOAT, repuestos…'**
  String get gastoDetalle;

  /// No description provided for @lavadaDetalle.
  ///
  /// In es, this message translates to:
  /// **'Lavado y su costo'**
  String get lavadaDetalle;

  /// No description provided for @aditivoDetalle.
  ///
  /// In es, this message translates to:
  /// **'Producto, cantidad y costo'**
  String get aditivoDetalle;

  /// No description provided for @cuantoFue.
  ///
  /// In es, this message translates to:
  /// **'¿Cuánto fue?'**
  String get cuantoFue;

  /// No description provided for @ceroSiFueGratis.
  ///
  /// In es, this message translates to:
  /// **'Escribe 0 si fue gratis o en garantía'**
  String get ceroSiFueGratis;

  /// No description provided for @categoria.
  ///
  /// In es, this message translates to:
  /// **'Categoría'**
  String get categoria;

  /// No description provided for @tipoDeLavado.
  ///
  /// In es, this message translates to:
  /// **'Tipo de lavado'**
  String get tipoDeLavado;

  /// No description provided for @producto.
  ///
  /// In es, this message translates to:
  /// **'Producto'**
  String get producto;

  /// No description provided for @aplicadoA.
  ///
  /// In es, this message translates to:
  /// **'Se aplicó a'**
  String get aplicadoA;

  /// No description provided for @aplicadoCombustible.
  ///
  /// In es, this message translates to:
  /// **'Combustible'**
  String get aplicadoCombustible;

  /// No description provided for @aplicadoAceite.
  ///
  /// In es, this message translates to:
  /// **'Aceite'**
  String get aplicadoAceite;

  /// No description provided for @aplicadoRefrigerante.
  ///
  /// In es, this message translates to:
  /// **'Refrigerante'**
  String get aplicadoRefrigerante;

  /// No description provided for @aplicadoOtro.
  ///
  /// In es, this message translates to:
  /// **'Otro'**
  String get aplicadoOtro;

  /// No description provided for @cantidadOpcional.
  ///
  /// In es, this message translates to:
  /// **'Cantidad (opcional)'**
  String get cantidadOpcional;

  /// No description provided for @odometroOpcional.
  ///
  /// In es, this message translates to:
  /// **'Odómetro (opcional)'**
  String get odometroOpcional;

  /// No description provided for @descripcion.
  ///
  /// In es, this message translates to:
  /// **'Descripción'**
  String get descripcion;

  /// No description provided for @masGasto.
  ///
  /// In es, this message translates to:
  /// **'Más: descripción, fotos, periodo y reembolso'**
  String get masGasto;

  /// No description provided for @esReembolso.
  ///
  /// In es, this message translates to:
  /// **'Es un reembolso'**
  String get esReembolso;

  /// No description provided for @esReembolsoDetalle.
  ///
  /// In es, this message translates to:
  /// **'Te devolvieron este dinero: resta'**
  String get esReembolsoDetalle;

  /// No description provided for @esExtraordinario.
  ///
  /// In es, this message translates to:
  /// **'Es un gasto extraordinario'**
  String get esExtraordinario;

  /// No description provided for @esExtraordinarioDetalle.
  ///
  /// In es, this message translates to:
  /// **'No se espera que se repita'**
  String get esExtraordinarioDetalle;

  /// No description provided for @cubreUnPeriodo.
  ///
  /// In es, this message translates to:
  /// **'Cubre varios meses'**
  String get cubreUnPeriodo;

  /// No description provided for @cubreUnPeriodoDetalle.
  ///
  /// In es, this message translates to:
  /// **'Como el SOAT: se reparte en el costo por km, no en lo pagado'**
  String get cubreUnPeriodoDetalle;

  /// No description provided for @cubreDesde.
  ///
  /// In es, this message translates to:
  /// **'Desde'**
  String get cubreDesde;

  /// No description provided for @cubreHasta.
  ///
  /// In es, this message translates to:
  /// **'Hasta'**
  String get cubreHasta;

  /// No description provided for @periodoAlReves.
  ///
  /// In es, this message translates to:
  /// **'Debe terminar después de empezar'**
  String get periodoAlReves;

  /// No description provided for @mantenimientoDetalle.
  ///
  /// In es, this message translates to:
  /// **'Servicio, reparación o revisión, con repuestos y facturas'**
  String get mantenimientoDetalle;

  /// No description provided for @fallaDetalle.
  ///
  /// In es, this message translates to:
  /// **'Algo que no va bien, aunque todavía no lo arregles'**
  String get fallaDetalle;

  /// No description provided for @quePasa.
  ///
  /// In es, this message translates to:
  /// **'¿Qué le pasa?'**
  String get quePasa;

  /// No description provided for @quePasaAyuda.
  ///
  /// In es, this message translates to:
  /// **'Por ejemplo: se apaga en los semáforos'**
  String get quePasaAyuda;

  /// No description provided for @gravedadFalla.
  ///
  /// In es, this message translates to:
  /// **'¿Qué tan grave es?'**
  String get gravedadFalla;

  /// No description provided for @gravedadLeve.
  ///
  /// In es, this message translates to:
  /// **'Leve: se puede usar igual'**
  String get gravedadLeve;

  /// No description provided for @gravedadModerada.
  ///
  /// In es, this message translates to:
  /// **'Hay que revisarla pronto'**
  String get gravedadModerada;

  /// No description provided for @gravedadDetiene.
  ///
  /// In es, this message translates to:
  /// **'Así no se puede usar'**
  String get gravedadDetiene;

  /// No description provided for @parteDeMoto.
  ///
  /// In es, this message translates to:
  /// **'Parte de la moto (opcional)'**
  String get parteDeMoto;

  /// No description provided for @parteMotor.
  ///
  /// In es, this message translates to:
  /// **'Motor'**
  String get parteMotor;

  /// No description provided for @parteCombustible.
  ///
  /// In es, this message translates to:
  /// **'Combustible'**
  String get parteCombustible;

  /// No description provided for @parteTransmision.
  ///
  /// In es, this message translates to:
  /// **'Transmisión y embrague'**
  String get parteTransmision;

  /// No description provided for @parteFrenos.
  ///
  /// In es, this message translates to:
  /// **'Frenos'**
  String get parteFrenos;

  /// No description provided for @parteRuedas.
  ///
  /// In es, this message translates to:
  /// **'Llantas y ruedas'**
  String get parteRuedas;

  /// No description provided for @parteDireccion.
  ///
  /// In es, this message translates to:
  /// **'Dirección y suspensión'**
  String get parteDireccion;

  /// No description provided for @parteElectrico.
  ///
  /// In es, this message translates to:
  /// **'Batería y eléctrico'**
  String get parteElectrico;

  /// No description provided for @parteCarroceria.
  ///
  /// In es, this message translates to:
  /// **'Chasis y carrocería'**
  String get parteCarroceria;

  /// No description provided for @fallaGuardada.
  ///
  /// In es, this message translates to:
  /// **'Falla guardada. Queda pendiente hasta que la arregles.'**
  String get fallaGuardada;

  /// No description provided for @fallaPendiente.
  ///
  /// In es, this message translates to:
  /// **'Sin arreglar'**
  String get fallaPendiente;

  /// No description provided for @fallaArreglada.
  ///
  /// In es, this message translates to:
  /// **'Arreglada'**
  String get fallaArreglada;

  /// No description provided for @fallaArregladaCon.
  ///
  /// In es, this message translates to:
  /// **'{que}, {fecha}'**
  String fallaArregladaCon(String que, String fecha);

  /// No description provided for @yaSeArreglo.
  ///
  /// In es, this message translates to:
  /// **'Ya se arregló'**
  String get yaSeArreglo;

  /// No description provided for @siguePendiente.
  ///
  /// In es, this message translates to:
  /// **'Sigue sin arreglar'**
  String get siguePendiente;

  /// No description provided for @fallaResuelta.
  ///
  /// In es, this message translates to:
  /// **'Falla arreglada'**
  String get fallaResuelta;

  /// No description provided for @fallaReabierta.
  ///
  /// In es, this message translates to:
  /// **'Vuelve a estar pendiente'**
  String get fallaReabierta;

  /// No description provided for @fallasFiltro.
  ///
  /// In es, this message translates to:
  /// **'Fallas sin arreglar ({n})'**
  String fallasFiltro(int n);

  /// No description provided for @fallasPendientes.
  ///
  /// In es, this message translates to:
  /// **'{n, plural, =1{1 falla sin arreglar} other{{n} fallas sin arreglar}}'**
  String fallasPendientes(int n);

  /// No description provided for @comoSeArreglo.
  ///
  /// In es, this message translates to:
  /// **'¿Cómo se arregló?'**
  String get comoSeArreglo;

  /// No description provided for @registrarReparacion.
  ///
  /// In es, this message translates to:
  /// **'Registrar la reparación'**
  String get registrarReparacion;

  /// No description provided for @registrarReparacionDetalle.
  ///
  /// In es, this message translates to:
  /// **'Lo que se hizo, los repuestos y el costo'**
  String get registrarReparacionDetalle;

  /// No description provided for @yaAnotado.
  ///
  /// In es, this message translates to:
  /// **'Un mantenimiento que ya anotaste'**
  String get yaAnotado;

  /// No description provided for @arreglaFalla.
  ///
  /// In es, this message translates to:
  /// **'Arregla la falla: {sintoma}'**
  String arreglaFalla(String sintoma);

  /// No description provided for @porKm.
  ///
  /// In es, this message translates to:
  /// **'{importe} /km'**
  String porKm(String importe);

  /// No description provided for @grupoCombustible.
  ///
  /// In es, this message translates to:
  /// **'Combustible'**
  String get grupoCombustible;

  /// No description provided for @grupoMantenimiento.
  ///
  /// In es, this message translates to:
  /// **'Mantenimiento'**
  String get grupoMantenimiento;

  /// No description provided for @grupoOperacion.
  ///
  /// In es, this message translates to:
  /// **'Operación'**
  String get grupoOperacion;

  /// No description provided for @grupoPropiedad.
  ///
  /// In es, this message translates to:
  /// **'SOAT, impuestos, accesorios…'**
  String get grupoPropiedad;

  /// No description provided for @rangoMes.
  ///
  /// In es, this message translates to:
  /// **'Mes'**
  String get rangoMes;

  /// No description provided for @rangoTrimestre.
  ///
  /// In es, this message translates to:
  /// **'Trimestre'**
  String get rangoTrimestre;

  /// No description provided for @rangoAnio.
  ///
  /// In es, this message translates to:
  /// **'Año'**
  String get rangoAnio;

  /// No description provided for @rangoTodo.
  ///
  /// In es, this message translates to:
  /// **'Todo'**
  String get rangoTodo;

  /// No description provided for @entreFechas.
  ///
  /// In es, this message translates to:
  /// **'{desde} a {hasta}'**
  String entreFechas(String desde, String hasta);

  /// No description provided for @periodoAnterior.
  ///
  /// In es, this message translates to:
  /// **'Periodo anterior'**
  String get periodoAnterior;

  /// No description provided for @periodoSiguiente.
  ///
  /// In es, this message translates to:
  /// **'Periodo siguiente'**
  String get periodoSiguiente;

  /// No description provided for @baseCaja.
  ///
  /// In es, this message translates to:
  /// **'Caja'**
  String get baseCaja;

  /// No description provided for @baseCausado.
  ///
  /// In es, this message translates to:
  /// **'Causado'**
  String get baseCausado;

  /// No description provided for @baseCajaDetalle.
  ///
  /// In es, this message translates to:
  /// **'Lo que pagaste en esas fechas.'**
  String get baseCajaDetalle;

  /// No description provided for @baseCausadoDetalle.
  ///
  /// In es, this message translates to:
  /// **'Lo que le corresponde a esas fechas: un SOAT se reparte entre los meses que cubre.'**
  String get baseCausadoDetalle;

  /// No description provided for @rodastePoco.
  ///
  /// In es, this message translates to:
  /// **'Rodaste muy poco para calcular el costo por km.'**
  String get rodastePoco;

  /// No description provided for @faltanLecturas.
  ///
  /// In es, this message translates to:
  /// **'Faltan lecturas del odómetro en estas fechas.'**
  String get faltanLecturas;

  /// No description provided for @operativoDe.
  ///
  /// In es, this message translates to:
  /// **'{total} en {distancia} · {n, plural, =1{1 pago} other{{n} pagos}}'**
  String operativoDe(String total, String distancia, int n);

  /// No description provided for @soloMedido.
  ///
  /// In es, this message translates to:
  /// **'Medido de {fechas}, donde hay lecturas del odómetro.'**
  String soloMedido(String fechas);

  /// No description provided for @totalOperativo.
  ///
  /// In es, this message translates to:
  /// **'En total: {total}'**
  String totalOperativo(String total);

  /// No description provided for @sinContar.
  ///
  /// In es, this message translates to:
  /// **'Sin contar: {que}'**
  String sinContar(String que);

  /// No description provided for @propiedadAparte.
  ///
  /// In es, this message translates to:
  /// **'Tener la moto'**
  String get propiedadAparte;

  /// No description provided for @propiedadAparteDetalle.
  ///
  /// In es, this message translates to:
  /// **'Va aparte: no suma en el costo de arriba.'**
  String get propiedadAparteDetalle;

  /// No description provided for @queSeCuenta.
  ///
  /// In es, this message translates to:
  /// **'Qué se cuenta'**
  String get queSeCuenta;

  /// No description provided for @recurrentes.
  ///
  /// In es, this message translates to:
  /// **'Recurrentes'**
  String get recurrentes;

  /// No description provided for @extraordinarios.
  ///
  /// In es, this message translates to:
  /// **'Extraordinarios'**
  String get extraordinarios;

  /// No description provided for @compararCon.
  ///
  /// In es, this message translates to:
  /// **'Comparar con'**
  String get compararCon;

  /// No description provided for @contraAnterior.
  ///
  /// In es, this message translates to:
  /// **'El periodo anterior'**
  String get contraAnterior;

  /// No description provided for @contraAnioPasado.
  ///
  /// In es, this message translates to:
  /// **'Hace un año'**
  String get contraAnioPasado;

  /// No description provided for @sinPeriodoAnterior.
  ///
  /// In es, this message translates to:
  /// **'Entonces todavía no anotabas nada.'**
  String get sinPeriodoAnterior;

  /// No description provided for @mismosDias.
  ///
  /// In es, this message translates to:
  /// **'Los mismos días: {fechas}'**
  String mismosDias(String fechas);

  /// No description provided for @noSeCompara.
  ///
  /// In es, this message translates to:
  /// **'No se puede comparar. {motivo}'**
  String noSeCompara(String motivo);

  /// No description provided for @casiIgual.
  ///
  /// In es, this message translates to:
  /// **'Casi igual por km'**
  String get casiIgual;

  /// No description provided for @masPorKm.
  ///
  /// In es, this message translates to:
  /// **'{pct} más por km'**
  String masPorKm(String pct);

  /// No description provided for @menosPorKm.
  ///
  /// In es, this message translates to:
  /// **'{pct} menos por km'**
  String menosPorKm(String pct);

  /// No description provided for @diferenciaPorKm.
  ///
  /// In es, this message translates to:
  /// **'{importe} por km'**
  String diferenciaPorKm(String importe);

  /// No description provided for @queElAnterior.
  ///
  /// In es, this message translates to:
  /// **'{delta} frente a los mismos días del trimestre anterior'**
  String queElAnterior(String delta);

  /// No description provided for @noEsTendencia.
  ///
  /// In es, this message translates to:
  /// **'Es la diferencia entre dos periodos. Con dos no se puede decir que algo mejora o empeora.'**
  String get noEsTendencia;

  /// No description provided for @costoTotal.
  ///
  /// In es, this message translates to:
  /// **'Costo total de propiedad'**
  String get costoTotal;

  /// No description provided for @costoTotalDetalle.
  ///
  /// In es, this message translates to:
  /// **'Lo que perdió de valor más todo lo gastado'**
  String get costoTotalDetalle;

  /// No description provided for @sinDepreciacion.
  ///
  /// In es, this message translates to:
  /// **'Sin depreciación: solo lo que has anotado'**
  String get sinDepreciacion;

  /// No description provided for @conDepreciacion.
  ///
  /// In es, this message translates to:
  /// **'Con lo que perdió de valor'**
  String get conDepreciacion;

  /// No description provided for @faltaPrecioDeCompra.
  ///
  /// In es, this message translates to:
  /// **'Falta lo que te costó la moto y lo que vale hoy.'**
  String get faltaPrecioDeCompra;

  /// No description provided for @faltaValorActual.
  ///
  /// In es, this message translates to:
  /// **'Falta lo que vale la moto hoy.'**
  String get faltaValorActual;

  /// No description provided for @faltaOdometroDeCompra.
  ///
  /// In es, this message translates to:
  /// **'Falta el odómetro que marcaba al comprarla, o no cuadra con tus registros.'**
  String get faltaOdometroDeCompra;

  /// No description provided for @agregarCompra.
  ///
  /// In es, this message translates to:
  /// **'Agregar la compra'**
  String get agregarCompra;

  /// No description provided for @cambiarCompra.
  ///
  /// In es, this message translates to:
  /// **'Cambiar la compra o el valor'**
  String get cambiarCompra;

  /// No description provided for @loQuePerdio.
  ///
  /// In es, this message translates to:
  /// **'Perdió de valor'**
  String get loQuePerdio;

  /// No description provided for @gastosAnotados.
  ///
  /// In es, this message translates to:
  /// **'Gastos anotados'**
  String get gastosAnotados;

  /// No description provided for @total.
  ///
  /// In es, this message translates to:
  /// **'Total'**
  String get total;

  /// No description provided for @rodadoDesde.
  ///
  /// In es, this message translates to:
  /// **'Rodado desde el {fecha}'**
  String rodadoDesde(String fecha);

  /// No description provided for @compraNoSeSuma.
  ///
  /// In es, this message translates to:
  /// **'El precio de compra no se suma aparte: lo que perdió de valor ya es la parte de la compra que gastaste.'**
  String get compraNoSeSuma;

  /// No description provided for @faltanGastosAntes.
  ///
  /// In es, this message translates to:
  /// **'Empezaste a anotar el {fecha}: los gastos de antes no están.'**
  String faltanGastosAntes(String fecha);

  /// No description provided for @compraYValor.
  ///
  /// In es, this message translates to:
  /// **'Compra y valor'**
  String get compraYValor;

  /// No description provided for @compraYValorResumen.
  ///
  /// In es, this message translates to:
  /// **'Para saber cuánto cuesta tenerla'**
  String get compraYValorResumen;

  /// No description provided for @compraYValorDetalle.
  ///
  /// In es, this message translates to:
  /// **'Todo es opcional. Sirve para el costo total de propiedad.'**
  String get compraYValorDetalle;

  /// No description provided for @precioDeCompra.
  ///
  /// In es, this message translates to:
  /// **'Precio de compra'**
  String get precioDeCompra;

  /// No description provided for @precioDeCompraAyuda.
  ///
  /// In es, this message translates to:
  /// **'No la anotes también como gasto: se contaría dos veces.'**
  String get precioDeCompraAyuda;

  /// No description provided for @fechaDeCompra.
  ///
  /// In es, this message translates to:
  /// **'Fecha de compra'**
  String get fechaDeCompra;

  /// No description provided for @odometroDeCompra.
  ///
  /// In es, this message translates to:
  /// **'Odómetro al comprarla'**
  String get odometroDeCompra;

  /// No description provided for @odometroDeCompraAyuda.
  ///
  /// In es, this message translates to:
  /// **'0 si era nueva'**
  String get odometroDeCompraAyuda;

  /// No description provided for @valorActual.
  ///
  /// In es, this message translates to:
  /// **'Vale hoy'**
  String get valorActual;

  /// No description provided for @valorActualAyuda.
  ///
  /// In es, this message translates to:
  /// **'Lo que crees que te darían por ella. Rodaje no lo estima.'**
  String get valorActualAyuda;

  /// No description provided for @valorActualDel.
  ///
  /// In es, this message translates to:
  /// **'Vale hoy, según lo que dijiste el {fecha}'**
  String valorActualDel(String fecha);

  /// No description provided for @alertas.
  ///
  /// In es, this message translates to:
  /// **'Alertas'**
  String get alertas;

  /// No description provided for @alertasPorRevisar.
  ///
  /// In es, this message translates to:
  /// **'{n, plural, =1{1 alerta por revisar} other{{n} alertas por revisar}}'**
  String alertasPorRevisar(int n);

  /// No description provided for @nadaFueraDeLoHabitual.
  ///
  /// In es, this message translates to:
  /// **'Nada fuera de lo habitual en lo que se puede revisar.'**
  String get nadaFueraDeLoHabitual;

  /// No description provided for @consumoSeRevisaDesde.
  ///
  /// In es, this message translates to:
  /// **'El consumo se revisa desde el tanque válido número {desde}; llevas {n}.'**
  String consumoSeRevisaDesde(int desde, int n);

  /// No description provided for @alertasNuevas.
  ///
  /// In es, this message translates to:
  /// **'Por revisar'**
  String get alertasNuevas;

  /// No description provided for @alertasConfirmadas.
  ///
  /// In es, this message translates to:
  /// **'Confirmadas'**
  String get alertasConfirmadas;

  /// No description provided for @alertasAnteriores.
  ///
  /// In es, this message translates to:
  /// **'Anteriores ({n})'**
  String alertasAnteriores(int n);

  /// No description provided for @queSeRevisa.
  ///
  /// In es, this message translates to:
  /// **'Qué se revisa'**
  String get queSeRevisa;

  /// No description provided for @revisaConsumo.
  ///
  /// In es, this message translates to:
  /// **'Consumo: cada tanque frente a los 8 anteriores, desde el tanque válido número {desde}.'**
  String revisaConsumo(int desde);

  /// No description provided for @revisaTendencia.
  ///
  /// In es, this message translates to:
  /// **'Tendencia del consumo: los últimos {n} tanques.'**
  String revisaTendencia(int n);

  /// No description provided for @revisaPiezas.
  ///
  /// In es, this message translates to:
  /// **'Repuestos: si uno dura menos de la mitad de su plan o de lo que duró antes.'**
  String get revisaPiezas;

  /// No description provided for @revisaReparaciones.
  ///
  /// In es, this message translates to:
  /// **'Reparaciones: los últimos {reciente} frente a los {previo} anteriores.'**
  String revisaReparaciones(String reciente, String previo);

  /// No description provided for @revisaMantenimiento.
  ///
  /// In es, this message translates to:
  /// **'Mantenimientos vencidos según tus planes.'**
  String get revisaMantenimiento;

  /// No description provided for @revisaGasto.
  ///
  /// In es, this message translates to:
  /// **'Gasto: el último mes completo frente a los anteriores, con al menos {n} meses.'**
  String revisaGasto(int n);

  /// No description provided for @noEsDiagnostico.
  ///
  /// In es, this message translates to:
  /// **'Es una diferencia estadística, no un diagnóstico.'**
  String get noEsDiagnostico;

  /// No description provided for @detectadaEl.
  ///
  /// In es, this message translates to:
  /// **'detectada el {fecha}'**
  String detectadaEl(String fecha);

  /// No description provided for @alertaNoEsta.
  ///
  /// In es, this message translates to:
  /// **'Esta alerta ya no está.'**
  String get alertaNoEsta;

  /// No description provided for @nivelInformativo.
  ///
  /// In es, this message translates to:
  /// **'Para tener en cuenta'**
  String get nivelInformativo;

  /// No description provided for @nivelAdvertencia.
  ///
  /// In es, this message translates to:
  /// **'Advertencia'**
  String get nivelAdvertencia;

  /// No description provided for @nivelPrioritaria.
  ///
  /// In es, this message translates to:
  /// **'Atención prioritaria'**
  String get nivelPrioritaria;

  /// No description provided for @estadoNueva.
  ///
  /// In es, this message translates to:
  /// **'Por revisar'**
  String get estadoNueva;

  /// No description provided for @estadoConfirmada.
  ///
  /// In es, this message translates to:
  /// **'Es real'**
  String get estadoConfirmada;

  /// No description provided for @estadoConfirmadaPasada.
  ///
  /// In es, this message translates to:
  /// **'Es real; ya no se cumple'**
  String get estadoConfirmadaPasada;

  /// No description provided for @estadoDescartada.
  ///
  /// In es, this message translates to:
  /// **'Descartada'**
  String get estadoDescartada;

  /// No description provided for @estadoDescartadaPor.
  ///
  /// In es, this message translates to:
  /// **'Descartada: {razon}'**
  String estadoDescartadaPor(String razon);

  /// No description provided for @estadoResuelta.
  ///
  /// In es, this message translates to:
  /// **'Resuelta'**
  String get estadoResuelta;

  /// No description provided for @estadoObsoleta.
  ///
  /// In es, this message translates to:
  /// **'Ya no se cumple'**
  String get estadoObsoleta;

  /// No description provided for @razonTrafico.
  ///
  /// In es, this message translates to:
  /// **'Tráfico'**
  String get razonTrafico;

  /// No description provided for @razonTerreno.
  ///
  /// In es, this message translates to:
  /// **'Montaña o destapado'**
  String get razonTerreno;

  /// No description provided for @razonClima.
  ///
  /// In es, this message translates to:
  /// **'Clima'**
  String get razonClima;

  /// No description provided for @razonCarga.
  ///
  /// In es, this message translates to:
  /// **'Carga o parrillero'**
  String get razonCarga;

  /// No description provided for @razonRegistroErrado.
  ///
  /// In es, this message translates to:
  /// **'Un registro está mal'**
  String get razonRegistroErrado;

  /// No description provided for @razonOtra.
  ///
  /// In es, this message translates to:
  /// **'Otra razón'**
  String get razonOtra;

  /// No description provided for @alertaPico.
  ///
  /// In es, this message translates to:
  /// **'Consumo por encima de lo habitual'**
  String get alertaPico;

  /// No description provided for @alertaTendencia.
  ///
  /// In es, this message translates to:
  /// **'El consumo viene subiendo'**
  String get alertaTendencia;

  /// No description provided for @alertaPieza.
  ///
  /// In es, this message translates to:
  /// **'{pieza} dura menos de lo esperado'**
  String alertaPieza(String pieza);

  /// No description provided for @alertaCorrectivos.
  ///
  /// In es, this message translates to:
  /// **'Más reparaciones que antes'**
  String get alertaCorrectivos;

  /// No description provided for @alertaOmitido.
  ///
  /// In es, this message translates to:
  /// **'Vencido: {trabajo}'**
  String alertaOmitido(String trabajo);

  /// No description provided for @alertaGasto.
  ///
  /// In es, this message translates to:
  /// **'Gastaste más que de costumbre en {mes}'**
  String alertaGasto(String mes);

  /// No description provided for @detectadoPico.
  ///
  /// In es, this message translates to:
  /// **'El último tanque rindió {observado} km/gal; lo habitual en tu moto son {habitual}. Gasta un {pct} más por km.'**
  String detectadoPico(String observado, String habitual, String pct);

  /// No description provided for @tanquesSeguidos.
  ///
  /// In es, this message translates to:
  /// **'{n, plural, =1{Pasó en un tanque.} other{Pasó en {n} tanques seguidos.}}'**
  String tanquesSeguidos(int n);

  /// No description provided for @comparadoConTanques.
  ///
  /// In es, this message translates to:
  /// **'Comparado con tus {n} tanques anteriores.'**
  String comparadoConTanques(int n);

  /// No description provided for @detectadoTendencia.
  ///
  /// In es, this message translates to:
  /// **'En tus últimos {n} tanques el consumo subió de forma sostenida, cerca de un {pct} en total.'**
  String detectadoTendencia(int n, String pct);

  /// No description provided for @porAzar.
  ///
  /// In es, this message translates to:
  /// **'Si nada hubiera cambiado, algo así saldría por azar un {p} de las veces.'**
  String porAzar(String p);

  /// No description provided for @detectadoPieza.
  ///
  /// In es, this message translates to:
  /// **'La última duró {duracion}; se esperaban unos {esperada}.'**
  String detectadoPieza(String duracion, String esperada);

  /// No description provided for @vecesSeguidas.
  ///
  /// In es, this message translates to:
  /// **'{n, plural, =1{Pasó una vez.} other{Pasó {n} veces seguidas.}}'**
  String vecesSeguidas(int n);

  /// No description provided for @detectadoCorrectivos.
  ///
  /// In es, this message translates to:
  /// **'{recientes} reparaciones en los últimos {kmRecientes}; antes, {previos} en {kmPrevios}.'**
  String detectadoCorrectivos(
    int recientes,
    String kmRecientes,
    int previos,
    String kmPrevios,
  );

  /// No description provided for @detectadoOmitido.
  ///
  /// In es, this message translates to:
  /// **'Se pasó un {pct} de su intervalo.'**
  String detectadoOmitido(String pct);

  /// No description provided for @pasadoKm.
  ///
  /// In es, this message translates to:
  /// **'Lleva {km} de más.'**
  String pasadoKm(String km);

  /// No description provided for @pasadoDias.
  ///
  /// In es, this message translates to:
  /// **'{n, plural, =1{Lleva 1 día de más.} other{Lleva {n} días de más.}}'**
  String pasadoDias(int n);

  /// No description provided for @detectadoGasto.
  ///
  /// In es, this message translates to:
  /// **'En {mes} lo recurrente sumó {importe}, un {pct} más que lo habitual ({habitual}).'**
  String detectadoGasto(
    String mes,
    String importe,
    String habitual,
    String pct,
  );

  /// No description provided for @comparadoConMeses.
  ///
  /// In es, this message translates to:
  /// **'Comparado con {n} meses anteriores, en costo causado y sin extraordinarios.'**
  String comparadoConMeses(int n);

  /// No description provided for @queSeDetecto.
  ///
  /// In es, this message translates to:
  /// **'Qué se detectó'**
  String get queSeDetecto;

  /// No description provided for @registrosDeLaAlerta.
  ///
  /// In es, this message translates to:
  /// **'Registros'**
  String get registrosDeLaAlerta;

  /// No description provided for @comparadoConRegistros.
  ///
  /// In es, this message translates to:
  /// **'{n, plural, =1{Comparado con 1 registro} other{Comparado con {n} registros}}'**
  String comparadoConRegistros(int n);

  /// No description provided for @causasPosibles.
  ///
  /// In es, this message translates to:
  /// **'Causas posibles'**
  String get causasPosibles;

  /// No description provided for @causasSinOrden.
  ///
  /// In es, this message translates to:
  /// **'Sin orden de probabilidad: no hay datos para estimarla.'**
  String get causasSinOrden;

  /// No description provided for @queInspeccionar.
  ///
  /// In es, this message translates to:
  /// **'Qué inspeccionar'**
  String get queInspeccionar;

  /// No description provided for @queHacer.
  ///
  /// In es, this message translates to:
  /// **'Qué hacer'**
  String get queHacer;

  /// No description provided for @esReal.
  ///
  /// In es, this message translates to:
  /// **'Es real'**
  String get esReal;

  /// No description provided for @hayUnaRazon.
  ///
  /// In es, this message translates to:
  /// **'Hay una razón'**
  String get hayUnaRazon;

  /// No description provided for @listo.
  ///
  /// In es, this message translates to:
  /// **'Listo'**
  String get listo;

  /// No description provided for @cualRazon.
  ///
  /// In es, this message translates to:
  /// **'¿Qué lo explica?'**
  String get cualRazon;

  /// No description provided for @causaPresion.
  ///
  /// In es, this message translates to:
  /// **'Llantas con poca presión'**
  String get causaPresion;

  /// No description provided for @causaFiltroAire.
  ///
  /// In es, this message translates to:
  /// **'Filtro de aire sucio'**
  String get causaFiltroAire;

  /// No description provided for @causaFreno.
  ///
  /// In es, this message translates to:
  /// **'Un freno que roza'**
  String get causaFreno;

  /// No description provided for @causaCadena.
  ///
  /// In es, this message translates to:
  /// **'Cadena seca o muy tensa'**
  String get causaCadena;

  /// No description provided for @causaBujia.
  ///
  /// In es, this message translates to:
  /// **'Bujía gastada'**
  String get causaBujia;

  /// No description provided for @causaMezcla.
  ///
  /// In es, this message translates to:
  /// **'Mezcla o inyección desajustada'**
  String get causaMezcla;

  /// No description provided for @causaTrafico.
  ///
  /// In es, this message translates to:
  /// **'Tráfico, clima o carga'**
  String get causaTrafico;

  /// No description provided for @causaDeFondo.
  ///
  /// In es, this message translates to:
  /// **'Una causa de fondo sin resolver'**
  String get causaDeFondo;

  /// No description provided for @causaCalidad.
  ///
  /// In es, this message translates to:
  /// **'La calidad del repuesto'**
  String get causaCalidad;

  /// No description provided for @causaInstalacion.
  ///
  /// In es, this message translates to:
  /// **'La instalación o el ajuste'**
  String get causaInstalacion;

  /// No description provided for @causaCondiciones.
  ///
  /// In es, this message translates to:
  /// **'Las condiciones de uso'**
  String get causaCondiciones;

  /// No description provided for @causaDesgaste.
  ///
  /// In es, this message translates to:
  /// **'Desgaste general'**
  String get causaDesgaste;

  /// No description provided for @causaPreventivo.
  ///
  /// In es, this message translates to:
  /// **'Poco mantenimiento preventivo'**
  String get causaPreventivo;

  /// No description provided for @causaUso.
  ///
  /// In es, this message translates to:
  /// **'Un uso más exigente'**
  String get causaUso;

  /// No description provided for @componenteLlantas.
  ///
  /// In es, this message translates to:
  /// **'Llantas'**
  String get componenteLlantas;

  /// No description provided for @componenteFiltroAire.
  ///
  /// In es, this message translates to:
  /// **'Filtro de aire'**
  String get componenteFiltroAire;

  /// No description provided for @componenteFrenos.
  ///
  /// In es, this message translates to:
  /// **'Frenos'**
  String get componenteFrenos;

  /// No description provided for @componenteCadena.
  ///
  /// In es, this message translates to:
  /// **'Cadena'**
  String get componenteCadena;

  /// No description provided for @componenteBujia.
  ///
  /// In es, this message translates to:
  /// **'Bujía'**
  String get componenteBujia;

  /// No description provided for @hacerPresion.
  ///
  /// In es, this message translates to:
  /// **'Mide la presión de las llantas en frío.'**
  String get hacerPresion;

  /// No description provided for @hacerFiltroAire.
  ///
  /// In es, this message translates to:
  /// **'Revisa el filtro de aire.'**
  String get hacerFiltroAire;

  /// No description provided for @hacerRueda.
  ///
  /// In es, this message translates to:
  /// **'Levanta cada rueda y gírala: debe girar libre.'**
  String get hacerRueda;

  /// No description provided for @hacerRegistros.
  ///
  /// In es, this message translates to:
  /// **'Revisa que los registros estén bien.'**
  String get hacerRegistros;

  /// No description provided for @hacerSistema.
  ///
  /// In es, this message translates to:
  /// **'Revisa todo el sistema, no solo la pieza.'**
  String get hacerSistema;

  /// No description provided for @hacerMarca.
  ///
  /// In es, this message translates to:
  /// **'Compara la marca y la referencia con las anteriores.'**
  String get hacerMarca;

  /// No description provided for @hacerRevision.
  ///
  /// In es, this message translates to:
  /// **'Haz una revisión general.'**
  String get hacerRevision;

  /// No description provided for @hacerPlanes.
  ///
  /// In es, this message translates to:
  /// **'Revisa tus planes de mantenimiento.'**
  String get hacerPlanes;

  /// No description provided for @hacerProgramar.
  ///
  /// In es, this message translates to:
  /// **'Programa el mantenimiento.'**
  String get hacerProgramar;

  /// No description provided for @hacerRegistrar.
  ///
  /// In es, this message translates to:
  /// **'Si ya lo hiciste, regístralo.'**
  String get hacerRegistrar;

  /// No description provided for @hacerGastos.
  ///
  /// In es, this message translates to:
  /// **'Revisa los gastos del mes.'**
  String get hacerGastos;

  /// No description provided for @consejos.
  ///
  /// In es, this message translates to:
  /// **'Consejos'**
  String get consejos;

  /// No description provided for @consejosResumen.
  ///
  /// In es, this message translates to:
  /// **'Según la ficha de la moto y cómo la usas'**
  String get consejosResumen;

  /// No description provided for @comoLaUsas.
  ///
  /// In es, this message translates to:
  /// **'¿Cómo usas la moto?'**
  String get comoLaUsas;

  /// No description provided for @faltaFichaConsejos.
  ///
  /// In es, this message translates to:
  /// **'Completa la transmisión y la alimentación en la ficha para ver los consejos que le aplican.'**
  String get faltaFichaConsejos;

  /// No description provided for @mandaElManual.
  ///
  /// In es, this message translates to:
  /// **'Son consejos generales. Si el manual de tu moto dice otra cosa, manda el manual.'**
  String get mandaElManual;

  /// No description provided for @verConsejo.
  ///
  /// In es, this message translates to:
  /// **'Ver el consejo'**
  String get verConsejo;

  /// No description provided for @usoCiudad.
  ///
  /// In es, this message translates to:
  /// **'Ciudad'**
  String get usoCiudad;

  /// No description provided for @usoCarretera.
  ///
  /// In es, this message translates to:
  /// **'Carretera'**
  String get usoCarretera;

  /// No description provided for @usoDestapado.
  ///
  /// In es, this message translates to:
  /// **'Destapado'**
  String get usoDestapado;

  /// No description provided for @usoLluvia.
  ///
  /// In es, this message translates to:
  /// **'Lluvia'**
  String get usoLluvia;

  /// No description provided for @usoCosta.
  ///
  /// In es, this message translates to:
  /// **'Costa'**
  String get usoCosta;

  /// No description provided for @usoCarga.
  ///
  /// In es, this message translates to:
  /// **'Con carga o parrillero'**
  String get usoCarga;

  /// No description provided for @usoPocoUso.
  ///
  /// In es, this message translates to:
  /// **'Pasa días quieta'**
  String get usoPocoUso;

  /// No description provided for @porQueGeneral.
  ///
  /// In es, this message translates to:
  /// **'Para todas las motos'**
  String get porQueGeneral;

  /// No description provided for @porQueTransmision.
  ///
  /// In es, this message translates to:
  /// **'Porque tu moto tiene {transmision}'**
  String porQueTransmision(String transmision);

  /// No description provided for @porQueAlimentacion.
  ///
  /// In es, this message translates to:
  /// **'Porque tu moto tiene {alimentacion}'**
  String porQueAlimentacion(String alimentacion);

  /// No description provided for @porQueUso.
  ///
  /// In es, this message translates to:
  /// **'Porque la usas: {usos}'**
  String porQueUso(String usos);

  /// No description provided for @consejoPresion.
  ///
  /// In es, this message translates to:
  /// **'Presión de las llantas'**
  String get consejoPresion;

  /// No description provided for @consejoPresionTexto.
  ///
  /// In es, this message translates to:
  /// **'Mídela en frío, antes de rodar, y compárala con la del manual o la etiqueta de la moto. Con poca presión la moto gasta más, frena peor y la llanta se gasta por los bordes.'**
  String get consejoPresionTexto;

  /// No description provided for @consejoRuedaLibre.
  ///
  /// In es, this message translates to:
  /// **'Una rueda que no gira libre'**
  String get consejoRuedaLibre;

  /// No description provided for @consejoRuedaLibreTexto.
  ///
  /// In es, this message translates to:
  /// **'Con la moto en el soporte, levanta cada rueda y gírala con la mano. Si se frena sola, puede ser un freno que roza o un rodamiento: hace gastar más y calienta el freno.'**
  String get consejoRuedaLibreTexto;

  /// No description provided for @consejoFiltroAire.
  ///
  /// In es, this message translates to:
  /// **'Filtro de aire'**
  String get consejoFiltroAire;

  /// No description provided for @consejoFiltroAireTexto.
  ///
  /// In es, this message translates to:
  /// **'Un filtro sucio ahoga el motor y sube el consumo. Revísalo cuando lo indique el manual, y más seguido si ruedas con polvo.'**
  String get consejoFiltroAireTexto;

  /// No description provided for @consejoLlenado.
  ///
  /// In es, this message translates to:
  /// **'Llenar siempre igual'**
  String get consejoLlenado;

  /// No description provided for @consejoLlenadoTexto.
  ///
  /// In es, this message translates to:
  /// **'Llena el tanque hasta el mismo punto cada vez y anota el odómetro: así el consumo que calcula Rodaje se acerca más al real.'**
  String get consejoLlenadoTexto;

  /// No description provided for @consejoCadenaLubricar.
  ///
  /// In es, this message translates to:
  /// **'Lubricar la cadena'**
  String get consejoCadenaLubricar;

  /// No description provided for @consejoCadenaLubricarTexto.
  ///
  /// In es, this message translates to:
  /// **'Lubrícala limpia y tibia, después de rodar o de lavarla, y quita el exceso para que no recoja tierra. Una cadena seca se estira y gasta los piñones.'**
  String get consejoCadenaLubricarTexto;

  /// No description provided for @consejoCadenaHolgura.
  ///
  /// In es, this message translates to:
  /// **'Holgura de la cadena'**
  String get consejoCadenaHolgura;

  /// No description provided for @consejoCadenaHolguraTexto.
  ///
  /// In es, this message translates to:
  /// **'Mide la holgura como indica el manual. Muy tensa castiga los rodamientos y los piñones; muy floja puede saltarse. Al ajustarla, revisa que la rueda quede alineada.'**
  String get consejoCadenaHolguraTexto;

  /// No description provided for @consejoCadenaBarro.
  ///
  /// In es, this message translates to:
  /// **'Cadena con barro o lluvia'**
  String get consejoCadenaBarro;

  /// No description provided for @consejoCadenaBarroTexto.
  ///
  /// In es, this message translates to:
  /// **'El agua y el barro le quitan el lubricante. Después de rodar así, límpiala y vuelve a lubricarla.'**
  String get consejoCadenaBarroTexto;

  /// No description provided for @consejoCorrea.
  ///
  /// In es, this message translates to:
  /// **'Correa de transmisión'**
  String get consejoCorrea;

  /// No description provided for @consejoCorreaTexto.
  ///
  /// In es, this message translates to:
  /// **'Revisa su tensión y que no tenga grietas ni dientes dañados cuando lo indique el manual. Una piedra atrapada puede cortarla.'**
  String get consejoCorreaTexto;

  /// No description provided for @consejoCardan.
  ///
  /// In es, this message translates to:
  /// **'Cardán'**
  String get consejoCardan;

  /// No description provided for @consejoCardanTexto.
  ///
  /// In es, this message translates to:
  /// **'No lleva cadena que lubricar, pero su aceite tiene su propio cambio en el manual. Una fuga o un ruido nuevo al acelerar merecen revisión.'**
  String get consejoCardanTexto;

  /// No description provided for @consejoVariador.
  ///
  /// In es, this message translates to:
  /// **'Variador'**
  String get consejoVariador;

  /// No description provided for @consejoVariadorTexto.
  ///
  /// In es, this message translates to:
  /// **'La correa y los rodillos del variador se gastan con el uso. Revísalos cuando lo indique el manual, o antes si la moto patina, vibra al arrancar o acelera menos.'**
  String get consejoVariadorTexto;

  /// No description provided for @consejoCarburadorQuieta.
  ///
  /// In es, this message translates to:
  /// **'Carburador y moto quieta'**
  String get consejoCarburadorQuieta;

  /// No description provided for @consejoCarburadorQuietaTexto.
  ///
  /// In es, this message translates to:
  /// **'El combustible que se queda en el carburador se daña con el tiempo y tapa sus conductos. Usa la moto con regularidad, o sigue lo que dice el manual para guardarla.'**
  String get consejoCarburadorQuietaTexto;

  /// No description provided for @consejoBateriaQuieta.
  ///
  /// In es, this message translates to:
  /// **'Batería y moto quieta'**
  String get consejoBateriaQuieta;

  /// No description provided for @consejoBateriaQuietaTexto.
  ///
  /// In es, this message translates to:
  /// **'Quieta, la batería se descarga sola. Enciende y rueda la moto con regularidad, o usa un cargador de mantenimiento.'**
  String get consejoBateriaQuietaTexto;

  /// No description provided for @consejoCarga.
  ///
  /// In es, this message translates to:
  /// **'Con carga o parrillero'**
  String get consejoCarga;

  /// No description provided for @consejoCargaTexto.
  ///
  /// In es, this message translates to:
  /// **'El manual suele dar otra presión de llantas para ir cargado; úsala. Si la suspensión trasera se puede ajustar, ajústala también.'**
  String get consejoCargaTexto;

  /// No description provided for @consejoLluvia.
  ///
  /// In es, this message translates to:
  /// **'Con lluvia'**
  String get consejoLluvia;

  /// No description provided for @consejoLluviaTexto.
  ///
  /// In es, this message translates to:
  /// **'Frena antes y con más suavidad, y cuidado con las líneas pintadas y las tapas. Después, limpia el barro de frenos y cadena.'**
  String get consejoLluviaTexto;

  /// No description provided for @consejoCosta.
  ///
  /// In es, this message translates to:
  /// **'Cerca del mar'**
  String get consejoCosta;

  /// No description provided for @consejoCostaTexto.
  ///
  /// In es, this message translates to:
  /// **'El aire salino oxida. Lava la moto con agua dulce con frecuencia y protege las partes metálicas expuestas.'**
  String get consejoCostaTexto;

  /// No description provided for @consejoCiudadEmbrague.
  ///
  /// In es, this message translates to:
  /// **'Embrague en la ciudad'**
  String get consejoCiudadEmbrague;

  /// No description provided for @consejoCiudadEmbragueTexto.
  ///
  /// In es, this message translates to:
  /// **'En el tráfico el embrague trabaja mucho. Revisa el juego de la palanca como indica el manual; si patina, no lo dejes pasar.'**
  String get consejoCiudadEmbragueTexto;

  /// No description provided for @consejoViaje.
  ///
  /// In es, this message translates to:
  /// **'Antes de un viaje'**
  String get consejoViaje;

  /// No description provided for @consejoViajeTexto.
  ///
  /// In es, this message translates to:
  /// **'Revisa llantas, frenos, luces, aceite y la cadena o la correa. Lleva lo básico para una llanta pinchada.'**
  String get consejoViajeTexto;

  /// No description provided for @consejoDestapado.
  ///
  /// In es, this message translates to:
  /// **'En destapado'**
  String get consejoDestapado;

  /// No description provided for @consejoDestapadoTexto.
  ///
  /// In es, this message translates to:
  /// **'Las vibraciones aflojan tornillos y rayos. Revisa la tornillería con más frecuencia, y el filtro de aire si hay polvo.'**
  String get consejoDestapadoTexto;

  /// No description provided for @tipoIntervencion.
  ///
  /// In es, this message translates to:
  /// **'Tipo'**
  String get tipoIntervencion;

  /// No description provided for @tipoPreventivo.
  ///
  /// In es, this message translates to:
  /// **'Preventivo: para que no falle'**
  String get tipoPreventivo;

  /// No description provided for @tipoCorrectivo.
  ///
  /// In es, this message translates to:
  /// **'Correctivo: para arreglar algo'**
  String get tipoCorrectivo;

  /// No description provided for @tipoRevisionGeneral.
  ///
  /// In es, this message translates to:
  /// **'Revisión general'**
  String get tipoRevisionGeneral;

  /// No description provided for @accionRevisar.
  ///
  /// In es, this message translates to:
  /// **'Revisar'**
  String get accionRevisar;

  /// No description provided for @accionLimpiar.
  ///
  /// In es, this message translates to:
  /// **'Limpiar'**
  String get accionLimpiar;

  /// No description provided for @accionAjustar.
  ///
  /// In es, this message translates to:
  /// **'Ajustar'**
  String get accionAjustar;

  /// No description provided for @accionLubricar.
  ///
  /// In es, this message translates to:
  /// **'Lubricar'**
  String get accionLubricar;

  /// No description provided for @accionCambiar.
  ///
  /// In es, this message translates to:
  /// **'Cambiar'**
  String get accionCambiar;

  /// No description provided for @odometroParaPlanes.
  ///
  /// In es, this message translates to:
  /// **'Sin él no se puede calcular cuándo toca la próxima por kilómetros.'**
  String get odometroParaPlanes;

  /// No description provided for @queSeHizo.
  ///
  /// In es, this message translates to:
  /// **'Qué se hizo'**
  String get queSeHizo;

  /// No description provided for @agregarTrabajo.
  ///
  /// In es, this message translates to:
  /// **'Agregar trabajo'**
  String get agregarTrabajo;

  /// No description provided for @buscarTrabajo.
  ///
  /// In es, this message translates to:
  /// **'Buscar'**
  String get buscarTrabajo;

  /// No description provided for @crearTrabajo.
  ///
  /// In es, this message translates to:
  /// **'Crear «{nombre}»'**
  String crearTrabajo(String nombre);

  /// No description provided for @queSeLeHace.
  ///
  /// In es, this message translates to:
  /// **'{nombre}: ¿qué se le hace?'**
  String queSeLeHace(String nombre);

  /// No description provided for @trabajosDeLaMoto.
  ///
  /// In es, this message translates to:
  /// **'Mantenimientos que aplican'**
  String get trabajosDeLaMoto;

  /// No description provided for @trabajosDeLaMotoDetalle.
  ///
  /// In es, this message translates to:
  /// **'Oculta los que tu moto no lleva'**
  String get trabajosDeLaMotoDetalle;

  /// No description provided for @trabajosDeLaMotoAyuda.
  ///
  /// In es, this message translates to:
  /// **'Apaga los que tu moto no lleva para que no aparezcan al registrar un mantenimiento o un plan. Lo que ya anotaste se conserva.'**
  String get trabajosDeLaMotoAyuda;

  /// No description provided for @trabajosOcultos.
  ///
  /// In es, this message translates to:
  /// **'No aplican a esta moto'**
  String get trabajosOcultos;

  /// No description provided for @trabajosOcultosN.
  ///
  /// In es, this message translates to:
  /// **'{n, plural, =1{1 oculto porque no aplica} other{{n} ocultos porque no aplican}}'**
  String trabajosOcultosN(int n);

  /// No description provided for @ocultoPorFicha.
  ///
  /// In es, this message translates to:
  /// **'Tu moto no lo lleva, según su ficha'**
  String get ocultoPorFicha;

  /// No description provided for @ocultoPorTi.
  ///
  /// In es, this message translates to:
  /// **'Lo ocultaste'**
  String get ocultoPorTi;

  /// No description provided for @faltaQueSeHizo.
  ///
  /// In es, this message translates to:
  /// **'Agrega un trabajo, un repuesto o una descripción'**
  String get faltaQueSeHizo;

  /// No description provided for @anotarHallazgo.
  ///
  /// In es, this message translates to:
  /// **'Toca para anotar qué se encontró'**
  String get anotarHallazgo;

  /// No description provided for @queSeEncontro.
  ///
  /// In es, this message translates to:
  /// **'Qué se encontró'**
  String get queSeEncontro;

  /// No description provided for @queSeEncontroAyuda.
  ///
  /// In es, this message translates to:
  /// **'Por ejemplo: pastillas al 30 %'**
  String get queSeEncontroAyuda;

  /// No description provided for @quitar.
  ///
  /// In es, this message translates to:
  /// **'Quitar {que}'**
  String quitar(String que);

  /// No description provided for @repuesto.
  ///
  /// In es, this message translates to:
  /// **'Repuesto'**
  String get repuesto;

  /// No description provided for @repuestos.
  ///
  /// In es, this message translates to:
  /// **'Repuestos'**
  String get repuestos;

  /// No description provided for @agregarRepuesto.
  ///
  /// In es, this message translates to:
  /// **'Agregar repuesto'**
  String get agregarRepuesto;

  /// No description provided for @nombreRepuesto.
  ///
  /// In es, this message translates to:
  /// **'Nombre del repuesto'**
  String get nombreRepuesto;

  /// No description provided for @costoOpcional.
  ///
  /// In es, this message translates to:
  /// **'Costo (opcional)'**
  String get costoOpcional;

  /// No description provided for @costoRepuestoAyuda.
  ///
  /// In es, this message translates to:
  /// **'El total de este repuesto, no por unidad.'**
  String get costoRepuestoAyuda;

  /// No description provided for @cuentaComo.
  ///
  /// In es, this message translates to:
  /// **'Cuenta como'**
  String get cuentaComo;

  /// No description provided for @claseRepuesto.
  ///
  /// In es, this message translates to:
  /// **'Repuesto'**
  String get claseRepuesto;

  /// No description provided for @claseLubricante.
  ///
  /// In es, this message translates to:
  /// **'Aceite o lubricante'**
  String get claseLubricante;

  /// No description provided for @claseLlanta.
  ///
  /// In es, this message translates to:
  /// **'Llanta'**
  String get claseLlanta;

  /// No description provided for @unidad.
  ///
  /// In es, this message translates to:
  /// **'Unidad'**
  String get unidad;

  /// No description provided for @unidadUnidades.
  ///
  /// In es, this message translates to:
  /// **'unidades'**
  String get unidadUnidades;

  /// No description provided for @marcaOpcional.
  ///
  /// In es, this message translates to:
  /// **'Marca del repuesto (opcional)'**
  String get marcaOpcional;

  /// No description provided for @referenciaOpcional.
  ///
  /// In es, this message translates to:
  /// **'Referencia (opcional)'**
  String get referenciaOpcional;

  /// No description provided for @ladoOpcional.
  ///
  /// In es, this message translates to:
  /// **'Lado (opcional)'**
  String get ladoOpcional;

  /// No description provided for @ladoNoAplica.
  ///
  /// In es, this message translates to:
  /// **'No aplica'**
  String get ladoNoAplica;

  /// No description provided for @ladoDelantero.
  ///
  /// In es, this message translates to:
  /// **'Delantero'**
  String get ladoDelantero;

  /// No description provided for @ladoTrasero.
  ///
  /// In es, this message translates to:
  /// **'Trasero'**
  String get ladoTrasero;

  /// No description provided for @ladoIzquierdo.
  ///
  /// In es, this message translates to:
  /// **'Izquierdo'**
  String get ladoIzquierdo;

  /// No description provided for @ladoDerecho.
  ///
  /// In es, this message translates to:
  /// **'Derecho'**
  String get ladoDerecho;

  /// No description provided for @manoDeObra.
  ///
  /// In es, this message translates to:
  /// **'Mano de obra'**
  String get manoDeObra;

  /// No description provided for @manoDeObraAyuda.
  ///
  /// In es, this message translates to:
  /// **'Si no tienes el desglose, escribe aquí el total.'**
  String get manoDeObraAyuda;

  /// No description provided for @totalTaller.
  ///
  /// In es, this message translates to:
  /// **'Total: {total}'**
  String totalTaller(String total);

  /// No description provided for @fotos.
  ///
  /// In es, this message translates to:
  /// **'Fotos'**
  String get fotos;

  /// No description provided for @fotosDetalle.
  ///
  /// In es, this message translates to:
  /// **'Del recibo, la factura o la moto. Se guardan sin la ubicación ni los datos del teléfono.'**
  String get fotosDetalle;

  /// No description provided for @tomarFoto.
  ///
  /// In es, this message translates to:
  /// **'Tomar foto'**
  String get tomarFoto;

  /// No description provided for @elegirFotos.
  ///
  /// In es, this message translates to:
  /// **'Elegir fotos'**
  String get elegirFotos;

  /// No description provided for @quitarFoto.
  ///
  /// In es, this message translates to:
  /// **'Quitar foto'**
  String get quitarFoto;

  /// No description provided for @fotoN.
  ///
  /// In es, this message translates to:
  /// **'Foto {n}'**
  String fotoN(int n);

  /// No description provided for @fotoPerdida.
  ///
  /// In es, this message translates to:
  /// **'Esta foto no está en el teléfono'**
  String get fotoPerdida;

  /// No description provided for @fotoNoAdmitida.
  ///
  /// In es, this message translates to:
  /// **'Ese formato no se puede limpiar de datos personales. Usa una foto JPEG o PNG.'**
  String get fotoNoAdmitida;

  /// No description provided for @fotoFallida.
  ///
  /// In es, this message translates to:
  /// **'No se pudo agregar la foto.'**
  String get fotoFallida;

  /// No description provided for @masTaller.
  ///
  /// In es, this message translates to:
  /// **'Taller y notas'**
  String get masTaller;

  /// No description provided for @taller.
  ///
  /// In es, this message translates to:
  /// **'Taller'**
  String get taller;

  /// No description provided for @mecanico.
  ///
  /// In es, this message translates to:
  /// **'Mecánico'**
  String get mecanico;

  /// No description provided for @mecanicoAyuda.
  ///
  /// In es, this message translates to:
  /// **'Dato personal: no sale en los informes salvo que lo pidas.'**
  String get mecanicoAyuda;

  /// No description provided for @planes.
  ///
  /// In es, this message translates to:
  /// **'Planes de mantenimiento'**
  String get planes;

  /// No description provided for @planesDetalle.
  ///
  /// In es, this message translates to:
  /// **'Qué toca, cuándo y cada cuánto'**
  String get planesDetalle;

  /// No description provided for @planesVacio.
  ///
  /// In es, this message translates to:
  /// **'Aquí verás qué le toca a tu moto. Agrega cada cuánto se hace algo: el manual lo dice. Rodaje no inventa intervalos.'**
  String get planesVacio;

  /// No description provided for @nuevoPlan.
  ///
  /// In es, this message translates to:
  /// **'Nuevo plan'**
  String get nuevoPlan;

  /// No description provided for @corregirPlan.
  ///
  /// In es, this message translates to:
  /// **'Corregir plan'**
  String get corregirPlan;

  /// No description provided for @planGuardado.
  ///
  /// In es, this message translates to:
  /// **'Plan guardado'**
  String get planGuardado;

  /// No description provided for @planQuitado.
  ///
  /// In es, this message translates to:
  /// **'Plan quitado'**
  String get planQuitado;

  /// No description provided for @quitarPlan.
  ///
  /// In es, this message translates to:
  /// **'Quitar plan'**
  String get quitarPlan;

  /// No description provided for @estadoVencido.
  ///
  /// In es, this message translates to:
  /// **'Vencido'**
  String get estadoVencido;

  /// No description provided for @estadoProximo.
  ///
  /// In es, this message translates to:
  /// **'Próximo'**
  String get estadoProximo;

  /// No description provided for @estadoPendiente.
  ///
  /// In es, this message translates to:
  /// **'Pendiente'**
  String get estadoPendiente;

  /// No description provided for @estadoSinBase.
  ///
  /// In es, this message translates to:
  /// **'Sin base'**
  String get estadoSinBase;

  /// No description provided for @sinBaseDetalle.
  ///
  /// In es, this message translates to:
  /// **'Falta saber cuándo se hizo por última vez'**
  String get sinBaseDetalle;

  /// No description provided for @cuandoFueLaUltima.
  ///
  /// In es, this message translates to:
  /// **'¿Cuándo fue la última?'**
  String get cuandoFueLaUltima;

  /// No description provided for @yaLoHice.
  ///
  /// In es, this message translates to:
  /// **'Ya lo hice'**
  String get yaLoHice;

  /// No description provided for @vencidoHace.
  ///
  /// In es, this message translates to:
  /// **'Vencido hace {cuanto}'**
  String vencidoHace(String cuanto);

  /// No description provided for @yTambien.
  ///
  /// In es, this message translates to:
  /// **' y '**
  String get yTambien;

  /// No description provided for @faltan.
  ///
  /// In es, this message translates to:
  /// **'Faltan {cuanto}'**
  String faltan(String cuanto);

  /// No description provided for @venceEl.
  ///
  /// In es, this message translates to:
  /// **'Vence el {fecha}'**
  String venceEl(String fecha);

  /// No description provided for @haciaEl.
  ///
  /// In es, this message translates to:
  /// **'Hacia el {fecha}, a tu ritmo'**
  String haciaEl(String fecha);

  /// No description provided for @cada.
  ///
  /// In es, this message translates to:
  /// **'Cada {intervalo}'**
  String cada(String intervalo);

  /// No description provided for @cadaLoPrimero.
  ///
  /// In es, this message translates to:
  /// **'Cada {km} o {tiempo}, lo primero que ocurra'**
  String cadaLoPrimero(String km, String tiempo);

  /// No description provided for @cadaAmbos.
  ///
  /// In es, this message translates to:
  /// **'Cada {km} y {tiempo}, cuando se cumplan los dos'**
  String cadaAmbos(String km, String tiempo);

  /// No description provided for @nDias.
  ///
  /// In es, this message translates to:
  /// **'{n, plural, =1{1 día} other{{n} días}}'**
  String nDias(int n);

  /// No description provided for @nSemanas.
  ///
  /// In es, this message translates to:
  /// **'{n, plural, =1{1 semana} other{{n} semanas}}'**
  String nSemanas(int n);

  /// No description provided for @nMeses.
  ///
  /// In es, this message translates to:
  /// **'{n, plural, =1{1 mes} other{{n} meses}}'**
  String nMeses(int n);

  /// No description provided for @nAnios.
  ///
  /// In es, this message translates to:
  /// **'{n, plural, =1{1 año} other{{n} años}}'**
  String nAnios(int n);

  /// No description provided for @queToca.
  ///
  /// In es, this message translates to:
  /// **'Qué se hace'**
  String get queToca;

  /// No description provided for @planRepetido.
  ///
  /// In es, this message translates to:
  /// **'Ya hay un plan para esto'**
  String get planRepetido;

  /// No description provided for @cadaCuanto.
  ///
  /// In es, this message translates to:
  /// **'Cada cuánto'**
  String get cadaCuanto;

  /// No description provided for @cadaCuantoDetalle.
  ///
  /// In es, this message translates to:
  /// **'Por kilómetros, por tiempo o ambos.'**
  String get cadaCuantoDetalle;

  /// No description provided for @porKilometros.
  ///
  /// In es, this message translates to:
  /// **'Por kilómetros'**
  String get porKilometros;

  /// No description provided for @porTiempo.
  ///
  /// In es, this message translates to:
  /// **'Por tiempo'**
  String get porTiempo;

  /// No description provided for @unidadDeTiempo.
  ///
  /// In es, this message translates to:
  /// **'Unidad de tiempo'**
  String get unidadDeTiempo;

  /// No description provided for @unidadDias.
  ///
  /// In es, this message translates to:
  /// **'Días'**
  String get unidadDias;

  /// No description provided for @unidadSemanas.
  ///
  /// In es, this message translates to:
  /// **'Semanas'**
  String get unidadSemanas;

  /// No description provided for @unidadMeses.
  ///
  /// In es, this message translates to:
  /// **'Meses'**
  String get unidadMeses;

  /// No description provided for @unidadAnios.
  ///
  /// In es, this message translates to:
  /// **'Años'**
  String get unidadAnios;

  /// No description provided for @numeroEntero.
  ///
  /// In es, this message translates to:
  /// **'Escribe un número entero'**
  String get numeroEntero;

  /// No description provided for @faltaIntervalo.
  ///
  /// In es, this message translates to:
  /// **'Escribe los kilómetros, el tiempo o ambos'**
  String get faltaIntervalo;

  /// No description provided for @cuandoVence.
  ///
  /// In es, this message translates to:
  /// **'Cuándo vence'**
  String get cuandoVence;

  /// No description provided for @conLoPrimero.
  ///
  /// In es, this message translates to:
  /// **'Con lo primero que se cumpla'**
  String get conLoPrimero;

  /// No description provided for @conAmbos.
  ///
  /// In es, this message translates to:
  /// **'Cuando se cumplan los dos'**
  String get conAmbos;

  /// No description provided for @loDiceElManual.
  ///
  /// In es, this message translates to:
  /// **'Lo dice el manual'**
  String get loDiceElManual;

  /// No description provided for @loDiceElManualDetalle.
  ///
  /// In es, this message translates to:
  /// **'Si no, queda como un intervalo tuyo'**
  String get loDiceElManualDetalle;

  /// No description provided for @paginaDelManual.
  ///
  /// In es, this message translates to:
  /// **'Página o sección del manual'**
  String get paginaDelManual;

  /// No description provided for @ultimaDetalle.
  ///
  /// In es, this message translates to:
  /// **'Si no lo sabes, déjalo vacío: contará desde la próxima vez que lo registres.'**
  String get ultimaDetalle;

  /// No description provided for @ultimaRegistrada.
  ///
  /// In es, this message translates to:
  /// **'La última registrada es del {cuando}. Cuenta la más reciente.'**
  String ultimaRegistrada(String cuando);

  /// No description provided for @fechaOpcional.
  ///
  /// In es, this message translates to:
  /// **'Fecha (opcional)'**
  String get fechaOpcional;

  /// No description provided for @quitarFecha.
  ///
  /// In es, this message translates to:
  /// **'Quitar la fecha'**
  String get quitarFecha;

  /// No description provided for @baseNoCuadra.
  ///
  /// In es, this message translates to:
  /// **'No cuadra con las demás lecturas de esa fecha'**
  String get baseNoCuadra;

  /// No description provided for @proximoMantenimiento.
  ///
  /// In es, this message translates to:
  /// **'Próximo mantenimiento'**
  String get proximoMantenimiento;

  /// No description provided for @sinPlanes.
  ///
  /// In es, this message translates to:
  /// **'Agrega cada cuánto se cambia el aceite, se lubrica la cadena…'**
  String get sinPlanes;

  /// No description provided for @yOtros.
  ///
  /// In es, this message translates to:
  /// **'{n, plural, =1{Y 1 más por atender} other{Y {n} más por atender}}'**
  String yOtros(int n);

  /// No description provided for @avisoMantenimiento.
  ///
  /// In es, this message translates to:
  /// **'{moto}: mantenimiento'**
  String avisoMantenimiento(String moto);

  /// No description provided for @avisoSeAcerca.
  ///
  /// In es, this message translates to:
  /// **'Se acerca: {que}'**
  String avisoSeAcerca(String que);

  /// No description provided for @avisoToca.
  ///
  /// In es, this message translates to:
  /// **'Ya toca: {que}'**
  String avisoToca(String que);

  /// No description provided for @avisoVencido.
  ///
  /// In es, this message translates to:
  /// **'Vencido: {que}'**
  String avisoVencido(String que);

  /// No description provided for @avisoLectura.
  ///
  /// In es, this message translates to:
  /// **'¿Cuánto marca {moto}?'**
  String avisoLectura(String moto);

  /// No description provided for @avisoLecturaDetalle.
  ///
  /// In es, this message translates to:
  /// **'Hace días que no anotas el odómetro. Sin él no se sabe si algún mantenimiento ya venció.'**
  String get avisoLecturaDetalle;

  /// No description provided for @avisos.
  ///
  /// In es, this message translates to:
  /// **'Avisos'**
  String get avisos;

  /// No description provided for @avisosDetalle.
  ///
  /// In es, this message translates to:
  /// **'Qué recordar y cómo'**
  String get avisosDetalle;

  /// No description provided for @canalDeAvisos.
  ///
  /// In es, this message translates to:
  /// **'Recordatorios'**
  String get canalDeAvisos;

  /// No description provided for @avisosEnTelefono.
  ///
  /// In es, this message translates to:
  /// **'Avisar con notificaciones'**
  String get avisosEnTelefono;

  /// No description provided for @avisosEnTelefonoDetalle.
  ///
  /// In es, this message translates to:
  /// **'Llegan hacia las 9 de la mañana aunque la app esté cerrada. Salen de este teléfono, sin Internet.'**
  String get avisosEnTelefonoDetalle;

  /// No description provided for @avisosBloqueados.
  ///
  /// In es, this message translates to:
  /// **'Android los tiene bloqueados. Actívalos en Ajustes → Aplicaciones → Rodaje → Notificaciones.'**
  String get avisosBloqueados;

  /// No description provided for @recordarRespaldo.
  ///
  /// In es, this message translates to:
  /// **'Recordar el respaldo'**
  String get recordarRespaldo;

  /// No description provided for @cadaNunca.
  ///
  /// In es, this message translates to:
  /// **'Nunca'**
  String get cadaNunca;

  /// No description provided for @cadaSemana.
  ///
  /// In es, this message translates to:
  /// **'Cada semana'**
  String get cadaSemana;

  /// No description provided for @cadaMes.
  ///
  /// In es, this message translates to:
  /// **'Cada mes'**
  String get cadaMes;

  /// No description provided for @cadaTrimestre.
  ///
  /// In es, this message translates to:
  /// **'Cada 3 meses'**
  String get cadaTrimestre;

  /// No description provided for @recordarRespaldoDetalle.
  ///
  /// In es, this message translates to:
  /// **'Solo si hay algo nuevo que guardar. También lo verás en Inicio.'**
  String get recordarRespaldoDetalle;

  /// No description provided for @ultimoRespaldo.
  ///
  /// In es, this message translates to:
  /// **'Último respaldo: {fecha}'**
  String ultimoRespaldo(String fecha);

  /// No description provided for @sinRespaldo.
  ///
  /// In es, this message translates to:
  /// **'Todavía no has guardado un respaldo'**
  String get sinRespaldo;

  /// No description provided for @avisoRespaldo.
  ///
  /// In es, this message translates to:
  /// **'Haz un respaldo de tu moto'**
  String get avisoRespaldo;

  /// No description provided for @avisoRespaldoDetalle.
  ///
  /// In es, this message translates to:
  /// **'Hay registros que solo están en este teléfono. Si se pierde, se pierden con él.'**
  String get avisoRespaldoDetalle;

  /// No description provided for @respaldoHace.
  ///
  /// In es, this message translates to:
  /// **'{dias, plural, =1{Tu último respaldo es de ayer} other{Tu último respaldo es de hace {dias} días}}'**
  String respaldoHace(int dias);

  /// No description provided for @respaldo.
  ///
  /// In es, this message translates to:
  /// **'Respaldo'**
  String get respaldo;

  /// No description provided for @respaldoDetalle.
  ///
  /// In es, this message translates to:
  /// **'Guardar o recuperar toda tu información'**
  String get respaldoDetalle;

  /// No description provided for @crearRespaldo.
  ///
  /// In es, this message translates to:
  /// **'Crear respaldo'**
  String get crearRespaldo;

  /// No description provided for @crearRespaldoDetalle.
  ///
  /// In es, this message translates to:
  /// **'Un archivo con todas tus motos y registros. Guárdalo fuera de este teléfono.'**
  String get crearRespaldoDetalle;

  /// No description provided for @contrasena.
  ///
  /// In es, this message translates to:
  /// **'Contraseña'**
  String get contrasena;

  /// No description provided for @contrasenaAyuda.
  ///
  /// In es, this message translates to:
  /// **'Al menos 8 caracteres. Rodaje no la guarda: si la olvidas, el respaldo no se puede abrir.'**
  String get contrasenaAyuda;

  /// No description provided for @repiteContrasena.
  ///
  /// In es, this message translates to:
  /// **'Repite la contraseña'**
  String get repiteContrasena;

  /// No description provided for @contrasenaCorta.
  ///
  /// In es, this message translates to:
  /// **'Usa al menos 8 caracteres'**
  String get contrasenaCorta;

  /// No description provided for @contrasenaDistinta.
  ///
  /// In es, this message translates to:
  /// **'Las contraseñas no coinciden'**
  String get contrasenaDistinta;

  /// No description provided for @mostrarContrasena.
  ///
  /// In es, this message translates to:
  /// **'Mostrar la contraseña'**
  String get mostrarContrasena;

  /// No description provided for @ocultarContrasena.
  ///
  /// In es, this message translates to:
  /// **'Ocultar la contraseña'**
  String get ocultarContrasena;

  /// No description provided for @sinCifrar.
  ///
  /// In es, this message translates to:
  /// **'Sin contraseña'**
  String get sinCifrar;

  /// No description provided for @sinCifrarDetalle.
  ///
  /// In es, this message translates to:
  /// **'Cualquiera que tenga el archivo podrá leerlo'**
  String get sinCifrarDetalle;

  /// No description provided for @sinCifrarPregunta.
  ///
  /// In es, this message translates to:
  /// **'¿Crear un respaldo sin contraseña?'**
  String get sinCifrarPregunta;

  /// No description provided for @sinCifrarAviso.
  ///
  /// In es, this message translates to:
  /// **'Incluye notas, estaciones y todos tus gastos, a la vista de quien tenga el archivo.'**
  String get sinCifrarAviso;

  /// No description provided for @crearSinCifrar.
  ///
  /// In es, this message translates to:
  /// **'Crear sin contraseña'**
  String get crearSinCifrar;

  /// No description provided for @respaldoGuardado.
  ///
  /// In es, this message translates to:
  /// **'Respaldo comprobado y guardado'**
  String get respaldoGuardado;

  /// No description provided for @venderOCompartir.
  ///
  /// In es, this message translates to:
  /// **'Vender o compartir'**
  String get venderOCompartir;

  /// No description provided for @informeDeVenta.
  ///
  /// In es, this message translates to:
  /// **'Informe de venta'**
  String get informeDeVenta;

  /// No description provided for @informeDeVentaResumen.
  ///
  /// In es, this message translates to:
  /// **'Un PDF con lo que elijas compartir de la moto'**
  String get informeDeVentaResumen;

  /// No description provided for @informeTitulo.
  ///
  /// In es, this message translates to:
  /// **'Informe de la moto'**
  String get informeTitulo;

  /// No description provided for @informeIncluir.
  ///
  /// In es, this message translates to:
  /// **'Incluir'**
  String get informeIncluir;

  /// No description provided for @resumenGeneral.
  ///
  /// In es, this message translates to:
  /// **'Marca, modelo, año y kilometraje'**
  String get resumenGeneral;

  /// No description provided for @resumenMantenimiento.
  ///
  /// In es, this message translates to:
  /// **'{n, plural, =0{Sin mantenimientos anotados} =1{1 mantenimiento} other{{n} mantenimientos}}'**
  String resumenMantenimiento(int n);

  /// No description provided for @resumenConsumo.
  ///
  /// In es, this message translates to:
  /// **'Promedio en km/galón, tanques válidos, periodo y autonomía'**
  String get resumenConsumo;

  /// No description provided for @resumenConsumoSinMuestra.
  ///
  /// In es, this message translates to:
  /// **'Todavía no hay una muestra suficiente: el PDF lo dirá sin dar una cifra.'**
  String get resumenConsumoSinMuestra;

  /// No description provided for @incluirTablaTanqueadas.
  ///
  /// In es, this message translates to:
  /// **'Incluir la tabla de tanqueadas'**
  String get incluirTablaTanqueadas;

  /// No description provided for @incluirTablaTanqueadasDetalle.
  ///
  /// In es, this message translates to:
  /// **'Fecha, km, cantidad y si llenaste el tanque. Sin estación, precio ni notas.'**
  String get incluirTablaTanqueadasDetalle;

  /// No description provided for @resumenFinanciero.
  ///
  /// In es, this message translates to:
  /// **'Lo pagado cada año y en total, por grupo'**
  String get resumenFinanciero;

  /// No description provided for @resumenPendientes.
  ///
  /// In es, this message translates to:
  /// **'Fallas sin arreglar: {fallas}. Mantenimientos vencidos: {planes}.'**
  String resumenPendientes(int fallas, int planes);

  /// No description provided for @resumenFotos.
  ///
  /// In es, this message translates to:
  /// **'{elegidas} de {total} elegidas'**
  String resumenFotos(int elegidas, int total);

  /// No description provided for @sinFotosGuardadas.
  ///
  /// In es, this message translates to:
  /// **'No hay fotos en los registros de esta moto.'**
  String get sinFotosGuardadas;

  /// No description provided for @seOmitira.
  ///
  /// In es, this message translates to:
  /// **'El PDF dirá que omitiste esta sección.'**
  String get seOmitira;

  /// No description provided for @valoracionNoIncluida.
  ///
  /// In es, this message translates to:
  /// **'El PDF solo dirá que no incluye valoración.'**
  String get valoracionNoIncluida;

  /// No description provided for @valoracionBloqueada.
  ///
  /// In es, this message translates to:
  /// **'No se puede incluir todavía. {motivo}'**
  String valoracionBloqueada(String motivo);

  /// No description provided for @avisoRangoCompleto.
  ///
  /// In es, this message translates to:
  /// **'El comprador verá el rango completo: {rango}.'**
  String avisoRangoCompleto(String rango);

  /// No description provided for @avisoDescripciones.
  ///
  /// In es, this message translates to:
  /// **'La descripción de cada mantenimiento es texto libre y se comparte tal como la escribiste. Revisa que no diga nada privado.'**
  String get avisoDescripciones;

  /// No description provided for @avisoSintomas.
  ///
  /// In es, this message translates to:
  /// **'El síntoma de cada falla es texto libre y se comparte tal como lo escribiste. Revisa que no diga nada privado.'**
  String get avisoSintomas;

  /// No description provided for @avisoObservaciones.
  ///
  /// In es, this message translates to:
  /// **'Lo que anotaste que se encontró en los trabajos no sale. El PDF dirá que hay observaciones que no se muestran, sin decir cuáles.'**
  String get avisoObservaciones;

  /// No description provided for @esFactura.
  ///
  /// In es, this message translates to:
  /// **'Es una factura'**
  String get esFactura;

  /// No description provided for @esFacturaDetalle.
  ///
  /// In es, this message translates to:
  /// **'En el PDF va sola y a todo el ancho, para que se pueda leer.'**
  String get esFacturaDetalle;

  /// No description provided for @avisoFotos.
  ///
  /// In es, this message translates to:
  /// **'Las fotos, sobre todo las facturas, pueden mostrar la placa, tu nombre, el taller o una dirección. Revisa cada una antes de compartirla.'**
  String get avisoFotos;

  /// No description provided for @elegirTodas.
  ///
  /// In es, this message translates to:
  /// **'Elegir todas'**
  String get elegirTodas;

  /// No description provided for @quitarTodas.
  ///
  /// In es, this message translates to:
  /// **'Quitar todas'**
  String get quitarTodas;

  /// No description provided for @ocultoPorPrivacidad.
  ///
  /// In es, this message translates to:
  /// **'Oculto por privacidad'**
  String get ocultoPorPrivacidad;

  /// No description provided for @placaYVin.
  ///
  /// In es, this message translates to:
  /// **'Placa y VIN'**
  String get placaYVin;

  /// No description provided for @estacionesYDirecciones.
  ///
  /// In es, this message translates to:
  /// **'Estaciones, talleres, mecánicos y direcciones'**
  String get estacionesYDirecciones;

  /// No description provided for @nuncaEnInforme.
  ///
  /// In es, this message translates to:
  /// **'El informe no los incluye, pero una foto o un texto tuyo puede mostrarlos.'**
  String get nuncaEnInforme;

  /// No description provided for @incluirNotasMantenimiento.
  ///
  /// In es, this message translates to:
  /// **'Incluir las notas de los mantenimientos'**
  String get incluirNotasMantenimiento;

  /// No description provided for @notasSoloSiIncluyes.
  ///
  /// In es, this message translates to:
  /// **'Son privadas: solo van si las incluyes.'**
  String get notasSoloSiIncluyes;

  /// No description provided for @informeAvisoPie.
  ///
  /// In es, this message translates to:
  /// **'El PDF aclara que los datos los anotaste tú y que nadie más los verificó.'**
  String get informeAvisoPie;

  /// No description provided for @exportarPdf.
  ///
  /// In es, this message translates to:
  /// **'Exportar PDF'**
  String get exportarPdf;

  /// No description provided for @compartir.
  ///
  /// In es, this message translates to:
  /// **'Compartir'**
  String get compartir;

  /// No description provided for @noSeCompartio.
  ///
  /// In es, this message translates to:
  /// **'No se pudo abrir el menú para compartir. Puedes guardar el archivo.'**
  String get noSeCompartio;

  /// No description provided for @preparandoInforme.
  ///
  /// In es, this message translates to:
  /// **'Preparando el informe…'**
  String get preparandoInforme;

  /// No description provided for @informeNoSePreparo.
  ///
  /// In es, this message translates to:
  /// **'No se pudo preparar el informe.'**
  String get informeNoSePreparo;

  /// No description provided for @vistaPreviaExacta.
  ///
  /// In es, this message translates to:
  /// **'Esto es exactamente lo que se comparte.'**
  String get vistaPreviaExacta;

  /// No description provided for @informeGenerado.
  ///
  /// In es, this message translates to:
  /// **'Generado con Rodaje el {fecha}.'**
  String informeGenerado(String fecha);

  /// No description provided for @informeDeclarado.
  ///
  /// In es, this message translates to:
  /// **'Los datos fueron anotados por el propietario y no están verificados por terceros.'**
  String get informeDeclarado;

  /// No description provided for @informeNoIncluyeNunca.
  ///
  /// In es, this message translates to:
  /// **'Por privacidad no se incluyen los datos anotados como placa, VIN, estaciones, talleres, mecánicos ni direcciones.'**
  String get informeNoIncluyeNunca;

  /// No description provided for @informeSinNotas.
  ///
  /// In es, this message translates to:
  /// **'Tampoco las notas del propietario.'**
  String get informeSinNotas;

  /// No description provided for @informeTextoLibre.
  ///
  /// In es, this message translates to:
  /// **'Las descripciones y los demás textos del propietario salen tal como los escribió y pueden mencionar esos datos.'**
  String get informeTextoLibre;

  /// No description provided for @informeConFotos.
  ///
  /// In es, this message translates to:
  /// **'Esa exclusión cubre los datos escritos, no el contenido de las imágenes: una foto o una factura puede mostrarlos.'**
  String get informeConFotos;

  /// No description provided for @informeSinValoracion.
  ///
  /// In es, this message translates to:
  /// **'Este informe no incluye valoración.'**
  String get informeSinValoracion;

  /// No description provided for @informeOmitidas.
  ///
  /// In es, this message translates to:
  /// **'El propietario no incluyó: {secciones}.'**
  String informeOmitidas(String secciones);

  /// No description provided for @seccionOmitida.
  ///
  /// In es, this message translates to:
  /// **'El propietario omitió esta sección.'**
  String get seccionOmitida;

  /// No description provided for @seccionGeneral.
  ///
  /// In es, this message translates to:
  /// **'Información general'**
  String get seccionGeneral;

  /// No description provided for @seccionMantenimiento.
  ///
  /// In es, this message translates to:
  /// **'Historial de mantenimiento'**
  String get seccionMantenimiento;

  /// No description provided for @seccionConsumo.
  ///
  /// In es, this message translates to:
  /// **'Consumo'**
  String get seccionConsumo;

  /// No description provided for @seccionFinanciero.
  ///
  /// In es, this message translates to:
  /// **'Historial financiero'**
  String get seccionFinanciero;

  /// No description provided for @seccionPendientes.
  ///
  /// In es, this message translates to:
  /// **'Reparaciones pendientes'**
  String get seccionPendientes;

  /// No description provided for @seccionValoracion.
  ///
  /// In es, this message translates to:
  /// **'Valoración'**
  String get seccionValoracion;

  /// No description provided for @seccionFotos.
  ///
  /// In es, this message translates to:
  /// **'Fotos y facturas'**
  String get seccionFotos;

  /// No description provided for @informeResumen.
  ///
  /// In es, this message translates to:
  /// **'Resumen'**
  String get informeResumen;

  /// No description provided for @filaPeriodo.
  ///
  /// In es, this message translates to:
  /// **'Periodo registrado'**
  String get filaPeriodo;

  /// No description provided for @filaUltimoMantenimiento.
  ///
  /// In es, this message translates to:
  /// **'Último mantenimiento'**
  String get filaUltimoMantenimiento;

  /// No description provided for @sinDatosAnotados.
  ///
  /// In es, this message translates to:
  /// **'No hay datos anotados'**
  String get sinDatosAnotados;

  /// No description provided for @sinPlanesAnotados.
  ///
  /// In es, this message translates to:
  /// **'Sin planes anotados'**
  String get sinPlanesAnotados;

  /// No description provided for @resumenVencidos.
  ///
  /// In es, this message translates to:
  /// **'{n, plural, =1{1 vencido} other{{n} vencidos}}; {m, plural, =1{de 1 plan faltan datos} other{de {m} planes faltan datos}}'**
  String resumenVencidos(int n, int m);

  /// No description provided for @vencidosSinBase.
  ///
  /// In es, this message translates to:
  /// **'{n, plural, =1{De 1 plan faltan datos} other{De {n} planes faltan datos}}'**
  String vencidosSinBase(int n);

  /// No description provided for @distanciaLeida.
  ///
  /// In es, this message translates to:
  /// **'{km} · última lectura: {fecha}'**
  String distanciaLeida(String km, String fecha);

  /// No description provided for @desdeConKm.
  ///
  /// In es, this message translates to:
  /// **'{fecha}, con {km}'**
  String desdeConKm(String fecha, String km);

  /// No description provided for @filaMarcaModelo.
  ///
  /// In es, this message translates to:
  /// **'Marca y modelo'**
  String get filaMarcaModelo;

  /// No description provided for @filaAnio.
  ///
  /// In es, this message translates to:
  /// **'Año'**
  String get filaAnio;

  /// No description provided for @filaCilindraje.
  ///
  /// In es, this message translates to:
  /// **'Cilindraje'**
  String get filaCilindraje;

  /// No description provided for @filaTransmision.
  ///
  /// In es, this message translates to:
  /// **'Transmisión final'**
  String get filaTransmision;

  /// No description provided for @filaAlimentacion.
  ///
  /// In es, this message translates to:
  /// **'Alimentación'**
  String get filaAlimentacion;

  /// No description provided for @filaDistancia.
  ///
  /// In es, this message translates to:
  /// **'Distancia recorrida'**
  String get filaDistancia;

  /// No description provided for @filaTablero.
  ///
  /// In es, this message translates to:
  /// **'Marca el tablero'**
  String get filaTablero;

  /// No description provided for @filaTableros.
  ///
  /// In es, this message translates to:
  /// **'Tableros usados'**
  String get filaTableros;

  /// No description provided for @filaDesde.
  ///
  /// In es, this message translates to:
  /// **'Registros desde'**
  String get filaDesde;

  /// No description provided for @filaRegistros.
  ///
  /// In es, this message translates to:
  /// **'Registros anotados'**
  String get filaRegistros;

  /// No description provided for @filaMantenimientos.
  ///
  /// In es, this message translates to:
  /// **'Mantenimientos anotados'**
  String get filaMantenimientos;

  /// No description provided for @distanciaConTableros.
  ///
  /// In es, this message translates to:
  /// **'La distancia recorrida suma lo que marcaron los tableros anteriores.'**
  String get distanciaConTableros;

  /// No description provided for @sinMantenimientos.
  ///
  /// In es, this message translates to:
  /// **'No hay mantenimientos anotados.'**
  String get sinMantenimientos;

  /// No description provided for @colKm.
  ///
  /// In es, this message translates to:
  /// **'Km'**
  String get colKm;

  /// No description provided for @colQueSeHizo.
  ///
  /// In es, this message translates to:
  /// **'Qué se hizo'**
  String get colQueSeHizo;

  /// No description provided for @informePreventivo.
  ///
  /// In es, this message translates to:
  /// **'Preventivo'**
  String get informePreventivo;

  /// No description provided for @informeCorrectivo.
  ///
  /// In es, this message translates to:
  /// **'Correctivo'**
  String get informeCorrectivo;

  /// No description provided for @referenciaDe.
  ///
  /// In es, this message translates to:
  /// **'ref. {referencia}'**
  String referenciaDe(String referencia);

  /// No description provided for @unaUnidad.
  ///
  /// In es, this message translates to:
  /// **'1 unidad'**
  String get unaUnidad;

  /// No description provided for @posicionAdelante.
  ///
  /// In es, this message translates to:
  /// **'adelante'**
  String get posicionAdelante;

  /// No description provided for @posicionAtras.
  ///
  /// In es, this message translates to:
  /// **'atrás'**
  String get posicionAtras;

  /// No description provided for @informeObservaciones.
  ///
  /// In es, this message translates to:
  /// **'El propietario anotó observaciones en algunos trabajos que no se muestran en este informe.'**
  String get informeObservaciones;

  /// No description provided for @informeSinTanqueadas.
  ///
  /// In es, this message translates to:
  /// **'No hay tanqueadas anotadas.'**
  String get informeSinTanqueadas;

  /// No description provided for @informeSinMuestra.
  ///
  /// In es, this message translates to:
  /// **'Muestra insuficiente: todavía no hay un tanque completo que sirva de medida, así que no se da una cifra.'**
  String get informeSinMuestra;

  /// No description provided for @filaTanquesValidos.
  ///
  /// In es, this message translates to:
  /// **'Tanques válidos'**
  String get filaTanquesValidos;

  /// No description provided for @filaPeriodoMedido.
  ///
  /// In es, this message translates to:
  /// **'Periodo medido'**
  String get filaPeriodoMedido;

  /// No description provided for @filaCalidad.
  ///
  /// In es, this message translates to:
  /// **'Calidad del cálculo'**
  String get filaCalidad;

  /// No description provided for @calidadDelPeriodo.
  ///
  /// In es, this message translates to:
  /// **'{calidad} para el periodo medido'**
  String calidadDelPeriodo(String calidad);

  /// No description provided for @consumoMedidoHasta.
  ///
  /// In es, this message translates to:
  /// **'Medido hasta el {fecha}, a los {km}. No hay mediciones posteriores.'**
  String consumoMedidoHasta(String fecha, String km);

  /// No description provided for @consumoInformeDespues.
  ///
  /// In es, this message translates to:
  /// **'El informe se generó {dias} días después.'**
  String consumoInformeDespues(String dias);

  /// No description provided for @filaAutonomia.
  ///
  /// In es, this message translates to:
  /// **'Autonomía estimada'**
  String get filaAutonomia;

  /// No description provided for @informeConsumoDetalle.
  ///
  /// In es, this message translates to:
  /// **'Solo cuentan los tanques medidos entre dos llenados completos con odómetro, sin datos dudosos.'**
  String get informeConsumoDetalle;

  /// No description provided for @informeTanqueadas.
  ///
  /// In es, this message translates to:
  /// **'Tanqueadas'**
  String get informeTanqueadas;

  /// No description provided for @colTanqueLleno.
  ///
  /// In es, this message translates to:
  /// **'Tanque lleno'**
  String get colTanqueLleno;

  /// No description provided for @informeSinTablaTanqueadas.
  ///
  /// In es, this message translates to:
  /// **'El propietario no incluyó la tabla de tanqueadas.'**
  String get informeSinTablaTanqueadas;

  /// No description provided for @informeSinFallas.
  ///
  /// In es, this message translates to:
  /// **'No hay fallas sin arreglar anotadas.'**
  String get informeSinFallas;

  /// No description provided for @informeSinPlanes.
  ///
  /// In es, this message translates to:
  /// **'No hay planes de mantenimiento anotados: no se puede saber si alguno está vencido.'**
  String get informeSinPlanes;

  /// No description provided for @informeNadaVencido.
  ///
  /// In es, this message translates to:
  /// **'Ningún mantenimiento planeado está vencido.'**
  String get informeNadaVencido;

  /// No description provided for @informePlanesSinBase.
  ///
  /// In es, this message translates to:
  /// **'{n, plural, =1{1 plan no tiene datos suficientes para saber si venció.} other{{n} planes no tienen datos suficientes para saber si vencieron.}}'**
  String informePlanesSinBase(int n);

  /// No description provided for @informeSinFotos.
  ///
  /// In es, this message translates to:
  /// **'No hay fotos anotadas.'**
  String get informeSinFotos;

  /// No description provided for @informeFallas.
  ///
  /// In es, this message translates to:
  /// **'Fallas sin arreglar'**
  String get informeFallas;

  /// No description provided for @planesVencidos.
  ///
  /// In es, this message translates to:
  /// **'Mantenimientos vencidos'**
  String get planesVencidos;

  /// No description provided for @informeVencidoHace.
  ///
  /// In es, this message translates to:
  /// **'vencido hace {cuanto}'**
  String informeVencidoHace(String cuanto);

  /// No description provided for @diasN.
  ///
  /// In es, this message translates to:
  /// **'{n, plural, =1{1 día} other{{n} días}}'**
  String diasN(int n);

  /// No description provided for @financieroDetalle.
  ///
  /// In es, this message translates to:
  /// **'Lo pagado cada año, en la fecha del pago.'**
  String get financieroDetalle;

  /// No description provided for @colAnio.
  ///
  /// In es, this message translates to:
  /// **'Año'**
  String get colAnio;

  /// No description provided for @anunciosEntre.
  ///
  /// In es, this message translates to:
  /// **'Según {n} anuncios vistos entre el {desde} y el {hasta}.'**
  String anunciosEntre(int n, String desde, String hasta);

  /// No description provided for @informeAjustadoPorKm.
  ///
  /// In es, this message translates to:
  /// **'Cada precio se llevó a los {km} de esta moto.'**
  String informeAjustadoPorKm(String km);

  /// No description provided for @informeConAjustes.
  ///
  /// In es, this message translates to:
  /// **'Con los ajustes del propietario'**
  String get informeConAjustes;

  /// No description provided for @informeInvertidoDetalle.
  ///
  /// In es, this message translates to:
  /// **'Lo que el propietario anotó como pagado desde que empezó a anotar, el {fecha}. Es aparte del valor comercial: lo invertido no sube el precio por sí solo.'**
  String informeInvertidoDetalle(String fecha);

  /// No description provided for @gastoSinAnotar.
  ///
  /// In es, this message translates to:
  /// **'Sin anotar'**
  String get gastoSinAnotar;

  /// No description provided for @informeSinCompra.
  ///
  /// In es, this message translates to:
  /// **'No incluye lo que pagó al comprarla.'**
  String get informeSinCompra;

  /// No description provided for @fotoDe.
  ///
  /// In es, this message translates to:
  /// **'{tipo} del {fecha}'**
  String fotoDe(String tipo, String fecha);

  /// No description provided for @facturaDe.
  ///
  /// In es, this message translates to:
  /// **'Factura: {tipo} del {fecha}'**
  String facturaDe(String tipo, String fecha);

  /// No description provided for @fotoIlegible.
  ///
  /// In es, this message translates to:
  /// **'Esta foto no se pudo incluir.'**
  String get fotoIlegible;

  /// No description provided for @paginaDe.
  ///
  /// In es, this message translates to:
  /// **'Página {n} de {total}'**
  String paginaDe(int n, int total);

  /// No description provided for @cifrado.
  ///
  /// In es, this message translates to:
  /// **'Cifrado de los datos'**
  String get cifrado;

  /// No description provided for @cifradoActivado.
  ///
  /// In es, this message translates to:
  /// **'Activado: tus registros y fotos están cifrados en este teléfono'**
  String get cifradoActivado;

  /// No description provided for @cifradoDesactivado.
  ///
  /// In es, this message translates to:
  /// **'Desactivado'**
  String get cifradoDesactivado;

  /// No description provided for @cifradoExplicacion.
  ///
  /// In es, this message translates to:
  /// **'Cifra tus registros y fotos en este teléfono con una clave que se guarda en el almacén seguro de Android. No tienes que recordar ninguna contraseña.'**
  String get cifradoExplicacion;

  /// No description provided for @cifrarLaBase.
  ///
  /// In es, this message translates to:
  /// **'Cifrar mis registros y fotos'**
  String get cifrarLaBase;

  /// No description provided for @cifradoFotos.
  ///
  /// In es, this message translates to:
  /// **'Las fotos también se cifran, después de quitarles la ubicación y los datos de la cámara.'**
  String get cifradoFotos;

  /// No description provided for @cifradoPerderClave.
  ///
  /// In es, this message translates to:
  /// **'Si el teléfono pierde la clave, por ejemplo al restablecerlo, los registros y fotos cifrados no se pueden abrir. Guarda un respaldo con contraseña.'**
  String get cifradoPerderClave;

  /// No description provided for @cifradoRespaldos.
  ///
  /// In es, this message translates to:
  /// **'Los respaldos no usan esta clave: se protegen con su propia contraseña.'**
  String get cifradoRespaldos;

  /// No description provided for @hacerRespaldo.
  ///
  /// In es, this message translates to:
  /// **'Hacer un respaldo'**
  String get hacerRespaldo;

  /// No description provided for @cifrarPregunta.
  ///
  /// In es, this message translates to:
  /// **'¿Cifrar tus registros y fotos?'**
  String get cifrarPregunta;

  /// No description provided for @descifrarPregunta.
  ///
  /// In es, this message translates to:
  /// **'¿Quitar el cifrado?'**
  String get descifrarPregunta;

  /// No description provided for @descifrarDetalle.
  ///
  /// In es, this message translates to:
  /// **'Tus registros y fotos quedarán sin cifrar en este teléfono.'**
  String get descifrarDetalle;

  /// No description provided for @cifrar.
  ///
  /// In es, this message translates to:
  /// **'Cifrar'**
  String get cifrar;

  /// No description provided for @descifrar.
  ///
  /// In es, this message translates to:
  /// **'Quitar el cifrado'**
  String get descifrar;

  /// No description provided for @cifrando.
  ///
  /// In es, this message translates to:
  /// **'Cifrando tus registros y fotos. No cierres la app.'**
  String get cifrando;

  /// No description provided for @descifrando.
  ///
  /// In es, this message translates to:
  /// **'Quitando el cifrado. No cierres la app.'**
  String get descifrando;

  /// No description provided for @baseCifrada.
  ///
  /// In es, this message translates to:
  /// **'Tus registros y fotos quedaron cifrados'**
  String get baseCifrada;

  /// No description provided for @baseDescifrada.
  ///
  /// In es, this message translates to:
  /// **'Tus registros y fotos quedaron sin cifrar'**
  String get baseDescifrada;

  /// No description provided for @cifradoFallo.
  ///
  /// In es, this message translates to:
  /// **'No se pudo cambiar el cifrado. Tus registros y fotos siguen como estaban.'**
  String get cifradoFallo;

  /// No description provided for @exportarCsv.
  ///
  /// In es, this message translates to:
  /// **'Exportar a CSV'**
  String get exportarCsv;

  /// No description provided for @exportarCsvResumen.
  ///
  /// In es, this message translates to:
  /// **'Historial, gastos o tanqueadas, para abrir en una hoja de cálculo'**
  String get exportarCsvResumen;

  /// No description provided for @csvDetalle.
  ///
  /// In es, this message translates to:
  /// **'Un archivo para cualquier hoja de cálculo: separado por comas y con punto decimal. Con los datos de {moto}.'**
  String csvDetalle(String moto);

  /// No description provided for @conjuntoHistorial.
  ///
  /// In es, this message translates to:
  /// **'Todo el historial ({n})'**
  String conjuntoHistorial(int n);

  /// No description provided for @conjuntoGastos.
  ///
  /// In es, this message translates to:
  /// **'Gastos ({n})'**
  String conjuntoGastos(int n);

  /// No description provided for @conjuntoTanqueadas.
  ///
  /// In es, this message translates to:
  /// **'Tanqueadas ({n})'**
  String conjuntoTanqueadas(int n);

  /// No description provided for @queExportar.
  ///
  /// In es, this message translates to:
  /// **'Qué exportar'**
  String get queExportar;

  /// No description provided for @incluirNotas.
  ///
  /// In es, this message translates to:
  /// **'Incluir las notas'**
  String get incluirNotas;

  /// No description provided for @incluirEstaciones.
  ///
  /// In es, this message translates to:
  /// **'Incluir las estaciones'**
  String get incluirEstaciones;

  /// No description provided for @privadasFuera.
  ///
  /// In es, this message translates to:
  /// **'Son privadas: quedan fuera salvo que las incluyas.'**
  String get privadasFuera;

  /// No description provided for @vistaPrevia.
  ///
  /// In es, this message translates to:
  /// **'Vista previa'**
  String get vistaPrevia;

  /// No description provided for @vistaPreviaDetalle.
  ///
  /// In es, this message translates to:
  /// **'Así empieza el archivo, tal como se guardará.'**
  String get vistaPreviaDetalle;

  /// No description provided for @filasMas.
  ///
  /// In es, this message translates to:
  /// **'{n, plural, =1{Y 1 fila más.} other{Y {n} filas más.}}'**
  String filasMas(int n);

  /// No description provided for @exportar.
  ///
  /// In es, this message translates to:
  /// **'Exportar'**
  String get exportar;

  /// No description provided for @archivoGuardado.
  ///
  /// In es, this message translates to:
  /// **'Archivo guardado'**
  String get archivoGuardado;

  /// No description provided for @si.
  ///
  /// In es, this message translates to:
  /// **'sí'**
  String get si;

  /// No description provided for @no.
  ///
  /// In es, this message translates to:
  /// **'no'**
  String get no;

  /// No description provided for @colFecha.
  ///
  /// In es, this message translates to:
  /// **'Fecha'**
  String get colFecha;

  /// No description provided for @colTipo.
  ///
  /// In es, this message translates to:
  /// **'Tipo'**
  String get colTipo;

  /// No description provided for @colOdometro.
  ///
  /// In es, this message translates to:
  /// **'Odómetro (km)'**
  String get colOdometro;

  /// No description provided for @colDistanciaTotal.
  ///
  /// In es, this message translates to:
  /// **'Distancia total (km)'**
  String get colDistanciaTotal;

  /// No description provided for @colTitulo.
  ///
  /// In es, this message translates to:
  /// **'Título'**
  String get colTitulo;

  /// No description provided for @colDetalle.
  ///
  /// In es, this message translates to:
  /// **'Detalle'**
  String get colDetalle;

  /// No description provided for @colImporte.
  ///
  /// In es, this message translates to:
  /// **'Importe (\$)'**
  String get colImporte;

  /// No description provided for @colCategoria.
  ///
  /// In es, this message translates to:
  /// **'Categoría'**
  String get colCategoria;

  /// No description provided for @colGrupo.
  ///
  /// In es, this message translates to:
  /// **'Grupo'**
  String get colGrupo;

  /// No description provided for @colRecurrente.
  ///
  /// In es, this message translates to:
  /// **'Recurrente'**
  String get colRecurrente;

  /// No description provided for @colLlena.
  ///
  /// In es, this message translates to:
  /// **'Llena'**
  String get colLlena;

  /// No description provided for @colLitros.
  ///
  /// In es, this message translates to:
  /// **'Litros'**
  String get colLitros;

  /// No description provided for @colGalones.
  ///
  /// In es, this message translates to:
  /// **'Galones'**
  String get colGalones;

  /// No description provided for @colPrecioUnitario.
  ///
  /// In es, this message translates to:
  /// **'Precio por unidad (\$)'**
  String get colPrecioUnitario;

  /// No description provided for @colUnidadPrecio.
  ///
  /// In es, this message translates to:
  /// **'Unidad del precio'**
  String get colUnidadPrecio;

  /// No description provided for @colTotal.
  ///
  /// In es, this message translates to:
  /// **'Total (\$)'**
  String get colTotal;

  /// No description provided for @colNivelDespues.
  ///
  /// In es, this message translates to:
  /// **'Nivel después (%)'**
  String get colNivelDespues;

  /// No description provided for @colFaltoAnterior.
  ///
  /// In es, this message translates to:
  /// **'Faltó anotar la anterior'**
  String get colFaltoAnterior;

  /// No description provided for @colNota.
  ///
  /// In es, this message translates to:
  /// **'Nota'**
  String get colNota;

  /// No description provided for @colEstacion.
  ///
  /// In es, this message translates to:
  /// **'Estación'**
  String get colEstacion;

  /// No description provided for @importarCsv.
  ///
  /// In es, this message translates to:
  /// **'Importar desde CSV'**
  String get importarCsv;

  /// No description provided for @importarCsvResumen.
  ///
  /// In es, this message translates to:
  /// **'Tanqueadas, gastos o lecturas de Rodaje o de otra app'**
  String get importarCsvResumen;

  /// No description provided for @importarExplicacion.
  ///
  /// In es, this message translates to:
  /// **'Trae tanqueadas, gastos o lecturas del odómetro a la moto activa, desde el CSV que exporta Rodaje o desde otra app u hoja de cálculo. Antes de guardar ves qué entra y qué no.'**
  String get importarExplicacion;

  /// No description provided for @csvDeRodaje.
  ///
  /// In es, this message translates to:
  /// **'Exportación de Rodaje'**
  String get csvDeRodaje;

  /// No description provided for @csvDeOtraApp.
  ///
  /// In es, this message translates to:
  /// **'De otra app u hoja de cálculo'**
  String get csvDeOtraApp;

  /// No description provided for @filasEnArchivo.
  ///
  /// In es, this message translates to:
  /// **'{n, plural, =1{1 fila} other{{n} filas}}'**
  String filasEnArchivo(int n);

  /// No description provided for @csvVacio.
  ///
  /// In es, this message translates to:
  /// **'El archivo está vacío.'**
  String get csvVacio;

  /// No description provided for @csvComillas.
  ///
  /// In es, this message translates to:
  /// **'El archivo tiene comillas sin cerrar y no se puede leer.'**
  String get csvComillas;

  /// No description provided for @csvMuyGrande.
  ///
  /// In es, this message translates to:
  /// **'El archivo es demasiado grande para un historial de motos.'**
  String get csvMuyGrande;

  /// No description provided for @csvNoReconocido.
  ///
  /// In es, this message translates to:
  /// **'No se encontró una columna de fecha. La primera fila debe tener los nombres de las columnas.'**
  String get csvNoReconocido;

  /// No description provided for @queContiene.
  ///
  /// In es, this message translates to:
  /// **'Qué contiene'**
  String get queContiene;

  /// No description provided for @claseTanqueadas.
  ///
  /// In es, this message translates to:
  /// **'Tanqueadas'**
  String get claseTanqueadas;

  /// No description provided for @claseGastos.
  ///
  /// In es, this message translates to:
  /// **'Gastos'**
  String get claseGastos;

  /// No description provided for @claseLecturas.
  ///
  /// In es, this message translates to:
  /// **'Lecturas'**
  String get claseLecturas;

  /// No description provided for @columnasDelArchivo.
  ///
  /// In es, this message translates to:
  /// **'Columnas del archivo'**
  String get columnasDelArchivo;

  /// No description provided for @ningunaColumna.
  ///
  /// In es, this message translates to:
  /// **'Ninguna'**
  String get ningunaColumna;

  /// No description provided for @separadorDecimal.
  ///
  /// In es, this message translates to:
  /// **'Separador decimal'**
  String get separadorDecimal;

  /// No description provided for @decimalComa.
  ///
  /// In es, this message translates to:
  /// **'Coma: 1.234,5'**
  String get decimalComa;

  /// No description provided for @decimalPunto.
  ///
  /// In es, this message translates to:
  /// **'Punto: 1,234.5'**
  String get decimalPunto;

  /// No description provided for @ordenFecha.
  ///
  /// In es, this message translates to:
  /// **'Orden de la fecha'**
  String get ordenFecha;

  /// No description provided for @fechaDiaMes.
  ///
  /// In es, this message translates to:
  /// **'Día/mes: 20/04'**
  String get fechaDiaMes;

  /// No description provided for @fechaMesDia.
  ///
  /// In es, this message translates to:
  /// **'Mes/día: 04/20'**
  String get fechaMesDia;

  /// No description provided for @llenaSiNoDice.
  ///
  /// In es, this message translates to:
  /// **'Si una fila no lo dice, tomarla como tanque lleno'**
  String get llenaSiNoDice;

  /// No description provided for @faltaColumnaFecha.
  ///
  /// In es, this message translates to:
  /// **'Elige la columna de la fecha.'**
  String get faltaColumnaFecha;

  /// No description provided for @faltaColumnaOdometro.
  ///
  /// In es, this message translates to:
  /// **'Elige la columna del odómetro.'**
  String get faltaColumnaOdometro;

  /// No description provided for @faltaColumnaImporte.
  ///
  /// In es, this message translates to:
  /// **'Elige la columna del valor.'**
  String get faltaColumnaImporte;

  /// No description provided for @faltaDosDeTres.
  ///
  /// In es, this message translates to:
  /// **'Elige dos de estas: volumen, precio por unidad o total.'**
  String get faltaDosDeTres;

  /// No description provided for @antesDeImportar.
  ///
  /// In es, this message translates to:
  /// **'Antes de importar'**
  String get antesDeImportar;

  /// No description provided for @seImportaranN.
  ///
  /// In es, this message translates to:
  /// **'{n, plural, =0{No hay filas para importar} =1{Se importará 1 registro} other{Se importarán {n} registros}}'**
  String seImportaranN(int n);

  /// No description provided for @conAdvertenciasN.
  ///
  /// In es, this message translates to:
  /// **'{n, plural, =1{1 con advertencias: quedará por revisar} other{{n} con advertencias: quedarán por revisar}}'**
  String conAdvertenciasN(int n);

  /// No description provided for @duplicadasN.
  ///
  /// In es, this message translates to:
  /// **'{n, plural, =1{1 posible duplicado: ya está anotado o se repite en el archivo} other{{n} posibles duplicados: ya están anotados o se repiten en el archivo}}'**
  String duplicadasN(int n);

  /// No description provided for @importarDuplicados.
  ///
  /// In es, this message translates to:
  /// **'Importar también los posibles duplicados'**
  String get importarDuplicados;

  /// No description provided for @importarDuplicadosDetalle.
  ///
  /// In es, this message translates to:
  /// **'Quedarán por revisar.'**
  String get importarDuplicadosDetalle;

  /// No description provided for @conErroresN.
  ///
  /// In es, this message translates to:
  /// **'{n, plural, =1{1 con errores: no se importa} other{{n} con errores: no se importan}}'**
  String conErroresN(int n);

  /// No description provided for @omitidasN.
  ///
  /// In es, this message translates to:
  /// **'{n, plural, =1{1 omitida} other{{n} omitidas}}'**
  String omitidasN(int n);

  /// No description provided for @asiQuedan.
  ///
  /// In es, this message translates to:
  /// **'Así quedan las primeras'**
  String get asiQuedan;

  /// No description provided for @filasConProblemas.
  ///
  /// In es, this message translates to:
  /// **'Filas que no entran o se revisan'**
  String get filasConProblemas;

  /// No description provided for @filaN.
  ///
  /// In es, this message translates to:
  /// **'Fila {n}'**
  String filaN(int n);

  /// No description provided for @problemaFalta.
  ///
  /// In es, this message translates to:
  /// **'Falta {columna}'**
  String problemaFalta(String columna);

  /// No description provided for @problemaNoEsNumero.
  ///
  /// In es, this message translates to:
  /// **'{columna}: «{texto}» no es un número'**
  String problemaNoEsNumero(String columna, String texto);

  /// No description provided for @problemaFechaIlegible.
  ///
  /// In es, this message translates to:
  /// **'No se entiende la fecha «{texto}»'**
  String problemaFechaIlegible(String texto);

  /// No description provided for @problemaFechaInexistente.
  ///
  /// In es, this message translates to:
  /// **'La fecha {texto} no existe'**
  String problemaFechaInexistente(String texto);

  /// No description provided for @problemaValorDesconocido.
  ///
  /// In es, this message translates to:
  /// **'{columna}: no se entiende «{texto}»'**
  String problemaValorDesconocido(String columna, String texto);

  /// No description provided for @problemaFueraDeRango.
  ///
  /// In es, this message translates to:
  /// **'{columna}: «{texto}» no puede ser'**
  String problemaFueraDeRango(String columna, String texto);

  /// No description provided for @problemaSinCalcular.
  ///
  /// In es, this message translates to:
  /// **'Faltan cifras: se necesitan dos de volumen, precio por unidad y total'**
  String get problemaSinCalcular;

  /// No description provided for @omitidaTanqueada.
  ///
  /// In es, this message translates to:
  /// **'Es una tanqueada: impórtala desde el CSV de tanqueadas'**
  String get omitidaTanqueada;

  /// No description provided for @omitidaGasto.
  ///
  /// In es, this message translates to:
  /// **'Es un gasto: impórtalo desde el CSV de gastos'**
  String get omitidaGasto;

  /// No description provided for @omitidaNoSeImporta.
  ///
  /// In es, this message translates to:
  /// **'El CSV no trae sus detalles: anótalo desde su formulario'**
  String get omitidaNoSeImporta;

  /// No description provided for @categoriaComoOtros.
  ///
  /// In es, this message translates to:
  /// **'Categoría desconocida: se guarda como Otros'**
  String get categoriaComoOtros;

  /// No description provided for @importarN.
  ///
  /// In es, this message translates to:
  /// **'{n, plural, =1{Importar 1 registro} other{Importar {n} registros}}'**
  String importarN(int n);

  /// No description provided for @importando.
  ///
  /// In es, this message translates to:
  /// **'Importando…'**
  String get importando;

  /// No description provided for @importadosN.
  ///
  /// In es, this message translates to:
  /// **'{n, plural, =1{Se importó 1 registro} other{Se importaron {n} registros}}'**
  String importadosN(int n);

  /// No description provided for @importacionFallo.
  ///
  /// In es, this message translates to:
  /// **'No se importó nada. Tu información sigue como estaba.'**
  String get importacionFallo;

  /// No description provided for @venderOCompartirResumen.
  ///
  /// In es, this message translates to:
  /// **'Valoración, informe de venta y exportar tus datos'**
  String get venderOCompartirResumen;

  /// No description provided for @valoracion.
  ///
  /// In es, this message translates to:
  /// **'Valoración para la venta'**
  String get valoracion;

  /// No description provided for @valoracionResumen.
  ///
  /// In es, this message translates to:
  /// **'Un rango de precio a partir de anuncios de motos como la tuya'**
  String get valoracionResumen;

  /// No description provided for @valorComercial.
  ///
  /// In es, this message translates to:
  /// **'Valor comercial estimado'**
  String get valorComercial;

  /// No description provided for @datosInsuficientes.
  ///
  /// In es, this message translates to:
  /// **'Datos insuficientes'**
  String get datosInsuficientes;

  /// No description provided for @anunciosVigentes.
  ///
  /// In es, this message translates to:
  /// **'{n, plural, =0{Ningún anuncio vigente.} =1{1 anuncio vigente.} other{{n} anuncios vigentes.}}'**
  String anunciosVigentes(int n);

  /// No description provided for @faltanAnuncios.
  ///
  /// In es, this message translates to:
  /// **'{n, plural, =1{Falta 1 para estimar un rango.} other{Faltan {n} para estimar un rango.}}'**
  String faltanAnuncios(int n);

  /// No description provided for @rangoMinMax.
  ///
  /// In es, this message translates to:
  /// **'Mínimo y máximo de {n} anuncios. Baja confianza: con 5 o más se usan los percentiles 25 y 75.'**
  String rangoMinMax(int n);

  /// No description provided for @rangoPercentiles.
  ///
  /// In es, this message translates to:
  /// **'Percentiles 25 y 75 de {n} anuncios.'**
  String rangoPercentiles(int n);

  /// No description provided for @ajustadoPorKm.
  ///
  /// In es, this message translates to:
  /// **'Cada precio se llevó a los {km} de tu moto.'**
  String ajustadoPorKm(String km);

  /// No description provided for @deMercado.
  ///
  /// In es, this message translates to:
  /// **'Según los anuncios'**
  String get deMercado;

  /// No description provided for @conTusAjustes.
  ///
  /// In es, this message translates to:
  /// **'Con tus ajustes'**
  String get conTusAjustes;

  /// No description provided for @preciosPedidos.
  ///
  /// In es, this message translates to:
  /// **'Son precios pedidos en anuncios, no lo que se pagó.'**
  String get preciosPedidos;

  /// No description provided for @ajustesDeclarados.
  ///
  /// In es, this message translates to:
  /// **'Ajustes que declaras'**
  String get ajustesDeclarados;

  /// No description provided for @ajustesDeclaradosDetalle.
  ///
  /// In es, this message translates to:
  /// **'Estado, accesorios o reparaciones pendientes, en porcentaje. Se muestran aparte del rango.'**
  String get ajustesDeclaradosDetalle;

  /// No description provided for @agregarAjuste.
  ///
  /// In es, this message translates to:
  /// **'Agregar ajuste'**
  String get agregarAjuste;

  /// No description provided for @ajusteQue.
  ///
  /// In es, this message translates to:
  /// **'Qué es'**
  String get ajusteQue;

  /// No description provided for @ajustePorcentaje.
  ///
  /// In es, this message translates to:
  /// **'Porcentaje'**
  String get ajustePorcentaje;

  /// No description provided for @ajustePorcentajeAyuda.
  ///
  /// In es, this message translates to:
  /// **'Negativo si baja el valor, como −5 por una llanta por cambiar. Entre −50 y 50.'**
  String get ajustePorcentajeAyuda;

  /// No description provided for @ajusteInvalido.
  ///
  /// In es, this message translates to:
  /// **'Escribe qué es y un porcentaje entre −50 y 50, distinto de cero'**
  String get ajusteInvalido;

  /// No description provided for @quitarAjuste.
  ///
  /// In es, this message translates to:
  /// **'Quitar {que}'**
  String quitarAjuste(String que);

  /// No description provided for @ajusteDe.
  ///
  /// In es, this message translates to:
  /// **'{que}, {pct}'**
  String ajusteDe(String que, String pct);

  /// No description provided for @dineroInvertido.
  ///
  /// In es, this message translates to:
  /// **'Dinero invertido'**
  String get dineroInvertido;

  /// No description provided for @dineroInvertidoDetalle.
  ///
  /// In es, this message translates to:
  /// **'Lo que has pagado por la moto y en ella no sube su valor por sí solo.'**
  String get dineroInvertidoDetalle;

  /// No description provided for @compra.
  ///
  /// In es, this message translates to:
  /// **'Compra'**
  String get compra;

  /// No description provided for @sinGastosAnotados.
  ///
  /// In es, this message translates to:
  /// **'Todavía no hay gastos anotados.'**
  String get sinGastosAnotados;

  /// No description provided for @anunciosN.
  ///
  /// In es, this message translates to:
  /// **'Anuncios ({n})'**
  String anunciosN(int n);

  /// No description provided for @agregarAnuncio.
  ///
  /// In es, this message translates to:
  /// **'Agregar anuncio'**
  String get agregarAnuncio;

  /// No description provided for @anuncio.
  ///
  /// In es, this message translates to:
  /// **'Anuncio'**
  String get anuncio;

  /// No description provided for @precioPedido.
  ///
  /// In es, this message translates to:
  /// **'Precio pedido'**
  String get precioPedido;

  /// No description provided for @vistoEl.
  ///
  /// In es, this message translates to:
  /// **'Visto el'**
  String get vistoEl;

  /// No description provided for @anioDelModelo.
  ///
  /// In es, this message translates to:
  /// **'Año del modelo'**
  String get anioDelModelo;

  /// No description provided for @kilometrajeDelAnuncio.
  ///
  /// In es, this message translates to:
  /// **'Kilometraje'**
  String get kilometrajeDelAnuncio;

  /// No description provided for @dondeLoViste.
  ///
  /// In es, this message translates to:
  /// **'Dónde lo viste'**
  String get dondeLoViste;

  /// No description provided for @dondeLoVisteAyuda.
  ///
  /// In es, this message translates to:
  /// **'Solo para ti: no sale en el informe.'**
  String get dondeLoVisteAyuda;

  /// No description provided for @escribePrecio.
  ///
  /// In es, this message translates to:
  /// **'Escribe el precio'**
  String get escribePrecio;

  /// No description provided for @escribeDonde.
  ///
  /// In es, this message translates to:
  /// **'Escribe dónde lo viste'**
  String get escribeDonde;

  /// No description provided for @fechaNoFutura.
  ///
  /// In es, this message translates to:
  /// **'La fecha no puede ser futura'**
  String get fechaNoFutura;

  /// No description provided for @anioFueraDeRango.
  ///
  /// In es, this message translates to:
  /// **'Escribe un año entre 1900 y 2100'**
  String get anioFueraDeRango;

  /// No description provided for @noCuentaFuturo.
  ///
  /// In es, this message translates to:
  /// **'No cuenta: la fecha es futura'**
  String get noCuentaFuturo;

  /// No description provided for @noCuentaVencido.
  ///
  /// In es, this message translates to:
  /// **'No cuenta: tiene más de 180 días'**
  String get noCuentaVencido;

  /// No description provided for @noCuentaOtroAnio.
  ///
  /// In es, this message translates to:
  /// **'No cuenta: más de 2 años de diferencia con tu moto'**
  String get noCuentaOtroAnio;

  /// No description provided for @anuncioBorrado.
  ///
  /// In es, this message translates to:
  /// **'Anuncio borrado'**
  String get anuncioBorrado;

  /// No description provided for @borrarAnuncio.
  ///
  /// In es, this message translates to:
  /// **'Borrar anuncio'**
  String get borrarAnuncio;

  /// No description provided for @pasoDe.
  ///
  /// In es, this message translates to:
  /// **'Paso {n} de {total}'**
  String pasoDe(int n, int total);

  /// No description provided for @respaldoPuedeTardar.
  ///
  /// In es, this message translates to:
  /// **'En un teléfono lento puede tardar cerca de un minuto. No cierres la app.'**
  String get respaldoPuedeTardar;

  /// No description provided for @etapaLeer.
  ///
  /// In es, this message translates to:
  /// **'Leyendo tus datos'**
  String get etapaLeer;

  /// No description provided for @etapaFotos.
  ///
  /// In es, this message translates to:
  /// **'Juntando las fotos'**
  String get etapaFotos;

  /// No description provided for @etapaArmar.
  ///
  /// In es, this message translates to:
  /// **'Armando el archivo'**
  String get etapaArmar;

  /// No description provided for @etapaCifrar.
  ///
  /// In es, this message translates to:
  /// **'Cifrando con tu contraseña'**
  String get etapaCifrar;

  /// No description provided for @etapaComprobar.
  ///
  /// In es, this message translates to:
  /// **'Comprobando que el respaldo se puede abrir'**
  String get etapaComprobar;

  /// No description provided for @etapaAbrir.
  ///
  /// In es, this message translates to:
  /// **'Abriendo el respaldo'**
  String get etapaAbrir;

  /// No description provided for @etapaCargar.
  ///
  /// In es, this message translates to:
  /// **'Cargando los datos y las fotos'**
  String get etapaCargar;

  /// No description provided for @etapaRevisar.
  ///
  /// In es, this message translates to:
  /// **'Comprobando los datos'**
  String get etapaRevisar;

  /// No description provided for @etapaReemplazar.
  ///
  /// In es, this message translates to:
  /// **'Reemplazando tus datos'**
  String get etapaReemplazar;

  /// No description provided for @restaurarRespaldo.
  ///
  /// In es, this message translates to:
  /// **'Restaurar un respaldo'**
  String get restaurarRespaldo;

  /// No description provided for @restaurarRespaldoDetalle.
  ///
  /// In es, this message translates to:
  /// **'Se comprueba completo antes de reemplazar lo que tienes ahora.'**
  String get restaurarRespaldoDetalle;

  /// No description provided for @elegirArchivo.
  ///
  /// In es, this message translates to:
  /// **'Elegir archivo'**
  String get elegirArchivo;

  /// No description provided for @respaldoConContrasena.
  ///
  /// In es, this message translates to:
  /// **'Este respaldo tiene contraseña'**
  String get respaldoConContrasena;

  /// No description provided for @abrir.
  ///
  /// In es, this message translates to:
  /// **'Abrir'**
  String get abrir;

  /// No description provided for @respaldoDel.
  ///
  /// In es, this message translates to:
  /// **'Respaldo del {fecha}'**
  String respaldoDel(String fecha);

  /// No description provided for @respaldoVacio.
  ///
  /// In es, this message translates to:
  /// **'No tiene motos'**
  String get respaldoVacio;

  /// No description provided for @registrosEntre.
  ///
  /// In es, this message translates to:
  /// **'{n, plural, =0{Sin registros} =1{1 registro, del {desde}} other{{n} registros, del {desde} al {hasta}}}'**
  String registrosEntre(int n, String desde, String hasta);

  /// No description provided for @fotosEnRespaldo.
  ///
  /// In es, this message translates to:
  /// **'{n, plural, =1{1 foto} other{{n} fotos}}'**
  String fotosEnRespaldo(int n);

  /// No description provided for @fotosFaltantes.
  ///
  /// In es, this message translates to:
  /// **'{n, plural, =1{Falta 1 foto, de un registro del {fechas}. Lo demás está completo.} other{Faltan {n} fotos, de registros del {fechas}. Lo demás está completo.}}'**
  String fotosFaltantes(int n, String fechas);

  /// No description provided for @reemplazaTodo.
  ///
  /// In es, this message translates to:
  /// **'Reemplazará todo lo que hay ahora en este teléfono. Se conserva una copia de lo actual.'**
  String get reemplazaTodo;

  /// No description provided for @reemplazar.
  ///
  /// In es, this message translates to:
  /// **'Reemplazar'**
  String get reemplazar;

  /// No description provided for @respaldoRestaurado.
  ///
  /// In es, this message translates to:
  /// **'Respaldo restaurado'**
  String get respaldoRestaurado;

  /// No description provided for @errorNoEsRespaldo.
  ///
  /// In es, this message translates to:
  /// **'Ese archivo no es un respaldo de Rodaje.'**
  String get errorNoEsRespaldo;

  /// No description provided for @errorContrasena.
  ///
  /// In es, this message translates to:
  /// **'La contraseña no es correcta o el archivo está dañado.'**
  String get errorContrasena;

  /// No description provided for @errorRespaldoNuevo.
  ///
  /// In es, this message translates to:
  /// **'Lo creó una versión más nueva. Actualiza Rodaje y vuelve a intentarlo.'**
  String get errorRespaldoNuevo;

  /// No description provided for @errorRespaldoDanado.
  ///
  /// In es, this message translates to:
  /// **'El respaldo está dañado: {motivo}. No se cambió nada.'**
  String errorRespaldoDanado(String motivo);

  /// No description provided for @errorRespaldoOtro.
  ///
  /// In es, this message translates to:
  /// **'No se pudo completar. Tu información sigue como estaba.'**
  String get errorRespaldoOtro;

  /// No description provided for @documentosYMultas.
  ///
  /// In es, this message translates to:
  /// **'Documentos y multas'**
  String get documentosYMultas;

  /// No description provided for @documentosYMultasDetalle.
  ///
  /// In es, this message translates to:
  /// **'SOAT, tecnomecánica y comparendos'**
  String get documentosYMultasDetalle;

  /// No description provided for @docVigente.
  ///
  /// In es, this message translates to:
  /// **'Vigente'**
  String get docVigente;

  /// No description provided for @docPorVencer.
  ///
  /// In es, this message translates to:
  /// **'Por vencer'**
  String get docPorVencer;

  /// No description provided for @docVencido.
  ///
  /// In es, this message translates to:
  /// **'Vencido'**
  String get docVencido;

  /// No description provided for @docSinRegistrar.
  ///
  /// In es, this message translates to:
  /// **'Sin registrar'**
  String get docSinRegistrar;

  /// No description provided for @docVenceEnDias.
  ///
  /// In es, this message translates to:
  /// **'{dias, plural, =0{Vence hoy} =1{Vence mañana} other{Vence en {dias} días}}'**
  String docVenceEnDias(int dias);

  /// No description provided for @docVencioHace.
  ///
  /// In es, this message translates to:
  /// **'{dias, plural, =1{Venció ayer} other{Venció hace {dias} días}}'**
  String docVencioHace(int dias);

  /// No description provided for @docCubreHasta.
  ///
  /// In es, this message translates to:
  /// **'Cubre hasta el {fecha}'**
  String docCubreHasta(String fecha);

  /// No description provided for @docEmpieza.
  ///
  /// In es, this message translates to:
  /// **'El nuevo empieza el {fecha}'**
  String docEmpieza(String fecha);

  /// No description provided for @docSinCobertura.
  ///
  /// In es, this message translates to:
  /// **'Sin cobertura hoy'**
  String get docSinCobertura;

  /// No description provided for @docSinVencimiento.
  ///
  /// In es, this message translates to:
  /// **'Sin fecha de vencimiento'**
  String get docSinVencimiento;

  /// No description provided for @docLinea.
  ///
  /// In es, this message translates to:
  /// **'{documento}: {estado}'**
  String docLinea(String documento, String estado);

  /// No description provided for @docRegistrar.
  ///
  /// In es, this message translates to:
  /// **'Registrar'**
  String get docRegistrar;

  /// No description provided for @docRenovar.
  ///
  /// In es, this message translates to:
  /// **'Renovar'**
  String get docRenovar;

  /// No description provided for @docOtro.
  ///
  /// In es, this message translates to:
  /// **'Otro documento'**
  String get docOtro;

  /// No description provided for @docOtrosTitulo.
  ///
  /// In es, this message translates to:
  /// **'Otros documentos'**
  String get docOtrosTitulo;

  /// No description provided for @docHistorial.
  ///
  /// In es, this message translates to:
  /// **'Anteriores'**
  String get docHistorial;

  /// No description provided for @docManual.
  ///
  /// In es, this message translates to:
  /// **'Todo lo anotas tú: la app no consulta a ninguna entidad ni usa Internet.'**
  String get docManual;

  /// No description provided for @docNombre.
  ///
  /// In es, this message translates to:
  /// **'Nombre del documento'**
  String get docNombre;

  /// No description provided for @docDesde.
  ///
  /// In es, this message translates to:
  /// **'Vigente desde'**
  String get docDesde;

  /// No description provided for @docDesdeAyuda.
  ///
  /// In es, this message translates to:
  /// **'El día en que empieza a cubrir. Si el documento no lo dice, el de expedición.'**
  String get docDesdeAyuda;

  /// No description provided for @docVence.
  ///
  /// In es, this message translates to:
  /// **'Vence el'**
  String get docVence;

  /// No description provided for @docVenceAyuda.
  ///
  /// In es, this message translates to:
  /// **'El último día que cubre, como dice el documento'**
  String get docVenceAyuda;

  /// No description provided for @docVenceAntes.
  ///
  /// In es, this message translates to:
  /// **'Vence antes de empezar'**
  String get docVenceAntes;

  /// No description provided for @docFaltaFecha.
  ///
  /// In es, this message translates to:
  /// **'Anota al menos una de las dos fechas'**
  String get docFaltaFecha;

  /// No description provided for @docEntidad.
  ///
  /// In es, this message translates to:
  /// **'Entidad'**
  String get docEntidad;

  /// No description provided for @docAseguradora.
  ///
  /// In es, this message translates to:
  /// **'Aseguradora'**
  String get docAseguradora;

  /// No description provided for @docCda.
  ///
  /// In es, this message translates to:
  /// **'Centro de diagnóstico (CDA)'**
  String get docCda;

  /// No description provided for @docNumero.
  ///
  /// In es, this message translates to:
  /// **'Número de póliza o certificado'**
  String get docNumero;

  /// No description provided for @docPrivado.
  ///
  /// In es, this message translates to:
  /// **'Privado: no sale en el informe ni en las exportaciones'**
  String get docPrivado;

  /// No description provided for @docAnotarPago.
  ///
  /// In es, this message translates to:
  /// **'Anotar lo pagado'**
  String get docAnotarPago;

  /// No description provided for @docAnotarPagoDetalle.
  ///
  /// In es, this message translates to:
  /// **'Va a los gastos, repartido entre los días que cubre'**
  String get docAnotarPagoDetalle;

  /// No description provided for @docFechaPago.
  ///
  /// In es, this message translates to:
  /// **'Fecha del pago'**
  String get docFechaPago;

  /// No description provided for @docPagado.
  ///
  /// In es, this message translates to:
  /// **'Pagado: {valor} el {fecha}. Se corrige en la bitácora.'**
  String docPagado(String valor, String fecha);

  /// No description provided for @docGuardado.
  ///
  /// In es, this message translates to:
  /// **'Documento guardado'**
  String get docGuardado;

  /// No description provided for @docBorrarPregunta.
  ///
  /// In es, this message translates to:
  /// **'¿Borrar este documento?'**
  String get docBorrarPregunta;

  /// No description provided for @docBorrarDetalle.
  ///
  /// In es, this message translates to:
  /// **'También se quita de los gastos lo pagado que se anotó con él.'**
  String get docBorrarDetalle;

  /// No description provided for @docBorrado.
  ///
  /// In es, this message translates to:
  /// **'Documento borrado'**
  String get docBorrado;

  /// No description provided for @multasTitulo.
  ///
  /// In es, this message translates to:
  /// **'Multas'**
  String get multasTitulo;

  /// No description provided for @multaSinRegistradas.
  ///
  /// In es, this message translates to:
  /// **'Sin multas registradas'**
  String get multaSinRegistradas;

  /// No description provided for @multaSinPendientes.
  ///
  /// In es, this message translates to:
  /// **'Sin multas pendientes'**
  String get multaSinPendientes;

  /// No description provided for @multaPendientes.
  ///
  /// In es, this message translates to:
  /// **'{n, plural, =1{1 pendiente por {valor}} other{{n} pendientes por {valor}}}'**
  String multaPendientes(int n, String valor);

  /// No description provided for @multaSinValor.
  ///
  /// In es, this message translates to:
  /// **'{n, plural, =1{1 sin valor anotado} other{{n} sin valor anotado}}'**
  String multaSinValor(int n);

  /// No description provided for @multaImpugnadas.
  ///
  /// In es, this message translates to:
  /// **'{n, plural, =1{1 impugnada} other{{n} impugnadas}}'**
  String multaImpugnadas(int n);

  /// No description provided for @multaRegistrar.
  ///
  /// In es, this message translates to:
  /// **'Registrar multa'**
  String get multaRegistrar;

  /// No description provided for @multa.
  ///
  /// In es, this message translates to:
  /// **'Multa'**
  String get multa;

  /// No description provided for @multaFecha.
  ///
  /// In es, this message translates to:
  /// **'Fecha del comparendo'**
  String get multaFecha;

  /// No description provided for @multaMotivo.
  ///
  /// In es, this message translates to:
  /// **'Código o motivo'**
  String get multaMotivo;

  /// No description provided for @multaNumero.
  ///
  /// In es, this message translates to:
  /// **'Número de comparendo u orden'**
  String get multaNumero;

  /// No description provided for @multaValor.
  ///
  /// In es, this message translates to:
  /// **'Valor'**
  String get multaValor;

  /// No description provided for @multaEstado.
  ///
  /// In es, this message translates to:
  /// **'Estado'**
  String get multaEstado;

  /// No description provided for @multaPendiente.
  ///
  /// In es, this message translates to:
  /// **'Pendiente'**
  String get multaPendiente;

  /// No description provided for @multaPagada.
  ///
  /// In es, this message translates to:
  /// **'Pagada'**
  String get multaPagada;

  /// No description provided for @multaImpugnada.
  ///
  /// In es, this message translates to:
  /// **'Impugnada'**
  String get multaImpugnada;

  /// No description provided for @multaAnulada.
  ///
  /// In es, this message translates to:
  /// **'Anulada'**
  String get multaAnulada;

  /// No description provided for @multaCuantoPagaste.
  ///
  /// In es, this message translates to:
  /// **'Cuánto pagaste'**
  String get multaCuantoPagaste;

  /// No description provided for @multaPagoAntes.
  ///
  /// In es, this message translates to:
  /// **'No puede ser antes del comparendo'**
  String get multaPagoAntes;

  /// No description provided for @multaSinDinero.
  ///
  /// In es, this message translates to:
  /// **'Impugnada o anulada no suma nada a los gastos'**
  String get multaSinDinero;

  /// No description provided for @multaGuardada.
  ///
  /// In es, this message translates to:
  /// **'Multa guardada'**
  String get multaGuardada;

  /// No description provided for @multaBorrarPregunta.
  ///
  /// In es, this message translates to:
  /// **'¿Borrar esta multa?'**
  String get multaBorrarPregunta;

  /// No description provided for @multaBorrarDetalle.
  ///
  /// In es, this message translates to:
  /// **'Si la anotaste pagada, también se quita de los gastos.'**
  String get multaBorrarDetalle;

  /// No description provided for @multaBorrada.
  ///
  /// In es, this message translates to:
  /// **'Multa borrada'**
  String get multaBorrada;

  /// No description provided for @multaSinMotivo.
  ///
  /// In es, this message translates to:
  /// **'Sin motivo anotado'**
  String get multaSinMotivo;

  /// No description provided for @avisoDocumento.
  ///
  /// In es, this message translates to:
  /// **'{moto}: {documento}'**
  String avisoDocumento(String moto, String documento);

  /// No description provided for @avisoDocVence.
  ///
  /// In es, this message translates to:
  /// **'{dias, plural, =0{Vence hoy} =1{Vence mañana} other{Vence en {dias} días, el {fecha}}}'**
  String avisoDocVence(int dias, String fecha);

  /// No description provided for @avisoDocVencido.
  ///
  /// In es, this message translates to:
  /// **'Venció el {fecha}. Si ya lo renovaste, anótalo.'**
  String avisoDocVencido(String fecha);

  /// No description provided for @seccionDocumentos.
  ///
  /// In es, this message translates to:
  /// **'Documentos y multas'**
  String get seccionDocumentos;

  /// No description provided for @resumenDocumentos.
  ///
  /// In es, this message translates to:
  /// **'Vigencias y si hay multas pendientes, sin números de póliza ni de comparendo'**
  String get resumenDocumentos;

  /// No description provided for @informeDocumentosDeclarado.
  ///
  /// In es, this message translates to:
  /// **'Declarado por el propietario: Rodaje no consulta a ninguna entidad. No incluye números de póliza, de certificado ni de comparendo.'**
  String get informeDocumentosDeclarado;

  /// No description provided for @informeMultasPendientes.
  ///
  /// In es, this message translates to:
  /// **'Multas pendientes'**
  String get informeMultasPendientes;

  /// No description provided for @informeMultasN.
  ///
  /// In es, this message translates to:
  /// **'{n, plural, =0{Ninguna declarada} =1{Sí, 1 declarada} other{Sí, {n} declaradas}}'**
  String informeMultasN(int n);

  /// No description provided for @informeDocHasta.
  ///
  /// In es, this message translates to:
  /// **'{estado}, hasta el {fecha}'**
  String informeDocHasta(String estado, String fecha);

  /// No description provided for @informeDocSinDeclarar.
  ///
  /// In es, this message translates to:
  /// **'Sin vigencia declarada'**
  String get informeDocSinDeclarar;

  /// No description provided for @colDocumento.
  ///
  /// In es, this message translates to:
  /// **'Documento'**
  String get colDocumento;

  /// No description provided for @colDesde.
  ///
  /// In es, this message translates to:
  /// **'Desde'**
  String get colDesde;

  /// No description provided for @colVence.
  ///
  /// In es, this message translates to:
  /// **'Vence'**
  String get colVence;

  /// No description provided for @colEntidad.
  ///
  /// In es, this message translates to:
  /// **'Entidad'**
  String get colEntidad;

  /// No description provided for @colMotivo.
  ///
  /// In es, this message translates to:
  /// **'Motivo'**
  String get colMotivo;

  /// No description provided for @colValor.
  ///
  /// In es, this message translates to:
  /// **'Valor (\$)'**
  String get colValor;

  /// No description provided for @colEstado.
  ///
  /// In es, this message translates to:
  /// **'Estado'**
  String get colEstado;

  /// No description provided for @colFechaPago.
  ///
  /// In es, this message translates to:
  /// **'Fecha de pago'**
  String get colFechaPago;

  /// No description provided for @colNumero.
  ///
  /// In es, this message translates to:
  /// **'Número'**
  String get colNumero;

  /// No description provided for @conjuntoDocumentos.
  ///
  /// In es, this message translates to:
  /// **'Documentos ({n})'**
  String conjuntoDocumentos(int n);

  /// No description provided for @conjuntoMultas.
  ///
  /// In es, this message translates to:
  /// **'Multas ({n})'**
  String conjuntoMultas(int n);

  /// No description provided for @incluirNumerosYNotas.
  ///
  /// In es, this message translates to:
  /// **'Incluir números de póliza o comparendo y notas'**
  String get incluirNumerosYNotas;

  /// No description provided for @claseDocumentos.
  ///
  /// In es, this message translates to:
  /// **'Documentos'**
  String get claseDocumentos;

  /// No description provided for @claseMultas.
  ///
  /// In es, this message translates to:
  /// **'Multas'**
  String get claseMultas;

  /// No description provided for @pagoVinculado.
  ///
  /// In es, this message translates to:
  /// **'El pago ya estaba en tus gastos: se vincula sin anotarlo otra vez'**
  String get pagoVinculado;
}

class _TextosDelegate extends LocalizationsDelegate<Textos> {
  const _TextosDelegate();

  @override
  Future<Textos> load(Locale locale) {
    return SynchronousFuture<Textos>(lookupTextos(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['es'].contains(locale.languageCode);

  @override
  bool shouldReload(_TextosDelegate old) => false;
}

Textos lookupTextos(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'es':
      return TextosEs();
  }

  throw FlutterError(
    'Textos.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
