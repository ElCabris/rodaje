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
