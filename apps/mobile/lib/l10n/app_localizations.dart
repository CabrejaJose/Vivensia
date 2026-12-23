import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_es.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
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
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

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
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('es'),
  ];

  /// Nombre comercial de la app. No se traduce.
  ///
  /// In es, this message translates to:
  /// **'Vivensia'**
  String get appName;

  /// Eslogan de la marca.
  ///
  /// In es, this message translates to:
  /// **'Organiza menos. Vive más.'**
  String get tagline;

  /// Título cuando una ruta no existe.
  ///
  /// In es, this message translates to:
  /// **'No encontramos esta página'**
  String get routeNotFoundTitle;

  /// Botón para volver a la pantalla de inicio.
  ///
  /// In es, this message translates to:
  /// **'Ir al inicio'**
  String get goHome;

  /// Botón solo visible en builds de desarrollo.
  ///
  /// In es, this message translates to:
  /// **'Ver sistema de diseño'**
  String get openShowcase;

  /// No description provided for @showcaseTitle.
  ///
  /// In es, this message translates to:
  /// **'Sistema de diseño'**
  String get showcaseTitle;

  /// No description provided for @showcaseDemoData.
  ///
  /// In es, this message translates to:
  /// **'Datos de ejemplo'**
  String get showcaseDemoData;

  /// No description provided for @themeLabel.
  ///
  /// In es, this message translates to:
  /// **'Tema'**
  String get themeLabel;

  /// No description provided for @themeLight.
  ///
  /// In es, this message translates to:
  /// **'Claro'**
  String get themeLight;

  /// No description provided for @themeDark.
  ///
  /// In es, this message translates to:
  /// **'Oscuro'**
  String get themeDark;

  /// No description provided for @themeSystem.
  ///
  /// In es, this message translates to:
  /// **'Sistema'**
  String get themeSystem;

  /// No description provided for @sectionColors.
  ///
  /// In es, this message translates to:
  /// **'Colores'**
  String get sectionColors;

  /// No description provided for @sectionTypography.
  ///
  /// In es, this message translates to:
  /// **'Tipografía'**
  String get sectionTypography;

  /// No description provided for @sectionButtons.
  ///
  /// In es, this message translates to:
  /// **'Botones'**
  String get sectionButtons;

  /// No description provided for @sectionInputs.
  ///
  /// In es, this message translates to:
  /// **'Campos de texto'**
  String get sectionInputs;

  /// No description provided for @sectionCards.
  ///
  /// In es, this message translates to:
  /// **'Tarjetas'**
  String get sectionCards;

  /// No description provided for @sectionBadges.
  ///
  /// In es, this message translates to:
  /// **'Etiquetas'**
  String get sectionBadges;

  /// No description provided for @sectionSelectors.
  ///
  /// In es, this message translates to:
  /// **'Selectores'**
  String get sectionSelectors;

  /// No description provided for @sectionProgress.
  ///
  /// In es, this message translates to:
  /// **'Progreso'**
  String get sectionProgress;

  /// No description provided for @sectionLists.
  ///
  /// In es, this message translates to:
  /// **'Listas'**
  String get sectionLists;

  /// No description provided for @sectionOverlays.
  ///
  /// In es, this message translates to:
  /// **'Diálogos y hojas'**
  String get sectionOverlays;

  /// No description provided for @sectionStates.
  ///
  /// In es, this message translates to:
  /// **'Estados'**
  String get sectionStates;

  /// No description provided for @sectionSkeleton.
  ///
  /// In es, this message translates to:
  /// **'Marcadores de carga'**
  String get sectionSkeleton;

  /// No description provided for @colorPrimary.
  ///
  /// In es, this message translates to:
  /// **'Primario'**
  String get colorPrimary;

  /// No description provided for @colorSecondary.
  ///
  /// In es, this message translates to:
  /// **'Secundario'**
  String get colorSecondary;

  /// No description provided for @colorTertiary.
  ///
  /// In es, this message translates to:
  /// **'Terciario'**
  String get colorTertiary;

  /// No description provided for @colorGold.
  ///
  /// In es, this message translates to:
  /// **'Dorado'**
  String get colorGold;

  /// No description provided for @colorSuccess.
  ///
  /// In es, this message translates to:
  /// **'Éxito'**
  String get colorSuccess;

  /// No description provided for @colorWarning.
  ///
  /// In es, this message translates to:
  /// **'Aviso'**
  String get colorWarning;

  /// No description provided for @colorError.
  ///
  /// In es, this message translates to:
  /// **'Error'**
  String get colorError;

  /// No description provided for @colorInfo.
  ///
  /// In es, this message translates to:
  /// **'Información'**
  String get colorInfo;

  /// No description provided for @buttonPrimary.
  ///
  /// In es, this message translates to:
  /// **'Acción principal'**
  String get buttonPrimary;

  /// No description provided for @buttonSecondary.
  ///
  /// In es, this message translates to:
  /// **'Secundaria'**
  String get buttonSecondary;

  /// No description provided for @buttonTertiary.
  ///
  /// In es, this message translates to:
  /// **'Terciaria'**
  String get buttonTertiary;

  /// No description provided for @buttonLoading.
  ///
  /// In es, this message translates to:
  /// **'Guardando…'**
  String get buttonLoading;

  /// No description provided for @buttonDisabled.
  ///
  /// In es, this message translates to:
  /// **'No disponible'**
  String get buttonDisabled;

  /// No description provided for @fieldEmailLabel.
  ///
  /// In es, this message translates to:
  /// **'Correo electrónico'**
  String get fieldEmailLabel;

  /// No description provided for @fieldEmailHint.
  ///
  /// In es, this message translates to:
  /// **'nombre@ejemplo.com'**
  String get fieldEmailHint;

  /// No description provided for @fieldEmailHelper.
  ///
  /// In es, this message translates to:
  /// **'Lo usaremos para iniciar sesión'**
  String get fieldEmailHelper;

  /// No description provided for @fieldEmailError.
  ///
  /// In es, this message translates to:
  /// **'Introduce un correo válido'**
  String get fieldEmailError;

  /// No description provided for @fieldPasswordLabel.
  ///
  /// In es, this message translates to:
  /// **'Contraseña'**
  String get fieldPasswordLabel;

  /// No description provided for @showPassword.
  ///
  /// In es, this message translates to:
  /// **'Mostrar contraseña'**
  String get showPassword;

  /// No description provided for @hidePassword.
  ///
  /// In es, this message translates to:
  /// **'Ocultar contraseña'**
  String get hidePassword;

  /// No description provided for @demoCleaningTitle.
  ///
  /// In es, this message translates to:
  /// **'Limpieza'**
  String get demoCleaningTitle;

  /// No description provided for @demoPendingTasks.
  ///
  /// In es, this message translates to:
  /// **'{count, plural, =0{Sin tareas pendientes} =1{1 tarea pendiente} other{{count} tareas pendientes}}'**
  String demoPendingTasks(int count);

  /// No description provided for @demoBudgetTitle.
  ///
  /// In es, this message translates to:
  /// **'Presupuesto mensual'**
  String get demoBudgetTitle;

  /// No description provided for @demoPercentUsed.
  ///
  /// In es, this message translates to:
  /// **'{percent} % usado'**
  String demoPercentUsed(int percent);

  /// No description provided for @demoShoppingTitle.
  ///
  /// In es, this message translates to:
  /// **'Compras'**
  String get demoShoppingTitle;

  /// No description provided for @demoProducts.
  ///
  /// In es, this message translates to:
  /// **'{count, plural, =0{Sin productos} =1{1 producto} other{{count} productos}}'**
  String demoProducts(int count);

  /// No description provided for @badgeDone.
  ///
  /// In es, this message translates to:
  /// **'Hecho'**
  String get badgeDone;

  /// No description provided for @badgeDueSoon.
  ///
  /// In es, this message translates to:
  /// **'Pronto'**
  String get badgeDueSoon;

  /// No description provided for @badgeOverdue.
  ///
  /// In es, this message translates to:
  /// **'Atrasada'**
  String get badgeOverdue;

  /// No description provided for @badgeNew.
  ///
  /// In es, this message translates to:
  /// **'Nuevo'**
  String get badgeNew;

  /// No description provided for @badgeAchievement.
  ///
  /// In es, this message translates to:
  /// **'Logro'**
  String get badgeAchievement;

  /// No description provided for @badgeShared.
  ///
  /// In es, this message translates to:
  /// **'Compartido'**
  String get badgeShared;

  /// No description provided for @badgeInfo.
  ///
  /// In es, this message translates to:
  /// **'Novedad'**
  String get badgeInfo;

  /// No description provided for @roomKitchen.
  ///
  /// In es, this message translates to:
  /// **'Cocina'**
  String get roomKitchen;

  /// No description provided for @roomBathroom.
  ///
  /// In es, this message translates to:
  /// **'Baño'**
  String get roomBathroom;

  /// No description provided for @roomLivingRoom.
  ///
  /// In es, this message translates to:
  /// **'Sala'**
  String get roomLivingRoom;

  /// No description provided for @roomBedroom.
  ///
  /// In es, this message translates to:
  /// **'Dormitorio'**
  String get roomBedroom;

  /// No description provided for @periodDay.
  ///
  /// In es, this message translates to:
  /// **'Día'**
  String get periodDay;

  /// No description provided for @periodWeek.
  ///
  /// In es, this message translates to:
  /// **'Semana'**
  String get periodWeek;

  /// No description provided for @periodMonth.
  ///
  /// In es, this message translates to:
  /// **'Mes'**
  String get periodMonth;

  /// No description provided for @openDialog.
  ///
  /// In es, this message translates to:
  /// **'Abrir diálogo'**
  String get openDialog;

  /// No description provided for @openSheet.
  ///
  /// In es, this message translates to:
  /// **'Abrir hoja inferior'**
  String get openSheet;

  /// No description provided for @dialogDeleteTaskTitle.
  ///
  /// In es, this message translates to:
  /// **'¿Eliminar tarea?'**
  String get dialogDeleteTaskTitle;

  /// No description provided for @dialogDeleteTaskMessage.
  ///
  /// In es, this message translates to:
  /// **'Esta acción no se puede deshacer.'**
  String get dialogDeleteTaskMessage;

  /// No description provided for @cancel.
  ///
  /// In es, this message translates to:
  /// **'Cancelar'**
  String get cancel;

  /// No description provided for @delete.
  ///
  /// In es, this message translates to:
  /// **'Eliminar'**
  String get delete;

  /// No description provided for @save.
  ///
  /// In es, this message translates to:
  /// **'Guardar'**
  String get save;

  /// No description provided for @sheetNewTaskTitle.
  ///
  /// In es, this message translates to:
  /// **'Nueva tarea'**
  String get sheetNewTaskTitle;

  /// No description provided for @sheetTaskNameLabel.
  ///
  /// In es, this message translates to:
  /// **'Nombre de la tarea'**
  String get sheetTaskNameLabel;

  /// No description provided for @emptyTasksTitle.
  ///
  /// In es, this message translates to:
  /// **'Aún no hay tareas'**
  String get emptyTasksTitle;

  /// No description provided for @emptyTasksMessage.
  ///
  /// In es, this message translates to:
  /// **'Crea tu primera tarea para empezar a organizar tu hogar.'**
  String get emptyTasksMessage;

  /// No description provided for @emptyTasksAction.
  ///
  /// In es, this message translates to:
  /// **'Crear tarea'**
  String get emptyTasksAction;

  /// No description provided for @errorGenericTitle.
  ///
  /// In es, this message translates to:
  /// **'Algo salió mal'**
  String get errorGenericTitle;

  /// No description provided for @errorGenericMessage.
  ///
  /// In es, this message translates to:
  /// **'No pudimos cargar la información. Revisa tu conexión e inténtalo de nuevo.'**
  String get errorGenericMessage;

  /// No description provided for @retry.
  ///
  /// In es, this message translates to:
  /// **'Reintentar'**
  String get retry;

  /// No description provided for @loading.
  ///
  /// In es, this message translates to:
  /// **'Cargando…'**
  String get loading;

  /// No description provided for @navHome.
  ///
  /// In es, this message translates to:
  /// **'Inicio'**
  String get navHome;

  /// No description provided for @navTasks.
  ///
  /// In es, this message translates to:
  /// **'Tareas'**
  String get navTasks;

  /// No description provided for @navShopping.
  ///
  /// In es, this message translates to:
  /// **'Compras'**
  String get navShopping;

  /// No description provided for @navAgenda.
  ///
  /// In es, this message translates to:
  /// **'Agenda'**
  String get navAgenda;

  /// No description provided for @navMore.
  ///
  /// In es, this message translates to:
  /// **'Más'**
  String get navMore;

  /// No description provided for @greetingMorning.
  ///
  /// In es, this message translates to:
  /// **'Buenos días'**
  String get greetingMorning;

  /// No description provided for @greetingAfternoon.
  ///
  /// In es, this message translates to:
  /// **'Buenas tardes'**
  String get greetingAfternoon;

  /// No description provided for @greetingEvening.
  ///
  /// In es, this message translates to:
  /// **'Buenas noches'**
  String get greetingEvening;

  /// No description provided for @greetingSubtitle.
  ///
  /// In es, this message translates to:
  /// **'Hagamos de hoy un gran día.'**
  String get greetingSubtitle;

  /// No description provided for @myHousehold.
  ///
  /// In es, this message translates to:
  /// **'Mi hogar'**
  String get myHousehold;

  /// No description provided for @demoHouseholdName.
  ///
  /// In es, this message translates to:
  /// **'Hogar de ejemplo'**
  String get demoHouseholdName;

  /// No description provided for @householdSwitcherHint.
  ///
  /// In es, this message translates to:
  /// **'Cambiar de hogar'**
  String get householdSwitcherHint;

  /// No description provided for @householdSheetTitle.
  ///
  /// In es, this message translates to:
  /// **'Tus hogares'**
  String get householdSheetTitle;

  /// No description provided for @householdSheetMessage.
  ///
  /// In es, this message translates to:
  /// **'Pronto podrás crear hogares, invitar a tu familia y cambiar entre ellos.'**
  String get householdSheetMessage;

  /// No description provided for @notifications.
  ///
  /// In es, this message translates to:
  /// **'Notificaciones'**
  String get notifications;

  /// No description provided for @todayEyebrow.
  ///
  /// In es, this message translates to:
  /// **'Tu hogar hoy'**
  String get todayEyebrow;

  /// No description provided for @todayAllGood.
  ///
  /// In es, this message translates to:
  /// **'Todo bajo control'**
  String get todayAllGood;

  /// No description provided for @todayAttentionNeeded.
  ///
  /// In es, this message translates to:
  /// **'{count, plural, =1{1 pendiente para hoy} other{{count} pendientes para hoy}}'**
  String todayAttentionNeeded(int count);

  /// No description provided for @statTasks.
  ///
  /// In es, this message translates to:
  /// **'Tareas'**
  String get statTasks;

  /// No description provided for @statShopping.
  ///
  /// In es, this message translates to:
  /// **'Compras'**
  String get statShopping;

  /// No description provided for @statEvents.
  ///
  /// In es, this message translates to:
  /// **'Eventos'**
  String get statEvents;

  /// No description provided for @statSemantics.
  ///
  /// In es, this message translates to:
  /// **'{label}: {count}'**
  String statSemantics(String label, int count);

  /// No description provided for @organizeYourHome.
  ///
  /// In es, this message translates to:
  /// **'Organiza tu hogar'**
  String get organizeYourHome;

  /// No description provided for @moduleCleaning.
  ///
  /// In es, this message translates to:
  /// **'Limpieza'**
  String get moduleCleaning;

  /// No description provided for @moduleFinances.
  ///
  /// In es, this message translates to:
  /// **'Finanzas'**
  String get moduleFinances;

  /// No description provided for @moduleShopping.
  ///
  /// In es, this message translates to:
  /// **'Compras'**
  String get moduleShopping;

  /// No description provided for @modulePantry.
  ///
  /// In es, this message translates to:
  /// **'Despensa'**
  String get modulePantry;

  /// No description provided for @moduleCalendar.
  ///
  /// In es, this message translates to:
  /// **'Calendario'**
  String get moduleCalendar;

  /// No description provided for @moduleRecipes.
  ///
  /// In es, this message translates to:
  /// **'Recetas y menús'**
  String get moduleRecipes;

  /// No description provided for @moduleMaintenance.
  ///
  /// In es, this message translates to:
  /// **'Mantenimiento'**
  String get moduleMaintenance;

  /// No description provided for @moduleDocuments.
  ///
  /// In es, this message translates to:
  /// **'Documentos'**
  String get moduleDocuments;

  /// No description provided for @moduleFamily.
  ///
  /// In es, this message translates to:
  /// **'Mi familia'**
  String get moduleFamily;

  /// No description provided for @moduleAssistant.
  ///
  /// In es, this message translates to:
  /// **'Asistente inteligente'**
  String get moduleAssistant;

  /// No description provided for @moduleSettings.
  ///
  /// In es, this message translates to:
  /// **'Configuración'**
  String get moduleSettings;

  /// No description provided for @recipesSubtitle.
  ///
  /// In es, this message translates to:
  /// **'Menú semanal'**
  String get recipesSubtitle;

  /// No description provided for @documentsSubtitle.
  ///
  /// In es, this message translates to:
  /// **'Tus archivos'**
  String get documentsSubtitle;

  /// No description provided for @demoUpcomingEvents.
  ///
  /// In es, this message translates to:
  /// **'{count, plural, =0{Sin eventos próximos} =1{1 evento próximo} other{{count} eventos próximos}}'**
  String demoUpcomingEvents(int count);

  /// No description provided for @demoUpcomingMaintenance.
  ///
  /// In es, this message translates to:
  /// **'{count, plural, =0{Sin revisiones próximas} =1{1 revisión próxima} other{{count} revisiones próximas}}'**
  String demoUpcomingMaintenance(int count);

  /// No description provided for @demoFamilyMembers.
  ///
  /// In es, this message translates to:
  /// **'{count, plural, =1{1 integrante} other{{count} integrantes}}'**
  String demoFamilyMembers(int count);

  /// No description provided for @assistantPrompt.
  ///
  /// In es, this message translates to:
  /// **'¿Qué necesitas organizar hoy?'**
  String get assistantPrompt;

  /// No description provided for @comingSoon.
  ///
  /// In es, this message translates to:
  /// **'Próximamente'**
  String get comingSoon;

  /// No description provided for @comingSoonMessage.
  ///
  /// In es, this message translates to:
  /// **'Estamos preparando esta sección para que organizar tu hogar sea aún más fácil.'**
  String get comingSoonMessage;

  /// No description provided for @tasksPlaceholderTitle.
  ///
  /// In es, this message translates to:
  /// **'Aquí verás las tareas del hogar'**
  String get tasksPlaceholderTitle;

  /// No description provided for @shoppingPlaceholderTitle.
  ///
  /// In es, this message translates to:
  /// **'Aquí verás tus listas de compras'**
  String get shoppingPlaceholderTitle;

  /// No description provided for @agendaPlaceholderTitle.
  ///
  /// In es, this message translates to:
  /// **'Aquí verás los eventos del hogar'**
  String get agendaPlaceholderTitle;

  /// No description provided for @moreFeatures.
  ///
  /// In es, this message translates to:
  /// **'Funciones'**
  String get moreFeatures;

  /// No description provided for @moreAppearance.
  ///
  /// In es, this message translates to:
  /// **'Apariencia'**
  String get moreAppearance;

  /// No description provided for @moreDevelopment.
  ///
  /// In es, this message translates to:
  /// **'Desarrollo'**
  String get moreDevelopment;

  /// No description provided for @welcomeTitle.
  ///
  /// In es, this message translates to:
  /// **'Tu hogar, en armonía'**
  String get welcomeTitle;

  /// No description provided for @welcomeSubtitle.
  ///
  /// In es, this message translates to:
  /// **'Limpieza, compras, finanzas y agenda familiar en un solo lugar.'**
  String get welcomeSubtitle;

  /// No description provided for @createAccount.
  ///
  /// In es, this message translates to:
  /// **'Crear cuenta'**
  String get createAccount;

  /// No description provided for @haveAccount.
  ///
  /// In es, this message translates to:
  /// **'Ya tengo cuenta'**
  String get haveAccount;

  /// No description provided for @signInTitle.
  ///
  /// In es, this message translates to:
  /// **'Inicia sesión'**
  String get signInTitle;

  /// No description provided for @signInSubtitle.
  ///
  /// In es, this message translates to:
  /// **'Qué bueno verte de nuevo.'**
  String get signInSubtitle;

  /// No description provided for @signInAction.
  ///
  /// In es, this message translates to:
  /// **'Iniciar sesión'**
  String get signInAction;

  /// No description provided for @signingIn.
  ///
  /// In es, this message translates to:
  /// **'Iniciando sesión…'**
  String get signingIn;

  /// No description provided for @forgotPasswordLink.
  ///
  /// In es, this message translates to:
  /// **'¿Olvidaste tu contraseña?'**
  String get forgotPasswordLink;

  /// No description provided for @noAccountPrompt.
  ///
  /// In es, this message translates to:
  /// **'¿No tienes cuenta? Crear una'**
  String get noAccountPrompt;

  /// No description provided for @signUpTitle.
  ///
  /// In es, this message translates to:
  /// **'Crea tu cuenta'**
  String get signUpTitle;

  /// No description provided for @signUpSubtitle.
  ///
  /// In es, this message translates to:
  /// **'Empieza a organizar tu hogar en minutos.'**
  String get signUpSubtitle;

  /// No description provided for @signUpAction.
  ///
  /// In es, this message translates to:
  /// **'Crear cuenta'**
  String get signUpAction;

  /// No description provided for @signingUp.
  ///
  /// In es, this message translates to:
  /// **'Creando cuenta…'**
  String get signingUp;

  /// No description provided for @haveAccountPrompt.
  ///
  /// In es, this message translates to:
  /// **'¿Ya tienes cuenta? Inicia sesión'**
  String get haveAccountPrompt;

  /// No description provided for @displayNameLabel.
  ///
  /// In es, this message translates to:
  /// **'Tu nombre'**
  String get displayNameLabel;

  /// No description provided for @displayNameHelper.
  ///
  /// In es, this message translates to:
  /// **'Así te verá tu familia en Vivensia.'**
  String get displayNameHelper;

  /// No description provided for @passwordRulesHelper.
  ///
  /// In es, this message translates to:
  /// **'Mínimo {min} caracteres, con letras y números.'**
  String passwordRulesHelper(int min);

  /// No description provided for @confirmEmailTitle.
  ///
  /// In es, this message translates to:
  /// **'Revisa tu correo'**
  String get confirmEmailTitle;

  /// No description provided for @confirmEmailMessage.
  ///
  /// In es, this message translates to:
  /// **'Si la dirección es correcta, te enviamos un enlace para confirmar tu cuenta. Después podrás iniciar sesión.'**
  String get confirmEmailMessage;

  /// No description provided for @backToSignIn.
  ///
  /// In es, this message translates to:
  /// **'Volver a iniciar sesión'**
  String get backToSignIn;

  /// No description provided for @forgotPasswordTitle.
  ///
  /// In es, this message translates to:
  /// **'Recupera tu contraseña'**
  String get forgotPasswordTitle;

  /// No description provided for @forgotPasswordSubtitle.
  ///
  /// In es, this message translates to:
  /// **'Te enviaremos un enlace para crear una nueva.'**
  String get forgotPasswordSubtitle;

  /// No description provided for @sendResetLink.
  ///
  /// In es, this message translates to:
  /// **'Enviar enlace'**
  String get sendResetLink;

  /// No description provided for @sendingResetLink.
  ///
  /// In es, this message translates to:
  /// **'Enviando…'**
  String get sendingResetLink;

  /// No description provided for @resetLinkSentMessage.
  ///
  /// In es, this message translates to:
  /// **'Si existe una cuenta con ese correo, recibirás un enlace en unos minutos.'**
  String get resetLinkSentMessage;

  /// No description provided for @errorEmailRequired.
  ///
  /// In es, this message translates to:
  /// **'Introduce tu correo electrónico'**
  String get errorEmailRequired;

  /// No description provided for @errorEmailInvalid.
  ///
  /// In es, this message translates to:
  /// **'Introduce un correo válido'**
  String get errorEmailInvalid;

  /// No description provided for @errorPasswordRequired.
  ///
  /// In es, this message translates to:
  /// **'Introduce tu contraseña'**
  String get errorPasswordRequired;

  /// No description provided for @errorPasswordTooShort.
  ///
  /// In es, this message translates to:
  /// **'Debe tener al menos {min} caracteres'**
  String errorPasswordTooShort(int min);

  /// No description provided for @errorPasswordNeedsLetter.
  ///
  /// In es, this message translates to:
  /// **'Debe incluir al menos una letra'**
  String get errorPasswordNeedsLetter;

  /// No description provided for @errorPasswordNeedsDigit.
  ///
  /// In es, this message translates to:
  /// **'Debe incluir al menos un número'**
  String get errorPasswordNeedsDigit;

  /// No description provided for @errorNameRequired.
  ///
  /// In es, this message translates to:
  /// **'Introduce tu nombre'**
  String get errorNameRequired;

  /// No description provided for @errorNameTooLong.
  ///
  /// In es, this message translates to:
  /// **'Máximo {max} caracteres'**
  String errorNameTooLong(int max);

  /// No description provided for @authErrorInvalidCredentials.
  ///
  /// In es, this message translates to:
  /// **'Correo o contraseña incorrectos.'**
  String get authErrorInvalidCredentials;

  /// No description provided for @authErrorEmailNotConfirmed.
  ///
  /// In es, this message translates to:
  /// **'Confirma tu correo con el enlace que te enviamos antes de iniciar sesión.'**
  String get authErrorEmailNotConfirmed;

  /// No description provided for @authErrorEmailInUse.
  ///
  /// In es, this message translates to:
  /// **'Ya existe una cuenta con ese correo. Inicia sesión o recupera tu contraseña.'**
  String get authErrorEmailInUse;

  /// No description provided for @authErrorWeakPassword.
  ///
  /// In es, this message translates to:
  /// **'Esa contraseña es demasiado débil. Prueba con una más larga.'**
  String get authErrorWeakPassword;

  /// No description provided for @authErrorInvalidEmail.
  ///
  /// In es, this message translates to:
  /// **'Revisa el correo electrónico.'**
  String get authErrorInvalidEmail;

  /// No description provided for @authErrorRateLimited.
  ///
  /// In es, this message translates to:
  /// **'Demasiados intentos. Espera unos minutos e inténtalo de nuevo.'**
  String get authErrorRateLimited;

  /// No description provided for @authErrorSignupDisabled.
  ///
  /// In es, this message translates to:
  /// **'El registro no está disponible en este momento.'**
  String get authErrorSignupDisabled;

  /// No description provided for @authErrorNetwork.
  ///
  /// In es, this message translates to:
  /// **'No hay conexión. Revisa tu internet e inténtalo de nuevo.'**
  String get authErrorNetwork;

  /// No description provided for @authErrorUnexpected.
  ///
  /// In es, this message translates to:
  /// **'Algo salió mal. Inténtalo de nuevo.'**
  String get authErrorUnexpected;

  /// No description provided for @moreAccount.
  ///
  /// In es, this message translates to:
  /// **'Cuenta'**
  String get moreAccount;

  /// No description provided for @signOut.
  ///
  /// In es, this message translates to:
  /// **'Cerrar sesión'**
  String get signOut;

  /// No description provided for @signOutConfirmTitle.
  ///
  /// In es, this message translates to:
  /// **'¿Cerrar sesión?'**
  String get signOutConfirmTitle;

  /// No description provided for @signOutConfirmMessage.
  ///
  /// In es, this message translates to:
  /// **'Podrás volver a entrar con tu correo y contraseña.'**
  String get signOutConfirmMessage;

  /// No description provided for @demoModeTitle.
  ///
  /// In es, this message translates to:
  /// **'Modo demostración'**
  String get demoModeTitle;

  /// No description provided for @demoModeMessage.
  ///
  /// In es, this message translates to:
  /// **'No hay servidor configurado: la app muestra datos de ejemplo y no requiere cuenta.'**
  String get demoModeMessage;

  /// No description provided for @onboardingTitle.
  ///
  /// In es, this message translates to:
  /// **'¿Cómo te llamamos?'**
  String get onboardingTitle;

  /// No description provided for @onboardingSubtitle.
  ///
  /// In es, this message translates to:
  /// **'Tu nombre aparecerá en las tareas y listas que compartas con tu hogar.'**
  String get onboardingSubtitle;

  /// No description provided for @languageLabel.
  ///
  /// In es, this message translates to:
  /// **'Idioma'**
  String get languageLabel;

  /// Nombre del idioma en su propio idioma (no se traduce).
  ///
  /// In es, this message translates to:
  /// **'Español'**
  String get languageSpanish;

  /// No description provided for @languageEnglish.
  ///
  /// In es, this message translates to:
  /// **'English'**
  String get languageEnglish;

  /// No description provided for @continueAction.
  ///
  /// In es, this message translates to:
  /// **'Continuar'**
  String get continueAction;

  /// No description provided for @savingProfile.
  ///
  /// In es, this message translates to:
  /// **'Guardando…'**
  String get savingProfile;

  /// No description provided for @profileTitle.
  ///
  /// In es, this message translates to:
  /// **'Mi perfil'**
  String get profileTitle;

  /// No description provided for @saveChanges.
  ///
  /// In es, this message translates to:
  /// **'Guardar cambios'**
  String get saveChanges;

  /// No description provided for @profileSaved.
  ///
  /// In es, this message translates to:
  /// **'Perfil actualizado.'**
  String get profileSaved;

  /// No description provided for @profileSaveError.
  ///
  /// In es, this message translates to:
  /// **'No pudimos guardar los cambios. Revisa tu conexión e inténtalo de nuevo.'**
  String get profileSaveError;

  /// No description provided for @greetingMorningNamed.
  ///
  /// In es, this message translates to:
  /// **'Buenos días, {name}'**
  String greetingMorningNamed(String name);

  /// No description provided for @greetingAfternoonNamed.
  ///
  /// In es, this message translates to:
  /// **'Buenas tardes, {name}'**
  String greetingAfternoonNamed(String name);

  /// No description provided for @greetingEveningNamed.
  ///
  /// In es, this message translates to:
  /// **'Buenas noches, {name}'**
  String greetingEveningNamed(String name);

  /// No description provided for @householdSetupTitle.
  ///
  /// In es, this message translates to:
  /// **'Tu hogar'**
  String get householdSetupTitle;

  /// No description provided for @householdSetupSubtitle.
  ///
  /// In es, this message translates to:
  /// **'Crea un hogar nuevo o únete al de tu familia con un código de invitación.'**
  String get householdSetupSubtitle;

  /// No description provided for @createHouseholdOption.
  ///
  /// In es, this message translates to:
  /// **'Crear un hogar'**
  String get createHouseholdOption;

  /// No description provided for @createHouseholdOptionHint.
  ///
  /// In es, this message translates to:
  /// **'Serás titular e invitarás a los demás.'**
  String get createHouseholdOptionHint;

  /// No description provided for @joinHouseholdOption.
  ///
  /// In es, this message translates to:
  /// **'Unirme con un código'**
  String get joinHouseholdOption;

  /// No description provided for @joinHouseholdOptionHint.
  ///
  /// In es, this message translates to:
  /// **'Alguien de tu hogar te comparte un código de 8 caracteres.'**
  String get joinHouseholdOptionHint;

  /// No description provided for @createHouseholdTitle.
  ///
  /// In es, this message translates to:
  /// **'Nuevo hogar'**
  String get createHouseholdTitle;

  /// No description provided for @createHouseholdSubtitle.
  ///
  /// In es, this message translates to:
  /// **'Podrás cambiar estos datos más adelante.'**
  String get createHouseholdSubtitle;

  /// No description provided for @householdNameLabel.
  ///
  /// In es, this message translates to:
  /// **'Nombre del hogar'**
  String get householdNameLabel;

  /// No description provided for @householdNameHint.
  ///
  /// In es, this message translates to:
  /// **'Casa de la familia Pérez'**
  String get householdNameHint;

  /// No description provided for @currencyLabel.
  ///
  /// In es, this message translates to:
  /// **'Moneda'**
  String get currencyLabel;

  /// No description provided for @timeZoneLabel.
  ///
  /// In es, this message translates to:
  /// **'Zona horaria'**
  String get timeZoneLabel;

  /// No description provided for @createHouseholdAction.
  ///
  /// In es, this message translates to:
  /// **'Crear hogar'**
  String get createHouseholdAction;

  /// No description provided for @creatingHousehold.
  ///
  /// In es, this message translates to:
  /// **'Creando…'**
  String get creatingHousehold;

  /// No description provided for @joinHouseholdTitle.
  ///
  /// In es, this message translates to:
  /// **'Unirme a un hogar'**
  String get joinHouseholdTitle;

  /// No description provided for @joinHouseholdSubtitle.
  ///
  /// In es, this message translates to:
  /// **'Escribe el código que te compartieron. Caduca a los 7 días.'**
  String get joinHouseholdSubtitle;

  /// No description provided for @invitationCodeLabel.
  ///
  /// In es, this message translates to:
  /// **'Código de invitación'**
  String get invitationCodeLabel;

  /// No description provided for @joinHouseholdAction.
  ///
  /// In es, this message translates to:
  /// **'Unirme'**
  String get joinHouseholdAction;

  /// No description provided for @joining.
  ///
  /// In es, this message translates to:
  /// **'Uniéndome…'**
  String get joining;

  /// No description provided for @errorHouseholdNameRequired.
  ///
  /// In es, this message translates to:
  /// **'Escribe un nombre para el hogar'**
  String get errorHouseholdNameRequired;

  /// No description provided for @errorHouseholdNameTooLong.
  ///
  /// In es, this message translates to:
  /// **'Máximo {max} caracteres'**
  String errorHouseholdNameTooLong(int max);

  /// No description provided for @errorInvitationCodeFormat.
  ///
  /// In es, this message translates to:
  /// **'El código tiene 8 letras y números'**
  String get errorInvitationCodeFormat;

  /// No description provided for @householdErrorNetwork.
  ///
  /// In es, this message translates to:
  /// **'No hay conexión. Revisa tu internet e inténtalo de nuevo.'**
  String get householdErrorNetwork;

  /// No description provided for @householdErrorForbidden.
  ///
  /// In es, this message translates to:
  /// **'No tienes permiso para hacer esto en este hogar.'**
  String get householdErrorForbidden;

  /// No description provided for @householdErrorLastOwner.
  ///
  /// In es, this message translates to:
  /// **'Eres la única persona titular. Nombra a otra antes de salir o cambiar tu rol.'**
  String get householdErrorLastOwner;

  /// No description provided for @householdErrorInvalidCode.
  ///
  /// In es, this message translates to:
  /// **'Ese código no es válido o ya se usó.'**
  String get householdErrorInvalidCode;

  /// No description provided for @householdErrorExpiredCode.
  ///
  /// In es, this message translates to:
  /// **'Ese código caducó. Pide uno nuevo.'**
  String get householdErrorExpiredCode;

  /// No description provided for @householdErrorAlreadyMember.
  ///
  /// In es, this message translates to:
  /// **'Ya formas parte de ese hogar.'**
  String get householdErrorAlreadyMember;

  /// No description provided for @householdErrorLimit.
  ///
  /// In es, this message translates to:
  /// **'Has alcanzado el límite. Elimina algo antes de crear más.'**
  String get householdErrorLimit;

  /// No description provided for @householdErrorInvalidInput.
  ///
  /// In es, this message translates to:
  /// **'Revisa los datos e inténtalo de nuevo.'**
  String get householdErrorInvalidInput;

  /// No description provided for @householdErrorUnexpected.
  ///
  /// In es, this message translates to:
  /// **'Algo salió mal. Inténtalo de nuevo.'**
  String get householdErrorUnexpected;

  /// No description provided for @roleOwner.
  ///
  /// In es, this message translates to:
  /// **'Titular'**
  String get roleOwner;

  /// No description provided for @roleAdmin.
  ///
  /// In es, this message translates to:
  /// **'Admin'**
  String get roleAdmin;

  /// No description provided for @roleMember.
  ///
  /// In es, this message translates to:
  /// **'Integrante'**
  String get roleMember;

  /// No description provided for @youSuffix.
  ///
  /// In es, this message translates to:
  /// **'(tú)'**
  String get youSuffix;

  /// No description provided for @memberNoName.
  ///
  /// In es, this message translates to:
  /// **'Sin nombre'**
  String get memberNoName;

  /// No description provided for @membersSection.
  ///
  /// In es, this message translates to:
  /// **'Integrantes'**
  String get membersSection;

  /// No description provided for @householdDetailsSection.
  ///
  /// In es, this message translates to:
  /// **'Hogar'**
  String get householdDetailsSection;

  /// No description provided for @editHousehold.
  ///
  /// In es, this message translates to:
  /// **'Editar hogar'**
  String get editHousehold;

  /// No description provided for @inviteMember.
  ///
  /// In es, this message translates to:
  /// **'Invitar a alguien'**
  String get inviteMember;

  /// No description provided for @invitationsSection.
  ///
  /// In es, this message translates to:
  /// **'Invitaciones pendientes'**
  String get invitationsSection;

  /// No description provided for @invitationCreatedTitle.
  ///
  /// In es, this message translates to:
  /// **'Comparte este código'**
  String get invitationCreatedTitle;

  /// No description provided for @invitationCreatedMessage.
  ///
  /// In es, this message translates to:
  /// **'Quien lo use entrará como {role}. Caduca el {date}.'**
  String invitationCreatedMessage(String role, String date);

  /// No description provided for @copyCode.
  ///
  /// In es, this message translates to:
  /// **'Copiar código'**
  String get copyCode;

  /// No description provided for @codeCopied.
  ///
  /// In es, this message translates to:
  /// **'Código copiado'**
  String get codeCopied;

  /// No description provided for @done.
  ///
  /// In es, this message translates to:
  /// **'Listo'**
  String get done;

  /// No description provided for @revokeInvitation.
  ///
  /// In es, this message translates to:
  /// **'Revocar'**
  String get revokeInvitation;

  /// No description provided for @invitationExpires.
  ///
  /// In es, this message translates to:
  /// **'Caduca el {date}'**
  String invitationExpires(String date);

  /// No description provided for @inviteAsLabel.
  ///
  /// In es, this message translates to:
  /// **'Invitar como'**
  String get inviteAsLabel;

  /// No description provided for @makeOwner.
  ///
  /// In es, this message translates to:
  /// **'Hacer titular'**
  String get makeOwner;

  /// No description provided for @makeAdmin.
  ///
  /// In es, this message translates to:
  /// **'Hacer admin'**
  String get makeAdmin;

  /// No description provided for @makeMember.
  ///
  /// In es, this message translates to:
  /// **'Hacer integrante'**
  String get makeMember;

  /// No description provided for @removeFromHousehold.
  ///
  /// In es, this message translates to:
  /// **'Quitar del hogar'**
  String get removeFromHousehold;

  /// No description provided for @removeMemberConfirmTitle.
  ///
  /// In es, this message translates to:
  /// **'¿Quitar a {name}?'**
  String removeMemberConfirmTitle(String name);

  /// No description provided for @removeMemberConfirmMessage.
  ///
  /// In es, this message translates to:
  /// **'Dejará de ver la información de este hogar.'**
  String get removeMemberConfirmMessage;

  /// No description provided for @remove.
  ///
  /// In es, this message translates to:
  /// **'Quitar'**
  String get remove;

  /// No description provided for @leaveHousehold.
  ///
  /// In es, this message translates to:
  /// **'Salir del hogar'**
  String get leaveHousehold;

  /// No description provided for @leaveHouseholdConfirmTitle.
  ///
  /// In es, this message translates to:
  /// **'¿Salir de este hogar?'**
  String get leaveHouseholdConfirmTitle;

  /// No description provided for @leaveHouseholdConfirmMessage.
  ///
  /// In es, this message translates to:
  /// **'Dejarás de ver su información. Podrás volver con una nueva invitación.'**
  String get leaveHouseholdConfirmMessage;

  /// No description provided for @leave.
  ///
  /// In es, this message translates to:
  /// **'Salir'**
  String get leave;

  /// No description provided for @deleteHousehold.
  ///
  /// In es, this message translates to:
  /// **'Eliminar hogar'**
  String get deleteHousehold;

  /// No description provided for @deleteHouseholdConfirmTitle.
  ///
  /// In es, this message translates to:
  /// **'¿Eliminar este hogar?'**
  String get deleteHouseholdConfirmTitle;

  /// No description provided for @deleteHouseholdConfirmMessage.
  ///
  /// In es, this message translates to:
  /// **'Se borrará para todas las personas que lo comparten. Esta acción no se puede deshacer.'**
  String get deleteHouseholdConfirmMessage;

  /// No description provided for @dangerZone.
  ///
  /// In es, this message translates to:
  /// **'Zona sensible'**
  String get dangerZone;

  /// No description provided for @switchHousehold.
  ///
  /// In es, this message translates to:
  /// **'Tus hogares'**
  String get switchHousehold;

  /// No description provided for @manageHousehold.
  ///
  /// In es, this message translates to:
  /// **'Gestionar hogar'**
  String get manageHousehold;

  /// No description provided for @householdSaved.
  ///
  /// In es, this message translates to:
  /// **'Hogar actualizado.'**
  String get householdSaved;

  /// No description provided for @memberYou.
  ///
  /// In es, this message translates to:
  /// **'Tú'**
  String get memberYou;

  /// No description provided for @cleaningTitle.
  ///
  /// In es, this message translates to:
  /// **'Tareas'**
  String get cleaningTitle;

  /// No description provided for @cleaningSummaryTitle.
  ///
  /// In es, this message translates to:
  /// **'Limpieza del hogar'**
  String get cleaningSummaryTitle;

  /// No description provided for @cleaningPercent.
  ///
  /// In es, this message translates to:
  /// **'{percent} % en orden'**
  String cleaningPercent(int percent);

  /// No description provided for @cleaningDueToday.
  ///
  /// In es, this message translates to:
  /// **'Para hoy'**
  String get cleaningDueToday;

  /// No description provided for @cleaningUpcoming.
  ///
  /// In es, this message translates to:
  /// **'Próximas'**
  String get cleaningUpcoming;

  /// No description provided for @cleaningRooms.
  ///
  /// In es, this message translates to:
  /// **'Habitaciones'**
  String get cleaningRooms;

  /// No description provided for @cleaningAllDone.
  ///
  /// In es, this message translates to:
  /// **'Todo al día. ¡Buen trabajo!'**
  String get cleaningAllDone;

  /// No description provided for @cleaningEmptyTitle.
  ///
  /// In es, this message translates to:
  /// **'Empieza por una habitación'**
  String get cleaningEmptyTitle;

  /// No description provided for @cleaningEmptyMessage.
  ///
  /// In es, this message translates to:
  /// **'Crea las habitaciones de tu hogar y añade tareas con la frecuencia que necesiten.'**
  String get cleaningEmptyMessage;

  /// No description provided for @addRoom.
  ///
  /// In es, this message translates to:
  /// **'Nueva habitación'**
  String get addRoom;

  /// No description provided for @addTask.
  ///
  /// In es, this message translates to:
  /// **'Nueva tarea'**
  String get addTask;

  /// No description provided for @add.
  ///
  /// In es, this message translates to:
  /// **'Añadir'**
  String get add;

  /// No description provided for @editRoom.
  ///
  /// In es, this message translates to:
  /// **'Editar habitación'**
  String get editRoom;

  /// No description provided for @deleteRoom.
  ///
  /// In es, this message translates to:
  /// **'Eliminar habitación'**
  String get deleteRoom;

  /// No description provided for @deleteRoomConfirmTitle.
  ///
  /// In es, this message translates to:
  /// **'¿Eliminar {name}?'**
  String deleteRoomConfirmTitle(String name);

  /// No description provided for @deleteRoomConfirmMessage.
  ///
  /// In es, this message translates to:
  /// **'Se borrarán también sus tareas y su historial.'**
  String get deleteRoomConfirmMessage;

  /// No description provided for @roomNameLabel.
  ///
  /// In es, this message translates to:
  /// **'Nombre de la habitación'**
  String get roomNameLabel;

  /// No description provided for @roomIconLabel.
  ///
  /// In es, this message translates to:
  /// **'Tipo'**
  String get roomIconLabel;

  /// No description provided for @editTask.
  ///
  /// In es, this message translates to:
  /// **'Editar tarea'**
  String get editTask;

  /// No description provided for @deleteTask.
  ///
  /// In es, this message translates to:
  /// **'Eliminar tarea'**
  String get deleteTask;

  /// No description provided for @taskNameLabel.
  ///
  /// In es, this message translates to:
  /// **'Tarea'**
  String get taskNameLabel;

  /// No description provided for @taskNameHint.
  ///
  /// In es, this message translates to:
  /// **'Aspirar la alfombra'**
  String get taskNameHint;

  /// No description provided for @taskRoomLabel.
  ///
  /// In es, this message translates to:
  /// **'Habitación'**
  String get taskRoomLabel;

  /// No description provided for @taskFrequencyLabel.
  ///
  /// In es, this message translates to:
  /// **'Frecuencia'**
  String get taskFrequencyLabel;

  /// No description provided for @taskEffortLabel.
  ///
  /// In es, this message translates to:
  /// **'Esfuerzo'**
  String get taskEffortLabel;

  /// No description provided for @effortLight.
  ///
  /// In es, this message translates to:
  /// **'Ligero'**
  String get effortLight;

  /// No description provided for @effortMedium.
  ///
  /// In es, this message translates to:
  /// **'Medio'**
  String get effortMedium;

  /// No description provided for @effortHeavy.
  ///
  /// In es, this message translates to:
  /// **'Pesado'**
  String get effortHeavy;

  /// No description provided for @taskAssigneeLabel.
  ///
  /// In es, this message translates to:
  /// **'Responsable'**
  String get taskAssigneeLabel;

  /// No description provided for @assigneeNobody.
  ///
  /// In es, this message translates to:
  /// **'Cualquiera'**
  String get assigneeNobody;

  /// No description provided for @taskRotateLabel.
  ///
  /// In es, this message translates to:
  /// **'Rotar entre integrantes'**
  String get taskRotateLabel;

  /// No description provided for @taskRotateHint.
  ///
  /// In es, this message translates to:
  /// **'Al completarla pasa a la siguiente persona.'**
  String get taskRotateHint;

  /// No description provided for @errorNameRequired2.
  ///
  /// In es, this message translates to:
  /// **'Escribe un nombre'**
  String get errorNameRequired2;

  /// No description provided for @frequencyDaily.
  ///
  /// In es, this message translates to:
  /// **'Cada día'**
  String get frequencyDaily;

  /// No description provided for @frequencyWeekly.
  ///
  /// In es, this message translates to:
  /// **'Cada semana'**
  String get frequencyWeekly;

  /// No description provided for @frequencyBiweekly.
  ///
  /// In es, this message translates to:
  /// **'Cada 2 semanas'**
  String get frequencyBiweekly;

  /// No description provided for @frequencyMonthly.
  ///
  /// In es, this message translates to:
  /// **'Cada mes'**
  String get frequencyMonthly;

  /// No description provided for @frequencyQuarterly.
  ///
  /// In es, this message translates to:
  /// **'Cada 3 meses'**
  String get frequencyQuarterly;

  /// No description provided for @frequencyEveryDays.
  ///
  /// In es, this message translates to:
  /// **'{days, plural, =1{Cada día} other{Cada {days} días}}'**
  String frequencyEveryDays(int days);

  /// No description provided for @levelFresh.
  ///
  /// In es, this message translates to:
  /// **'Al día'**
  String get levelFresh;

  /// No description provided for @levelSoon.
  ///
  /// In es, this message translates to:
  /// **'Pronto'**
  String get levelSoon;

  /// No description provided for @levelDue.
  ///
  /// In es, this message translates to:
  /// **'Toca hoy'**
  String get levelDue;

  /// No description provided for @levelOverdue.
  ///
  /// In es, this message translates to:
  /// **'Atrasada'**
  String get levelOverdue;

  /// No description provided for @completeTask.
  ///
  /// In es, this message translates to:
  /// **'Marcar como hecha'**
  String get completeTask;

  /// No description provided for @taskCompleted.
  ///
  /// In es, this message translates to:
  /// **'«{name}» hecha'**
  String taskCompleted(String name);

  /// No description provided for @undo.
  ///
  /// In es, this message translates to:
  /// **'Deshacer'**
  String get undo;

  /// No description provided for @cleaningHistory.
  ///
  /// In es, this message translates to:
  /// **'Historial'**
  String get cleaningHistory;

  /// No description provided for @historyEmpty.
  ///
  /// In es, this message translates to:
  /// **'Aún no hay tareas completadas.'**
  String get historyEmpty;

  /// No description provided for @completedBy.
  ///
  /// In es, this message translates to:
  /// **'{name} · {date}'**
  String completedBy(String name, String date);

  /// No description provided for @cleaningError.
  ///
  /// In es, this message translates to:
  /// **'No pudimos guardar el cambio. Inténtalo de nuevo.'**
  String get cleaningError;

  /// No description provided for @roomKitchenType.
  ///
  /// In es, this message translates to:
  /// **'Cocina'**
  String get roomKitchenType;

  /// No description provided for @roomBathroomType.
  ///
  /// In es, this message translates to:
  /// **'Baño'**
  String get roomBathroomType;

  /// No description provided for @roomLivingType.
  ///
  /// In es, this message translates to:
  /// **'Sala'**
  String get roomLivingType;

  /// No description provided for @roomBedroomType.
  ///
  /// In es, this message translates to:
  /// **'Dormitorio'**
  String get roomBedroomType;

  /// No description provided for @roomLaundryType.
  ///
  /// In es, this message translates to:
  /// **'Lavandería'**
  String get roomLaundryType;

  /// No description provided for @roomGardenType.
  ///
  /// In es, this message translates to:
  /// **'Jardín'**
  String get roomGardenType;

  /// No description provided for @roomOfficeType.
  ///
  /// In es, this message translates to:
  /// **'Oficina'**
  String get roomOfficeType;

  /// No description provided for @roomGarageType.
  ///
  /// In es, this message translates to:
  /// **'Garaje'**
  String get roomGarageType;

  /// No description provided for @roomKidsType.
  ///
  /// In es, this message translates to:
  /// **'Infantil'**
  String get roomKidsType;

  /// No description provided for @roomPetsType.
  ///
  /// In es, this message translates to:
  /// **'Mascotas'**
  String get roomPetsType;

  /// No description provided for @roomOtherType.
  ///
  /// In es, this message translates to:
  /// **'Otra'**
  String get roomOtherType;

  /// No description provided for @roomTaskCount.
  ///
  /// In es, this message translates to:
  /// **'{count, plural, =0{Sin tareas} =1{1 tarea} other{{count} tareas}}'**
  String roomTaskCount(int count);

  /// No description provided for @shoppingTitle.
  ///
  /// In es, this message translates to:
  /// **'Compras'**
  String get shoppingTitle;

  /// No description provided for @shoppingPending.
  ///
  /// In es, this message translates to:
  /// **'{count, plural, =0{Nada pendiente} =1{1 producto pendiente} other{{count} productos pendientes}}'**
  String shoppingPending(int count);

  /// No description provided for @shoppingEstimate.
  ///
  /// In es, this message translates to:
  /// **'Estimado: {amount}'**
  String shoppingEstimate(String amount);

  /// No description provided for @shoppingEstimateUnknown.
  ///
  /// In es, this message translates to:
  /// **'Añade precios para estimar el coste'**
  String get shoppingEstimateUnknown;

  /// No description provided for @shoppingAddHint.
  ///
  /// In es, this message translates to:
  /// **'Añadir producto…'**
  String get shoppingAddHint;

  /// No description provided for @shoppingAddAction.
  ///
  /// In es, this message translates to:
  /// **'Añadir producto'**
  String get shoppingAddAction;

  /// No description provided for @shoppingFrequent.
  ///
  /// In es, this message translates to:
  /// **'Frecuentes'**
  String get shoppingFrequent;

  /// No description provided for @shoppingInCart.
  ///
  /// In es, this message translates to:
  /// **'En el carrito ({count})'**
  String shoppingInCart(int count);

  /// No description provided for @shoppingClearChecked.
  ///
  /// In es, this message translates to:
  /// **'Quitar comprados'**
  String get shoppingClearChecked;

  /// No description provided for @shoppingEmptyTitle.
  ///
  /// In es, this message translates to:
  /// **'Tu lista está vacía'**
  String get shoppingEmptyTitle;

  /// No description provided for @shoppingEmptyMessage.
  ///
  /// In es, this message translates to:
  /// **'Añade lo que necesitas. Todo el hogar verá los cambios al instante.'**
  String get shoppingEmptyMessage;

  /// No description provided for @shoppingNoListTitle.
  ///
  /// In es, this message translates to:
  /// **'Crea tu primera lista'**
  String get shoppingNoListTitle;

  /// No description provided for @shoppingNoListMessage.
  ///
  /// In es, this message translates to:
  /// **'Por ejemplo, Supermercado o Farmacia.'**
  String get shoppingNoListMessage;

  /// No description provided for @newList.
  ///
  /// In es, this message translates to:
  /// **'Nueva lista'**
  String get newList;

  /// No description provided for @renameList.
  ///
  /// In es, this message translates to:
  /// **'Renombrar lista'**
  String get renameList;

  /// No description provided for @deleteList.
  ///
  /// In es, this message translates to:
  /// **'Eliminar lista'**
  String get deleteList;

  /// No description provided for @deleteListConfirmTitle.
  ///
  /// In es, this message translates to:
  /// **'¿Eliminar «{name}»?'**
  String deleteListConfirmTitle(String name);

  /// No description provided for @deleteListConfirmMessage.
  ///
  /// In es, this message translates to:
  /// **'Se borrarán todos sus productos.'**
  String get deleteListConfirmMessage;

  /// No description provided for @listNameLabel.
  ///
  /// In es, this message translates to:
  /// **'Nombre de la lista'**
  String get listNameLabel;

  /// No description provided for @listNameDefault.
  ///
  /// In es, this message translates to:
  /// **'Supermercado'**
  String get listNameDefault;

  /// No description provided for @listOptions.
  ///
  /// In es, this message translates to:
  /// **'Opciones de la lista'**
  String get listOptions;

  /// No description provided for @editItem.
  ///
  /// In es, this message translates to:
  /// **'Editar producto'**
  String get editItem;

  /// No description provided for @deleteItem.
  ///
  /// In es, this message translates to:
  /// **'Eliminar producto'**
  String get deleteItem;

  /// No description provided for @itemNameLabel.
  ///
  /// In es, this message translates to:
  /// **'Producto'**
  String get itemNameLabel;

  /// No description provided for @itemQuantityLabel.
  ///
  /// In es, this message translates to:
  /// **'Cantidad'**
  String get itemQuantityLabel;

  /// No description provided for @itemUnitLabel.
  ///
  /// In es, this message translates to:
  /// **'Unidad'**
  String get itemUnitLabel;

  /// No description provided for @itemPriceLabel.
  ///
  /// In es, this message translates to:
  /// **'Precio estimado ({currency})'**
  String itemPriceLabel(String currency);

  /// No description provided for @itemNoteLabel.
  ///
  /// In es, this message translates to:
  /// **'Nota'**
  String get itemNoteLabel;

  /// No description provided for @itemAisleLabel.
  ///
  /// In es, this message translates to:
  /// **'Pasillo'**
  String get itemAisleLabel;

  /// No description provided for @errorPriceInvalid.
  ///
  /// In es, this message translates to:
  /// **'Escribe un importe válido'**
  String get errorPriceInvalid;

  /// No description provided for @errorQuantityInvalid.
  ///
  /// In es, this message translates to:
  /// **'Escribe una cantidad mayor que 0'**
  String get errorQuantityInvalid;

  /// No description provided for @checkItem.
  ///
  /// In es, this message translates to:
  /// **'Marcar como comprado'**
  String get checkItem;

  /// No description provided for @uncheckItem.
  ///
  /// In es, this message translates to:
  /// **'Devolver a la lista'**
  String get uncheckItem;

  /// No description provided for @shoppingError.
  ///
  /// In es, this message translates to:
  /// **'No pudimos guardar el cambio. Inténtalo de nuevo.'**
  String get shoppingError;

  /// No description provided for @loyaltyCards.
  ///
  /// In es, this message translates to:
  /// **'Tarjetas de fidelidad'**
  String get loyaltyCards;

  /// No description provided for @loyaltyEmpty.
  ///
  /// In es, this message translates to:
  /// **'Guarda aquí las tarjetas de tus tiendas para tenerlas a mano.'**
  String get loyaltyEmpty;

  /// No description provided for @addLoyaltyCard.
  ///
  /// In es, this message translates to:
  /// **'Añadir tarjeta'**
  String get addLoyaltyCard;

  /// No description provided for @storeLabel.
  ///
  /// In es, this message translates to:
  /// **'Tienda'**
  String get storeLabel;

  /// No description provided for @cardNumberLabel.
  ///
  /// In es, this message translates to:
  /// **'Número de tarjeta'**
  String get cardNumberLabel;

  /// No description provided for @holderLabel.
  ///
  /// In es, this message translates to:
  /// **'Titular (opcional)'**
  String get holderLabel;

  /// No description provided for @cardCopied.
  ///
  /// In es, this message translates to:
  /// **'Número copiado'**
  String get cardCopied;

  /// No description provided for @deleteCard.
  ///
  /// In es, this message translates to:
  /// **'Eliminar tarjeta'**
  String get deleteCard;

  /// No description provided for @aisleProduce.
  ///
  /// In es, this message translates to:
  /// **'Frutas y verduras'**
  String get aisleProduce;

  /// No description provided for @aisleBakery.
  ///
  /// In es, this message translates to:
  /// **'Panadería'**
  String get aisleBakery;

  /// No description provided for @aisleDairy.
  ///
  /// In es, this message translates to:
  /// **'Lácteos y huevos'**
  String get aisleDairy;

  /// No description provided for @aisleMeat.
  ///
  /// In es, this message translates to:
  /// **'Carnes y pescados'**
  String get aisleMeat;

  /// No description provided for @aislePantry.
  ///
  /// In es, this message translates to:
  /// **'Despensa'**
  String get aislePantry;

  /// No description provided for @aisleFrozen.
  ///
  /// In es, this message translates to:
  /// **'Congelados'**
  String get aisleFrozen;

  /// No description provided for @aisleDrinks.
  ///
  /// In es, this message translates to:
  /// **'Bebidas'**
  String get aisleDrinks;

  /// No description provided for @aisleCleaning.
  ///
  /// In es, this message translates to:
  /// **'Limpieza'**
  String get aisleCleaning;

  /// No description provided for @aislePersonal.
  ///
  /// In es, this message translates to:
  /// **'Cuidado personal'**
  String get aislePersonal;

  /// No description provided for @aisleBaby.
  ///
  /// In es, this message translates to:
  /// **'Bebé'**
  String get aisleBaby;

  /// No description provided for @aislePets.
  ///
  /// In es, this message translates to:
  /// **'Mascotas'**
  String get aislePets;

  /// No description provided for @aisleOther.
  ///
  /// In es, this message translates to:
  /// **'Otros'**
  String get aisleOther;

  /// No description provided for @financesTitle.
  ///
  /// In es, this message translates to:
  /// **'Finanzas'**
  String get financesTitle;

  /// No description provided for @previousMonth.
  ///
  /// In es, this message translates to:
  /// **'Mes anterior'**
  String get previousMonth;

  /// No description provided for @nextMonth.
  ///
  /// In es, this message translates to:
  /// **'Mes siguiente'**
  String get nextMonth;

  /// No description provided for @income.
  ///
  /// In es, this message translates to:
  /// **'Ingresos'**
  String get income;

  /// No description provided for @expenses.
  ///
  /// In es, this message translates to:
  /// **'Gastos'**
  String get expenses;

  /// No description provided for @balance.
  ///
  /// In es, this message translates to:
  /// **'Balance'**
  String get balance;

  /// No description provided for @financesScopeNote.
  ///
  /// In es, this message translates to:
  /// **'Incluye las cuentas compartidas del hogar y tus cuentas personales.'**
  String get financesScopeNote;

  /// No description provided for @budgetsTitle.
  ///
  /// In es, this message translates to:
  /// **'Presupuestos'**
  String get budgetsTitle;

  /// No description provided for @budgetsEmpty.
  ///
  /// In es, this message translates to:
  /// **'Define cuánto quieres gastar por categoría este mes.'**
  String get budgetsEmpty;

  /// No description provided for @budgetUsage.
  ///
  /// In es, this message translates to:
  /// **'{spent} de {budget}'**
  String budgetUsage(String spent, String budget);

  /// No description provided for @budgetExceeded.
  ///
  /// In es, this message translates to:
  /// **'Te pasaste {amount} en {category}.'**
  String budgetExceeded(String amount, String category);

  /// No description provided for @spendingByCategory.
  ///
  /// In es, this message translates to:
  /// **'Gasto por categoría'**
  String get spendingByCategory;

  /// No description provided for @noExpensesThisMonth.
  ///
  /// In es, this message translates to:
  /// **'Aún no hay gastos este mes.'**
  String get noExpensesThisMonth;

  /// No description provided for @recentTransactions.
  ///
  /// In es, this message translates to:
  /// **'Movimientos recientes'**
  String get recentTransactions;

  /// No description provided for @seeAll.
  ///
  /// In es, this message translates to:
  /// **'Ver todo'**
  String get seeAll;

  /// No description provided for @transactionsTitle.
  ///
  /// In es, this message translates to:
  /// **'Movimientos'**
  String get transactionsTitle;

  /// No description provided for @noTransactions.
  ///
  /// In es, this message translates to:
  /// **'Todavía no hay movimientos.'**
  String get noTransactions;

  /// No description provided for @accountsTitle.
  ///
  /// In es, this message translates to:
  /// **'Cuentas'**
  String get accountsTitle;

  /// No description provided for @recurringTitle.
  ///
  /// In es, this message translates to:
  /// **'Gastos recurrentes'**
  String get recurringTitle;

  /// No description provided for @balancesTitle.
  ///
  /// In es, this message translates to:
  /// **'Saldos entre integrantes'**
  String get balancesTitle;

  /// No description provided for @addTransaction.
  ///
  /// In es, this message translates to:
  /// **'Nuevo movimiento'**
  String get addTransaction;

  /// No description provided for @transactionKindExpense.
  ///
  /// In es, this message translates to:
  /// **'Gasto'**
  String get transactionKindExpense;

  /// No description provided for @transactionKindIncome.
  ///
  /// In es, this message translates to:
  /// **'Ingreso'**
  String get transactionKindIncome;

  /// No description provided for @transactionKindSettlement.
  ///
  /// In es, this message translates to:
  /// **'Pago entre integrantes'**
  String get transactionKindSettlement;

  /// No description provided for @amountLabel.
  ///
  /// In es, this message translates to:
  /// **'Importe ({currency})'**
  String amountLabel(String currency);

  /// No description provided for @accountLabel.
  ///
  /// In es, this message translates to:
  /// **'Cuenta'**
  String get accountLabel;

  /// No description provided for @categoryLabel.
  ///
  /// In es, this message translates to:
  /// **'Categoría'**
  String get categoryLabel;

  /// No description provided for @dateLabel.
  ///
  /// In es, this message translates to:
  /// **'Fecha'**
  String get dateLabel;

  /// No description provided for @noteLabel.
  ///
  /// In es, this message translates to:
  /// **'Nota (opcional)'**
  String get noteLabel;

  /// No description provided for @splitEqually.
  ///
  /// In es, this message translates to:
  /// **'Dividir a partes iguales'**
  String get splitEqually;

  /// No description provided for @splitEquallyHint.
  ///
  /// In es, this message translates to:
  /// **'Entre todos los integrantes del hogar.'**
  String get splitEquallyHint;

  /// No description provided for @errorAmountInvalid.
  ///
  /// In es, this message translates to:
  /// **'Escribe un importe mayor que 0'**
  String get errorAmountInvalid;

  /// No description provided for @deleteTransaction.
  ///
  /// In es, this message translates to:
  /// **'Eliminar movimiento'**
  String get deleteTransaction;

  /// No description provided for @financeError.
  ///
  /// In es, this message translates to:
  /// **'No pudimos guardar el cambio. Inténtalo de nuevo.'**
  String get financeError;

  /// No description provided for @financeNoAccountTitle.
  ///
  /// In es, this message translates to:
  /// **'Crea tu primera cuenta'**
  String get financeNoAccountTitle;

  /// No description provided for @financeNoAccountMessage.
  ///
  /// In es, this message translates to:
  /// **'Por ejemplo, la cuenta común de la casa o tu tarjeta personal.'**
  String get financeNoAccountMessage;

  /// No description provided for @addAccount.
  ///
  /// In es, this message translates to:
  /// **'Nueva cuenta'**
  String get addAccount;

  /// No description provided for @accountNameLabel.
  ///
  /// In es, this message translates to:
  /// **'Nombre de la cuenta'**
  String get accountNameLabel;

  /// No description provided for @accountKindLabel.
  ///
  /// In es, this message translates to:
  /// **'Tipo'**
  String get accountKindLabel;

  /// No description provided for @accountVisibilityLabel.
  ///
  /// In es, this message translates to:
  /// **'Visibilidad'**
  String get accountVisibilityLabel;

  /// No description provided for @accountShared.
  ///
  /// In es, this message translates to:
  /// **'Compartida'**
  String get accountShared;

  /// No description provided for @accountPersonal.
  ///
  /// In es, this message translates to:
  /// **'Personal'**
  String get accountPersonal;

  /// No description provided for @accountPersonalHint.
  ///
  /// In es, this message translates to:
  /// **'Solo tú verás esta cuenta y sus movimientos.'**
  String get accountPersonalHint;

  /// No description provided for @accountSharedHint.
  ///
  /// In es, this message translates to:
  /// **'Todo el hogar verá esta cuenta y sus movimientos.'**
  String get accountSharedHint;

  /// No description provided for @openingBalanceLabel.
  ///
  /// In es, this message translates to:
  /// **'Saldo inicial ({currency})'**
  String openingBalanceLabel(String currency);

  /// No description provided for @deleteAccount.
  ///
  /// In es, this message translates to:
  /// **'Eliminar cuenta'**
  String get deleteAccount;

  /// No description provided for @deleteAccountConfirmTitle.
  ///
  /// In es, this message translates to:
  /// **'¿Eliminar «{name}»?'**
  String deleteAccountConfirmTitle(String name);

  /// No description provided for @deleteAccountConfirmMessage.
  ///
  /// In es, this message translates to:
  /// **'Se borrarán también sus movimientos.'**
  String get deleteAccountConfirmMessage;

  /// No description provided for @accountKindCash.
  ///
  /// In es, this message translates to:
  /// **'Efectivo'**
  String get accountKindCash;

  /// No description provided for @accountKindBank.
  ///
  /// In es, this message translates to:
  /// **'Banco'**
  String get accountKindBank;

  /// No description provided for @accountKindCard.
  ///
  /// In es, this message translates to:
  /// **'Tarjeta'**
  String get accountKindCard;

  /// No description provided for @accountKindSavings.
  ///
  /// In es, this message translates to:
  /// **'Ahorros'**
  String get accountKindSavings;

  /// No description provided for @accountKindOther.
  ///
  /// In es, this message translates to:
  /// **'Otra'**
  String get accountKindOther;

  /// No description provided for @setBudget.
  ///
  /// In es, this message translates to:
  /// **'Presupuesto de {category}'**
  String setBudget(String category);

  /// No description provided for @budgetAmountLabel.
  ///
  /// In es, this message translates to:
  /// **'Límite mensual ({currency})'**
  String budgetAmountLabel(String currency);

  /// No description provided for @removeBudget.
  ///
  /// In es, this message translates to:
  /// **'Quitar presupuesto'**
  String get removeBudget;

  /// No description provided for @noBudget.
  ///
  /// In es, this message translates to:
  /// **'Sin presupuesto'**
  String get noBudget;

  /// No description provided for @recurringMonthly.
  ///
  /// In es, this message translates to:
  /// **'Total mensual: {amount}'**
  String recurringMonthly(String amount);

  /// No description provided for @recurringEmpty.
  ///
  /// In es, this message translates to:
  /// **'Registra facturas y suscripciones para no olvidarlas.'**
  String get recurringEmpty;

  /// No description provided for @addRecurring.
  ///
  /// In es, this message translates to:
  /// **'Nuevo gasto recurrente'**
  String get addRecurring;

  /// No description provided for @recurringNameLabel.
  ///
  /// In es, this message translates to:
  /// **'Concepto'**
  String get recurringNameLabel;

  /// No description provided for @frequencyLabel.
  ///
  /// In es, this message translates to:
  /// **'Frecuencia'**
  String get frequencyLabel;

  /// No description provided for @freqWeekly.
  ///
  /// In es, this message translates to:
  /// **'Semanal'**
  String get freqWeekly;

  /// No description provided for @freqMonthly.
  ///
  /// In es, this message translates to:
  /// **'Mensual'**
  String get freqMonthly;

  /// No description provided for @freqYearly.
  ///
  /// In es, this message translates to:
  /// **'Anual'**
  String get freqYearly;

  /// No description provided for @subscriptionLabel.
  ///
  /// In es, this message translates to:
  /// **'Es una suscripción'**
  String get subscriptionLabel;

  /// No description provided for @nextDueLabel.
  ///
  /// In es, this message translates to:
  /// **'Próximo pago'**
  String get nextDueLabel;

  /// No description provided for @nextDue.
  ///
  /// In es, this message translates to:
  /// **'Próximo pago: {date}'**
  String nextDue(String date);

  /// No description provided for @payNow.
  ///
  /// In es, this message translates to:
  /// **'Registrar pago'**
  String get payNow;

  /// No description provided for @paymentRecorded.
  ///
  /// In es, this message translates to:
  /// **'Pago registrado'**
  String get paymentRecorded;

  /// No description provided for @subscriptionBadge.
  ///
  /// In es, this message translates to:
  /// **'Suscripción'**
  String get subscriptionBadge;

  /// No description provided for @balancesEmpty.
  ///
  /// In es, this message translates to:
  /// **'Están a mano: nadie le debe nada a nadie.'**
  String get balancesEmpty;

  /// No description provided for @owesYou.
  ///
  /// In es, this message translates to:
  /// **'Te debe {amount}'**
  String owesYou(String amount);

  /// No description provided for @youOwe.
  ///
  /// In es, this message translates to:
  /// **'Le debes {amount}'**
  String youOwe(String amount);

  /// No description provided for @isOwed.
  ///
  /// In es, this message translates to:
  /// **'Le deben {amount}'**
  String isOwed(String amount);

  /// No description provided for @owes.
  ///
  /// In es, this message translates to:
  /// **'Debe {amount}'**
  String owes(String amount);

  /// No description provided for @youAreOwed.
  ///
  /// In es, this message translates to:
  /// **'Te deben {amount}'**
  String youAreOwed(String amount);

  /// No description provided for @youOweTotal.
  ///
  /// In es, this message translates to:
  /// **'Debes {amount}'**
  String youOweTotal(String amount);

  /// No description provided for @settleSuggestion.
  ///
  /// In es, this message translates to:
  /// **'{from} → {to}: {amount}'**
  String settleSuggestion(String from, String to, String amount);

  /// No description provided for @suggestedPayments.
  ///
  /// In es, this message translates to:
  /// **'Pagos sugeridos'**
  String get suggestedPayments;

  /// No description provided for @settleUp.
  ///
  /// In es, this message translates to:
  /// **'Registrar pago'**
  String get settleUp;

  /// No description provided for @catGroceries.
  ///
  /// In es, this message translates to:
  /// **'Supermercado'**
  String get catGroceries;

  /// No description provided for @catHome.
  ///
  /// In es, this message translates to:
  /// **'Hogar'**
  String get catHome;

  /// No description provided for @catUtilities.
  ///
  /// In es, this message translates to:
  /// **'Servicios'**
  String get catUtilities;

  /// No description provided for @catTransport.
  ///
  /// In es, this message translates to:
  /// **'Transporte'**
  String get catTransport;

  /// No description provided for @catHealth.
  ///
  /// In es, this message translates to:
  /// **'Salud'**
  String get catHealth;

  /// No description provided for @catEducation.
  ///
  /// In es, this message translates to:
  /// **'Educación'**
  String get catEducation;

  /// No description provided for @catRestaurants.
  ///
  /// In es, this message translates to:
  /// **'Restaurantes'**
  String get catRestaurants;

  /// No description provided for @catLeisure.
  ///
  /// In es, this message translates to:
  /// **'Ocio'**
  String get catLeisure;

  /// No description provided for @catShopping.
  ///
  /// In es, this message translates to:
  /// **'Compras'**
  String get catShopping;

  /// No description provided for @catSubscriptions.
  ///
  /// In es, this message translates to:
  /// **'Suscripciones'**
  String get catSubscriptions;

  /// No description provided for @catOtherExpense.
  ///
  /// In es, this message translates to:
  /// **'Otros gastos'**
  String get catOtherExpense;

  /// No description provided for @catSalary.
  ///
  /// In es, this message translates to:
  /// **'Salario'**
  String get catSalary;

  /// No description provided for @catOtherIncome.
  ///
  /// In es, this message translates to:
  /// **'Otros ingresos'**
  String get catOtherIncome;

  /// No description provided for @noCategory.
  ///
  /// In es, this message translates to:
  /// **'Sin categoría'**
  String get noCategory;

  /// No description provided for @calendarTitle.
  ///
  /// In es, this message translates to:
  /// **'Agenda'**
  String get calendarTitle;

  /// No description provided for @calendarToday.
  ///
  /// In es, this message translates to:
  /// **'Hoy'**
  String get calendarToday;

  /// No description provided for @calendarMonthView.
  ///
  /// In es, this message translates to:
  /// **'Mes'**
  String get calendarMonthView;

  /// No description provided for @calendarWeekView.
  ///
  /// In es, this message translates to:
  /// **'Semana'**
  String get calendarWeekView;

  /// No description provided for @previousWeek.
  ///
  /// In es, this message translates to:
  /// **'Semana anterior'**
  String get previousWeek;

  /// No description provided for @nextWeek.
  ///
  /// In es, this message translates to:
  /// **'Semana siguiente'**
  String get nextWeek;

  /// No description provided for @noEventsDay.
  ///
  /// In es, this message translates to:
  /// **'No hay eventos este día.'**
  String get noEventsDay;

  /// No description provided for @addEvent.
  ///
  /// In es, this message translates to:
  /// **'Nuevo evento'**
  String get addEvent;

  /// No description provided for @editEvent.
  ///
  /// In es, this message translates to:
  /// **'Editar evento'**
  String get editEvent;

  /// No description provided for @eventTitleLabel.
  ///
  /// In es, this message translates to:
  /// **'Título'**
  String get eventTitleLabel;

  /// No description provided for @allDay.
  ///
  /// In es, this message translates to:
  /// **'Todo el día'**
  String get allDay;

  /// No description provided for @startLabel.
  ///
  /// In es, this message translates to:
  /// **'Empieza'**
  String get startLabel;

  /// No description provided for @endLabel.
  ///
  /// In es, this message translates to:
  /// **'Termina'**
  String get endLabel;

  /// No description provided for @locationLabel.
  ///
  /// In es, this message translates to:
  /// **'Lugar (opcional)'**
  String get locationLabel;

  /// No description provided for @recurrenceLabel.
  ///
  /// In es, this message translates to:
  /// **'Se repite'**
  String get recurrenceLabel;

  /// No description provided for @recurNone.
  ///
  /// In es, this message translates to:
  /// **'No se repite'**
  String get recurNone;

  /// No description provided for @recurDaily.
  ///
  /// In es, this message translates to:
  /// **'Cada día'**
  String get recurDaily;

  /// No description provided for @recurWeekly.
  ///
  /// In es, this message translates to:
  /// **'Cada semana'**
  String get recurWeekly;

  /// No description provided for @recurMonthly.
  ///
  /// In es, this message translates to:
  /// **'Cada mes'**
  String get recurMonthly;

  /// No description provided for @recurYearly.
  ///
  /// In es, this message translates to:
  /// **'Cada año'**
  String get recurYearly;

  /// No description provided for @reminderLabel.
  ///
  /// In es, this message translates to:
  /// **'Recordatorio'**
  String get reminderLabel;

  /// No description provided for @reminderNone.
  ///
  /// In es, this message translates to:
  /// **'Sin recordatorio'**
  String get reminderNone;

  /// No description provided for @reminderAtTime.
  ///
  /// In es, this message translates to:
  /// **'A la hora'**
  String get reminderAtTime;

  /// No description provided for @reminder15m.
  ///
  /// In es, this message translates to:
  /// **'15 min antes'**
  String get reminder15m;

  /// No description provided for @reminder1h.
  ///
  /// In es, this message translates to:
  /// **'1 hora antes'**
  String get reminder1h;

  /// No description provided for @reminder1d.
  ///
  /// In es, this message translates to:
  /// **'1 día antes'**
  String get reminder1d;

  /// No description provided for @reminderPreparedHint.
  ///
  /// In es, this message translates to:
  /// **'Los avisos llegarán cuando se activen las notificaciones.'**
  String get reminderPreparedHint;

  /// No description provided for @attendeesLabel.
  ///
  /// In es, this message translates to:
  /// **'Quién va'**
  String get attendeesLabel;

  /// No description provided for @attendeesHint.
  ///
  /// In es, this message translates to:
  /// **'Si no eliges a nadie, es para todo el hogar.'**
  String get attendeesHint;

  /// No description provided for @everyone.
  ///
  /// In es, this message translates to:
  /// **'Todo el hogar'**
  String get everyone;

  /// No description provided for @eventCatFamily.
  ///
  /// In es, this message translates to:
  /// **'Familia'**
  String get eventCatFamily;

  /// No description provided for @eventCatSchool.
  ///
  /// In es, this message translates to:
  /// **'Colegio'**
  String get eventCatSchool;

  /// No description provided for @eventCatHealth.
  ///
  /// In es, this message translates to:
  /// **'Salud'**
  String get eventCatHealth;

  /// No description provided for @eventCatWork.
  ///
  /// In es, this message translates to:
  /// **'Trabajo'**
  String get eventCatWork;

  /// No description provided for @eventCatHome.
  ///
  /// In es, this message translates to:
  /// **'Casa'**
  String get eventCatHome;

  /// No description provided for @eventCatSocial.
  ///
  /// In es, this message translates to:
  /// **'Planes'**
  String get eventCatSocial;

  /// No description provided for @eventCatOther.
  ///
  /// In es, this message translates to:
  /// **'Otro'**
  String get eventCatOther;

  /// No description provided for @errorEventTitle.
  ///
  /// In es, this message translates to:
  /// **'Escribe un título'**
  String get errorEventTitle;

  /// No description provided for @errorEventEnd.
  ///
  /// In es, this message translates to:
  /// **'La hora de fin debe ser posterior al inicio.'**
  String get errorEventEnd;

  /// No description provided for @deleteEvent.
  ///
  /// In es, this message translates to:
  /// **'Eliminar evento'**
  String get deleteEvent;

  /// No description provided for @deleteEventConfirmTitle.
  ///
  /// In es, this message translates to:
  /// **'¿Eliminar «{title}»?'**
  String deleteEventConfirmTitle(String title);

  /// No description provided for @deleteEventMessage.
  ///
  /// In es, this message translates to:
  /// **'Esta acción no se puede deshacer.'**
  String get deleteEventMessage;

  /// No description provided for @deleteEventRecurringMessage.
  ///
  /// In es, this message translates to:
  /// **'Se eliminarán todas sus repeticiones.'**
  String get deleteEventRecurringMessage;

  /// No description provided for @calendarError.
  ///
  /// In es, this message translates to:
  /// **'No pudimos guardar el evento. Inténtalo de nuevo.'**
  String get calendarError;

  /// No description provided for @timeZoneNote.
  ///
  /// In es, this message translates to:
  /// **'Horas en la zona horaria del hogar ({zone}).'**
  String timeZoneNote(String zone);

  /// No description provided for @eventCount.
  ///
  /// In es, this message translates to:
  /// **'{count, plural, =0{Sin eventos} =1{1 evento} other{{count} eventos}}'**
  String eventCount(int count);

  /// No description provided for @daySemantics.
  ///
  /// In es, this message translates to:
  /// **'{day}, {events}'**
  String daySemantics(String day, String events);

  /// No description provided for @timeRange.
  ///
  /// In es, this message translates to:
  /// **'{start} – {end}'**
  String timeRange(String start, String end);

  /// No description provided for @recipesTitle.
  ///
  /// In es, this message translates to:
  /// **'Recetas'**
  String get recipesTitle;

  /// No description provided for @mealPlanTitle.
  ///
  /// In es, this message translates to:
  /// **'Menú semanal'**
  String get mealPlanTitle;

  /// No description provided for @addRecipe.
  ///
  /// In es, this message translates to:
  /// **'Nueva receta'**
  String get addRecipe;

  /// No description provided for @editRecipe.
  ///
  /// In es, this message translates to:
  /// **'Editar receta'**
  String get editRecipe;

  /// No description provided for @recipesEmptyTitle.
  ///
  /// In es, this message translates to:
  /// **'Tu recetario está vacío'**
  String get recipesEmptyTitle;

  /// No description provided for @recipesEmptyMessage.
  ///
  /// In es, this message translates to:
  /// **'Guarda las recetas de la familia para planificar el menú.'**
  String get recipesEmptyMessage;

  /// No description provided for @recipeSearch.
  ///
  /// In es, this message translates to:
  /// **'Buscar receta'**
  String get recipeSearch;

  /// No description provided for @recipeNoResults.
  ///
  /// In es, this message translates to:
  /// **'Ninguna receta coincide.'**
  String get recipeNoResults;

  /// No description provided for @recipeTitleLabel.
  ///
  /// In es, this message translates to:
  /// **'Nombre de la receta'**
  String get recipeTitleLabel;

  /// No description provided for @recipeDescriptionLabel.
  ///
  /// In es, this message translates to:
  /// **'Descripción (opcional)'**
  String get recipeDescriptionLabel;

  /// No description provided for @servingsLabel.
  ///
  /// In es, this message translates to:
  /// **'Raciones'**
  String get servingsLabel;

  /// No description provided for @servingsCount.
  ///
  /// In es, this message translates to:
  /// **'{count, plural, =1{1 ración} other{{count} raciones}}'**
  String servingsCount(int count);

  /// No description provided for @prepMinutesLabel.
  ///
  /// In es, this message translates to:
  /// **'Tiempo en minutos (opcional)'**
  String get prepMinutesLabel;

  /// No description provided for @minutesShort.
  ///
  /// In es, this message translates to:
  /// **'{count} min'**
  String minutesShort(int count);

  /// No description provided for @ingredientsLabel.
  ///
  /// In es, this message translates to:
  /// **'Ingredientes'**
  String get ingredientsLabel;

  /// No description provided for @ingredientsHint.
  ///
  /// In es, this message translates to:
  /// **'Uno por línea: «200 g harina», «2 huevos», «sal».'**
  String get ingredientsHint;

  /// No description provided for @stepsLabel.
  ///
  /// In es, this message translates to:
  /// **'Pasos'**
  String get stepsLabel;

  /// No description provided for @stepsHint.
  ///
  /// In es, this message translates to:
  /// **'Un paso por línea.'**
  String get stepsHint;

  /// No description provided for @missingCount.
  ///
  /// In es, this message translates to:
  /// **'{count, plural, =0{Tienes todo} =1{Falta 1 ingrediente} other{Faltan {count} ingredientes}}'**
  String missingCount(int count);

  /// No description provided for @inPantry.
  ///
  /// In es, this message translates to:
  /// **'En la despensa'**
  String get inPantry;

  /// No description provided for @notInPantry.
  ///
  /// In es, this message translates to:
  /// **'Falta'**
  String get notInPantry;

  /// No description provided for @addMissingToShopping.
  ///
  /// In es, this message translates to:
  /// **'Añadir lo que falta a la compra'**
  String get addMissingToShopping;

  /// No description provided for @addedToShopping.
  ///
  /// In es, this message translates to:
  /// **'Añadido a «{list}»'**
  String addedToShopping(String list);

  /// No description provided for @noShoppingList.
  ///
  /// In es, this message translates to:
  /// **'Crea primero una lista de compras.'**
  String get noShoppingList;

  /// No description provided for @deleteRecipe.
  ///
  /// In es, this message translates to:
  /// **'Eliminar receta'**
  String get deleteRecipe;

  /// No description provided for @deleteRecipeConfirmTitle.
  ///
  /// In es, this message translates to:
  /// **'¿Eliminar «{title}»?'**
  String deleteRecipeConfirmTitle(String title);

  /// No description provided for @deleteRecipeMessage.
  ///
  /// In es, this message translates to:
  /// **'También se quitará del menú.'**
  String get deleteRecipeMessage;

  /// No description provided for @kitchenError.
  ///
  /// In es, this message translates to:
  /// **'No pudimos guardar el cambio. Inténtalo de nuevo.'**
  String get kitchenError;

  /// No description provided for @decreaseServings.
  ///
  /// In es, this message translates to:
  /// **'Menos raciones'**
  String get decreaseServings;

  /// No description provided for @increaseServings.
  ///
  /// In es, this message translates to:
  /// **'Más raciones'**
  String get increaseServings;

  /// No description provided for @mealBreakfast.
  ///
  /// In es, this message translates to:
  /// **'Desayuno'**
  String get mealBreakfast;

  /// No description provided for @mealLunch.
  ///
  /// In es, this message translates to:
  /// **'Almuerzo'**
  String get mealLunch;

  /// No description provided for @mealDinner.
  ///
  /// In es, this message translates to:
  /// **'Cena'**
  String get mealDinner;

  /// No description provided for @planEmptySlot.
  ///
  /// In es, this message translates to:
  /// **'Sin planificar'**
  String get planEmptySlot;

  /// No description provided for @planMealTitle.
  ///
  /// In es, this message translates to:
  /// **'{meal} · {day}'**
  String planMealTitle(String meal, String day);

  /// No description provided for @planFreeTextLabel.
  ///
  /// In es, this message translates to:
  /// **'O escribe un plato'**
  String get planFreeTextLabel;

  /// No description provided for @planClear.
  ///
  /// In es, this message translates to:
  /// **'Quitar del menú'**
  String get planClear;

  /// No description provided for @weekMissingToShopping.
  ///
  /// In es, this message translates to:
  /// **'Añadir lo que falta de la semana'**
  String get weekMissingToShopping;

  /// No description provided for @weekNothingMissing.
  ///
  /// In es, this message translates to:
  /// **'Tienes todo lo del menú de esta semana.'**
  String get weekNothingMissing;

  /// No description provided for @pantryTitle.
  ///
  /// In es, this message translates to:
  /// **'Despensa'**
  String get pantryTitle;

  /// No description provided for @addPantryItem.
  ///
  /// In es, this message translates to:
  /// **'Añadir a la despensa'**
  String get addPantryItem;

  /// No description provided for @editPantryItem.
  ///
  /// In es, this message translates to:
  /// **'Editar producto'**
  String get editPantryItem;

  /// No description provided for @pantryEmptyTitle.
  ///
  /// In es, this message translates to:
  /// **'La despensa está vacía'**
  String get pantryEmptyTitle;

  /// No description provided for @pantryEmptyMessage.
  ///
  /// In es, this message translates to:
  /// **'Registra lo que tienes para saber qué falta y qué caduca.'**
  String get pantryEmptyMessage;

  /// No description provided for @pantryNameLabel.
  ///
  /// In es, this message translates to:
  /// **'Producto'**
  String get pantryNameLabel;

  /// No description provided for @pantryQuantityLabel.
  ///
  /// In es, this message translates to:
  /// **'Cantidad'**
  String get pantryQuantityLabel;

  /// No description provided for @pantryUnitLabel.
  ///
  /// In es, this message translates to:
  /// **'Unidad (opcional)'**
  String get pantryUnitLabel;

  /// No description provided for @pantryLocationLabel.
  ///
  /// In es, this message translates to:
  /// **'Dónde está'**
  String get pantryLocationLabel;

  /// No description provided for @expiresOnLabel.
  ///
  /// In es, this message translates to:
  /// **'Caduca'**
  String get expiresOnLabel;

  /// No description provided for @noExpiry.
  ///
  /// In es, this message translates to:
  /// **'Sin fecha'**
  String get noExpiry;

  /// No description provided for @clearDate.
  ///
  /// In es, this message translates to:
  /// **'Quitar fecha'**
  String get clearDate;

  /// No description provided for @lowThresholdLabel.
  ///
  /// In es, this message translates to:
  /// **'Avisar cuando queden (opcional)'**
  String get lowThresholdLabel;

  /// No description provided for @locPantry.
  ///
  /// In es, this message translates to:
  /// **'Despensa'**
  String get locPantry;

  /// No description provided for @locFridge.
  ///
  /// In es, this message translates to:
  /// **'Nevera'**
  String get locFridge;

  /// No description provided for @locFreezer.
  ///
  /// In es, this message translates to:
  /// **'Congelador'**
  String get locFreezer;

  /// No description provided for @locOther.
  ///
  /// In es, this message translates to:
  /// **'Otro sitio'**
  String get locOther;

  /// No description provided for @alertExpired.
  ///
  /// In es, this message translates to:
  /// **'Caducado'**
  String get alertExpired;

  /// No description provided for @expiresInDays.
  ///
  /// In es, this message translates to:
  /// **'{count, plural, =0{Caduca hoy} =1{Caduca mañana} other{Caduca en {count} días}}'**
  String expiresInDays(int count);

  /// No description provided for @alertLow.
  ///
  /// In es, this message translates to:
  /// **'Quedan pocos'**
  String get alertLow;

  /// No description provided for @pantryAlertsSummary.
  ///
  /// In es, this message translates to:
  /// **'{count, plural, =1{1 producto necesita atención} other{{count} productos necesitan atención}}'**
  String pantryAlertsSummary(int count);

  /// No description provided for @restockLow.
  ///
  /// In es, this message translates to:
  /// **'Añadir lo que queda poco a la compra'**
  String get restockLow;

  /// No description provided for @increaseQuantity.
  ///
  /// In es, this message translates to:
  /// **'Sumar uno'**
  String get increaseQuantity;

  /// No description provided for @decreaseQuantity.
  ///
  /// In es, this message translates to:
  /// **'Restar uno'**
  String get decreaseQuantity;

  /// No description provided for @deletePantryItem.
  ///
  /// In es, this message translates to:
  /// **'Quitar de la despensa'**
  String get deletePantryItem;

  /// No description provided for @pantryErrorQuantity.
  ///
  /// In es, this message translates to:
  /// **'Escribe una cantidad válida'**
  String get pantryErrorQuantity;

  /// No description provided for @maintenanceTitle.
  ///
  /// In es, this message translates to:
  /// **'Mantenimiento'**
  String get maintenanceTitle;

  /// No description provided for @maintenanceTabTasks.
  ///
  /// In es, this message translates to:
  /// **'Revisiones'**
  String get maintenanceTabTasks;

  /// No description provided for @maintenanceTabAssets.
  ///
  /// In es, this message translates to:
  /// **'Equipos'**
  String get maintenanceTabAssets;

  /// No description provided for @addMaintenanceTask.
  ///
  /// In es, this message translates to:
  /// **'Nueva revisión'**
  String get addMaintenanceTask;

  /// No description provided for @editMaintenanceTask.
  ///
  /// In es, this message translates to:
  /// **'Editar revisión'**
  String get editMaintenanceTask;

  /// No description provided for @deleteMaintenanceTask.
  ///
  /// In es, this message translates to:
  /// **'Eliminar revisión'**
  String get deleteMaintenanceTask;

  /// No description provided for @deleteMaintenanceTaskConfirm.
  ///
  /// In es, this message translates to:
  /// **'¿Eliminar «{title}»?'**
  String deleteMaintenanceTaskConfirm(String title);

  /// No description provided for @deleteMaintenanceTaskMessage.
  ///
  /// In es, this message translates to:
  /// **'También se borrará su historial.'**
  String get deleteMaintenanceTaskMessage;

  /// No description provided for @addAsset.
  ///
  /// In es, this message translates to:
  /// **'Nuevo equipo'**
  String get addAsset;

  /// No description provided for @editAsset.
  ///
  /// In es, this message translates to:
  /// **'Editar equipo'**
  String get editAsset;

  /// No description provided for @deleteAsset.
  ///
  /// In es, this message translates to:
  /// **'Eliminar equipo'**
  String get deleteAsset;

  /// No description provided for @deleteAssetConfirm.
  ///
  /// In es, this message translates to:
  /// **'¿Eliminar «{name}»?'**
  String deleteAssetConfirm(String name);

  /// No description provided for @deleteAssetMessage.
  ///
  /// In es, this message translates to:
  /// **'También se eliminarán sus revisiones e historial.'**
  String get deleteAssetMessage;

  /// No description provided for @maintenanceEmptyTasksTitle.
  ///
  /// In es, this message translates to:
  /// **'Sin revisiones programadas'**
  String get maintenanceEmptyTasksTitle;

  /// No description provided for @maintenanceEmptyTasksMessage.
  ///
  /// In es, this message translates to:
  /// **'Anota cambios de filtros, revisiones o garantías para que nada se pase.'**
  String get maintenanceEmptyTasksMessage;

  /// No description provided for @maintenanceEmptyAssetsTitle.
  ///
  /// In es, this message translates to:
  /// **'Sin equipos registrados'**
  String get maintenanceEmptyAssetsTitle;

  /// No description provided for @maintenanceEmptyAssetsMessage.
  ///
  /// In es, this message translates to:
  /// **'Guarda electrodomésticos, vehículos o equipos con su fecha de garantía.'**
  String get maintenanceEmptyAssetsMessage;

  /// No description provided for @maintenanceAttentionSummary.
  ///
  /// In es, this message translates to:
  /// **'{count, plural, =1{1 revisión necesita atención} other{{count} revisiones necesitan atención}}'**
  String maintenanceAttentionSummary(int count);

  /// No description provided for @maintenanceOverdue.
  ///
  /// In es, this message translates to:
  /// **'Vencida'**
  String get maintenanceOverdue;

  /// No description provided for @maintenanceOverdueDays.
  ///
  /// In es, this message translates to:
  /// **'{count, plural, =1{Vencida hace 1 día} other{Vencida hace {count} días}}'**
  String maintenanceOverdueDays(int count);

  /// No description provided for @maintenanceDueInDays.
  ///
  /// In es, this message translates to:
  /// **'{count, plural, =0{Toca hoy} =1{Toca mañana} other{En {count} días}}'**
  String maintenanceDueInDays(int count);

  /// No description provided for @maintenanceDone.
  ///
  /// In es, this message translates to:
  /// **'Completada'**
  String get maintenanceDone;

  /// No description provided for @maintenanceNextDue.
  ///
  /// In es, this message translates to:
  /// **'Próxima: {date}'**
  String maintenanceNextDue(String date);

  /// No description provided for @maintenanceEveryMonths.
  ///
  /// In es, this message translates to:
  /// **'{count, plural, =1{Cada mes} other{Cada {count} meses}}'**
  String maintenanceEveryMonths(int count);

  /// No description provided for @maintenanceOneTime.
  ///
  /// In es, this message translates to:
  /// **'Una sola vez'**
  String get maintenanceOneTime;

  /// No description provided for @maintenanceTaskTitleLabel.
  ///
  /// In es, this message translates to:
  /// **'Revisión'**
  String get maintenanceTaskTitleLabel;

  /// No description provided for @maintenanceAssetOptionalLabel.
  ///
  /// In es, this message translates to:
  /// **'Equipo (opcional)'**
  String get maintenanceAssetOptionalLabel;

  /// No description provided for @maintenanceNoAsset.
  ///
  /// In es, this message translates to:
  /// **'Sin equipo'**
  String get maintenanceNoAsset;

  /// No description provided for @maintenanceIntervalLabel.
  ///
  /// In es, this message translates to:
  /// **'Repetir cada (meses, opcional)'**
  String get maintenanceIntervalLabel;

  /// No description provided for @maintenanceIntervalError.
  ///
  /// In es, this message translates to:
  /// **'Usa entre 1 y 120 meses'**
  String get maintenanceIntervalError;

  /// No description provided for @maintenanceFirstDueLabel.
  ///
  /// In es, this message translates to:
  /// **'Próxima fecha'**
  String get maintenanceFirstDueLabel;

  /// No description provided for @maintenanceNotesLabel.
  ///
  /// In es, this message translates to:
  /// **'Notas (opcional)'**
  String get maintenanceNotesLabel;

  /// No description provided for @assetNameLabel.
  ///
  /// In es, this message translates to:
  /// **'Nombre del equipo'**
  String get assetNameLabel;

  /// No description provided for @assetCategoryLabel.
  ///
  /// In es, this message translates to:
  /// **'Categoría'**
  String get assetCategoryLabel;

  /// No description provided for @assetBrandLabel.
  ///
  /// In es, this message translates to:
  /// **'Marca (opcional)'**
  String get assetBrandLabel;

  /// No description provided for @assetModelLabel.
  ///
  /// In es, this message translates to:
  /// **'Modelo (opcional)'**
  String get assetModelLabel;

  /// No description provided for @assetPurchasedLabel.
  ///
  /// In es, this message translates to:
  /// **'Fecha de compra (opcional)'**
  String get assetPurchasedLabel;

  /// No description provided for @assetWarrantyLabel.
  ///
  /// In es, this message translates to:
  /// **'Garantía hasta (opcional)'**
  String get assetWarrantyLabel;

  /// No description provided for @assetWarrantyDateError.
  ///
  /// In es, this message translates to:
  /// **'La garantía no puede terminar antes de la compra.'**
  String get assetWarrantyDateError;

  /// No description provided for @assetCatAppliance.
  ///
  /// In es, this message translates to:
  /// **'Electrodoméstico'**
  String get assetCatAppliance;

  /// No description provided for @assetCatVehicle.
  ///
  /// In es, this message translates to:
  /// **'Vehículo'**
  String get assetCatVehicle;

  /// No description provided for @assetCatElectronics.
  ///
  /// In es, this message translates to:
  /// **'Electrónica'**
  String get assetCatElectronics;

  /// No description provided for @assetCatHome.
  ///
  /// In es, this message translates to:
  /// **'Hogar'**
  String get assetCatHome;

  /// No description provided for @assetCatOther.
  ///
  /// In es, this message translates to:
  /// **'Otro'**
  String get assetCatOther;

  /// No description provided for @warrantyActive.
  ///
  /// In es, this message translates to:
  /// **'En garantía'**
  String get warrantyActive;

  /// No description provided for @warrantyExpiringSoon.
  ///
  /// In es, this message translates to:
  /// **'Garantía por vencer'**
  String get warrantyExpiringSoon;

  /// No description provided for @warrantyExpired.
  ///
  /// In es, this message translates to:
  /// **'Garantía vencida'**
  String get warrantyExpired;

  /// No description provided for @warrantyUntil.
  ///
  /// In es, this message translates to:
  /// **'Garantía hasta {date}'**
  String warrantyUntil(String date);

  /// No description provided for @logMaintenanceDone.
  ///
  /// In es, this message translates to:
  /// **'Registrar revisión'**
  String get logMaintenanceDone;

  /// No description provided for @logDoneDateLabel.
  ///
  /// In es, this message translates to:
  /// **'Fecha'**
  String get logDoneDateLabel;

  /// No description provided for @logDoneCostLabel.
  ///
  /// In es, this message translates to:
  /// **'Coste (opcional)'**
  String get logDoneCostLabel;

  /// No description provided for @logDoneNoteLabel.
  ///
  /// In es, this message translates to:
  /// **'Nota (opcional)'**
  String get logDoneNoteLabel;

  /// No description provided for @maintenanceLogged.
  ///
  /// In es, this message translates to:
  /// **'Revisión registrada'**
  String get maintenanceLogged;

  /// No description provided for @maintenanceHistoryTitle.
  ///
  /// In es, this message translates to:
  /// **'Historial'**
  String get maintenanceHistoryTitle;

  /// No description provided for @maintenanceHistoryEmpty.
  ///
  /// In es, this message translates to:
  /// **'Todavía no hay revisiones registradas.'**
  String get maintenanceHistoryEmpty;

  /// No description provided for @maintenanceTotalSpent.
  ///
  /// In es, this message translates to:
  /// **'Total gastado: {amount}'**
  String maintenanceTotalSpent(String amount);

  /// No description provided for @maintenanceDeleteLog.
  ///
  /// In es, this message translates to:
  /// **'Quitar del historial'**
  String get maintenanceDeleteLog;

  /// No description provided for @maintenanceError.
  ///
  /// In es, this message translates to:
  /// **'No pudimos guardar el cambio. Inténtalo de nuevo.'**
  String get maintenanceError;

  /// No description provided for @maintenanceCostError.
  ///
  /// In es, this message translates to:
  /// **'Escribe un importe válido'**
  String get maintenanceCostError;

  /// No description provided for @documentsTitle.
  ///
  /// In es, this message translates to:
  /// **'Documentos'**
  String get documentsTitle;

  /// No description provided for @addDocument.
  ///
  /// In es, this message translates to:
  /// **'Nuevo documento'**
  String get addDocument;

  /// No description provided for @editDocument.
  ///
  /// In es, this message translates to:
  /// **'Editar documento'**
  String get editDocument;

  /// No description provided for @deleteDocument.
  ///
  /// In es, this message translates to:
  /// **'Eliminar documento'**
  String get deleteDocument;

  /// No description provided for @deleteDocumentConfirm.
  ///
  /// In es, this message translates to:
  /// **'¿Eliminar «{title}»?'**
  String deleteDocumentConfirm(String title);

  /// No description provided for @deleteDocumentMessage.
  ///
  /// In es, this message translates to:
  /// **'Esta acción no se puede deshacer.'**
  String get deleteDocumentMessage;

  /// No description provided for @documentsEmptyTitle.
  ///
  /// In es, this message translates to:
  /// **'Sin documentos guardados'**
  String get documentsEmptyTitle;

  /// No description provided for @documentsEmptyMessage.
  ///
  /// In es, this message translates to:
  /// **'Guarda contratos, pólizas o garantías con aviso de caducidad.'**
  String get documentsEmptyMessage;

  /// No description provided for @documentsSearchHint.
  ///
  /// In es, this message translates to:
  /// **'Buscar documento'**
  String get documentsSearchHint;

  /// No description provided for @documentsFilterAll.
  ///
  /// In es, this message translates to:
  /// **'Todos'**
  String get documentsFilterAll;

  /// No description provided for @documentsFilterShared.
  ///
  /// In es, this message translates to:
  /// **'Del hogar'**
  String get documentsFilterShared;

  /// No description provided for @documentsFilterPrivate.
  ///
  /// In es, this message translates to:
  /// **'Privados'**
  String get documentsFilterPrivate;

  /// No description provided for @documentsAlertsSummary.
  ///
  /// In es, this message translates to:
  /// **'{count, plural, =1{1 documento caducado o por caducar} other{{count} documentos caducados o por caducar}}'**
  String documentsAlertsSummary(int count);

  /// No description provided for @documentTitleLabel.
  ///
  /// In es, this message translates to:
  /// **'Título'**
  String get documentTitleLabel;

  /// No description provided for @documentVisibilityLabel.
  ///
  /// In es, this message translates to:
  /// **'Quién puede verlo'**
  String get documentVisibilityLabel;

  /// No description provided for @documentVisibilityShared.
  ///
  /// In es, this message translates to:
  /// **'Compartido con el hogar'**
  String get documentVisibilityShared;

  /// No description provided for @documentVisibilityPrivate.
  ///
  /// In es, this message translates to:
  /// **'Solo para mí'**
  String get documentVisibilityPrivate;

  /// No description provided for @documentPrivateHint.
  ///
  /// In es, this message translates to:
  /// **'Los documentos privados solo los ves tú dentro del hogar.'**
  String get documentPrivateHint;

  /// No description provided for @documentCategoryLabel.
  ///
  /// In es, this message translates to:
  /// **'Categoría'**
  String get documentCategoryLabel;

  /// No description provided for @docCatIdentity.
  ///
  /// In es, this message translates to:
  /// **'Identidad'**
  String get docCatIdentity;

  /// No description provided for @docCatHome.
  ///
  /// In es, this message translates to:
  /// **'Hogar'**
  String get docCatHome;

  /// No description provided for @docCatVehicle.
  ///
  /// In es, this message translates to:
  /// **'Vehículo'**
  String get docCatVehicle;

  /// No description provided for @docCatHealth.
  ///
  /// In es, this message translates to:
  /// **'Salud'**
  String get docCatHealth;

  /// No description provided for @docCatFinance.
  ///
  /// In es, this message translates to:
  /// **'Finanzas'**
  String get docCatFinance;

  /// No description provided for @docCatWarranty.
  ///
  /// In es, this message translates to:
  /// **'Garantía'**
  String get docCatWarranty;

  /// No description provided for @docCatOther.
  ///
  /// In es, this message translates to:
  /// **'Otro'**
  String get docCatOther;

  /// No description provided for @documentExpiresLabel.
  ///
  /// In es, this message translates to:
  /// **'Caduca (opcional)'**
  String get documentExpiresLabel;

  /// No description provided for @documentNotesLabel.
  ///
  /// In es, this message translates to:
  /// **'Notas (opcional)'**
  String get documentNotesLabel;

  /// No description provided for @documentExpired.
  ///
  /// In es, this message translates to:
  /// **'Caducado'**
  String get documentExpired;

  /// No description provided for @documentExpiringInDays.
  ///
  /// In es, this message translates to:
  /// **'{count, plural, =0{Caduca hoy} =1{Caduca mañana} other{Caduca en {count} días}}'**
  String documentExpiringInDays(int count);

  /// No description provided for @documentValidUntil.
  ///
  /// In es, this message translates to:
  /// **'Vigente hasta {date}'**
  String documentValidUntil(String date);

  /// No description provided for @documentAttachmentTitle.
  ///
  /// In es, this message translates to:
  /// **'Archivo adjunto'**
  String get documentAttachmentTitle;

  /// No description provided for @documentAttachmentReady.
  ///
  /// In es, this message translates to:
  /// **'Archivo vinculado ({size}). La descarga segura se activará al conectar el almacenamiento privado.'**
  String documentAttachmentReady(String size);

  /// No description provided for @documentAttachmentPending.
  ///
  /// In es, this message translates to:
  /// **'Sin archivo adjunto. La subida de PDF e imágenes se activará al conectar el almacenamiento privado.'**
  String get documentAttachmentPending;

  /// No description provided for @documentsError.
  ///
  /// In es, this message translates to:
  /// **'No pudimos guardar el cambio. Inténtalo de nuevo.'**
  String get documentsError;

  /// No description provided for @gamificationTitle.
  ///
  /// In es, this message translates to:
  /// **'Carga doméstica y logros'**
  String get gamificationTitle;

  /// No description provided for @gamificationFamilySubtitle.
  ///
  /// In es, this message translates to:
  /// **'Puntos semanales, reparto y planta del hogar'**
  String get gamificationFamilySubtitle;

  /// No description provided for @companionSection.
  ///
  /// In es, this message translates to:
  /// **'Planta del hogar'**
  String get companionSection;

  /// No description provided for @companionStageSeed.
  ///
  /// In es, this message translates to:
  /// **'Semilla'**
  String get companionStageSeed;

  /// No description provided for @companionStageSprout.
  ///
  /// In es, this message translates to:
  /// **'Brote'**
  String get companionStageSprout;

  /// No description provided for @companionStageBloom.
  ///
  /// In es, this message translates to:
  /// **'En flor'**
  String get companionStageBloom;

  /// No description provided for @companionStageFlourish.
  ///
  /// In es, this message translates to:
  /// **'Radiante'**
  String get companionStageFlourish;

  /// No description provided for @companionWeeklyProgress.
  ///
  /// In es, this message translates to:
  /// **'{points} / {goal} pts esta semana'**
  String companionWeeklyProgress(int points, int goal);

  /// No description provided for @editCompanion.
  ///
  /// In es, this message translates to:
  /// **'Personalizar planta'**
  String get editCompanion;

  /// No description provided for @companionNameLabel.
  ///
  /// In es, this message translates to:
  /// **'Nombre'**
  String get companionNameLabel;

  /// No description provided for @companionGoalLabel.
  ///
  /// In es, this message translates to:
  /// **'Meta semanal (puntos)'**
  String get companionGoalLabel;

  /// No description provided for @companionGoalError.
  ///
  /// In es, this message translates to:
  /// **'Usa entre 20 y 5000 puntos'**
  String get companionGoalError;

  /// No description provided for @householdLoadSection.
  ///
  /// In es, this message translates to:
  /// **'Reparto de carga doméstica'**
  String get householdLoadSection;

  /// No description provided for @householdLoadPoints.
  ///
  /// In es, this message translates to:
  /// **'{points} pts · {percent}%'**
  String householdLoadPoints(int points, int percent);

  /// No description provided for @achievementsSection.
  ///
  /// In es, this message translates to:
  /// **'Logros del hogar'**
  String get achievementsSection;

  /// No description provided for @streakDays.
  ///
  /// In es, this message translates to:
  /// **'{count, plural, =0{Sin racha} =1{Racha de 1 día} other{Racha de {count} días}}'**
  String streakDays(int count);

  /// No description provided for @achFirstStep.
  ///
  /// In es, this message translates to:
  /// **'Primer paso'**
  String get achFirstStep;

  /// No description provided for @achWeekStreak.
  ///
  /// In es, this message translates to:
  /// **'3 días seguidos'**
  String get achWeekStreak;

  /// No description provided for @achTeamEffort.
  ///
  /// In es, this message translates to:
  /// **'En equipo'**
  String get achTeamEffort;

  /// No description provided for @achCenturyPoints.
  ///
  /// In es, this message translates to:
  /// **'100 puntos'**
  String get achCenturyPoints;

  /// No description provided for @achBalancedHome.
  ///
  /// In es, this message translates to:
  /// **'Hogar equilibrado'**
  String get achBalancedHome;

  /// No description provided for @recentActivitySection.
  ///
  /// In es, this message translates to:
  /// **'Actividad reciente'**
  String get recentActivitySection;

  /// No description provided for @recentActivityEmpty.
  ///
  /// In es, this message translates to:
  /// **'Aún no hay puntos registrados.'**
  String get recentActivityEmpty;

  /// No description provided for @addPoints.
  ///
  /// In es, this message translates to:
  /// **'Registrar puntos'**
  String get addPoints;

  /// No description provided for @pointsSourceLabel.
  ///
  /// In es, this message translates to:
  /// **'Actividad'**
  String get pointsSourceLabel;

  /// No description provided for @pointsAmountLabel.
  ///
  /// In es, this message translates to:
  /// **'Puntos'**
  String get pointsAmountLabel;

  /// No description provided for @pointsAmountError.
  ///
  /// In es, this message translates to:
  /// **'Usa entre 1 y 500 puntos'**
  String get pointsAmountError;

  /// No description provided for @pointsNoteLabel.
  ///
  /// In es, this message translates to:
  /// **'Nota (opcional)'**
  String get pointsNoteLabel;

  /// No description provided for @pointsAdded.
  ///
  /// In es, this message translates to:
  /// **'Puntos registrados'**
  String get pointsAdded;

  /// No description provided for @pointsValue.
  ///
  /// In es, this message translates to:
  /// **'+{points} pts'**
  String pointsValue(int points);

  /// No description provided for @sourceCleaning.
  ///
  /// In es, this message translates to:
  /// **'Limpieza'**
  String get sourceCleaning;

  /// No description provided for @sourceShopping.
  ///
  /// In es, this message translates to:
  /// **'Compras'**
  String get sourceShopping;

  /// No description provided for @sourceMaintenance.
  ///
  /// In es, this message translates to:
  /// **'Mantenimiento'**
  String get sourceMaintenance;

  /// No description provided for @sourceCooking.
  ///
  /// In es, this message translates to:
  /// **'Cocina'**
  String get sourceCooking;

  /// No description provided for @sourceManual.
  ///
  /// In es, this message translates to:
  /// **'Otro'**
  String get sourceManual;

  /// No description provided for @deleteActivityPoint.
  ///
  /// In es, this message translates to:
  /// **'Quitar registro'**
  String get deleteActivityPoint;

  /// No description provided for @gamificationError.
  ///
  /// In es, this message translates to:
  /// **'No pudimos guardar el cambio. Inténtalo de nuevo.'**
  String get gamificationError;

  /// No description provided for @settingsTitle.
  ///
  /// In es, this message translates to:
  /// **'Configuración'**
  String get settingsTitle;

  /// No description provided for @settingsGeneralSection.
  ///
  /// In es, this message translates to:
  /// **'Preferencias'**
  String get settingsGeneralSection;

  /// No description provided for @settingsNotificationsSubtitle.
  ///
  /// In es, this message translates to:
  /// **'Recordatorios y horario de silencio'**
  String get settingsNotificationsSubtitle;

  /// No description provided for @settingsHouseholdSection.
  ///
  /// In es, this message translates to:
  /// **'Hogar activo'**
  String get settingsHouseholdSection;

  /// No description provided for @settingsAboutSection.
  ///
  /// In es, this message translates to:
  /// **'Acerca de Vivensia'**
  String get settingsAboutSection;

  /// No description provided for @settingsVersionLabel.
  ///
  /// In es, this message translates to:
  /// **'Versión'**
  String get settingsVersionLabel;

  /// No description provided for @settingsBackendDemo.
  ///
  /// In es, this message translates to:
  /// **'Modo demostración (sin servidor)'**
  String get settingsBackendDemo;

  /// No description provided for @settingsBackendConnected.
  ///
  /// In es, this message translates to:
  /// **'Conectado al servidor'**
  String get settingsBackendConnected;

  /// No description provided for @notificationsTitle.
  ///
  /// In es, this message translates to:
  /// **'Notificaciones'**
  String get notificationsTitle;

  /// No description provided for @notificationsPushNotice.
  ///
  /// In es, this message translates to:
  /// **'Tus preferencias ya se guardan. Los avisos push se enviarán al conectar el servicio en el servidor.'**
  String get notificationsPushNotice;

  /// No description provided for @notificationsCategoriesSection.
  ///
  /// In es, this message translates to:
  /// **'Categorías de avisos'**
  String get notificationsCategoriesSection;

  /// No description provided for @notifCleaning.
  ///
  /// In es, this message translates to:
  /// **'Tareas de limpieza'**
  String get notifCleaning;

  /// No description provided for @notifCalendar.
  ///
  /// In es, this message translates to:
  /// **'Eventos de la agenda'**
  String get notifCalendar;

  /// No description provided for @notifPantry.
  ///
  /// In es, this message translates to:
  /// **'Caducidad de la despensa'**
  String get notifPantry;

  /// No description provided for @notifMaintenance.
  ///
  /// In es, this message translates to:
  /// **'Revisiones de mantenimiento'**
  String get notifMaintenance;

  /// No description provided for @notifDocuments.
  ///
  /// In es, this message translates to:
  /// **'Caducidad de documentos'**
  String get notifDocuments;

  /// No description provided for @quietHoursSection.
  ///
  /// In es, this message translates to:
  /// **'Horario de silencio'**
  String get quietHoursSection;

  /// No description provided for @quietHoursOff.
  ///
  /// In es, this message translates to:
  /// **'Sin silencio'**
  String get quietHoursOff;

  /// No description provided for @quietHoursPreset22.
  ///
  /// In es, this message translates to:
  /// **'22:00 – 08:00'**
  String get quietHoursPreset22;

  /// No description provided for @quietHoursPreset23.
  ///
  /// In es, this message translates to:
  /// **'23:00 – 07:00'**
  String get quietHoursPreset23;

  /// No description provided for @settingsSaved.
  ///
  /// In es, this message translates to:
  /// **'Preferencias guardadas'**
  String get settingsSaved;

  /// No description provided for @settingsError.
  ///
  /// In es, this message translates to:
  /// **'No pudimos guardar las preferencias.'**
  String get settingsError;

  /// No description provided for @assistantTitle.
  ///
  /// In es, this message translates to:
  /// **'Asistente'**
  String get assistantTitle;

  /// No description provided for @assistantOfflineNotice.
  ///
  /// In es, this message translates to:
  /// **'Funciona sin depender de IA. Cuando se conecte un proveedor en el servidor, ampliará sus respuestas.'**
  String get assistantOfflineNotice;

  /// No description provided for @assistantWelcome.
  ///
  /// In es, this message translates to:
  /// **'Hola. Pregúntame qué necesitas organizar hoy o elige un acceso rápido.'**
  String get assistantWelcome;

  /// No description provided for @assistantInputHint.
  ///
  /// In es, this message translates to:
  /// **'Escribe tu consulta del hogar'**
  String get assistantInputHint;

  /// No description provided for @assistantSend.
  ///
  /// In es, this message translates to:
  /// **'Enviar'**
  String get assistantSend;

  /// No description provided for @assistantQuickToday.
  ///
  /// In es, this message translates to:
  /// **'Resumen de hoy'**
  String get assistantQuickToday;

  /// No description provided for @assistantQuickShopping.
  ///
  /// In es, this message translates to:
  /// **'Lista de compras'**
  String get assistantQuickShopping;

  /// No description provided for @assistantQuickCleaning.
  ///
  /// In es, this message translates to:
  /// **'Limpieza'**
  String get assistantQuickCleaning;

  /// No description provided for @assistantQuickKitchen.
  ///
  /// In es, this message translates to:
  /// **'Menú y despensa'**
  String get assistantQuickKitchen;

  /// No description provided for @assistantQuickMaintenance.
  ///
  /// In es, this message translates to:
  /// **'Mantenimiento'**
  String get assistantQuickMaintenance;

  /// No description provided for @assistantReplyCleaning.
  ///
  /// In es, this message translates to:
  /// **'Puedes revisar las tareas pendientes, quién tiene el turno y marcar lo completado en Tareas.'**
  String get assistantReplyCleaning;

  /// No description provided for @assistantReplyShopping.
  ///
  /// In es, this message translates to:
  /// **'Tu lista colaborativa ordena los productos por pasillo y estima el total en Compras.'**
  String get assistantReplyShopping;

  /// No description provided for @assistantReplyFinances.
  ///
  /// In es, this message translates to:
  /// **'Consulta presupuestos mensuales, gastos recurrentes y saldos entre integrantes en Finanzas.'**
  String get assistantReplyFinances;

  /// No description provided for @assistantReplyCalendar.
  ///
  /// In es, this message translates to:
  /// **'Revisa eventos del hogar, asistentes y recordatorios en la pestaña Agenda.'**
  String get assistantReplyCalendar;

  /// No description provided for @assistantReplyKitchen.
  ///
  /// In es, this message translates to:
  /// **'Organiza recetas con raciones ajustables, el menú semanal y lo que falta en la despensa.'**
  String get assistantReplyKitchen;

  /// No description provided for @assistantReplyMaintenance.
  ///
  /// In es, this message translates to:
  /// **'Vigila revisiones vencidas, próximas fechas y garantías de equipos en Mantenimiento.'**
  String get assistantReplyMaintenance;

  /// No description provided for @assistantReplyDocuments.
  ///
  /// In es, this message translates to:
  /// **'Consulta tus documentos compartidos y privados con avisos de caducidad en Documentos.'**
  String get assistantReplyDocuments;

  /// No description provided for @assistantReplyGeneral.
  ///
  /// In es, this message translates to:
  /// **'Vivensia reúne tareas, compras, finanzas, agenda, cocina, mantenimiento y documentos. Usa un acceso rápido o pregúntame por cualquier módulo.'**
  String get assistantReplyGeneral;

  /// No description provided for @assistantOpenAction.
  ///
  /// In es, this message translates to:
  /// **'Abrir {module}'**
  String assistantOpenAction(String module);

  /// No description provided for @automationsTitle.
  ///
  /// In es, this message translates to:
  /// **'Automatizaciones'**
  String get automationsTitle;

  /// No description provided for @automationsSubtitle.
  ///
  /// In es, this message translates to:
  /// **'Conexiones automáticas entre módulos'**
  String get automationsSubtitle;

  /// No description provided for @automationsRulesSection.
  ///
  /// In es, this message translates to:
  /// **'Reglas activas'**
  String get automationsRulesSection;

  /// No description provided for @automationsRunsSection.
  ///
  /// In es, this message translates to:
  /// **'Actividad automática reciente'**
  String get automationsRunsSection;

  /// No description provided for @automationsRunsEmpty.
  ///
  /// In es, this message translates to:
  /// **'Todavía no se ha ejecutado ninguna automatización.'**
  String get automationsRunsEmpty;

  /// No description provided for @ruleCleaningToPointsTitle.
  ///
  /// In es, this message translates to:
  /// **'Limpieza → Puntos'**
  String get ruleCleaningToPointsTitle;

  /// No description provided for @ruleCleaningToPointsDesc.
  ///
  /// In es, this message translates to:
  /// **'Al completar una tarea de limpieza se suman puntos al hogar (10–30 pts).'**
  String get ruleCleaningToPointsDesc;

  /// No description provided for @ruleMaintenanceToPointsTitle.
  ///
  /// In es, this message translates to:
  /// **'Mantenimiento → Puntos'**
  String get ruleMaintenanceToPointsTitle;

  /// No description provided for @ruleMaintenanceToPointsDesc.
  ///
  /// In es, this message translates to:
  /// **'Al registrar una revisión completada se suman 20 puntos.'**
  String get ruleMaintenanceToPointsDesc;

  /// No description provided for @ruleMaintenanceToCalendarTitle.
  ///
  /// In es, this message translates to:
  /// **'Mantenimiento → Agenda'**
  String get ruleMaintenanceToCalendarTitle;

  /// No description provided for @ruleMaintenanceToCalendarDesc.
  ///
  /// In es, this message translates to:
  /// **'Al crear una revisión nueva se añade su fecha a la Agenda.'**
  String get ruleMaintenanceToCalendarDesc;

  /// No description provided for @rulePantryLowToShoppingTitle.
  ///
  /// In es, this message translates to:
  /// **'Despensa baja → Compras'**
  String get rulePantryLowToShoppingTitle;

  /// No description provided for @rulePantryLowToShoppingDesc.
  ///
  /// In es, this message translates to:
  /// **'Envía lo que queda por debajo del mínimo a tu lista activa.'**
  String get rulePantryLowToShoppingDesc;

  /// No description provided for @automationsRestockNow.
  ///
  /// In es, this message translates to:
  /// **'Reponer despensa ahora'**
  String get automationsRestockNow;

  /// No description provided for @automationsRestockNothing.
  ///
  /// In es, this message translates to:
  /// **'No hay productos por debajo del mínimo.'**
  String get automationsRestockNothing;

  /// No description provided for @automationsError.
  ///
  /// In es, this message translates to:
  /// **'No pudimos actualizar la automatización.'**
  String get automationsError;

  /// No description provided for @orContinueWith.
  ///
  /// In es, this message translates to:
  /// **'o continúa con'**
  String get orContinueWith;

  /// No description provided for @continueWithGoogle.
  ///
  /// In es, this message translates to:
  /// **'Continuar con Google'**
  String get continueWithGoogle;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'es'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'es':
      return AppLocalizationsEs();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
