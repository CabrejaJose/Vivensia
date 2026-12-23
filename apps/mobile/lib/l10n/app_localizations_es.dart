// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Spanish Castilian (`es`).
class AppLocalizationsEs extends AppLocalizations {
  AppLocalizationsEs([String locale = 'es']) : super(locale);

  @override
  String get appName => 'Vivensia';

  @override
  String get tagline => 'Organiza menos. Vive más.';

  @override
  String get routeNotFoundTitle => 'No encontramos esta página';

  @override
  String get goHome => 'Ir al inicio';

  @override
  String get openShowcase => 'Ver sistema de diseño';

  @override
  String get showcaseTitle => 'Sistema de diseño';

  @override
  String get showcaseDemoData => 'Datos de ejemplo';

  @override
  String get themeLabel => 'Tema';

  @override
  String get themeLight => 'Claro';

  @override
  String get themeDark => 'Oscuro';

  @override
  String get themeSystem => 'Sistema';

  @override
  String get sectionColors => 'Colores';

  @override
  String get sectionTypography => 'Tipografía';

  @override
  String get sectionButtons => 'Botones';

  @override
  String get sectionInputs => 'Campos de texto';

  @override
  String get sectionCards => 'Tarjetas';

  @override
  String get sectionBadges => 'Etiquetas';

  @override
  String get sectionSelectors => 'Selectores';

  @override
  String get sectionProgress => 'Progreso';

  @override
  String get sectionLists => 'Listas';

  @override
  String get sectionOverlays => 'Diálogos y hojas';

  @override
  String get sectionStates => 'Estados';

  @override
  String get sectionSkeleton => 'Marcadores de carga';

  @override
  String get colorPrimary => 'Primario';

  @override
  String get colorSecondary => 'Secundario';

  @override
  String get colorTertiary => 'Terciario';

  @override
  String get colorGold => 'Dorado';

  @override
  String get colorSuccess => 'Éxito';

  @override
  String get colorWarning => 'Aviso';

  @override
  String get colorError => 'Error';

  @override
  String get colorInfo => 'Información';

  @override
  String get buttonPrimary => 'Acción principal';

  @override
  String get buttonSecondary => 'Secundaria';

  @override
  String get buttonTertiary => 'Terciaria';

  @override
  String get buttonLoading => 'Guardando…';

  @override
  String get buttonDisabled => 'No disponible';

  @override
  String get fieldEmailLabel => 'Correo electrónico';

  @override
  String get fieldEmailHint => 'nombre@ejemplo.com';

  @override
  String get fieldEmailHelper => 'Lo usaremos para iniciar sesión';

  @override
  String get fieldEmailError => 'Introduce un correo válido';

  @override
  String get fieldPasswordLabel => 'Contraseña';

  @override
  String get showPassword => 'Mostrar contraseña';

  @override
  String get hidePassword => 'Ocultar contraseña';

  @override
  String get demoCleaningTitle => 'Limpieza';

