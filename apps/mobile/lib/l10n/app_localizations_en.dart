// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appName => 'Vivensia';

  @override
  String get tagline => 'Organize less. Live more.';

  @override
  String get routeNotFoundTitle => 'We couldn\'t find this page';

  @override
  String get goHome => 'Go to home';

  @override
  String get openShowcase => 'View design system';

  @override
  String get showcaseTitle => 'Design system';

  @override
  String get showcaseDemoData => 'Sample data';

  @override
  String get themeLabel => 'Theme';

  @override
  String get themeLight => 'Light';

  @override
  String get themeDark => 'Dark';

  @override
  String get themeSystem => 'System';

  @override
  String get sectionColors => 'Colors';

  @override
  String get sectionTypography => 'Typography';

  @override
  String get sectionButtons => 'Buttons';

  @override
  String get sectionInputs => 'Text fields';

  @override
  String get sectionCards => 'Cards';

  @override
  String get sectionBadges => 'Badges';

  @override
  String get sectionSelectors => 'Selectors';

  @override
  String get sectionProgress => 'Progress';

  @override
  String get sectionLists => 'Lists';

  @override
  String get sectionOverlays => 'Dialogs and sheets';

  @override
  String get sectionStates => 'States';

  @override
  String get sectionSkeleton => 'Loading placeholders';

  @override
  String get colorPrimary => 'Primary';

  @override
  String get colorSecondary => 'Secondary';

  @override
  String get colorTertiary => 'Tertiary';

  @override
  String get colorGold => 'Gold';

  @override
  String get colorSuccess => 'Success';

  @override
  String get colorWarning => 'Warning';

  @override
  String get colorError => 'Error';

  @override
  String get colorInfo => 'Info';

  @override
  String get buttonPrimary => 'Primary action';

  @override
  String get buttonSecondary => 'Secondary';

  @override
  String get buttonTertiary => 'Tertiary';

  @override
  String get buttonLoading => 'Saving…';

  @override
  String get buttonDisabled => 'Unavailable';

  @override
  String get fieldEmailLabel => 'Email';

  @override
  String get fieldEmailHint => 'name@example.com';

  @override
  String get fieldEmailHelper => 'We\'ll use it to sign in';

  @override
  String get fieldEmailError => 'Enter a valid email';

  @override
  String get fieldPasswordLabel => 'Password';

  @override
  String get showPassword => 'Show password';

  @override
  String get hidePassword => 'Hide password';

  @override
  String get demoCleaningTitle => 'Cleaning';

  @override
  String demoPendingTasks(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count pending tasks',
      one: '1 pending task',
      zero: 'No pending tasks',
    );
    return '$_temp0';
  }

  @override
  String get demoBudgetTitle => 'Monthly budget';

  @override
  String demoPercentUsed(int percent) {
    return '$percent% used';
  }

  @override
  String get demoShoppingTitle => 'Shopping';

  @override
  String demoProducts(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count items',
      one: '1 item',
      zero: 'No items',
    );
    return '$_temp0';
  }

  @override
  String get badgeDone => 'Done';

  @override
  String get badgeDueSoon => 'Due soon';

  @override
  String get badgeOverdue => 'Overdue';

  @override
  String get badgeNew => 'New';

  @override
  String get badgeAchievement => 'Achievement';

  @override
  String get badgeShared => 'Shared';

  @override
  String get badgeInfo => 'Update';

  @override
  String get roomKitchen => 'Kitchen';

  @override
  String get roomBathroom => 'Bathroom';

  @override
  String get roomLivingRoom => 'Living room';

  @override
  String get roomBedroom => 'Bedroom';

  @override
  String get periodDay => 'Day';

  @override
  String get periodWeek => 'Week';

  @override
  String get periodMonth => 'Month';

  @override
  String get openDialog => 'Open dialog';

  @override
  String get openSheet => 'Open bottom sheet';

  @override
  String get dialogDeleteTaskTitle => 'Delete task?';

  @override
  String get dialogDeleteTaskMessage => 'This action can\'t be undone.';

  @override
  String get cancel => 'Cancel';

  @override
  String get delete => 'Delete';

  @override
  String get save => 'Save';

  @override
  String get sheetNewTaskTitle => 'New task';

  @override
  String get sheetTaskNameLabel => 'Task name';

  @override
  String get emptyTasksTitle => 'No tasks yet';

  @override
  String get emptyTasksMessage =>
      'Create your first task to start organizing your home.';

  @override
  String get emptyTasksAction => 'Create task';

  @override
  String get errorGenericTitle => 'Something went wrong';

  @override
  String get errorGenericMessage =>
      'We couldn\'t load the information. Check your connection and try again.';

  @override
  String get retry => 'Try again';

  @override
  String get loading => 'Loading…';

  @override
  String get navHome => 'Home';

  @override
  String get navTasks => 'Tasks';

  @override
  String get navShopping => 'Shopping';

  @override
  String get navAgenda => 'Calendar';

  @override
  String get navMore => 'More';

  @override
  String get greetingMorning => 'Good morning';

  @override
  String get greetingAfternoon => 'Good afternoon';

  @override
  String get greetingEvening => 'Good evening';

  @override
  String get greetingSubtitle => 'Let\'s make today a great day.';

  @override
  String get myHousehold => 'My home';

  @override
  String get demoHouseholdName => 'Sample home';

  @override
  String get householdSwitcherHint => 'Switch home';

  @override
  String get householdSheetTitle => 'Your homes';

  @override
  String get householdSheetMessage =>
      'Soon you\'ll be able to create homes, invite your family and switch between them.';

  @override
  String get notifications => 'Notifications';

  @override
  String get todayEyebrow => 'Your home today';

  @override
  String get todayAllGood => 'Everything under control';

  @override
  String todayAttentionNeeded(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count items for today',
      one: '1 item for today',
    );
    return '$_temp0';
  }

  @override
  String get statTasks => 'Tasks';

  @override
  String get statShopping => 'Shopping';

  @override
  String get statEvents => 'Events';

  @override
  String statSemantics(String label, int count) {
    return '$label: $count';
  }

  @override
  String get organizeYourHome => 'Organize your home';

  @override
  String get moduleCleaning => 'Cleaning';

  @override
  String get moduleFinances => 'Finances';

  @override
  String get moduleShopping => 'Shopping';

  @override
  String get modulePantry => 'Pantry';

  @override
  String get moduleCalendar => 'Calendar';

  @override
  String get moduleRecipes => 'Recipes & meals';

  @override
  String get moduleMaintenance => 'Maintenance';

  @override
  String get moduleDocuments => 'Documents';

  @override
  String get moduleFamily => 'My family';

  @override
  String get moduleAssistant => 'Smart assistant';

  @override
  String get moduleSettings => 'Settings';

  @override
  String get recipesSubtitle => 'Weekly menu';

  @override
  String get documentsSubtitle => 'Your files';

  @override
  String demoUpcomingEvents(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count upcoming events',
      one: '1 upcoming event',
      zero: 'No upcoming events',
    );
    return '$_temp0';
  }

  @override
  String demoUpcomingMaintenance(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count upcoming checks',
      one: '1 upcoming check',
      zero: 'No upcoming checks',
    );
    return '$_temp0';
  }

  @override
  String demoFamilyMembers(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count members',
      one: '1 member',
    );
    return '$_temp0';
  }

  @override
  String get assistantPrompt => 'What do you need to organize today?';

  @override
  String get comingSoon => 'Coming soon';

  @override
  String get comingSoonMessage =>
      'We\'re preparing this section to make organizing your home even easier.';

  @override
  String get tasksPlaceholderTitle => 'Your household tasks will appear here';

  @override
  String get shoppingPlaceholderTitle => 'Your shopping lists will appear here';

  @override
  String get agendaPlaceholderTitle => 'Your household events will appear here';

  @override
  String get moreFeatures => 'Features';

  @override
  String get moreAppearance => 'Appearance';

  @override
  String get moreDevelopment => 'Development';

  @override
  String get welcomeTitle => 'Your home, in harmony';

  @override
  String get welcomeSubtitle =>
      'Cleaning, shopping, finances and family calendar in one place.';

  @override
  String get createAccount => 'Create account';

  @override
  String get haveAccount => 'I already have an account';

  @override
  String get signInTitle => 'Sign in';

  @override
  String get signInSubtitle => 'Good to see you again.';

  @override
  String get signInAction => 'Sign in';

  @override
  String get signingIn => 'Signing in…';

  @override
  String get forgotPasswordLink => 'Forgot your password?';

  @override
  String get noAccountPrompt => 'No account? Create one';

  @override
  String get signUpTitle => 'Create your account';

  @override
  String get signUpSubtitle => 'Start organizing your home in minutes.';

  @override
  String get signUpAction => 'Create account';

  @override
  String get signingUp => 'Creating account…';

  @override
  String get haveAccountPrompt => 'Already have an account? Sign in';

  @override
  String get displayNameLabel => 'Your name';

  @override
  String get displayNameHelper =>
      'This is how your family will see you in Vivensia.';

  @override
  String passwordRulesHelper(int min) {
    return 'At least $min characters, with letters and numbers.';
  }

  @override
  String get confirmEmailTitle => 'Check your email';

  @override
  String get confirmEmailMessage =>
      'If the address is correct, we sent you a link to confirm your account. Then you can sign in.';

  @override
  String get backToSignIn => 'Back to sign in';

  @override
  String get forgotPasswordTitle => 'Reset your password';

  @override
  String get forgotPasswordSubtitle =>
      'We\'ll send you a link to create a new one.';

  @override
  String get sendResetLink => 'Send link';

  @override
  String get sendingResetLink => 'Sending…';

  @override
  String get resetLinkSentMessage =>
      'If an account exists for that email, you\'ll receive a link in a few minutes.';

  @override
  String get errorEmailRequired => 'Enter your email';

  @override
  String get errorEmailInvalid => 'Enter a valid email';

  @override
  String get errorPasswordRequired => 'Enter your password';

  @override
  String errorPasswordTooShort(int min) {
    return 'Must be at least $min characters';
  }

  @override
  String get errorPasswordNeedsLetter => 'Must include at least one letter';

  @override
  String get errorPasswordNeedsDigit => 'Must include at least one number';

  @override
  String get errorNameRequired => 'Enter your name';

  @override
  String errorNameTooLong(int max) {
    return 'Maximum $max characters';
  }

  @override
  String get authErrorInvalidCredentials => 'Incorrect email or password.';

  @override
  String get authErrorEmailNotConfirmed =>
      'Confirm your email with the link we sent before signing in.';

  @override
  String get authErrorEmailInUse =>
      'An account with that email already exists. Sign in or reset your password.';

  @override
  String get authErrorWeakPassword =>
      'That password is too weak. Try a longer one.';

  @override
  String get authErrorInvalidEmail => 'Check the email address.';

  @override
  String get authErrorRateLimited =>
      'Too many attempts. Wait a few minutes and try again.';

  @override
  String get authErrorSignupDisabled => 'Sign-up isn\'t available right now.';

  @override
  String get authErrorNetwork =>
      'No connection. Check your internet and try again.';

  @override
  String get authErrorUnexpected => 'Something went wrong. Please try again.';

  @override
  String get moreAccount => 'Account';

  @override
  String get signOut => 'Sign out';

  @override
  String get signOutConfirmTitle => 'Sign out?';

  @override
  String get signOutConfirmMessage =>
      'You can sign back in with your email and password.';

  @override
  String get demoModeTitle => 'Demo mode';

  @override
  String get demoModeMessage =>
      'No server configured: the app shows sample data and doesn\'t require an account.';

  @override
  String get onboardingTitle => 'What should we call you?';

  @override
  String get onboardingSubtitle =>
      'Your name will appear on the tasks and lists you share with your home.';

  @override
  String get languageLabel => 'Language';

  @override
  String get languageSpanish => 'Español';

  @override
  String get languageEnglish => 'English';

  @override
  String get continueAction => 'Continue';

  @override
  String get savingProfile => 'Saving…';

  @override
  String get profileTitle => 'My profile';

  @override
  String get saveChanges => 'Save changes';

  @override
  String get profileSaved => 'Profile updated.';

  @override
  String get profileSaveError =>
      'We couldn\'t save your changes. Check your connection and try again.';

  @override
  String greetingMorningNamed(String name) {
    return 'Good morning, $name';
  }

  @override
  String greetingAfternoonNamed(String name) {
    return 'Good afternoon, $name';
  }

  @override
  String greetingEveningNamed(String name) {
    return 'Good evening, $name';
  }

  @override
  String get householdSetupTitle => 'Your home';

  @override
  String get householdSetupSubtitle =>
      'Create a new home or join your family\'s with an invitation code.';

  @override
  String get createHouseholdOption => 'Create a home';

  @override
  String get createHouseholdOptionHint =>
      'You\'ll be the owner and invite the others.';

  @override
  String get joinHouseholdOption => 'Join with a code';

  @override
  String get joinHouseholdOptionHint =>
      'Someone in your home shares an 8-character code with you.';

  @override
  String get createHouseholdTitle => 'New home';

  @override
  String get createHouseholdSubtitle => 'You can change these details later.';

  @override
  String get householdNameLabel => 'Home name';

  @override
  String get householdNameHint => 'The Smith family home';

  @override
  String get currencyLabel => 'Currency';

  @override
  String get timeZoneLabel => 'Time zone';

  @override
  String get createHouseholdAction => 'Create home';

  @override
  String get creatingHousehold => 'Creating…';

  @override
  String get joinHouseholdTitle => 'Join a home';

  @override
  String get joinHouseholdSubtitle =>
      'Enter the code you were given. It expires after 7 days.';

  @override
  String get invitationCodeLabel => 'Invitation code';

  @override
  String get joinHouseholdAction => 'Join';

  @override
  String get joining => 'Joining…';

  @override
  String get errorHouseholdNameRequired => 'Enter a name for the home';

  @override
  String errorHouseholdNameTooLong(int max) {
    return 'Maximum $max characters';
  }

  @override
  String get errorInvitationCodeFormat => 'The code has 8 letters and numbers';

  @override
  String get householdErrorNetwork =>
      'No connection. Check your internet and try again.';

  @override
  String get householdErrorForbidden =>
      'You don\'t have permission to do this in this home.';

  @override
  String get householdErrorLastOwner =>
      'You\'re the only owner. Make someone else an owner before leaving or changing your role.';

  @override
  String get householdErrorInvalidCode =>
      'That code isn\'t valid or was already used.';

  @override
  String get householdErrorExpiredCode =>
      'That code has expired. Ask for a new one.';

  @override
  String get householdErrorAlreadyMember =>
      'You\'re already part of that home.';

  @override
  String get householdErrorLimit =>
      'You\'ve reached the limit. Remove something before creating more.';

  @override
  String get householdErrorInvalidInput => 'Check the details and try again.';

  @override
  String get householdErrorUnexpected =>
      'Something went wrong. Please try again.';

  @override
  String get roleOwner => 'Owner';

  @override
  String get roleAdmin => 'Admin';

  @override
  String get roleMember => 'Member';

  @override
  String get youSuffix => '(you)';

  @override
  String get memberNoName => 'No name';

  @override
  String get membersSection => 'Members';

  @override
  String get householdDetailsSection => 'Home';

  @override
  String get editHousehold => 'Edit home';

  @override
  String get inviteMember => 'Invite someone';

  @override
  String get invitationsSection => 'Pending invitations';

  @override
  String get invitationCreatedTitle => 'Share this code';

  @override
  String invitationCreatedMessage(String role, String date) {
    return 'Whoever uses it will join as $role. It expires on $date.';
  }

  @override
  String get copyCode => 'Copy code';

  @override
  String get codeCopied => 'Code copied';

  @override
  String get done => 'Done';

  @override
  String get revokeInvitation => 'Revoke';

  @override
  String invitationExpires(String date) {
    return 'Expires on $date';
  }

  @override
  String get inviteAsLabel => 'Invite as';

  @override
  String get makeOwner => 'Make owner';

  @override
  String get makeAdmin => 'Make admin';

  @override
  String get makeMember => 'Make member';

  @override
  String get removeFromHousehold => 'Remove from home';

  @override
  String removeMemberConfirmTitle(String name) {
    return 'Remove $name?';
  }

  @override
  String get removeMemberConfirmMessage =>
      'They\'ll no longer see this home\'s information.';

  @override
  String get remove => 'Remove';

  @override
  String get leaveHousehold => 'Leave home';

  @override
  String get leaveHouseholdConfirmTitle => 'Leave this home?';

  @override
  String get leaveHouseholdConfirmMessage =>
      'You\'ll stop seeing its information. You can come back with a new invitation.';

  @override
  String get leave => 'Leave';

  @override
  String get deleteHousehold => 'Delete home';

  @override
  String get deleteHouseholdConfirmTitle => 'Delete this home?';

  @override
  String get deleteHouseholdConfirmMessage =>
      'It will be deleted for everyone who shares it. This can\'t be undone.';

  @override
  String get dangerZone => 'Danger zone';

  @override
  String get switchHousehold => 'Your homes';

  @override
  String get manageHousehold => 'Manage home';

  @override
  String get householdSaved => 'Home updated.';

  @override
  String get memberYou => 'You';

  @override
  String get cleaningTitle => 'Tasks';

  @override
  String get cleaningSummaryTitle => 'Home cleanliness';

  @override
  String cleaningPercent(int percent) {
    return '$percent% in order';
  }

  @override
  String get cleaningDueToday => 'Due today';

  @override
  String get cleaningUpcoming => 'Upcoming';

  @override
  String get cleaningRooms => 'Rooms';

  @override
  String get cleaningAllDone => 'All caught up. Nice work!';

  @override
  String get cleaningEmptyTitle => 'Start with a room';

  @override
  String get cleaningEmptyMessage =>
      'Create your home\'s rooms and add tasks with the frequency they need.';

  @override
  String get addRoom => 'New room';

  @override
  String get addTask => 'New task';

  @override
  String get add => 'Add';

  @override
  String get editRoom => 'Edit room';

  @override
  String get deleteRoom => 'Delete room';

  @override
  String deleteRoomConfirmTitle(String name) {
    return 'Delete $name?';
  }

  @override
  String get deleteRoomConfirmMessage =>
      'Its tasks and history will be deleted too.';

  @override
  String get roomNameLabel => 'Room name';

  @override
  String get roomIconLabel => 'Type';

  @override
  String get editTask => 'Edit task';

  @override
  String get deleteTask => 'Delete task';

  @override
  String get taskNameLabel => 'Task';

  @override
  String get taskNameHint => 'Vacuum the rug';

  @override
  String get taskRoomLabel => 'Room';

  @override
  String get taskFrequencyLabel => 'Frequency';

  @override
  String get taskEffortLabel => 'Effort';

  @override
  String get effortLight => 'Light';

  @override
  String get effortMedium => 'Medium';

  @override
  String get effortHeavy => 'Heavy';

  @override
  String get taskAssigneeLabel => 'Assignee';

  @override
  String get assigneeNobody => 'Anyone';

  @override
  String get taskRotateLabel => 'Rotate among members';

  @override
  String get taskRotateHint => 'When done, it moves to the next person.';

  @override
  String get errorNameRequired2 => 'Enter a name';

  @override
  String get frequencyDaily => 'Every day';

  @override
  String get frequencyWeekly => 'Every week';

  @override
  String get frequencyBiweekly => 'Every 2 weeks';

  @override
  String get frequencyMonthly => 'Every month';

  @override
  String get frequencyQuarterly => 'Every 3 months';

  @override
  String frequencyEveryDays(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'Every $days days',
      one: 'Every day',
    );
    return '$_temp0';
  }

  @override
  String get levelFresh => 'Fresh';

  @override
  String get levelSoon => 'Soon';

  @override
  String get levelDue => 'Due';

  @override
  String get levelOverdue => 'Overdue';

  @override
  String get completeTask => 'Mark as done';

  @override
  String taskCompleted(String name) {
    return '“$name” done';
  }

  @override
  String get undo => 'Undo';

  @override
  String get cleaningHistory => 'History';

  @override
  String get historyEmpty => 'No completed tasks yet.';

  @override
  String completedBy(String name, String date) {
    return '$name · $date';
  }

  @override
  String get cleaningError => 'We couldn\'t save the change. Please try again.';

  @override
  String get roomKitchenType => 'Kitchen';

  @override
  String get roomBathroomType => 'Bathroom';

  @override
  String get roomLivingType => 'Living room';

  @override
  String get roomBedroomType => 'Bedroom';

  @override
  String get roomLaundryType => 'Laundry';

  @override
  String get roomGardenType => 'Garden';

  @override
  String get roomOfficeType => 'Office';

  @override
  String get roomGarageType => 'Garage';

  @override
  String get roomKidsType => 'Kids';

  @override
  String get roomPetsType => 'Pets';

  @override
  String get roomOtherType => 'Other';

  @override
  String roomTaskCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count tasks',
      one: '1 task',
      zero: 'No tasks',
    );
    return '$_temp0';
  }

  @override
  String get shoppingTitle => 'Shopping';

  @override
  String shoppingPending(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count items pending',
      one: '1 item pending',
      zero: 'Nothing pending',
    );
    return '$_temp0';
  }

  @override
  String shoppingEstimate(String amount) {
    return 'Estimated: $amount';
  }

  @override
  String get shoppingEstimateUnknown => 'Add prices to estimate the cost';

  @override
  String get shoppingAddHint => 'Add an item…';

  @override
  String get shoppingAddAction => 'Add item';

  @override
  String get shoppingFrequent => 'Frequent';

  @override
  String shoppingInCart(int count) {
    return 'In the cart ($count)';
  }

  @override
  String get shoppingClearChecked => 'Remove bought items';

  @override
  String get shoppingEmptyTitle => 'Your list is empty';

  @override
  String get shoppingEmptyMessage =>
      'Add what you need. Everyone at home sees changes instantly.';

  @override
  String get shoppingNoListTitle => 'Create your first list';

  @override
  String get shoppingNoListMessage => 'For example, Supermarket or Pharmacy.';

  @override
  String get newList => 'New list';

  @override
  String get renameList => 'Rename list';

  @override
  String get deleteList => 'Delete list';

  @override
  String deleteListConfirmTitle(String name) {
    return 'Delete “$name”?';
  }

  @override
  String get deleteListConfirmMessage => 'All its items will be deleted.';

  @override
  String get listNameLabel => 'List name';

  @override
  String get listNameDefault => 'Supermarket';

  @override
  String get listOptions => 'List options';

  @override
  String get editItem => 'Edit item';

  @override
  String get deleteItem => 'Delete item';

  @override
  String get itemNameLabel => 'Item';

  @override
  String get itemQuantityLabel => 'Quantity';

  @override
  String get itemUnitLabel => 'Unit';

  @override
  String itemPriceLabel(String currency) {
    return 'Estimated price ($currency)';
  }

  @override
  String get itemNoteLabel => 'Note';

  @override
  String get itemAisleLabel => 'Aisle';

  @override
  String get errorPriceInvalid => 'Enter a valid amount';

  @override
  String get errorQuantityInvalid => 'Enter a quantity above 0';

  @override
  String get checkItem => 'Mark as bought';

  @override
  String get uncheckItem => 'Move back to list';

  @override
  String get shoppingError => 'We couldn\'t save the change. Please try again.';

  @override
  String get loyaltyCards => 'Loyalty cards';

  @override
  String get loyaltyEmpty =>
      'Keep your store cards here so they\'re always at hand.';

  @override
  String get addLoyaltyCard => 'Add card';

  @override
  String get storeLabel => 'Store';

  @override
  String get cardNumberLabel => 'Card number';

  @override
  String get holderLabel => 'Holder (optional)';

  @override
  String get cardCopied => 'Number copied';

  @override
  String get deleteCard => 'Delete card';

  @override
  String get aisleProduce => 'Produce';

  @override
  String get aisleBakery => 'Bakery';

  @override
  String get aisleDairy => 'Dairy & eggs';

  @override
  String get aisleMeat => 'Meat & fish';

  @override
  String get aislePantry => 'Pantry';

  @override
  String get aisleFrozen => 'Frozen';

  @override
  String get aisleDrinks => 'Drinks';

  @override
  String get aisleCleaning => 'Cleaning';

  @override
  String get aislePersonal => 'Personal care';

  @override
  String get aisleBaby => 'Baby';

  @override
  String get aislePets => 'Pets';

  @override
  String get aisleOther => 'Other';

  @override
  String get financesTitle => 'Finances';

  @override
  String get previousMonth => 'Previous month';

  @override
  String get nextMonth => 'Next month';

  @override
  String get income => 'Income';

  @override
  String get expenses => 'Expenses';

  @override
  String get balance => 'Balance';

  @override
  String get financesScopeNote =>
      'Includes the home\'s shared accounts and your personal accounts.';

  @override
  String get budgetsTitle => 'Budgets';

  @override
  String get budgetsEmpty =>
      'Set how much you want to spend per category this month.';

  @override
  String budgetUsage(String spent, String budget) {
    return '$spent of $budget';
  }

  @override
  String budgetExceeded(String amount, String category) {
    return 'You\'re $amount over on $category.';
  }

  @override
  String get spendingByCategory => 'Spending by category';

  @override
  String get noExpensesThisMonth => 'No expenses this month yet.';

  @override
  String get recentTransactions => 'Recent transactions';

  @override
  String get seeAll => 'See all';

  @override
  String get transactionsTitle => 'Transactions';

  @override
  String get noTransactions => 'No transactions yet.';

  @override
  String get accountsTitle => 'Accounts';

  @override
  String get recurringTitle => 'Recurring expenses';

  @override
  String get balancesTitle => 'Balances between members';

  @override
  String get addTransaction => 'New transaction';

  @override
  String get transactionKindExpense => 'Expense';

  @override
  String get transactionKindIncome => 'Income';

  @override
  String get transactionKindSettlement => 'Payment between members';

  @override
  String amountLabel(String currency) {
    return 'Amount ($currency)';
  }

  @override
  String get accountLabel => 'Account';

  @override
  String get categoryLabel => 'Category';

  @override
  String get dateLabel => 'Date';

  @override
  String get noteLabel => 'Note (optional)';

  @override
  String get splitEqually => 'Split equally';

  @override
  String get splitEquallyHint => 'Among all members of the home.';

  @override
  String get errorAmountInvalid => 'Enter an amount above 0';

  @override
  String get deleteTransaction => 'Delete transaction';

  @override
  String get financeError => 'We couldn\'t save the change. Please try again.';

  @override
  String get financeNoAccountTitle => 'Create your first account';

  @override
  String get financeNoAccountMessage =>
      'For example, the home\'s common account or your personal card.';

  @override
  String get addAccount => 'New account';

  @override
  String get accountNameLabel => 'Account name';

  @override
  String get accountKindLabel => 'Type';

  @override
  String get accountVisibilityLabel => 'Visibility';

  @override
  String get accountShared => 'Shared';

  @override
  String get accountPersonal => 'Personal';

  @override
  String get accountPersonalHint =>
      'Only you will see this account and its transactions.';

  @override
  String get accountSharedHint =>
      'Everyone at home will see this account and its transactions.';

  @override
  String openingBalanceLabel(String currency) {
    return 'Opening balance ($currency)';
  }

  @override
  String get deleteAccount => 'Delete account';

  @override
  String deleteAccountConfirmTitle(String name) {
    return 'Delete “$name”?';
  }

  @override
  String get deleteAccountConfirmMessage =>
      'Its transactions will be deleted too.';

  @override
  String get accountKindCash => 'Cash';

  @override
  String get accountKindBank => 'Bank';

  @override
  String get accountKindCard => 'Card';

  @override
  String get accountKindSavings => 'Savings';

  @override
  String get accountKindOther => 'Other';

  @override
  String setBudget(String category) {
    return '$category budget';
  }

  @override
  String budgetAmountLabel(String currency) {
    return 'Monthly limit ($currency)';
  }

  @override
  String get removeBudget => 'Remove budget';

  @override
  String get noBudget => 'No budget';

  @override
  String recurringMonthly(String amount) {
    return 'Monthly total: $amount';
  }

  @override
  String get recurringEmpty =>
      'Track bills and subscriptions so you never forget them.';

  @override
  String get addRecurring => 'New recurring expense';

  @override
  String get recurringNameLabel => 'Name';

  @override
  String get frequencyLabel => 'Frequency';

  @override
  String get freqWeekly => 'Weekly';

  @override
  String get freqMonthly => 'Monthly';

  @override
  String get freqYearly => 'Yearly';

  @override
  String get subscriptionLabel => 'It\'s a subscription';

  @override
  String get nextDueLabel => 'Next payment';

  @override
  String nextDue(String date) {
    return 'Next payment: $date';
  }

  @override
  String get payNow => 'Record payment';

  @override
  String get paymentRecorded => 'Payment recorded';

  @override
  String get subscriptionBadge => 'Subscription';

  @override
  String get balancesEmpty => 'All square: nobody owes anything.';

  @override
  String owesYou(String amount) {
    return 'Owes you $amount';
  }

  @override
  String youOwe(String amount) {
    return 'You owe $amount';
  }

  @override
  String isOwed(String amount) {
    return 'Is owed $amount';
  }

  @override
  String owes(String amount) {
    return 'Owes $amount';
  }

  @override
  String youAreOwed(String amount) {
    return 'You are owed $amount';
  }

  @override
  String youOweTotal(String amount) {
    return 'You owe $amount in total';
  }

  @override
  String settleSuggestion(String from, String to, String amount) {
    return '$from → $to: $amount';
  }

  @override
  String get suggestedPayments => 'Suggested payments';

  @override
  String get settleUp => 'Record payment';

  @override
  String get catGroceries => 'Groceries';

  @override
  String get catHome => 'Home';

  @override
  String get catUtilities => 'Utilities';

  @override
  String get catTransport => 'Transport';

  @override
  String get catHealth => 'Health';

  @override
  String get catEducation => 'Education';

  @override
  String get catRestaurants => 'Restaurants';

  @override
  String get catLeisure => 'Leisure';

  @override
  String get catShopping => 'Shopping';

  @override
  String get catSubscriptions => 'Subscriptions';

  @override
  String get catOtherExpense => 'Other expenses';

  @override
  String get catSalary => 'Salary';

  @override
  String get catOtherIncome => 'Other income';

  @override
  String get noCategory => 'Uncategorized';

  @override
  String get calendarTitle => 'Calendar';

  @override
  String get calendarToday => 'Today';

  @override
  String get calendarMonthView => 'Month';

  @override
  String get calendarWeekView => 'Week';

  @override
  String get previousWeek => 'Previous week';

  @override
  String get nextWeek => 'Next week';

  @override
  String get noEventsDay => 'No events on this day.';

  @override
  String get addEvent => 'New event';

  @override
  String get editEvent => 'Edit event';

  @override
  String get eventTitleLabel => 'Title';

  @override
  String get allDay => 'All day';

  @override
  String get startLabel => 'Starts';

  @override
  String get endLabel => 'Ends';

  @override
  String get locationLabel => 'Place (optional)';

  @override
  String get recurrenceLabel => 'Repeats';

  @override
  String get recurNone => 'Does not repeat';

  @override
  String get recurDaily => 'Every day';

  @override
  String get recurWeekly => 'Every week';

  @override
  String get recurMonthly => 'Every month';

  @override
  String get recurYearly => 'Every year';

  @override
  String get reminderLabel => 'Reminder';

  @override
  String get reminderNone => 'No reminder';

  @override
  String get reminderAtTime => 'At start time';

  @override
  String get reminder15m => '15 min before';

  @override
  String get reminder1h => '1 hour before';

  @override
  String get reminder1d => '1 day before';

  @override
  String get reminderPreparedHint =>
      'Alerts will arrive once notifications are enabled.';

  @override
  String get attendeesLabel => 'Who\'s going';

  @override
  String get attendeesHint =>
      'If you pick no one, it\'s for the whole household.';

  @override
  String get everyone => 'Whole household';

  @override
  String get eventCatFamily => 'Family';

  @override
  String get eventCatSchool => 'School';

  @override
  String get eventCatHealth => 'Health';

  @override
  String get eventCatWork => 'Work';

  @override
  String get eventCatHome => 'Home';

  @override
  String get eventCatSocial => 'Social';

  @override
  String get eventCatOther => 'Other';

  @override
  String get errorEventTitle => 'Enter a title';

  @override
  String get errorEventEnd => 'The end time must be after the start.';

  @override
  String get deleteEvent => 'Delete event';

  @override
  String deleteEventConfirmTitle(String title) {
    return 'Delete “$title”?';
  }

  @override
  String get deleteEventMessage => 'This can\'t be undone.';

  @override
  String get deleteEventRecurringMessage =>
      'All its repetitions will be deleted.';

  @override
  String get calendarError => 'We couldn\'t save the event. Please try again.';

  @override
  String timeZoneNote(String zone) {
    return 'Times shown in the household time zone ($zone).';
  }

  @override
  String eventCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count events',
      one: '1 event',
      zero: 'No events',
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
  String get recipesTitle => 'Recipes';

  @override
  String get mealPlanTitle => 'Weekly menu';

  @override
  String get addRecipe => 'New recipe';

  @override
  String get editRecipe => 'Edit recipe';

  @override
  String get recipesEmptyTitle => 'Your recipe book is empty';

  @override
  String get recipesEmptyMessage =>
      'Save your family recipes to plan the menu.';

  @override
  String get recipeSearch => 'Search recipes';

  @override
  String get recipeNoResults => 'No recipes match.';

  @override
  String get recipeTitleLabel => 'Recipe name';

  @override
  String get recipeDescriptionLabel => 'Description (optional)';

  @override
  String get servingsLabel => 'Servings';

  @override
  String servingsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count servings',
      one: '1 serving',
    );
    return '$_temp0';
  }

  @override
  String get prepMinutesLabel => 'Time in minutes (optional)';

  @override
  String minutesShort(int count) {
    return '$count min';
  }

  @override
  String get ingredientsLabel => 'Ingredients';

  @override
  String get ingredientsHint =>
      'One per line: “200 g flour”, “2 eggs”, “salt”.';

  @override
  String get stepsLabel => 'Steps';

  @override
  String get stepsHint => 'One step per line.';

  @override
  String missingCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ingredients missing',
      one: '1 ingredient missing',
      zero: 'You have everything',
    );
    return '$_temp0';
  }

  @override
  String get inPantry => 'In the pantry';

  @override
  String get notInPantry => 'Missing';

  @override
  String get addMissingToShopping => 'Add missing items to shopping';

  @override
  String addedToShopping(String list) {
    return 'Added to “$list”';
  }

  @override
  String get noShoppingList => 'Create a shopping list first.';

  @override
  String get deleteRecipe => 'Delete recipe';

  @override
  String deleteRecipeConfirmTitle(String title) {
    return 'Delete “$title”?';
  }

  @override
  String get deleteRecipeMessage => 'It will also be removed from the menu.';

  @override
  String get kitchenError => 'We couldn\'t save the change. Please try again.';

  @override
  String get decreaseServings => 'Fewer servings';

  @override
  String get increaseServings => 'More servings';

  @override
  String get mealBreakfast => 'Breakfast';

  @override
  String get mealLunch => 'Lunch';

  @override
  String get mealDinner => 'Dinner';

  @override
  String get planEmptySlot => 'Not planned';

  @override
  String planMealTitle(String meal, String day) {
    return '$meal · $day';
  }

  @override
  String get planFreeTextLabel => 'Or type a dish';

  @override
  String get planClear => 'Remove from menu';

  @override
  String get weekMissingToShopping => 'Add what\'s missing this week';

  @override
  String get weekNothingMissing => 'You have everything for this week\'s menu.';

  @override
  String get pantryTitle => 'Pantry';

  @override
  String get addPantryItem => 'Add to pantry';

  @override
  String get editPantryItem => 'Edit item';

  @override
  String get pantryEmptyTitle => 'The pantry is empty';

  @override
  String get pantryEmptyMessage =>
      'Track what you have to know what\'s missing and what expires.';

  @override
  String get pantryNameLabel => 'Item';

  @override
  String get pantryQuantityLabel => 'Quantity';

  @override
  String get pantryUnitLabel => 'Unit (optional)';

  @override
  String get pantryLocationLabel => 'Where it is';

  @override
  String get expiresOnLabel => 'Expires';

  @override
  String get noExpiry => 'No date';

  @override
  String get clearDate => 'Clear date';

  @override
  String get lowThresholdLabel => 'Alert when down to (optional)';

  @override
  String get locPantry => 'Pantry';

  @override
  String get locFridge => 'Fridge';

  @override
  String get locFreezer => 'Freezer';

  @override
  String get locOther => 'Elsewhere';

  @override
  String get alertExpired => 'Expired';

  @override
  String expiresInDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Expires in $count days',
      one: 'Expires tomorrow',
      zero: 'Expires today',
    );
    return '$_temp0';
  }

  @override
  String get alertLow => 'Running low';

  @override
  String pantryAlertsSummary(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count items need attention',
      one: '1 item needs attention',
    );
    return '$_temp0';
  }

  @override
  String get restockLow => 'Add low items to shopping';

  @override
  String get increaseQuantity => 'Add one';

  @override
  String get decreaseQuantity => 'Remove one';

  @override
  String get deletePantryItem => 'Remove from pantry';

  @override
  String get pantryErrorQuantity => 'Enter a valid quantity';

  @override
  String get maintenanceTitle => 'Maintenance';

  @override
  String get maintenanceTabTasks => 'Checkups';

  @override
  String get maintenanceTabAssets => 'Assets';

  @override
  String get addMaintenanceTask => 'New checkup';

  @override
  String get editMaintenanceTask => 'Edit checkup';

  @override
  String get deleteMaintenanceTask => 'Delete checkup';

  @override
  String deleteMaintenanceTaskConfirm(String title) {
    return 'Delete “$title”?';
  }

  @override
  String get deleteMaintenanceTaskMessage =>
      'Its history will also be deleted.';

  @override
  String get addAsset => 'New asset';

  @override
  String get editAsset => 'Edit asset';

  @override
  String get deleteAsset => 'Delete asset';

  @override
  String deleteAssetConfirm(String name) {
    return 'Delete “$name”?';
  }

  @override
  String get deleteAssetMessage =>
      'Its checkups and history will also be deleted.';

  @override
  String get maintenanceEmptyTasksTitle => 'No scheduled checkups';

  @override
  String get maintenanceEmptyTasksMessage =>
      'Track filter changes, checkups, and warranties so nothing slips.';

  @override
  String get maintenanceEmptyAssetsTitle => 'No assets yet';

  @override
  String get maintenanceEmptyAssetsMessage =>
      'Save appliances, vehicles, or gear with their warranty date.';

  @override
  String maintenanceAttentionSummary(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count checkups need attention',
      one: '1 checkup needs attention',
    );
    return '$_temp0';
  }

  @override
  String get maintenanceOverdue => 'Overdue';

  @override
  String maintenanceOverdueDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Overdue by $count days',
      one: 'Overdue by 1 day',
    );
    return '$_temp0';
  }

  @override
  String maintenanceDueInDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'In $count days',
      one: 'Due tomorrow',
      zero: 'Due today',
    );
    return '$_temp0';
  }

  @override
  String get maintenanceDone => 'Completed';

  @override
  String maintenanceNextDue(String date) {
    return 'Next: $date';
  }

  @override
  String maintenanceEveryMonths(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Every $count months',
      one: 'Every month',
    );
    return '$_temp0';
  }

  @override
  String get maintenanceOneTime => 'One-time';

  @override
  String get maintenanceTaskTitleLabel => 'Checkup';

  @override
  String get maintenanceAssetOptionalLabel => 'Asset (optional)';

  @override
  String get maintenanceNoAsset => 'No asset';

  @override
  String get maintenanceIntervalLabel => 'Repeat every (months, optional)';

  @override
  String get maintenanceIntervalError => 'Use between 1 and 120 months';

  @override
  String get maintenanceFirstDueLabel => 'Next date';

  @override
  String get maintenanceNotesLabel => 'Notes (optional)';

  @override
  String get assetNameLabel => 'Asset name';

  @override
  String get assetCategoryLabel => 'Category';

  @override
  String get assetBrandLabel => 'Brand (optional)';

  @override
  String get assetModelLabel => 'Model (optional)';

  @override
  String get assetPurchasedLabel => 'Purchase date (optional)';

  @override
  String get assetWarrantyLabel => 'Warranty until (optional)';

  @override
  String get assetWarrantyDateError =>
      'Warranty cannot end before the purchase date.';

  @override
  String get assetCatAppliance => 'Appliance';

  @override
  String get assetCatVehicle => 'Vehicle';

  @override
  String get assetCatElectronics => 'Electronics';

  @override
  String get assetCatHome => 'Home';

  @override
  String get assetCatOther => 'Other';

  @override
  String get warrantyActive => 'Under warranty';

  @override
  String get warrantyExpiringSoon => 'Warranty ending soon';

  @override
  String get warrantyExpired => 'Warranty expired';

  @override
  String warrantyUntil(String date) {
    return 'Warranty until $date';
  }

  @override
  String get logMaintenanceDone => 'Log checkup';

  @override
  String get logDoneDateLabel => 'Date';

  @override
  String get logDoneCostLabel => 'Cost (optional)';

  @override
  String get logDoneNoteLabel => 'Note (optional)';

  @override
  String get maintenanceLogged => 'Checkup logged';

  @override
  String get maintenanceHistoryTitle => 'History';

  @override
  String get maintenanceHistoryEmpty => 'No checkups logged yet.';

  @override
  String maintenanceTotalSpent(String amount) {
    return 'Total spent: $amount';
  }

  @override
  String get maintenanceDeleteLog => 'Remove from history';

  @override
  String get maintenanceError =>
      'We couldn\'t save the change. Please try again.';

  @override
  String get maintenanceCostError => 'Enter a valid amount';

  @override
  String get documentsTitle => 'Documents';

  @override
  String get addDocument => 'New document';

  @override
  String get editDocument => 'Edit document';

  @override
  String get deleteDocument => 'Delete document';

  @override
  String deleteDocumentConfirm(String title) {
    return 'Delete “$title”?';
  }

  @override
  String get deleteDocumentMessage => 'This action cannot be undone.';

  @override
  String get documentsEmptyTitle => 'No documents yet';

  @override
  String get documentsEmptyMessage =>
      'Save contracts, policies, or warranties with expiry reminders.';

  @override
  String get documentsSearchHint => 'Search documents';

  @override
  String get documentsFilterAll => 'All';

  @override
  String get documentsFilterShared => 'Household';

  @override
  String get documentsFilterPrivate => 'Private';

  @override
  String documentsAlertsSummary(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count documents expired or expiring soon',
      one: '1 document expired or expiring soon',
    );
    return '$_temp0';
  }

  @override
  String get documentTitleLabel => 'Title';

  @override
  String get documentVisibilityLabel => 'Who can see it';

  @override
  String get documentVisibilityShared => 'Shared with household';

  @override
  String get documentVisibilityPrivate => 'Only me';

  @override
  String get documentPrivateHint =>
      'Private documents are visible only to you in the household.';

  @override
  String get documentCategoryLabel => 'Category';

  @override
  String get docCatIdentity => 'Identity';

  @override
  String get docCatHome => 'Home';

  @override
  String get docCatVehicle => 'Vehicle';

  @override
  String get docCatHealth => 'Health';

  @override
  String get docCatFinance => 'Finances';

  @override
  String get docCatWarranty => 'Warranty';

  @override
  String get docCatOther => 'Other';

  @override
  String get documentExpiresLabel => 'Expires (optional)';

  @override
  String get documentNotesLabel => 'Notes (optional)';

  @override
  String get documentExpired => 'Expired';

  @override
  String documentExpiringInDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Expires in $count days',
      one: 'Expires tomorrow',
      zero: 'Expires today',
    );
    return '$_temp0';
  }

  @override
  String documentValidUntil(String date) {
    return 'Valid until $date';
  }

  @override
  String get documentAttachmentTitle => 'Attachment';

  @override
  String documentAttachmentReady(String size) {
    return 'File linked ($size). Secure download will be enabled once private storage is connected.';
  }

  @override
  String get documentAttachmentPending =>
      'No file attached. PDF and image uploads will be enabled once private storage is connected.';

  @override
  String get documentsError =>
      'We couldn\'t save the change. Please try again.';

  @override
  String get gamificationTitle => 'Household load & achievements';

  @override
  String get gamificationFamilySubtitle =>
      'Weekly points, fairness and home plant';

  @override
  String get companionSection => 'Home plant';

  @override
  String get companionStageSeed => 'Seed';

  @override
  String get companionStageSprout => 'Sprout';

  @override
  String get companionStageBloom => 'Blooming';

  @override
  String get companionStageFlourish => 'Flourishing';

  @override
  String companionWeeklyProgress(int points, int goal) {
    return '$points / $goal pts this week';
  }

  @override
  String get editCompanion => 'Customize plant';

  @override
  String get companionNameLabel => 'Name';

  @override
  String get companionGoalLabel => 'Weekly goal (points)';

  @override
  String get companionGoalError => 'Use between 20 and 5000 points';

  @override
  String get householdLoadSection => 'Household load share';

  @override
  String householdLoadPoints(int points, int percent) {
    return '$points pts · $percent%';
  }

  @override
  String get achievementsSection => 'Household achievements';

  @override
  String streakDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count-day streak',
      one: '1-day streak',
      zero: 'No streak',
    );
    return '$_temp0';
  }

  @override
  String get achFirstStep => 'First step';

  @override
  String get achWeekStreak => '3-day streak';

  @override
  String get achTeamEffort => 'Team effort';

  @override
  String get achCenturyPoints => '100 points';

  @override
  String get achBalancedHome => 'Balanced home';

  @override
  String get recentActivitySection => 'Recent activity';

  @override
  String get recentActivityEmpty => 'No points logged yet.';

  @override
  String get addPoints => 'Log points';

  @override
  String get pointsSourceLabel => 'Activity';

  @override
  String get pointsAmountLabel => 'Points';

  @override
  String get pointsAmountError => 'Use between 1 and 500 points';

  @override
  String get pointsNoteLabel => 'Note (optional)';

  @override
  String get pointsAdded => 'Points logged';

  @override
  String pointsValue(int points) {
    return '+$points pts';
  }

  @override
  String get sourceCleaning => 'Cleaning';

  @override
  String get sourceShopping => 'Shopping';

  @override
  String get sourceMaintenance => 'Maintenance';

  @override
  String get sourceCooking => 'Cooking';

  @override
  String get sourceManual => 'Other';

  @override
  String get deleteActivityPoint => 'Remove entry';

  @override
  String get gamificationError =>
      'We couldn\'t save the change. Please try again.';

  @override
  String get settingsTitle => 'Settings';

  @override
  String get settingsGeneralSection => 'Preferences';

  @override
  String get settingsNotificationsSubtitle => 'Reminders and quiet hours';

  @override
  String get settingsHouseholdSection => 'Active household';

  @override
  String get settingsAboutSection => 'About Vivensia';

  @override
  String get settingsVersionLabel => 'Version';

  @override
  String get settingsBackendDemo => 'Demo mode (no server)';

  @override
  String get settingsBackendConnected => 'Connected to server';

  @override
  String get notificationsTitle => 'Notifications';

  @override
  String get notificationsPushNotice =>
      'Your preferences are saved. Push alerts will be delivered once the server push service is connected.';

  @override
  String get notificationsCategoriesSection => 'Alert categories';

  @override
  String get notifCleaning => 'Cleaning tasks';

  @override
  String get notifCalendar => 'Calendar events';

  @override
  String get notifPantry => 'Pantry expiry';

  @override
  String get notifMaintenance => 'Maintenance checkups';

  @override
  String get notifDocuments => 'Document expiry';

  @override
  String get quietHoursSection => 'Quiet hours';

  @override
  String get quietHoursOff => 'No quiet hours';

  @override
  String get quietHoursPreset22 => '22:00 – 08:00';

  @override
  String get quietHoursPreset23 => '23:00 – 07:00';

  @override
  String get settingsSaved => 'Preferences saved';

  @override
  String get settingsError => 'We couldn\'t save your preferences.';

  @override
  String get assistantTitle => 'Assistant';

  @override
  String get assistantOfflineNotice =>
      'Works without relying on AI. When a server-side provider is connected, responses will expand.';

  @override
  String get assistantWelcome =>
      'Hi! Ask me what you need to organize today or pick a quick action.';

  @override
  String get assistantInputHint => 'Ask about your home';

  @override
  String get assistantSend => 'Send';

  @override
  String get assistantQuickToday => 'Today\'s overview';

  @override
  String get assistantQuickShopping => 'Shopping list';

  @override
  String get assistantQuickCleaning => 'Cleaning';

  @override
  String get assistantQuickKitchen => 'Menu & pantry';

  @override
  String get assistantQuickMaintenance => 'Maintenance';

  @override
  String get assistantReplyCleaning =>
      'Check due chores, rotation turns, and log completions in Tasks.';

  @override
  String get assistantReplyShopping =>
      'Your shared list groups items by aisle and estimates totals in Shopping.';

  @override
  String get assistantReplyFinances =>
      'Review monthly budgets, recurring expenses, and balances in Finances.';

  @override
  String get assistantReplyCalendar =>
      'Check household events, attendees, and reminders in the Agenda tab.';

  @override
  String get assistantReplyKitchen =>
      'Plan recipes with adjustable servings, weekly menus, and pantry stock.';

  @override
  String get assistantReplyMaintenance =>
      'Track overdue checkups, upcoming dates, and warranties in Maintenance.';

  @override
  String get assistantReplyDocuments =>
      'Access shared and private household documents with expiry alerts in Documents.';

  @override
  String get assistantReplyGeneral =>
      'Vivensia brings together tasks, shopping, finances, agenda, kitchen, maintenance, and documents. Pick a shortcut or ask about any area.';

  @override
  String assistantOpenAction(String module) {
    return 'Open $module';
  }

  @override
  String get automationsTitle => 'Automations';

  @override
  String get automationsSubtitle => 'Cross-module connections';

  @override
  String get automationsRulesSection => 'Active rules';

  @override
  String get automationsRunsSection => 'Recent automated activity';

  @override
  String get automationsRunsEmpty => 'No automations have run yet.';

  @override
  String get ruleCleaningToPointsTitle => 'Cleaning → Points';

  @override
  String get ruleCleaningToPointsDesc =>
      'Completing a cleaning task awards household points (10–30 pts).';

  @override
  String get ruleMaintenanceToPointsTitle => 'Maintenance → Points';

  @override
  String get ruleMaintenanceToPointsDesc =>
      'Logging a completed checkup awards 20 points.';

  @override
  String get ruleMaintenanceToCalendarTitle => 'Maintenance → Agenda';

  @override
  String get ruleMaintenanceToCalendarDesc =>
      'Creating a new checkup adds its due date to Agenda.';

  @override
  String get rulePantryLowToShoppingTitle => 'Low pantry → Shopping';

  @override
  String get rulePantryLowToShoppingDesc =>
      'Sends items below threshold to your active shopping list.';

  @override
  String get automationsRestockNow => 'Restock low pantry now';

  @override
  String get automationsRestockNothing => 'No items below threshold.';

  @override
  String get automationsError => 'We couldn\'t update the automation.';

  @override
  String get orContinueWith => 'or continue with';

  @override
  String get continueWithGoogle => 'Continue with Google';
}