  @override
  String demoPendingTasks(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count tareas pendientes',
      one: '1 tarea pendiente',
      zero: 'Sin tareas pendientes',
    );
    return '$_temp0';
  }

  @override
  String get demoBudgetTitle => 'Presupuesto mensual';

  @override
  String demoPercentUsed(int percent) {
    return '$percent % usado';
  }

  @override
  String get demoShoppingTitle => 'Compras';

  @override
  String demoProducts(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count productos',
      one: '1 producto',
      zero: 'Sin productos',
    );
    return '$_temp0';
  }

  @override
  String get badgeDone => 'Hecho';

  @override
  String get badgeDueSoon => 'Pronto';

  @override
  String get badgeOverdue => 'Atrasada';

  @override
  String get badgeNew => 'Nuevo';

  @override
  String get badgeAchievement => 'Logro';

  @override
  String get badgeShared => 'Compartido';

  @override
  String get badgeInfo => 'Novedad';

  @override
  String get roomKitchen => 'Cocina';

  @override
  String get roomBathroom => 'Baño';

  @override
  String get roomLivingRoom => 'Sala';

  @override
  String get roomBedroom => 'Dormitorio';

  @override
  String get periodDay => 'Día';

  @override
  String get periodWeek => 'Semana';

  @override
  String get periodMonth => 'Mes';

  @override
  String get openDialog => 'Abrir diálogo';

  @override
  String get openSheet => 'Abrir hoja inferior';

  @override
  String get dialogDeleteTaskTitle => '¿Eliminar tarea?';

  @override
  String get dialogDeleteTaskMessage => 'Esta acción no se puede deshacer.';

  @override
  String get cancel => 'Cancelar';

  @override
  String get delete => 'Eliminar';

  @override
  String get save => 'Guardar';

  @override
  String get sheetNewTaskTitle => 'Nueva tarea';

  @override
  String get sheetTaskNameLabel => 'Nombre de la tarea';

  @override
  String get emptyTasksTitle => 'Aún no hay tareas';

  @override
  String get emptyTasksMessage =>
      'Crea tu primera tarea para empezar a organizar tu hogar.';

  @override
  String get emptyTasksAction => 'Crear tarea';

  @override
  String get errorGenericTitle => 'Algo salió mal';

  @override
  String get errorGenericMessage =>
      'No pudimos cargar la información. Revisa tu conexión e inténtalo de nuevo.';

  @override
  String get retry => 'Reintentar';

  @override
  String get loading => 'Cargando…';

  @override
  String get navHome => 'Inicio';

  @override
  String get navTasks => 'Tareas';

  @override
  String get navShopping => 'Compras';

  @override
  String get navAgenda => 'Agenda';

  @override
  String get navMore => 'Más';

  @override
  String get greetingMorning => 'Buenos días';

  @override
  String get greetingAfternoon => 'Buenas tardes';

  @override
  String get greetingEvening => 'Buenas noches';

  @override
  String get greetingSubtitle => 'Hagamos de hoy un gran día.';

  @override
  String get myHousehold => 'Mi hogar';

  @override
  String get demoHouseholdName => 'Hogar de ejemplo';

  @override
  String get householdSwitcherHint => 'Cambiar de hogar';

  @override
  String get householdSheetTitle => 'Tus hogares';

  @override
  String get householdSheetMessage =>
      'Pronto podrás crear hogares, invitar a tu familia y cambiar entre ellos.';

  @override
  String get notifications => 'Notificaciones';

  @override
  String get todayEyebrow => 'Tu hogar hoy';

  @override
  String get todayAllGood => 'Todo bajo control';

  @override
  String todayAttentionNeeded(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count pendientes para hoy',
      one: '1 pendiente para hoy',
    );
    return '$_temp0';
  }

  @override
  String get statTasks => 'Tareas';

  @override
  String get statShopping => 'Compras';

  @override
  String get statEvents => 'Eventos';

  @override
  String statSemantics(String label, int count) {
    return '$label: $count';
  }

  @override
  String get organizeYourHome => 'Organiza tu hogar';

  @override
  String get moduleCleaning => 'Limpieza';

  @override
  String get moduleFinances => 'Finanzas';

  @override
  String get moduleShopping => 'Compras';

  @override
  String get modulePantry => 'Despensa';

  @override
  String get moduleCalendar => 'Calendario';

  @override
  String get moduleRecipes => 'Recetas y menús';

  @override
  String get moduleMaintenance => 'Mantenimiento';

  @override
  String get moduleDocuments => 'Documentos';

  @override
  String get moduleFamily => 'Mi familia';

  @override
  String get moduleAssistant => 'Asistente inteligente';

  @override
  String get moduleSettings => 'Configuración';

  @override
  String get recipesSubtitle => 'Menú semanal';

  @override
  String get documentsSubtitle => 'Tus archivos';

  @override
  String demoUpcomingEvents(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count eventos próximos',
      one: '1 evento próximo',
      zero: 'Sin eventos próximos',
    );
    return '$_temp0';
  }

  @override
  String demoUpcomingMaintenance(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count revisiones próximas',
      one: '1 revisión próxima',
      zero: 'Sin revisiones próximas',
    );
    return '$_temp0';
  }

  @override
  String demoFamilyMembers(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count integrantes',
      one: '1 integrante',
    );
    return '$_temp0';
  }

  @override
  String get assistantPrompt => '¿Qué necesitas organizar hoy?';

  @override
  String get comingSoon => 'Próximamente';

  @override
  String get comingSoonMessage =>
      'Estamos preparando esta sección para que organizar tu hogar sea aún más fácil.';

  @override
  String get tasksPlaceholderTitle => 'Aquí verás las tareas del hogar';

  @override
  String get shoppingPlaceholderTitle => 'Aquí verás tus listas de compras';

  @override
  String get agendaPlaceholderTitle => 'Aquí verás los eventos del hogar';

  @override
  String get moreFeatures => 'Funciones';

  @override
  String get moreAppearance => 'Apariencia';

  @override
  String get moreDevelopment => 'Desarrollo';

  @override
  String get welcomeTitle => 'Tu hogar, en armonía';

  @override
  String get welcomeSubtitle =>
      'Limpieza, compras, finanzas y agenda familiar en un solo lugar.';

  @override
  String get createAccount => 'Crear cuenta';

  @override
  String get haveAccount => 'Ya tengo cuenta';

  @override
  String get signInTitle => 'Inicia sesión';

  @override
  String get signInSubtitle => 'Qué bueno verte de nuevo.';

  @override
  String get signInAction => 'Iniciar sesión';

  @override
  String get signingIn => 'Iniciando sesión…';

  @override
  String get forgotPasswordLink => '¿Olvidaste tu contraseña?';

  @override
  String get noAccountPrompt => '¿No tienes cuenta? Crear una';

  @override
  String get signUpTitle => 'Crea tu cuenta';

  @override
  String get signUpSubtitle => 'Empieza a organizar tu hogar en minutos.';

  @override
  String get signUpAction => 'Crear cuenta';

  @override
  String get signingUp => 'Creando cuenta…';

  @override
  String get haveAccountPrompt => '¿Ya tienes cuenta? Inicia sesión';

  @override
  String get displayNameLabel => 'Tu nombre';

  @override
  String get displayNameHelper => 'Así te verá tu familia en Vivensia.';

  @override
  String passwordRulesHelper(int min) {
    return 'Mínimo $min caracteres, con letras y números.';
  }

  @override
  String get confirmEmailTitle => 'Revisa tu correo';

  @override
  String get confirmEmailMessage =>
      'Si la dirección es correcta, te enviamos un enlace para confirmar tu cuenta. Después podrás iniciar sesión.';

  @override
  String get backToSignIn => 'Volver a iniciar sesión';

  @override
  String get forgotPasswordTitle => 'Recupera tu contraseña';

  @override
  String get forgotPasswordSubtitle =>
      'Te enviaremos un enlace para crear una nueva.';

  @override
  String get sendResetLink => 'Enviar enlace';

  @override
  String get sendingResetLink => 'Enviando…';

  @override
  String get resetLinkSentMessage =>
      'Si existe una cuenta con ese correo, recibirás un enlace en unos minutos.';

  @override
  String get errorEmailRequired => 'Introduce tu correo electrónico';

  @override
  String get errorEmailInvalid => 'Introduce un correo válido';

  @override
  String get errorPasswordRequired => 'Introduce tu contraseña';

  @override
  String errorPasswordTooShort(int min) {
    return 'Debe tener al menos $min caracteres';
  }

  @override
  String get errorPasswordNeedsLetter => 'Debe incluir al menos una letra';

  @override
  String get errorPasswordNeedsDigit => 'Debe incluir al menos un número';

  @override
  String get errorNameRequired => 'Introduce tu nombre';

  @override
  String errorNameTooLong(int max) {
    return 'Máximo $max caracteres';
  }

  @override
  String get authErrorInvalidCredentials => 'Correo o contraseña incorrectos.';

  @override
  String get authErrorEmailNotConfirmed =>
      'Confirma tu correo con el enlace que te enviamos antes de iniciar sesión.';

  @override
  String get authErrorEmailInUse =>
      'Ya existe una cuenta con ese correo. Inicia sesión o recupera tu contraseña.';

  @override
  String get authErrorWeakPassword =>
      'Esa contraseña es demasiado débil. Prueba con una más larga.';

  @override
  String get authErrorInvalidEmail => 'Revisa el correo electrónico.';

  @override
  String get authErrorRateLimited =>
      'Demasiados intentos. Espera unos minutos e inténtalo de nuevo.';

  @override
  String get authErrorSignupDisabled =>
      'El registro no está disponible en este momento.';

  @override
  String get authErrorNetwork =>
      'No hay conexión. Revisa tu internet e inténtalo de nuevo.';

  @override
  String get authErrorUnexpected => 'Algo salió mal. Inténtalo de nuevo.';

  @override
  String get moreAccount => 'Cuenta';

  @override
  String get signOut => 'Cerrar sesión';

  @override
  String get signOutConfirmTitle => '¿Cerrar sesión?';

  @override
  String get signOutConfirmMessage =>
      'Podrás volver a entrar con tu correo y contraseña.';

  @override
  String get demoModeTitle => 'Modo demostración';

  @override
  String get demoModeMessage =>
      'No hay servidor configurado: la app muestra datos de ejemplo y no requiere cuenta.';

  @override
  String get onboardingTitle => '¿Cómo te llamamos?';

  @override
  String get onboardingSubtitle =>
      'Tu nombre aparecerá en las tareas y listas que compartas con tu hogar.';

  @override
  String get languageLabel => 'Idioma';

  @override
  String get languageSpanish => 'Español';

  @override
  String get languageEnglish => 'English';

  @override
  String get continueAction => 'Continuar';

  @override
  String get savingProfile => 'Guardando…';

  @override
  String get profileTitle => 'Mi perfil';

  @override
  String get saveChanges => 'Guardar cambios';

  @override
  String get profileSaved => 'Perfil actualizado.';

  @override
  String get profileSaveError =>
      'No pudimos guardar los cambios. Revisa tu conexión e inténtalo de nuevo.';

  @override
  String greetingMorningNamed(String name) {
    return 'Buenos días, $name';
  }

  @override
  String greetingAfternoonNamed(String name) {
    return 'Buenas tardes, $name';
  }

  @override
  String greetingEveningNamed(String name) {
    return 'Buenas noches, $name';
  }

  @override
  String get householdSetupTitle => 'Tu hogar';

  @override
  String get householdSetupSubtitle =>
      'Crea un hogar nuevo o únete al de tu familia con un código de invitación.';

  @override
  String get createHouseholdOption => 'Crear un hogar';

  @override
  String get createHouseholdOptionHint =>
      'Serás titular e invitarás a los demás.';

  @override
  String get joinHouseholdOption => 'Unirme con un código';

  @override
  String get joinHouseholdOptionHint =>
      'Alguien de tu hogar te comparte un código de 8 caracteres.';

  @override
  String get createHouseholdTitle => 'Nuevo hogar';

  @override
  String get createHouseholdSubtitle =>
      'Podrás cambiar estos datos más adelante.';

  @override
  String get householdNameLabel => 'Nombre del hogar';

  @override
  String get householdNameHint => 'Casa de la familia Pérez';

  @override
  String get currencyLabel => 'Moneda';

  @override
  String get timeZoneLabel => 'Zona horaria';

  @override
  String get createHouseholdAction => 'Crear hogar';

  @override
  String get creatingHousehold => 'Creando…';

  @override
  String get joinHouseholdTitle => 'Unirme a un hogar';

  @override
  String get joinHouseholdSubtitle =>
      'Escribe el código que te compartieron. Caduca a los 7 días.';

  @override
  String get invitationCodeLabel => 'Código de invitación';

  @override
  String get joinHouseholdAction => 'Unirme';

  @override
  String get joining => 'Uniéndome…';

  @override
  String get errorHouseholdNameRequired => 'Escribe un nombre para el hogar';

  @override
  String errorHouseholdNameTooLong(int max) {
    return 'Máximo $max caracteres';
  }

  @override
  String get errorInvitationCodeFormat => 'El código tiene 8 letras y números';

  @override
  String get householdErrorNetwork =>
      'No hay conexión. Revisa tu internet e inténtalo de nuevo.';

  @override
  String get householdErrorForbidden =>
      'No tienes permiso para hacer esto en este hogar.';

  @override
  String get householdErrorLastOwner =>
      'Eres la única persona titular. Nombra a otra antes de salir o cambiar tu rol.';

  @override
  String get householdErrorInvalidCode =>
      'Ese código no es válido o ya se usó.';

  @override
  String get householdErrorExpiredCode => 'Ese código caducó. Pide uno nuevo.';

  @override
  String get householdErrorAlreadyMember => 'Ya formas parte de ese hogar.';

  @override
  String get householdErrorLimit =>
      'Has alcanzado el límite. Elimina algo antes de crear más.';

  @override
  String get householdErrorInvalidInput =>
      'Revisa los datos e inténtalo de nuevo.';

  @override
  String get householdErrorUnexpected => 'Algo salió mal. Inténtalo de nuevo.';

  @override
  String get roleOwner => 'Titular';

  @override
  String get roleAdmin => 'Admin';

  @override
  String get roleMember => 'Integrante';

  @override
  String get youSuffix => '(tú)';

  @override
  String get memberNoName => 'Sin nombre';

  @override
  String get membersSection => 'Integrantes';

  @override
  String get householdDetailsSection => 'Hogar';

  @override
  String get editHousehold => 'Editar hogar';

  @override
  String get inviteMember => 'Invitar a alguien';

  @override
  String get invitationsSection => 'Invitaciones pendientes';

  @override
  String get invitationCreatedTitle => 'Comparte este código';

  @override
  String invitationCreatedMessage(String role, String date) {
    return 'Quien lo use entrará como $role. Caduca el $date.';
  }

  @override
  String get copyCode => 'Copiar código';

  @override
  String get codeCopied => 'Código copiado';

  @override
  String get done => 'Listo';

  @override
  String get revokeInvitation => 'Revocar';

  @override
  String invitationExpires(String date) {
    return 'Caduca el $date';
  }

  @override
  String get inviteAsLabel => 'Invitar como';

  @override
  String get makeOwner => 'Hacer titular';

  @override
  String get makeAdmin => 'Hacer admin';

  @override
  String get makeMember => 'Hacer integrante';

  @override
  String get removeFromHousehold => 'Quitar del hogar';

  @override
  String removeMemberConfirmTitle(String name) {
    return '¿Quitar a $name?';
  }

  @override
  String get removeMemberConfirmMessage =>
      'Dejará de ver la información de este hogar.';

  @override
  String get remove => 'Quitar';

  @override
  String get leaveHousehold => 'Salir del hogar';

  @override
  String get leaveHouseholdConfirmTitle => '¿Salir de este hogar?';

  @override
  String get leaveHouseholdConfirmMessage =>
      'Dejarás de ver su información. Podrás volver con una nueva invitación.';

  @override
  String get leave => 'Salir';

  @override
  String get deleteHousehold => 'Eliminar hogar';

  @override
  String get deleteHouseholdConfirmTitle => '¿Eliminar este hogar?';

  @override
  String get deleteHouseholdConfirmMessage =>
      'Se borrará para todas las personas que lo comparten. Esta acción no se puede deshacer.';

  @override
  String get dangerZone => 'Zona sensible';

  @override
  String get switchHousehold => 'Tus hogares';

  @override
  String get manageHousehold => 'Gestionar hogar';

  @override
  String get householdSaved => 'Hogar actualizado.';

  @override
  String get memberYou => 'Tú';

  @override
  String get cleaningTitle => 'Tareas';

  @override
  String get cleaningSummaryTitle => 'Limpieza del hogar';

  @override
  String cleaningPercent(int percent) {
    return '$percent % en orden';
  }

  @override
  String get cleaningDueToday => 'Para hoy';

  @override
  String get cleaningUpcoming => 'Próximas';

  @override
  String get cleaningRooms => 'Habitaciones';

  @override
  String get cleaningAllDone => 'Todo al día. ¡Buen trabajo!';

  @override
  String get cleaningEmptyTitle => 'Empieza por una habitación';

  @override
  String get cleaningEmptyMessage =>
      'Crea las habitaciones de tu hogar y añade tareas con la frecuencia que necesiten.';

  @override
  String get addRoom => 'Nueva habitación';

  @override
  String get addTask => 'Nueva tarea';

  @override
  String get add => 'Añadir';

  @override
  String get editRoom => 'Editar habitación';

  @override
  String get deleteRoom => 'Eliminar habitación';

  @override
  String deleteRoomConfirmTitle(String name) {
    return '¿Eliminar $name?';
  }

  @override
  String get deleteRoomConfirmMessage =>
      'Se borrarán también sus tareas y su historial.';

  @override
  String get roomNameLabel => 'Nombre de la habitación';

  @override
  String get roomIconLabel => 'Tipo';

  @override
  String get editTask => 'Editar tarea';

  @override
  String get deleteTask => 'Eliminar tarea';

  @override
  String get taskNameLabel => 'Tarea';

  @override
  String get taskNameHint => 'Aspirar la alfombra';

  @override
  String get taskRoomLabel => 'Habitación';

  @override
  String get taskFrequencyLabel => 'Frecuencia';

  @override
  String get taskEffortLabel => 'Esfuerzo';

  @override
  String get effortLight => 'Ligero';

  @override
  String get effortMedium => 'Medio';

  @override
  String get effortHeavy => 'Pesado';

  @override
  String get taskAssigneeLabel => 'Responsable';

  @override
  String get assigneeNobody => 'Cualquiera';

  @override
  String get taskRotateLabel => 'Rotar entre integrantes';

  @override
  String get taskRotateHint => 'Al completarla pasa a la siguiente persona.';

  @override
  String get errorNameRequired2 => 'Escribe un nombre';

  @override
  String get frequencyDaily => 'Cada día';

  @override
  String get frequencyWeekly => 'Cada semana';

  @override
  String get frequencyBiweekly => 'Cada 2 semanas';

  @override
  String get frequencyMonthly => 'Cada mes';

  @override
  String get frequencyQuarterly => 'Cada 3 meses';

  @override
  String frequencyEveryDays(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'Cada $days días',
      one: 'Cada día',
    );
    return '$_temp0';
  }

  @override
  String get levelFresh => 'Al día';

  @override
  String get levelSoon => 'Pronto';

  @override
  String get levelDue => 'Toca hoy';

  @override
  String get levelOverdue => 'Atrasada';

  @override
  String get completeTask => 'Marcar como hecha';

  @override
  String taskCompleted(String name) {
    return '«$name» hecha';
  }

  @override
  String get undo => 'Deshacer';

  @override
  String get cleaningHistory => 'Historial';

  @override
  String get historyEmpty => 'Aún no hay tareas completadas.';

  @override
  String completedBy(String name, String date) {
    return '$name · $date';
  }

  @override
  String get cleaningError =>
      'No pudimos guardar el cambio. Inténtalo de nuevo.';

  @override
  String get roomKitchenType => 'Cocina';

  @override
  String get roomBathroomType => 'Baño';

  @override
  String get roomLivingType => 'Sala';

  @override
  String get roomBedroomType => 'Dormitorio';

  @override
  String get roomLaundryType => 'Lavandería';

  @override
  String get roomGardenType => 'Jardín';

  @override
  String get roomOfficeType => 'Oficina';

  @override
  String get roomGarageType => 'Garaje';

  @override
  String get roomKidsType => 'Infantil';

  @override
  String get roomPetsType => 'Mascotas';

  @override
  String get roomOtherType => 'Otra';

  @override
  String roomTaskCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count tareas',
      one: '1 tarea',
      zero: 'Sin tareas',
    );
    return '$_temp0';
  }

  @override
  String get shoppingTitle => 'Compras';

  @override
  String shoppingPending(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count productos pendientes',
      one: '1 producto pendiente',
      zero: 'Nada pendiente',
    );
    return '$_temp0';
  }

  @override
  String shoppingEstimate(String amount) {
    return 'Estimado: $amount';
  }

  @override
  String get shoppingEstimateUnknown => 'Añade precios para estimar el coste';

  @override
  String get shoppingAddHint => 'Añadir producto…';

  @override
  String get shoppingAddAction => 'Añadir producto';

  @override
  String get shoppingFrequent => 'Frecuentes';

  @override
  String shoppingInCart(int count) {
    return 'En el carrito ($count)';
  }

  @override
  String get shoppingClearChecked => 'Quitar comprados';

  @override
  String get shoppingEmptyTitle => 'Tu lista está vacía';

  @override
  String get shoppingEmptyMessage =>
      'Añade lo que necesitas. Todo el hogar verá los cambios al instante.';

  @override
  String get shoppingNoListTitle => 'Crea tu primera lista';

  @override
  String get shoppingNoListMessage => 'Por ejemplo, Supermercado o Farmacia.';

  @override
  String get newList => 'Nueva lista';

  @override
  String get renameList => 'Renombrar lista';

  @override
  String get deleteList => 'Eliminar lista';

  @override
  String deleteListConfirmTitle(String name) {
    return '¿Eliminar «$name»?';
  }

  @override
  String get deleteListConfirmMessage => 'Se borrarán todos sus productos.';

  @override
  String get listNameLabel => 'Nombre de la lista';

  @override
  String get listNameDefault => 'Supermercado';

  @override
  String get listOptions => 'Opciones de la lista';

  @override
  String get editItem => 'Editar producto';

  @override
  String get deleteItem => 'Eliminar producto';

  @override
  String get itemNameLabel => 'Producto';

  @override
  String get itemQuantityLabel => 'Cantidad';

  @override
  String get itemUnitLabel => 'Unidad';

  @override
  String itemPriceLabel(String currency) {
    return 'Precio estimado ($currency)';
  }

  @override
  String get itemNoteLabel => 'Nota';

  @override
  String get itemAisleLabel => 'Pasillo';

  @override
  String get errorPriceInvalid => 'Escribe un importe válido';

  @override
  String get errorQuantityInvalid => 'Escribe una cantidad mayor que 0';

  @override
  String get checkItem => 'Marcar como comprado';

  @override
  String get uncheckItem => 'Devolver a la lista';

  @override
  String get shoppingError =>
      'No pudimos guardar el cambio. Inténtalo de nuevo.';

  @override
  String get loyaltyCards => 'Tarjetas de fidelidad';

  @override
  String get loyaltyEmpty =>
      'Guarda aquí las tarjetas de tus tiendas para tenerlas a mano.';

  @override
  String get addLoyaltyCard => 'Añadir tarjeta';

  @override
  String get storeLabel => 'Tienda';

  @override
  String get cardNumberLabel => 'Número de tarjeta';

  @override
  String get holderLabel => 'Titular (opcional)';

  @override
  String get cardCopied => 'Número copiado';

  @override
  String get deleteCard => 'Eliminar tarjeta';

  @override
  String get aisleProduce => 'Frutas y verduras';

  @override
  String get aisleBakery => 'Panadería';

  @override
  String get aisleDairy => 'Lácteos y huevos';

  @override
  String get aisleMeat => 'Carnes y pescados';

  @override
  String get aislePantry => 'Despensa';

  @override
  String get aisleFrozen => 'Congelados';

  @override
  String get aisleDrinks => 'Bebidas';

  @override
  String get aisleCleaning => 'Limpieza';

  @override
  String get aislePersonal => 'Cuidado personal';

  @override
  String get aisleBaby => 'Bebé';

  @override
  String get aislePets => 'Mascotas';

  @override
  String get aisleOther => 'Otros';

  @override
  String get financesTitle => 'Finanzas';

  @override
  String get previousMonth => 'Mes anterior';

  @override
  String get nextMonth => 'Mes siguiente';

  @override
  String get income => 'Ingresos';

  @override
  String get expenses => 'Gastos';

  @override
  String get balance => 'Balance';

  @override
  String get financesScopeNote =>
      'Incluye las cuentas compartidas del hogar y tus cuentas personales.';

  @override
  String get budgetsTitle => 'Presupuestos';

  @override
  String get budgetsEmpty =>
      'Define cuánto quieres gastar por categoría este mes.';

  @override
  String budgetUsage(String spent, String budget) {
    return '$spent de $budget';
  }

  @override
  String budgetExceeded(String amount, String category) {
    return 'Te pasaste $amount en $category.';
  }

  @override
  String get spendingByCategory => 'Gasto por categoría';

  @override
  String get noExpensesThisMonth => 'Aún no hay gastos este mes.';

  @override
  String get recentTransactions => 'Movimientos recientes';

  @override
  String get seeAll => 'Ver todo';

  @override
  String get transactionsTitle => 'Movimientos';

  @override
  String get noTransactions => 'Todavía no hay movimientos.';

  @override
  String get accountsTitle => 'Cuentas';

  @override
  String get recurringTitle => 'Gastos recurrentes';

  @override
  String get balancesTitle => 'Saldos entre integrantes';

  @override
  String get addTransaction => 'Nuevo movimiento';

  @override
  String get transactionKindExpense => 'Gasto';

  @override
  String get transactionKindIncome => 'Ingreso';

  @override
  String get transactionKindSettlement => 'Pago entre integrantes';

  @override
  String amountLabel(String currency) {
    return 'Importe ($currency)';
  }

  @override
  String get accountLabel => 'Cuenta';

  @override
  String get categoryLabel => 'Categoría';

  @override
  String get dateLabel => 'Fecha';

  @override
  String get noteLabel => 'Nota (opcional)';

  @override
  String get splitEqually => 'Dividir a partes iguales';

  @override
  String get splitEquallyHint => 'Entre todos los integrantes del hogar.';

  @override
  String get errorAmountInvalid => 'Escribe un importe mayor que 0';

  @override
  String get deleteTransaction => 'Eliminar movimiento';

  @override
  String get financeError =>
      'No pudimos guardar el cambio. Inténtalo de nuevo.';

  @override
  String get financeNoAccountTitle => 'Crea tu primera cuenta';

  @override
  String get financeNoAccountMessage =>
      'Por ejemplo, la cuenta común de la casa o tu tarjeta personal.';

  @override
  String get addAccount => 'Nueva cuenta';

  @override
  String get accountNameLabel => 'Nombre de la cuenta';

  @override
  String get accountKindLabel => 'Tipo';

  @override
  String get accountVisibilityLabel => 'Visibilidad';

  @override
  String get accountShared => 'Compartida';

  @override
  String get accountPersonal => 'Personal';

  @override
  String get accountPersonalHint =>
      'Solo tú verás esta cuenta y sus movimientos.';

  @override
  String get accountSharedHint =>
      'Todo el hogar verá esta cuenta y sus movimientos.';

  @override
  String openingBalanceLabel(String currency) {
    return 'Saldo inicial ($currency)';
  }

  @override
  String get deleteAccount => 'Eliminar cuenta';

  @override
  String deleteAccountConfirmTitle(String name) {
    return '¿Eliminar «$name»?';
  }

  @override
  String get deleteAccountConfirmMessage =>
      'Se borrarán también sus movimientos.';

  @override
  String get accountKindCash => 'Efectivo';

  @override
  String get accountKindBank => 'Banco';

  @override
  String get accountKindCard => 'Tarjeta';

  @override
  String get accountKindSavings => 'Ahorros';

  @override
  String get accountKindOther => 'Otra';

  @override
  String setBudget(String category) {
    return 'Presupuesto de $category';
  }

  @override
  String budgetAmountLabel(String currency) {
    return 'Límite mensual ($currency)';
  }

  @override
  String get removeBudget => 'Quitar presupuesto';

  @override
  String get noBudget => 'Sin presupuesto';

  @override
  String recurringMonthly(String amount) {
    return 'Total mensual: $amount';
  }

  @override
  String get recurringEmpty =>
      'Registra facturas y suscripciones para no olvidarlas.';

  @override
  String get addRecurring => 'Nuevo gasto recurrente';

  @override
  String get recurringNameLabel => 'Concepto';

  @override
  String get frequencyLabel => 'Frecuencia';

  @override
  String get freqWeekly => 'Semanal';

  @override
  String get freqMonthly => 'Mensual';

  @override
  String get freqYearly => 'Anual';

  @override
  String get subscriptionLabel => 'Es una suscripción';

  @override
  String get nextDueLabel => 'Próximo pago';

  @override
  String nextDue(String date) {
    return 'Próximo pago: $date';
  }

  @override
  String get payNow => 'Registrar pago';

  @override
  String get paymentRecorded => 'Pago registrado';

  @override
  String get subscriptionBadge => 'Suscripción';

  @override
  String get balancesEmpty => 'Están a mano: nadie le debe nada a nadie.';

  @override
  String owesYou(String amount) {
    return 'Te debe $amount';
  }

  @override
  String youOwe(String amount) {
    return 'Le debes $amount';
  }

  @override
  String isOwed(String amount) {
    return 'Le deben $amount';
  }

  @override
  String owes(String amount) {
    return 'Debe $amount';
  }

  @override
  String youAreOwed(String amount) {
    return 'Te deben $amount';
  }

  @override
  String youOweTotal(String amount) {
    return 'Debes $amount';
  }

  @override
  String settleSuggestion(String from, String to, String amount) {
    return '$from → $to: $amount';
  }

  @override
  String get suggestedPayments => 'Pagos sugeridos';

  @override
  String get settleUp => 'Registrar pago';

  @override
  String get catGroceries => 'Supermercado';

  @override
  String get catHome => 'Hogar';

  @override
  String get catUtilities => 'Servicios';

  @override
  String get catTransport => 'Transporte';

  @override
  String get catHealth => 'Salud';

  @override
  String get catEducation => 'Educación';

  @override
  String get catRestaurants => 'Restaurantes';

  @override
  String get catLeisure => 'Ocio';

  @override
  String get catShopping => 'Compras';

  @override
  String get catSubscriptions => 'Suscripciones';

  @override
  String get catOtherExpense => 'Otros gastos';

  @override
  String get catSalary => 'Salario';

  @override
  String get catOtherIncome => 'Otros ingresos';

  @override
  String get noCategory => 'Sin categoría';

  @override
  String get calendarTitle => 'Agenda';

  @override
  String get calendarToday => 'Hoy';

  @override
  String get calendarMonthView => 'Mes';

  @override
  String get calendarWeekView => 'Semana';

  @override
  String get previousWeek => 'Semana anterior';

  @override
  String get nextWeek => 'Semana siguiente';

  @override
  String get noEventsDay => 'No hay eventos este día.';

  @override
  String get addEvent => 'Nuevo evento';

  @override
  String get editEvent => 'Editar evento';

  @override
  String get eventTitleLabel => 'Título';

  @override
  String get allDay => 'Todo el día';

  @override
  String get startLabel => 'Empieza';

  @override
  String get endLabel => 'Termina';

  @override
  String get locationLabel => 'Lugar (opcional)';

  @override
  String get recurrenceLabel => 'Se repite';

  @override
  String get recurNone => 'No se repite';

  @override
  String get recurDaily => 'Cada día';

  @override
  String get recurWeekly => 'Cada semana';

  @override
  String get recurMonthly => 'Cada mes';

  @override
  String get recurYearly => 'Cada año';

  @override
  String get reminderLabel => 'Recordatorio';

  @override
  String get reminderNone => 'Sin recordatorio';

  @override
  String get reminderAtTime => 'A la hora';

  @override
  String get reminder15m => '15 min antes';

  @override
  String get reminder1h => '1 hora antes';

  @override
  String get reminder1d => '1 día antes';

  @override
  String get reminderPreparedHint =>
      'Los avisos llegarán cuando se activen las notificaciones.';

  @override
  String get attendeesLabel => 'Quién va';

  @override
  String get attendeesHint => 'Si no eliges a nadie, es para todo el hogar.';

  @override
  String get everyone => 'Todo el hogar';

  @override
  String get eventCatFamily => 'Familia';

  @override
  String get eventCatSchool => 'Colegio';

  @override
  String get eventCatHealth => 'Salud';

  @override
  String get eventCatWork => 'Trabajo';

  @override
  String get eventCatHome => 'Casa';

  @override
  String get eventCatSocial => 'Planes';

  @override
  String get eventCatOther => 'Otro';

  @override
  String get errorEventTitle => 'Escribe un título';

  @override
  String get errorEventEnd => 'La hora de fin debe ser posterior al inicio.';

  @override
  String get deleteEvent => 'Eliminar evento';

  @override
  String deleteEventConfirmTitle(String title) {
    return '¿Eliminar «$title»?';
  }

  @override
  String get deleteEventMessage => 'Esta acción no se puede deshacer.';

  @override
  String get deleteEventRecurringMessage =>
      'Se eliminarán todas sus repeticiones.';

  @override
  String get calendarError =>
      'No pudimos guardar el evento. Inténtalo de nuevo.';

  @override
  String timeZoneNote(String zone) {
    return 'Horas en la zona horaria del hogar ($zone).';
  }

  @override
  String eventCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count eventos',
      one: '1 evento',
      zero: 'Sin eventos',
    );
    return '$_temp0';
  }

  @override
  String daySemantics(String day, String events) {
    return '$day, $events';
  }

  @override
  String timeRange(String start, String end) {
    return '$start – $end';
  }

  @override
  String get recipesTitle => 'Recetas';

  @override
  String get mealPlanTitle => 'Menú semanal';

  @override
  String get addRecipe => 'Nueva receta';

  @override
  String get editRecipe => 'Editar receta';

  @override
  String get recipesEmptyTitle => 'Tu recetario está vacío';

  @override
  String get recipesEmptyMessage =>
      'Guarda las recetas de la familia para planificar el menú.';

  @override
  String get recipeSearch => 'Buscar receta';

  @override
  String get recipeNoResults => 'Ninguna receta coincide.';

  @override
  String get recipeTitleLabel => 'Nombre de la receta';

  @override
  String get recipeDescriptionLabel => 'Descripción (opcional)';

  @override
  String get servingsLabel => 'Raciones';

  @override
  String servingsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count raciones',
      one: '1 ración',
    );
    return '$_temp0';
  }

  @override
  String get prepMinutesLabel => 'Tiempo en minutos (opcional)';

  @override
  String minutesShort(int count) {
    return '$count min';
  }

  @override
  String get ingredientsLabel => 'Ingredientes';

  @override
  String get ingredientsHint =>
      'Uno por línea: «200 g harina», «2 huevos», «sal».';

  @override
  String get stepsLabel => 'Pasos';

  @override
  String get stepsHint => 'Un paso por línea.';

  @override
  String missingCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Faltan $count ingredientes',
      one: 'Falta 1 ingrediente',
      zero: 'Tienes todo',
    );
    return '$_temp0';
  }

  @override
  String get inPantry => 'En la despensa';

  @override
  String get notInPantry => 'Falta';

  @override
  String get addMissingToShopping => 'Añadir lo que falta a la compra';

  @override
  String addedToShopping(String list) {
    return 'Añadido a «$list»';
  }

  @override
  String get noShoppingList => 'Crea primero una lista de compras.';

  @override
  String get deleteRecipe => 'Eliminar receta';

  @override
  String deleteRecipeConfirmTitle(String title) {
    return '¿Eliminar «$title»?';
  }

  @override
  String get deleteRecipeMessage => 'También se quitará del menú.';

  @override
  String get kitchenError =>
      'No pudimos guardar el cambio. Inténtalo de nuevo.';

  @override
  String get decreaseServings => 'Menos raciones';

  @override
  String get increaseServings => 'Más raciones';

  @override
  String get mealBreakfast => 'Desayuno';

  @override
  String get mealLunch => 'Almuerzo';

  @override
  String get mealDinner => 'Cena';

  @override
  String get planEmptySlot => 'Sin planificar';

  @override
  String planMealTitle(String meal, String day) {
    return '$meal · $day';
  }

  @override
  String get planFreeTextLabel => 'O escribe un plato';

  @override
  String get planClear => 'Quitar del menú';

  @override
  String get weekMissingToShopping => 'Añadir lo que falta de la semana';

  @override
  String get weekNothingMissing => 'Tienes todo lo del menú de esta semana.';

  @override
  String get pantryTitle => 'Despensa';

  @override
  String get addPantryItem => 'Añadir a la despensa';

  @override
  String get editPantryItem => 'Editar producto';

  @override
  String get pantryEmptyTitle => 'La despensa está vacía';

  @override
  String get pantryEmptyMessage =>
      'Registra lo que tienes para saber qué falta y qué caduca.';

  @override
  String get pantryNameLabel => 'Producto';

  @override
  String get pantryQuantityLabel => 'Cantidad';

  @override
  String get pantryUnitLabel => 'Unidad (opcional)';

  @override
  String get pantryLocationLabel => 'Dónde está';

  @override
  String get expiresOnLabel => 'Caduca';

  @override
  String get noExpiry => 'Sin fecha';

  @override
  String get clearDate => 'Quitar fecha';

  @override
  String get lowThresholdLabel => 'Avisar cuando queden (opcional)';

  @override
  String get locPantry => 'Despensa';

  @override
  String get locFridge => 'Nevera';

  @override
  String get locFreezer => 'Congelador';

  @override
  String get locOther => 'Otro sitio';

  @override
  String get alertExpired => 'Caducado';

  @override
  String expiresInDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Caduca en $count días',
      one: 'Caduca mañana',
      zero: 'Caduca hoy',
    );
    return '$_temp0';
  }

  @override
  String get alertLow => 'Quedan pocos';

  @override
  String pantryAlertsSummary(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count productos necesitan atención',
      one: '1 producto necesita atención',
    );
    return '$_temp0';
  }

  @override
  String get restockLow => 'Añadir lo que queda poco a la compra';

  @override
  String get increaseQuantity => 'Sumar uno';

  @override
  String get decreaseQuantity => 'Restar uno';

  @override
  String get deletePantryItem => 'Quitar de la despensa';

  @override
  String get pantryErrorQuantity => 'Escribe una cantidad válida';

  @override
  String get maintenanceTitle => 'Mantenimiento';

  @override
  String get maintenanceTabTasks => 'Revisiones';

  @override
  String get maintenanceTabAssets => 'Equipos';

  @override
  String get addMaintenanceTask => 'Nueva revisión';

  @override
  String get editMaintenanceTask => 'Editar revisión';

  @override
  String get deleteMaintenanceTask => 'Eliminar revisión';

  @override
  String deleteMaintenanceTaskConfirm(String title) {
    return '¿Eliminar «$title»?';
  }

  @override
  String get deleteMaintenanceTaskMessage => 'También se borrará su historial.';

  @override
  String get addAsset => 'Nuevo equipo';

  @override
  String get editAsset => 'Editar equipo';

  @override
  String get deleteAsset => 'Eliminar equipo';

  @override
  String deleteAssetConfirm(String name) {
    return '¿Eliminar «$name»?';
  }

  @override
  String get deleteAssetMessage =>
      'También se eliminarán sus revisiones e historial.';

  @override
  String get maintenanceEmptyTasksTitle => 'Sin revisiones programadas';

  @override
  String get maintenanceEmptyTasksMessage =>
      'Anota cambios de filtros, revisiones o garantías para que nada se pase.';

  @override
  String get maintenanceEmptyAssetsTitle => 'Sin equipos registrados';

  @override
  String get maintenanceEmptyAssetsMessage =>
      'Guarda electrodomésticos, vehículos o equipos con su fecha de garantía.';

  @override
  String maintenanceAttentionSummary(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count revisiones necesitan atención',
      one: '1 revisión necesita atención',
    );
    return '$_temp0';
  }

  @override
  String get maintenanceOverdue => 'Vencida';

  @override
  String maintenanceOverdueDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Vencida hace $count días',
      one: 'Vencida hace 1 día',
    );
    return '$_temp0';
  }

  @override
  String maintenanceDueInDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'En $count días',
      one: 'Toca mañana',
      zero: 'Toca hoy',
    );
    return '$_temp0';
  }

  @override
  String get maintenanceDone => 'Completada';

  @override
  String maintenanceNextDue(String date) {
    return 'Próxima: $date';
  }

  @override
  String maintenanceEveryMonths(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Cada $count meses',
      one: 'Cada mes',
    );
    return '$_temp0';
  }

  @override
  String get maintenanceOneTime => 'Una sola vez';

  @override
  String get maintenanceTaskTitleLabel => 'Revisión';

  @override
  String get maintenanceAssetOptionalLabel => 'Equipo (opcional)';

  @override
  String get maintenanceNoAsset => 'Sin equipo';

  @override
  String get maintenanceIntervalLabel => 'Repetir cada (meses, opcional)';

  @override
  String get maintenanceIntervalError => 'Usa entre 1 y 120 meses';

  @override
  String get maintenanceFirstDueLabel => 'Próxima fecha';

  @override
  String get maintenanceNotesLabel => 'Notas (opcional)';

  @override
  String get assetNameLabel => 'Nombre del equipo';

  @override
  String get assetCategoryLabel => 'Categoría';

  @override
  String get assetBrandLabel => 'Marca (opcional)';

  @override
  String get assetModelLabel => 'Modelo (opcional)';

  @override
  String get assetPurchasedLabel => 'Fecha de compra (opcional)';

  @override
  String get assetWarrantyLabel => 'Garantía hasta (opcional)';

  @override
  String get assetWarrantyDateError =>
      'La garantía no puede terminar antes de la compra.';

  @override
  String get assetCatAppliance => 'Electrodoméstico';

  @override
  String get assetCatVehicle => 'Vehículo';

  @override
  String get assetCatElectronics => 'Electrónica';

  @override
  String get assetCatHome => 'Hogar';

  @override
  String get assetCatOther => 'Otro';

  @override
  String get warrantyActive => 'En garantía';

  @override
  String get warrantyExpiringSoon => 'Garantía por vencer';

  @override
  String get warrantyExpired => 'Garantía vencida';

  @override
  String warrantyUntil(String date) {
    return 'Garantía hasta $date';
  }

  @override
  String get logMaintenanceDone => 'Registrar revisión';

  @override
  String get logDoneDateLabel => 'Fecha';

  @override
  String get logDoneCostLabel => 'Coste (opcional)';

  @override
  String get logDoneNoteLabel => 'Nota (opcional)';

  @override
  String get maintenanceLogged => 'Revisión registrada';

  @override
  String get maintenanceHistoryTitle => 'Historial';

  @override
  String get maintenanceHistoryEmpty =>
      'Todavía no hay revisiones registradas.';

  @override
  String maintenanceTotalSpent(String amount) {
    return 'Total gastado: $amount';
  }

  @override
  String get maintenanceDeleteLog => 'Quitar del historial';

  @override
  String get maintenanceError =>
      'No pudimos guardar el cambio. Inténtalo de nuevo.';

  @override
  String get maintenanceCostError => 'Escribe un importe válido';

  @override
  String get documentsTitle => 'Documentos';

  @override
  String get addDocument => 'Nuevo documento';

  @override
  String get editDocument => 'Editar documento';

  @override
  String get deleteDocument => 'Eliminar documento';

  @override
  String deleteDocumentConfirm(String title) {
    return '¿Eliminar «$title»?';
  }

  @override
  String get deleteDocumentMessage => 'Esta acción no se puede deshacer.';

  @override
  String get documentsEmptyTitle => 'Sin documentos guardados';

  @override
  String get documentsEmptyMessage =>
      'Guarda contratos, pólizas o garantías con aviso de caducidad.';

  @override
  String get documentsSearchHint => 'Buscar documento';

  @override
  String get documentsFilterAll => 'Todos';

  @override
  String get documentsFilterShared => 'Del hogar';

  @override
  String get documentsFilterPrivate => 'Privados';

  @override
  String documentsAlertsSummary(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count documentos caducados o por caducar',
      one: '1 documento caducado o por caducar',
    );
    return '$_temp0';
  }

  @override
  String get documentTitleLabel => 'Título';

  @override
  String get documentVisibilityLabel => 'Quién puede verlo';

  @override
  String get documentVisibilityShared => 'Compartido con el hogar';

  @override
  String get documentVisibilityPrivate => 'Solo para mí';

  @override
  String get documentPrivateHint =>
      'Los documentos privados solo los ves tú dentro del hogar.';

  @override
  String get documentCategoryLabel => 'Categoría';

  @override
  String get docCatIdentity => 'Identidad';

  @override
  String get docCatHome => 'Hogar';

  @override
  String get docCatVehicle => 'Vehículo';

  @override
  String get docCatHealth => 'Salud';

  @override
  String get docCatFinance => 'Finanzas';

  @override
  String get docCatWarranty => 'Garantía';

  @override
  String get docCatOther => 'Otro';

  @override
  String get documentExpiresLabel => 'Caduca (opcional)';

  @override
  String get documentNotesLabel => 'Notas (opcional)';

  @override
  String get documentExpired => 'Caducado';

  @override
  String documentExpiringInDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Caduca en $count días',
      one: 'Caduca mañana',
      zero: 'Caduca hoy',
    );
    return '$_temp0';
  }

  @override
  String documentValidUntil(String date) {
    return 'Vigente hasta $date';
  }

  @override
  String get documentAttachmentTitle => 'Archivo adjunto';

  @override
  String documentAttachmentReady(String size) {
    return 'Archivo vinculado ($size). La descarga segura se activará al conectar el almacenamiento privado.';
  }

  @override
  String get documentAttachmentPending =>
      'Sin archivo adjunto. La subida de PDF e imágenes se activará al conectar el almacenamiento privado.';

  @override
  String get documentsError =>
      'No pudimos guardar el cambio. Inténtalo de nuevo.';

  @override
  String get gamificationTitle => 'Carga doméstica y logros';

  @override
  String get gamificationFamilySubtitle =>
      'Puntos semanales, reparto y planta del hogar';

  @override
  String get companionSection => 'Planta del hogar';

  @override
  String get companionStageSeed => 'Semilla';

  @override
  String get companionStageSprout => 'Brote';

  @override
  String get companionStageBloom => 'En flor';

  @override
  String get companionStageFlourish => 'Radiante';

  @override
  String companionWeeklyProgress(int points, int goal) {
    return '$points / $goal pts esta semana';
  }

  @override
  String get editCompanion => 'Personalizar planta';

  @override
  String get companionNameLabel => 'Nombre';

  @override
  String get companionGoalLabel => 'Meta semanal (puntos)';

  @override
  String get companionGoalError => 'Usa entre 20 y 5000 puntos';

  @override
  String get householdLoadSection => 'Reparto de carga doméstica';

  @override
  String householdLoadPoints(int points, int percent) {
    return '$points pts · $percent%';
  }

  @override
  String get achievementsSection => 'Logros del hogar';

  @override
  String streakDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Racha de $count días',
      one: 'Racha de 1 día',
      zero: 'Sin racha',
    );
    return '$_temp0';
  }

  @override
  String get achFirstStep => 'Primer paso';

  @override
  String get achWeekStreak => '3 días seguidos';

  @override
  String get achTeamEffort => 'En equipo';

  @override
  String get achCenturyPoints => '100 puntos';

  @override
  String get achBalancedHome => 'Hogar equilibrado';

  @override
  String get recentActivitySection => 'Actividad reciente';

  @override
  String get recentActivityEmpty => 'Aún no hay puntos registrados.';

  @override
  String get addPoints => 'Registrar puntos';

  @override
  String get pointsSourceLabel => 'Actividad';

  @override
  String get pointsAmountLabel => 'Puntos';

  @override
  String get pointsAmountError => 'Usa entre 1 y 500 puntos';

  @override
  String get pointsNoteLabel => 'Nota (opcional)';

  @override
  String get pointsAdded => 'Puntos registrados';

  @override
  String pointsValue(int points) {
    return '+$points pts';
  }

  @override
  String get sourceCleaning => 'Limpieza';

  @override
  String get sourceShopping => 'Compras';

  @override
  String get sourceMaintenance => 'Mantenimiento';

  @override
  String get sourceCooking => 'Cocina';

  @override
  String get sourceManual => 'Otro';

  @override
  String get deleteActivityPoint => 'Quitar registro';

  @override
  String get gamificationError =>
      'No pudimos guardar el cambio. Inténtalo de nuevo.';

  @override
  String get settingsTitle => 'Configuración';

  @override
  String get settingsGeneralSection => 'Preferencias';

  @override
  String get settingsNotificationsSubtitle =>
      'Recordatorios y horario de silencio';

  @override
  String get settingsHouseholdSection => 'Hogar activo';

  @override
  String get settingsAboutSection => 'Acerca de Vivensia';

  @override
  String get settingsVersionLabel => 'Versión';

  @override
  String get settingsBackendDemo => 'Modo demostración (sin servidor)';

  @override
  String get settingsBackendConnected => 'Conectado al servidor';

  @override
  String get notificationsTitle => 'Notificaciones';

  @override
  String get notificationsPushNotice =>
      'Tus preferencias ya se guardan. Los avisos push se enviarán al conectar el servicio en el servidor.';

  @override
  String get notificationsCategoriesSection => 'Categorías de avisos';

  @override
  String get notifCleaning => 'Tareas de limpieza';

  @override
  String get notifCalendar => 'Eventos de la agenda';

  @override
  String get notifPantry => 'Caducidad de la despensa';

  @override
  String get notifMaintenance => 'Revisiones de mantenimiento';

  @override
  String get notifDocuments => 'Caducidad de documentos';

  @override
  String get quietHoursSection => 'Horario de silencio';

  @override
  String get quietHoursOff => 'Sin silencio';

  @override
  String get quietHoursPreset22 => '22:00 – 08:00';

  @override
  String get quietHoursPreset23 => '23:00 – 07:00';

  @override
  String get settingsSaved => 'Preferencias guardadas';

  @override
  String get settingsError => 'No pudimos guardar las preferencias.';

  @override
  String get assistantTitle => 'Asistente';

  @override
  String get assistantOfflineNotice =>
      'Funciona sin depender de IA. Cuando se conecte un proveedor en el servidor, ampliará sus respuestas.';

  @override
  String get assistantWelcome =>
      'Hola. Pregúntame qué necesitas organizar hoy o elige un acceso rápido.';

  @override
  String get assistantInputHint => 'Escribe tu consulta del hogar';

  @override
  String get assistantSend => 'Enviar';

  @override
  String get assistantQuickToday => 'Resumen de hoy';

  @override
  String get assistantQuickShopping => 'Lista de compras';

  @override
  String get assistantQuickCleaning => 'Limpieza';

  @override
  String get assistantQuickKitchen => 'Menú y despensa';

  @override
  String get assistantQuickMaintenance => 'Mantenimiento';

  @override
  String get assistantReplyCleaning =>
      'Puedes revisar las tareas pendientes, quién tiene el turno y marcar lo completado en Tareas.';

  @override
  String get assistantReplyShopping =>
      'Tu lista colaborativa ordena los productos por pasillo y estima el total en Compras.';

  @override
  String get assistantReplyFinances =>
      'Consulta presupuestos mensuales, gastos recurrentes y saldos entre integrantes en Finanzas.';

  @override
  String get assistantReplyCalendar =>
      'Revisa eventos del hogar, asistentes y recordatorios en la pestaña Agenda.';

  @override
  String get assistantReplyKitchen =>
      'Organiza recetas con raciones ajustables, el menú semanal y lo que falta en la despensa.';

  @override
  String get assistantReplyMaintenance =>
      'Vigila revisiones vencidas, próximas fechas y garantías de equipos en Mantenimiento.';

  @override
  String get assistantReplyDocuments =>
      'Consulta tus documentos compartidos y privados con avisos de caducidad en Documentos.';

  @override
  String get assistantReplyGeneral =>
      'Vivensia reúne tareas, compras, finanzas, agenda, cocina, mantenimiento y documentos. Usa un acceso rápido o pregúntame por cualquier módulo.';

  @override
  String assistantOpenAction(String module) {
    return 'Abrir $module';
  }

  @override
  String get automationsTitle => 'Automatizaciones';

  @override
  String get automationsSubtitle => 'Conexiones automáticas entre módulos';

  @override
  String get automationsRulesSection => 'Reglas activas';

  @override
  String get automationsRunsSection => 'Actividad automática reciente';

  @override
  String get automationsRunsEmpty =>
      'Todavía no se ha ejecutado ninguna automatización.';

  @override
  String get ruleCleaningToPointsTitle => 'Limpieza → Puntos';

  @override
  String get ruleCleaningToPointsDesc =>
      'Al completar una tarea de limpieza se suman puntos al hogar (10–30 pts).';

  @override
  String get ruleMaintenanceToPointsTitle => 'Mantenimiento → Puntos';

  @override
  String get ruleMaintenanceToPointsDesc =>
      'Al registrar una revisión completada se suman 20 puntos.';

  @override
  String get ruleMaintenanceToCalendarTitle => 'Mantenimiento → Agenda';

  @override
  String get ruleMaintenanceToCalendarDesc =>
      'Al crear una revisión nueva se añade su fecha a la Agenda.';

  @override
  String get rulePantryLowToShoppingTitle => 'Despensa baja → Compras';

  @override
  String get rulePantryLowToShoppingDesc =>
      'Envía lo que queda por debajo del mínimo a tu lista activa.';

  @override
  String get automationsRestockNow => 'Reponer despensa ahora';

  @override
  String get automationsRestockNothing =>
      'No hay productos por debajo del mínimo.';

  @override
  String get automationsError => 'No pudimos actualizar la automatización.';

  @override
  String get orContinueWith => 'o continúa con';

  @override
  String get continueWithGoogle => 'Continuar con Google';
}
