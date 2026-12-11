///
/// Generated file. Do not edit.
///
// coverage:ignore-file
// ignore_for_file: type=lint, unused_import
// dart format off

import 'package:flutter/widgets.dart';
import 'package:intl/intl.dart';
import 'package:slang/generated.dart';
import 'strings.g.dart';

// Path: <root>
class TranslationsDe extends Translations with BaseTranslations<AppLocale, Translations> {
	/// You can call this constructor and build your own translation instance of this locale.
	/// Constructing via the enum [AppLocale.build] is preferred.
	TranslationsDe({Map<String, Node>? overrides, PluralResolver? cardinalResolver, PluralResolver? ordinalResolver, TranslationMetadata<AppLocale, Translations>? meta})
		: assert(overrides == null, 'Set "translation_overrides: true" in order to enable this feature.'),
		  $meta = meta ?? TranslationMetadata(
		    locale: AppLocale.de,
		    overrides: overrides ?? {},
		    cardinalResolver: cardinalResolver,
		    ordinalResolver: ordinalResolver,
		  ),
		  super(cardinalResolver: cardinalResolver, ordinalResolver: ordinalResolver) {
		super.$meta.setFlatMapFunction($meta.getTranslation); // copy base translations to super.$meta
		$meta.setFlatMapFunction(_flatMapFunction);
	}

	/// Metadata for the translations of <de>.
	@override final TranslationMetadata<AppLocale, Translations> $meta;

	/// Access flat map
	@override dynamic operator[](String key) => $meta.getTranslation(key) ?? super.$meta.getTranslation(key);

	late final TranslationsDe _root = this; // ignore: unused_field

	@override 
	TranslationsDe $copyWith({TranslationMetadata<AppLocale, Translations>? meta}) => TranslationsDe(meta: meta ?? this.$meta);

	// Translations
	@override late final _TranslationsRegistrationGroupEditorDe registration_group_editor = _TranslationsRegistrationGroupEditorDe._(_root);
	@override late final _TranslationsCommonDe common = _TranslationsCommonDe._(_root);
	@override late final _TranslationsNavigationDe navigation = _TranslationsNavigationDe._(_root);
	@override late final _TranslationsWelcomeDe welcome = _TranslationsWelcomeDe._(_root);
	@override late final _TranslationsOnboardingDe onboarding = _TranslationsOnboardingDe._(_root);
	@override late final _TranslationsAuthDe auth = _TranslationsAuthDe._(_root);
	@override late final _TranslationsHomeDe home = _TranslationsHomeDe._(_root);
	@override late final _TranslationsSettingsDe settings = _TranslationsSettingsDe._(_root);
	@override late final _TranslationsCollegesDe colleges = _TranslationsCollegesDe._(_root);
	@override late final _TranslationsTranscriptDe transcript = _TranslationsTranscriptDe._(_root);
	@override late final _TranslationsAcademicProgressDe academic_progress = _TranslationsAcademicProgressDe._(_root);
	@override late final _TranslationsGradesDe grades = _TranslationsGradesDe._(_root);
	@override late final _TranslationsSubjectResultsDe subject_results = _TranslationsSubjectResultsDe._(_root);
	@override late final _TranslationsActionPlanDe action_plan = _TranslationsActionPlanDe._(_root);
	@override late final _TranslationsCoursesDe courses = _TranslationsCoursesDe._(_root);
	@override late final _TranslationsCourseWorkspaceDe course_workspace = _TranslationsCourseWorkspaceDe._(_root);
	@override late final _TranslationsScheduleDe schedule = _TranslationsScheduleDe._(_root);
	@override late final _TranslationsExamScheduleDe exam_schedule = _TranslationsExamScheduleDe._(_root);
	@override late final _TranslationsAttendanceDe attendance = _TranslationsAttendanceDe._(_root);
	@override late final _TranslationsRegistrationDe registration = _TranslationsRegistrationDe._(_root);
	@override late final _TranslationsPaymentDe payment = _TranslationsPaymentDe._(_root);
	@override late final _TranslationsInvoicesDe invoices = _TranslationsInvoicesDe._(_root);
	@override late final _TranslationsNotificationsDe notifications = _TranslationsNotificationsDe._(_root);
	@override late final _TranslationsSupportDe support = _TranslationsSupportDe._(_root);
	@override late final _TranslationsSecurityDe security = _TranslationsSecurityDe._(_root);
	@override late final _TranslationsTutorialsDe tutorials = _TranslationsTutorialsDe._(_root);
	@override late final _TranslationsForumsDe forums = _TranslationsForumsDe._(_root);
	@override late final _TranslationsFeedDe feed = _TranslationsFeedDe._(_root);
	@override late final _TranslationsStaffRatingsDe staff_ratings = _TranslationsStaffRatingsDe._(_root);
	@override late final _TranslationsProfessorDe professor = _TranslationsProfessorDe._(_root);
	@override late final _TranslationsRolesDe roles = _TranslationsRolesDe._(_root);
	@override late final _TranslationsAcademicDe academic = _TranslationsAcademicDe._(_root);
	@override late final _TranslationsEnrollmentDe enrollment = _TranslationsEnrollmentDe._(_root);
	@override late final _TranslationsSharedDe shared = _TranslationsSharedDe._(_root);
	@override late final _TranslationsStudentsDe students = _TranslationsStudentsDe._(_root);
	@override late final _TranslationsExtractedDe extracted = _TranslationsExtractedDe._(_root);
	@override late final _TranslationsMessagingDe messaging = _TranslationsMessagingDe._(_root);
	@override late final _TranslationsGlassUiDe glass_ui = _TranslationsGlassUiDe._(_root);
	@override late final _TranslationsUiDe ui = _TranslationsUiDe._(_root);
	@override late final _TranslationsReferenceCopyDe reference_copy = _TranslationsReferenceCopyDe._(_root);
	@override late final _TranslationsAcademicCatalogDe academic_catalog = _TranslationsAcademicCatalogDe._(_root);
	@override late final _TranslationsResourceErrorsDe resource_errors = _TranslationsResourceErrorsDe._(_root);
	@override late final _TranslationsRegistrationFailuresDe registration_failures = _TranslationsRegistrationFailuresDe._(_root);
	@override late final _TranslationsAccessDe access = _TranslationsAccessDe._(_root);
	@override late final _TranslationsAcademicProjectsDe academic_projects = _TranslationsAcademicProjectsDe._(_root);
	@override late final _TranslationsRegistrationReceiptDe registration_receipt = _TranslationsRegistrationReceiptDe._(_root);
}

// Path: registration_group_editor
class _TranslationsRegistrationGroupEditorDe extends TranslationsRegistrationGroupEditorEn {
	_TranslationsRegistrationGroupEditorDe._(TranslationsDe root) : this._root = root, super.internal(root);

	final TranslationsDe _root; // ignore: unused_field

	// Translations
	@override String get edit_allocations => 'Sitzplatzverteilung bearbeiten';
	@override String get confirm_allocations => 'Diese Sitzplatzverteilung speichern?';
	@override String get allocations_saved => 'Sitzplatzverteilung gespeichert.';
	@override String get capacity_below_occupancy => 'Eine Kapazität liegt unter der Zahl belegter oder reservierter Plätze.';
	@override String get allocations_unavailable => 'Die Sitzplatzverteilung konnte nicht gespeichert werden.';
	@override String get edit_seats_help => 'Legen Sie die Kapazität jeder Sektion fest. Gruppe und Sektionen bleiben getrennt.';
	@override String section({required Object number}) => 'Gruppe ${number}';
	@override String remove_section({required Object number}) => 'Gruppe ${number} entfernen';
	@override String get section_name => 'Name der Untergruppe';
	@override String get section_capacity => 'Plätze der Untergruppe';
	@override String get sections => 'Untergruppen';
	@override String get section_help => 'Fügen Sie die Untergruppen hinzu und verteilen Sie alle verfügbaren Plätze.';
	@override String get add_section => 'Untergruppe hinzufügen';
	@override String get split_evenly => 'Gleichmäßig verteilen';
	@override String allocation({required Object allocated, required Object total}) => 'Verteilte Plätze: ${allocated} von ${total}';
	@override String get confirm => 'Soll die Hauptgruppe mit den angezeigten Untergruppen und Platzzahlen erstellt werden?';
	@override String get created => 'Hauptgruppe erstellt.';
	@override String get issue_groupName => 'Geben Sie einen Gruppennamen mit 1 bis 100 Zeichen ein.';
	@override String get issue_groupCapacity => 'Geben Sie eine positive ganze Zahl für die Plätze der Hauptgruppe ein.';
	@override String get issue_sectionCount => 'Fügen Sie 1 bis 20 Untergruppen hinzu.';
	@override String get issue_sectionName => 'Geben Sie für jede Untergruppe einen Namen mit 1 bis 100 Zeichen ein.';
	@override String get issue_duplicateSection => 'Jede Untergruppe benötigt einen eindeutigen Namen.';
	@override String get issue_sectionCapacity => 'Geben Sie für jede Untergruppe eine positive ganze Platzzahl ein.';
	@override String get issue_capacityTotal => 'Die Platzzahlen der Untergruppen müssen zusammen der Platzzahl der Hauptgruppe entsprechen.';
}

// Path: common
class _TranslationsCommonDe extends TranslationsCommonEn {
	_TranslationsCommonDe._(TranslationsDe root) : this._root = root, super.internal(root);

	final TranslationsDe _root; // ignore: unused_field

	// Translations
	@override String get close => 'Schließen';
	@override String get cancel => 'Abbrechen';
	@override String get confirm => 'Bestätigen';
	@override String get save => 'Speichern';
	@override String get back => 'Zurück';
}

// Path: navigation
class _TranslationsNavigationDe extends TranslationsNavigationEn {
	_TranslationsNavigationDe._(TranslationsDe root) : this._root = root, super.internal(root);

	final TranslationsDe _root; // ignore: unused_field

	// Translations
	@override String get more => 'Mehr';
	@override String get university => 'Universität';
	@override String get feed => 'Feed';
	@override String get messages => 'Nachrichten';
	@override String get courses => 'Kurse';
	@override String get university_academic => 'Akademisches';
	@override String get university_services => 'Dienste';
	@override String get university_operations => 'Betrieb';
	@override String get profile_identity => 'Identität';
	@override String get profile_settings => 'Einstellungen';
	@override String get profile_security => 'Sicherheit';
	@override String get profile_help => 'Hilfe';
	@override String get view_profile => 'Profil';
	@override String get digital_id => 'Digitaler Ausweis';
	@override String get active_sessions => 'Aktive Sitzungen';
	@override String get about => 'Über';
	@override String get app_navigation => 'Hauptnavigation';
	@override String get destination_unavailable => 'Dieser Bereich ist mit Ihrem aktuellen Zugriff nicht verfügbar.';
	@override String get advisor_assignments => 'Zuordnung akademischer Beratender';
	@override String get university_academic_records => 'Akademische Unterlagen';
	@override String get university_finance => 'Finanzen';
	@override String get university_directory => 'Fakultäten und Fachbereiche';
	@override String get university_scheduling => _root.academic.schedule_builder;
	@override String get workspace => 'Mein Bereich';
	@override String get workspaceIntro => 'Ihre Universität, übersichtlich organisiert.';
	@override String get workspaceHint => 'Wählen Sie einen Bereich. Dienste entsprechen Ihren Berechtigungen.';
	@override String get studentSpace => 'Studierendenbereich';
	@override String get teachingSpace => 'Lehrbereich';
	@override String get advisingSpace => 'Studienberatung';
	@override String get administrationSpace => 'Akademische Verwaltung';
	@override String get registrationSpace => 'Studienanmeldung';
	@override String get account => 'Konto';
	@override String get expand => 'Navigation erweitern';
	@override String get collapse => 'Navigation einklappen';
	@override String get quickSearch => 'Seite öffnen';
	@override String get searchHint => 'Seite oder Dienst suchen…';
	@override String get communicationIntro => 'Ein klarer Ort für Austausch.';
	@override String get communicationHint => 'Entdecken Sie die für Ihr Konto verfügbaren Diskussionen und Foren.';
	@override String get forums => 'Universitätsforen';
	@override String get openForums => 'Foren ansehen';
	@override String get overview => 'Übersicht';
	@override String get yourServices => 'Verfügbare Dienste';
	@override String get navigation => 'Hauptnavigation';
	@override String get homeIntro => 'Ein neuer Tag. Neue Möglichkeiten.';
	@override String get homeHint => 'Neuigkeiten aus Ihrer Hochschulgemeinschaft.';
	@override String get noServices => 'Für dieses Konto sind derzeit keine Dienste verfügbar.';
	@override String get backToSection => 'Zurück zum Bereich';
	@override String get appearance => 'Darstellung und Sprache';
	@override String get dean => 'Dekan der Fakultät';
	@override String get departmentHeads => 'Fachbereichsleitungen';
	@override String get expandDashboard => 'Dashboard erweitern';
	@override String get collapseDashboard => 'Dashboard reduzieren';
}

// Path: welcome
class _TranslationsWelcomeDe extends TranslationsWelcomeEn {
	_TranslationsWelcomeDe._(TranslationsDe root) : this._root = root, super.internal(root);

	final TranslationsDe _root; // ignore: unused_field

	// Translations
	@override String get title => 'Willkommen bei Horus';
	@override String get subtitle => 'Erleuchten Sie Ihre Welt mit bedeutungsvollen Verbindungen.';
	@override String get get_started => 'Loslegen';
	@override String get have_account => 'Ich habe bereits ein Konto';
	@override String get student_portal => 'Studentenportal';
	@override String get welcome_to_the_smart_universit => 'Willkommen an der Smart University';
	@override String get i_already_have_an_account => 'Ich habe bereits ein Konto';
}

// Path: onboarding
class _TranslationsOnboardingDe extends TranslationsOnboardingEn {
	_TranslationsOnboardingDe._(TranslationsDe root) : this._root = root, super.internal(root);

	final TranslationsDe _root; // ignore: unused_field

	// Translations
	@override late final _TranslationsOnboardingLanguageDe language = _TranslationsOnboardingLanguageDe._(_root);
	@override late final _TranslationsOnboardingFacultiesDirectoryDe faculties_directory = _TranslationsOnboardingFacultiesDirectoryDe._(_root);
	@override late final _TranslationsOnboardingStyleDe style = _TranslationsOnboardingStyleDe._(_root);
	@override late final _TranslationsOnboardingThemeDe theme = _TranslationsOnboardingThemeDe._(_root);
	@override String get choose_app_style => 'Wählen Sie Ihren App-Stil';
	@override String get premium_frosted_glass_blur_eff => 'Erstklassiger Unschärfeeffekt aus Milchglas';
	@override String get choose_app_theme => 'Wählen Sie Ihr Thema';
	@override String get title => 'Onboarding';
	@override String get you_can_switch_styles_later_in => 'Sie können den Stil später in den Einstellungen ändern';
	@override String get choose_language => 'Wählen Sie Ihre Sprache';
	@override String get you_can_change_this_later_in_s => 'Sie können dies später in den Einstellungen ändern';
	@override String get recommended => 'Empfohlen';
	@override String get high_performance_flat_solid_co => 'Leistungsstarke, flache Volltonfarben';
	@override String get select_the_lighting_that_suits => 'Wählen Sie die Beleuchtung, die am besten zu Ihnen passt';
	@override String get almost_there_just_one_more_ste => 'Fast geschafft! Nur noch ein Schritt.';
	@override String get classic_solid => 'Klassiker';
	@override String get dark_mode => 'Dunkler Modus';
	@override String get light_mode => 'Lichtmodus';
	@override String get modern_glass => 'Modernes Glas';
}

// Path: auth
class _TranslationsAuthDe extends TranslationsAuthEn {
	_TranslationsAuthDe._(TranslationsDe root) : this._root = root, super.internal(root);

	final TranslationsDe _root; // ignore: unused_field

	// Translations
	@override late final _TranslationsAuthSplashDe splash = _TranslationsAuthSplashDe._(_root);
	@override late final _TranslationsAuthGuestRegistrationDe guest_registration = _TranslationsAuthGuestRegistrationDe._(_root);
	@override late final _TranslationsAuthAccessPendingDe access_pending = _TranslationsAuthAccessPendingDe._(_root);
	@override late final _TranslationsAuthLoginDe login = _TranslationsAuthLoginDe._(_root);
	@override late final _TranslationsAuthForgotPasswordDe forgot_password = _TranslationsAuthForgotPasswordDe._(_root);
	@override String get back => 'Zurück';
	@override String get choose_account_recovery_method => 'Wählen Sie die Methode zur Kontowiederherstellung';
	@override late final _TranslationsAuthPasswordPolicyDe password_policy = _TranslationsAuthPasswordPolicyDe._(_root);
	@override late final _TranslationsAuthRecoveryDe recovery = _TranslationsAuthRecoveryDe._(_root);
	@override late final _TranslationsAuthExperienceDe experience = _TranslationsAuthExperienceDe._(_root);
}

// Path: home
class _TranslationsHomeDe extends TranslationsHomeEn {
	_TranslationsHomeDe._(TranslationsDe root) : this._root = root, super.internal(root);

	final TranslationsDe _root; // ignore: unused_field

	// Translations
	@override late final _TranslationsHomeTabsDe tabs = _TranslationsHomeTabsDe._(_root);
	@override String get student => 'Student';
	@override String get colleges => 'Hochschulen';
	@override String get prof => 'Professor';
	@override String get home => 'Heim';
	@override String get student_portal => 'Studentenportal';
	@override String get faculty_portal => 'Fakultätsportal';
	@override String get post_text => 'Text';
	@override String get post_image => 'Bild';
	@override String get post_announcement => 'Ankündigung';
}

// Path: settings
class _TranslationsSettingsDe extends TranslationsSettingsEn {
	_TranslationsSettingsDe._(TranslationsDe root) : this._root = root, super.internal(root);

	final TranslationsDe _root; // ignore: unused_field

	// Translations
	@override String get title => 'Einstellungen';
	@override late final _TranslationsSettingsSectionsDe sections = _TranslationsSettingsSectionsDe._(_root);
	@override late final _TranslationsSettingsTilesDe tiles = _TranslationsSettingsTilesDe._(_root);
	@override late final _TranslationsSettingsMessagesDe messages = _TranslationsSettingsMessagesDe._(_root);
	@override String get about_app => 'Über App';
	@override String get university => 'Horus-Universität';
	@override String get developer => 'Entwickler';
	@override String get horus_university => 'Horus-Universität – Ägypten';
	@override String get backend => 'Backend';
	@override String get platform => 'Plattform';
	@override String get change_password => 'Kennwort ändern';
	@override String get user => 'Benutzer';
	@override String get horus_app_description => 'Horus ist die offizielle Hochschul-App für akademische Dienste und das Campusleben.';
	@override String get password_changed_successfully => 'Passwort erfolgreich geändert';
	@override String get passwords_do_not_match => 'Passwörter stimmen nicht überein';
	@override String get please_fill_all_fields => 'Bitte füllen Sie alle Felder aus';
	@override String get enter_your_new_password => 'Geben Sie unten Ihr neues Passwort ein';
	@override String get new_password => 'Neues Passwort';
	@override String get confirm_password => 'Passwort bestätigen';
	@override String get privacy_policy => 'Datenschutzrichtlinie';
	@override String get last_updated_february_2026 => 'Letzte Aktualisierung: Februar 2026';
	@override String get edit_profile => 'Profil bearbeiten';
	@override String get full_name => 'Vollständiger Name';
	@override String get email => 'E-Mail';
	@override String get update_your_info_and_contact_d => 'Aktualisieren Sie Ihre Informationen und Kontaktdaten';
	@override String get phone => 'Telefon';
	@override String get send_password_recovery_link_to => 'Senden Sie den Link zur Passwortwiederherstellung per E-Mail';
	@override String get change_password_and_security_l => 'Passwort und Sicherheitsstufe ändern';
	@override String get toggle_between_dark_and_light_ => 'Wechseln Sie zwischen dunklem und hellem Modus';
	@override String get current_glass_design => 'Aktuell: Glasdesign';
	@override String get forgot_password => 'Passwort vergessen';
	@override String get role => 'Rolle';
	@override String get switch_style => 'Stil wechseln';
	@override String get bio => 'Bio';
	@override String get current_classic_design => 'Aktuell: Klassisches Design';
	@override String get control_the_types_of_incoming_ => 'Steuern Sie die Arten eingehender Benachrichtigungen';
	@override String get save => 'Speichern';
	@override String get test_notification_successful => 'Testbenachrichtigung erfolgreich gesendet!';
	@override String get send_a_test_notification => 'Senden Sie eine Testbenachrichtigung';
	@override String get battery_saver_mode => 'Batteriesparmodus';
	@override String get help_support_center => 'Hilfe- und Supportcenter';
	@override String get disable_complex_visual_effects => 'Deaktivieren Sie komplexe visuelle Effekte für eine bessere Leistung';
	@override String get version_details_and_developers => 'Versionsdetails und Entwicklerinformationen';
	@override String get contact_us_to_resolve_any_issu => 'Kontaktieren Sie uns, um jedes Problem zu lösen';
	@override String get terms_and_rules_for_data_usage => 'Bedingungen und Regeln für die Datennutzung';
	@override String get kSwitch => 'Schalten';
	@override String get deutsch => 'Deutsch';
	@override String get select_app_language => 'Wählen Sie App-Sprache aus';
	@override String get switch_label => 'Schalten';
	@override String get dynamic_val => 'Dynamisch';
}

// Path: colleges
class _TranslationsCollegesDe extends TranslationsCollegesEn {
	_TranslationsCollegesDe._(TranslationsDe root) : this._root = root, super.internal(root);

	final TranslationsDe _root; // ignore: unused_field

	// Translations
	@override late final _TranslationsCollegesDetailsDe details = _TranslationsCollegesDetailsDe._(_root);
	@override String get applied_health_sciences => 'Fakultät für angewandte Gesundheitswissenschaften';
	@override String get business_administration => 'Fakultät für Betriebswirtschaft';
	@override String get dentistry => 'Fakultät für Zahnmedizin';
	@override String get engineering => 'Fakultät für Ingenieurwissenschaften';
	@override String get fine_arts => 'Fakultät für Bildende Künste';
	@override String get human_medicine => 'Fakultät für Humanmedizin';
	@override String get linguistics => 'Fakultät für Linguistik & Übersetzung';
	@override String get pharmacy => 'Fakultät für Pharmazie';
	@override String get physical_therapy => 'Fakultät für Physiotherapie';
	@override String get ai => 'Fakultät für Künstliche Intelligenz';
	@override late final _TranslationsCollegesDepartmentsDe departments = _TranslationsCollegesDepartmentsDe._(_root);
}

// Path: transcript
class _TranslationsTranscriptDe extends TranslationsTranscriptEn {
	_TranslationsTranscriptDe._(TranslationsDe root) : this._root = root, super.internal(root);

	final TranslationsDe _root; // ignore: unused_field

	// Translations
	@override String get title => 'Akademisches Transkript';
	@override late final _TranslationsTranscriptOverviewDe overview = _TranslationsTranscriptOverviewDe._(_root);
	@override late final _TranslationsTranscriptSemesterDe semester = _TranslationsTranscriptSemesterDe._(_root);
	@override late final _TranslationsTranscriptCourseDe course = _TranslationsTranscriptCourseDe._(_root);
}

// Path: academic_progress
class _TranslationsAcademicProgressDe extends TranslationsAcademicProgressEn {
	_TranslationsAcademicProgressDe._(TranslationsDe root) : this._root = root, super.internal(root);

	final TranslationsDe _root; // ignore: unused_field

	// Translations
	@override String get title => 'Akademischer Fortschritt';
	@override String get completion => 'Abschlussgrad';
	@override String get total_credits => 'Gesamt-Credits';
	@override late final _TranslationsAcademicProgressCategoriesDe categories = _TranslationsAcademicProgressCategoriesDe._(_root);
	@override late final _TranslationsAcademicProgressStatusDe status = _TranslationsAcademicProgressStatusDe._(_root);
}

// Path: grades
class _TranslationsGradesDe extends TranslationsGradesEn {
	_TranslationsGradesDe._(TranslationsDe root) : this._root = root, super.internal(root);

	final TranslationsDe _root; // ignore: unused_field

	// Translations
	@override String get title => 'Semesternoten';
	@override String get grade_point => 'Notenpunkte';
	@override String get letter_grade => 'Notenbuchstabe';
	@override String get gpa => 'Semester-GPA';
	@override String get summary => 'Notenzusammenfassung';
	@override String get cumulative_gpa => 'Kumulierter GPA';
	@override String get credits => 'Credits';
}

// Path: subject_results
class _TranslationsSubjectResultsDe extends TranslationsSubjectResultsEn {
	_TranslationsSubjectResultsDe._(TranslationsDe root) : this._root = root, super.internal(root);

	final TranslationsDe _root; // ignore: unused_field

	// Translations
	@override String get title => 'Fachergebnisse';
	@override String get midterm => 'Zwischenprüfung';
	@override String get kFinal => 'Abschlussprüfung';
	@override String get practical => 'Praktikum';
	@override String get activities => 'Semesteraktivitäten';
	@override String get total => 'Gesamtpunktzahl';
}

// Path: action_plan
class _TranslationsActionPlanDe extends TranslationsActionPlanEn {
	_TranslationsActionPlanDe._(TranslationsDe root) : this._root = root, super.internal(root);

	final TranslationsDe _root; // ignore: unused_field

	// Translations
	@override String get title => 'Grad-Aktionsplan';
	@override String get roadmap => 'Kurs-Roadmap';
	@override String get year_1 => 'Erstes Jahr';
	@override String get year_2 => 'Zweites Jahr';
	@override String get year_3 => 'Drittes Jahr';
	@override String get year_4 => 'Viertes Jahr';
	@override late final _TranslationsActionPlanStatusDe status = _TranslationsActionPlanStatusDe._(_root);
}

// Path: courses
class _TranslationsCoursesDe extends TranslationsCoursesEn {
	_TranslationsCoursesDe._(TranslationsDe root) : this._root = root, super.internal(root);

	final TranslationsDe _root; // ignore: unused_field

	// Translations
	@override String get title => 'Meine Kurse';
	@override String get no_courses_available => 'Derzeit sind keine Kurse verfügbar.';
	@override String get enrolled => 'Eingeschrieben';
	@override String get available => 'Verfügbar';
	@override String get instructor => 'Dozent';
	@override String get schedule => 'Zeitplan';
}

// Path: course_workspace
class _TranslationsCourseWorkspaceDe extends TranslationsCourseWorkspaceEn {
	_TranslationsCourseWorkspaceDe._(TranslationsDe root) : this._root = root, super.internal(root);

	final TranslationsDe _root; // ignore: unused_field

	// Translations
	@override String get course_day => 'Kurstag';
	@override String get scheduled_session => 'Lehrtermin';
	@override String get choose_session => 'Lehrtermin auswählen';
	@override String get message_session_professor => 'Lehrkraft der Sitzung anschreiben';
	@override String get no_sessions => 'Ihnen sind an diesem Datum keine Lehrtermine zugewiesen.';
	@override String get session_time_zone => 'Zeiten in Ortszeit Kairo.';
	@override String get session_not_started => 'Die Anwesenheit kann ab Beginn des Lehrtermins erfasst werden.';
	@override String get overview => 'Übersicht';
	@override String get posts => 'Beiträge und Ankündigungen';
	@override String get materials => 'Kursmaterialien';
	@override String get assignments => 'Aufgaben';
	@override String get attendance => 'Anwesenheit';
	@override String get grades => 'Noten';
	@override String get schedule => 'Kurszeitplan';
	@override String get exams => 'Kursprüfungen';
	@override String get people => 'Personen';
	@override String get groups => 'Gruppen und Abschnitte';
	@override String get not_available => 'Dieser Kursbereich ist in der aktuellen Version nicht verfügbar.';
	@override String get access_denied => 'Der Kurs ist nicht verfügbar oder du hast keinen Zugriff.';
	@override String get no_announcements => 'Es gibt noch keine Kursankündigungen.';
	@override String get no_materials => 'Es gibt noch keine Kursmaterialien.';
	@override String get no_schedule => 'Für dieses Semester sind keine Kurstermine geplant.';
	@override String get no_exams => 'Für dieses Semester sind keine Kursprüfungen geplant.';
	@override String get upload_material => 'Material hochladen';
	@override String get draft_folders => 'Entwurfsordner';
	@override String get new_folder => 'Neuer Ordner';
	@override String get material_audience => 'Zielgruppe';
	@override String get material_audience_course => 'Alle eingeschriebenen Studierenden';
	@override String get material_choose_section => 'Kursabschnitt auswählen';
	@override String get material_choose_group => 'Gruppe auswählen';
	@override String get material_choose_student => 'Studierende Person auswählen';
	@override String get material_recipient_search => 'Berechtigte Empfänger suchen';
	@override String get material_clear_recipient => 'Empfängerauswahl aufheben';
	@override String material_selected_recipients({required Object count}) => 'Ausgewählte Empfänger (${count})';
	@override String get material_no_matching_recipients => 'Keine berechtigten Empfänger gefunden';
	@override String get material_inherited_audience => 'Dieser Ordner übernimmt die Zielgruppe seines übergeordneten Ordners.';
	@override String get material_restore_file => 'Datei wiederherstellen';
	@override String get material_replace_file => 'Datei ersetzen';
	@override String get material_version_history => 'Versionsverlauf';
	@override String get material_file_details => 'Dateidetails';
	@override String get material_file_available => 'Verfügbar seit';
	@override String get material_file_modified => 'Zuletzt geändert';
	@override String get material_file_scope_section => 'Kurssektion';
	@override String get material_file_scope_group => 'Registrierungsgruppe';
	@override String get material_file_scope_student => 'Ausgewählte Studierende';
	@override String get material_file_scope_private => 'Privat für die hochladende Person';
	@override String get material_no_previous_versions => 'Für diese Datei gibt es keine früheren Versionen.';
	@override String get material_replace_help => 'Wählen Sie eine Datei im gleichen Format. Die vorherige Version wird nach der Prüfung ins Archiv verschoben.';
	@override String get material_replace_same_format => 'Wählen Sie eine Ersatzdatei im gleichen Format.';
	@override String get material_replace_video_pending => 'Setze zuerst die andere Videoübertragung in diesem Ordner fort oder verwirf sie.';
	@override String get material_restore_folder => 'Ordner wiederherstellen';
	@override String get material_delete_notice => 'Diese Datei aus den Kursmaterialien und dem Archiv löschen?';
	@override String get material_assign_audience => 'Zielgruppe zuweisen';
	@override String get material_find_folders => 'Materialordner finden';
	@override String get material_show_folder_grid => 'Ordner als Raster anzeigen';
	@override String get material_show_folder_list => 'Ordner als Liste anzeigen';
	@override String get material_find_content => 'Dateien und Ordner finden';
	@override String get material_sort => 'Materialien sortieren';
	@override String get material_filter => 'Nach Dateityp filtern';
	@override String get material_filter_all => 'Alle Dateitypen';
	@override String get material_filter_image => 'Bilder';
	@override String get material_filter_video => 'Videos';
	@override String get material_filter_document => 'Dokumente';
	@override String get material_search_empty => 'Keine passenden Materialien';
	@override String get material_legacy_audience_note => 'Wählen Sie aus, wer die geprüften Dateien in diesem Ordner und seinen Unterordnern lesen darf. Bis dahin bleibt der Ordner privat.';
	@override String get folder_name => 'Ordnername';
	@override String get no_draft_folders => 'Hier sind keine Entwurfsordner vorhanden.';
	@override String get draft_files => 'Entwurfsdateien';
	@override String get no_draft_files => 'Dieser Ordner enthält keine Dateien.';
	@override String get rename_draft => 'Umbenennen';
	@override String get draft_move => 'Verschieben';
	@override String get draft_move_destination => 'Ziel auswählen';
	@override String get draft_move_here => 'Hierher verschieben';
	@override String get draft_copy => 'Kopieren';
	@override String get draft_copy_here => 'Hierher kopieren';
	@override String get draft_copy_folder => 'Ordner kopieren';
	@override String get draft_archive => 'Archiv';
	@override String get draft_select_items => 'Einträge auswählen';
	@override String get draft_cancel_selection => 'Auswahl aufheben';
	@override String get draft_show_archive => 'Archiv anzeigen';
	@override String get draft_show_active => 'Aktive Einträge anzeigen';
	@override String get draft_archive_selected => 'Auswahl archivieren';
	@override String get draft_restore_selected => 'Auswahl wiederherstellen';
	@override String get draft_archive_empty => 'Hier gibt es keine archivierten Einträge.';
	@override String get draft_folder_copy_into_source => 'Wählen Sie ein Ziel außerhalb dieses Ordners.';
	@override String get draft_folder_copy_limit => 'Kopieren Sie höchstens 200 Ordner und 1.000 Dateien gleichzeitig. Wählen Sie einen kleineren Ordner.';
	@override String get draft_move_cycle => 'Ein Ordner kann nicht in sich selbst oder einen seiner Unterordner verschoben werden.';
	@override String get upload_draft_video => 'Videoentwurf hochladen';
	@override String get choose_draft_video => 'MP4-Video auswählen';
	@override String get draft_video_size_error => 'Wähle ein Video mit höchstens 50 MiB aus.';
	@override String get draft_video_format_error => 'Wähle ein gültiges MP4-Video mit H.264-Kodierung aus.';
	@override String get draft_video_discard => 'Upload verwerfen';
	@override String get draft_video_discard_confirm => 'Diesen ausstehenden Video-Upload dauerhaft verwerfen?';
	@override String get draft_video_pause => 'Upload pausieren';
	@override String get draft_video_resume => 'Upload fortsetzen';
	@override String get draft_video_reselect => 'Ursprüngliche MP4-Datei erneut wählen';
	@override String get draft_video_source_changed => 'Diese Datei unterscheidet sich vom ursprünglichen Video. Wähle die ursprüngliche Datei, um den Upload fortzusetzen.';
	@override String get draft_video_verifying => 'Video wird geprüft…';
	@override String get draft_search_files => 'Entwurfsdateien suchen';
	@override String get draft_close_search => 'Suche und Sortierung schließen';
	@override String get draft_clear_search => 'Suche leeren';
	@override String get draft_sort_files => 'Entwürfe sortieren';
	@override String get draft_sort_recent => 'Neueste zuerst';
	@override String get draft_sort_title => 'Titel';
	@override String get draft_search_empty => 'Keine passenden Entwurfsdateien';
	@override String get draft_sort_type => 'Dateityp';
	@override String get draft_sort_size => 'Dateigröße';
	@override String get draft_sort_modified => 'Änderungsdatum';
	@override String get draft_sort_created => 'Erstellungsdatum';
	@override String get draft_folder_search_empty => 'Keine passenden Entwurfsordner';
	@override String get draft_search_folders => 'Entwurfsordner suchen';
	@override String get upload_draft_pdf => 'PDF-Entwurf hochladen';
	@override String get upload_draft_text => 'Textdokument hochladen';
	@override String get choose_draft_text => 'TXT, CSV oder Markdown auswählen';
	@override String get material_batch_upload => 'Mehrere Dateien hochladen';
	@override String get material_batch_choose => 'Bilder, PDFs und Textdateien auswählen';
	@override String get material_batch_unsupported => 'Dieser Dateityp ist für den Mehrfach-Upload nicht verfügbar.';
	@override String get material_batch_uploaded => 'Hochgeladen';
	@override String get material_batch_queued => 'In der Warteschlange';
	@override String get material_batch_stop => 'Nach aktueller Datei anhalten';
	@override String get material_batch_continue => 'Mit verbleibenden Dateien fortfahren';
	@override String get draft_text_format_error => 'Wählen Sie ein gültiges TXT-, CSV- oder Markdown-Dokument in UTF-8 aus.';
	@override String get draft_text_size_error => 'Textdokumente dürfen höchstens 512 KB groß sein.';
	@override String get preview_draft_text => 'Textdokument ansehen';
	@override String get draft_text_preview_truncated => 'Der Anfang des Dokuments wird angezeigt. Laden Sie es herunter, um den Rest zu lesen.';
	@override String get draft_text_preview_empty => 'Diese Vorschau enthält keinen sichtbaren Text.';
	@override String get choose_draft_pdf => 'PDF auswählen';
	@override String get draft_pdf_size_error => 'Wählen Sie eine PDF-Datei mit Inhalt und maximal 5 MB.';
	@override String get draft_pdf_format_error => 'Wählen Sie ein gültiges PDF-Dokument.';
	@override String get upload_draft_image => 'Entwurfsbild hochladen';
	@override String get choose_draft_image => 'PNG, JPEG oder statisches WebP auswählen';
	@override String get draft_image_size_error => 'Wählen Sie ein Bild mit Inhalt und maximal 5 MB.';
	@override String get draft_image_format_error => 'Wählen Sie ein gültiges PNG-, JPEG- oder statisches WebP-Bild aus.';
	@override String get folder_save_failed => 'Der Ordner konnte nicht erstellt werden. Prüfen Sie den Namen und versuchen Sie es erneut.';
	@override String get legacy_scope_notice => 'Diese Verwaltungsansichten verwenden dein Lehrprofil und filtern Datensätze noch nicht nach diesem Kurs.';
	@override String course_enrollment_count({required Object count}) => 'Eingeschriebene Studierende in diesem Kurs (${count})';
	@override String get registered_section => 'Meine registrierte Gruppe und mein Abschnitt';
	@override String get exam_midterm => 'Zwischenprüfung';
	@override String get exam_final => 'Abschlussprüfung';
	@override String get exam_quiz => 'Kurztest';
	@override String get exam_makeup => 'Nachprüfung';
	@override String get exam_unknown => 'Prüfung';
	@override String get no_courses => 'Für dein Konto sind derzeit keine Kurse verfügbar.';
	@override late final _TranslationsCourseWorkspaceS2GradesDe s2_grades = _TranslationsCourseWorkspaceS2GradesDe._(_root);
	@override String get open_material => 'Datei öffnen';
	@override String get preview_image => 'Bildvorschau';
	@override String get preview_pdf => 'PDF-Vorschau';
	@override String get pdf_preview_error => 'Die PDF-Datei konnte nicht geöffnet werden.';
	@override String get pdf_go_to_page => 'Zur Seite wechseln';
	@override String get pdf_search => 'PDF durchsuchen';
	@override String pdf_page_count({required Object current, required Object total}) => 'Seite ${current} von ${total}';
	@override String get pdf_zoom_in => 'Vergrößern';
	@override String get pdf_zoom_out => 'Verkleinern';
	@override String get pdf_fit_page => 'Ganze Seite anzeigen';
	@override String get pdf_fit_width => 'An Breite anpassen';
	@override String get pdf_no_match => 'Keine Treffer in dieser PDF-Datei.';
	@override String get pdf_invalid_input => 'Geben Sie einen gültigen Wert ein.';
	@override String get preview_video => 'Video ansehen';
	@override String get video_volume => 'Videolautstärke';
	@override String get video_exit_fullscreen => 'Vollbild verlassen';
	@override String get download_material => 'Datei herunterladen';
	@override String get file_action_failed => 'Die Datei konnte nicht geöffnet oder heruntergeladen werden. Versuche es erneut.';
}

// Path: schedule
class _TranslationsScheduleDe extends TranslationsScheduleEn {
	_TranslationsScheduleDe._(TranslationsDe root) : this._root = root, super.internal(root);

	final TranslationsDe _root; // ignore: unused_field

	// Translations
	@override String get title => 'Stundenplan';
	@override String get time => 'Zeit';
	@override String get room => 'Raum';
	@override String get monday => 'Montag';
	@override String get tuesday => 'Dienstag';
	@override String get wednesday => 'Mittwoch';
	@override String get thursday => 'Donnerstag';
	@override String get friday => 'Freitag';
	@override String get saturday => 'Samstag';
	@override String get sunday => 'Sonntag';
	@override String get instructor => 'Dozent';
	@override String get doctor => 'Dr.';
	@override String get supervision => 'Betreuung';
	@override String get type_lecture => 'Vorlesung';
	@override String get type_section => 'Übung';
	@override String get status_active => 'Anstehend';
	@override String get status_started => 'Jetzt';
	@override String get status_cancelled => 'Abgesagt';
	@override String get status_online => 'Online';
	@override String get status_substitute => 'Ersatz';
	@override String get morning => 'Vormittag';
	@override String get afternoon => 'Nachmittag';
	@override String get evening => 'Abend';
	@override String get all_periods => 'Alle Zeiträume';
	@override String get floor => 'Etage';
	@override String get direction => 'Richtung';
	@override String get east => 'Osten';
	@override String get west => 'Westen';
	@override String get south => 'Süden';
	@override String get north => 'Norden';
	@override String get no_lectures => 'Keine Vorlesungen gefunden';
	@override String get full_week => 'Ganze Woche';
	@override String get day_cards => 'Tageskarten';
	@override String get empty_day => 'Keine Vorlesungen oder Übungen';
	@override String get daily_title => 'Tagesplan';
	@override String get service_unavailable => 'Der Stundenplan ist derzeit nicht verfügbar. Bitte versuchen Sie es später erneut.';
	@override String get upcoming_exam => 'Nächste Prüfung';
}

// Path: exam_schedule
class _TranslationsExamScheduleDe extends TranslationsExamScheduleEn {
	_TranslationsExamScheduleDe._(TranslationsDe root) : this._root = root, super.internal(root);

	final TranslationsDe _root; // ignore: unused_field

	// Translations
	@override String get title => 'Prüfungsplan';
	@override String get date => 'Datum';
	@override String get duration => 'Dauer';
	@override String get seat => 'Sitznummer';
}

// Path: attendance
class _TranslationsAttendanceDe extends TranslationsAttendanceEn {
	_TranslationsAttendanceDe._(TranslationsDe root) : this._root = root, super.internal(root);

	final TranslationsDe _root; // ignore: unused_field

	// Translations
	@override String get title => 'Anwesenheitsstatistik';
	@override String get page_scope => 'Statistik dieser Seite';
	@override String get present => 'Anwesend';
	@override String get absent => 'Abwesend';
	@override String get late => 'Verspätet';
	@override String get ratio => 'Anwesenheitsquote';
	@override late final _TranslationsAttendanceSubjectsDe subjects = _TranslationsAttendanceSubjectsDe._(_root);
	@override String get excused => 'Entschuldigt';
	@override String get unknown => 'Nicht verfügbar';
}

// Path: registration
class _TranslationsRegistrationDe extends TranslationsRegistrationEn {
	_TranslationsRegistrationDe._(TranslationsDe root) : this._root = root, super.internal(root);

	final TranslationsDe _root; // ignore: unused_field

	// Translations
	@override String get title => 'Kursregistrierung';
	@override String get submit => 'Registrierung absenden';
	@override String get enrolled_credits => 'Eingeschriebene Credits';
	@override String group_label({required Object group}) => 'Gruppe${group}';
	@override String get step2_title => 'Schritt 2: Wählen Sie Unterabschnitt';
	@override String get step1_title => 'Schritt 1: Wählen Sie Hauptgruppe';
	@override String get step1_subtitle => 'Wählen Sie die Hauptgruppe aus, für die Sie sich in diesem Semester anmelden möchten.';
	@override String step2_subtitle({required Object group}) => 'Ausgewählte Gruppe:${group}. Wählen Sie nun Ihren praktischen Teilbereich aus.';
	@override String section_label({required Object section}) => 'Abschnitt${section}';
	@override String get semester => 'Semester';
	@override String get labs_sessions => 'Labore und praktische Sitzungen';
	@override String get review => 'Überprüfen Sie die Auswahl';
	@override String get section => 'Abschnitt';
	@override String get step3_title => 'Schritt 3: Bestätigen Sie die Registrierung';
	@override String get main_cohort => 'Registrierung der Hauptkohorte';
	@override String get group => 'Gruppe';
	@override String get auto_registered => 'Automatisch anzumeldende Kurse:';
	@override String credits_count({required Object credits}) => '${credits}CR';
	@override String get confirm_final => 'Bestätigen Sie die endgültige Registrierung';
	@override String get back_home => 'Zurück nach Hause';
	@override String success_message({required Object group, required Object section}) => 'Sie haben sich erfolgreich für dieses Semester angemeldet.\nGruppe:${group}| Abschnitt:${section}';
	@override String get registration_success => 'Registrierung erfolgreich!';
	@override String get already_registered_title => 'Bereits registriert!';
	@override String error_loading({required Object error}) => 'Fehler:${error}Tippen Sie, um es noch einmal zu versuchen';
}

// Path: payment
class _TranslationsPaymentDe extends TranslationsPaymentEn {
	_TranslationsPaymentDe._(TranslationsDe root) : this._root = root, super.internal(root);

	final TranslationsDe _root; // ignore: unused_field

	// Translations
	@override String get title => 'Studiengebühren';
	@override String get outstanding => 'Offener Betrag';
	@override String get pay_now => 'Jetzt bezahlen';
	@override String get methods => 'Zahlungsmethoden';
	@override String get university_guaranteed => 'Von der Universität garantierte Methoden';
	@override String get bank_transfer => 'Banküberweisung';
	@override String get fawry => 'Fawry / E-Payment';
	@override String get credit_debit => 'Kredit-/Debitkarte';
	@override String currency({required Object amount}) => '${amount}EGP';
}

// Path: invoices
class _TranslationsInvoicesDe extends TranslationsInvoicesEn {
	_TranslationsInvoicesDe._(TranslationsDe root) : this._root = root, super.internal(root);

	final TranslationsDe _root; // ignore: unused_field

	// Translations
	@override String get title => 'Rechnungen';
	@override String get history => 'Zahlungshistorie';
	@override String get unpaid => 'Unbezahlt';
	@override String get paid => 'Bezahlt';
	@override String get date => 'Datum';
	@override String get amount => 'Menge';
	@override String get id => 'Rechnungs-ID';
	@override String get status => 'Status';
}

// Path: notifications
class _TranslationsNotificationsDe extends TranslationsNotificationsEn {
	_TranslationsNotificationsDe._(TranslationsDe root) : this._root = root, super.internal(root);

	final TranslationsDe _root; // ignore: unused_field

	// Translations
	@override String get title => 'Benachrichtigungen';
	@override String get empty => 'Keine neuen Benachrichtigungen';
}

// Path: support
class _TranslationsSupportDe extends TranslationsSupportEn {
	_TranslationsSupportDe._(TranslationsDe root) : this._root = root, super.internal(root);

	final TranslationsDe _root; // ignore: unused_field

	// Translations
	@override String get title => 'Support & Hilfe';
	@override String get contact_us => 'Kontaktieren Sie uns';
}

// Path: security
class _TranslationsSecurityDe extends TranslationsSecurityEn {
	_TranslationsSecurityDe._(TranslationsDe root) : this._root = root, super.internal(root);

	final TranslationsDe _root; // ignore: unused_field

	// Translations
	@override String get title => 'Sicherheit';
	@override String get biometrics => 'Biometrie';
	@override String get sessions => 'Aktive Sitzungen';
}

// Path: tutorials
class _TranslationsTutorialsDe extends TranslationsTutorialsEn {
	_TranslationsTutorialsDe._(TranslationsDe root) : this._root = root, super.internal(root);

	final TranslationsDe _root; // ignore: unused_field

	// Translations
	@override String get title => 'Tutorials & Leitfäden';
}

// Path: forums
class _TranslationsForumsDe extends TranslationsForumsEn {
	_TranslationsForumsDe._(TranslationsDe root) : this._root = root, super.internal(root);

	final TranslationsDe _root; // ignore: unused_field

	// Translations
	@override String get title => 'Foren';
	@override String get no_forums => 'Es sind keine Foren verfügbar.';
}

// Path: feed
class _TranslationsFeedDe extends TranslationsFeedEn {
	_TranslationsFeedDe._(TranslationsDe root) : this._root = root, super.internal(root);

	final TranslationsDe _root; // ignore: unused_field

	// Translations
	@override String get hours_ago => 'Vor Stunden';
	@override String get likes => 'mag';
	@override String get caption_sample => 'Dies ist eine Beispielbeschriftung für einen Beitrag';
	@override String get title => 'Feed';
	@override String get latestUpdates => 'Neueste Beiträge';
	@override String get searchUnavailable => 'Die Beitragssuche ist noch nicht verfügbar';
	@override String get filterUnavailable => 'Feed-Filter sind noch nicht verfügbar';
	@override String get createPost => 'Beitrag erstellen';
	@override String get addImage => 'Bilder hinzufügen';
	@override String get addVideo => 'Video hinzufügen';
	@override String get emptyTitle => 'Noch keine Beiträge';
	@override String get emptyMessage => 'Teile als Erste:r etwas mit der Hochschulgemeinschaft.';
	@override String get officialAnnouncement => 'Offizielle Mitteilung';
	@override String get userFallback => 'Nutzer';
	@override String get collegeFallback => 'Fakultät';
	@override String get showMore => 'Mehr anzeigen';
	@override String get showLess => 'Weniger anzeigen';
	@override String get like => 'Gefällt mir';
	@override String get comment => 'Kommentieren';
	@override String get comments => 'Kommentare';
	@override String commentCount({required Object count}) => 'Kommentare: ${count}';
	@override String get shareUnavailable => 'Teilen ist noch nicht verfügbar';
	@override String get nonAuthorOptionsUnavailable => 'Optionen für diesen Beitrag sind nicht verfügbar.';
	@override String get share => 'Teilen';
	@override String get mediaUnavailable => 'Medien nicht verfügbar';
	@override String get openMedia => 'Medien öffnen';
	@override String get deletePostTitle => 'Beitrag löschen?';
	@override String get deletePostConfirmation => 'Möchtest du diesen Beitrag wirklich löschen?';
	@override String get commentsTitle => 'Kommentare';
	@override String get noComments => 'Noch keine Kommentare';
	@override String get firstComment => 'Schreibe den ersten Kommentar.';
	@override String get addComment => 'Kommentar hinzufügen';
	@override String get submitComment => 'Kommentar senden';
	@override String get shareThoughts => 'Teile Neuigkeiten mit der Hochschulgemeinschaft …';
	@override String get roleRector => 'Rektor:in';
	@override String get roleDean => 'Dekan:in';
	@override String get roleProfessor => 'Professor:in';
	@override String get roleTa => 'Tutor:in';
	@override String get roleStudent => 'Student:in';
	@override String get postingAsAnnouncement => 'Als offizielle Mitteilung veröffentlichen';
	@override String get publicAudience => 'Öffentlich';
	@override String get asCollege => 'Als Fakultät';
	@override String get mention => 'Erwähnen';
	@override String get chooseCollege => 'Fakultät auswählen';
	@override String get department => 'Fachbereich';
	@override String get manualLinkHint => 'Link einfügen';
	@override String get contentHint => 'Teile Neuigkeiten mit der Hochschulgemeinschaft …';
	@override String get addToPost => 'Zum Beitrag hinzufügen';
	@override String get discardPostTitle => 'Beitrag verwerfen?';
	@override String get discardPostMessage => 'Dein Entwurf geht verloren.';
	@override String get discardPostAction => 'Verwerfen';
	@override String get invalidPostLink => 'Gib einen gültigen HTTP- oder HTTPS-Link ein.';
	@override String get postUploadFailed => 'Medien konnten nicht hochgeladen werden. Bitte versuche es erneut.';
	@override String get filterPhotos => 'Fotos';
	@override String get filterVideos => 'Videos';
	@override String get filterLinks => 'Links';
	@override String get postMediaTooLarge => 'Jeder Anhang darf höchstens 15 MB groß sein.';
}

// Path: staff_ratings
class _TranslationsStaffRatingsDe extends TranslationsStaffRatingsEn {
	_TranslationsStaffRatingsDe._(TranslationsDe root) : this._root = root, super.internal(root);

	final TranslationsDe _root; // ignore: unused_field

	// Translations
	@override String experience_prompt({required Object name}) => 'Wie war Ihre Erfahrung mit ${name}?';
	@override String get general_performance => 'Allgemeine Leistung';
	@override String get general_performance_help => 'Lehrstil, Kommunikation und Verfügbarkeit.';
	@override String get curriculum_quality => 'Qualität des Lehrplans';
	@override String get curriculum_quality_help => 'Aktualität, Relevanz und Struktur der Materialien.';
	@override String get optional_comments => 'Optionale Kommentare';
	@override String get comment_hint => 'Weitere Details teilen...';
	@override String rating_value({required Object rating}) => '${rating} von 5';
}

// Path: professor
class _TranslationsProfessorDe extends TranslationsProfessorEn {
	_TranslationsProfessorDe._(TranslationsDe root) : this._root = root, super.internal(root);

	final TranslationsDe _root; // ignore: unused_field

	// Translations
	@override String welcome_back_name({required Object name}) => 'Willkommen zurück,${name}';
	@override String uploaded_files_count({required Object count}) => 'Von${count}hochgeladene Dateien';
	@override String announcement_to({required Object count}) => 'An${count}melden';
	@override String weekly_slots_count({required Object count}) => 'Wöchentliche${count}-Slots';
	@override String get preparing_announcement => 'Ankündigung wird vorbereitet...';
	@override String active_tas_count({required Object count}) => '${count}Aktive TAs';
	@override String total_students_count({required Object count}) => '${count}Gesamtzahl der Studierenden';
	@override String get no_groups => 'Keine Gruppen verfügbar';
	@override String get select_all => 'Wählen Sie „Alle“ aus';
	@override String activating({required Object target}) => 'Aktivieren:${target}';
	@override String action_clicked({required Object action}) => 'Angeklickt:${action}';
	@override String get deselect_all => 'Alle abwählen';
	@override String get add_new_ta => 'Neuen TA hinzufügen';
	@override String selected_count({required Object count}) => '${count}Ausgewählt';
	@override String get no_available_tas => 'Keine verfügbaren TAs';
	@override String added({required Object name}) => 'Hinzugefügt:${name}';
	@override String get no_active_tas => 'Keine aktiven TAs';
	@override String removed({required Object name}) => 'Entfernt:${name}';
	@override String get add => 'Hinzufügen';
	@override String get urgent => 'Dringend';
	@override String get message => 'Nachricht';
	@override String joined({required Object name}) => 'Beigetreten:${name}';
	@override String get downloading => 'Herunterladen...';
	@override String get walk_in => 'Begehbar';
	@override String get join => 'Verbinden';
	@override String get upload => 'Hochladen';
	@override late final _TranslationsProfessorStatsDe stats = _TranslationsProfessorStatsDe._(_root);
	@override late final _TranslationsProfessorQuickActionsDe quick_actions = _TranslationsProfessorQuickActionsDe._(_root);
	@override late final _TranslationsProfessorProfileDe profile = _TranslationsProfessorProfileDe._(_root);
}

// Path: roles
class _TranslationsRolesDe extends TranslationsRolesEn {
	_TranslationsRolesDe._(TranslationsDe root) : this._root = root, super.internal(root);

	final TranslationsDe _root; // ignore: unused_field

	// Translations
	@override late final _TranslationsRolesCategoriesDe categories = _TranslationsRolesCategoriesDe._(_root);
	@override late final _TranslationsRolesNamesDe names = _TranslationsRolesNamesDe._(_root);
	@override late final _TranslationsRolesDescriptionsDe descriptions = _TranslationsRolesDescriptionsDe._(_root);
}

// Path: academic
class _TranslationsAcademicDe extends TranslationsAcademicEn {
	_TranslationsAcademicDe._(TranslationsDe root) : this._root = root, super.internal(root);

	final TranslationsDe _root; // ignore: unused_field

	// Translations
	@override String get academic_progress => 'Akademischer Fortschritt';
	@override String get electives => 'Wahlfächer';
	@override String get courses_title => 'Meine Kurse';
	@override String get university_requirements => 'Anforderungen der Universität';
	@override String get faculty_requirements => 'Anforderungen der Fakultät';
	@override String get major_requirements => 'Hauptanforderungen';
	@override String get remaining => 'Übrig';
	@override String get action_plan_title => 'Abschluss-Aktionsplan';
	@override String get grades_title => 'Noten';
	@override String get completed => 'Vollendet';
	@override String get attendance_title => 'Teilnahme';
	@override String get subject_results_title => 'Betreffergebnisse';
	@override String get schedule_title => 'Zeitplan';
	@override String get schedule_builder => 'Stundenplan bearbeiten';
	@override String get exam_schedule_title => 'Prüfungsplan';
	@override String get tas => 'Lehrassistenten';
	@override String get groups => 'Gruppen';
	@override String get all_students => 'Alle Studenten';
	@override String get office_hours => 'Bürozeiten';
	@override String get no_groups => 'Keine Gruppen';
	@override String get chat => 'Chatten';
	@override String get courses => 'Kurse';
	@override String get inactive => 'Inaktiv';
	@override String get assignments => 'Aufgaben';
	@override String get active => 'Aktiv';
	@override String get add_ta => 'TA hinzufügen';
	@override String get remove_ta => 'TA entfernen';
	@override String get view_all => 'Alle anzeigen';
	@override String get send_message => 'Nachricht senden';
	@override String get feedback => 'Rückmeldung';
	@override String get all => 'Alle';
	@override String get upload_file => 'Datei hochladen';
	@override String get urgent_announcement => 'Dringende Ankündigung';
	@override String get group_label => 'Gruppe';
	@override String get manage_tas => 'Zuweisungen für Lehrassistenzen';
	@override String get section => 'Abschnitt';
	@override String get manage_groups => 'Gruppen verwalten';
	@override String get profile => 'Profil';
	@override String get gpa => 'Notendurchschnitt';
	@override String get grade_summary => 'Notenzusammenfassung';
	@override String get credits => 'Credits';
	@override String get midterm => 'Halbzeit';
	@override String get semester_grades => 'Semesternoten';
	@override String get total => 'Gesamt';
	@override String get practical => 'Praktisch';
	@override String get kFinal => 'Abschlussprüfung';
	@override String get year_1 => 'Jahr 1';
	@override String get year_2 => 'Jahr 2';
	@override String get year_4 => 'Jahr 4';
	@override String get year_3 => 'Jahr 3';
	@override String get enrolled => 'Eingeschrieben';
	@override String get available => 'Verfügbar';
	@override String get instructor => 'Lehrer';
	@override String get schedule_info => 'Zeitplan';
	@override String get time => 'Zeit';
	@override String get room => 'Zimmer';
	@override String get seat => 'Sitz';
	@override String get duration => 'Dauer';
	@override String get exam_date => 'Prüfungsdatum';
	@override String get present => 'Gegenwärtig';
	@override String get absent => 'Abwesend';
	@override String get late => 'Spät';
	@override String get error => 'Fehler';
	@override String get retry => 'Wiederholen';
	@override String get no_data => 'Keine Daten verfügbar';
	@override String get no_reviews_yet => 'Noch keine Bewertungen';
	@override String get ratio => 'Verhältnis';
	@override String get filter => 'Filter';
	@override String get back => 'Zurück';
	@override String get search => 'Suchen';
	@override String get loading => 'Laden...';
	@override String get cancel => 'Stornieren';
	@override String get save => 'Speichern';
	@override String get delete => 'Löschen';
	@override String get edit => 'Bearbeiten';
	@override String get add => 'Hinzufügen';
	@override String get remove => 'Entfernen';
	@override String get send => 'Schicken';
	@override String get academic_journey => 'Akademische Reise';
	@override String get academic_results => 'Akademische Ergebnisse';
	@override String get close => 'Schließen';
	@override String get confirm => 'Bestätigen';
	@override String get academic_standing_excellent => 'Exzellent';
	@override String get across_all_groups => 'Über alle Gruppen hinweg';
	@override String get action_plan => 'Abschluss-Aktionsplan';
	@override String get add_to_calendar => 'Zum Kalender hinzufügen';
	@override String get advanced_learning => 'Fortgeschrittenes Lernen';
	@override String get add_new_ta => 'Neuen TA hinzufügen';
	@override String get added_successfully => 'Erfolgreich hinzugefügt';
	@override String get advanced_mathematics => 'Fortgeschrittene Mathematik';
	@override String get advisor_assignment => 'Berateraufgabe';
	@override String get algorithms => 'Algorithmen';
	@override String get are_you_sure_you_want_to_remov => 'Sind Sie sicher, dass Sie diesen TA entfernen möchten?';
	@override String get artificial_intelligence => 'Künstliche Intelligenz';
	@override String get code_review => 'Codeüberprüfung';
	@override String get clicked => 'Angeklickt';
	@override String get calculus_i => 'Kalkül I';
	@override String get completed_1 => 'Vollendet';
	@override String get completion_rate => 'Abschlussrate';
	@override String get comp_organization => 'Computerorganisation';
	@override String get computer_programming => 'Computerprogrammierung';
	@override String get course_management => 'Kursmanagement';
	@override String get coursework => 'Kursarbeit';
	@override String get confirm_removal => 'Bestätigen Sie das Entfernen';
	@override String get cs402_artificial_intelligence => 'CS402 Künstliche Intelligenz';
	@override String get credits_1 => 'Credits';
	@override String get cs410_computer_vision => 'CS410 Computer Vision';
	@override String get d_mmmm => 'd MMMM';
	@override String get cumulative_gpa => 'Kumulierter GPA';
	@override String get cs405_machine_learning => 'CS405 Maschinelles Lernen';
	@override String get data_structures => 'Datenstrukturen';
	@override String get database_systems => 'Datenbanksysteme';
	@override String get days => 'Tage';
	@override String get deep_learning => 'Tiefes Lernen';
	@override String get english_composition => 'Englische Komposition';
	@override String get ethics_in_it => 'Ethik in der IT';
	@override String get exam_schedule => 'Prüfungsplan';
	@override String get field_internship => 'Feldpraktikum';
	@override String get file_title => 'Dateititel';
	@override String get file_will_be_uploaded_to_cloud => 'Die Datei wird in den Cloud-Speicher hochgeladen';
	@override String get fall_2023 => 'Herbst 2023';
	@override String get final_exam => 'Abschlussprüfung';
	@override String get foundational_skills => 'Grundlegende Fähigkeiten';
	@override String get general_physics => 'Allgemeine Physik';
	@override String get frontend_ui => 'Frontend-Benutzeroberfläche';
	@override String get graduation_mastery => 'Abschluss-Meisterschaft';
	@override String get graduation_progress => 'Abschlussfortschritt';
	@override String get graduation_project => 'Abschlussprojekt';
	@override String get hall_1 => 'Halle 1';
	@override String get hum210_professional_ethics => 'HUM210 Berufsethik';
	@override String get hours => 'Std';
	@override String get hall_4 => 'Halle 4';
	@override String get intro_to_programming => 'Einführung in die Programmierung';
	@override String get intro_to_ai => 'Einführung in die KI';
	@override String get lab_12 => 'Labor 12';
	@override String get lab_final => 'Laborfinale';
	@override String get lecture_hall_2 => 'Hörsaal 2';
	@override String get joined => 'Beigetreten';
	@override String get lecture => 'Vortrag';
	@override String get live_now => 'Lebe jetzt';
	@override String get linear_algebra => 'Lineare Algebra';
	@override String get logic_design => 'Logikdesign';
	@override String get machine_learning => 'Maschinelles Lernen';
	@override String get live => 'Live';
	@override String get mathematics => 'Mathematik';
	@override String get mat301_advanced_calculus => 'MAT301 Erweiterte Berechnung';
	@override String get members => 'Mitglieder';
	@override String get messages => 'Nachrichten';
	@override String get midterm_exam => 'Zwischenprüfung';
	@override String get mins => 'Min';
	@override String get next_exam_in => 'Nächste Prüfung in';
	@override String get network_security => 'Netzwerksicherheit';
	@override String get no_available_tas_currently => 'Derzeit sind keine TAs verfügbar';
	@override String get no_exams_scheduled => 'Für das aktuelle Semester sind keine Prüfungen geplant.';
	@override String get no_tas_assigned_yet => 'Noch keine TAs zugewiesen';
	@override String get performance_distribution => 'Leistungsverteilung';
	@override String get points => 'Punkte';
	@override String get overall_progress => 'Gesamtfortschritt';
	@override String get overall_attendance => 'Gesamtanwesenheit';
	@override String get practical_project => 'Praktisches Projekt';
	@override String get prof_john_doe => 'Prof. John Doe';
	@override String get programming_basics => 'Programmiergrundlagen';
	@override String get progress => 'Fortschritt';
	@override String get quick_actions => 'Schnelle Aktionen';
	@override String get quiz_2 => 'Quiz 2';
	@override String get psychology => 'Psychologie';
	@override String get quiz_1 => 'Quiz 1';
	@override String get rank => 'Rang';
	@override String get rating => 'Bewertung';
	@override String get removed_successfully => 'Erfolgreich entfernt';
	@override String get score => 'Punktzahl';
	@override String get select_a_ta_from_the_list_to_a => 'Wählen Sie einen TA aus der Liste aus, den Sie hinzufügen möchten';
	@override String get results_analysis => 'Ergebnisanalyse';
	@override String get sessions_this_week => 'Sitzungen diese Woche';
	@override String get shared_files => 'Freigegebene Dateien';
	@override String get specialization_projects => 'Spezialisierungsprojekte';
	@override String get registration_requests => 'Registrierungsanfragen';
	@override String get spring_2024 => 'Frühling 2024';
	@override String get start_by_adding_the_first_ta_f => 'Fügen Sie zunächst den ersten TA für Ihren Kurs hinzu';
	@override String get sophomore => 'Zweitsemester';
	@override String get students => 'Studenten';
	@override String get summer_2024 => 'Sommer 2024';
	@override String get total_students => 'Gesamtzahl der Studierenden';
	@override String get track_project_i => 'Verfolgen Sie Projekt I';
	@override String get type_a_message => 'Geben Sie eine Nachricht ein...';
	@override String get ta_team_chat => 'TA-Team-Chat';
	@override String get upload => 'Hochladen';
	@override String get upload_files => 'Dateien hochladen';
	@override String get uploaded_successfully => 'Erfolgreich hochgeladen';
	@override String get urgent_news => 'Dringende Neuigkeiten';
	@override String get web_programming => 'Webprogrammierung';
	@override String get upload_new_file => 'Neue Datei hochladen';
	@override String get reviews_unavailable => 'Bewertungen nicht verfügbar';
	@override String get reviews_unavailable_description => 'Bewertungen von Lehrkräften sind derzeit nicht aktiviert. Es wurde keine Bewertung eingereicht.';
	@override String get select_file => 'Datei auswählen';
	@override String get upload_file_size_error => 'Wählen Sie eine nicht leere Datei mit höchstens 50 MB.';
	@override String get upload_file_type_error => 'Dieser Dateityp wird nicht unterstützt. Wählen Sie eine andere Datei.';
}

// Path: enrollment
class _TranslationsEnrollmentDe extends TranslationsEnrollmentEn {
	_TranslationsEnrollmentDe._(TranslationsDe root) : this._root = root, super.internal(root);

	final TranslationsDe _root; // ignore: unused_field

	// Translations
	@override String get registration_title => 'Kursanmeldung';
	@override String get advisor => 'Akademischer Berater';
	@override String get payment_title => 'Studiengebührenzahlung';
	@override String get advisor_approval => 'Beratergenehmigung';
	@override String get dean_assignment => 'Aufgabe des Dekanatsberaters';
	@override String get approve => 'Genehmigen';
	@override String get reject => 'Ablehnen';
	@override String get pending => 'Ausstehend';
	@override String get invoices_title => 'Finanzrechnungen';
	@override String get approved => 'Genehmigt';
	@override String get student_name => 'Name des Studenten';
	@override String get rejected => 'Abgelehnt';
	@override String get student_id => 'Studentenausweis';
	@override String get department => 'Abteilung';
	@override String get college => 'Hochschule';
	@override String get semester => 'Semester';
	@override String get credits => 'Credits';
	@override String get group => 'Gruppe';
	@override String get registration_date => 'Anmeldedatum';
	@override String get status => 'Status';
	@override String get section => 'Abschnitt';
	@override String get no_requests => 'Keine Anfragen gefunden';
	@override String get search_students => 'Studenten suchen...';
	@override String get filter_all => 'Alle';
	@override String get filter_pending => 'Ausstehend';
	@override String get filter_approved => 'Genehmigt';
	@override String get filter_rejected => 'Abgelehnt';
	@override String get view_details => 'Details anzeigen';
	@override String get approve_all => 'Alle genehmigen';
	@override String get advisor_name => 'Name des Beraters';
	@override String get unassign => 'Zuweisung aufheben';
	@override String get assigned => 'Zugewiesen';
	@override String get save => 'Speichern';
	@override String get cancel => 'Stornieren';
	@override String get assign => 'Zuordnen';
	@override String get success_approve => 'Registrierung erfolgreich genehmigt';
	@override String get success_reject => 'Registrierung abgelehnt';
	@override String get error_loading => 'Fehler beim Laden der Daten';
	@override String get success_assign => 'Berater erfolgreich zugewiesen';
	@override String get invoice_id => 'Rechnungs-ID';
	@override String get invoice_date => 'Datum';
	@override String get invoice_amount => 'Menge';
	@override String get invoice_paid => 'Bezahlt';
	@override String get unassigned => 'Nicht zugewiesen';
	@override String get invoice_status => 'Status';
	@override String get invoice_unpaid => 'Unbezahlt';
	@override String get credit_card => 'Kreditkarte';
	@override String get invoice_overdue => 'Überfällig';
	@override String get payment_method => 'Zahlungsmethode';
	@override String get pay_now => 'Jetzt bezahlen';
	@override String get payment_success => 'Zahlung erfolgreich';
	@override String get bank_transfer => 'Banküberweisung';
	@override String get fawry => 'Fawry';
	@override String get outstanding_balance => 'Offener Betrag';
	@override String get payment_error => 'Die Zahlung ist fehlgeschlagen';
	@override String get total_paid => 'Gesamtbezahlt';
	@override String get no_invoices => 'Keine Rechnungen gefunden';
	@override String get total => 'Gesamt';
	@override String get tuition_fee => 'Studiengebühr';
	@override String get late_fee => 'Verspätungsgebühr';
	@override String get registration_fee => 'Anmeldegebühr';
	@override String semester_label({required Object semester}) => 'Semester${semester}';
	@override String get submit_request => 'Anfrage senden';
	@override String get request_submitted => 'Anfrage erfolgreich übermittelt';
	@override String get all => 'Alle';
	@override String get academic_year => 'Akademisches Jahr';
	@override String get retry => 'Wiederholen';
	@override String get loading => 'Laden...';
	@override String get advisor_assignment => _root.navigation.advisor_assignments;
	@override String get academic_advisor => 'Akademischer Berater';
	@override String advisor_requestadvisorfullname({required Object name}) => 'Berater: ${name}';
	@override String get advisor_updated_successfully => 'Advisor erfolgreich aktualisiert';
	@override String get approved_1 => 'Genehmigt';
	@override String get approved_courses_registered => 'Genehmigt – Kurse angemeldet';
	@override String get choose_schedules => 'Wählen Sie Zeitpläne';
	@override String get awaiting_advisor_review => 'Warten auf die Bewertung durch den Berater';
	@override String get dormitory_fee => 'Wohnheimgebühr';
	@override String invoice_due_date({required Object date}) => 'Fällig am ${date}';
	@override String get exam_fee => 'Prüfungsgebühr';
	@override String get confirm_submit => 'Bestätigen und absenden';
	@override String get error_loading_summary => 'Fehler beim Laden der Zusammenfassung';
	@override String get download => 'Herunterladen';
	@override String get failed_to_load_invoices => 'Rechnungen konnten nicht geladen werden';
	@override String get financial_portal => 'Finanzportal';
	@override String get cr => 'CR';
	@override String get financial_summary => 'Finanzielle Zusammenfassung';
	@override String get history => 'Geschichte';
	@override String get help => 'Helfen';
	@override String get invoices => 'Rechnungen';
	@override String get library_fee => 'Bibliotheksgebühr';
	@override String get mmm_dd_yyyy => 'MMM dd, yyyy';
	@override String get my_invoices => 'Meine Rechnungen';
	@override String get next_pick_schedules => 'Als nächstes: Zeitpläne auswählen';
	@override String get manage_your_tuition_and_paymen => 'Verwalten Sie Ihre Studiengebühren und Zahlungen';
	@override String get no_advisor => 'Kein Berater';
	@override String get no_requests_found => 'Keine Anfragen gefunden';
	@override String get no_invoices_found => 'Keine Rechnungen gefunden';
	@override String get edit_plan_note => 'Studienplannotiz bearbeiten';
	@override String get plan_note_visibility => 'Die Notiz ist für die studierende Person im Studienplan sichtbar.';
	@override String get assigned_students => 'Zugewiesene Studierende';
	@override String get no_students_found => 'Keine Studenten gefunden';
	@override String get overdue => 'Überfällig';
	@override String get refunded => 'Erstattet';
	@override String get unknown_status => 'Status nicht verfügbar';
	@override String get pay => 'Zahlen';
	@override String get no_schedules_available_for_thi => 'Für diesen Kurs sind keine Termine verfügbar';
	@override String get partial => 'Teilweise';
	@override String get paid => 'Bezahlt';
	@override String get pending_review => 'Ausstehende Überprüfung';
	@override String get preparing_pdf_statement => 'PDF-Kontoauszug wird vorbereitet...';
	@override String get remaining => 'Übrig';
	@override String get registration_requests => 'Registrierungsanfragen';
	@override String get notes_optional => 'Notizen (optional)';
	@override String get other => 'Andere';
	@override String get requested_courses => 'Angefragte Kurse';
	@override String get request_rejected => 'Anfrage abgelehnt';
	@override String request_reviewed_at({required Object value}) => 'Geprüft am ${value}';
	@override String get review_final_timetable => 'Überprüfen Sie den endgültigen Zeitplan';
	@override String get reregister => 'Registrieren Sie sich erneut';
	@override String get review_registration => 'Überprüfen Sie die Registrierung';
	@override String get sec => 'Sek';
	@override String get select_the_subjects_you_want_t => 'Wählen Sie die Fächer aus, die Sie anmelden möchten';
	@override String get select_your_courses => 'Wählen Sie Ihre Kurse aus';
	@override String get sub => 'Sub';
	@override String summaryoverduecount_overdue({required Object count}) => '${count} Überfällig';
	@override String semester_requestsemester({required Object semester}) => 'Semester: ${semester}';
	@override String get total_invoices => 'Gesamtrechnungen';
	@override String get selected_schedule_summary => 'Zusammenfassung des ausgewählten Zeitplans';
	@override String get unassigned_only => 'Nur nicht zugewiesen';
	@override String get room => 'Zimmer';
	@override String get unpaid => 'Unbezahlt';
	@override String get you_have_successfully_register => 'Sie haben Ihre Kurse erfolgreich angemeldet!';
	@override String get your_account_is_clearnno_invoi => 'Ihr Konto ist frei. Keine Rechnungen gefunden.';
	@override String get withdrawn => 'Zurückgezogen';
	@override String get no_schedules_available => 'No schedules available';
	@override String get registration_success_message => 'Registration successful!';
	@override String advisor_name_label({required Object name}) => 'Advisor: ${name}';
	@override String semester_label_with_value({required Object semester}) => 'Semester: ${semester}';
}

// Path: shared
class _TranslationsSharedDe extends TranslationsSharedEn {
	_TranslationsSharedDe._(TranslationsDe root) : this._root = root, super.internal(root);

	final TranslationsDe _root; // ignore: unused_field

	// Translations
	@override String get no_notifications_yet => 'Noch keine Benachrichtigungen';
	@override String get security_title => 'Sicherheitseinstellungen';
	@override String get notifications_empty => 'Keine neuen Benachrichtigungen';
	@override String get biometrics_title => 'Biometrie';
	@override String get notifications => 'Benachrichtigungen';
	@override String get fingerprint => 'Fingerabdruck';
	@override String get face_id => 'Gesichtserkennung';
	@override String get enable_biometrics => 'Aktivieren Sie Biometrie';
	@override String get end_all_sessions => 'Alle Sitzungen beenden';
	@override String get current_session => 'Aktuelle Sitzung';
	@override String get device => 'Gerät';
	@override String get location => 'Standort';
	@override String get sessions_title => 'Aktive Sitzungen';
	@override String get last_active => 'Zuletzt aktiv';
	@override String get support_title => 'Support & Hilfe';
	@override String get end_session => 'Sitzung beenden';
	@override String get contact_us => 'Kontaktieren Sie uns';
	@override String get call_us => 'Rufen Sie uns an';
	@override String get email_us => 'Schicken Sie uns eine E-Mail';
	@override String get whatsapp => 'WhatsApp';
	@override String get faq => 'FAQ';
	@override String get tutorials_title => 'Tutorials und Anleitungen';
	@override String get report_issue => 'Melden Sie ein Problem';
	@override String get create_post => 'Beitrag erstellen';
	@override String get search_forums => 'Foren durchsuchen...';
	@override String get no_posts => 'Keine Beiträge gefunden';
	@override String get forums_title => 'Foren';
	@override String get transition_title => 'Laden...';
	@override String get placeholder_title => 'Demnächst verfügbar';
	@override String get coming_soon => 'Demnächst verfügbar';
	@override String get placeholder_subtitle => 'Dieser Abschnitt befindet sich in der Entwicklung';
	@override String get retry => 'Wiederholen';
	@override String get back => 'Zurück';
	@override String get under_development => 'Diese Funktion befindet sich in der Entwicklung';
	@override String get loading => 'Laden...';
	@override String get close => 'Schließen';
	@override String get cancel => 'Stornieren';
	@override String get save => 'Speichern';
	@override String get confirm => 'Bestätigen';
	@override String get active_sessions => 'Aktive Sitzungen';
	@override String get edit => 'Bearbeiten';
	@override String get delete => 'Löschen';
	@override String get authentication => 'Authentifizierung';
	@override String get biometric_login => 'Biometrische Anmeldung';
	@override String get call_hotline => 'Hotline anrufen';
	@override String get error => 'Fehler';
	@override String get change_password => 'Kennwort ändern';
	@override String get financial_aid => 'Finanzielle Hilfe';
	@override String get email_support => 'E-Mail-Support';
	@override String get forums => 'Foren';
	@override String get library => 'Bibliothek';
	@override String get logout => 'Abmelden';
	@override String get manage_logged_in_devices => 'Angemeldete Geräte verwalten';
	@override String get members => 'Mitglieder';
	@override String get please_wait => 'Bitte warten...';
	@override String get security => 'Sicherheit';
	@override String get device_management => 'Geräteverwaltung';
	@override String get protect_account_with_2fa => 'Konto mit 2FA schützen';
	@override String get student_affairs => 'Studentenangelegenheiten';
	@override String get support => 'Unterstützung';
	@override String get this_feature_is_under_developm => 'Diese Funktion befindet sich in der Entwicklung';
	@override String get threads => 'Themen';
	@override String get twofactor_auth => 'Zwei-Faktor-Authentifizierung';
	@override String get tutorials => 'Tutorials';
	@override String get update_your_login_credentials => 'Aktualisieren Sie Ihre Anmeldedaten';
	@override String get view_active_sessions => 'Aktive Sitzungen anzeigen';
	@override String get use_fingerprint_or_face_id => 'Verwenden Sie Fingerabdruck oder Face ID';
	@override String get biometrics => 'Biometrie';
	@override String get contact_us_section => 'Kontaktieren Sie uns';
	@override String get sessions => 'Sitzungen';
	@override String get security_section => 'Sicherheit';
	@override String get tutorials_section => 'Tutorials';
	@override String get forums_section => 'Foren';
	@override String get no_new_notifications => 'Keine neuen Benachrichtigungen';
	@override String get support_section => 'Unterstützung';
	@override String get security_access => 'Sicherheitszugriff';
	@override late final _TranslationsSharedTutorialGuidesDe tutorial_guides = _TranslationsSharedTutorialGuidesDe._(_root);
	@override String get notifications_load_more => 'Weitere Benachrichtigungen laden';
	@override String get notifications_retry => 'Benachrichtigungen erneut laden';
	@override String get notifications_update_failed => 'Die Benachrichtigung konnte nicht aktualisiert werden. Versuche es erneut.';
}

// Path: students
class _TranslationsStudentsDe extends TranslationsStudentsEn {
	_TranslationsStudentsDe._(TranslationsDe root) : this._root = root, super.internal(root);

	final TranslationsDe _root; // ignore: unused_field

	// Translations
	@override String get digital_id_title => 'Digitaler Personalausweis';
	@override String get student_id => 'Studentenausweis';
	@override String get college => 'Hochschule';
	@override String get department => 'Abteilung';
	@override String get level => 'Ebene';
	@override String get gpa => 'Notendurchschnitt';
	@override String get credits => 'Credits';
	@override String get verified => 'Verifiziert';
	@override String get university => 'Horus-Universität';
	@override String get download_id => 'ID herunterladen';
	@override String get share_id => 'Freigabe-ID';
	@override String get id_theme => 'ID-Thema';
	@override String get qr_code => 'QR-Code';
	@override String get scan_to_verify => 'Zur Überprüfung scannen';
	@override String get classic_theme => 'Klassiker';
	@override String get gradient_theme => 'Gradient';
	@override String get holographic_theme => 'Holografisch';
	@override String get dark_matter_theme => 'Dunkle Materie';
	@override String get neon_pulse_theme => 'Neonpuls';
	@override String get aurora_theme => 'Aurora';
	@override String get academic_section => 'Akademisch';
	@override String get enrollment_section => 'Einschreibung';
	@override String get utilities_section => 'Dienstprogramme';
	@override String get transcript => 'Transkript';
	@override String get student_name => 'Name des Studenten';
	@override String get progress => 'Akademischer Fortschritt';
	@override String get subject_results => 'Betreffergebnisse';
	@override String get action_plan => 'Studienplan';
	@override String get grades => 'Noten';
	@override String get courses => 'Kurse';
	@override String get attendance => 'Teilnahme';
	@override String get registration => 'Anmeldung';
	@override String get invoices => 'Rechnungen';
	@override String get schedule => 'Zeitplan';
	@override String get exam_schedule => 'Prüfungsplan';
	@override String get payment => 'Zahlung';
	@override String get security => 'Sicherheit';
	@override String get tutorials => 'Tutorials';
	@override String get forums => 'Foren';
	@override String get support => 'Unterstützung';
	@override String get digital_id => 'Digitale ID';
	@override String get notifications => 'Benachrichtigungen';
	@override String get no_lectures_today => 'Heute keine Vorlesungen';
	@override String get quick_stats => 'Schnelle Statistiken';
	@override String get gpa_label => 'Notendurchschnitt';
	@override String get view_full_schedule => 'Vollständigen Zeitplan anzeigen';
	@override String get level_label => 'Ebene';
	@override String get recent_grades => 'Aktuelle Noten';
	@override String get credits_label => 'Credits';
	@override String get all => 'Alle';
	@override String get upcoming_exams => 'Kommende Prüfungen';
	@override String get error => 'Fehler';
	@override String get back => 'Zurück';
	@override String get academic => 'Akademisch';
	@override String get loading => 'Laden...';
	@override String get active => 'Aktiv';
	@override String get artificial_intelligence => 'Künstliche Intelligenz';
	@override String get copy => 'Kopie';
	@override String get download => 'Herunterladen';
	@override String get daily_schedule => 'Tagesplan';
	@override String get retry => 'Wiederholen';
	@override String get access_logs => 'Zugriffsprotokolle';
	@override String get enrollment_finance => 'Einschreibung und Finanzen';
	@override String get horus_university => 'Horus-Universität';
	@override String get horus_university_1 => 'Horus-Universität';
	@override String get id_no => 'ID-Nr.';
	@override String get identity_active_secure => 'Identität aktiv und sicher';
	@override String get offline_copy => 'Offline-Kopie';
	@override String get scan_for_secure_access => 'Nach sicherem Zugriff suchen';
	@override String get nfc_pass => 'NFC-Pass';
	@override String get send => 'Schicken';
	@override String get share_identity => 'Identität teilen';
	@override String get settings => 'Einstellungen';
	@override String get smart_digital_id => 'Intelligente digitale ID';
	@override String get id_unavailable => 'Digitale Ausweisdaten sind für dieses Konto nicht verfügbar.';
	@override String get student => 'Student';
	@override String get status => 'Status';
	@override String get utilities => 'Dienstprogramme';
}

// Path: extracted
class _TranslationsExtractedDe extends TranslationsExtractedEn {
	_TranslationsExtractedDe._(TranslationsDe root) : this._root = root, super.internal(root);

	final TranslationsDe _root; // ignore: unused_field

	// Translations
	@override String get change_profile_photo => 'Profilfoto ändern';
	@override String get choose_from_gallery => 'Wählen Sie aus der Galerie';
	@override String get take_photo => 'Machen Sie ein Foto';
	@override String get save => 'Speichern';
	@override String get user => 'Benutzer';
	@override String get personal_info => 'Persönliche Informationen';
	@override String get email => 'E-Mail';
	@override String get full_name => 'Vollständiger Name';
	@override String get required => 'Erforderlich';
	@override String get national_id => 'Nationaler Ausweis';
	@override String get phone_number => 'Telefonnummer';
	@override String get role => 'Rolle';
	@override String get about_me => 'Über mich';
	@override String get save_changes => 'Änderungen speichern';
	@override String get active => 'Aktiv';
	@override String get account => 'Konto';
	@override String get account_status => 'Kontostatus';
	@override String get notifications => 'Benachrichtigungen';
	@override String get appearance => 'Aussehen';
	@override String get language_region => 'Sprache und Region';
	@override String get about => 'Um';
	@override String get edit_profile => 'Profil bearbeiten';
	@override String get password_recovery => 'Passwortwiederherstellung';
	@override String get send_password_recovery_link_to_your_emai => 'Senden Sie den Link zur Passwortwiederherstellung per E-Mail';
	@override String get dark_mode => 'Dunkler Modus';
	@override String get toggle_between_dark_and_light_mode => 'Wechseln Sie zwischen dunklem und hellem Modus';
	@override String get ui_style => 'UI-Stil';
	@override String get current_classic_design => 'Aktuell: Klassisches Design';
	@override String get kSwitch => 'Schalten';
	@override String get battery_saver_mode => 'Batteriesparmodus';
	@override String get current_glass_design => 'Aktuell: Glasdesign';
	@override String get test_notification => 'Testbenachrichtigung';
	@override String get send_a_test_notification => 'Senden Sie eine Testbenachrichtigung';
	@override String get app_language => 'App-Sprache';
	@override String get support_center => 'Support-Center';
	@override String get send_feedback => 'Feedback senden';
	@override String get rate_the_app => 'Bewerten Sie die App';
	@override String get about_app => 'Über App';
	@override String get app_notifications => 'App-Benachrichtigungen';
	@override String get account_info => 'Kontoinformationen';
	@override String get remove_photo => 'Foto entfernen';
	@override String get support_feedback => 'Unterstützung und Feedback';
	@override String get notifications_are_active => 'Benachrichtigungen sind aktiv';
	@override String get privacy_policy => 'Datenschutzrichtlinie';
	@override String get thank_you_for_your_support => 'Vielen Dank für Ihre Unterstützung! 🎉';
	@override String get version_details_and_developer_info => 'Versionsdetails und Entwicklerinformationen';
	@override String get terms_and_rules_for_data_usage => 'Bedingungen und Regeln für die Datennutzung';
	@override String get log_out => 'Abmelden';
	@override String get how_can_we_help_you => 'Wie können wir Ihnen helfen?';
	@override String get write_your_feedback_here => 'Schreiben Sie hier Ihr Feedback...';
	@override String get email_support => 'E-Mail-Support';
	@override String get write_something_about_yourself => 'Schreiben Sie etwas über sich selbst...';
	@override String get disable_complex_visual_effects => 'Deaktivieren Sie komplexe visuelle Effekte';
	@override String get update_your_personal_info_and_photo => 'Aktualisieren Sie Ihre persönlichen Daten und Ihr Foto';
	@override String get call_hotline => 'Hotline anrufen';
	@override String get submit_feedback => 'Geben Sie Feedback ab';
	@override String get departments => 'Abteilungen';
	@override String get add_department => 'Abteilung hinzufügen';
	@override String get description => 'Beschreibung';
	@override String get cancel => 'Stornieren';
	@override String get students => 'Studenten';
	@override String get est => 'Schätzung:';
	@override String get add => 'Hinzufügen';
	@override String get staff => 'Personal';
	@override String get building => 'Gebäude';
	@override String get test_notification_sent => 'Testbenachrichtigung gesendet!';
	@override String get notifications_are_off => 'Benachrichtigungen sind deaktiviert';
	@override String get your_support_matters => '⭐ Ihre Unterstützung ist wichtig';
	@override String get notification_center => 'Benachrichtigungscenter';
	@override String get chat_with_us_on_whatsapp => 'Chatten Sie mit uns auf WhatsApp';
	@override String get thank_you_feedback_submitted => '✅ Danke! Feedback eingereicht.';
	@override String get remove => 'Entfernen';
	@override String get head => 'Kopf';
	@override String get asst => 'Asst.';
	@override String get confirm_removal => 'Bestätigen Sie das Entfernen';
	@override String get your_opinion_helps_us_improve => 'Ihre Meinung hilft uns, uns zu verbessern';
	@override String get get_help_and_resolve_any_issues => 'Holen Sie sich Hilfe und lösen Sie alle Probleme';
	@override String get view_all_your_notifications => 'Sehen Sie sich alle Ihre Benachrichtigungen an';
	@override String get share_your_thoughts_to_help_improve_the_ => 'Teilen Sie Ihre Gedanken mit, um zur Verbesserung der App beizutragen';
	@override String get add_new_department => 'Neue Abteilung hinzufügen';
	@override String get department_code => 'Abteilungscode';
	@override String get no_assistant_assigned => 'Kein Assistent zugewiesen';
	@override String get department_name_en => 'Abteilungsname (EN)';
	@override String get department_name_ar => 'Abteilungsname (AR)';
	@override String get add_staff => 'Personal hinzufügen';
	@override String get assistant_head => 'Stellvertretender Leiter';
	@override String get roles_management => 'Rollenmanagement';
	@override String get create_role => 'Rolle erstellen';
	@override String get no_results => 'Keine Ergebnisse';
	@override String get custom => 'Brauch';
	@override String get create => 'Erstellen';
	@override String get merge => 'Verschmelzen';
	@override String get please_assign_an_assistant_head_for_the_ => 'Bitte benennen Sie einen stellvertretenden Leiter für die Abteilung';
	@override String get category => 'Kategorie';
	@override String get add_faculty => 'Fakultät hinzufügen';
	@override String get add_faculty_member => 'Fakultätsmitglied hinzufügen';
	@override String get description_english => 'Beschreibung (Englisch)';
	@override String get permissions => 'Berechtigungen';
	@override String get description_arabic => 'Beschreibung (Arabisch)';
	@override String get search_roles => 'Rollen suchen...';
	@override String get merge_roles => 'Rollen zusammenführen';
	@override String get make_sure_roles_table_exists_in_supabase => 'Stellen Sie sicher, dass die Tabelle „Rollen“ in Supabase vorhanden ist';
	@override String get could_not_load_custom_roles => 'Benutzerdefinierte Rollen konnten nicht geladen werden';
	@override String remove_staff_fullname_from_this_departme({required Object staff_fullName}) => '${staff_fullName}aus dieser Abteilung entfernen?';
	@override String get no_faculty_members_assigned => 'Keine Fakultätsmitglieder zugewiesen';
	@override String get edit_role => 'Rolle bearbeiten';
	@override String get no_roles => 'Keine Rollen';
	@override String get name_arabic => 'Name (Arabisch)';
	@override String get role_created => 'Rolle erstellt';
	@override String get name_english => 'Name (Englisch)';
	@override String get create_new_role => 'Neue Rolle erstellen';
	@override String get no_custom_roles_yet => 'Noch keine benutzerdefinierten Rollen';
	@override String get delete_role => 'Rolle löschen';
	@override String get delete => 'Löschen';
	@override String get role_updated => 'Rolle aktualisiert';
	@override String get leadership => 'Führung';
	@override String get teaching => 'Lehre';
	@override String get external => 'Extern';
	@override String get student_affairs => 'Studentenangelegenheiten';
	@override String get facilities => 'Einrichtungen';
	@override String get permissions_1 => 'Berechtigungen:';
	@override String get merged => 'VERSCHMELZT';
	@override String get user_details => 'Benutzerdetails';
	@override String get quick_actions => 'Schnelle Aktionen';
	@override String get verification => 'Überprüfung';
	@override String get second_role => 'Zweite Rolle';
	@override String get merge_two_roles => 'Zwei Rollen zusammenführen';
	@override String get first_role => 'Erste Rolle';
	@override String get tags => 'Schlagworte';
	@override String get danger_zone => 'Gefahrenzone';
	@override String get warning_level => 'Warnstufe';
	@override String get banned => 'Verboten';
	@override String get verified => 'Verifiziert';
	@override String get deactivate => 'Deaktivieren';
	@override String get activate => 'Aktivieren';
	@override String get verify => 'Verifizieren';
	@override String get merged_role_name_arabic => 'Zusammengeführter Rollenname (Arabisch)';
	@override String get roles_merged_successfully => 'Rollen erfolgreich zusammengeführt';
	@override String get create_a_new_role_or_merge_two_roles => 'Erstellen Sie eine neue Rolle oder führen Sie zwei Rollen zusammen';
	@override String get ban => 'Verbot';
	@override String get unban => 'Verbot aufheben';
	@override String get select_two_roles_to_combine_their_permis => 'Wählen Sie zwei Rollen aus, um ihre Berechtigungen zu kombinieren';
	@override String get merged_permissions_preview => 'Vorschau der zusammengeführten Berechtigungen';
	@override String get not_verified => 'Nicht verifiziert';
	@override String get merged_role_name_english => 'Zusammengeführter Rollenname (Englisch)';
	@override String get nationality => 'Nationalität';
	@override String get add_tag => 'Tag hinzufügen';
	@override String get created => 'Erstellt';
	@override String get current_level => 'Aktuelles Niveau';
	@override String get verify_account => 'Konto bestätigen';
	@override String delete_role_nameen_this_cannot_be_undone({required Object role_nameEn}) => '„${role_nameEn}“ löschen? Dies kann nicht rückgängig gemacht werden.';
	@override String get ban_management => 'Verbotsverwaltung';
	@override String get unverify => 'Nicht bestätigen';
	@override String get ban_user => 'Benutzer sperren';
	@override String get tag_name => 'Tag-Name';
	@override String get user_has_normal_access => 'Der Benutzer hat normalen Zugriff';
	@override String get not_banned => 'Nicht verboten';
	@override String get user_banned => 'Benutzer gesperrt';
	@override String get remove_verification => 'Verifizierung entfernen';
	@override String get account_verified => 'Konto bestätigt';
	@override String get permanently_delete => 'Endgültig löschen';
	@override String get no_tags_assigned => 'Keine Tags zugewiesen';
	@override String get last_login => 'Letzte Anmeldung';
	@override String get soft_delete_deactivate => 'Vorläufiges Löschen (Deaktivieren)';
	@override String get soft_delete => 'Vorläufiges Löschen';
	@override String get select_department => 'Wählen Sie Abteilung aus';
	@override String get institution => 'Institution';
	@override String unban_user_fullname({required Object user_fullName}) => '${user_fullName}entsperren?';
	@override String get unban_user => 'Benutzer entsperren';
	@override String get tag_removed => 'Tag entfernt';
	@override String verify_user_fullname({required Object user_fullName}) => 'Überprüfen Sie${user_fullName}';
	@override String warning_level_set_to_level({required Object level}) => 'Warnstufe auf ${level}';
	@override String get permanent_delete => 'Dauerhafte Löschung';
	@override String get exceeding => 'Überschreiten';
	@override String get total => 'Gesamt';
	@override String get user_cannot_access_the_system => 'Der Benutzer kann nicht auf das System zugreifen';
	@override String ban_user_fullname_they_will_lose_system_({required Object user_fullName}) => '${user_fullName}verbieten? Sie verlieren den Systemzugriff.';
	@override String remove_verification_from_user_fullname({required Object user_fullName}) => 'Verifizierung von${user_fullName}entfernen?';
	@override String get user_identity_has_been_verified => 'Die Benutzeridentität wurde überprüft';
	@override String get grade => 'Grad';
	@override String get identity_not_yet_verified => 'Identität noch nicht überprüft';
	@override String get department_is_required => 'Abteilung ist erforderlich';
	@override String get college_is_required => 'Hochschule ist erforderlich';
	@override String deactivate_user_fullname({required Object user_fullName}) => '${user_fullName}\ deaktivieren';
	@override String get select_college => 'Wählen Sie Hochschule';
	@override String out_of_max({required Object max}) => 'AUSSERHALB${max}';
	@override String permanently_delete_user_fullname_this_ca({required Object user_fullName}) => '${user_fullName}endgültig löschen? Dies kann nicht rückgängig gemacht werden!';
	@override String get top_5 => 'Top 5 %';
	@override String get system_appearance => 'System';
	@override String get mark_all_as_read => 'Alle als gelesen markieren';
	@override String get read => 'Gelesen';
	@override String get unread => 'Ungelesen';
	@override String get profile_saved_successfully => 'Profil erfolgreich gespeichert.';
	@override String get profile_photo_updated => 'Profilbild aktualisiert.';
	@override String remove_stafffullname_from_this_department({required Object staff_fullName}) => '${staff_fullName}aus dieser Abteilung entfernen?';
	@override String delete_role_rolenameen_this_cannot_be_undone({required Object role_nameEn}) => '„${role_nameEn}“ löschen? Dies kann nicht rückgängig gemacht werden.';
	@override String verify_userfullname({required Object user_fullName}) => 'Überprüfen Sie${user_fullName}';
	@override String remove_verification_from_userfullname({required Object user_fullName}) => 'Verifizierung von${user_fullName}entfernen?';
	@override String ban_userfullname_they_will_lose_system_access({required Object user_fullName}) => '${user_fullName}verbieten? Sie verlieren den Systemzugriff.';
	@override String unban_userfullname({required Object user_fullName}) => '${user_fullName}entsperren?';
	@override String permanently_delete_userfullname_this_cannot_be_undone({required Object user_fullName}) => '${user_fullName}endgültig löschen? Dies kann nicht rückgängig gemacht werden!';
	@override String deactivate_userfullname({required Object user_fullName}) => '${user_fullName}\ deaktivieren';
	@override String get mmm_dd_yyyy => 'MMM dd, yyyy';
	@override String get no_projects_available_yet => 'No projects available yet';
	@override String get details => 'Details';
	@override String get completed => 'Completed';
	@override String get paused => 'Paused';
	@override String get cancelled => 'Cancelled';
	@override String get faculty_members => 'Faculty Members';
	@override String get please_assign_an_assistant_head_for_the => 'Please assign an assistant head for the department';
	@override String get roles => 'Roles';
	@override String get permissions_2 => 'Permissions';
	@override String get academic_leadership => 'Academic Leadership';
	@override String get manage_grades => 'Manage Grades';
	@override String get manage_attendance => 'Manage Attendance';
	@override String get manage_tas => 'Manage TAs';
	@override String get loading_profile => 'Loading Profile...';
	@override String get manage_groups => 'Manage Groups';
	@override String get upload_materials => 'Upload Materials';
	@override String get professor_chat => 'Professor Chat';
	@override String get manage_courses => 'Manage Courses';
	@override String get manage_schedules => 'Manage Schedules';
	@override String get approve_enrollments => 'Approve Enrollments';
	@override String get announcements => 'Ankündigungen';
	@override String get manage_enrollments => 'Manage Enrollments';
	@override String get academic_advising => 'Academic Advising';
	@override String get manage_library => 'Manage Library';
	@override String get student_records => 'Student Records';
	@override String get manage_users => 'Manage Users';
	@override String get manage_colleges => 'Manage Colleges';
	@override String get manage_departments => 'Manage Departments';
	@override String get audit_logs => 'Audit Logs';
	@override String get manage_roles => 'Manage Roles';
	@override String get finances => 'Finances';
	@override String get you_do_not_have_permission_to_access_this_section => 'You do not have permission to access this section';
	@override String get personal_details => 'Personal Details';
	@override String get account_credentials => 'Account Credentials';
	@override String get roles_permissions => 'Roles & Permissions';
	@override String get academic_affiliation => 'Academic Affiliation';
	@override String get gender => 'Gender';
	@override String get male => 'Male';
	@override String get female => 'Female';
	@override String get enter_prefix_only => 'Enter prefix only (e.g., ahmed123)';
	@override String get previous => 'Previous';
	@override String get create_account => 'Create Account';
	@override String get next => 'Next';
	@override String get about_college => 'Über die Fakultät';
	@override String get origins_roots => 'Origins & Roots';
	@override String get vision_mission => 'Vision & Mission';
	@override String get strategic_goals => 'Strategic Goals';
	@override String get faculty_management => 'Faculty Management';
	@override String get faculty_staff => 'Faculty & Staff';
	@override String get no_staff_registered_yet => 'No staff registered yet';
	@override String get scientific_departments => 'Scientific Departments';
	@override String get posted_successfully => 'Posted Successfully!';
	@override String get your_post_is_now_live_on_the_feed => 'Your post is now live on the feed';
	@override String get create_post => 'Create Post';
	@override String get post => 'Post';
	@override String get as_college => 'As College';
	@override String get public => 'Public';
	@override String get mention_collegedept => 'Mention College/Dept';
	@override String get dept => 'Dept';
	@override String get whats_on_your_mind => 'What\'s on your mind?';
	@override String get paste_link_here => 'Paste link here...';
	@override String get add_to_your_post => 'Add to your post';
	@override String get en => 'en';
	@override String get news => 'News';
	@override String get edit_post => 'Edit Post';
	@override String get write_something => 'Write something...';
	@override String get share_your_thoughts_to_help_improve_the => 'Share your thoughts to help improve the system';
}

// Path: messaging
class _TranslationsMessagingDe extends TranslationsMessagingEn {
	_TranslationsMessagingDe._(TranslationsDe root) : this._root = root, super.internal(root);

	final TranslationsDe _root; // ignore: unused_field

	// Translations
	@override String get gifs => 'GIFs';
	@override String get voice_call => 'Sprachanruf';
	@override String get video_call => 'Videoanruf';
	@override String get title => 'Chats';
	@override String get no_conversations => 'Deine Unterhaltungen werden hier angezeigt.';
	@override String get unavailable => 'Diese Unterhaltung ist nicht verfügbar oder du bist kein Mitglied mehr.';
	@override String get no_messages => 'Noch keine Nachrichten. Beginne die Unterhaltung.';
	@override String get message_hint => 'Nachricht schreiben';
	@override String get send_failed => 'Die Nachricht konnte nicht gesendet werden. Prüfe die Verbindung und versuche es erneut.';
	@override String get load_older => 'Ältere Nachrichten laden';
	@override String get refresh => 'Nachrichten aktualisieren';
	@override String get load_more => 'Weitere Chats laden';
	@override String get unread => 'Ungelesen';
	@override String get you => 'Du';
	@override String get info_unavailable => 'Informationen zu dieser Unterhaltung sind nicht verfügbar.';
	@override String participant_count({required Object count}) => 'Mitglieder: ${count}';
	@override String get new_message => 'Neue Nachricht';
	@override String get people_search => 'Hochschulmitglieder suchen';
	@override String get people_role => 'Rolle';
	@override String get people_all_roles => 'Alle Rollen';
	@override String get people_empty => 'Keine berechtigten Mitglieder entsprechen Ihrer Suche.';
	@override String get start_failed => 'Die Unterhaltung konnte nicht gestartet werden. Bitte versuchen Sie es erneut.';
	@override String get team_conversation => 'Team-Unterhaltung';
	@override String get sent => 'Gesendet';
	@override String get delivered => 'Zugestellt';
	@override String get edited => 'Bearbeitet';
	@override String get deleted_message => 'Diese Nachricht wurde gelöscht.';
	@override String get attachment => 'Anhang';
	@override String get affiliation_required => 'A verified college affiliation is required to discover new recipients. Existing conversations remain available.';
	@override String get actions => 'Message actions';
	@override String get reply => 'Reply';
	@override String get editing => 'Edit message';
	@override String get copy => 'Copy text';
	@override String get copied => 'Message copied';
	@override String get delete_me => 'Delete for me';
	@override String get delete_everyone => 'Delete for everyone';
	@override String get confirm_delete => 'Delete this message?';
	@override String get delete_window => 'Only your messages from the last 48 hours can be deleted for everyone.';
	@override String get cancel_action => 'Cancel';
	@override String get save_edit => 'Save edit';
	@override String get action_failed => 'The message could not be updated. Refresh and try again.';
	@override String get react => 'React';
	@override String get remove_reaction => 'Remove my reaction';
	@override String get star => 'Star message';
	@override String get unstar => 'Unstar message';
	@override String get search_messages => 'Search this conversation';
	@override String get search_hint => 'Search messages';
	@override String get search_empty => 'No matching messages.';
	@override String get quote_unavailable => 'Original message unavailable';
	@override String get search_next => 'More results';
	@override String get return_latest => 'Return to latest messages';
	@override String get pin => 'Pin message';
	@override String get unpin => 'Unpin message';
	@override String get forward => 'Forward message';
	@override String get forwarded => 'Forwarded';
	@override String get report => 'Report message';
	@override String get report_privacy => 'Only this message and your explanation are submitted to the restricted HORUS review queue. Other conversation history is not shared.';
	@override String get report_reason => 'Reason';
	@override String get report_notes => 'Additional details (optional)';
	@override String get reason_spam => 'Spam';
	@override String get reason_harassment => 'Harassment';
	@override String get reason_inappropriate => 'Inappropriate content';
	@override String get reason_privacy => 'Privacy concern';
	@override String get reason_other => 'Other';
	@override String get block => 'Block contact';
	@override String get unblock => 'Unblock contact';
	@override String get block_explanation => 'Blocking prevents new direct messages in both directions. Existing history and shared group conversations remain available.';
	@override String get contact_updated => 'Contact preference updated.';
	@override String get contact_privacy => 'Contact privacy';
	@override String get locked_chat => 'Protected chat';
	@override String get unlock => 'Unlock';
	@override String get unlock_reason => 'Authenticate to access your protected HORUS chat.';
	@override String get unlock_failed => 'Authentication was not completed. Try again.';
	@override String get chat_lock => 'Device chat lock';
	@override String get lock_unavailable => 'Device authentication is unavailable or secure storage could not be accessed. This chat has not been newly locked.';
	@override String get draft_storage_failed => 'The draft could not be stored securely on this device. Keep the chat open or copy your text.';
	@override String get message_info => 'Message information';
	@override String get not_acknowledged => 'Not yet acknowledged';
	@override String get legacy_receipts => 'Per-recipient receipts are unavailable for this earlier message.';
	@override String get no_receipt_recipients => 'No eligible recipients were recorded when this message was sent.';
	@override String get former_participant => 'Former participant';
	@override String get receipt_failed => 'Message acknowledgement could not be synchronized. Retry when connected.';
	@override String get emoji => 'Emoji';
	@override String get outbox_title => 'Ausstehende Nachrichten';
	@override String outbox_count({required Object count}) => 'Ausstehende Nachrichten: ${count}';
	@override String get outbox_sending => 'Wird gesendet…';
	@override String get outbox_review => 'Benötigt Ihre Aufmerksamkeit';
	@override String get outbox_waiting => 'Zur Zustellung vorgemerkt';
	@override String get outbox_unavailable => 'Ausstehende Nachrichten nicht verfügbar. Erneut versuchen.';
	@override String get outbox_remove => 'Lokalen Eintrag entfernen';
	@override String get outbox_remove_notice => 'Ein früherer Versuch könnte den Server bereits erreicht haben. Prüfen Sie den Chat, bevor Sie erneut senden.';
	@override String get outbox_empty => 'Keine ausstehenden Nachrichten';
	@override late final _TranslationsMessagingPresenceDe presence = _TranslationsMessagingPresenceDe._(_root);
	@override late final _TranslationsMessagingMediaDe media = _TranslationsMessagingMediaDe._(_root);
	@override late final _TranslationsMessagingWorkspaceDe workspace = _TranslationsMessagingWorkspaceDe._(_root);
}

// Path: glass_ui
class _TranslationsGlassUiDe extends TranslationsGlassUiEn {
	_TranslationsGlassUiDe._(TranslationsDe root) : this._root = root, super.internal(root);

	final TranslationsDe _root; // ignore: unused_field

	// Translations
	@override String get courses_title => 'Jeder Kurs: Raum zum Wachsen.';
	@override String get courses_subtitle => 'Vorlesungen, Materialien, Lehrende und Gruppen im gemeinsamen Kontext.';
	@override String get university_title => 'Deine Universität, näher.';
	@override String get university_subtitle => 'Entdecke Fakultäten und nutze Studienangebote und Hochschulservices.';
	@override String get feed_title => 'Deine Gemeinschaft. Raum für Ziele.';
	@override String get feed_subtitle => 'Verfolge Hochschulneuigkeiten, teile Wissen und bleibe in Kontakt.';
	@override String get weekly => 'Wöchentlich';
	@override String get daily => 'Täglich';
	@override String get today => 'Heute';
	@override String get previous_week => 'Vorherige Woche';
	@override String get next_week => 'Nächste Woche';
	@override String get show_password => 'Passwort anzeigen';
	@override String get hide_password => 'Passwort ausblenden';
	@override String selected_count({required Object count}) => '${count} ausgewählt';
	@override String get my_workspace => 'Mein Arbeitsbereich';
	@override String get directory => 'Universitätsverzeichnis';
	@override String get administration => 'Verwaltung';
	@override String get workspace_subtitle => 'Ihre Studienangebote an einem Ort.';
	@override String get course_search => 'Nach Kursname oder Code suchen';
	@override String get no_search_results => 'Keine passenden Kurse gefunden.';
	@override String get courses_intro => 'Ihre Kurse und Lerninhalte, übersichtlich geordnet.';
}

// Path: ui
class _TranslationsUiDe extends TranslationsUiEn {
	_TranslationsUiDe._(TranslationsDe root) : this._root = root, super.internal(root);

	final TranslationsDe _root; // ignore: unused_field

	// Translations
	@override late final _TranslationsUiWelcomeDe welcome = _TranslationsUiWelcomeDe._(_root);
	@override late final _TranslationsUiStyleDe style = _TranslationsUiStyleDe._(_root);
	@override late final _TranslationsUiLanguageSwitchDe language_switch = _TranslationsUiLanguageSwitchDe._(_root);
	@override late final _TranslationsUiLanguagesDe languages = _TranslationsUiLanguagesDe._(_root);
	@override late final _TranslationsUiDigitalIdCardBackDe digital_id_card_back = _TranslationsUiDigitalIdCardBackDe._(_root);
	@override late final _TranslationsUiScheduleBuilderDe schedule_builder = _TranslationsUiScheduleBuilderDe._(_root);
	@override late final _TranslationsUiCourseFileActionsDe course_file_actions = _TranslationsUiCourseFileActionsDe._(_root);
	@override late final _TranslationsUiRegistrationDe registration = _TranslationsUiRegistrationDe._(_root);
	@override late final _TranslationsUiAboutDe about = _TranslationsUiAboutDe._(_root);
	@override late final _TranslationsUiHorusAppDe horus_app = _TranslationsUiHorusAppDe._(_root);
	@override late final _TranslationsUiDigitalIdThemeRepositoryDe digital_id_theme_repository = _TranslationsUiDigitalIdThemeRepositoryDe._(_root);
	@override late final _TranslationsUiFormatsDe formats = _TranslationsUiFormatsDe._(_root);
	@override late final _TranslationsUiHorusTopBarDe horus_top_bar = _TranslationsUiHorusTopBarDe._(_root);
	@override late final _TranslationsUiPrivacyDe privacy = _TranslationsUiPrivacyDe._(_root);
	@override late final _TranslationsUiRouteRecoveryDe route_recovery = _TranslationsUiRouteRecoveryDe._(_root);
}

// Path: reference_copy
class _TranslationsReferenceCopyDe extends TranslationsReferenceCopyEn {
	_TranslationsReferenceCopyDe._(TranslationsDe root) : this._root = root, super.internal(root);

	final TranslationsDe _root; // ignore: unused_field

	// Translations
	@override late final _TranslationsReferenceCopyCollegesDe colleges = _TranslationsReferenceCopyCollegesDe._(_root);
	@override late final _TranslationsReferenceCopyIdentityDe identity = _TranslationsReferenceCopyIdentityDe._(_root);
}

// Path: academic_catalog
class _TranslationsAcademicCatalogDe extends TranslationsAcademicCatalogEn {
	_TranslationsAcademicCatalogDe._(TranslationsDe root) : this._root = root, super.internal(root);

	final TranslationsDe _root; // ignore: unused_field

	// Translations
	@override String get title => 'Academic catalog';
	@override String get departments => 'Departments';
	@override String get programs => 'Specializations and programs';
	@override String get department => 'Department';
	@override String get program => 'Academic program';
	@override String get specialization => 'Specialization';
	@override String get track => 'Academic track';
	@override String get faculties => 'Faculties';
	@override String get placeholder => 'Illustrative placeholder';
	@override String get local_notice => 'Explore published academic information. This catalog does not confirm current admissions or change your enrollment.';
	@override String get unconfirmed => 'Details not yet verified';
	@override String get empty_departments => 'No verified department information is available yet.';
	@override String get empty_programs => 'No verified specialization or program information is available for this selection.';
	@override String get no_results => 'No matching academic entries.';
	@override String get sources => 'Academic sources';
	@override String get faculty_parent => 'Faculty';
	@override String get department_parent => 'Supervising department';
	@override String get overview => 'Overview';
	@override String get curriculum => 'Curriculum and academic details';
	@override String get curriculum_missing => 'Verified curriculum, course requirements and operational details are not available in this browsing catalog.';
	@override String get documented => 'Published in the source';
	@override String get historical => 'Historical regulation; current availability unconfirmed';
	@override String get admissionListed => 'Listed in admissions; operation unconfirmed';
	@override String get structureUnconfirmed => 'Academic structure needs confirmation';
	@override String get view_directory => 'Open directory';
	@override String get faculty_programs => 'Browse all faculty programs';
	@override String get source_local => 'User-provided academic regulation';
	@override String get relationship => 'Academic affiliation';
	@override late final _TranslationsAcademicCatalogNotesDe notes = _TranslationsAcademicCatalogNotesDe._(_root);
	@override String get knowledge_areas => 'Wissensbereiche';
	@override String get practical_skills => 'Praktische Fähigkeiten';
	@override String get learning_activities => 'Beispielhafte Lernaktivitäten';
	@override String get career_directions => 'Berufliche Richtungen';
	@override String get educational_note => 'Bildungsüberblick von HORUS. Die Themen beschreiben das Fachgebiet, keinen offiziellen Studienplan oder garantierten Berufserfolg.';
}

// Path: resource_errors
class _TranslationsResourceErrorsDe extends TranslationsResourceErrorsEn {
	_TranslationsResourceErrorsDe._(TranslationsDe root) : this._root = root, super.internal(root);

	final TranslationsDe _root; // ignore: unused_field

	// Translations
	@override String get unauthorized => 'Ihre Anmeldung konnte nicht überprüft werden. Bitte melden Sie sich erneut an.';
	@override String get forbidden => 'Sie haben keine Berechtigung für diese Aktion.';
	@override String get notFound => 'Die angeforderten Informationen wurden nicht gefunden.';
	@override String get validation => 'Einige Angaben sind ungültig. Überprüfen Sie sie und versuchen Sie es erneut.';
	@override String get conflict => 'Diese Änderung steht im Konflikt mit dem aktuellen Datensatz. Aktualisieren Sie und versuchen Sie es erneut.';
	@override String get network => 'Ein Netzwerkfehler ist aufgetreten. Prüfen Sie Ihre Verbindung und versuchen Sie es erneut.';
	@override String get rateLimited => 'Zu viele Anfragen. Bitte warten Sie kurz und versuchen Sie es erneut.';
	@override String get server => 'Der Dienst ist vorübergehend nicht verfügbar. Versuchen Sie es später erneut.';
	@override String get unknown => 'Ein Fehler ist aufgetreten. Bitte versuchen Sie es erneut.';
	@override String invalid_repository({required Object label}) => 'Ungültige Repository-Angabe: ${label}.';
	@override String get invalid_limit => 'Ungültige Ergebnisbegrenzung.';
	@override String get invalid_page => 'Ungültiger Seitenbereich.';
	@override String get record_missing => 'Der angeforderte Datensatz wurde nicht gefunden.';
	@override String get invalid_link_duration => 'Ungültige Dateilinkdauer.';
	@override String get course_file_unavailable => 'Diese Kursdatei ist nicht verfügbar.';
	@override String get upload_failed => 'Der Datei-Upload konnte nicht abgeschlossen werden.';
	@override String get unknown_name => 'Unbekannt';
	@override String get identifier_table => 'Tabelle';
	@override String get identifier_filter_column => 'Filterspalte';
	@override String get identifier_order_column => 'Sortierspalte';
	@override String get identifier_storage_bucket => 'Speicher-Bucket';
}

// Path: registration_failures
class _TranslationsRegistrationFailuresDe extends TranslationsRegistrationFailuresEn {
	_TranslationsRegistrationFailuresDe._(TranslationsDe root) : this._root = root, super.internal(root);

	final TranslationsDe _root; // ignore: unused_field

	// Translations
	@override String get registrationClosed => 'Die Anmeldung ist geschlossen.';
	@override String get priorityWindowNotOpen => 'Die bevorzugte Anmeldung hat noch nicht begonnen.';
	@override String get prerequisiteMissing => 'Eine erforderliche Voraussetzung ist nicht erfüllt.';
	@override String get belowMinimumCredits => 'Die gewählten Leistungspunkte liegen unter der zulässigen Untergrenze.';
	@override String belowPolicyMinimum({required Object credits}) => 'Wählen Sie mindestens ${credits} Leistungspunkte.';
	@override String abovePolicyMaximum({required Object credits}) => 'Wählen Sie höchstens ${credits} Leistungspunkte.';
	@override String get aboveMaximumCredits => 'Die ausgewählten Kurse überschreiten Ihr Kreditlimit.';
	@override String get sectionFull => 'In diesem Abschnitt sind keine Plätze mehr frei.';
	@override String get groupMismatch => 'Die ausgewählte Hauptgruppe ist nicht mehr verfügbar.';
	@override String get sectionMismatch => 'Der ausgewählte Abschnitt ist nicht mehr verfügbar.';
	@override String get scheduleConflict => 'Der veröffentlichte Stundenplan enthält einen Konflikt. Wenden Sie sich an das Studienbüro.';
	@override String get alreadyRegistered => 'Ihre Anmeldung für dieses Semester ist bereits abgeschlossen.';
	@override String get courseUnavailable => 'Ein oder mehrere ausgewählte Kurse sind nicht verfügbar.';
	@override String get unauthorized => 'Bitte melden Sie sich erneut an, um fortzufahren.';
	@override String get forbidden => 'Sie haben keine Berechtigung, die Anmeldung abzuschließen.';
	@override String get conflict => 'Die Anmeldung wurde geändert. Aktualisieren und überprüfen Sie Ihre Auswahl.';
	@override String get network => 'Prüfen Sie Ihre Verbindung und versuchen Sie es erneut.';
	@override String get unknown => 'Die Anmeldung konnte nicht abgeschlossen werden. Versuchen Sie es erneut.';
}

// Path: access
class _TranslationsAccessDe extends TranslationsAccessEn {
	_TranslationsAccessDe._(TranslationsDe root) : this._root = root, super.internal(root);

	final TranslationsDe _root; // ignore: unused_field

	// Translations
	@override String get permission_requests => 'Berechtigungsanträge';
	@override String get permission_requests_empty => 'Sie haben keine Berechtigungsanträge.';
	@override String get permission_request_draft => 'Entwurf';
	@override String get permission_request_submitted => 'Eingereicht';
	@override String get permission_request_withdrawn => 'Zurückgezogen';
	@override String get permission_request_expired => 'Abgelaufen';
	@override String role_parent_add_for({required Object role}) => '${role} als übergeordnete Rolle hinzufügen';
	@override String role_parent_remove_for({required Object role}) => '${role} als übergeordnete Rolle entfernen';
	@override String get role_hierarchy => 'Rollenvererbung';
	@override String get role_parent_empty => 'Keine geeigneten übergeordneten Rollen in diesem Bereich.';
	@override String get role_parent_inherited => 'Geerbt';
	@override String get role_parent_add => 'Übergeordnete Rolle hinzufügen';
	@override String get role_parent_remove => 'Übergeordnete Rolle entfernen';
	@override String get role_catalog => 'Rollenkatalog';
	@override String get role_catalog_empty => 'In diesem Bereich sind keine Rollen definiert.';
	@override String get role_catalog_next => 'Nächste Seite';
	@override String get role_catalog_previous => 'Vorherige Seite';
	@override String get role_catalog_active => 'Aktiv';
	@override String get role_catalog_inactive => 'Inaktiv';
	@override String get transfer_title => 'Übertragung der Plattforminhaberschaft';
	@override String get transfer_request => 'Übertragung anfordern';
	@override String get transfer_accept => 'Inhaberschaft übernehmen';
	@override String get transfer_cancel => 'Übertragung abbrechen';
	@override String get transfer_request_description => 'Gib die bestätigte Kontokennung des Empfängers ein. Der Empfänger muss den Antrag nach Bestätigung mit dem Authenticator annehmen.';
	@override String get transfer_accept_description => 'Mit der Annahme wirst du Systemeigentümer. Die Plattformberechtigung des bisherigen Eigentümers endet.';
	@override String get transfer_cancel_description => 'Der Empfänger kann diesen Antrag anschließend nicht mehr annehmen.';
	@override String get transfer_account_id => 'Kontokennung des Empfängers';
	@override String get transfer_account_invalid => 'Gib eine gültige Kennung für ein anderes Konto ein.';
	@override String get transfer_incoming => 'Eingehende Übertragung';
	@override String get transfer_outgoing => 'Ausgehende Übertragung';
	@override String get transfer_pending => 'Antwort des Empfängers ausstehend';
	@override String get transfer_accepted => 'Angenommen';
	@override String get transfer_cancelled => 'Abgebrochen';
	@override String get transfer_expired => 'Abgelaufen';
	@override String transfer_deadline({required Object date}) => 'Läuft am ${date} ab';
	@override String get verify_authenticator => 'Authenticator bestätigen';
	@override String get authenticator => 'Authenticator';
	@override String get authenticator_code => 'Authenticator-Code';
	@override String get no_verified_authenticator => 'Für dieses Konto ist kein bestätigter Authenticator verfügbar.';
	@override String get authenticator_failed => 'Bestätigung fehlgeschlagen. Versuche einen neuen Code.';
	@override String get create_role => 'Rolle erstellen';
	@override String get create_role_inactive_description => 'Neue Rollen bleiben inaktiv, bis sie separat genehmigt und zugewiesen wurden.';
	@override String get technical_authority => 'Technische Berechtigung';
	@override String get academic_authority => 'Akademische Berechtigung';
	@override String get role_domain => 'Berechtigungsbereich';
	@override String get role_code => 'Rollenkennung';
	@override String get role_code_invalid => 'Verwende 2–63 Kleinbuchstaben, Ziffern oder Unterstriche und beginne mit einem Buchstaben. Wähle einen anderen Namen als system_owner.';
	@override String get role_created => 'Die inaktive Rolle wurde erstellt.';
	@override String get role_step_up_required => 'Zum Erstellen von Rollen ist eine kürzlich per Authenticator bestätigte Sitzung erforderlich.';
	@override String get platform_authority => 'Plattformberechtigung';
	@override String get system_owner => 'Systemeigentümer';
	@override String get reviewer_requests => 'Bewerbungen als Prüfer';
	@override String get no_reviewer_requests => 'Sie haben keine Bewerbungen als Prüfer.';
	@override String get reviewer_request_pending => 'Zur Prüfung eingereicht';
	@override String get reviewer_request_withdrawn => 'Zurückgezogen';
	@override String get withdraw_title => 'Bewerbung zurückziehen';
	@override String get withdraw_confirmation => 'Möchten Sie diese Bewerbung zurückziehen?';
	@override String get withdraw_failed => 'Die Bewerbung konnte nicht zurückgezogen werden. Versuchen Sie es erneut.';
	@override String get previous_requests => 'Vorherige Bewerbungen';
	@override String get next_requests => 'Weitere Bewerbungen';
	@override String get title => 'Mein Zugriff';
	@override String get subtitle => 'Ihre aktuellen Kontorollen und Berechtigungsschlüssel.';
	@override String get roles_title => 'Kontorollen';
	@override String get permissions_title => 'Aktuelle Berechtigungsschlüssel';
	@override String get scope_title => 'So funktioniert der Zugriff';
	@override String get scope_description => 'Kontorollen und Berechtigungsschlüssel garantieren keinen Zugriff auf jeden Datensatz. Der Server prüft jede Aktion und ihren Geltungsbereich. Formelle akademische Befugnisse erfordern gesondert geprüfte institutionelle Nachweise.';
	@override String get no_permissions => 'Für dieses Konto wurden keine Berechtigungsschlüssel zurückgegeben.';
	@override String get unavailable_title => 'Kontozugriff ist nicht verfügbar';
	@override String get unavailable_description => 'Ihre Kontoinformationen müssen vollständig geladen sein und die aktuellen Zugriffsprüfungen bestehen.';
}

// Path: academic_projects
class _TranslationsAcademicProjectsDe extends TranslationsAcademicProjectsEn {
	_TranslationsAcademicProjectsDe._(TranslationsDe root) : this._root = root, super.internal(root);

	final TranslationsDe _root; // ignore: unused_field

	// Translations
	@override String get workspace => 'Akademische Projekte';
	@override String get new_project => 'Neues Projekt';
	@override String get edit_project => 'Entwurf bearbeiten';
	@override String get available => 'Verfügbare Projekte';
	@override String get myTeams => 'Meine Teams';
	@override String get invitations => 'Einladungen';
	@override String get manage => 'Projekte verwalten';
	@override String get search => 'Projekt oder Kurs suchen';
	@override String get project_kind => 'Projektart';
	@override String get all_types => 'Alle Arten';
	@override String get kind_course => 'Kursprojekt';
	@override String get kind_specialization => 'Fachrichtungsprojekt';
	@override String get kind_graduation => 'Abschlussprojekt';
	@override String get kind_general => 'Allgemeines Projekt';
	@override String get study_level => 'Studienstufe';
	@override String get team_size => 'Teamgröße';
	@override String get same_section => 'Gleiche Gruppe und Sektion';
	@override String get same_group => 'Gleiche Gruppe';
	@override String get same_specialization => 'Gleiche Fachrichtung';
	@override String get same_college => 'Gleiche Fakultät';
	@override String get team_scope => 'Teamzulassung';
	@override String get team_rules => 'Teamregeln';
	@override String get min_members => 'Mindestmitglieder';
	@override String get max_members => 'Höchstmitglieder';
	@override String get team_deadline => 'Frist zur Teambildung';
	@override String get submission_deadline => 'Abgabefrist';
	@override String get opens_at => 'Öffnet am';
	@override String get deadlines => 'Termine und Fristen';
	@override String get no_term => 'Kein aktives Semester eingerichtet.';
	@override String get no_projects => 'Keine Projekte verfügbar.';
	@override String get no_teams => 'Noch keine Teams.';
	@override String get no_invitations => 'Noch keine Einladungen.';
	@override String get refresh => 'Aktualisieren';
	@override String get expires => 'Läuft ab';
	@override String get accept => 'Annehmen';
	@override String get decline => 'Ablehnen';
	@override String get title_en => 'Englischer Titel';
	@override String get title_ar => 'Arabischer Titel';
	@override String get description => 'Beschreibung';
	@override String get academic_scope => 'Akademischer Geltungsbereich';
	@override String get course => 'Kurs';
	@override String get department => 'Fachbereich';
	@override String get program => 'Studiengang';
	@override String get all_programs => 'Alle berechtigten Studiengänge';
	@override String get requirements => 'Anforderungen und Anweisungen';
	@override String get deliverables => 'Abgabeleistungen';
	@override String get deliverable_title => 'Name der Abgabeleistung';
	@override String get deliverable_type => 'Abgabeart';
	@override String get type_text => 'Text';
	@override String get type_link => 'HTTPS-Link';
	@override String get type_file => 'Datei';
	@override String get required_field => 'Erforderlich';
	@override String get optional => 'Optional';
	@override String get add_deliverable => 'Abgabeleistung hinzufügen';
	@override String get remove => 'Entfernen';
	@override String get rubric => 'Bewertungsraster';
	@override String get criterion => 'Kriterium';
	@override String get points => 'Maximalpunkte';
	@override String get add_criterion => 'Kriterium hinzufügen';
	@override String get invalid_configuration => 'Geltungsbereich, Teamgröße, Punkte und Fristen prüfen.';
	@override String get save_draft => 'Entwurf speichern';
	@override String get project_details => 'Projektdetails';
	@override String get publish => 'Projekt veröffentlichen';
	@override String get close_project => 'Projekt schließen';
	@override String get cancel_project => 'Projekt abbrechen';
	@override String get confirm_action => 'Bestätigen Sie diese Aktion.';
	@override String get none => 'Keine';
	@override String get create_team => 'Team erstellen';
	@override String get create_team_help => 'Team erstellen und berechtigte Studierende per Matrikelnummer einladen.';
	@override String get team_registration_closed => 'Teambildung geschlossen.';
	@override String get team_name => 'Teamname';
	@override String get minimum_met => 'Mindestgröße erreicht.';
	@override String get minimum_not_met => 'Weitere bestätigte Mitglieder erforderlich.';
	@override String get leader => 'Teamleitung';
	@override String get transfer_leader => 'Leitung übertragen';
	@override String get remove_member => 'Mitglied entfernen';
	@override String get invite_help => 'Genaue Matrikelnummern durch Kommas oder Zeilenumbrüche trennen. Einladungen reservieren keine Plätze.';
	@override String get student_numbers => 'Matrikelnummern';
	@override String get send_invites => 'Einladungen senden';
	@override String get invalid_student_numbers => '1–20 Matrikelnummern eingeben.';
	@override String get team_full => 'Das Team ist voll.';
	@override String get lock => 'Team bestätigen und sperren';
	@override String get disband => 'Team auflösen';
	@override String get leave => 'Team verlassen';
	@override String get revoke_invite => 'Einladung widerrufen';
	@override String get teams => 'Teams';
	@override String get submissions => 'Abgaben';
	@override String get no_submissions => 'Noch keine Abgaben.';
	@override String get submit => 'Projekt abgeben';
	@override String get submit_revision => 'Neue Version abgeben';
	@override String get version => 'Version';
	@override String get grade => 'Bewertung';
	@override String get review => 'Abgabe bewerten';
	@override String get feedback => 'Feedback';
	@override String get invalid_score => 'Punktzahl im zulässigen Bereich eingeben.';
	@override String get https_required => 'Gültigen HTTPS-Link eingeben.';
	@override String get file_not_available => 'Erforderliche Datei-Uploads sind noch nicht verfügbar. Betreuung kontaktieren.';
	@override String get status_draft => 'Entwurf';
	@override String get status_published => 'Veröffentlicht';
	@override String get status_closed => 'Geschlossen';
	@override String get status_cancelled => 'Abgebrochen';
	@override String get status_forming => 'In Bildung';
	@override String get status_locked => 'Bestätigt';
	@override String get status_submitted => 'Abgegeben';
	@override String get status_disbanded => 'Aufgelöst';
	@override String get status_pending => 'Ausstehend';
	@override String get status_accepted => 'Angenommen';
	@override String get status_declined => 'Abgelehnt';
	@override String get status_revoked => 'Widerrufen oder nicht mehr berechtigt';
	@override String get status_expired => 'Abgelaufen';
	@override String get status_unavailable => 'Studierende Person nicht verfügbar oder nicht berechtigt';
	@override String get status_rate_limited => 'Einladungslimit erreicht';
}

// Path: registration_receipt
class _TranslationsRegistrationReceiptDe extends TranslationsRegistrationReceiptEn {
	_TranslationsRegistrationReceiptDe._(TranslationsDe root) : this._root = root, super.internal(root);

	final TranslationsDe _root; // ignore: unused_field

	// Translations
	@override String get request_submitted => 'Registrierungsantrag eingereicht';
	@override String get checking_request => 'Antrag wird geprüft. Nicht erneut einreichen.';
	@override String get schedule_confirmed => 'Stundenplan bestätigt';
	@override String get schedule_waiting_payment => 'Die Stundenplanauswahl wartet auf die Rechnungszahlung.';
	@override String get schedule_payment_review => 'Stundenplan bleibt bis zur Zahlungsprüfung gesperrt.';
	@override String get schedule_finalization => 'Zahlung eingegangen; endgültige Stundenplanbestätigung ausstehend.';
	@override String get schedule_hold_expired => 'Stundenplanreservierung abgelaufen; Antrag bleibt gesperrt.';
	@override String get course_selection => 'Kursauswahl';
	@override String get selection_locked => 'Eingereichte Auswahl ist für dieses Semester gesperrt.';
	@override String get timetable_selection => 'Stundenplanauswahl';
	@override String get hold_help => 'Wenden Sie sich zur Klärung der Rechnung und des Antrags an die Studienverwaltung.';
	@override String get view_invoice => 'Rechnung ansehen';
	@override String get check_status => 'Registrierungsstatus prüfen';
	@override String get request_details => 'Details des eingereichten Antrags';
	@override String get credit_price => 'Preis pro Leistungspunkt';
	@override String get submitted_at => 'Eingereicht am';
	@override String get hold_expires => 'Reservierung läuft ab';
	@override String get submitted_courses => 'Eingereichte Kurse';
}

// Path: onboarding.language
class _TranslationsOnboardingLanguageDe extends TranslationsOnboardingLanguageEn {
	_TranslationsOnboardingLanguageDe._(TranslationsDe root) : this._root = root, super.internal(root);

	final TranslationsDe _root; // ignore: unused_field

	// Translations
	@override String get title => 'Wählen Sie Ihre Sprache';
	@override String get subtitle => 'Wählen Sie Ihre bevorzugte Sprache';
	@override String get english => 'Englisch';
	@override String get arabic => 'Arabisch';
	@override String get german => 'Deutsch';
	@override String get chinese => 'Chinesisch';
	@override String get hint => 'Sie können dies später in den Einstellungen ändern';
}

// Path: onboarding.faculties_directory
class _TranslationsOnboardingFacultiesDirectoryDe extends TranslationsOnboardingFacultiesDirectoryEn {
	_TranslationsOnboardingFacultiesDirectoryDe._(TranslationsDe root) : this._root = root, super.internal(root);

	final TranslationsDe _root; // ignore: unused_field

	// Translations
	@override String get title => 'Unsere Fakultäten';
	@override String get subtitle => 'Entdecken Sie unsere vielfältigen akademischen Abteilungen';
}

// Path: onboarding.style
class _TranslationsOnboardingStyleDe extends TranslationsOnboardingStyleEn {
	_TranslationsOnboardingStyleDe._(TranslationsDe root) : this._root = root, super.internal(root);

	final TranslationsDe _root; // ignore: unused_field

	// Translations
	@override String get title => 'Wählen Sie Ihren Stil';
	@override String get subtitle => 'Wählen Sie das Interface-Design, das Sie bevorzugen';
	@override late final _TranslationsOnboardingStyleClassicDe classic = _TranslationsOnboardingStyleClassicDe._(_root);
	@override late final _TranslationsOnboardingStyleGlassDe glass = _TranslationsOnboardingStyleGlassDe._(_root);
}

// Path: onboarding.theme
class _TranslationsOnboardingThemeDe extends TranslationsOnboardingThemeEn {
	_TranslationsOnboardingThemeDe._(TranslationsDe root) : this._root = root, super.internal(root);

	final TranslationsDe _root; // ignore: unused_field

	// Translations
	@override String get title => 'Wählen Sie ein Thema';
	@override String get subtitle => 'Hell oder dunkel, Ihre Wahl';
	@override String get light => 'Hell';
	@override String get dark => 'Dunkel';
}

// Path: auth.splash
class _TranslationsAuthSplashDe extends TranslationsAuthSplashEn {
	_TranslationsAuthSplashDe._(TranslationsDe root) : this._root = root, super.internal(root);

	final TranslationsDe _root; // ignore: unused_field

	// Translations
	@override String get welcome_prefix => 'Willkommen,';
}

// Path: auth.guest_registration
class _TranslationsAuthGuestRegistrationDe extends TranslationsAuthGuestRegistrationEn {
	_TranslationsAuthGuestRegistrationDe._(TranslationsDe root) : this._root = root, super.internal(root);

	final TranslationsDe _root; // ignore: unused_field

	// Translations
	@override String get title => 'Gästekonto erstellen';
	@override String get subtitle => 'Gästekonten haben nur Zugriff auf öffentliche Hochschulinformationen.';
	@override String get full_name => 'Vollständiger Name';
	@override String get email => 'Hochschul-E-Mail';
	@override String get password => 'Passwort';
	@override String get confirm_password => 'Passwort bestätigen';
	@override String get submit => 'Gästekonto erstellen';
	@override String get validation => 'Füllen Sie alle Felder aus und verwenden Sie eine gültige @horus.edu.eg-Adresse.';
	@override String get password_mismatch => 'Die Passwörter stimmen nicht überein.';
	@override String get request_failed => 'Konto konnte nicht erstellt werden. Prüfen Sie Ihre Angaben und versuchen Sie es erneut.';
	@override String get already_have_account => 'Schon registriert? Anmelden';
	@override String get confirmation_required => 'Bestätigen Sie Ihr Konto per E-Mail, bevor Sie sich anmelden.';
}

// Path: auth.access_pending
class _TranslationsAuthAccessPendingDe extends TranslationsAuthAccessPendingEn {
	_TranslationsAuthAccessPendingDe._(TranslationsDe root) : this._root = root, super.internal(root);

	final TranslationsDe _root; // ignore: unused_field

	// Translations
	@override String get title => 'Zugriff ausstehend';
	@override String get body => 'Dieses Konto hat keine aktive Hochschulrolle. Wenden Sie sich an den Hochschulsupport, wenn Sie dies für einen Fehler halten.';
	@override String get sign_out => 'Abmelden';
	@override String get profile_missing => 'Dieses Konto ist keinem Horus-Profil zugeordnet. Wenden Sie sich an den Hochschulsupport.';
	@override String get profile_load_failed => 'Horus konnte die Kontoberechtigungen nicht laden. Prüfen Sie die Verbindung und melden Sie sich erneut an.';
}

// Path: auth.login
class _TranslationsAuthLoginDe extends TranslationsAuthLoginEn {
	_TranslationsAuthLoginDe._(TranslationsDe root) : this._root = root, super.internal(root);

	final TranslationsDe _root; // ignore: unused_field

	// Translations
	@override String get welcome => 'Willkommen zurück';
	@override String get subtitle => 'Melden Sie sich an, um fortzufahren';
	@override String get email => 'E-Mail';
	@override String get email_hint => 'Geben Sie Ihre Hochschul-E-Mail oder Ihren Benutzernamen ein';
	@override String get password => 'Passwort';
	@override String get required_fields => 'Geben Sie E-Mail-Adresse und Passwort ein.';
	@override String get invalid_email => 'Verwenden Sie eine gültige Hochschuladresse mit @horus.edu.eg.';
	@override String get sign_in_failed => 'Anmeldung nicht möglich. Prüfen Sie Ihre Daten und versuchen Sie es erneut.';
	@override String get forgot_password => 'Passwort vergessen?';
	@override String get submit => 'Anmelden';
	@override String get guest => 'Als Gast stöbern';
	@override String get email_not_confirmed => 'Bestätigen Sie Ihre E-Mail-Adresse, bevor Sie sich anmelden.';
	@override String get network_error => 'Horus ist nicht erreichbar. Prüfen Sie Ihre Verbindung und versuchen Sie es erneut.';
	@override String get too_many_attempts => 'Zu viele Anmeldeversuche. Warten Sie kurz und versuchen Sie es erneut.';
	@override String get account_unavailable => 'Dieses Konto kann sich nicht anmelden. Wenden Sie sich an den Hochschulsupport.';
}

// Path: auth.forgot_password
class _TranslationsAuthForgotPasswordDe extends TranslationsAuthForgotPasswordEn {
	_TranslationsAuthForgotPasswordDe._(TranslationsDe root) : this._root = root, super.internal(root);

	final TranslationsDe _root; // ignore: unused_field

	// Translations
	@override String get title => 'Passwort vergessen';
	@override String get subtitle => 'Wählen Sie eine Wiederherstellungsmethode';
	@override String get method_online => 'Online-Anfrage';
	@override String get phone_label => 'Telefonnummer';
	@override String get upload_id => 'ID-Foto hochladen';
	@override String get upload_id_hint => 'Tippen Sie, um ein klares Foto Ihres Universitätsausweises hochzuladen';
	@override String get submit => 'Anfrage absenden';
	@override String get back => 'Zurück zum Login';
	@override String get error_empty_phone => 'Bitte geben Sie Ihre Telefonnummer ein';
	@override String get error_empty_email => 'Bitte geben Sie Ihre E-Mail ein';
	@override String get error_no_id => 'Bitte laden Sie Ihr ID-Foto hoch';
	@override String get success => 'Anfrage erfolgreich gesendet';
	@override String get id_uploaded => 'ID hochgeladen';
	@override String get choose_account_recovery_method => 'Wählen Sie die Methode zur Kontowiederherstellung';
	@override String get back_to_login => 'Zurück zum Anmelden';
}

// Path: auth.password_policy
class _TranslationsAuthPasswordPolicyDe extends TranslationsAuthPasswordPolicyEn {
	_TranslationsAuthPasswordPolicyDe._(TranslationsDe root) : this._root = root, super.internal(root);

	final TranslationsDe _root; // ignore: unused_field

	// Translations
	@override String get requirements => 'Verwende mindestens 12 Zeichen mit englischen Groß- und Kleinbuchstaben, einer Zahl und einem Sonderzeichen (zum Beispiel ! oder @).';
	@override String get rejected => 'Der Server hat dieses Passwort abgelehnt. Wähle ein stärkeres Passwort, das die Anforderungen erfüllt.';
	@override String get network_error => 'Das Passwort konnte nicht geändert werden. Prüfe deine Verbindung und versuche es erneut.';
	@override String get rate_limited => 'Zu viele Anfragen. Warte einen Moment und versuche es erneut.';
	@override String get sign_in_again => 'Melde dich erneut an, bevor du dein Passwort änderst.';
	@override String get not_allowed => 'Du kannst dein Passwort derzeit nicht ändern. Wende dich an den Universitätssupport.';
	@override String get update_failed => 'Das Passwort konnte nicht geändert werden. Versuche es erneut.';
}

// Path: auth.recovery
class _TranslationsAuthRecoveryDe extends TranslationsAuthRecoveryEn {
	_TranslationsAuthRecoveryDe._(TranslationsDe root) : this._root = root, super.internal(root);

	final TranslationsDe _root; // ignore: unused_field

	// Translations
	@override String get intro => 'Konto wiederherstellen';
	@override String get identity => 'Kontodaten';
	@override String get student_id => 'Universitäre Studierendennummer';
	@override String get phone => 'Bestätigte Telefonnummer (+Ländervorwahl)';
	@override String get email => 'Vollständige registrierte E-Mail';
	@override String get kContinue => 'Weiter';
	@override String get image => 'Universitätsausweis';
	@override String get image_hint => 'Wähle ein klares JPEG-, PNG- oder WebP-Bild (maximal 5 MB). Du kannst es vor dem Fortfahren ersetzen.';
	@override String get choose_image => 'Bild auswählen';
	@override String get replace_image => 'Bild ersetzen';
	@override String get send_code => 'Zur SMS-Bestätigung';
	@override String get code => 'SMS-Bestätigungscode';
	@override String get code_hint => 'Wenn deine Angaben zu einem aktiven Konto mit bestätigter Telefonnummer passen, kommt dort ein Code an. Andernfalls wende dich an die Universitäts-IT.';
	@override String get verify => 'Code bestätigen';
	@override String get resend => 'Code erneut senden';
	@override String get password => 'Neues Passwort';
	@override String get confirm_password => 'Neues Passwort bestätigen';
	@override String get set_password => 'Neues Passwort festlegen';
	@override String get success_title => 'Passwort geändert';
	@override String get success_body => 'Dein Passwort wurde geändert. Melde dich mit dem neuen Passwort an.';
	@override String get login => 'Zur Anmeldung';
	@override String get it_title => 'Hilfe durch die Universitäts-IT?';
	@override String get it_body => 'Wenn du keinen Code an deine zuvor bestätigte Nummer empfangen kannst, besuche die Universitäts-IT mit deinem Ausweis.';
	@override String get invalid_identity => 'Gib deine vollständige E-Mail, Studierendennummer und bestätigte Telefonnummer im internationalen Format ein.';
	@override String get invalid_image => 'Wähle ein gültiges Bild mit höchstens 5 MB.';
	@override String get missing_image => 'Wähle zuerst ein Bild deines Universitätsausweises.';
	@override String get invalid_code => 'Gib den sechsstelligen Code ein.';
	@override String get password_mismatch => 'Die Passwörter stimmen nicht überein.';
	@override String get service_error => 'Die Wiederherstellung ist nicht verfügbar. Versuche es später oder kontaktiere die Universitäts-IT.';
	@override String get code_error => 'Der Code ist ungültig oder abgelaufen. Versuche es erneut oder fordere einen neuen an.';
	@override String get reset_error => 'Diese Anfrage ist abgelaufen oder wurde bereits verwendet. Beginne erneut.';
	@override String get rate_limited => 'Zu viele Versuche. Warte vor dem nächsten Versuch.';
	@override String get pending => 'Prüfe deine zuvor bestätigte Telefonnummer, falls deine Angaben übereinstimmen.';
	@override String get cancel => 'Wiederherstellung abbrechen';
}

// Path: auth.experience
class _TranslationsAuthExperienceDe extends TranslationsAuthExperienceEn {
	_TranslationsAuthExperienceDe._(TranslationsDe root) : this._root = root, super.internal(root);

	final TranslationsDe _root; // ignore: unused_field

	// Translations
	@override String get hero_eyebrow => 'Horus-Universität';
	@override String get hero_title => 'Willkommen an der Smart University';
	@override String get hero_body => 'Melden Sie sich an, um fortzufahren';
	@override String get welcome_title => 'Studentenportal';
	@override String get welcome_body => 'Willkommen an der Smart University';
	@override String get welcome_back_body => 'Melden Sie sich an, um fortzufahren';
	@override String get sign_in_title => 'Anmelden';
	@override String get feature_learning => 'Kurse';
	@override String get feature_community => 'Nachrichten';
	@override String get enter_app => 'Loslegen';
	@override String get confirm_email_title => 'Prüfen Sie Ihr Postfach';
	@override String get automatic_preferences => 'Sprache und Darstellung folgen standardmäßig Ihrem Gerät.';
	@override String greeting({required Object name}) => 'Hallo, ${name}';
	@override String get recovery_body => 'Bestätigen Sie Ihre Identität und den Code, um ein neues Passwort festzulegen.';
	@override String recovery_progress({required Object current, required Object total}) => 'Schritt ${current} von ${total}';
	@override String get email_domain => '@horus.edu.eg';
}

// Path: home.tabs
class _TranslationsHomeTabsDe extends TranslationsHomeTabsEn {
	_TranslationsHomeTabsDe._(TranslationsDe root) : this._root = root, super.internal(root);

	final TranslationsDe _root; // ignore: unused_field

	// Translations
	@override String get home => 'Startseite';
	@override String get search => 'Suche';
	@override String get notifications => 'Benachrichtigungen';
	@override String get profile => 'Profil';
	@override String get student => 'Student';
	@override String get colleges => 'Hochschulen';
}

// Path: settings.sections
class _TranslationsSettingsSectionsDe extends TranslationsSettingsSectionsEn {
	_TranslationsSettingsSectionsDe._(TranslationsDe root) : this._root = root, super.internal(root);

	final TranslationsDe _root; // ignore: unused_field

	// Translations
	@override String get account => 'Konto';
	@override String get display => 'Anzeige';
	@override String get notifications => 'Benachrichtigungen';
	@override String get about => 'Über';
}

// Path: settings.tiles
class _TranslationsSettingsTilesDe extends TranslationsSettingsTilesEn {
	_TranslationsSettingsTilesDe._(TranslationsDe root) : this._root = root, super.internal(root);

	final TranslationsDe _root; // ignore: unused_field

	// Translations
	@override String get edit_profile => 'Profil bearbeiten';
	@override String get change_password => 'Passwort ändern';
	@override String get dark_mode => 'Dunkelmodus';
	@override String get language => 'Sprache';
	@override String get ui_style => 'UI-Stil';
	@override String get app_notifications => 'App-Benachrichtigungen';
	@override String get test_notifications => 'Benachrichtigungen testen';
	@override String get about_app => 'Über die App';
	@override String get privacy_policy => 'Datenschutzrichtlinie';
	@override String get logout => 'Abmelden';
}

// Path: settings.messages
class _TranslationsSettingsMessagesDe extends TranslationsSettingsMessagesEn {
	_TranslationsSettingsMessagesDe._(TranslationsDe root) : this._root = root, super.internal(root);

	final TranslationsDe _root; // ignore: unused_field

	// Translations
	@override String get switching_theme => 'Thema wird gewechselt...';
	@override String get changing_language => 'Sprache wird geändert...';
	@override String get rebuilding_design => 'Design-System wird neu aufgebaut...';
}

// Path: colleges.details
class _TranslationsCollegesDetailsDe extends TranslationsCollegesDetailsEn {
	_TranslationsCollegesDetailsDe._(TranslationsDe root) : this._root = root, super.internal(root);

	final TranslationsDe _root; // ignore: unused_field

	// Translations
	@override String get dean => 'Dekan der Fakultät';
	@override String get staff => 'Lehrpersonal';
	@override String get view_all => 'Alle anzeigen';
	@override String get departments => 'Abteilungen';
	@override String get explore_majors => 'Verfügbare Majors erkunden';
	@override String get majors => 'Majors';
	@override String get dean_title => 'Der Dekan';
	@override String get staff_member => 'Mitarbeiter';
	@override String get vice_dean => 'Vizedekan';
	@override String get head_of_dept => 'Abteilungsleiter';
	@override String get assoc_prof => 'Assoc. Prof.';
	@override String get academic_statistics => 'Akademische Statistik';
	@override String get students => 'Studenten';
	@override String get academic_staff => 'Lehrpersonal';
	@override String get teaching_assistants => 'Assistenten';
	@override String get published_articles => 'Veröffentlichte Artikel';
}

// Path: colleges.departments
class _TranslationsCollegesDepartmentsDe extends TranslationsCollegesDepartmentsEn {
	_TranslationsCollegesDepartmentsDe._(TranslationsDe root) : this._root = root, super.internal(root);

	final TranslationsDe _root; // ignore: unused_field

	// Translations
	@override String get medical_laboratories_technology => 'Medizinische Labortechnologie';
	@override String get radiology_and_imaging_technology => 'Radiologie und Bildgebungstechnologie';
	@override String get respiratory_care_technology => 'Atemwegspflege-Technologie';
	@override String get dental_prosthetics_technology => 'Zahnprothetische Technologie';
	@override String get health_administration_and_informatics_technology => 'Gesundheitsverwaltung & Informatik';
	@override String get accounting => 'Rechnungswesen';
	@override String get business_management => 'Unternehmensführung';
	@override String get economics => 'Wirtschaftswissenschaften';
	@override String get marketing => 'Marketing';
	@override String get accounting_program_english => 'Rechnungswesen (Englisch)';
	@override String get business_administration_program_english => 'Betriebswirtschaft (Englisch)';
	@override String get basic_sciences_in_dentistry => 'Grundlagen der Zahnmedizin';
	@override String get basic_medical_and_clinical_sciences => 'Medizinische Grundlagen';
	@override String get oral_and_maxillofacial_surgery => 'Mund-Kiefer-Gesichtschirurgie';
	@override String get orthodontics_and_pediatric_dentistry => 'Kieferorthopädie & Kinderzahnheilkunde';
	@override String get periodontics_and_oral_medicine => 'Parodontologie & Oralmedizin';
	@override String get prosthodontics => 'Prothetik';
	@override String get conservative_dentistry_and_endodontics => 'Konservierende Zahnheilkunde';
	@override String get architectural_engineering => 'Architektur';
	@override String get basic_sciences => 'Grundlagenwissenschaften';
	@override String get civil_engineering => 'Bauingenieurwesen';
	@override String get mechanical_engineering => 'Maschinenbau';
	@override String get electrical_engineering => 'Elektrotechnik';
	@override String get artificial_intelligence_engineering => 'KI-Ingenieurwesen';
	@override String get interior_design_and_architecture => 'Innenarchitektur';
	@override String get furniture_design_and_production_technology => 'Möbeldesign-Technologie';
	@override String get graphics_and_digital_arts => 'Grafik und digitale Kunst';
	@override String get animation_and_multimedia => 'Animation und Multimedia';
	@override String get medical_education => 'Medizinische Ausbildung';
	@override String get histology_and_cell_biology => 'Histologie und Zellbiologie';
	@override String get clinical_pharmacy => 'Klinische Pharmazie';
	@override String get human_anatomy_and_embryology => 'Anatomie und Embryologie';
	@override String get medical_physiology => 'Medizinische Physiologie';
	@override String get medical_microbiology_and_immunology => 'Mikrobiologie & Immunologie';
	@override String get forensic_medicine_and_toxicology => 'Forensik & Toxikologie';
	@override String get community_medicine_and_public_health => 'Gemeinschaftsmedizin & Gesundheit';
	@override String get biochemistry => 'Biochemie';
	@override String get pathology => 'Pathologie';
	@override String get english_language_program => 'Englisch-Sprachprogramm';
	@override String get german_language_program => 'Deutsch-Sprachprogramm';
	@override String get chinese_language_program => 'Chinesisch-Sprachprogramm';
	@override String get french_department => 'Französische Abteilung';
	@override String get translation_department => 'Übersetzungsabteilung';
	@override String get pharmaceutical_chemistry => 'Pharmazeutische Chemie';
	@override String get pharmacology_and_biochemistry => 'Pharmakologie & Biochemie';
	@override String get pharmacognosy => 'Pharmakognosie';
	@override String get microbiology_and_immunology => 'Mikrobiologie & Immunologie';
	@override String get pharmaceutical_technology => 'Pharmazeutische Technologie';
	@override String get pharmacy_practice => 'Pharmaziepraxis';
	@override String get basic_sciences_pt => 'Grundwissenschaften PT';
	@override String get biomechanics => 'Biomechanik';
	@override String get pt_internal_medicine_and_geriatrics => 'PT für Innere Medizin & Geriatrie';
	@override String get pt_womens_health => 'PT für Frauengesundheit';
	@override String get pt_surgery_and_integumentary => 'PT für Chirurgie';
	@override String get pt_orthopedics => 'PT für Orthopädie';
	@override String get pt_neurology => 'PT für Neurologie';
	@override String get pt_pediatrics => 'PT für Pädiatrie';
	@override String get artificial_biomedical_computing => 'KI-Biomedizinisches Computing';
	@override String get artificial_cybersecurity => 'KI-Cybersicherheit';
	@override String get ai_and_data_science => 'KI & Datenwissenschaft';
	@override String get ai_for_robotics => 'KI für Robotik';
	@override String get smart_systems => 'Intelligente Systeme';
}

// Path: transcript.overview
class _TranslationsTranscriptOverviewDe extends TranslationsTranscriptOverviewEn {
	_TranslationsTranscriptOverviewDe._(TranslationsDe root) : this._root = root, super.internal(root);

	final TranslationsDe _root; // ignore: unused_field

	// Translations
	@override String get gpa => 'Gesamt-GPA';
	@override String get credits => 'Erworbene Credits';
	@override String get standing => 'Status';
	@override String get active => 'Guter Status';
}

// Path: transcript.semester
class _TranslationsTranscriptSemesterDe extends TranslationsTranscriptSemesterEn {
	_TranslationsTranscriptSemesterDe._(TranslationsDe root) : this._root = root, super.internal(root);

	final TranslationsDe _root; // ignore: unused_field

	// Translations
	@override String get fall => 'Herbstsemester';
	@override String get spring => 'Frühlingssemester';
	@override String get summer => 'Sommersemester';
}

// Path: transcript.course
class _TranslationsTranscriptCourseDe extends TranslationsTranscriptCourseEn {
	_TranslationsTranscriptCourseDe._(TranslationsDe root) : this._root = root, super.internal(root);

	final TranslationsDe _root; // ignore: unused_field

	// Translations
	@override String get grade => 'Note';
	@override String get credits => 'Credits';
	@override late final _TranslationsTranscriptCourseStatusDe status = _TranslationsTranscriptCourseStatusDe._(_root);
}

// Path: academic_progress.categories
class _TranslationsAcademicProgressCategoriesDe extends TranslationsAcademicProgressCategoriesEn {
	_TranslationsAcademicProgressCategoriesDe._(TranslationsDe root) : this._root = root, super.internal(root);

	final TranslationsDe _root; // ignore: unused_field

	// Translations
	@override String get university => 'Universitätsanforderungen';
	@override String get faculty => 'Fakultätsanforderungen';
	@override String get major => 'Hauptfachanforderungen';
	@override String get electives => 'Wahlfächer';
	@override String get university_name => 'Horus-Universität';
}

// Path: academic_progress.status
class _TranslationsAcademicProgressStatusDe extends TranslationsAcademicProgressStatusEn {
	_TranslationsAcademicProgressStatusDe._(TranslationsDe root) : this._root = root, super.internal(root);

	final TranslationsDe _root; // ignore: unused_field

	// Translations
	@override String get completed => 'Abgeschlossen';
	@override String get in_progress => 'In Arbeit';
	@override String get remaining => 'Verbleibend';
	@override String get requirement_met => 'Anforderung erfüllt';
}

// Path: action_plan.status
class _TranslationsActionPlanStatusDe extends TranslationsActionPlanStatusEn {
	_TranslationsActionPlanStatusDe._(TranslationsDe root) : this._root = root, super.internal(root);

	final TranslationsDe _root; // ignore: unused_field

	// Translations
	@override String get planned => 'Geplant';
	@override String get enrolled => 'Eingeschrieben';
	@override String get passed => 'Bestanden';
	@override String get failed => 'Nicht bestanden';
	@override String get withdrawn => 'Zurückgezogen';
	@override String get unknown => 'Status nicht verfügbar';
}

// Path: course_workspace.s2_grades
class _TranslationsCourseWorkspaceS2GradesDe extends TranslationsCourseWorkspaceS2GradesEn {
	_TranslationsCourseWorkspaceS2GradesDe._(TranslationsDe root) : this._root = root, super.internal(root);

	final TranslationsDe _root; // ignore: unused_field

	// Translations
	@override String get intro => 'Noteneingabe für Lehrkräfte in diesem Kurs und Semester. Studierendenergebnisse bleiben bis zu einer späteren S2-Phase nicht verfügbar.';
	@override String get not_configured => 'Für diesen Kurs ist im aktuellen Semester kein Bewertungskontext eingerichtet.';
	@override String get permission_denied => 'Sie haben keinen Zugriff auf diesen Bewertungskontext.';
	@override String get load_error => 'Noten konnten nicht geladen werden. Bitte erneut versuchen.';
	@override String get draft => 'Entwurf';
	@override String get submitted => 'Eingereicht — Bearbeitung gesperrt';
	@override String get returned => 'Zurückgegeben — Bearbeitung möglich';
	@override String get published => 'Veröffentlicht — Bearbeitung gesperrt';
	@override String get structure => 'Notenstruktur';
	@override String get component => 'Komponente';
	@override String get maximum => 'Maximalpunktzahl';
	@override String get kind => 'Komponententyp';
	@override String get standard => 'Standard';
	@override String get final_exam => 'Abschlussprüfung';
	@override String get add_component => 'Komponente hinzufügen';
	@override String get update_component => 'Komponente speichern';
	@override String get delete_component => 'Komponente löschen';
	@override String get component_en => 'Komponentenname (Englisch)';
	@override String get component_ar => 'Komponentenname (Arabisch)';
	@override String get component_key => 'Komponentenschlüssel';
	@override String get order => 'Anzeigereihenfolge';
	@override String get total => 'Strukturgesamtwert';
	@override String get student_marks => 'Studierendennoten';
	@override String get not_entered => 'Nicht eingetragen';
	@override String get absent => 'Abwesenheit bei Abschlussprüfung';
	@override String get clear_absence => 'Abwesenheit aufheben';
	@override String get save_marks => 'Noten speichern';
	@override String get submit => 'Zur akademischen Prüfung einreichen';
	@override String get resubmit => 'Erneut zur akademischen Prüfung einreichen';
	@override String get submit_confirm => 'Alle Noten für diesen Kurs und dieses Semester einreichen? Danach können Lehrende die Noten nicht mehr bearbeiten.';
	@override String get cancel => 'Abbrechen';
	@override String get confirm => 'Einreichung bestätigen';
	@override String get incomplete => 'Unvollständig — jede Komponentennote ist erforderlich oder eine autorisierte Prüfungsabwesenheit muss erfasst werden.';
	@override String get ready => 'Vollständig';
	@override String get invalid => 'Ungültig';
	@override String get no_students => 'Keine genehmigten Studienversuche für diesen Kurs und dieses Semester.';
	@override String get student => 'Studierende';
	@override String get marks_saved => 'Noten wurden serverseitig gespeichert.';
	@override String get structure_saved => 'Notenstruktur gespeichert.';
	@override String get submitted_ok => 'Noten eingereicht. Bearbeitung ist gesperrt.';
	@override String get invalid_precision => 'Es sind höchstens zwei Dezimalstellen zulässig.';
	@override String get invalid_number => 'Geben Sie eine nicht negative Note innerhalb des Komponentenmaximums ein.';
	@override String get server_error => 'Änderung konnte nicht gespeichert werden. Berechtigung und Werte prüfen und neu laden.';
	@override String get reload => 'Neu laden';
	@override String get preview => 'Servervorschau';
	@override String get status => 'Prüfstatus';
	@override String get gpa_preview_notice => 'Dies ist eine Entwurfsvorschau für Lehrkräfte, kein veröffentlichtes Ergebnis.';
	@override String get locked => 'Dieser Bewertungskontext ist schreibgeschützt.';
	@override String get no_context => 'Für diesen Kurs und dieses Semester sind noch keine Noten eingerichtet.';
	@override String get select_student => 'Studierende auswählen';
	@override String get student_total => 'Numerische Gesamtpunktzahl';
	@override String get abs_status => 'Abwesenheit bei Abschlussprüfung erfasst';
	@override String get future_student => 'Veröffentlichte Studierendennoten sind in einer späteren S2-Phase verfügbar.';
	@override String get manage_structure => 'Struktur bearbeiten';
	@override String get enter_marks => 'Noteneingabe';
	@override String get save => 'Speichern';
	@override String get edit => 'Bearbeiten';
	@override String get remove => 'Entfernen';
	@override String get not_classified => 'Für die Klassifizierung dieser Punktzahl ist eine spätere S2-Entscheidung erforderlich.';
	@override String get batch_too_large => 'Speichern Sie höchstens 500 geänderte Noten gleichzeitig.';
	@override String get manage_ta_access => 'TA-Zugriff verwalten';
	@override String get no_assigned_tas => 'Diesem Kurs und Semester sind keine Lehrassistenten zugewiesen.';
	@override String get ta_access_saved => 'Der Komponentenzugriff wurde aktualisiert.';
}

// Path: attendance.subjects
class _TranslationsAttendanceSubjectsDe extends TranslationsAttendanceSubjectsEn {
	_TranslationsAttendanceSubjectsDe._(TranslationsDe root) : this._root = root, super.internal(root);

	final TranslationsDe _root; // ignore: unused_field

	// Translations
	@override String get machine_learning => 'Maschinelles Lernen';
	@override String get ai => 'Künstliche Intelligenz';
	@override String get ethics => 'Ethik in der IT';
	@override String get calculus => 'Erweiterte Analysis';
}

// Path: professor.stats
class _TranslationsProfessorStatsDe extends TranslationsProfessorStatsEn {
	_TranslationsProfessorStatsDe._(TranslationsDe root) : this._root = root, super.internal(root);

	final TranslationsDe _root; // ignore: unused_field

	// Translations
	@override String get groups => 'Gruppen';
	@override String get students => 'Gesamtzahl der Studierenden';
	@override String get rating => 'Bewertung';
	@override String get tas => 'Lehrassistenten';
	@override String get shared_files => 'Freigegebene Dateien';
	@override String get office_hours => 'Bürozeiten';
}

// Path: professor.quick_actions
class _TranslationsProfessorQuickActionsDe extends TranslationsProfessorQuickActionsEn {
	_TranslationsProfessorQuickActionsDe._(TranslationsDe root) : this._root = root, super.internal(root);

	final TranslationsDe _root; // ignore: unused_field

	// Translations
	@override String get urgent => 'Dringend';
	@override String get message => 'Nachricht';
	@override String get upload => 'Hochladen';
	@override String get action_clicked => 'Angeklickt';
}

// Path: professor.profile
class _TranslationsProfessorProfileDe extends TranslationsProfessorProfileEn {
	_TranslationsProfessorProfileDe._(TranslationsDe root) : this._root = root, super.internal(root);

	final TranslationsDe _root; // ignore: unused_field

	// Translations
	@override String get urgent_announcements => 'Dringende Ankündigungen';
	@override String get teaching_assistants => 'Lehrassistenten';
	@override String get shared_resources => 'Gemeinsame Ressourcen';
	@override String get office_hours => 'Bürozeiten';
}

// Path: roles.categories
class _TranslationsRolesCategoriesDe extends TranslationsRolesCategoriesEn {
	_TranslationsRolesCategoriesDe._(TranslationsDe root) : this._root = root, super.internal(root);

	final TranslationsDe _root; // ignore: unused_field

	// Translations
	@override String get student_affairs => 'Studentenangelegenheiten';
	@override String get academic_leadership => 'Akademische Führung';
	@override String get facilities_security => 'Einrichtungen und Sicherheit';
	@override String get teaching_staff => 'Lehrpersonal';
	@override String get external_roles => 'Externe Rollen';
	@override String get student_roles => 'Schülerrollen';
}

// Path: roles.names
class _TranslationsRolesNamesDe extends TranslationsRolesNamesEn {
	_TranslationsRolesNamesDe._(TranslationsDe root) : this._root = root, super.internal(root);

	final TranslationsDe _root; // ignore: unused_field

	// Translations
	@override String get rector => 'Rektor / Präsident';
	@override String get academic_coordinator => 'Akademischer Koordinator';
	@override String get department_head => 'Abteilungsleiter';
	@override String get professor => 'Professor / Dozent';
	@override String get teaching_assistant => 'Lehrassistent';
	@override String get dean => 'Dean';
	@override String get academic_advisor => 'Akademischer Berater';
	@override String get registrar_officer => 'Standesbeamter';
	@override String get lecturer => 'Dozent';
	@override String get regular_student => 'Regulärer Student';
	@override String get librarian => 'Bibliothekar';
	@override String get student => 'Student';
	@override String get class_representative => 'Klassensprecher';
	@override String get freshman => 'Erstsemester';
	@override String get alumni => 'Alumni';
	@override String get dorm_supervisor => 'Wohnheimleiter';
	@override String get security_officer => 'Sicherheitsbeauftragter';
	@override String get parent => 'Elternteil/Erziehungsberechtigter';
	@override String get guest => 'Gast';
	@override String get recruiter => 'Personalvermittler';
	@override String get assistant_hod => 'Stellvertretende Abteilungsleitung';
}

// Path: roles.descriptions
class _TranslationsRolesDescriptionsDe extends TranslationsRolesDescriptionsEn {
	_TranslationsRolesDescriptionsDe._(TranslationsDe root) : this._root = root, super.internal(root);

	final TranslationsDe _root; // ignore: unused_field

	// Translations
	@override String get department_head => 'Leiter einer wissenschaftlichen Abteilung';
	@override String get rector => 'Universitätspräsident mit voller akademischer Aufsicht';
	@override String get dean => 'Leiter einer Hochschule/Fakultät';
	@override String get teaching_assistant => 'Unterstützt Professoren bei der Benotung, Laboren und Tutorials';
	@override String get academic_coordinator => 'Koordiniert akademische Programme und Terminplanung';
	@override String get professor => 'Fakultätsmitglied, das Kurse unterrichtet und verwaltet';
	@override String get librarian => 'Verwaltet Bibliotheksressourcen und -materialien';
	@override String get academic_advisor => 'Führt Studierende durch die akademische Planung';
	@override String get freshman => 'Studienanfänger mit eingeschränktem Systemzugriff';
	@override String get lecturer => 'Lehrt Kurse ohne volle Professorenprivilegien';
	@override String get registrar_officer => 'Verwaltet die Einschreibung und Registrierung von Studenten';
	@override String get regular_student => 'Vollständiger Student mit allen üblichen akademischen Privilegien';
	@override String get alumni => 'Absolvent mit eingeschränktem Zugang';
	@override String get student => 'Allgemeine Schülerrolle';
	@override String get security_officer => 'Campussicherheit und Zugangskontrolle';
	@override String get class_representative => 'Schülerführer, der die Klassengemeinschaft vertritt';
	@override String get parent => 'Kann den Fortschritt und die Noten der verknüpften Schüler anzeigen';
	@override String get dorm_supervisor => 'Verwaltet den Betrieb der Studentenwohnheime';
	@override String get guest => 'Temporärer Besucher mit minimalem Zugang';
	@override String get recruiter => 'Externe Rekrutierungsorganisation';
	@override String get assistant_hod => 'Unterstützt die Leitung einer akademischen Abteilung';
}

// Path: shared.tutorial_guides
class _TranslationsSharedTutorialGuidesDe extends TranslationsSharedTutorialGuidesEn {
	_TranslationsSharedTutorialGuidesDe._(TranslationsDe root) : this._root = root, super.internal(root);

	final TranslationsDe _root; // ignore: unused_field

	// Translations
	@override String get intro => 'Wähle einen Bereich, um seine Anleitung zu lesen und ihn zu öffnen. Die verfügbaren Bereiche richten sich nach deinen Kontoberechtigungen.';
	@override String get feed => 'Lies Beiträge im Feed. Öffne einen Beitrag, um seine Kommentare zu lesen. Verfügbare Veröffentlichungsaktionen hängen von deinen Berechtigungen ab.';
	@override String get messages => 'Öffne Nachrichten, um deine Unterhaltungen zu sehen. Wähle eine Unterhaltung, um den Verlauf zu lesen und eine Textnachricht zu senden.';
	@override String get courses => 'Öffne Kurse und wähle einen Kurs, um seinen Arbeitsbereich zu betreten. Die verfügbaren Abschnitte zeigen Materialien, Stundenplan und erlaubte Kursaktivitäten.';
	@override String get university => 'Öffne Universität für akademische Dienste, Unterlagen, Finanzen und Verzeichnis. Verfügbare Dienste und Vorgänge hängen von deinen Berechtigungen ab.';
	@override String get more => 'Öffne Profil / Mehr für Konto, Einstellungen und Hilfe. Wähle unter Darstellung System, Hell oder Dunkel und unter Sprache die App-Sprache.';
}

// Path: messaging.presence
class _TranslationsMessagingPresenceDe extends TranslationsMessagingPresenceEn {
	_TranslationsMessagingPresenceDe._(TranslationsDe root) : this._root = root, super.internal(root);

	final TranslationsDe _root; // ignore: unused_field

	// Translations
	@override String get online => 'Online';
	@override String get away => 'Abwesend';
	@override String get offline => 'Offline';
	@override String get dnd => 'Nicht stören';
	@override String get invisible => 'Unsichtbar';
	@override String get settings => 'Anwesenheit und Datenschutz';
	@override String get show_online => 'Onlinestatus anzeigen';
	@override String get show_last_seen => 'Zuletzt online anzeigen';
	@override String get invisible_help => 'Deine Aktivität und dein letzter Onlinestatus bleiben für andere verborgen.';
	@override String get dnd_help => 'Nachrichten und ungelesene Zähler bleiben verfügbar. Nicht notwendige Chat-Unterbrechungen werden stummgeschaltet.';
	@override String get duration => 'Dauer';
	@override String minutes({required Object count}) => '${count} Minuten';
	@override String get schedule => 'Täglicher Ruhezeitplan';
	@override String get start => 'Startzeit';
	@override String get end => 'Endzeit';
	@override String get timezone => 'Zeitzone (IANA, zum Beispiel UTC)';
	@override String last_seen({required Object time}) => 'Zuletzt online: ${time}';
	@override String get clear_schedule => 'Zeitplan löschen';
}

// Path: messaging.media
class _TranslationsMessagingMediaDe extends TranslationsMessagingMediaEn {
	_TranslationsMessagingMediaDe._(TranslationsDe root) : this._root = root, super.internal(root);

	final TranslationsDe _root; // ignore: unused_field

	// Translations
	@override String get text_on_image => 'Text auf Bild';
	@override String get draw_image => 'Auf Bild zeichnen';
	@override String get crop_image => 'Bild zuschneiden';
	@override String get crop_horizontal => 'Horizontaler Zuschnitt';
	@override String get crop_vertical => 'Vertikaler Zuschnitt';
	@override String get edit_image => 'Bild bearbeiten';
	@override String get apply_edits => 'Änderungen anwenden';
	@override String get undo_edit => 'Bearbeitung rückgängig';
	@override String get redo_edit => 'Bearbeitung wiederholen';
	@override String get rotate_image => 'Im Uhrzeigersinn drehen';
	@override String get mirror_image => 'Bild spiegeln';
	@override String get crop_square => 'Quadratisch zuschneiden';
	@override String get photos_videos => 'Fotos & Videos';
	@override String get documents => 'Dokumente';
	@override String get audio => 'Audio';
	@override String get hold_to_record => 'Zum Aufnehmen einer Sprachnachricht gedrückt halten';
	@override String get recording => 'Aufnahme läuft';
	@override String get recording_locked => 'Aufnahme gesperrt';
	@override String get swipe_guidance => 'Nach oben zum Sperren · Nach links zum Abbrechen';
	@override String get lock_recording => 'Aufnahme sperren';
	@override String get attach => 'Medien anhängen';
	@override String get images => 'Bilder';
	@override String get videos => 'Video';
	@override String get files => 'Dateien und Audio';
	@override String get record_voice => 'Sprachnachricht';
	@override String get caption => 'Beschriftung (optional)';
	@override String get preview => 'Anhangvorschau';
	@override String get preparing => 'Wird vorbereitet…';
	@override String get limits => 'Bis zu 10 Dateien mit jeweils 25 MB. Nach einer Browserunterbrechung muss möglicherweise die Originaldatei erneut ausgewählt werden.';
	@override String get selection_error => 'Datei konnte nicht vorbereitet werden. Prüfe Dateityp und 25-MB-Grenze und versuche es erneut.';
	@override String size_label({required Object size}) => '${size} MB';
	@override String duration({required Object time}) => '${time} Sekunden';
	@override String get play => 'Abspielen';
	@override String get pause => 'Pausieren';
	@override String get resume => 'Fortsetzen';
	@override String get stop => 'Stoppen';
	@override String get seek => 'Wiedergabeposition';
	@override String get discard => 'Verwerfen';
	@override String get start_recording => 'Aufnahme starten';
	@override String get microphone_error => 'Mikrofonzugriff oder Aufnahme nicht verfügbar. Prüfe die Berechtigung und versuche es erneut.';
	@override String uploading({required Object name}) => '${name} wird hochgeladen';
	@override String get processing => 'Medien werden geprüft…';
	@override String get cancel_upload => 'Upload stoppen';
	@override String get reselect => 'Originaldatei auswählen';
	@override String get missing_source => 'Wähle die Originaldatei zum Fortsetzen oder entferne diesen ausstehenden Eintrag.';
	@override String get download => 'Herunterladen';
	@override String get share => 'Datei teilen';
	@override String get export_notice => 'Dies exportiert eine private Kopie außerhalb von HORUS. Der Zugriff auf diese Kopie kann nicht widerrufen werden.';
	@override String get not_scanned => 'Dateityp geprüft. Eine Schadsoftwareprüfung ist nicht eingerichtet.';
	@override String get export_failed => 'Datei konnte nicht exportiert werden. Prüfe den Zugriff und versuche es erneut.';
	@override String get document => 'Dokument';
	@override String get camera => 'Kamera';
	@override String get contact => 'Kontakt';
	@override String get poll => 'Umfrage';
	@override String get event => 'Veranstaltung';
	@override String get new_sticker => 'Neuer Sticker';
	@override String get buffering => 'Video wird gepuffert…';
	@override String get buffered => 'Gepufferte Medien';
	@override String get mute => 'Stummschalten';
	@override String get unmute => 'Ton einschalten';
	@override String get fullscreen => 'Vollbild';
	@override String get playback_timeout => 'Die Medien wurden nicht bereit. Verbindung prüfen und erneut versuchen.';
	@override String get playback_unsupported => 'Dieses Gerät hat keinen kompatiblen Decoder für diese Medien.';
	@override String get playback_error => 'Diese Medien konnten nicht dekodiert oder abgespielt werden. Erneut versuchen oder ein unterstütztes Videoformat wählen.';
	@override String get permission_denied => 'Mikrofonzugriff wurde verweigert. Mikrofonzugriff für HORUS erlauben und erneut versuchen.';
	@override String get device_unavailable => 'Kein Mikrofon verfügbar. Eingabegerät anschließen und erneut versuchen.';
	@override String get no_signal => 'Kein Mikrofonsignal aufgenommen. Hardware-Stummschaltung und Eingabequelle prüfen und erneut aufnehmen.';
	@override String get recording_failed => 'Die Aufnahme wurde unerwartet beendet. Mikrofon prüfen und erneut versuchen.';
	@override String get format_unsupported => 'Diese Laufzeit kann das erforderliche Audioformat nicht aufnehmen.';
	@override String get requesting_permission => 'Warten auf Mikrofonberechtigung und Aufnahmebereitschaft…';
	@override String get cancel_recording => 'Aufnahme abbrechen';
	@override String get attachment_unavailable => 'Diese Freigabefunktion ist noch nicht verbunden. Es wurde nichts gesendet.';
	@override String get camera_unavailable => 'Kameraaufnahme ist hier nicht verfügbar. Vorhandene Medien über Fotos & Videos auswählen.';
}

// Path: messaging.workspace
class _TranslationsMessagingWorkspaceDe extends TranslationsMessagingWorkspaceEn {
	_TranslationsMessagingWorkspaceDe._(TranslationsDe root) : this._root = root, super.internal(root);

	final TranslationsDe _root; // ignore: unused_field

	// Translations
	@override String get favorites => 'Favoriten';
	@override String get groups => 'Gruppen';
	@override String get communities => 'Communitys';
	@override String get my_communities => 'Meine Communitys';
	@override String get calls => 'Anrufe';
	@override String get new_call => 'Neuer Anruf';
	@override String get group_call => 'Neuer Gruppenanruf';
	@override String get call_link => 'Anruflink senden';
	@override String get new_group => 'Gruppe erstellen';
	@override String get new_community => 'Community erstellen';
	@override String get name => 'Name';
	@override String get description => 'Beschreibung';
	@override String get members => 'Mitglieder';
	@override String get manage_members => 'Mitglieder verwalten';
	@override String get manage_groups => 'Gruppen verwalten';
	@override String get preview => 'Lokale Vorschau · nicht veröffentlicht';
	@override String get no_calls => 'Kein Anrufverlauf verfügbar';
	@override String get no_communities => 'Keine Communitys verfügbar';
	@override String get no_favorites => 'Konversationsfavoriten folgen bald';
	@override String get create_poll => 'Umfrage erstellen';
	@override String get question => 'Frage';
	@override String get option => 'Antwortoption';
	@override String get add_option => 'Option hinzufügen';
	@override String get poll_validation => 'Bitte eine Frage und mindestens zwei unterschiedliche Optionen eingeben.';
	@override String get publish => 'Veröffentlichen';
	@override String get vote => 'Abstimmen';
	@override String get paused => 'Aufnahme pausiert';
	@override String get resume => 'Aufnahme fortsetzen';
	@override String get view_once => 'Einmal ansehen';
	@override String get privacy_unavailable => 'Geschützter einmaliger Zugriff und Ablauf sind noch nicht verfügbar. Diese Vorschau aktiviert sie nicht.';
	@override String get select_messages => 'Nachrichten auswählen';
	@override String get mute => 'Benachrichtigungen stummschalten';
	@override String get disappearing => 'Selbstlöschende Nachrichten';
	@override String get clear_chat => 'Chat leeren';
	@override String get delete_chat => 'Chat löschen';
	@override String get confirm_unavailable => 'Diese Aktion ist noch nicht verfügbar. Nachrichten und Mitgliedschaften bleiben unverändert.';
	@override String get stickers => 'Sticker';
	@override String get gifs => 'GIFs';
	@override String get selected => 'Ausgewählte Nachrichten';
	@override String get choose_people => 'Teilnehmende auswählen';
	@override String get no_people => 'Keine berechtigten Teilnehmenden verfügbar';
	@override String get call_link_help => 'Bereite einen Anruflink vor. Links sind verfügbar, sobald Anrufe angebunden sind.';
	@override String get calls_help => 'Anrufe sind noch nicht angebunden. Es werden weder Anrufverläufe noch Links erzeugt.';
	@override String get community_help => 'Organisiere Gruppen an einem Ort. Eine lokale Vorschau ist möglich; Veröffentlichung folgt.';
	@override String get name_required => 'Gib einen Namen ein.';
	@override String get group_admin => 'Gruppenadministrator';
	@override String get conversation_menu => 'Unterhaltungsmenü';
	@override String get group_details => 'Gruppendetails';
	@override String get report_conversation => 'Unterhaltung melden';
	@override String get poll_open => 'Offene Umfrage';
	@override String get poll_closed => 'Umfrage geschlossen';
	@override String get poll_expired => 'Umfrage abgelaufen';
	@override String get playback_speed => 'Wiedergabegeschwindigkeit';
	@override String more_media({required Object count}) => 'Weitere Anhänge: ${count}';
	@override String selection_count({required Object count}) => 'Ausgewählte Anhänge: ${count}';
	@override String get call_incoming => 'Eingehender Anruf';
	@override String get call_outgoing => 'Ausgehender Anruf';
	@override String get call_missed => 'Verpasster Anruf';
	@override String get off => 'Aus';
	@override String get one_day => '24 Stunden';
	@override String get one_week => '7 Tage';
	@override String get one_month => '30 Tage';
	@override String get quarter => '90 Tage';
}

// Path: ui.welcome
class _TranslationsUiWelcomeDe extends TranslationsUiWelcomeEn {
	_TranslationsUiWelcomeDe._(TranslationsDe root) : this._root = root, super.internal(root);

	final TranslationsDe _root; // ignore: unused_field

	// Translations
	@override String get horus => 'HORUS';
	@override String get horus_university_egypt => 'Horus Universität — Ägypten';
	@override String get horus_university => 'HORUS UNIVERSITÄT';
}

// Path: ui.style
class _TranslationsUiStyleDe extends TranslationsUiStyleEn {
	_TranslationsUiStyleDe._(TranslationsDe root) : this._root = root, super.internal(root);

	final TranslationsDe _root; // ignore: unused_field

	// Translations
	@override String get applying_classic_style => 'Klassischer Stil wird angewendet…';
	@override String get applying_glass_style => 'Glasstil wird angewendet…';
}

// Path: ui.language_switch
class _TranslationsUiLanguageSwitchDe extends TranslationsUiLanguageSwitchEn {
	_TranslationsUiLanguageSwitchDe._(TranslationsDe root) : this._root = root, super.internal(root);

	final TranslationsDe _root; // ignore: unused_field

	// Translations
	@override String get arabic => 'جاري التحويل للعربية...';
	@override String get german => 'Wechsel zu Deutsch...';
	@override String get chinese => '正在切换到中文...';
	@override String get english => 'Switching to English...';
}

// Path: ui.languages
class _TranslationsUiLanguagesDe extends TranslationsUiLanguagesEn {
	_TranslationsUiLanguagesDe._(TranslationsDe root) : this._root = root, super.internal(root);

	final TranslationsDe _root; // ignore: unused_field

	// Translations
	@override String get english => 'English';
	@override String get arabic => 'العربية';
	@override String get german => 'Deutsch';
	@override String get chinese => '中文';
}

// Path: ui.digital_id_card_back
class _TranslationsUiDigitalIdCardBackDe extends TranslationsUiDigitalIdCardBackEn {
	_TranslationsUiDigitalIdCardBackDe._(TranslationsDe root) : this._root = root, super.internal(root);

	final TranslationsDe _root; // ignore: unused_field

	// Translations
	@override String get encrypted_verification_system => 'VERSCHLÜSSELTES VERIFIZIERUNGSSYSTEM';
}

// Path: ui.schedule_builder
class _TranslationsUiScheduleBuilderDe extends TranslationsUiScheduleBuilderEn {
	_TranslationsUiScheduleBuilderDe._(TranslationsDe root) : this._root = root, super.internal(root);

	final TranslationsDe _root; // ignore: unused_field

	// Translations
	@override String get b1_b2_b3 => 'B1, B2, B3';
	@override String get schedule_builder_could_not_be_loaded => 'Der Stundenplaneditor konnte nicht geladen werden.';
	@override String get priority_policy_is_unavailable => 'Die Prioritätsregelung ist nicht verfügbar.';
	@override String get choose_an_available_time_slot => 'Wählen Sie einen verfügbaren Zeitraum.';
	@override String get unable_to_verify_this_time_slot => 'Dieser Zeitraum konnte nicht geprüft werden.';
	@override String get the_schedule_item_could_not_be_saved => 'Der Termineintrag konnte nicht gespeichert werden.';
	@override String get the_schedule_item_could_not_be_removed => 'Der Termineintrag konnte nicht entfernt werden.';
	@override String get choose_a_valid_opening_and_closing_time => 'Wählen Sie gültige Öffnungs- und Schließzeiten.';
	@override String get registration_window_has_started => 'Dieser Registrierungszeitraum hat bereits begonnen. Er kann mit dieser Aktion nicht geändert werden.';
	@override String get registration_window_prerequisite => 'Wählen Sie ein aktives Semester und veröffentlichen Sie die Prioritäten vor dem Speichern.';
	@override String get registration_window_saved => 'Registrierungszeitraum gespeichert.';
	@override String get the_registration_window_could_not_be_saved => 'Der Registrierungszeitraum konnte nicht gespeichert werden.';
	@override String get gpa_priority_policy_saved => 'Notendurchschnitts-Prioritätsregelung gespeichert.';
	@override String get priority_policy_was_not_saved_check_gpa_and_offsets => 'Die Prioritätsregelung wurde nicht gespeichert. Prüfen Sie Notendurchschnitt und Zeitversatz.';
	@override String get registration_priority_snapshot_published => 'Prioritätsstand der Registrierung veröffentlicht.';
	@override String get the_priority_snapshot_could_not_be_published => 'Der Prioritätsstand konnte nicht veröffentlicht werden.';
	@override String get the_main_group_could_not_be_created => 'Die Hauptgruppe konnte nicht erstellt werden.';
	@override String get timetable => 'Stundenplan';
	@override String get registration_access => 'Anmeldezeiträume';
	@override String get course => 'Kurs';
	@override String get main_group => 'Hauptgruppe';
	@override String get section_sub_section => 'Sektion / Untersektion';
	@override String get all_sections_main_group_meeting => 'Alle Sektionen / Hauptgruppentermin';
	@override String get day => 'Tag';
	@override String get activity => 'Aktivität';
	@override String get lab => 'Labor';
	@override String get tutorial => 'Übung';
	@override String get none => 'Keine';
	@override String get building_campus => 'Gebäude / Campus';
	@override String get room_hall_lab => 'Raum / Saal / Labor';
	@override String get this_time_slot_is_available => 'Dieser Zeitraum ist verfügbar';
	@override String get saving => 'Wird gespeichert…';
	@override String get add_timetable_activity => 'Termin hinzufügen';
	@override String get published_timetable => 'Veröffentlichter Stundenplan';
	@override String get registration_window => 'Anmeldezeitraum';
	@override String get college_wide_window => 'Fakultätsweiter Zeitraum';
	@override String get window_for_your_assigned_course => 'Zeitraum für Ihren zugewiesenen Kurs';
	@override String get department_window => 'Abteilungszeitraum';
	@override String get window_scope_course => 'Kurs des Registrierungsbereichs';
	@override String get applicable_scope => 'Geltungsbereich';
	@override String get choose_opening_time => 'Öffnungszeit wählen';
	@override String get choose_closing_time => 'Schließzeit wählen';
	@override String get save_registration_window => 'Anmeldezeitraum speichern';
	@override String get college_gpa_priority_bands => 'Notendurchschnitts-Prioritätsstufen der Fakultät';
	@override String get minimum_gpa => 'Minimaler Notendurchschnitt';
	@override String get opens_after_min => 'Öffnet nach (Min.)';
	@override String get save_gpa_policy => 'Notendurchschnittsregelung speichern';
	@override String get publish_semester_gpa_snapshot => 'Notendurchschnittsstand des Semesters veröffentlichen';
	@override String get publish_once_at_the_approved_cutoff_before_opening_registration => 'Einmal zum genehmigten Stichtag vor Registrierungsbeginn veröffentlichen. Der Stand bleibt für den Zeitraum unverändert.';
	@override String get create_main_group => 'Hauptgruppe erstellen';
	@override String get group_name => 'Gruppenname';
	@override String get group_capacity => 'Gruppenkapazität';
	@override String get sections_comma_separated => 'Sektionen (kommagetrennt)';
	@override String get section_seats_are_distributed_evenly_any_remainder_is_spread => 'Die Plätze werden gleichmäßig verteilt. Verbleibende Plätze werden der Reihe nach zugewiesen.';
	@override String get create_group => 'Gruppe erstellen';
	@override String get all_group => 'Gesamte Gruppe';
	@override String get available_time_slot => 'Verfügbares Zeitfenster';
}

// Path: ui.course_file_actions
class _TranslationsUiCourseFileActionsDe extends TranslationsUiCourseFileActionsEn {
	_TranslationsUiCourseFileActionsDe._(TranslationsDe root) : this._root = root, super.internal(root);

	final TranslationsDe _root; // ignore: unused_field

	// Translations
	@override String get file_launcher_unavailable => 'Dateiöffnung nicht verfügbar.';
}

// Path: ui.registration
class _TranslationsUiRegistrationDe extends TranslationsUiRegistrationEn {
	_TranslationsUiRegistrationDe._(TranslationsDe root) : this._root = root, super.internal(root);

	final TranslationsDe _root; // ignore: unused_field

	// Translations
	@override String get registration_could_not_be_loaded_try_again => 'Die Registrierung konnte nicht geladen werden. Versuchen Sie es erneut.';
	@override String get refreshing_registration_details => 'Registrierungsdetails werden aktualisiert';
	@override String get registration_details_could_not_be_refreshed => 'Die Registrierungsdetails konnten nicht aktualisiert werden.';
	@override String get awaiting_tuition_payment => 'Die Registrierung wartet auf die Zahlung der Studiengebühren.';
	@override String get paid_registration_pending => 'Die Zahlung wurde empfangen. Die endgültige Registrierung steht aus.';
	@override String get tuition_payment_under_review => 'Die Zahlung der Studiengebühren wird geprüft.';
	@override String get registration_hold_expired => 'Die Reservierung für Ihre Registrierung ist abgelaufen.';
	@override String get registration_confirmed_and_locked => 'Registrierung bestätigt und gesperrt.';
	@override String get registration_could_not_be_completed_refresh_and_review_your => 'Die Registrierung konnte nicht abgeschlossen werden. Aktualisieren und prüfen Sie Ihre Auswahl.';
	@override String get registration_schedule_is_not_configured => 'Der Registrierungszeitplan ist nicht eingerichtet.';
	@override String get registration_closed => 'Registrierung geschlossen';
	@override String get registration_open => 'Registrierung geöffnet';
	@override String get your_registration_is_confirmed_and_locked_for_this_semester => 'Ihre Registrierung ist für dieses Semester bestätigt und gesperrt.';
	@override String get choose_courses => 'Kurse auswählen';
	@override String get one_group_for_all_selected_courses => 'Eine Gruppe für alle ausgewählten Kurse';
	@override String get live_timetable_preview => 'Live-Vorschau des Stundenplans';
	@override String get select_courses_to_preview_the_timetable => 'Wählen Sie Kurse für die Stundenplanvorschau.';
	@override String get no_published_timetable_is_available_for_this_combination_yet => 'Für diese Auswahl ist noch kein veröffentlichter Stundenplan verfügbar.';
	@override String get published_timetable_conflict_registration_is_blocked_contact_academic_affairs => 'Konflikt im veröffentlichten Stundenplan. Die Registrierung ist gesperrt; wenden Sie sich an das Studienbüro.';
	@override String get review_registration => 'Registrierung prüfen';
	@override String get confirmation_is_locked_until_the_server_authorized_priority_window => 'Die Bestätigung ist bis zum Beginn des serverseitig freigegebenen Prioritätszeitraums gesperrt.';
	@override String get review_before_confirming => 'Vor Bestätigung prüfen';
	@override String get weekly_timetable => 'Wochenstundenplan';
	@override String get back_to_edit => 'Zurück zur Bearbeitung';
	@override String get confirming => 'Wird bestätigt…';
	@override String get submit_registration => 'Registrierung einreichen';
	@override String get resolve_the_credit_capacity_or_timetable_requirement_before_confirmation => 'Erfüllen Sie vor der Bestätigung die Anforderungen an Leistungspunkte, Kapazität oder Stundenplan.';
	@override String get your_gpa => 'Ihr Notendurchschnitt';
	@override String get pending_publication => 'Veröffentlichung ausstehend';
	@override String get priority_tier => 'Prioritätsstufe';
	@override String get opens => 'Öffnet';
	@override String get closes => 'Schließt';
	@override String get class_activity => 'Unterricht';
}

// Path: ui.about
class _TranslationsUiAboutDe extends TranslationsUiAboutEn {
	_TranslationsUiAboutDe._(TranslationsDe root) : this._root = root, super.internal(root);

	final TranslationsDe _root; // ignore: unused_field

	// Translations
	@override String get developed_and_led_by_axe_under_gt => 'Entwickelt und geleitet von Axe unter GT';
	@override String get flutter_dart => 'Flutter / Dart';
	@override String get supabase => 'Supabase';
	@override String get copyright_2026_gt_all_rights_reserved => '© 2026 GT. Alle Rechte vorbehalten.';
	@override String get v1_0_0 => 'v1.0.0';
}

// Path: ui.horus_app
class _TranslationsUiHorusAppDe extends TranslationsUiHorusAppEn {
	_TranslationsUiHorusAppDe._(TranslationsDe root) : this._root = root, super.internal(root);

	final TranslationsDe _root; // ignore: unused_field

	// Translations
	@override String get horus => 'Horus';
}

// Path: ui.digital_id_theme_repository
class _TranslationsUiDigitalIdThemeRepositoryDe extends TranslationsUiDigitalIdThemeRepositoryEn {
	_TranslationsUiDigitalIdThemeRepositoryDe._(TranslationsDe root) : this._root = root, super.internal(root);

	final TranslationsDe _root; // ignore: unused_field

	// Translations
	@override String get applied_health_sciences => 'Angewandte Gesundheitswissenschaften';
	@override String get business_admin => 'Betriebswirtschaft';
	@override String get dentistry => 'Zahnmedizin';
	@override String get engineering => 'Ingenieurwissenschaften';
	@override String get fine_arts => 'Bildende Kunst';
	@override String get human_medicine => 'Humanmedizin';
	@override String get languages_translation => 'Sprachen und Übersetzung';
	@override String get pharmacy => 'Pharmazie';
	@override String get physical_therapy => 'Physiotherapie';
	@override String get medical_laboratories => 'Medizinische Labore';
	@override String get radiology_imaging => 'Radiologie und Bildgebung';
	@override String get respiratory_care => 'Atemtherapie';
	@override String get dental_prosthetics => 'Zahnersatz';
	@override String get health_admin => 'Gesundheitsverwaltung';
	@override String get management => 'Management';
	@override String get accounting_en => 'Rechnungswesen (Englisch)';
	@override String get business_en => 'Betriebswirtschaft (Englisch)';
	@override String get basic_dental_sciences => 'Zahnmedizinische Grundlagen';
	@override String get clinical_sciences => 'Klinische Wissenschaften';
	@override String get oral_surgery => 'Oralchirurgie';
	@override String get orthodontics => 'Kieferorthopädie';
	@override String get periodontology => 'Parodontologie';
	@override String get endodontics => 'Endodontie';
	@override String get architecture => 'Architektur';
	@override String get mechanical_eng => 'Maschinenbau';
	@override String get electrical_eng => 'Elektrotechnik';
	@override String get ai_engineering => 'KI-Ingenieurwesen';
	@override String get interior_design => 'Innenarchitektur';
	@override String get furniture_design => 'Möbeldesign';
	@override String get graphic_arts => 'Grafische Kunst';
	@override String get animation => 'Animation';
	@override String get histology => 'Histologie';
	@override String get anatomy => 'Anatomie';
	@override String get physiology => 'Physiologie';
	@override String get microbiology => 'Mikrobiologie';
	@override String get forensic_medicine => 'Rechtsmedizin';
	@override String get public_health => 'Öffentliche Gesundheit';
	@override String get english_program => 'Englischprogramm';
	@override String get german_program => 'Deutschprogramm';
	@override String get chinese_program => 'Chinesischprogramm';
	@override String get french_dept => 'Französischabteilung';
	@override String get translation => 'Übersetzung';
	@override String get pharma_chemistry => 'Pharmazeutische Chemie';
	@override String get pharmacology => 'Pharmakologie';
	@override String get pharma_micro => 'Pharmazeutische Mikrobiologie';
	@override String get pharma_tech => 'Pharmazeutische Technologie';
	@override String get internal_medicine => 'Innere Medizin';
	@override String get women_health => 'Frauengesundheit';
	@override String get surgery_derma => 'Chirurgie/Dermatologie';
	@override String get orthopedics => 'Orthopädie';
	@override String get neurology => 'Neurologie';
	@override String get pediatrics => 'Pädiatrie';
	@override String get biomedical_computing => 'Biomedizinische Informatik';
	@override String get data_science => 'Datenwissenschaft';
	@override String get robotics => 'Robotik';
}

// Path: ui.formats
class _TranslationsUiFormatsDe extends TranslationsUiFormatsEn {
	_TranslationsUiFormatsDe._(TranslationsDe root) : this._root = root, super.internal(root);

	final TranslationsDe _root; // ignore: unused_field

	// Translations
	@override String section_seats({required Object value1, required Object value2}) => '${value1} (${value2} Plätze)';
	@override String duration_minutes({required Object value}) => '${value} Minuten';
	@override String selected_time({required Object value1, required Object value2}) => 'Ausgewählt: ${value1}–${value2}';
	@override String opens_at({required Object value}) => 'Öffnet: ${value}';
	@override String closes_at({required Object value}) => 'Schließt: ${value}';
	@override String priority_tier({required Object value}) => 'Stufe ${value}';
	@override String unavailable_time({required Object value1, required Object value2}) => 'Nicht verfügbar · ${value1}–${value2}';
	@override String out_of({required Object value}) => 'VON ${value}';
	@override String student_count({required Object value}) => '${value} Studierende';
	@override String staff_action({required Object value}) => 'Aktion: ${value}';
	@override String invoice_amount({required Object value}) => '${value} EGP';
	@override String student_identifier({required Object value}) => 'ID: ${value}';
	@override String file_size_bytes({required Object value}) => '${value} B';
	@override String file_size_kibibytes({required Object value}) => '${value} KiB';
	@override String balance_amount({required Object value}) => '${value} EGP';
	@override String registration_window_date_time({required Object date, required Object time}) => '${date}, ${time}';
	@override String registration_opens_in({required Object value}) => 'Die Registrierung öffnet in ${value}';
	@override String priority_opens_in({required Object value}) => 'Die Prioritätsregistrierung öffnet in ${value}';
	@override String remaining_seats({required Object value}) => '${value} Plätze verbleibend';
	@override String selected_credits({required Object value1, required Object value2, required Object minimum}) => 'Gewählte Leistungspunkte: ${value1} / ${value2} (mindestens ${minimum})';
	@override String semester_label({required Object value}) => 'Semester: ${value}';
	@override String selected_group_section({required Object value1, required Object value2}) => 'Hauptgruppe: ${value1}  •  Sektion: ${value2}';
	@override String allowed_credits({required Object minimum, required Object maximum, required Object selected}) => 'Erlaubte Leistungspunkte: ${minimum}–${maximum}  •  Gewählt: ${selected}';
	@override String capacity_remaining({required Object value1, required Object value2, required Object value3}) => 'Kapazität: ${value1}/${value2}  •  ${value3} Plätze verbleibend';
	@override String course_registration_summary({required Object value1, required Object value2, required Object value3, required Object value4, required Object value5}) => '${value1} — ${value2} (${value3} LP) · ${value4}/${value5}';
	@override String credit_hours({required Object value}) => '${value} Leistungspunkte';
	@override String prerequisite_required({required Object value1, required Object value2}) => '🔒 Voraussetzung: ${value1} — ${value2}';
	@override String professor_name({required Object value}) => 'Lehrkraft: ${value}';
	@override String teaching_assistant_name({required Object value}) => 'Tutor: ${value}';
	@override String system_alert({required Object value}) => 'SYSTEMMELDUNG: ${value}';
}

// Path: ui.horus_top_bar
class _TranslationsUiHorusTopBarDe extends TranslationsUiHorusTopBarEn {
	_TranslationsUiHorusTopBarDe._(TranslationsDe root) : this._root = root, super.internal(root);

	final TranslationsDe _root; // ignore: unused_field

	// Translations
	@override String get h => 'H';
}

// Path: ui.privacy
class _TranslationsUiPrivacyDe extends TranslationsUiPrivacyEn {
	_TranslationsUiPrivacyDe._(TranslationsDe root) : this._root = root, super.internal(root);

	final TranslationsDe _root; // ignore: unused_field

	// Translations
	@override late final _TranslationsUiPrivacyCollectionDe collection = _TranslationsUiPrivacyCollectionDe._(_root);
	@override late final _TranslationsUiPrivacyUsageDe usage = _TranslationsUiPrivacyUsageDe._(_root);
	@override late final _TranslationsUiPrivacySecurityDe security = _TranslationsUiPrivacySecurityDe._(_root);
	@override late final _TranslationsUiPrivacySharingDe sharing = _TranslationsUiPrivacySharingDe._(_root);
	@override late final _TranslationsUiPrivacyRightsDe rights = _TranslationsUiPrivacyRightsDe._(_root);
	@override late final _TranslationsUiPrivacyContactDe contact = _TranslationsUiPrivacyContactDe._(_root);
	@override String get copyright => '© 2026 Horus University';
}

// Path: ui.route_recovery
class _TranslationsUiRouteRecoveryDe extends TranslationsUiRouteRecoveryEn {
	_TranslationsUiRouteRecoveryDe._(TranslationsDe root) : this._root = root, super.internal(root);

	final TranslationsDe _root; // ignore: unused_field

	// Translations
	@override String get message => 'Dieser Link muss in Horus geöffnet werden.';
	@override String get return_to_horus => 'Zurück zu Horus';
}

// Path: reference_copy.colleges
class _TranslationsReferenceCopyCollegesDe extends TranslationsReferenceCopyCollegesEn {
	_TranslationsReferenceCopyCollegesDe._(TranslationsDe root) : this._root = root, super.internal(root);

	final TranslationsDe _root; // ignore: unused_field

	// Translations
	@override late final _TranslationsReferenceCopyCollegesDentistryDe dentistry = _TranslationsReferenceCopyCollegesDentistryDe._(_root);
	@override late final _TranslationsReferenceCopyCollegesPharmacyDe pharmacy = _TranslationsReferenceCopyCollegesPharmacyDe._(_root);
	@override late final _TranslationsReferenceCopyCollegesEngineeringDe engineering = _TranslationsReferenceCopyCollegesEngineeringDe._(_root);
	@override late final _TranslationsReferenceCopyCollegesPtDe pt = _TranslationsReferenceCopyCollegesPtDe._(_root);
	@override late final _TranslationsReferenceCopyCollegesBusinessDe business = _TranslationsReferenceCopyCollegesBusinessDe._(_root);
	@override late final _TranslationsReferenceCopyCollegesArtsDe arts = _TranslationsReferenceCopyCollegesArtsDe._(_root);
	@override late final _TranslationsReferenceCopyCollegesMedicineDe medicine = _TranslationsReferenceCopyCollegesMedicineDe._(_root);
	@override late final _TranslationsReferenceCopyCollegesHealthDe health = _TranslationsReferenceCopyCollegesHealthDe._(_root);
	@override late final _TranslationsReferenceCopyCollegesAiDe ai = _TranslationsReferenceCopyCollegesAiDe._(_root);
	@override late final _TranslationsReferenceCopyCollegesLinguisticsDe linguistics = _TranslationsReferenceCopyCollegesLinguisticsDe._(_root);
	@override late final _TranslationsReferenceCopyCollegesNursingDe nursing = _TranslationsReferenceCopyCollegesNursingDe._(_root);
}

// Path: reference_copy.identity
class _TranslationsReferenceCopyIdentityDe extends TranslationsReferenceCopyIdentityEn {
	_TranslationsReferenceCopyIdentityDe._(TranslationsDe root) : this._root = root, super.internal(root);

	final TranslationsDe _root; // ignore: unused_field

	// Translations
	@override late final _TranslationsReferenceCopyIdentityAppliedHealthDe applied_health = _TranslationsReferenceCopyIdentityAppliedHealthDe._(_root);
	@override late final _TranslationsReferenceCopyIdentityMedicalLaboratoriesTechnologyDe medical_laboratories_technology = _TranslationsReferenceCopyIdentityMedicalLaboratoriesTechnologyDe._(_root);
	@override late final _TranslationsReferenceCopyIdentityRadiologyAndImagingTechnologyDe radiology_and_imaging_technology = _TranslationsReferenceCopyIdentityRadiologyAndImagingTechnologyDe._(_root);
	@override late final _TranslationsReferenceCopyIdentityRespiratoryCareTechnologyDe respiratory_care_technology = _TranslationsReferenceCopyIdentityRespiratoryCareTechnologyDe._(_root);
	@override late final _TranslationsReferenceCopyIdentityDentalProstheticsTechnologyDe dental_prosthetics_technology = _TranslationsReferenceCopyIdentityDentalProstheticsTechnologyDe._(_root);
	@override late final _TranslationsReferenceCopyIdentityHealthAdministrationAndInformaticsTechnologyDe health_administration_and_informatics_technology = _TranslationsReferenceCopyIdentityHealthAdministrationAndInformaticsTechnologyDe._(_root);
	@override late final _TranslationsReferenceCopyIdentityBusinessDe business = _TranslationsReferenceCopyIdentityBusinessDe._(_root);
	@override late final _TranslationsReferenceCopyIdentityAccountingDe accounting = _TranslationsReferenceCopyIdentityAccountingDe._(_root);
	@override late final _TranslationsReferenceCopyIdentityBusinessManagementDe business_management = _TranslationsReferenceCopyIdentityBusinessManagementDe._(_root);
	@override late final _TranslationsReferenceCopyIdentityEconomicsDe economics = _TranslationsReferenceCopyIdentityEconomicsDe._(_root);
	@override late final _TranslationsReferenceCopyIdentityMarketingDe marketing = _TranslationsReferenceCopyIdentityMarketingDe._(_root);
	@override late final _TranslationsReferenceCopyIdentityAccountingEnglishDe accounting_english = _TranslationsReferenceCopyIdentityAccountingEnglishDe._(_root);
	@override late final _TranslationsReferenceCopyIdentityBusinessEnglishDe business_english = _TranslationsReferenceCopyIdentityBusinessEnglishDe._(_root);
	@override late final _TranslationsReferenceCopyIdentityDentistryDe dentistry = _TranslationsReferenceCopyIdentityDentistryDe._(_root);
	@override late final _TranslationsReferenceCopyIdentityBasicDentalSciencesDe basic_dental_sciences = _TranslationsReferenceCopyIdentityBasicDentalSciencesDe._(_root);
	@override late final _TranslationsReferenceCopyIdentityBasicMedicalClinicalSciencesDe basic_medical_clinical_sciences = _TranslationsReferenceCopyIdentityBasicMedicalClinicalSciencesDe._(_root);
	@override late final _TranslationsReferenceCopyIdentityOralMaxillofacialSurgeryDe oral_maxillofacial_surgery = _TranslationsReferenceCopyIdentityOralMaxillofacialSurgeryDe._(_root);
	@override late final _TranslationsReferenceCopyIdentityOrthodonticsPediatricDentistryDe orthodontics_pediatric_dentistry = _TranslationsReferenceCopyIdentityOrthodonticsPediatricDentistryDe._(_root);
	@override late final _TranslationsReferenceCopyIdentityPeriodontologyOralMedicineDe periodontology_oral_medicine = _TranslationsReferenceCopyIdentityPeriodontologyOralMedicineDe._(_root);
	@override late final _TranslationsReferenceCopyIdentityProsthodonticsDe prosthodontics = _TranslationsReferenceCopyIdentityProsthodonticsDe._(_root);
	@override late final _TranslationsReferenceCopyIdentityConservativeEndodonticsDe conservative_endodontics = _TranslationsReferenceCopyIdentityConservativeEndodonticsDe._(_root);
	@override late final _TranslationsReferenceCopyIdentityEngineeringDe engineering = _TranslationsReferenceCopyIdentityEngineeringDe._(_root);
	@override late final _TranslationsReferenceCopyIdentityArchitecturalEngineeringDe architectural_engineering = _TranslationsReferenceCopyIdentityArchitecturalEngineeringDe._(_root);
	@override late final _TranslationsReferenceCopyIdentityBasicSciencesEngDe basic_sciences_eng = _TranslationsReferenceCopyIdentityBasicSciencesEngDe._(_root);
	@override late final _TranslationsReferenceCopyIdentityCivilEngineeringDe civil_engineering = _TranslationsReferenceCopyIdentityCivilEngineeringDe._(_root);
	@override late final _TranslationsReferenceCopyIdentityMechanicalEngineeringDe mechanical_engineering = _TranslationsReferenceCopyIdentityMechanicalEngineeringDe._(_root);
	@override late final _TranslationsReferenceCopyIdentityElectricalEngineeringDe electrical_engineering = _TranslationsReferenceCopyIdentityElectricalEngineeringDe._(_root);
	@override late final _TranslationsReferenceCopyIdentityArtificialIntelligenceEngineeringDe artificial_intelligence_engineering = _TranslationsReferenceCopyIdentityArtificialIntelligenceEngineeringDe._(_root);
	@override late final _TranslationsReferenceCopyIdentityFineArtsDe fine_arts = _TranslationsReferenceCopyIdentityFineArtsDe._(_root);
	@override late final _TranslationsReferenceCopyIdentityInteriorDesignArchitectureDe interior_design_architecture = _TranslationsReferenceCopyIdentityInteriorDesignArchitectureDe._(_root);
	@override late final _TranslationsReferenceCopyIdentityFurnitureDesignProductionDe furniture_design_production = _TranslationsReferenceCopyIdentityFurnitureDesignProductionDe._(_root);
	@override late final _TranslationsReferenceCopyIdentityGraphicDigitalArtsDe graphic_digital_arts = _TranslationsReferenceCopyIdentityGraphicDigitalArtsDe._(_root);
	@override late final _TranslationsReferenceCopyIdentityAnimationMultimediaDe animation_multimedia = _TranslationsReferenceCopyIdentityAnimationMultimediaDe._(_root);
	@override late final _TranslationsReferenceCopyIdentityMedicineDe medicine = _TranslationsReferenceCopyIdentityMedicineDe._(_root);
	@override late final _TranslationsReferenceCopyIdentityMedicalEducationDe medical_education = _TranslationsReferenceCopyIdentityMedicalEducationDe._(_root);
	@override late final _TranslationsReferenceCopyIdentityHistologyCellBiologyDe histology_cell_biology = _TranslationsReferenceCopyIdentityHistologyCellBiologyDe._(_root);
	@override late final _TranslationsReferenceCopyIdentityHumanAnatomyEmbryologyDe human_anatomy_embryology = _TranslationsReferenceCopyIdentityHumanAnatomyEmbryologyDe._(_root);
	@override late final _TranslationsReferenceCopyIdentityMedicalPhysiologyDe medical_physiology = _TranslationsReferenceCopyIdentityMedicalPhysiologyDe._(_root);
	@override late final _TranslationsReferenceCopyIdentityMedicalMicrobiologyImmunologyDe medical_microbiology_immunology = _TranslationsReferenceCopyIdentityMedicalMicrobiologyImmunologyDe._(_root);
	@override late final _TranslationsReferenceCopyIdentityForensicMedicineToxicologyDe forensic_medicine_toxicology = _TranslationsReferenceCopyIdentityForensicMedicineToxicologyDe._(_root);
	@override late final _TranslationsReferenceCopyIdentityCommunityMedicinePublicHealthDe community_medicine_public_health = _TranslationsReferenceCopyIdentityCommunityMedicinePublicHealthDe._(_root);
	@override late final _TranslationsReferenceCopyIdentityBiochemistryDe biochemistry = _TranslationsReferenceCopyIdentityBiochemistryDe._(_root);
	@override late final _TranslationsReferenceCopyIdentityPathologyDe pathology = _TranslationsReferenceCopyIdentityPathologyDe._(_root);
	@override late final _TranslationsReferenceCopyIdentityLinguisticsDe linguistics = _TranslationsReferenceCopyIdentityLinguisticsDe._(_root);
	@override late final _TranslationsReferenceCopyIdentityEnglishProgramDe english_program = _TranslationsReferenceCopyIdentityEnglishProgramDe._(_root);
	@override late final _TranslationsReferenceCopyIdentityGermanProgramDe german_program = _TranslationsReferenceCopyIdentityGermanProgramDe._(_root);
	@override late final _TranslationsReferenceCopyIdentityChineseProgramDe chinese_program = _TranslationsReferenceCopyIdentityChineseProgramDe._(_root);
	@override late final _TranslationsReferenceCopyIdentityFrenchDepartmentDe french_department = _TranslationsReferenceCopyIdentityFrenchDepartmentDe._(_root);
	@override late final _TranslationsReferenceCopyIdentityTranslationDepartmentDe translation_department = _TranslationsReferenceCopyIdentityTranslationDepartmentDe._(_root);
	@override late final _TranslationsReferenceCopyIdentityPharmacyDe pharmacy = _TranslationsReferenceCopyIdentityPharmacyDe._(_root);
	@override late final _TranslationsReferenceCopyIdentityClinicalPharmacyDe clinical_pharmacy = _TranslationsReferenceCopyIdentityClinicalPharmacyDe._(_root);
	@override late final _TranslationsReferenceCopyIdentityPharmaceuticalChemistryDe pharmaceutical_chemistry = _TranslationsReferenceCopyIdentityPharmaceuticalChemistryDe._(_root);
	@override late final _TranslationsReferenceCopyIdentityPharmacologyBiochemistryDe pharmacology_biochemistry = _TranslationsReferenceCopyIdentityPharmacologyBiochemistryDe._(_root);
	@override late final _TranslationsReferenceCopyIdentityPharmacognosyDe pharmacognosy = _TranslationsReferenceCopyIdentityPharmacognosyDe._(_root);
	@override late final _TranslationsReferenceCopyIdentityPharmMicrobiologyImmunologyDe pharm_microbiology_immunology = _TranslationsReferenceCopyIdentityPharmMicrobiologyImmunologyDe._(_root);
	@override late final _TranslationsReferenceCopyIdentityPharmaceuticalTechnologyDe pharmaceutical_technology = _TranslationsReferenceCopyIdentityPharmaceuticalTechnologyDe._(_root);
	@override late final _TranslationsReferenceCopyIdentityPharmacyPracticeDe pharmacy_practice = _TranslationsReferenceCopyIdentityPharmacyPracticeDe._(_root);
	@override late final _TranslationsReferenceCopyIdentityPhysicalTherapyDe physical_therapy = _TranslationsReferenceCopyIdentityPhysicalTherapyDe._(_root);
	@override late final _TranslationsReferenceCopyIdentityPtBasicSciencesDe pt_basic_sciences = _TranslationsReferenceCopyIdentityPtBasicSciencesDe._(_root);
	@override late final _TranslationsReferenceCopyIdentityBiomechanicsDe biomechanics = _TranslationsReferenceCopyIdentityBiomechanicsDe._(_root);
	@override late final _TranslationsReferenceCopyIdentityPtInternalMedicineDe pt_internal_medicine = _TranslationsReferenceCopyIdentityPtInternalMedicineDe._(_root);
	@override late final _TranslationsReferenceCopyIdentityPtWomensHealthDe pt_womens_health = _TranslationsReferenceCopyIdentityPtWomensHealthDe._(_root);
	@override late final _TranslationsReferenceCopyIdentityPtSurgeryDermatologyDe pt_surgery_dermatology = _TranslationsReferenceCopyIdentityPtSurgeryDermatologyDe._(_root);
	@override late final _TranslationsReferenceCopyIdentityPtOrthopedicsDe pt_orthopedics = _TranslationsReferenceCopyIdentityPtOrthopedicsDe._(_root);
	@override late final _TranslationsReferenceCopyIdentityPtNeurologyDe pt_neurology = _TranslationsReferenceCopyIdentityPtNeurologyDe._(_root);
	@override late final _TranslationsReferenceCopyIdentityPtPediatricsDe pt_pediatrics = _TranslationsReferenceCopyIdentityPtPediatricsDe._(_root);
	@override late final _TranslationsReferenceCopyIdentityAiDe ai = _TranslationsReferenceCopyIdentityAiDe._(_root);
	@override late final _TranslationsReferenceCopyIdentityAiBiomedicalComputingDe ai_biomedical_computing = _TranslationsReferenceCopyIdentityAiBiomedicalComputingDe._(_root);
	@override late final _TranslationsReferenceCopyIdentityAiCybersecurityDe ai_cybersecurity = _TranslationsReferenceCopyIdentityAiCybersecurityDe._(_root);
	@override late final _TranslationsReferenceCopyIdentityAiDataScienceDe ai_data_science = _TranslationsReferenceCopyIdentityAiDataScienceDe._(_root);
	@override late final _TranslationsReferenceCopyIdentityAiRoboticsDe ai_robotics = _TranslationsReferenceCopyIdentityAiRoboticsDe._(_root);
	@override late final _TranslationsReferenceCopyIdentityAiSmartSystemsDe ai_smart_systems = _TranslationsReferenceCopyIdentityAiSmartSystemsDe._(_root);
}

// Path: academic_catalog.notes
class _TranslationsAcademicCatalogNotesDe extends TranslationsAcademicCatalogNotesEn {
	_TranslationsAcademicCatalogNotesDe._(TranslationsDe root) : this._root = root, super.internal(root);

	final TranslationsDe _root; // ignore: unused_field

	// Translations
	@override String get nursing_unknown => 'Nursing is included in the admissions list. Department names, academic offerings and operational status remain unconfirmed.';
	@override String get engineering_structure => 'Official engineering pages use different department groupings. This field follows the department navigation; the newer recruitment grouping requires confirmation.';
	@override String get business_offerings => 'Published study specializations are shown. Current admission or operation of each specialization is not independently confirmed.';
	@override String get regulation_supervision => 'Department supervision is documented in the user-provided 2024 regulation, page 5. This does not confirm current admissions.';
	@override String get arts_offerings => 'The degree page documents this program, while the faculty FAQ lists fewer active programs. Current operation requires confirmation.';
	@override String get spanish_offering => 'Spanish appears in the 2026–2027 application choices. Formal departmental affiliation and operational details are not confirmed.';
	@override String get arabic_department => 'Arabic appears as a staff-directory department label. Its formal department status and any degree program are unconfirmed.';
}

// Path: onboarding.style.classic
class _TranslationsOnboardingStyleClassicDe extends TranslationsOnboardingStyleClassicEn {
	_TranslationsOnboardingStyleClassicDe._(TranslationsDe root) : this._root = root, super.internal(root);

	final TranslationsDe _root; // ignore: unused_field

	// Translations
	@override String get title => 'Klassisch';
	@override String get desc => 'Sauberes, einfaches und vertrautes Material Design';
}

// Path: onboarding.style.glass
class _TranslationsOnboardingStyleGlassDe extends TranslationsOnboardingStyleGlassEn {
	_TranslationsOnboardingStyleGlassDe._(TranslationsDe root) : this._root = root, super.internal(root);

	final TranslationsDe _root; // ignore: unused_field

	// Translations
	@override String get title => 'Glas';
	@override String get desc => 'Moderne, transluzente und lebendige Ästhetik';
}

// Path: transcript.course.status
class _TranslationsTranscriptCourseStatusDe extends TranslationsTranscriptCourseStatusEn {
	_TranslationsTranscriptCourseStatusDe._(TranslationsDe root) : this._root = root, super.internal(root);

	final TranslationsDe _root; // ignore: unused_field

	// Translations
	@override String get completed => 'Abgeschlossen';
	@override String get transferred => 'Übertragen';
}

// Path: ui.privacy.collection
class _TranslationsUiPrivacyCollectionDe extends TranslationsUiPrivacyCollectionEn {
	_TranslationsUiPrivacyCollectionDe._(TranslationsDe root) : this._root = root, super.internal(root);

	final TranslationsDe _root; // ignore: unused_field

	// Translations
	@override String get title => 'Information We Collect';
	@override String get content => 'We collect personal information including your name, email address, student/staff ID, phone number, and academic records. This data is necessary to provide university services through the Horus application.';
}

// Path: ui.privacy.usage
class _TranslationsUiPrivacyUsageDe extends TranslationsUiPrivacyUsageEn {
	_TranslationsUiPrivacyUsageDe._(TranslationsDe root) : this._root = root, super.internal(root);

	final TranslationsDe _root; // ignore: unused_field

	// Translations
	@override String get title => 'How We Use Your Data';
	@override String get content => 'Your information is used to: manage your academic records, facilitate course registration and enrollment, process financial transactions, send notifications about academic events, and provide access to university resources.';
}

// Path: ui.privacy.security
class _TranslationsUiPrivacySecurityDe extends TranslationsUiPrivacySecurityEn {
	_TranslationsUiPrivacySecurityDe._(TranslationsDe root) : this._root = root, super.internal(root);

	final TranslationsDe _root; // ignore: unused_field

	// Translations
	@override String get title => 'Data Security';
	@override String get content => 'We implement industry-standard security measures including encryption, secure authentication via Supabase, and row-level security on all database tables. Your data is stored securely and access is restricted based on your role.';
}

// Path: ui.privacy.sharing
class _TranslationsUiPrivacySharingDe extends TranslationsUiPrivacySharingEn {
	_TranslationsUiPrivacySharingDe._(TranslationsDe root) : this._root = root, super.internal(root);

	final TranslationsDe _root; // ignore: unused_field

	// Translations
	@override String get title => 'Data Sharing';
	@override String get content => 'We do not sell or share your personal information with third parties. Your data may be shared with authorized university personnel (faculty, administration) only as necessary to provide academic services.';
}

// Path: ui.privacy.rights
class _TranslationsUiPrivacyRightsDe extends TranslationsUiPrivacyRightsEn {
	_TranslationsUiPrivacyRightsDe._(TranslationsDe root) : this._root = root, super.internal(root);

	final TranslationsDe _root; // ignore: unused_field

	// Translations
	@override String get title => 'Your Rights';
	@override String get content => 'You have the right to: view your personal data, request corrections, export your data, and request deletion of your account. Contact the university administration for any data-related requests.';
}

// Path: ui.privacy.contact
class _TranslationsUiPrivacyContactDe extends TranslationsUiPrivacyContactEn {
	_TranslationsUiPrivacyContactDe._(TranslationsDe root) : this._root = root, super.internal(root);

	final TranslationsDe _root; // ignore: unused_field

	// Translations
	@override String get title => 'Contact Us';
	@override String get content => 'For privacy-related inquiries, contact us at: privacy@horus.edu.eg\nHorus University\nEl-Horreya, Cairo, Egypt';
}

// Path: reference_copy.colleges.dentistry
class _TranslationsReferenceCopyCollegesDentistryDe extends TranslationsReferenceCopyCollegesDentistryEn {
	_TranslationsReferenceCopyCollegesDentistryDe._(TranslationsDe root) : this._root = root, super.internal(root);

	final TranslationsDe _root; // ignore: unused_field

	// Translations
	@override String get name_en => 'Faculty of Oral and Dental Medicine';
	@override String get name_ar => 'كلية طب الفم والأسنان';
	@override late final _TranslationsReferenceCopyCollegesDentistryAboutDe about = _TranslationsReferenceCopyCollegesDentistryAboutDe._(_root);
	@override List<String> get departments_ar => [
		'قسم جراحة الفم والوجة والفكين',
		'قسم التقويم وطب أسنان الأطفال',
		'قسم أمراض اللثة وطب الفم',
	];
	@override List<String> get departments_en => [
		'Oral and Maxillofacial Surgery',
		'Orthodontics and Pediatric Dentistry',
		'Periodontics and Oral Medicine',
	];
}

// Path: reference_copy.colleges.pharmacy
class _TranslationsReferenceCopyCollegesPharmacyDe extends TranslationsReferenceCopyCollegesPharmacyEn {
	_TranslationsReferenceCopyCollegesPharmacyDe._(TranslationsDe root) : this._root = root, super.internal(root);

	final TranslationsDe _root; // ignore: unused_field

	// Translations
	@override String get name_en => 'Faculty of Pharmacy';
	@override String get name_ar => 'كلية الصيدلة';
	@override late final _TranslationsReferenceCopyCollegesPharmacyAboutDe about = _TranslationsReferenceCopyCollegesPharmacyAboutDe._(_root);
	@override List<String> get departments_ar => [
		'قسم الكيمياء الصيدلية',
		'قسم العقاقير',
		'قسم الصيدلة الإكلينيكية',
	];
	@override List<String> get departments_en => [
		'Pharmaceutical Chemistry',
		'Pharmacognosy',
		'Clinical Pharmacy',
	];
}

// Path: reference_copy.colleges.engineering
class _TranslationsReferenceCopyCollegesEngineeringDe extends TranslationsReferenceCopyCollegesEngineeringEn {
	_TranslationsReferenceCopyCollegesEngineeringDe._(TranslationsDe root) : this._root = root, super.internal(root);

	final TranslationsDe _root; // ignore: unused_field

	// Translations
	@override String get name_en => 'Faculty of Engineering';
	@override String get name_ar => 'كلية الهندسة';
	@override late final _TranslationsReferenceCopyCollegesEngineeringAboutDe about = _TranslationsReferenceCopyCollegesEngineeringAboutDe._(_root);
	@override List<String> get departments_ar => [
		'قسم الهندسة المعمارية',
		'قسم الهندسة المدنية',
		'قسم هندسة الذكاء الاصطناعي',
	];
	@override List<String> get departments_en => [
		'Architectural Engineering',
		'Civil Engineering',
		'AI Engineering',
	];
}

// Path: reference_copy.colleges.pt
class _TranslationsReferenceCopyCollegesPtDe extends TranslationsReferenceCopyCollegesPtEn {
	_TranslationsReferenceCopyCollegesPtDe._(TranslationsDe root) : this._root = root, super.internal(root);

	final TranslationsDe _root; // ignore: unused_field

	// Translations
	@override String get name_en => 'Faculty of Physical Therapy';
	@override String get name_ar => 'كلية العلاج الطبيعي';
	@override late final _TranslationsReferenceCopyCollegesPtAboutDe about = _TranslationsReferenceCopyCollegesPtAboutDe._(_root);
	@override List<String> get departments_ar => [
		'قسم الميكانيكا الحيوية',
		'قسم العلاج الطبيعي لأمراض العظام',
		'قسم العلاج الطبيعي للأعصاب',
	];
	@override List<String> get departments_en => [
		'Biomechanics',
		'Orthopedic PT',
		'Neurological PT',
	];
}

// Path: reference_copy.colleges.business
class _TranslationsReferenceCopyCollegesBusinessDe extends TranslationsReferenceCopyCollegesBusinessEn {
	_TranslationsReferenceCopyCollegesBusinessDe._(TranslationsDe root) : this._root = root, super.internal(root);

	final TranslationsDe _root; // ignore: unused_field

	// Translations
	@override String get name_en => 'Faculty of Business Administration';
	@override String get name_ar => 'كلية إدارة الأعمال';
	@override late final _TranslationsReferenceCopyCollegesBusinessAboutDe about = _TranslationsReferenceCopyCollegesBusinessAboutDe._(_root);
	@override List<String> get departments_ar => [
		'قسم المحاسبة',
		'قسم إدارة الأعمال',
		'قسم الاقتصاد',
	];
	@override List<String> get departments_en => [
		'Accounting',
		'Business Management',
		'Economics',
	];
}

// Path: reference_copy.colleges.arts
class _TranslationsReferenceCopyCollegesArtsDe extends TranslationsReferenceCopyCollegesArtsEn {
	_TranslationsReferenceCopyCollegesArtsDe._(TranslationsDe root) : this._root = root, super.internal(root);

	final TranslationsDe _root; // ignore: unused_field

	// Translations
	@override String get name_en => 'Faculty of Fine Arts and Design';
	@override String get name_ar => 'كلية الفنون الجميلة والتصميم';
	@override late final _TranslationsReferenceCopyCollegesArtsAboutDe about = _TranslationsReferenceCopyCollegesArtsAboutDe._(_root);
	@override List<String> get departments_ar => [
		'برنامج العمارة الداخلية',
		'برنامج الجرافيك والفنون الرقمية',
		'برنامج الرسوم المتحركة',
	];
	@override List<String> get departments_en => [
		'Interior Architecture',
		'Graphics and Digital Arts',
		'Animation',
	];
}

// Path: reference_copy.colleges.medicine
class _TranslationsReferenceCopyCollegesMedicineDe extends TranslationsReferenceCopyCollegesMedicineEn {
	_TranslationsReferenceCopyCollegesMedicineDe._(TranslationsDe root) : this._root = root, super.internal(root);

	final TranslationsDe _root; // ignore: unused_field

	// Translations
	@override String get name_en => 'Faculty of Medicine';
	@override String get name_ar => 'كلية الطب البشري';
	@override late final _TranslationsReferenceCopyCollegesMedicineAboutDe about = _TranslationsReferenceCopyCollegesMedicineAboutDe._(_root);
	@override List<String> get departments_ar => [
		'قسم التشريح البشري',
		'قسم الكيمياء الحيوية',
		'قسم علم الأمراض',
	];
	@override List<String> get departments_en => [
		'Human Anatomy',
		'Biochemistry',
		'Pathology',
	];
}

// Path: reference_copy.colleges.health
class _TranslationsReferenceCopyCollegesHealthDe extends TranslationsReferenceCopyCollegesHealthEn {
	_TranslationsReferenceCopyCollegesHealthDe._(TranslationsDe root) : this._root = root, super.internal(root);

	final TranslationsDe _root; // ignore: unused_field

	// Translations
	@override String get name_en => 'Faculty of Applied Health Sciences Technology';
	@override String get name_ar => 'كلية تكنولوجيا العلوم الصحية التطبيقية';
	@override late final _TranslationsReferenceCopyCollegesHealthAboutDe about = _TranslationsReferenceCopyCollegesHealthAboutDe._(_root);
	@override List<String> get departments_ar => [
		'تكنولوجيا المختبرات الطبية',
		'تكنولوجيا الأشعة والتصوير',
		'تكنولوجيا الرعاية التنفسية',
	];
	@override List<String> get departments_en => [
		'Medical Lab Tech',
		'Radiology and Imaging',
		'Respiratory Care',
	];
}

// Path: reference_copy.colleges.ai
class _TranslationsReferenceCopyCollegesAiDe extends TranslationsReferenceCopyCollegesAiEn {
	_TranslationsReferenceCopyCollegesAiDe._(TranslationsDe root) : this._root = root, super.internal(root);

	final TranslationsDe _root; // ignore: unused_field

	// Translations
	@override String get name_en => 'Faculty of Artificial Intelligence and Informatics';
	@override String get name_ar => 'كلية الذكاء الاصطناعي والمعلوماتية';
	@override late final _TranslationsReferenceCopyCollegesAiAboutDe about = _TranslationsReferenceCopyCollegesAiAboutDe._(_root);
	@override List<String> get departments_ar => [
		'الحوسبة الطبية الحيوية',
		'الأمن السيبراني',
		'روبوتات وذكاء اصطناعي',
	];
	@override List<String> get departments_en => [
		'Biomedical Computing',
		'Cybersecurity',
		'Robotics and AI',
	];
}

// Path: reference_copy.colleges.linguistics
class _TranslationsReferenceCopyCollegesLinguisticsDe extends TranslationsReferenceCopyCollegesLinguisticsEn {
	_TranslationsReferenceCopyCollegesLinguisticsDe._(TranslationsDe root) : this._root = root, super.internal(root);

	final TranslationsDe _root; // ignore: unused_field

	// Translations
	@override String get name_en => 'Faculty of Al-Alsun and Translation';
	@override String get name_ar => 'كلية الألسن والترجمة';
	@override late final _TranslationsReferenceCopyCollegesLinguisticsAboutDe about = _TranslationsReferenceCopyCollegesLinguisticsAboutDe._(_root);
	@override List<String> get departments_ar => [
		'قسم اللغة الإنجليزية',
		'قسم اللغة الألمانية',
		'قسم اللغة الصينية',
	];
	@override List<String> get departments_en => [
		'English Department',
		'German Department',
		'Chinese Department',
	];
}

// Path: reference_copy.colleges.nursing
class _TranslationsReferenceCopyCollegesNursingDe extends TranslationsReferenceCopyCollegesNursingEn {
	_TranslationsReferenceCopyCollegesNursingDe._(TranslationsDe root) : this._root = root, super.internal(root);

	final TranslationsDe _root; // ignore: unused_field

	// Translations
	@override String get name_en => 'Faculty of Nursing';
	@override String get name_ar => 'كلية التمريض';
}

// Path: reference_copy.identity.applied_health
class _TranslationsReferenceCopyIdentityAppliedHealthDe extends TranslationsReferenceCopyIdentityAppliedHealthEn {
	_TranslationsReferenceCopyIdentityAppliedHealthDe._(TranslationsDe root) : this._root = root, super.internal(root);

	final TranslationsDe _root; // ignore: unused_field

	// Translations
	@override String get name_en => 'Applied Health';
	@override String get name_ar => 'العلوم الصحية التطبيقية';
}

// Path: reference_copy.identity.medical_laboratories_technology
class _TranslationsReferenceCopyIdentityMedicalLaboratoriesTechnologyDe extends TranslationsReferenceCopyIdentityMedicalLaboratoriesTechnologyEn {
	_TranslationsReferenceCopyIdentityMedicalLaboratoriesTechnologyDe._(TranslationsDe root) : this._root = root, super.internal(root);

	final TranslationsDe _root; // ignore: unused_field

	// Translations
	@override String get name_en => 'Medical Labs';
	@override String get name_ar => 'تكنولوجيا المختبرات الطبية';
}

// Path: reference_copy.identity.radiology_and_imaging_technology
class _TranslationsReferenceCopyIdentityRadiologyAndImagingTechnologyDe extends TranslationsReferenceCopyIdentityRadiologyAndImagingTechnologyEn {
	_TranslationsReferenceCopyIdentityRadiologyAndImagingTechnologyDe._(TranslationsDe root) : this._root = root, super.internal(root);

	final TranslationsDe _root; // ignore: unused_field

	// Translations
	@override String get name_en => 'Radiology';
	@override String get name_ar => 'تكنولوجيا الأشعة والتصوير الطبي';
}

// Path: reference_copy.identity.respiratory_care_technology
class _TranslationsReferenceCopyIdentityRespiratoryCareTechnologyDe extends TranslationsReferenceCopyIdentityRespiratoryCareTechnologyEn {
	_TranslationsReferenceCopyIdentityRespiratoryCareTechnologyDe._(TranslationsDe root) : this._root = root, super.internal(root);

	final TranslationsDe _root; // ignore: unused_field

	// Translations
	@override String get name_en => 'Respiratory Care';
	@override String get name_ar => 'تكنولوجيا الرعاية التنفسية';
}

// Path: reference_copy.identity.dental_prosthetics_technology
class _TranslationsReferenceCopyIdentityDentalProstheticsTechnologyDe extends TranslationsReferenceCopyIdentityDentalProstheticsTechnologyEn {
	_TranslationsReferenceCopyIdentityDentalProstheticsTechnologyDe._(TranslationsDe root) : this._root = root, super.internal(root);

	final TranslationsDe _root; // ignore: unused_field

	// Translations
	@override String get name_en => 'Dental Prosthetics';
	@override String get name_ar => 'تكنولوجيا الاستعاضة الصناعية للأسنان';
}

// Path: reference_copy.identity.health_administration_and_informatics_technology
class _TranslationsReferenceCopyIdentityHealthAdministrationAndInformaticsTechnologyDe extends TranslationsReferenceCopyIdentityHealthAdministrationAndInformaticsTechnologyEn {
	_TranslationsReferenceCopyIdentityHealthAdministrationAndInformaticsTechnologyDe._(TranslationsDe root) : this._root = root, super.internal(root);

	final TranslationsDe _root; // ignore: unused_field

	// Translations
	@override String get name_en => 'Health Admin';
	@override String get name_ar => 'تكنولوجيا الإدارة الصحية والمعلوماتية';
}

// Path: reference_copy.identity.business
class _TranslationsReferenceCopyIdentityBusinessDe extends TranslationsReferenceCopyIdentityBusinessEn {
	_TranslationsReferenceCopyIdentityBusinessDe._(TranslationsDe root) : this._root = root, super.internal(root);

	final TranslationsDe _root; // ignore: unused_field

	// Translations
	@override String get name_en => 'Business';
	@override String get name_ar => 'إدارة الأعمال';
}

// Path: reference_copy.identity.accounting
class _TranslationsReferenceCopyIdentityAccountingDe extends TranslationsReferenceCopyIdentityAccountingEn {
	_TranslationsReferenceCopyIdentityAccountingDe._(TranslationsDe root) : this._root = root, super.internal(root);

	final TranslationsDe _root; // ignore: unused_field

	// Translations
	@override String get name_en => 'Accounting';
	@override String get name_ar => 'المحاسبة';
}

// Path: reference_copy.identity.business_management
class _TranslationsReferenceCopyIdentityBusinessManagementDe extends TranslationsReferenceCopyIdentityBusinessManagementEn {
	_TranslationsReferenceCopyIdentityBusinessManagementDe._(TranslationsDe root) : this._root = root, super.internal(root);

	final TranslationsDe _root; // ignore: unused_field

	// Translations
	@override String get name_en => 'Management';
	@override String get name_ar => 'إدارة الأعمال';
}

// Path: reference_copy.identity.economics
class _TranslationsReferenceCopyIdentityEconomicsDe extends TranslationsReferenceCopyIdentityEconomicsEn {
	_TranslationsReferenceCopyIdentityEconomicsDe._(TranslationsDe root) : this._root = root, super.internal(root);

	final TranslationsDe _root; // ignore: unused_field

	// Translations
	@override String get name_en => 'Economics';
	@override String get name_ar => 'الاقتصاد';
}

// Path: reference_copy.identity.marketing
class _TranslationsReferenceCopyIdentityMarketingDe extends TranslationsReferenceCopyIdentityMarketingEn {
	_TranslationsReferenceCopyIdentityMarketingDe._(TranslationsDe root) : this._root = root, super.internal(root);

	final TranslationsDe _root; // ignore: unused_field

	// Translations
	@override String get name_en => 'Marketing';
	@override String get name_ar => 'التسويق';
}

// Path: reference_copy.identity.accounting_english
class _TranslationsReferenceCopyIdentityAccountingEnglishDe extends TranslationsReferenceCopyIdentityAccountingEnglishEn {
	_TranslationsReferenceCopyIdentityAccountingEnglishDe._(TranslationsDe root) : this._root = root, super.internal(root);

	final TranslationsDe _root; // ignore: unused_field

	// Translations
	@override String get name_en => 'Accounting (EN)';
	@override String get name_ar => 'برنامج المحاسبة (الإنجليزية)';
}

// Path: reference_copy.identity.business_english
class _TranslationsReferenceCopyIdentityBusinessEnglishDe extends TranslationsReferenceCopyIdentityBusinessEnglishEn {
	_TranslationsReferenceCopyIdentityBusinessEnglishDe._(TranslationsDe root) : this._root = root, super.internal(root);

	final TranslationsDe _root; // ignore: unused_field

	// Translations
	@override String get name_en => 'Business (EN)';
	@override String get name_ar => 'برنامج إدارة الأعمال (الإنجليزية)';
}

// Path: reference_copy.identity.dentistry
class _TranslationsReferenceCopyIdentityDentistryDe extends TranslationsReferenceCopyIdentityDentistryEn {
	_TranslationsReferenceCopyIdentityDentistryDe._(TranslationsDe root) : this._root = root, super.internal(root);

	final TranslationsDe _root; // ignore: unused_field

	// Translations
	@override String get name_en => 'Dentistry';
	@override String get name_ar => 'طب الأسنان';
}

// Path: reference_copy.identity.basic_dental_sciences
class _TranslationsReferenceCopyIdentityBasicDentalSciencesDe extends TranslationsReferenceCopyIdentityBasicDentalSciencesEn {
	_TranslationsReferenceCopyIdentityBasicDentalSciencesDe._(TranslationsDe root) : this._root = root, super.internal(root);

	final TranslationsDe _root; // ignore: unused_field

	// Translations
	@override String get name_en => 'Basic Dental';
	@override String get name_ar => 'العلوم الأساسية في طب الأسنان';
}

// Path: reference_copy.identity.basic_medical_clinical_sciences
class _TranslationsReferenceCopyIdentityBasicMedicalClinicalSciencesDe extends TranslationsReferenceCopyIdentityBasicMedicalClinicalSciencesEn {
	_TranslationsReferenceCopyIdentityBasicMedicalClinicalSciencesDe._(TranslationsDe root) : this._root = root, super.internal(root);

	final TranslationsDe _root; // ignore: unused_field

	// Translations
	@override String get name_en => 'Clinical Sciences';
	@override String get name_ar => 'العلوم الطبية والسريرية';
}

// Path: reference_copy.identity.oral_maxillofacial_surgery
class _TranslationsReferenceCopyIdentityOralMaxillofacialSurgeryDe extends TranslationsReferenceCopyIdentityOralMaxillofacialSurgeryEn {
	_TranslationsReferenceCopyIdentityOralMaxillofacialSurgeryDe._(TranslationsDe root) : this._root = root, super.internal(root);

	final TranslationsDe _root; // ignore: unused_field

	// Translations
	@override String get name_en => 'Oral Surgery';
	@override String get name_ar => 'جراحة الفم والوجه والفكين';
}

// Path: reference_copy.identity.orthodontics_pediatric_dentistry
class _TranslationsReferenceCopyIdentityOrthodonticsPediatricDentistryDe extends TranslationsReferenceCopyIdentityOrthodonticsPediatricDentistryEn {
	_TranslationsReferenceCopyIdentityOrthodonticsPediatricDentistryDe._(TranslationsDe root) : this._root = root, super.internal(root);

	final TranslationsDe _root; // ignore: unused_field

	// Translations
	@override String get name_en => 'Orthodontics';
	@override String get name_ar => 'تقويم الأسنان وطب الأطفال';
}

// Path: reference_copy.identity.periodontology_oral_medicine
class _TranslationsReferenceCopyIdentityPeriodontologyOralMedicineDe extends TranslationsReferenceCopyIdentityPeriodontologyOralMedicineEn {
	_TranslationsReferenceCopyIdentityPeriodontologyOralMedicineDe._(TranslationsDe root) : this._root = root, super.internal(root);

	final TranslationsDe _root; // ignore: unused_field

	// Translations
	@override String get name_en => 'Periodontology';
	@override String get name_ar => 'طب أمراض اللثة والفم';
}

// Path: reference_copy.identity.prosthodontics
class _TranslationsReferenceCopyIdentityProsthodonticsDe extends TranslationsReferenceCopyIdentityProsthodonticsEn {
	_TranslationsReferenceCopyIdentityProsthodonticsDe._(TranslationsDe root) : this._root = root, super.internal(root);

	final TranslationsDe _root; // ignore: unused_field

	// Translations
	@override String get name_en => 'Prosthodontics';
	@override String get name_ar => 'الاستعاضة الصناعية';
}

// Path: reference_copy.identity.conservative_endodontics
class _TranslationsReferenceCopyIdentityConservativeEndodonticsDe extends TranslationsReferenceCopyIdentityConservativeEndodonticsEn {
	_TranslationsReferenceCopyIdentityConservativeEndodonticsDe._(TranslationsDe root) : this._root = root, super.internal(root);

	final TranslationsDe _root; // ignore: unused_field

	// Translations
	@override String get name_en => 'Endodontics';
	@override String get name_ar => 'العلاج التحفظي وعلاج الجذور';
}

// Path: reference_copy.identity.engineering
class _TranslationsReferenceCopyIdentityEngineeringDe extends TranslationsReferenceCopyIdentityEngineeringEn {
	_TranslationsReferenceCopyIdentityEngineeringDe._(TranslationsDe root) : this._root = root, super.internal(root);

	final TranslationsDe _root; // ignore: unused_field

	// Translations
	@override String get name_en => 'Engineering';
	@override String get name_ar => 'الهندسة';
}

// Path: reference_copy.identity.architectural_engineering
class _TranslationsReferenceCopyIdentityArchitecturalEngineeringDe extends TranslationsReferenceCopyIdentityArchitecturalEngineeringEn {
	_TranslationsReferenceCopyIdentityArchitecturalEngineeringDe._(TranslationsDe root) : this._root = root, super.internal(root);

	final TranslationsDe _root; // ignore: unused_field

	// Translations
	@override String get name_en => 'Architecture';
	@override String get name_ar => 'الهندسة المعمارية';
}

// Path: reference_copy.identity.basic_sciences_eng
class _TranslationsReferenceCopyIdentityBasicSciencesEngDe extends TranslationsReferenceCopyIdentityBasicSciencesEngEn {
	_TranslationsReferenceCopyIdentityBasicSciencesEngDe._(TranslationsDe root) : this._root = root, super.internal(root);

	final TranslationsDe _root; // ignore: unused_field

	// Translations
	@override String get name_en => 'Basic Sciences';
	@override String get name_ar => 'العلوم الأساسية';
}

// Path: reference_copy.identity.civil_engineering
class _TranslationsReferenceCopyIdentityCivilEngineeringDe extends TranslationsReferenceCopyIdentityCivilEngineeringEn {
	_TranslationsReferenceCopyIdentityCivilEngineeringDe._(TranslationsDe root) : this._root = root, super.internal(root);

	final TranslationsDe _root; // ignore: unused_field

	// Translations
	@override String get name_en => 'Civil Eng';
	@override String get name_ar => 'الهندسة المدنية';
}

// Path: reference_copy.identity.mechanical_engineering
class _TranslationsReferenceCopyIdentityMechanicalEngineeringDe extends TranslationsReferenceCopyIdentityMechanicalEngineeringEn {
	_TranslationsReferenceCopyIdentityMechanicalEngineeringDe._(TranslationsDe root) : this._root = root, super.internal(root);

	final TranslationsDe _root; // ignore: unused_field

	// Translations
	@override String get name_en => 'Mechanical Eng';
	@override String get name_ar => 'الهندسة الميكانيكية';
}

// Path: reference_copy.identity.electrical_engineering
class _TranslationsReferenceCopyIdentityElectricalEngineeringDe extends TranslationsReferenceCopyIdentityElectricalEngineeringEn {
	_TranslationsReferenceCopyIdentityElectricalEngineeringDe._(TranslationsDe root) : this._root = root, super.internal(root);

	final TranslationsDe _root; // ignore: unused_field

	// Translations
	@override String get name_en => 'Electrical Eng';
	@override String get name_ar => 'الهندسة الكهربائية';
}

// Path: reference_copy.identity.artificial_intelligence_engineering
class _TranslationsReferenceCopyIdentityArtificialIntelligenceEngineeringDe extends TranslationsReferenceCopyIdentityArtificialIntelligenceEngineeringEn {
	_TranslationsReferenceCopyIdentityArtificialIntelligenceEngineeringDe._(TranslationsDe root) : this._root = root, super.internal(root);

	final TranslationsDe _root; // ignore: unused_field

	// Translations
	@override String get name_en => 'AI Eng';
	@override String get name_ar => 'هندسة الذكاء الاصطناعي';
}

// Path: reference_copy.identity.fine_arts
class _TranslationsReferenceCopyIdentityFineArtsDe extends TranslationsReferenceCopyIdentityFineArtsEn {
	_TranslationsReferenceCopyIdentityFineArtsDe._(TranslationsDe root) : this._root = root, super.internal(root);

	final TranslationsDe _root; // ignore: unused_field

	// Translations
	@override String get name_en => 'Fine Arts';
	@override String get name_ar => 'الفنون الجميلة';
}

// Path: reference_copy.identity.interior_design_architecture
class _TranslationsReferenceCopyIdentityInteriorDesignArchitectureDe extends TranslationsReferenceCopyIdentityInteriorDesignArchitectureEn {
	_TranslationsReferenceCopyIdentityInteriorDesignArchitectureDe._(TranslationsDe root) : this._root = root, super.internal(root);

	final TranslationsDe _root; // ignore: unused_field

	// Translations
	@override String get name_en => 'Interior Design';
	@override String get name_ar => 'التصميم الداخلي والعمارة';
}

// Path: reference_copy.identity.furniture_design_production
class _TranslationsReferenceCopyIdentityFurnitureDesignProductionDe extends TranslationsReferenceCopyIdentityFurnitureDesignProductionEn {
	_TranslationsReferenceCopyIdentityFurnitureDesignProductionDe._(TranslationsDe root) : this._root = root, super.internal(root);

	final TranslationsDe _root; // ignore: unused_field

	// Translations
	@override String get name_en => 'Furniture Design';
	@override String get name_ar => 'تكنولوجيا تصميم وإنتاج الأثاث';
}

// Path: reference_copy.identity.graphic_digital_arts
class _TranslationsReferenceCopyIdentityGraphicDigitalArtsDe extends TranslationsReferenceCopyIdentityGraphicDigitalArtsEn {
	_TranslationsReferenceCopyIdentityGraphicDigitalArtsDe._(TranslationsDe root) : this._root = root, super.internal(root);

	final TranslationsDe _root; // ignore: unused_field

	// Translations
	@override String get name_en => 'Graphic Arts';
	@override String get name_ar => 'الجرافيك والفنون الرقمية';
}

// Path: reference_copy.identity.animation_multimedia
class _TranslationsReferenceCopyIdentityAnimationMultimediaDe extends TranslationsReferenceCopyIdentityAnimationMultimediaEn {
	_TranslationsReferenceCopyIdentityAnimationMultimediaDe._(TranslationsDe root) : this._root = root, super.internal(root);

	final TranslationsDe _root; // ignore: unused_field

	// Translations
	@override String get name_en => 'Animation';
	@override String get name_ar => 'الرسوم المتحركة والوسائط المتعددة';
}

// Path: reference_copy.identity.medicine
class _TranslationsReferenceCopyIdentityMedicineDe extends TranslationsReferenceCopyIdentityMedicineEn {
	_TranslationsReferenceCopyIdentityMedicineDe._(TranslationsDe root) : this._root = root, super.internal(root);

	final TranslationsDe _root; // ignore: unused_field

	// Translations
	@override String get name_en => 'Medicine';
	@override String get name_ar => 'الطب البشري';
}

// Path: reference_copy.identity.medical_education
class _TranslationsReferenceCopyIdentityMedicalEducationDe extends TranslationsReferenceCopyIdentityMedicalEducationEn {
	_TranslationsReferenceCopyIdentityMedicalEducationDe._(TranslationsDe root) : this._root = root, super.internal(root);

	final TranslationsDe _root; // ignore: unused_field

	// Translations
	@override String get name_en => 'Med Education';
	@override String get name_ar => 'التعليم الطبي';
}

// Path: reference_copy.identity.histology_cell_biology
class _TranslationsReferenceCopyIdentityHistologyCellBiologyDe extends TranslationsReferenceCopyIdentityHistologyCellBiologyEn {
	_TranslationsReferenceCopyIdentityHistologyCellBiologyDe._(TranslationsDe root) : this._root = root, super.internal(root);

	final TranslationsDe _root; // ignore: unused_field

	// Translations
	@override String get name_en => 'Histology';
	@override String get name_ar => 'علم الأنسجة وبيولوجيا الخلية';
}

// Path: reference_copy.identity.human_anatomy_embryology
class _TranslationsReferenceCopyIdentityHumanAnatomyEmbryologyDe extends TranslationsReferenceCopyIdentityHumanAnatomyEmbryologyEn {
	_TranslationsReferenceCopyIdentityHumanAnatomyEmbryologyDe._(TranslationsDe root) : this._root = root, super.internal(root);

	final TranslationsDe _root; // ignore: unused_field

	// Translations
	@override String get name_en => 'Anatomy';
	@override String get name_ar => 'التشريح البشري وعلم الأجنة';
}

// Path: reference_copy.identity.medical_physiology
class _TranslationsReferenceCopyIdentityMedicalPhysiologyDe extends TranslationsReferenceCopyIdentityMedicalPhysiologyEn {
	_TranslationsReferenceCopyIdentityMedicalPhysiologyDe._(TranslationsDe root) : this._root = root, super.internal(root);

	final TranslationsDe _root; // ignore: unused_field

	// Translations
	@override String get name_en => 'Physiology';
	@override String get name_ar => 'الفسيولوجيا الطبية';
}

// Path: reference_copy.identity.medical_microbiology_immunology
class _TranslationsReferenceCopyIdentityMedicalMicrobiologyImmunologyDe extends TranslationsReferenceCopyIdentityMedicalMicrobiologyImmunologyEn {
	_TranslationsReferenceCopyIdentityMedicalMicrobiologyImmunologyDe._(TranslationsDe root) : this._root = root, super.internal(root);

	final TranslationsDe _root; // ignore: unused_field

	// Translations
	@override String get name_en => 'Microbiology';
	@override String get name_ar => 'الميكروبيولوجيا والمناعة';
}

// Path: reference_copy.identity.forensic_medicine_toxicology
class _TranslationsReferenceCopyIdentityForensicMedicineToxicologyDe extends TranslationsReferenceCopyIdentityForensicMedicineToxicologyEn {
	_TranslationsReferenceCopyIdentityForensicMedicineToxicologyDe._(TranslationsDe root) : this._root = root, super.internal(root);

	final TranslationsDe _root; // ignore: unused_field

	// Translations
	@override String get name_en => 'Forensic';
	@override String get name_ar => 'الطب الشرعي والسموم';
}

// Path: reference_copy.identity.community_medicine_public_health
class _TranslationsReferenceCopyIdentityCommunityMedicinePublicHealthDe extends TranslationsReferenceCopyIdentityCommunityMedicinePublicHealthEn {
	_TranslationsReferenceCopyIdentityCommunityMedicinePublicHealthDe._(TranslationsDe root) : this._root = root, super.internal(root);

	final TranslationsDe _root; // ignore: unused_field

	// Translations
	@override String get name_en => 'Public Health';
	@override String get name_ar => 'طب المجتمع والصحة العامة';
}

// Path: reference_copy.identity.biochemistry
class _TranslationsReferenceCopyIdentityBiochemistryDe extends TranslationsReferenceCopyIdentityBiochemistryEn {
	_TranslationsReferenceCopyIdentityBiochemistryDe._(TranslationsDe root) : this._root = root, super.internal(root);

	final TranslationsDe _root; // ignore: unused_field

	// Translations
	@override String get name_en => 'Biochemistry';
	@override String get name_ar => 'الكيمياء الحيوية';
}

// Path: reference_copy.identity.pathology
class _TranslationsReferenceCopyIdentityPathologyDe extends TranslationsReferenceCopyIdentityPathologyEn {
	_TranslationsReferenceCopyIdentityPathologyDe._(TranslationsDe root) : this._root = root, super.internal(root);

	final TranslationsDe _root; // ignore: unused_field

	// Translations
	@override String get name_en => 'Pathology';
	@override String get name_ar => 'الباثولوجيا (علم الأمراض)';
}

// Path: reference_copy.identity.linguistics
class _TranslationsReferenceCopyIdentityLinguisticsDe extends TranslationsReferenceCopyIdentityLinguisticsEn {
	_TranslationsReferenceCopyIdentityLinguisticsDe._(TranslationsDe root) : this._root = root, super.internal(root);

	final TranslationsDe _root; // ignore: unused_field

	// Translations
	@override String get name_en => 'Linguistics';
	@override String get name_ar => 'الألسن والترجمة';
}

// Path: reference_copy.identity.english_program
class _TranslationsReferenceCopyIdentityEnglishProgramDe extends TranslationsReferenceCopyIdentityEnglishProgramEn {
	_TranslationsReferenceCopyIdentityEnglishProgramDe._(TranslationsDe root) : this._root = root, super.internal(root);

	final TranslationsDe _root; // ignore: unused_field

	// Translations
	@override String get name_en => 'English';
	@override String get name_ar => 'برنامج اللغة الإنجليزية';
}

// Path: reference_copy.identity.german_program
class _TranslationsReferenceCopyIdentityGermanProgramDe extends TranslationsReferenceCopyIdentityGermanProgramEn {
	_TranslationsReferenceCopyIdentityGermanProgramDe._(TranslationsDe root) : this._root = root, super.internal(root);

	final TranslationsDe _root; // ignore: unused_field

	// Translations
	@override String get name_en => 'German';
	@override String get name_ar => 'برنامج اللغة الألمانية';
}

// Path: reference_copy.identity.chinese_program
class _TranslationsReferenceCopyIdentityChineseProgramDe extends TranslationsReferenceCopyIdentityChineseProgramEn {
	_TranslationsReferenceCopyIdentityChineseProgramDe._(TranslationsDe root) : this._root = root, super.internal(root);

	final TranslationsDe _root; // ignore: unused_field

	// Translations
	@override String get name_en => 'Chinese';
	@override String get name_ar => 'برنامج اللغة الصينية';
}

// Path: reference_copy.identity.french_department
class _TranslationsReferenceCopyIdentityFrenchDepartmentDe extends TranslationsReferenceCopyIdentityFrenchDepartmentEn {
	_TranslationsReferenceCopyIdentityFrenchDepartmentDe._(TranslationsDe root) : this._root = root, super.internal(root);

	final TranslationsDe _root; // ignore: unused_field

	// Translations
	@override String get name_en => 'French';
	@override String get name_ar => 'قسم اللغة الفرنسية';
}

// Path: reference_copy.identity.translation_department
class _TranslationsReferenceCopyIdentityTranslationDepartmentDe extends TranslationsReferenceCopyIdentityTranslationDepartmentEn {
	_TranslationsReferenceCopyIdentityTranslationDepartmentDe._(TranslationsDe root) : this._root = root, super.internal(root);

	final TranslationsDe _root; // ignore: unused_field

	// Translations
	@override String get name_en => 'Translation';
	@override String get name_ar => 'قسم الترجمة';
}

// Path: reference_copy.identity.pharmacy
class _TranslationsReferenceCopyIdentityPharmacyDe extends TranslationsReferenceCopyIdentityPharmacyEn {
	_TranslationsReferenceCopyIdentityPharmacyDe._(TranslationsDe root) : this._root = root, super.internal(root);

	final TranslationsDe _root; // ignore: unused_field

	// Translations
	@override String get name_en => 'Pharmacy';
	@override String get name_ar => 'الصيدلة';
}

// Path: reference_copy.identity.clinical_pharmacy
class _TranslationsReferenceCopyIdentityClinicalPharmacyDe extends TranslationsReferenceCopyIdentityClinicalPharmacyEn {
	_TranslationsReferenceCopyIdentityClinicalPharmacyDe._(TranslationsDe root) : this._root = root, super.internal(root);

	final TranslationsDe _root; // ignore: unused_field

	// Translations
	@override String get name_en => 'Clinical Pharmacy';
	@override String get name_ar => 'الصيدلة الإكلينيكية';
}

// Path: reference_copy.identity.pharmaceutical_chemistry
class _TranslationsReferenceCopyIdentityPharmaceuticalChemistryDe extends TranslationsReferenceCopyIdentityPharmaceuticalChemistryEn {
	_TranslationsReferenceCopyIdentityPharmaceuticalChemistryDe._(TranslationsDe root) : this._root = root, super.internal(root);

	final TranslationsDe _root; // ignore: unused_field

	// Translations
	@override String get name_en => 'Pharma Chem';
	@override String get name_ar => 'الكيمياء الصيدلية';
}

// Path: reference_copy.identity.pharmacology_biochemistry
class _TranslationsReferenceCopyIdentityPharmacologyBiochemistryDe extends TranslationsReferenceCopyIdentityPharmacologyBiochemistryEn {
	_TranslationsReferenceCopyIdentityPharmacologyBiochemistryDe._(TranslationsDe root) : this._root = root, super.internal(root);

	final TranslationsDe _root; // ignore: unused_field

	// Translations
	@override String get name_en => 'Pharmacology';
	@override String get name_ar => 'علم الأدوية والكيمياء الحيوية';
}

// Path: reference_copy.identity.pharmacognosy
class _TranslationsReferenceCopyIdentityPharmacognosyDe extends TranslationsReferenceCopyIdentityPharmacognosyEn {
	_TranslationsReferenceCopyIdentityPharmacognosyDe._(TranslationsDe root) : this._root = root, super.internal(root);

	final TranslationsDe _root; // ignore: unused_field

	// Translations
	@override String get name_en => 'Pharmacognosy';
	@override String get name_ar => 'العقاقير';
}

// Path: reference_copy.identity.pharm_microbiology_immunology
class _TranslationsReferenceCopyIdentityPharmMicrobiologyImmunologyDe extends TranslationsReferenceCopyIdentityPharmMicrobiologyImmunologyEn {
	_TranslationsReferenceCopyIdentityPharmMicrobiologyImmunologyDe._(TranslationsDe root) : this._root = root, super.internal(root);

	final TranslationsDe _root; // ignore: unused_field

	// Translations
	@override String get name_en => 'Microbiology';
	@override String get name_ar => 'الميكروبيولوجيا والمناعة';
}

// Path: reference_copy.identity.pharmaceutical_technology
class _TranslationsReferenceCopyIdentityPharmaceuticalTechnologyDe extends TranslationsReferenceCopyIdentityPharmaceuticalTechnologyEn {
	_TranslationsReferenceCopyIdentityPharmaceuticalTechnologyDe._(TranslationsDe root) : this._root = root, super.internal(root);

	final TranslationsDe _root; // ignore: unused_field

	// Translations
	@override String get name_en => 'Pharma Tech';
	@override String get name_ar => 'التكنولوجيا الصيدلية';
}

// Path: reference_copy.identity.pharmacy_practice
class _TranslationsReferenceCopyIdentityPharmacyPracticeDe extends TranslationsReferenceCopyIdentityPharmacyPracticeEn {
	_TranslationsReferenceCopyIdentityPharmacyPracticeDe._(TranslationsDe root) : this._root = root, super.internal(root);

	final TranslationsDe _root; // ignore: unused_field

	// Translations
	@override String get name_en => 'Pharmacy Practice';
	@override String get name_ar => 'الممارسة الصيدلية';
}

// Path: reference_copy.identity.physical_therapy
class _TranslationsReferenceCopyIdentityPhysicalTherapyDe extends TranslationsReferenceCopyIdentityPhysicalTherapyEn {
	_TranslationsReferenceCopyIdentityPhysicalTherapyDe._(TranslationsDe root) : this._root = root, super.internal(root);

	final TranslationsDe _root; // ignore: unused_field

	// Translations
	@override String get name_en => 'Physical Therapy';
	@override String get name_ar => 'العلاج الطبيعي';
}

// Path: reference_copy.identity.pt_basic_sciences
class _TranslationsReferenceCopyIdentityPtBasicSciencesDe extends TranslationsReferenceCopyIdentityPtBasicSciencesEn {
	_TranslationsReferenceCopyIdentityPtBasicSciencesDe._(TranslationsDe root) : this._root = root, super.internal(root);

	final TranslationsDe _root; // ignore: unused_field

	// Translations
	@override String get name_en => 'Basic Sciences';
	@override String get name_ar => 'العلوم الأساسية للعلاج الطبيعي';
}

// Path: reference_copy.identity.biomechanics
class _TranslationsReferenceCopyIdentityBiomechanicsDe extends TranslationsReferenceCopyIdentityBiomechanicsEn {
	_TranslationsReferenceCopyIdentityBiomechanicsDe._(TranslationsDe root) : this._root = root, super.internal(root);

	final TranslationsDe _root; // ignore: unused_field

	// Translations
	@override String get name_en => 'Biomechanics';
	@override String get name_ar => 'الميكانيكا الحيوية';
}

// Path: reference_copy.identity.pt_internal_medicine
class _TranslationsReferenceCopyIdentityPtInternalMedicineDe extends TranslationsReferenceCopyIdentityPtInternalMedicineEn {
	_TranslationsReferenceCopyIdentityPtInternalMedicineDe._(TranslationsDe root) : this._root = root, super.internal(root);

	final TranslationsDe _root; // ignore: unused_field

	// Translations
	@override String get name_en => 'Internal Med';
	@override String get name_ar => 'العلاج الطبيعي للباطنة والمسنين';
}

// Path: reference_copy.identity.pt_womens_health
class _TranslationsReferenceCopyIdentityPtWomensHealthDe extends TranslationsReferenceCopyIdentityPtWomensHealthEn {
	_TranslationsReferenceCopyIdentityPtWomensHealthDe._(TranslationsDe root) : this._root = root, super.internal(root);

	final TranslationsDe _root; // ignore: unused_field

	// Translations
	@override String get name_en => 'Womens Health';
	@override String get name_ar => 'العلاج الطبيعي لصحة المرأة';
}

// Path: reference_copy.identity.pt_surgery_dermatology
class _TranslationsReferenceCopyIdentityPtSurgeryDermatologyDe extends TranslationsReferenceCopyIdentityPtSurgeryDermatologyEn {
	_TranslationsReferenceCopyIdentityPtSurgeryDermatologyDe._(TranslationsDe root) : this._root = root, super.internal(root);

	final TranslationsDe _root; // ignore: unused_field

	// Translations
	@override String get name_en => 'Surgery/Derma';
	@override String get name_ar => 'العلاج الطبيعي للجراحة والجلدية';
}

// Path: reference_copy.identity.pt_orthopedics
class _TranslationsReferenceCopyIdentityPtOrthopedicsDe extends TranslationsReferenceCopyIdentityPtOrthopedicsEn {
	_TranslationsReferenceCopyIdentityPtOrthopedicsDe._(TranslationsDe root) : this._root = root, super.internal(root);

	final TranslationsDe _root; // ignore: unused_field

	// Translations
	@override String get name_en => 'Orthopedics';
	@override String get name_ar => 'العلاج الطبيعي للعظام';
}

// Path: reference_copy.identity.pt_neurology
class _TranslationsReferenceCopyIdentityPtNeurologyDe extends TranslationsReferenceCopyIdentityPtNeurologyEn {
	_TranslationsReferenceCopyIdentityPtNeurologyDe._(TranslationsDe root) : this._root = root, super.internal(root);

	final TranslationsDe _root; // ignore: unused_field

	// Translations
	@override String get name_en => 'Neurology';
	@override String get name_ar => 'العلاج الطبيعي للجهاز العصبي';
}

// Path: reference_copy.identity.pt_pediatrics
class _TranslationsReferenceCopyIdentityPtPediatricsDe extends TranslationsReferenceCopyIdentityPtPediatricsEn {
	_TranslationsReferenceCopyIdentityPtPediatricsDe._(TranslationsDe root) : this._root = root, super.internal(root);

	final TranslationsDe _root; // ignore: unused_field

	// Translations
	@override String get name_en => 'Pediatrics';
	@override String get name_ar => 'العلاج الطبيعي للأطفال';
}

// Path: reference_copy.identity.ai
class _TranslationsReferenceCopyIdentityAiDe extends TranslationsReferenceCopyIdentityAiEn {
	_TranslationsReferenceCopyIdentityAiDe._(TranslationsDe root) : this._root = root, super.internal(root);

	final TranslationsDe _root; // ignore: unused_field

	// Translations
	@override String get name_en => 'Artificial Intelligence';
	@override String get name_ar => 'الذكاء الاصطناعي';
}

// Path: reference_copy.identity.ai_biomedical_computing
class _TranslationsReferenceCopyIdentityAiBiomedicalComputingDe extends TranslationsReferenceCopyIdentityAiBiomedicalComputingEn {
	_TranslationsReferenceCopyIdentityAiBiomedicalComputingDe._(TranslationsDe root) : this._root = root, super.internal(root);

	final TranslationsDe _root; // ignore: unused_field

	// Translations
	@override String get name_en => 'Biomedical AI';
	@override String get name_ar => 'الحوسبة الحيوية الطبية';
}

// Path: reference_copy.identity.ai_cybersecurity
class _TranslationsReferenceCopyIdentityAiCybersecurityDe extends TranslationsReferenceCopyIdentityAiCybersecurityEn {
	_TranslationsReferenceCopyIdentityAiCybersecurityDe._(TranslationsDe root) : this._root = root, super.internal(root);

	final TranslationsDe _root; // ignore: unused_field

	// Translations
	@override String get name_en => 'Cyber Security';
	@override String get name_ar => 'الأمن السيبراني الذكي';
}

// Path: reference_copy.identity.ai_data_science
class _TranslationsReferenceCopyIdentityAiDataScienceDe extends TranslationsReferenceCopyIdentityAiDataScienceEn {
	_TranslationsReferenceCopyIdentityAiDataScienceDe._(TranslationsDe root) : this._root = root, super.internal(root);

	final TranslationsDe _root; // ignore: unused_field

	// Translations
	@override String get name_en => 'Data Science';
	@override String get name_ar => 'الذكاء الاصطناعي وعلوم البيانات';
}

// Path: reference_copy.identity.ai_robotics
class _TranslationsReferenceCopyIdentityAiRoboticsDe extends TranslationsReferenceCopyIdentityAiRoboticsEn {
	_TranslationsReferenceCopyIdentityAiRoboticsDe._(TranslationsDe root) : this._root = root, super.internal(root);

	final TranslationsDe _root; // ignore: unused_field

	// Translations
	@override String get name_en => 'Robotics';
	@override String get name_ar => 'الذكاء الاصطناعي للروبوتات';
}

// Path: reference_copy.identity.ai_smart_systems
class _TranslationsReferenceCopyIdentityAiSmartSystemsDe extends TranslationsReferenceCopyIdentityAiSmartSystemsEn {
	_TranslationsReferenceCopyIdentityAiSmartSystemsDe._(TranslationsDe root) : this._root = root, super.internal(root);

	final TranslationsDe _root; // ignore: unused_field

	// Translations
	@override String get name_en => 'Smart Systems';
	@override String get name_ar => 'الأنظمة الذكية';
}

// Path: reference_copy.colleges.dentistry.about
class _TranslationsReferenceCopyCollegesDentistryAboutDe extends TranslationsReferenceCopyCollegesDentistryAboutEn {
	_TranslationsReferenceCopyCollegesDentistryAboutDe._(TranslationsDe root) : this._root = root, super.internal(root);

	final TranslationsDe _root; // ignore: unused_field

	// Translations
	@override String get origins_ar => 'تعد الكلية واحدة من المؤسسات الرائدة في تعليم طب الأسنان في المنطقة، تهدف إلى إعداد أطباء أكفاء متميزين علمياً ومهارياً.';
	@override String get origins_en => 'The faculty is one of the leading institutions in dental education in the region, aiming to prepare scientifically and skillfully distinguished competent doctors.';
	@override String get vision_ar => 'ريادة تعليم طب الأسنان والبحث العلمي على المستويين المحلي والدولي.';
	@override String get vision_en => 'Leadership in dental education and scientific research at the local and international levels.';
	@override String get mission_ar => 'تقديم برامج تعليمية وبحثية متميزة تلبي احتياجات المجتمع وتواكب التطور العالمي.';
	@override String get mission_en => 'Providing distinguished educational and research programs that meet community needs and keep pace with global developments.';
	@override List<String> get goals_ar => [
		'تطوير المهارات السريرية للطلاب',
		'تشجيع البحث العلمي المبتكر',
		'خدمة المجتمع المحيط',
	];
	@override List<String> get goals_en => [
		'Develop clinical skills for students',
		'Encourage innovative scientific research',
		'Serve the surrounding community',
	];
}

// Path: reference_copy.colleges.pharmacy.about
class _TranslationsReferenceCopyCollegesPharmacyAboutDe extends TranslationsReferenceCopyCollegesPharmacyAboutEn {
	_TranslationsReferenceCopyCollegesPharmacyAboutDe._(TranslationsDe root) : this._root = root, super.internal(root);

	final TranslationsDe _root; // ignore: unused_field

	// Translations
	@override String get origins_ar => 'تسعى الكلية للتميز في مجال العلوم الصيدلية وتخريج صيادلة مؤهلين للمنافسة في سوق العمل.';
	@override String get origins_en => 'The college strives for excellence in pharmaceutical sciences and graduating pharmacists qualified to compete in the labor market.';
	@override String get vision_ar => 'أن تكون الكلية مركزاً عالمياً للبحث والتعليم الصيدلي.';
	@override String get vision_en => 'To be an international center for pharmaceutical research and education.';
	@override String get mission_ar => 'توفير بيئة تعليمية محفزة للإبداع والابتكار في مجال الدواء.';
	@override String get mission_en => 'Providing a stimulating educational environment for creativity and innovation in the field of medicine.';
	@override List<String> get goals_ar => [
		'تحسين جودة التعليم الصيدلي',
		'دعم مشاريع البحث الدوائي',
		'تحقيق المعايير الأكاديمية الدولية',
	];
	@override List<String> get goals_en => [
		'Improve the quality of pharmaceutical education',
		'Support drug research projects',
		'Achieve international academic standards',
	];
}

// Path: reference_copy.colleges.engineering.about
class _TranslationsReferenceCopyCollegesEngineeringAboutDe extends TranslationsReferenceCopyCollegesEngineeringAboutEn {
	_TranslationsReferenceCopyCollegesEngineeringAboutDe._(TranslationsDe root) : this._root = root, super.internal(root);

	final TranslationsDe _root; // ignore: unused_field

	// Translations
	@override String get origins_ar => 'تأسست لتكون منارة للعلوم الهندسية والتكنولوجيا المتقدمة.';
	@override String get origins_en => 'Established to be a beacon for engineering sciences and advanced technology.';
	@override String get vision_ar => 'الريادة في الابتكار والحلول الهندسية المستدامة.';
	@override String get vision_en => 'Leadership in innovation and sustainable engineering solutions.';
	@override String get mission_ar => 'تخريج مهندسين قادرين على محاكاة احتياجات الثورة الصناعية الرابعة.';
	@override String get mission_en => 'Graduating engineers capable of simulating the needs of the fourth industrial revolution.';
	@override List<String> get goals_ar => [
		'تعزيز الشراكات الصناعية',
		'توفير تدريب ميداني متقدم',
		'التميز في هندسة الذكاء الاصطناعي',
	];
	@override List<String> get goals_en => [
		'Enhance industrial partnerships',
		'Provide advanced field training',
		'Excellence in AI Engineering',
	];
}

// Path: reference_copy.colleges.pt.about
class _TranslationsReferenceCopyCollegesPtAboutDe extends TranslationsReferenceCopyCollegesPtAboutEn {
	_TranslationsReferenceCopyCollegesPtAboutDe._(TranslationsDe root) : this._root = root, super.internal(root);

	final TranslationsDe _root; // ignore: unused_field

	// Translations
	@override String get origins_ar => 'أكبر كلية علاج طبيعي في الدلتا، مجهزة بأحدث معامل التأهيل.';
	@override String get origins_en => 'The largest faculty of physical therapy in the Delta, equipped with the latest rehabilitation laboratories.';
	@override String get vision_ar => 'الوصول للعالمية في خدمات التأهيل والبحث العلمي الحركي.';
	@override String get vision_en => 'Reach global levels in rehabilitation services and kinetic scientific research.';
	@override String get mission_ar => 'إعداد أخصائي متميز في التشخيص والعلاج الحركي وفقاً للمعايير العالمية.';
	@override String get mission_en => 'Preparing a distinguished specialist in diagnosis and movement therapy according to international standards.';
	@override List<String> get goals_ar => [
		'تطوير برامج التأهيل الرياضي',
		'تعزيز دور العيادات الخارجية',
		'الارتقاء بالبحث العلمي الإكلينيكي',
	];
	@override List<String> get goals_en => [
		'Develop sports rehabilitation programs',
		'Enhance the role of outpatient clinics',
		'Raise the level of clinical scientific research',
	];
}

// Path: reference_copy.colleges.business.about
class _TranslationsReferenceCopyCollegesBusinessAboutDe extends TranslationsReferenceCopyCollegesBusinessAboutEn {
	_TranslationsReferenceCopyCollegesBusinessAboutDe._(TranslationsDe root) : this._root = root, super.internal(root);

	final TranslationsDe _root; // ignore: unused_field

	// Translations
	@override String get origins_ar => 'كلية عصرية تهدف لتشكيل قادة المستقبل في عالم المال والأعمال.';
	@override String get origins_en => 'A modern faculty aiming to shape future leaders in the world of finance and business.';
	@override String get vision_ar => 'أن نكون الخيار الأول لتعليم الأعمال في مصر.';
	@override String get vision_en => 'To be the first choice for business education in Egypt.';
	@override String get mission_ar => 'دمج النظرية بالتطبيق العملي من خلال شراكات مع قطاع الأعمال.';
	@override String get mission_en => 'Integrating theory with practical application through partnerships with the business sector.';
	@override List<String> get goals_ar => [
		'دعم ريادة الأعمال',
		'تطوير المهارات القيادية',
		'تحقيق التحول الرقمي الإداري',
	];
	@override List<String> get goals_en => [
		'Support entrepreneurship',
		'Develop leadership skills',
		'Achieve administrative digital transformation',
	];
}

// Path: reference_copy.colleges.arts.about
class _TranslationsReferenceCopyCollegesArtsAboutDe extends TranslationsReferenceCopyCollegesArtsAboutEn {
	_TranslationsReferenceCopyCollegesArtsAboutDe._(TranslationsDe root) : this._root = root, super.internal(root);

	final TranslationsDe _root; // ignore: unused_field

	// Translations
	@override String get origins_ar => 'أحدث كليات الجامعة، تعنى بالإبداع البصري والتصميم المعاصر.';
	@override String get origins_en => 'The university\'s newest faculty, focused on visual creativity and contemporary design.';
	@override String get vision_ar => 'مرجع فني رائد يجمع بين الأصالة والحداثة.';
	@override String get vision_en => 'A leading artistic reference combining authenticity and modernity.';
	@override String get mission_ar => 'تحفيز الخيال وتوفير مساحات إبداعية للفنانين والمصممين الواعدين.';
	@override String get mission_en => 'Stimulating imagination and providing creative spaces for promising artists and designers.';
	@override List<String> get goals_ar => [
		'تعزيز الذوق الفني العام',
		'المشاركة في المعارض الدولية',
		'دمج التكنولوجيا في الفنون الرقمية',
	];
	@override List<String> get goals_en => [
		'Enhance general artistic taste',
		'Participate in international exhibitions',
		'Integrate technology into digital arts',
	];
}

// Path: reference_copy.colleges.medicine.about
class _TranslationsReferenceCopyCollegesMedicineAboutDe extends TranslationsReferenceCopyCollegesMedicineAboutEn {
	_TranslationsReferenceCopyCollegesMedicineAboutDe._(TranslationsDe root) : this._root = root, super.internal(root);

	final TranslationsDe _root; // ignore: unused_field

	// Translations
	@override String get origins_ar => 'نبض الجامعة الطبي، تسعى لإعداد أطباء بأعلى المستويات الكلينيكية.';
	@override String get origins_en => 'The medical pulse of the university, aiming to prepare doctors with the highest clinical levels.';
	@override String get vision_ar => 'الريادة والتميز في التعليم الطبي والرعاية الصحية بجمهورية مصر العربية.';
	@override String get vision_en => 'Leadership and excellence in medical education and healthcare in the Arab Republic of Egypt.';
	@override String get mission_ar => 'تخريج أطباء أكفاء وباحثين متميزين ذو أخلاقيات مهنية عالية.';
	@override String get mission_en => 'Graduating competent doctors and distinguished researchers with high professional ethics.';
	@override List<String> get goals_ar => [
		'توفير تدريب طبي متميز',
		'تطوير البحث العلمي الطبي',
		'تحسين جودة حياة المجتمع',
	];
	@override List<String> get goals_en => [
		'Provide distinguished medical training',
		'Develop medical scientific research',
		'Improve society\'s quality of life',
	];
}

// Path: reference_copy.colleges.health.about
class _TranslationsReferenceCopyCollegesHealthAboutDe extends TranslationsReferenceCopyCollegesHealthAboutEn {
	_TranslationsReferenceCopyCollegesHealthAboutDe._(TranslationsDe root) : this._root = root, super.internal(root);

	final TranslationsDe _root; // ignore: unused_field

	// Translations
	@override String get origins_ar => 'تجمع بين التكنولوجيا والطب لتوفير كوادر تقنية طبية متخصصة.';
	@override String get origins_en => 'Combines technology and medicine to provide specialized medical technical cadres.';
	@override String get vision_ar => 'أن نكون الرواد في تكنولوجيا الرعاية الصحية الذكية.';
	@override String get vision_en => 'To be the pioneers in smart healthcare technology.';
	@override String get mission_ar => 'توفير تعليم تقني عالي الجودة يدعم المنظومة الصحية.';
	@override String get mission_en => 'Providing high-quality technical education that supports the health system.';
	@override List<String> get goals_ar => [
		'تحديث المعامل التكنولوجية',
		'تطوير مهارات التشخيص بالصور',
		'تعزيز الرعاية التنفسية',
	];
	@override List<String> get goals_en => [
		'Update technological labs',
		'Develop imaging diagnosis skills',
		'Enhance respiratory care',
	];
}

// Path: reference_copy.colleges.ai.about
class _TranslationsReferenceCopyCollegesAiAboutDe extends TranslationsReferenceCopyCollegesAiAboutEn {
	_TranslationsReferenceCopyCollegesAiAboutDe._(TranslationsDe root) : this._root = root, super.internal(root);

	final TranslationsDe _root; // ignore: unused_field

	// Translations
	@override String get origins_ar => 'مركز الابتكار الرقمي، ترسم مستقبل التكنولوجيا في المنطقة.';
	@override String get origins_en => 'The Digital Innovation Hub, mapping the future of technology in the region.';
	@override String get vision_ar => 'صناعة عقول تبني المستقبل الذكي.';
	@override String get vision_en => 'Building minds that create the smart future.';
	@override String get mission_ar => 'تمكين الطلاب من أدوات الذكاء الاصطناعي لحل مشكلات العالم الحقيقي.';
	@override String get mission_en => 'Empowering students with AI tools to solve real-world problems.';
	@override List<String> get goals_ar => [
		'بناء أنظمة ذكية مبتكرة',
		'تعزيز الأمن السيبراني',
		'تطوير أبحاث الروبوتات',
	];
	@override List<String> get goals_en => [
		'Build innovative smart systems',
		'Enhance cybersecurity',
		'Develop robotics research',
	];
}

// Path: reference_copy.colleges.linguistics.about
class _TranslationsReferenceCopyCollegesLinguisticsAboutDe extends TranslationsReferenceCopyCollegesLinguisticsAboutEn {
	_TranslationsReferenceCopyCollegesLinguisticsAboutDe._(TranslationsDe root) : this._root = root, super.internal(root);

	final TranslationsDe _root; // ignore: unused_field

	// Translations
	@override String get origins_ar => 'جسر التواصل الحضاري، تعنى بدراسة اللغات والترجمة.';
	@override String get origins_en => 'The bridge of cultural communication, concerned with the study of languages and translation.';
	@override String get vision_ar => 'التميز في اكتساب اللغات والتبادل الثقافي.';
	@override String get vision_en => 'Excellence in language acquisition and cultural exchange.';
	@override String get mission_ar => 'إعداد مترجمين وكوادر لغوية قادرة على المنافسة دولياً.';
	@override String get mission_en => 'Preparing translators and linguistic cadres capable of competing internationally.';
	@override List<String> get goals_ar => [
		'تطوير مختبرات اللغات',
		'تعزيز مهارات الترجمة الفورية',
		'دعم تعلم اللغات الأجنبية',
	];
	@override List<String> get goals_en => [
		'Develop language labs',
		'Enhance simultaneous translation skills',
		'Support foreign language learning',
	];
}

/// The flat map containing all translations for locale <de>.
/// Only for edge cases! For simple maps, use the map function of this library.
///
/// The Dart AOT compiler has issues with very large switch statements,
/// so the map is split into smaller functions (512 entries each).
extension on TranslationsDe {
	dynamic _flatMapFunction(String path) {
		return switch (path) {
			'registration_group_editor.edit_allocations' => 'Sitzplatzverteilung bearbeiten',
			'registration_group_editor.confirm_allocations' => 'Diese Sitzplatzverteilung speichern?',
			'registration_group_editor.allocations_saved' => 'Sitzplatzverteilung gespeichert.',
			'registration_group_editor.capacity_below_occupancy' => 'Eine Kapazität liegt unter der Zahl belegter oder reservierter Plätze.',
			'registration_group_editor.allocations_unavailable' => 'Die Sitzplatzverteilung konnte nicht gespeichert werden.',
			'registration_group_editor.edit_seats_help' => 'Legen Sie die Kapazität jeder Sektion fest. Gruppe und Sektionen bleiben getrennt.',
			'registration_group_editor.section' => ({required Object number}) => 'Gruppe ${number}',
			'registration_group_editor.remove_section' => ({required Object number}) => 'Gruppe ${number} entfernen',
			'registration_group_editor.section_name' => 'Name der Untergruppe',
			'registration_group_editor.section_capacity' => 'Plätze der Untergruppe',
			'registration_group_editor.sections' => 'Untergruppen',
			'registration_group_editor.section_help' => 'Fügen Sie die Untergruppen hinzu und verteilen Sie alle verfügbaren Plätze.',
			'registration_group_editor.add_section' => 'Untergruppe hinzufügen',
			'registration_group_editor.split_evenly' => 'Gleichmäßig verteilen',
			'registration_group_editor.allocation' => ({required Object allocated, required Object total}) => 'Verteilte Plätze: ${allocated} von ${total}',
			'registration_group_editor.confirm' => 'Soll die Hauptgruppe mit den angezeigten Untergruppen und Platzzahlen erstellt werden?',
			'registration_group_editor.created' => 'Hauptgruppe erstellt.',
			'registration_group_editor.issue_groupName' => 'Geben Sie einen Gruppennamen mit 1 bis 100 Zeichen ein.',
			'registration_group_editor.issue_groupCapacity' => 'Geben Sie eine positive ganze Zahl für die Plätze der Hauptgruppe ein.',
			'registration_group_editor.issue_sectionCount' => 'Fügen Sie 1 bis 20 Untergruppen hinzu.',
			'registration_group_editor.issue_sectionName' => 'Geben Sie für jede Untergruppe einen Namen mit 1 bis 100 Zeichen ein.',
			'registration_group_editor.issue_duplicateSection' => 'Jede Untergruppe benötigt einen eindeutigen Namen.',
			'registration_group_editor.issue_sectionCapacity' => 'Geben Sie für jede Untergruppe eine positive ganze Platzzahl ein.',
			'registration_group_editor.issue_capacityTotal' => 'Die Platzzahlen der Untergruppen müssen zusammen der Platzzahl der Hauptgruppe entsprechen.',
			'common.close' => 'Schließen',
			'common.cancel' => 'Abbrechen',
			'common.confirm' => 'Bestätigen',
			'common.save' => 'Speichern',
			'common.back' => 'Zurück',
			'navigation.more' => 'Mehr',
			'navigation.university' => 'Universität',
			'navigation.feed' => 'Feed',
			'navigation.messages' => 'Nachrichten',
			'navigation.courses' => 'Kurse',
			'navigation.university_academic' => 'Akademisches',
			'navigation.university_services' => 'Dienste',
			'navigation.university_operations' => 'Betrieb',
			'navigation.profile_identity' => 'Identität',
			'navigation.profile_settings' => 'Einstellungen',
			'navigation.profile_security' => 'Sicherheit',
			'navigation.profile_help' => 'Hilfe',
			'navigation.view_profile' => 'Profil',
			'navigation.digital_id' => 'Digitaler Ausweis',
			'navigation.active_sessions' => 'Aktive Sitzungen',
			'navigation.about' => 'Über',
			'navigation.app_navigation' => 'Hauptnavigation',
			'navigation.destination_unavailable' => 'Dieser Bereich ist mit Ihrem aktuellen Zugriff nicht verfügbar.',
			'navigation.advisor_assignments' => 'Zuordnung akademischer Beratender',
			'navigation.university_academic_records' => 'Akademische Unterlagen',
			'navigation.university_finance' => 'Finanzen',
			'navigation.university_directory' => 'Fakultäten und Fachbereiche',
			'navigation.university_scheduling' => _root.academic.schedule_builder,
			'navigation.workspace' => 'Mein Bereich',
			'navigation.workspaceIntro' => 'Ihre Universität, übersichtlich organisiert.',
			'navigation.workspaceHint' => 'Wählen Sie einen Bereich. Dienste entsprechen Ihren Berechtigungen.',
			'navigation.studentSpace' => 'Studierendenbereich',
			'navigation.teachingSpace' => 'Lehrbereich',
			'navigation.advisingSpace' => 'Studienberatung',
			'navigation.administrationSpace' => 'Akademische Verwaltung',
			'navigation.registrationSpace' => 'Studienanmeldung',
			'navigation.account' => 'Konto',
			'navigation.expand' => 'Navigation erweitern',
			'navigation.collapse' => 'Navigation einklappen',
			'navigation.quickSearch' => 'Seite öffnen',
			'navigation.searchHint' => 'Seite oder Dienst suchen…',
			'navigation.communicationIntro' => 'Ein klarer Ort für Austausch.',
			'navigation.communicationHint' => 'Entdecken Sie die für Ihr Konto verfügbaren Diskussionen und Foren.',
			'navigation.forums' => 'Universitätsforen',
			'navigation.openForums' => 'Foren ansehen',
			'navigation.overview' => 'Übersicht',
			'navigation.yourServices' => 'Verfügbare Dienste',
			'navigation.navigation' => 'Hauptnavigation',
			'navigation.homeIntro' => 'Ein neuer Tag. Neue Möglichkeiten.',
			'navigation.homeHint' => 'Neuigkeiten aus Ihrer Hochschulgemeinschaft.',
			'navigation.noServices' => 'Für dieses Konto sind derzeit keine Dienste verfügbar.',
			'navigation.backToSection' => 'Zurück zum Bereich',
			'navigation.appearance' => 'Darstellung und Sprache',
			'navigation.dean' => 'Dekan der Fakultät',
			'navigation.departmentHeads' => 'Fachbereichsleitungen',
			'navigation.expandDashboard' => 'Dashboard erweitern',
			'navigation.collapseDashboard' => 'Dashboard reduzieren',
			'welcome.title' => 'Willkommen bei Horus',
			'welcome.subtitle' => 'Erleuchten Sie Ihre Welt mit bedeutungsvollen Verbindungen.',
			'welcome.get_started' => 'Loslegen',
			'welcome.have_account' => 'Ich habe bereits ein Konto',
			'welcome.student_portal' => 'Studentenportal',
			'welcome.welcome_to_the_smart_universit' => 'Willkommen an der Smart University',
			'welcome.i_already_have_an_account' => 'Ich habe bereits ein Konto',
			'onboarding.language.title' => 'Wählen Sie Ihre Sprache',
			'onboarding.language.subtitle' => 'Wählen Sie Ihre bevorzugte Sprache',
			'onboarding.language.english' => 'Englisch',
			'onboarding.language.arabic' => 'Arabisch',
			'onboarding.language.german' => 'Deutsch',
			'onboarding.language.chinese' => 'Chinesisch',
			'onboarding.language.hint' => 'Sie können dies später in den Einstellungen ändern',
			'onboarding.faculties_directory.title' => 'Unsere Fakultäten',
			'onboarding.faculties_directory.subtitle' => 'Entdecken Sie unsere vielfältigen akademischen Abteilungen',
			'onboarding.style.title' => 'Wählen Sie Ihren Stil',
			'onboarding.style.subtitle' => 'Wählen Sie das Interface-Design, das Sie bevorzugen',
			'onboarding.style.classic.title' => 'Klassisch',
			'onboarding.style.classic.desc' => 'Sauberes, einfaches und vertrautes Material Design',
			'onboarding.style.glass.title' => 'Glas',
			'onboarding.style.glass.desc' => 'Moderne, transluzente und lebendige Ästhetik',
			'onboarding.theme.title' => 'Wählen Sie ein Thema',
			'onboarding.theme.subtitle' => 'Hell oder dunkel, Ihre Wahl',
			'onboarding.theme.light' => 'Hell',
			'onboarding.theme.dark' => 'Dunkel',
			'onboarding.choose_app_style' => 'Wählen Sie Ihren App-Stil',
			'onboarding.premium_frosted_glass_blur_eff' => 'Erstklassiger Unschärfeeffekt aus Milchglas',
			'onboarding.choose_app_theme' => 'Wählen Sie Ihr Thema',
			'onboarding.title' => 'Onboarding',
			'onboarding.you_can_switch_styles_later_in' => 'Sie können den Stil später in den Einstellungen ändern',
			'onboarding.choose_language' => 'Wählen Sie Ihre Sprache',
			'onboarding.you_can_change_this_later_in_s' => 'Sie können dies später in den Einstellungen ändern',
			'onboarding.recommended' => 'Empfohlen',
			'onboarding.high_performance_flat_solid_co' => 'Leistungsstarke, flache Volltonfarben',
			'onboarding.select_the_lighting_that_suits' => 'Wählen Sie die Beleuchtung, die am besten zu Ihnen passt',
			'onboarding.almost_there_just_one_more_ste' => 'Fast geschafft! Nur noch ein Schritt.',
			'onboarding.classic_solid' => 'Klassiker',
			'onboarding.dark_mode' => 'Dunkler Modus',
			'onboarding.light_mode' => 'Lichtmodus',
			'onboarding.modern_glass' => 'Modernes Glas',
			'auth.splash.welcome_prefix' => 'Willkommen,',
			'auth.guest_registration.title' => 'Gästekonto erstellen',
			'auth.guest_registration.subtitle' => 'Gästekonten haben nur Zugriff auf öffentliche Hochschulinformationen.',
			'auth.guest_registration.full_name' => 'Vollständiger Name',
			'auth.guest_registration.email' => 'Hochschul-E-Mail',
			'auth.guest_registration.password' => 'Passwort',
			'auth.guest_registration.confirm_password' => 'Passwort bestätigen',
			'auth.guest_registration.submit' => 'Gästekonto erstellen',
			'auth.guest_registration.validation' => 'Füllen Sie alle Felder aus und verwenden Sie eine gültige @horus.edu.eg-Adresse.',
			'auth.guest_registration.password_mismatch' => 'Die Passwörter stimmen nicht überein.',
			'auth.guest_registration.request_failed' => 'Konto konnte nicht erstellt werden. Prüfen Sie Ihre Angaben und versuchen Sie es erneut.',
			'auth.guest_registration.already_have_account' => 'Schon registriert? Anmelden',
			'auth.guest_registration.confirmation_required' => 'Bestätigen Sie Ihr Konto per E-Mail, bevor Sie sich anmelden.',
			'auth.access_pending.title' => 'Zugriff ausstehend',
			'auth.access_pending.body' => 'Dieses Konto hat keine aktive Hochschulrolle. Wenden Sie sich an den Hochschulsupport, wenn Sie dies für einen Fehler halten.',
			'auth.access_pending.sign_out' => 'Abmelden',
			'auth.access_pending.profile_missing' => 'Dieses Konto ist keinem Horus-Profil zugeordnet. Wenden Sie sich an den Hochschulsupport.',
			'auth.access_pending.profile_load_failed' => 'Horus konnte die Kontoberechtigungen nicht laden. Prüfen Sie die Verbindung und melden Sie sich erneut an.',
			'auth.login.welcome' => 'Willkommen zurück',
			'auth.login.subtitle' => 'Melden Sie sich an, um fortzufahren',
			'auth.login.email' => 'E-Mail',
			'auth.login.email_hint' => 'Geben Sie Ihre Hochschul-E-Mail oder Ihren Benutzernamen ein',
			'auth.login.password' => 'Passwort',
			'auth.login.required_fields' => 'Geben Sie E-Mail-Adresse und Passwort ein.',
			'auth.login.invalid_email' => 'Verwenden Sie eine gültige Hochschuladresse mit @horus.edu.eg.',
			'auth.login.sign_in_failed' => 'Anmeldung nicht möglich. Prüfen Sie Ihre Daten und versuchen Sie es erneut.',
			'auth.login.forgot_password' => 'Passwort vergessen?',
			'auth.login.submit' => 'Anmelden',
			'auth.login.guest' => 'Als Gast stöbern',
			'auth.login.email_not_confirmed' => 'Bestätigen Sie Ihre E-Mail-Adresse, bevor Sie sich anmelden.',
			'auth.login.network_error' => 'Horus ist nicht erreichbar. Prüfen Sie Ihre Verbindung und versuchen Sie es erneut.',
			'auth.login.too_many_attempts' => 'Zu viele Anmeldeversuche. Warten Sie kurz und versuchen Sie es erneut.',
			'auth.login.account_unavailable' => 'Dieses Konto kann sich nicht anmelden. Wenden Sie sich an den Hochschulsupport.',
			'auth.forgot_password.title' => 'Passwort vergessen',
			'auth.forgot_password.subtitle' => 'Wählen Sie eine Wiederherstellungsmethode',
			'auth.forgot_password.method_online' => 'Online-Anfrage',
			'auth.forgot_password.phone_label' => 'Telefonnummer',
			'auth.forgot_password.upload_id' => 'ID-Foto hochladen',
			'auth.forgot_password.upload_id_hint' => 'Tippen Sie, um ein klares Foto Ihres Universitätsausweises hochzuladen',
			'auth.forgot_password.submit' => 'Anfrage absenden',
			'auth.forgot_password.back' => 'Zurück zum Login',
			'auth.forgot_password.error_empty_phone' => 'Bitte geben Sie Ihre Telefonnummer ein',
			'auth.forgot_password.error_empty_email' => 'Bitte geben Sie Ihre E-Mail ein',
			'auth.forgot_password.error_no_id' => 'Bitte laden Sie Ihr ID-Foto hoch',
			'auth.forgot_password.success' => 'Anfrage erfolgreich gesendet',
			'auth.forgot_password.id_uploaded' => 'ID hochgeladen',
			'auth.forgot_password.choose_account_recovery_method' => 'Wählen Sie die Methode zur Kontowiederherstellung',
			'auth.forgot_password.back_to_login' => 'Zurück zum Anmelden',
			'auth.back' => 'Zurück',
			'auth.choose_account_recovery_method' => 'Wählen Sie die Methode zur Kontowiederherstellung',
			'auth.password_policy.requirements' => 'Verwende mindestens 12 Zeichen mit englischen Groß- und Kleinbuchstaben, einer Zahl und einem Sonderzeichen (zum Beispiel ! oder @).',
			'auth.password_policy.rejected' => 'Der Server hat dieses Passwort abgelehnt. Wähle ein stärkeres Passwort, das die Anforderungen erfüllt.',
			'auth.password_policy.network_error' => 'Das Passwort konnte nicht geändert werden. Prüfe deine Verbindung und versuche es erneut.',
			'auth.password_policy.rate_limited' => 'Zu viele Anfragen. Warte einen Moment und versuche es erneut.',
			'auth.password_policy.sign_in_again' => 'Melde dich erneut an, bevor du dein Passwort änderst.',
			'auth.password_policy.not_allowed' => 'Du kannst dein Passwort derzeit nicht ändern. Wende dich an den Universitätssupport.',
			'auth.password_policy.update_failed' => 'Das Passwort konnte nicht geändert werden. Versuche es erneut.',
			'auth.recovery.intro' => 'Konto wiederherstellen',
			'auth.recovery.identity' => 'Kontodaten',
			'auth.recovery.student_id' => 'Universitäre Studierendennummer',
			'auth.recovery.phone' => 'Bestätigte Telefonnummer (+Ländervorwahl)',
			'auth.recovery.email' => 'Vollständige registrierte E-Mail',
			'auth.recovery.kContinue' => 'Weiter',
			'auth.recovery.image' => 'Universitätsausweis',
			'auth.recovery.image_hint' => 'Wähle ein klares JPEG-, PNG- oder WebP-Bild (maximal 5 MB). Du kannst es vor dem Fortfahren ersetzen.',
			'auth.recovery.choose_image' => 'Bild auswählen',
			'auth.recovery.replace_image' => 'Bild ersetzen',
			'auth.recovery.send_code' => 'Zur SMS-Bestätigung',
			'auth.recovery.code' => 'SMS-Bestätigungscode',
			'auth.recovery.code_hint' => 'Wenn deine Angaben zu einem aktiven Konto mit bestätigter Telefonnummer passen, kommt dort ein Code an. Andernfalls wende dich an die Universitäts-IT.',
			'auth.recovery.verify' => 'Code bestätigen',
			'auth.recovery.resend' => 'Code erneut senden',
			'auth.recovery.password' => 'Neues Passwort',
			'auth.recovery.confirm_password' => 'Neues Passwort bestätigen',
			'auth.recovery.set_password' => 'Neues Passwort festlegen',
			'auth.recovery.success_title' => 'Passwort geändert',
			'auth.recovery.success_body' => 'Dein Passwort wurde geändert. Melde dich mit dem neuen Passwort an.',
			'auth.recovery.login' => 'Zur Anmeldung',
			'auth.recovery.it_title' => 'Hilfe durch die Universitäts-IT?',
			'auth.recovery.it_body' => 'Wenn du keinen Code an deine zuvor bestätigte Nummer empfangen kannst, besuche die Universitäts-IT mit deinem Ausweis.',
			'auth.recovery.invalid_identity' => 'Gib deine vollständige E-Mail, Studierendennummer und bestätigte Telefonnummer im internationalen Format ein.',
			'auth.recovery.invalid_image' => 'Wähle ein gültiges Bild mit höchstens 5 MB.',
			'auth.recovery.missing_image' => 'Wähle zuerst ein Bild deines Universitätsausweises.',
			'auth.recovery.invalid_code' => 'Gib den sechsstelligen Code ein.',
			'auth.recovery.password_mismatch' => 'Die Passwörter stimmen nicht überein.',
			'auth.recovery.service_error' => 'Die Wiederherstellung ist nicht verfügbar. Versuche es später oder kontaktiere die Universitäts-IT.',
			'auth.recovery.code_error' => 'Der Code ist ungültig oder abgelaufen. Versuche es erneut oder fordere einen neuen an.',
			'auth.recovery.reset_error' => 'Diese Anfrage ist abgelaufen oder wurde bereits verwendet. Beginne erneut.',
			'auth.recovery.rate_limited' => 'Zu viele Versuche. Warte vor dem nächsten Versuch.',
			'auth.recovery.pending' => 'Prüfe deine zuvor bestätigte Telefonnummer, falls deine Angaben übereinstimmen.',
			'auth.recovery.cancel' => 'Wiederherstellung abbrechen',
			'auth.experience.hero_eyebrow' => 'Horus-Universität',
			'auth.experience.hero_title' => 'Willkommen an der Smart University',
			'auth.experience.hero_body' => 'Melden Sie sich an, um fortzufahren',
			'auth.experience.welcome_title' => 'Studentenportal',
			'auth.experience.welcome_body' => 'Willkommen an der Smart University',
			'auth.experience.welcome_back_body' => 'Melden Sie sich an, um fortzufahren',
			'auth.experience.sign_in_title' => 'Anmelden',
			'auth.experience.feature_learning' => 'Kurse',
			'auth.experience.feature_community' => 'Nachrichten',
			'auth.experience.enter_app' => 'Loslegen',
			'auth.experience.confirm_email_title' => 'Prüfen Sie Ihr Postfach',
			'auth.experience.automatic_preferences' => 'Sprache und Darstellung folgen standardmäßig Ihrem Gerät.',
			'auth.experience.greeting' => ({required Object name}) => 'Hallo, ${name}',
			'auth.experience.recovery_body' => 'Bestätigen Sie Ihre Identität und den Code, um ein neues Passwort festzulegen.',
			'auth.experience.recovery_progress' => ({required Object current, required Object total}) => 'Schritt ${current} von ${total}',
			'auth.experience.email_domain' => '@horus.edu.eg',
			'home.tabs.home' => 'Startseite',
			'home.tabs.search' => 'Suche',
			'home.tabs.notifications' => 'Benachrichtigungen',
			'home.tabs.profile' => 'Profil',
			'home.tabs.student' => 'Student',
			'home.tabs.colleges' => 'Hochschulen',
			'home.student' => 'Student',
			'home.colleges' => 'Hochschulen',
			'home.prof' => 'Professor',
			'home.home' => 'Heim',
			'home.student_portal' => 'Studentenportal',
			'home.faculty_portal' => 'Fakultätsportal',
			'home.post_text' => 'Text',
			'home.post_image' => 'Bild',
			'home.post_announcement' => 'Ankündigung',
			'settings.title' => 'Einstellungen',
			'settings.sections.account' => 'Konto',
			'settings.sections.display' => 'Anzeige',
			'settings.sections.notifications' => 'Benachrichtigungen',
			'settings.sections.about' => 'Über',
			'settings.tiles.edit_profile' => 'Profil bearbeiten',
			'settings.tiles.change_password' => 'Passwort ändern',
			'settings.tiles.dark_mode' => 'Dunkelmodus',
			'settings.tiles.language' => 'Sprache',
			'settings.tiles.ui_style' => 'UI-Stil',
			'settings.tiles.app_notifications' => 'App-Benachrichtigungen',
			'settings.tiles.test_notifications' => 'Benachrichtigungen testen',
			'settings.tiles.about_app' => 'Über die App',
			'settings.tiles.privacy_policy' => 'Datenschutzrichtlinie',
			'settings.tiles.logout' => 'Abmelden',
			'settings.messages.switching_theme' => 'Thema wird gewechselt...',
			'settings.messages.changing_language' => 'Sprache wird geändert...',
			'settings.messages.rebuilding_design' => 'Design-System wird neu aufgebaut...',
			'settings.about_app' => 'Über App',
			'settings.university' => 'Horus-Universität',
			'settings.developer' => 'Entwickler',
			'settings.horus_university' => 'Horus-Universität – Ägypten',
			'settings.backend' => 'Backend',
			'settings.platform' => 'Plattform',
			'settings.change_password' => 'Kennwort ändern',
			'settings.user' => 'Benutzer',
			'settings.horus_app_description' => 'Horus ist die offizielle Hochschul-App für akademische Dienste und das Campusleben.',
			'settings.password_changed_successfully' => 'Passwort erfolgreich geändert',
			'settings.passwords_do_not_match' => 'Passwörter stimmen nicht überein',
			'settings.please_fill_all_fields' => 'Bitte füllen Sie alle Felder aus',
			'settings.enter_your_new_password' => 'Geben Sie unten Ihr neues Passwort ein',
			'settings.new_password' => 'Neues Passwort',
			'settings.confirm_password' => 'Passwort bestätigen',
			'settings.privacy_policy' => 'Datenschutzrichtlinie',
			'settings.last_updated_february_2026' => 'Letzte Aktualisierung: Februar 2026',
			'settings.edit_profile' => 'Profil bearbeiten',
			'settings.full_name' => 'Vollständiger Name',
			'settings.email' => 'E-Mail',
			'settings.update_your_info_and_contact_d' => 'Aktualisieren Sie Ihre Informationen und Kontaktdaten',
			'settings.phone' => 'Telefon',
			'settings.send_password_recovery_link_to' => 'Senden Sie den Link zur Passwortwiederherstellung per E-Mail',
			'settings.change_password_and_security_l' => 'Passwort und Sicherheitsstufe ändern',
			'settings.toggle_between_dark_and_light_' => 'Wechseln Sie zwischen dunklem und hellem Modus',
			'settings.current_glass_design' => 'Aktuell: Glasdesign',
			'settings.forgot_password' => 'Passwort vergessen',
			'settings.role' => 'Rolle',
			'settings.switch_style' => 'Stil wechseln',
			'settings.bio' => 'Bio',
			'settings.current_classic_design' => 'Aktuell: Klassisches Design',
			'settings.control_the_types_of_incoming_' => 'Steuern Sie die Arten eingehender Benachrichtigungen',
			'settings.save' => 'Speichern',
			'settings.test_notification_successful' => 'Testbenachrichtigung erfolgreich gesendet!',
			'settings.send_a_test_notification' => 'Senden Sie eine Testbenachrichtigung',
			'settings.battery_saver_mode' => 'Batteriesparmodus',
			'settings.help_support_center' => 'Hilfe- und Supportcenter',
			'settings.disable_complex_visual_effects' => 'Deaktivieren Sie komplexe visuelle Effekte für eine bessere Leistung',
			'settings.version_details_and_developers' => 'Versionsdetails und Entwicklerinformationen',
			'settings.contact_us_to_resolve_any_issu' => 'Kontaktieren Sie uns, um jedes Problem zu lösen',
			'settings.terms_and_rules_for_data_usage' => 'Bedingungen und Regeln für die Datennutzung',
			'settings.kSwitch' => 'Schalten',
			'settings.deutsch' => 'Deutsch',
			'settings.select_app_language' => 'Wählen Sie App-Sprache aus',
			'settings.switch_label' => 'Schalten',
			'settings.dynamic_val' => 'Dynamisch',
			'colleges.details.dean' => 'Dekan der Fakultät',
			'colleges.details.staff' => 'Lehrpersonal',
			'colleges.details.view_all' => 'Alle anzeigen',
			'colleges.details.departments' => 'Abteilungen',
			'colleges.details.explore_majors' => 'Verfügbare Majors erkunden',
			'colleges.details.majors' => 'Majors',
			'colleges.details.dean_title' => 'Der Dekan',
			'colleges.details.staff_member' => 'Mitarbeiter',
			'colleges.details.vice_dean' => 'Vizedekan',
			'colleges.details.head_of_dept' => 'Abteilungsleiter',
			'colleges.details.assoc_prof' => 'Assoc. Prof.',
			'colleges.details.academic_statistics' => 'Akademische Statistik',
			'colleges.details.students' => 'Studenten',
			'colleges.details.academic_staff' => 'Lehrpersonal',
			'colleges.details.teaching_assistants' => 'Assistenten',
			'colleges.details.published_articles' => 'Veröffentlichte Artikel',
			'colleges.applied_health_sciences' => 'Fakultät für angewandte Gesundheitswissenschaften',
			'colleges.business_administration' => 'Fakultät für Betriebswirtschaft',
			'colleges.dentistry' => 'Fakultät für Zahnmedizin',
			'colleges.engineering' => 'Fakultät für Ingenieurwissenschaften',
			'colleges.fine_arts' => 'Fakultät für Bildende Künste',
			'colleges.human_medicine' => 'Fakultät für Humanmedizin',
			'colleges.linguistics' => 'Fakultät für Linguistik & Übersetzung',
			'colleges.pharmacy' => 'Fakultät für Pharmazie',
			'colleges.physical_therapy' => 'Fakultät für Physiotherapie',
			'colleges.ai' => 'Fakultät für Künstliche Intelligenz',
			'colleges.departments.medical_laboratories_technology' => 'Medizinische Labortechnologie',
			'colleges.departments.radiology_and_imaging_technology' => 'Radiologie und Bildgebungstechnologie',
			'colleges.departments.respiratory_care_technology' => 'Atemwegspflege-Technologie',
			'colleges.departments.dental_prosthetics_technology' => 'Zahnprothetische Technologie',
			'colleges.departments.health_administration_and_informatics_technology' => 'Gesundheitsverwaltung & Informatik',
			'colleges.departments.accounting' => 'Rechnungswesen',
			'colleges.departments.business_management' => 'Unternehmensführung',
			'colleges.departments.economics' => 'Wirtschaftswissenschaften',
			'colleges.departments.marketing' => 'Marketing',
			'colleges.departments.accounting_program_english' => 'Rechnungswesen (Englisch)',
			'colleges.departments.business_administration_program_english' => 'Betriebswirtschaft (Englisch)',
			'colleges.departments.basic_sciences_in_dentistry' => 'Grundlagen der Zahnmedizin',
			'colleges.departments.basic_medical_and_clinical_sciences' => 'Medizinische Grundlagen',
			'colleges.departments.oral_and_maxillofacial_surgery' => 'Mund-Kiefer-Gesichtschirurgie',
			'colleges.departments.orthodontics_and_pediatric_dentistry' => 'Kieferorthopädie & Kinderzahnheilkunde',
			'colleges.departments.periodontics_and_oral_medicine' => 'Parodontologie & Oralmedizin',
			'colleges.departments.prosthodontics' => 'Prothetik',
			'colleges.departments.conservative_dentistry_and_endodontics' => 'Konservierende Zahnheilkunde',
			'colleges.departments.architectural_engineering' => 'Architektur',
			'colleges.departments.basic_sciences' => 'Grundlagenwissenschaften',
			'colleges.departments.civil_engineering' => 'Bauingenieurwesen',
			'colleges.departments.mechanical_engineering' => 'Maschinenbau',
			'colleges.departments.electrical_engineering' => 'Elektrotechnik',
			'colleges.departments.artificial_intelligence_engineering' => 'KI-Ingenieurwesen',
			'colleges.departments.interior_design_and_architecture' => 'Innenarchitektur',
			'colleges.departments.furniture_design_and_production_technology' => 'Möbeldesign-Technologie',
			'colleges.departments.graphics_and_digital_arts' => 'Grafik und digitale Kunst',
			'colleges.departments.animation_and_multimedia' => 'Animation und Multimedia',
			'colleges.departments.medical_education' => 'Medizinische Ausbildung',
			'colleges.departments.histology_and_cell_biology' => 'Histologie und Zellbiologie',
			'colleges.departments.clinical_pharmacy' => 'Klinische Pharmazie',
			'colleges.departments.human_anatomy_and_embryology' => 'Anatomie und Embryologie',
			'colleges.departments.medical_physiology' => 'Medizinische Physiologie',
			'colleges.departments.medical_microbiology_and_immunology' => 'Mikrobiologie & Immunologie',
			'colleges.departments.forensic_medicine_and_toxicology' => 'Forensik & Toxikologie',
			'colleges.departments.community_medicine_and_public_health' => 'Gemeinschaftsmedizin & Gesundheit',
			'colleges.departments.biochemistry' => 'Biochemie',
			'colleges.departments.pathology' => 'Pathologie',
			'colleges.departments.english_language_program' => 'Englisch-Sprachprogramm',
			'colleges.departments.german_language_program' => 'Deutsch-Sprachprogramm',
			'colleges.departments.chinese_language_program' => 'Chinesisch-Sprachprogramm',
			'colleges.departments.french_department' => 'Französische Abteilung',
			'colleges.departments.translation_department' => 'Übersetzungsabteilung',
			'colleges.departments.pharmaceutical_chemistry' => 'Pharmazeutische Chemie',
			'colleges.departments.pharmacology_and_biochemistry' => 'Pharmakologie & Biochemie',
			'colleges.departments.pharmacognosy' => 'Pharmakognosie',
			'colleges.departments.microbiology_and_immunology' => 'Mikrobiologie & Immunologie',
			'colleges.departments.pharmaceutical_technology' => 'Pharmazeutische Technologie',
			'colleges.departments.pharmacy_practice' => 'Pharmaziepraxis',
			'colleges.departments.basic_sciences_pt' => 'Grundwissenschaften PT',
			'colleges.departments.biomechanics' => 'Biomechanik',
			'colleges.departments.pt_internal_medicine_and_geriatrics' => 'PT für Innere Medizin & Geriatrie',
			'colleges.departments.pt_womens_health' => 'PT für Frauengesundheit',
			'colleges.departments.pt_surgery_and_integumentary' => 'PT für Chirurgie',
			'colleges.departments.pt_orthopedics' => 'PT für Orthopädie',
			'colleges.departments.pt_neurology' => 'PT für Neurologie',
			'colleges.departments.pt_pediatrics' => 'PT für Pädiatrie',
			'colleges.departments.artificial_biomedical_computing' => 'KI-Biomedizinisches Computing',
			'colleges.departments.artificial_cybersecurity' => 'KI-Cybersicherheit',
			'colleges.departments.ai_and_data_science' => 'KI & Datenwissenschaft',
			'colleges.departments.ai_for_robotics' => 'KI für Robotik',
			'colleges.departments.smart_systems' => 'Intelligente Systeme',
			'transcript.title' => 'Akademisches Transkript',
			'transcript.overview.gpa' => 'Gesamt-GPA',
			'transcript.overview.credits' => 'Erworbene Credits',
			'transcript.overview.standing' => 'Status',
			'transcript.overview.active' => 'Guter Status',
			'transcript.semester.fall' => 'Herbstsemester',
			'transcript.semester.spring' => 'Frühlingssemester',
			'transcript.semester.summer' => 'Sommersemester',
			'transcript.course.grade' => 'Note',
			'transcript.course.credits' => 'Credits',
			'transcript.course.status.completed' => 'Abgeschlossen',
			'transcript.course.status.transferred' => 'Übertragen',
			'academic_progress.title' => 'Akademischer Fortschritt',
			'academic_progress.completion' => 'Abschlussgrad',
			'academic_progress.total_credits' => 'Gesamt-Credits',
			'academic_progress.categories.university' => 'Universitätsanforderungen',
			'academic_progress.categories.faculty' => 'Fakultätsanforderungen',
			'academic_progress.categories.major' => 'Hauptfachanforderungen',
			'academic_progress.categories.electives' => 'Wahlfächer',
			'academic_progress.categories.university_name' => 'Horus-Universität',
			'academic_progress.status.completed' => 'Abgeschlossen',
			'academic_progress.status.in_progress' => 'In Arbeit',
			'academic_progress.status.remaining' => 'Verbleibend',
			'academic_progress.status.requirement_met' => 'Anforderung erfüllt',
			'grades.title' => 'Semesternoten',
			'grades.grade_point' => 'Notenpunkte',
			'grades.letter_grade' => 'Notenbuchstabe',
			'grades.gpa' => 'Semester-GPA',
			'grades.summary' => 'Notenzusammenfassung',
			'grades.cumulative_gpa' => 'Kumulierter GPA',
			'grades.credits' => 'Credits',
			'subject_results.title' => 'Fachergebnisse',
			'subject_results.midterm' => 'Zwischenprüfung',
			'subject_results.kFinal' => 'Abschlussprüfung',
			'subject_results.practical' => 'Praktikum',
			'subject_results.activities' => 'Semesteraktivitäten',
			'subject_results.total' => 'Gesamtpunktzahl',
			'action_plan.title' => 'Grad-Aktionsplan',
			'action_plan.roadmap' => 'Kurs-Roadmap',
			'action_plan.year_1' => 'Erstes Jahr',
			'action_plan.year_2' => 'Zweites Jahr',
			'action_plan.year_3' => 'Drittes Jahr',
			'action_plan.year_4' => 'Viertes Jahr',
			'action_plan.status.planned' => 'Geplant',
			'action_plan.status.enrolled' => 'Eingeschrieben',
			'action_plan.status.passed' => 'Bestanden',
			'action_plan.status.failed' => 'Nicht bestanden',
			'action_plan.status.withdrawn' => 'Zurückgezogen',
			'action_plan.status.unknown' => 'Status nicht verfügbar',
			'courses.title' => 'Meine Kurse',
			'courses.no_courses_available' => 'Derzeit sind keine Kurse verfügbar.',
			'courses.enrolled' => 'Eingeschrieben',
			'courses.available' => 'Verfügbar',
			'courses.instructor' => 'Dozent',
			'courses.schedule' => 'Zeitplan',
			'course_workspace.course_day' => 'Kurstag',
			'course_workspace.scheduled_session' => 'Lehrtermin',
			'course_workspace.choose_session' => 'Lehrtermin auswählen',
			'course_workspace.message_session_professor' => 'Lehrkraft der Sitzung anschreiben',
			'course_workspace.no_sessions' => 'Ihnen sind an diesem Datum keine Lehrtermine zugewiesen.',
			'course_workspace.session_time_zone' => 'Zeiten in Ortszeit Kairo.',
			'course_workspace.session_not_started' => 'Die Anwesenheit kann ab Beginn des Lehrtermins erfasst werden.',
			'course_workspace.overview' => 'Übersicht',
			'course_workspace.posts' => 'Beiträge und Ankündigungen',
			'course_workspace.materials' => 'Kursmaterialien',
			'course_workspace.assignments' => 'Aufgaben',
			'course_workspace.attendance' => 'Anwesenheit',
			'course_workspace.grades' => 'Noten',
			'course_workspace.schedule' => 'Kurszeitplan',
			'course_workspace.exams' => 'Kursprüfungen',
			'course_workspace.people' => 'Personen',
			'course_workspace.groups' => 'Gruppen und Abschnitte',
			'course_workspace.not_available' => 'Dieser Kursbereich ist in der aktuellen Version nicht verfügbar.',
			'course_workspace.access_denied' => 'Der Kurs ist nicht verfügbar oder du hast keinen Zugriff.',
			'course_workspace.no_announcements' => 'Es gibt noch keine Kursankündigungen.',
			'course_workspace.no_materials' => 'Es gibt noch keine Kursmaterialien.',
			'course_workspace.no_schedule' => 'Für dieses Semester sind keine Kurstermine geplant.',
			'course_workspace.no_exams' => 'Für dieses Semester sind keine Kursprüfungen geplant.',
			'course_workspace.upload_material' => 'Material hochladen',
			'course_workspace.draft_folders' => 'Entwurfsordner',
			'course_workspace.new_folder' => 'Neuer Ordner',
			'course_workspace.material_audience' => 'Zielgruppe',
			'course_workspace.material_audience_course' => 'Alle eingeschriebenen Studierenden',
			'course_workspace.material_choose_section' => 'Kursabschnitt auswählen',
			'course_workspace.material_choose_group' => 'Gruppe auswählen',
			'course_workspace.material_choose_student' => 'Studierende Person auswählen',
			'course_workspace.material_recipient_search' => 'Berechtigte Empfänger suchen',
			'course_workspace.material_clear_recipient' => 'Empfängerauswahl aufheben',
			'course_workspace.material_selected_recipients' => ({required Object count}) => 'Ausgewählte Empfänger (${count})',
			'course_workspace.material_no_matching_recipients' => 'Keine berechtigten Empfänger gefunden',
			'course_workspace.material_inherited_audience' => 'Dieser Ordner übernimmt die Zielgruppe seines übergeordneten Ordners.',
			'course_workspace.material_restore_file' => 'Datei wiederherstellen',
			'course_workspace.material_replace_file' => 'Datei ersetzen',
			'course_workspace.material_version_history' => 'Versionsverlauf',
			'course_workspace.material_file_details' => 'Dateidetails',
			'course_workspace.material_file_available' => 'Verfügbar seit',
			'course_workspace.material_file_modified' => 'Zuletzt geändert',
			'course_workspace.material_file_scope_section' => 'Kurssektion',
			'course_workspace.material_file_scope_group' => 'Registrierungsgruppe',
			'course_workspace.material_file_scope_student' => 'Ausgewählte Studierende',
			'course_workspace.material_file_scope_private' => 'Privat für die hochladende Person',
			'course_workspace.material_no_previous_versions' => 'Für diese Datei gibt es keine früheren Versionen.',
			'course_workspace.material_replace_help' => 'Wählen Sie eine Datei im gleichen Format. Die vorherige Version wird nach der Prüfung ins Archiv verschoben.',
			'course_workspace.material_replace_same_format' => 'Wählen Sie eine Ersatzdatei im gleichen Format.',
			'course_workspace.material_replace_video_pending' => 'Setze zuerst die andere Videoübertragung in diesem Ordner fort oder verwirf sie.',
			'course_workspace.material_restore_folder' => 'Ordner wiederherstellen',
			'course_workspace.material_delete_notice' => 'Diese Datei aus den Kursmaterialien und dem Archiv löschen?',
			'course_workspace.material_assign_audience' => 'Zielgruppe zuweisen',
			'course_workspace.material_find_folders' => 'Materialordner finden',
			'course_workspace.material_show_folder_grid' => 'Ordner als Raster anzeigen',
			'course_workspace.material_show_folder_list' => 'Ordner als Liste anzeigen',
			'course_workspace.material_find_content' => 'Dateien und Ordner finden',
			'course_workspace.material_sort' => 'Materialien sortieren',
			'course_workspace.material_filter' => 'Nach Dateityp filtern',
			'course_workspace.material_filter_all' => 'Alle Dateitypen',
			'course_workspace.material_filter_image' => 'Bilder',
			_ => null,
		} ?? switch (path) {
			'course_workspace.material_filter_video' => 'Videos',
			'course_workspace.material_filter_document' => 'Dokumente',
			'course_workspace.material_search_empty' => 'Keine passenden Materialien',
			'course_workspace.material_legacy_audience_note' => 'Wählen Sie aus, wer die geprüften Dateien in diesem Ordner und seinen Unterordnern lesen darf. Bis dahin bleibt der Ordner privat.',
			'course_workspace.folder_name' => 'Ordnername',
			'course_workspace.no_draft_folders' => 'Hier sind keine Entwurfsordner vorhanden.',
			'course_workspace.draft_files' => 'Entwurfsdateien',
			'course_workspace.no_draft_files' => 'Dieser Ordner enthält keine Dateien.',
			'course_workspace.rename_draft' => 'Umbenennen',
			'course_workspace.draft_move' => 'Verschieben',
			'course_workspace.draft_move_destination' => 'Ziel auswählen',
			'course_workspace.draft_move_here' => 'Hierher verschieben',
			'course_workspace.draft_copy' => 'Kopieren',
			'course_workspace.draft_copy_here' => 'Hierher kopieren',
			'course_workspace.draft_copy_folder' => 'Ordner kopieren',
			'course_workspace.draft_archive' => 'Archiv',
			'course_workspace.draft_select_items' => 'Einträge auswählen',
			'course_workspace.draft_cancel_selection' => 'Auswahl aufheben',
			'course_workspace.draft_show_archive' => 'Archiv anzeigen',
			'course_workspace.draft_show_active' => 'Aktive Einträge anzeigen',
			'course_workspace.draft_archive_selected' => 'Auswahl archivieren',
			'course_workspace.draft_restore_selected' => 'Auswahl wiederherstellen',
			'course_workspace.draft_archive_empty' => 'Hier gibt es keine archivierten Einträge.',
			'course_workspace.draft_folder_copy_into_source' => 'Wählen Sie ein Ziel außerhalb dieses Ordners.',
			'course_workspace.draft_folder_copy_limit' => 'Kopieren Sie höchstens 200 Ordner und 1.000 Dateien gleichzeitig. Wählen Sie einen kleineren Ordner.',
			'course_workspace.draft_move_cycle' => 'Ein Ordner kann nicht in sich selbst oder einen seiner Unterordner verschoben werden.',
			'course_workspace.upload_draft_video' => 'Videoentwurf hochladen',
			'course_workspace.choose_draft_video' => 'MP4-Video auswählen',
			'course_workspace.draft_video_size_error' => 'Wähle ein Video mit höchstens 50 MiB aus.',
			'course_workspace.draft_video_format_error' => 'Wähle ein gültiges MP4-Video mit H.264-Kodierung aus.',
			'course_workspace.draft_video_discard' => 'Upload verwerfen',
			'course_workspace.draft_video_discard_confirm' => 'Diesen ausstehenden Video-Upload dauerhaft verwerfen?',
			'course_workspace.draft_video_pause' => 'Upload pausieren',
			'course_workspace.draft_video_resume' => 'Upload fortsetzen',
			'course_workspace.draft_video_reselect' => 'Ursprüngliche MP4-Datei erneut wählen',
			'course_workspace.draft_video_source_changed' => 'Diese Datei unterscheidet sich vom ursprünglichen Video. Wähle die ursprüngliche Datei, um den Upload fortzusetzen.',
			'course_workspace.draft_video_verifying' => 'Video wird geprüft…',
			'course_workspace.draft_search_files' => 'Entwurfsdateien suchen',
			'course_workspace.draft_close_search' => 'Suche und Sortierung schließen',
			'course_workspace.draft_clear_search' => 'Suche leeren',
			'course_workspace.draft_sort_files' => 'Entwürfe sortieren',
			'course_workspace.draft_sort_recent' => 'Neueste zuerst',
			'course_workspace.draft_sort_title' => 'Titel',
			'course_workspace.draft_search_empty' => 'Keine passenden Entwurfsdateien',
			'course_workspace.draft_sort_type' => 'Dateityp',
			'course_workspace.draft_sort_size' => 'Dateigröße',
			'course_workspace.draft_sort_modified' => 'Änderungsdatum',
			'course_workspace.draft_sort_created' => 'Erstellungsdatum',
			'course_workspace.draft_folder_search_empty' => 'Keine passenden Entwurfsordner',
			'course_workspace.draft_search_folders' => 'Entwurfsordner suchen',
			'course_workspace.upload_draft_pdf' => 'PDF-Entwurf hochladen',
			'course_workspace.upload_draft_text' => 'Textdokument hochladen',
			'course_workspace.choose_draft_text' => 'TXT, CSV oder Markdown auswählen',
			'course_workspace.material_batch_upload' => 'Mehrere Dateien hochladen',
			'course_workspace.material_batch_choose' => 'Bilder, PDFs und Textdateien auswählen',
			'course_workspace.material_batch_unsupported' => 'Dieser Dateityp ist für den Mehrfach-Upload nicht verfügbar.',
			'course_workspace.material_batch_uploaded' => 'Hochgeladen',
			'course_workspace.material_batch_queued' => 'In der Warteschlange',
			'course_workspace.material_batch_stop' => 'Nach aktueller Datei anhalten',
			'course_workspace.material_batch_continue' => 'Mit verbleibenden Dateien fortfahren',
			'course_workspace.draft_text_format_error' => 'Wählen Sie ein gültiges TXT-, CSV- oder Markdown-Dokument in UTF-8 aus.',
			'course_workspace.draft_text_size_error' => 'Textdokumente dürfen höchstens 512 KB groß sein.',
			'course_workspace.preview_draft_text' => 'Textdokument ansehen',
			'course_workspace.draft_text_preview_truncated' => 'Der Anfang des Dokuments wird angezeigt. Laden Sie es herunter, um den Rest zu lesen.',
			'course_workspace.draft_text_preview_empty' => 'Diese Vorschau enthält keinen sichtbaren Text.',
			'course_workspace.choose_draft_pdf' => 'PDF auswählen',
			'course_workspace.draft_pdf_size_error' => 'Wählen Sie eine PDF-Datei mit Inhalt und maximal 5 MB.',
			'course_workspace.draft_pdf_format_error' => 'Wählen Sie ein gültiges PDF-Dokument.',
			'course_workspace.upload_draft_image' => 'Entwurfsbild hochladen',
			'course_workspace.choose_draft_image' => 'PNG, JPEG oder statisches WebP auswählen',
			'course_workspace.draft_image_size_error' => 'Wählen Sie ein Bild mit Inhalt und maximal 5 MB.',
			'course_workspace.draft_image_format_error' => 'Wählen Sie ein gültiges PNG-, JPEG- oder statisches WebP-Bild aus.',
			'course_workspace.folder_save_failed' => 'Der Ordner konnte nicht erstellt werden. Prüfen Sie den Namen und versuchen Sie es erneut.',
			'course_workspace.legacy_scope_notice' => 'Diese Verwaltungsansichten verwenden dein Lehrprofil und filtern Datensätze noch nicht nach diesem Kurs.',
			'course_workspace.course_enrollment_count' => ({required Object count}) => 'Eingeschriebene Studierende in diesem Kurs (${count})',
			'course_workspace.registered_section' => 'Meine registrierte Gruppe und mein Abschnitt',
			'course_workspace.exam_midterm' => 'Zwischenprüfung',
			'course_workspace.exam_final' => 'Abschlussprüfung',
			'course_workspace.exam_quiz' => 'Kurztest',
			'course_workspace.exam_makeup' => 'Nachprüfung',
			'course_workspace.exam_unknown' => 'Prüfung',
			'course_workspace.no_courses' => 'Für dein Konto sind derzeit keine Kurse verfügbar.',
			'course_workspace.s2_grades.intro' => 'Noteneingabe für Lehrkräfte in diesem Kurs und Semester. Studierendenergebnisse bleiben bis zu einer späteren S2-Phase nicht verfügbar.',
			'course_workspace.s2_grades.not_configured' => 'Für diesen Kurs ist im aktuellen Semester kein Bewertungskontext eingerichtet.',
			'course_workspace.s2_grades.permission_denied' => 'Sie haben keinen Zugriff auf diesen Bewertungskontext.',
			'course_workspace.s2_grades.load_error' => 'Noten konnten nicht geladen werden. Bitte erneut versuchen.',
			'course_workspace.s2_grades.draft' => 'Entwurf',
			'course_workspace.s2_grades.submitted' => 'Eingereicht — Bearbeitung gesperrt',
			'course_workspace.s2_grades.returned' => 'Zurückgegeben — Bearbeitung möglich',
			'course_workspace.s2_grades.published' => 'Veröffentlicht — Bearbeitung gesperrt',
			'course_workspace.s2_grades.structure' => 'Notenstruktur',
			'course_workspace.s2_grades.component' => 'Komponente',
			'course_workspace.s2_grades.maximum' => 'Maximalpunktzahl',
			'course_workspace.s2_grades.kind' => 'Komponententyp',
			'course_workspace.s2_grades.standard' => 'Standard',
			'course_workspace.s2_grades.final_exam' => 'Abschlussprüfung',
			'course_workspace.s2_grades.add_component' => 'Komponente hinzufügen',
			'course_workspace.s2_grades.update_component' => 'Komponente speichern',
			'course_workspace.s2_grades.delete_component' => 'Komponente löschen',
			'course_workspace.s2_grades.component_en' => 'Komponentenname (Englisch)',
			'course_workspace.s2_grades.component_ar' => 'Komponentenname (Arabisch)',
			'course_workspace.s2_grades.component_key' => 'Komponentenschlüssel',
			'course_workspace.s2_grades.order' => 'Anzeigereihenfolge',
			'course_workspace.s2_grades.total' => 'Strukturgesamtwert',
			'course_workspace.s2_grades.student_marks' => 'Studierendennoten',
			'course_workspace.s2_grades.not_entered' => 'Nicht eingetragen',
			'course_workspace.s2_grades.absent' => 'Abwesenheit bei Abschlussprüfung',
			'course_workspace.s2_grades.clear_absence' => 'Abwesenheit aufheben',
			'course_workspace.s2_grades.save_marks' => 'Noten speichern',
			'course_workspace.s2_grades.submit' => 'Zur akademischen Prüfung einreichen',
			'course_workspace.s2_grades.resubmit' => 'Erneut zur akademischen Prüfung einreichen',
			'course_workspace.s2_grades.submit_confirm' => 'Alle Noten für diesen Kurs und dieses Semester einreichen? Danach können Lehrende die Noten nicht mehr bearbeiten.',
			'course_workspace.s2_grades.cancel' => 'Abbrechen',
			'course_workspace.s2_grades.confirm' => 'Einreichung bestätigen',
			'course_workspace.s2_grades.incomplete' => 'Unvollständig — jede Komponentennote ist erforderlich oder eine autorisierte Prüfungsabwesenheit muss erfasst werden.',
			'course_workspace.s2_grades.ready' => 'Vollständig',
			'course_workspace.s2_grades.invalid' => 'Ungültig',
			'course_workspace.s2_grades.no_students' => 'Keine genehmigten Studienversuche für diesen Kurs und dieses Semester.',
			'course_workspace.s2_grades.student' => 'Studierende',
			'course_workspace.s2_grades.marks_saved' => 'Noten wurden serverseitig gespeichert.',
			'course_workspace.s2_grades.structure_saved' => 'Notenstruktur gespeichert.',
			'course_workspace.s2_grades.submitted_ok' => 'Noten eingereicht. Bearbeitung ist gesperrt.',
			'course_workspace.s2_grades.invalid_precision' => 'Es sind höchstens zwei Dezimalstellen zulässig.',
			'course_workspace.s2_grades.invalid_number' => 'Geben Sie eine nicht negative Note innerhalb des Komponentenmaximums ein.',
			'course_workspace.s2_grades.server_error' => 'Änderung konnte nicht gespeichert werden. Berechtigung und Werte prüfen und neu laden.',
			'course_workspace.s2_grades.reload' => 'Neu laden',
			'course_workspace.s2_grades.preview' => 'Servervorschau',
			'course_workspace.s2_grades.status' => 'Prüfstatus',
			'course_workspace.s2_grades.gpa_preview_notice' => 'Dies ist eine Entwurfsvorschau für Lehrkräfte, kein veröffentlichtes Ergebnis.',
			'course_workspace.s2_grades.locked' => 'Dieser Bewertungskontext ist schreibgeschützt.',
			'course_workspace.s2_grades.no_context' => 'Für diesen Kurs und dieses Semester sind noch keine Noten eingerichtet.',
			'course_workspace.s2_grades.select_student' => 'Studierende auswählen',
			'course_workspace.s2_grades.student_total' => 'Numerische Gesamtpunktzahl',
			'course_workspace.s2_grades.abs_status' => 'Abwesenheit bei Abschlussprüfung erfasst',
			'course_workspace.s2_grades.future_student' => 'Veröffentlichte Studierendennoten sind in einer späteren S2-Phase verfügbar.',
			'course_workspace.s2_grades.manage_structure' => 'Struktur bearbeiten',
			'course_workspace.s2_grades.enter_marks' => 'Noteneingabe',
			'course_workspace.s2_grades.save' => 'Speichern',
			'course_workspace.s2_grades.edit' => 'Bearbeiten',
			'course_workspace.s2_grades.remove' => 'Entfernen',
			'course_workspace.s2_grades.not_classified' => 'Für die Klassifizierung dieser Punktzahl ist eine spätere S2-Entscheidung erforderlich.',
			'course_workspace.s2_grades.batch_too_large' => 'Speichern Sie höchstens 500 geänderte Noten gleichzeitig.',
			'course_workspace.s2_grades.manage_ta_access' => 'TA-Zugriff verwalten',
			'course_workspace.s2_grades.no_assigned_tas' => 'Diesem Kurs und Semester sind keine Lehrassistenten zugewiesen.',
			'course_workspace.s2_grades.ta_access_saved' => 'Der Komponentenzugriff wurde aktualisiert.',
			'course_workspace.open_material' => 'Datei öffnen',
			'course_workspace.preview_image' => 'Bildvorschau',
			'course_workspace.preview_pdf' => 'PDF-Vorschau',
			'course_workspace.pdf_preview_error' => 'Die PDF-Datei konnte nicht geöffnet werden.',
			'course_workspace.pdf_go_to_page' => 'Zur Seite wechseln',
			'course_workspace.pdf_search' => 'PDF durchsuchen',
			'course_workspace.pdf_page_count' => ({required Object current, required Object total}) => 'Seite ${current} von ${total}',
			'course_workspace.pdf_zoom_in' => 'Vergrößern',
			'course_workspace.pdf_zoom_out' => 'Verkleinern',
			'course_workspace.pdf_fit_page' => 'Ganze Seite anzeigen',
			'course_workspace.pdf_fit_width' => 'An Breite anpassen',
			'course_workspace.pdf_no_match' => 'Keine Treffer in dieser PDF-Datei.',
			'course_workspace.pdf_invalid_input' => 'Geben Sie einen gültigen Wert ein.',
			'course_workspace.preview_video' => 'Video ansehen',
			'course_workspace.video_volume' => 'Videolautstärke',
			'course_workspace.video_exit_fullscreen' => 'Vollbild verlassen',
			'course_workspace.download_material' => 'Datei herunterladen',
			'course_workspace.file_action_failed' => 'Die Datei konnte nicht geöffnet oder heruntergeladen werden. Versuche es erneut.',
			'schedule.title' => 'Stundenplan',
			'schedule.time' => 'Zeit',
			'schedule.room' => 'Raum',
			'schedule.monday' => 'Montag',
			'schedule.tuesday' => 'Dienstag',
			'schedule.wednesday' => 'Mittwoch',
			'schedule.thursday' => 'Donnerstag',
			'schedule.friday' => 'Freitag',
			'schedule.saturday' => 'Samstag',
			'schedule.sunday' => 'Sonntag',
			'schedule.instructor' => 'Dozent',
			'schedule.doctor' => 'Dr.',
			'schedule.supervision' => 'Betreuung',
			'schedule.type_lecture' => 'Vorlesung',
			'schedule.type_section' => 'Übung',
			'schedule.status_active' => 'Anstehend',
			'schedule.status_started' => 'Jetzt',
			'schedule.status_cancelled' => 'Abgesagt',
			'schedule.status_online' => 'Online',
			'schedule.status_substitute' => 'Ersatz',
			'schedule.morning' => 'Vormittag',
			'schedule.afternoon' => 'Nachmittag',
			'schedule.evening' => 'Abend',
			'schedule.all_periods' => 'Alle Zeiträume',
			'schedule.floor' => 'Etage',
			'schedule.direction' => 'Richtung',
			'schedule.east' => 'Osten',
			'schedule.west' => 'Westen',
			'schedule.south' => 'Süden',
			'schedule.north' => 'Norden',
			'schedule.no_lectures' => 'Keine Vorlesungen gefunden',
			'schedule.full_week' => 'Ganze Woche',
			'schedule.day_cards' => 'Tageskarten',
			'schedule.empty_day' => 'Keine Vorlesungen oder Übungen',
			'schedule.daily_title' => 'Tagesplan',
			'schedule.service_unavailable' => 'Der Stundenplan ist derzeit nicht verfügbar. Bitte versuchen Sie es später erneut.',
			'schedule.upcoming_exam' => 'Nächste Prüfung',
			'exam_schedule.title' => 'Prüfungsplan',
			'exam_schedule.date' => 'Datum',
			'exam_schedule.duration' => 'Dauer',
			'exam_schedule.seat' => 'Sitznummer',
			'attendance.title' => 'Anwesenheitsstatistik',
			'attendance.page_scope' => 'Statistik dieser Seite',
			'attendance.present' => 'Anwesend',
			'attendance.absent' => 'Abwesend',
			'attendance.late' => 'Verspätet',
			'attendance.ratio' => 'Anwesenheitsquote',
			'attendance.subjects.machine_learning' => 'Maschinelles Lernen',
			'attendance.subjects.ai' => 'Künstliche Intelligenz',
			'attendance.subjects.ethics' => 'Ethik in der IT',
			'attendance.subjects.calculus' => 'Erweiterte Analysis',
			'attendance.excused' => 'Entschuldigt',
			'attendance.unknown' => 'Nicht verfügbar',
			'registration.title' => 'Kursregistrierung',
			'registration.submit' => 'Registrierung absenden',
			'registration.enrolled_credits' => 'Eingeschriebene Credits',
			'registration.group_label' => ({required Object group}) => 'Gruppe${group}',
			'registration.step2_title' => 'Schritt 2: Wählen Sie Unterabschnitt',
			'registration.step1_title' => 'Schritt 1: Wählen Sie Hauptgruppe',
			'registration.step1_subtitle' => 'Wählen Sie die Hauptgruppe aus, für die Sie sich in diesem Semester anmelden möchten.',
			'registration.step2_subtitle' => ({required Object group}) => 'Ausgewählte Gruppe:${group}. Wählen Sie nun Ihren praktischen Teilbereich aus.',
			'registration.section_label' => ({required Object section}) => 'Abschnitt${section}',
			'registration.semester' => 'Semester',
			'registration.labs_sessions' => 'Labore und praktische Sitzungen',
			'registration.review' => 'Überprüfen Sie die Auswahl',
			'registration.section' => 'Abschnitt',
			'registration.step3_title' => 'Schritt 3: Bestätigen Sie die Registrierung',
			'registration.main_cohort' => 'Registrierung der Hauptkohorte',
			'registration.group' => 'Gruppe',
			'registration.auto_registered' => 'Automatisch anzumeldende Kurse:',
			'registration.credits_count' => ({required Object credits}) => '${credits}CR',
			'registration.confirm_final' => 'Bestätigen Sie die endgültige Registrierung',
			'registration.back_home' => 'Zurück nach Hause',
			'registration.success_message' => ({required Object group, required Object section}) => 'Sie haben sich erfolgreich für dieses Semester angemeldet.\nGruppe:${group}| Abschnitt:${section}',
			'registration.registration_success' => 'Registrierung erfolgreich!',
			'registration.already_registered_title' => 'Bereits registriert!',
			'registration.error_loading' => ({required Object error}) => 'Fehler:${error}Tippen Sie, um es noch einmal zu versuchen',
			'payment.title' => 'Studiengebühren',
			'payment.outstanding' => 'Offener Betrag',
			'payment.pay_now' => 'Jetzt bezahlen',
			'payment.methods' => 'Zahlungsmethoden',
			'payment.university_guaranteed' => 'Von der Universität garantierte Methoden',
			'payment.bank_transfer' => 'Banküberweisung',
			'payment.fawry' => 'Fawry / E-Payment',
			'payment.credit_debit' => 'Kredit-/Debitkarte',
			'payment.currency' => ({required Object amount}) => '${amount}EGP',
			'invoices.title' => 'Rechnungen',
			'invoices.history' => 'Zahlungshistorie',
			'invoices.unpaid' => 'Unbezahlt',
			'invoices.paid' => 'Bezahlt',
			'invoices.date' => 'Datum',
			'invoices.amount' => 'Menge',
			'invoices.id' => 'Rechnungs-ID',
			'invoices.status' => 'Status',
			'notifications.title' => 'Benachrichtigungen',
			'notifications.empty' => 'Keine neuen Benachrichtigungen',
			'support.title' => 'Support & Hilfe',
			'support.contact_us' => 'Kontaktieren Sie uns',
			'security.title' => 'Sicherheit',
			'security.biometrics' => 'Biometrie',
			'security.sessions' => 'Aktive Sitzungen',
			'tutorials.title' => 'Tutorials & Leitfäden',
			'forums.title' => 'Foren',
			'forums.no_forums' => 'Es sind keine Foren verfügbar.',
			'feed.hours_ago' => 'Vor Stunden',
			'feed.likes' => 'mag',
			'feed.caption_sample' => 'Dies ist eine Beispielbeschriftung für einen Beitrag',
			'feed.title' => 'Feed',
			'feed.latestUpdates' => 'Neueste Beiträge',
			'feed.searchUnavailable' => 'Die Beitragssuche ist noch nicht verfügbar',
			'feed.filterUnavailable' => 'Feed-Filter sind noch nicht verfügbar',
			'feed.createPost' => 'Beitrag erstellen',
			'feed.addImage' => 'Bilder hinzufügen',
			'feed.addVideo' => 'Video hinzufügen',
			'feed.emptyTitle' => 'Noch keine Beiträge',
			'feed.emptyMessage' => 'Teile als Erste:r etwas mit der Hochschulgemeinschaft.',
			'feed.officialAnnouncement' => 'Offizielle Mitteilung',
			'feed.userFallback' => 'Nutzer',
			'feed.collegeFallback' => 'Fakultät',
			'feed.showMore' => 'Mehr anzeigen',
			'feed.showLess' => 'Weniger anzeigen',
			'feed.like' => 'Gefällt mir',
			'feed.comment' => 'Kommentieren',
			'feed.comments' => 'Kommentare',
			'feed.commentCount' => ({required Object count}) => 'Kommentare: ${count}',
			'feed.shareUnavailable' => 'Teilen ist noch nicht verfügbar',
			'feed.nonAuthorOptionsUnavailable' => 'Optionen für diesen Beitrag sind nicht verfügbar.',
			'feed.share' => 'Teilen',
			'feed.mediaUnavailable' => 'Medien nicht verfügbar',
			'feed.openMedia' => 'Medien öffnen',
			'feed.deletePostTitle' => 'Beitrag löschen?',
			'feed.deletePostConfirmation' => 'Möchtest du diesen Beitrag wirklich löschen?',
			'feed.commentsTitle' => 'Kommentare',
			'feed.noComments' => 'Noch keine Kommentare',
			'feed.firstComment' => 'Schreibe den ersten Kommentar.',
			'feed.addComment' => 'Kommentar hinzufügen',
			'feed.submitComment' => 'Kommentar senden',
			'feed.shareThoughts' => 'Teile Neuigkeiten mit der Hochschulgemeinschaft …',
			'feed.roleRector' => 'Rektor:in',
			'feed.roleDean' => 'Dekan:in',
			'feed.roleProfessor' => 'Professor:in',
			'feed.roleTa' => 'Tutor:in',
			'feed.roleStudent' => 'Student:in',
			'feed.postingAsAnnouncement' => 'Als offizielle Mitteilung veröffentlichen',
			'feed.publicAudience' => 'Öffentlich',
			'feed.asCollege' => 'Als Fakultät',
			'feed.mention' => 'Erwähnen',
			'feed.chooseCollege' => 'Fakultät auswählen',
			'feed.department' => 'Fachbereich',
			'feed.manualLinkHint' => 'Link einfügen',
			'feed.contentHint' => 'Teile Neuigkeiten mit der Hochschulgemeinschaft …',
			'feed.addToPost' => 'Zum Beitrag hinzufügen',
			'feed.discardPostTitle' => 'Beitrag verwerfen?',
			'feed.discardPostMessage' => 'Dein Entwurf geht verloren.',
			'feed.discardPostAction' => 'Verwerfen',
			'feed.invalidPostLink' => 'Gib einen gültigen HTTP- oder HTTPS-Link ein.',
			'feed.postUploadFailed' => 'Medien konnten nicht hochgeladen werden. Bitte versuche es erneut.',
			'feed.filterPhotos' => 'Fotos',
			'feed.filterVideos' => 'Videos',
			'feed.filterLinks' => 'Links',
			'feed.postMediaTooLarge' => 'Jeder Anhang darf höchstens 15 MB groß sein.',
			'staff_ratings.experience_prompt' => ({required Object name}) => 'Wie war Ihre Erfahrung mit ${name}?',
			'staff_ratings.general_performance' => 'Allgemeine Leistung',
			'staff_ratings.general_performance_help' => 'Lehrstil, Kommunikation und Verfügbarkeit.',
			'staff_ratings.curriculum_quality' => 'Qualität des Lehrplans',
			'staff_ratings.curriculum_quality_help' => 'Aktualität, Relevanz und Struktur der Materialien.',
			'staff_ratings.optional_comments' => 'Optionale Kommentare',
			'staff_ratings.comment_hint' => 'Weitere Details teilen...',
			'staff_ratings.rating_value' => ({required Object rating}) => '${rating} von 5',
			'professor.welcome_back_name' => ({required Object name}) => 'Willkommen zurück,${name}',
			'professor.uploaded_files_count' => ({required Object count}) => 'Von${count}hochgeladene Dateien',
			'professor.announcement_to' => ({required Object count}) => 'An${count}melden',
			'professor.weekly_slots_count' => ({required Object count}) => 'Wöchentliche${count}-Slots',
			'professor.preparing_announcement' => 'Ankündigung wird vorbereitet...',
			'professor.active_tas_count' => ({required Object count}) => '${count}Aktive TAs',
			'professor.total_students_count' => ({required Object count}) => '${count}Gesamtzahl der Studierenden',
			'professor.no_groups' => 'Keine Gruppen verfügbar',
			'professor.select_all' => 'Wählen Sie „Alle“ aus',
			'professor.activating' => ({required Object target}) => 'Aktivieren:${target}',
			'professor.action_clicked' => ({required Object action}) => 'Angeklickt:${action}',
			'professor.deselect_all' => 'Alle abwählen',
			'professor.add_new_ta' => 'Neuen TA hinzufügen',
			'professor.selected_count' => ({required Object count}) => '${count}Ausgewählt',
			'professor.no_available_tas' => 'Keine verfügbaren TAs',
			'professor.added' => ({required Object name}) => 'Hinzugefügt:${name}',
			'professor.no_active_tas' => 'Keine aktiven TAs',
			'professor.removed' => ({required Object name}) => 'Entfernt:${name}',
			'professor.add' => 'Hinzufügen',
			'professor.urgent' => 'Dringend',
			'professor.message' => 'Nachricht',
			'professor.joined' => ({required Object name}) => 'Beigetreten:${name}',
			'professor.downloading' => 'Herunterladen...',
			'professor.walk_in' => 'Begehbar',
			'professor.join' => 'Verbinden',
			'professor.upload' => 'Hochladen',
			'professor.stats.groups' => 'Gruppen',
			'professor.stats.students' => 'Gesamtzahl der Studierenden',
			'professor.stats.rating' => 'Bewertung',
			'professor.stats.tas' => 'Lehrassistenten',
			'professor.stats.shared_files' => 'Freigegebene Dateien',
			'professor.stats.office_hours' => 'Bürozeiten',
			'professor.quick_actions.urgent' => 'Dringend',
			'professor.quick_actions.message' => 'Nachricht',
			'professor.quick_actions.upload' => 'Hochladen',
			'professor.quick_actions.action_clicked' => 'Angeklickt',
			'professor.profile.urgent_announcements' => 'Dringende Ankündigungen',
			'professor.profile.teaching_assistants' => 'Lehrassistenten',
			'professor.profile.shared_resources' => 'Gemeinsame Ressourcen',
			'professor.profile.office_hours' => 'Bürozeiten',
			'roles.categories.student_affairs' => 'Studentenangelegenheiten',
			'roles.categories.academic_leadership' => 'Akademische Führung',
			'roles.categories.facilities_security' => 'Einrichtungen und Sicherheit',
			'roles.categories.teaching_staff' => 'Lehrpersonal',
			'roles.categories.external_roles' => 'Externe Rollen',
			'roles.categories.student_roles' => 'Schülerrollen',
			'roles.names.rector' => 'Rektor / Präsident',
			'roles.names.academic_coordinator' => 'Akademischer Koordinator',
			'roles.names.department_head' => 'Abteilungsleiter',
			'roles.names.professor' => 'Professor / Dozent',
			'roles.names.teaching_assistant' => 'Lehrassistent',
			'roles.names.dean' => 'Dean',
			'roles.names.academic_advisor' => 'Akademischer Berater',
			'roles.names.registrar_officer' => 'Standesbeamter',
			'roles.names.lecturer' => 'Dozent',
			'roles.names.regular_student' => 'Regulärer Student',
			'roles.names.librarian' => 'Bibliothekar',
			'roles.names.student' => 'Student',
			'roles.names.class_representative' => 'Klassensprecher',
			'roles.names.freshman' => 'Erstsemester',
			'roles.names.alumni' => 'Alumni',
			'roles.names.dorm_supervisor' => 'Wohnheimleiter',
			'roles.names.security_officer' => 'Sicherheitsbeauftragter',
			'roles.names.parent' => 'Elternteil/Erziehungsberechtigter',
			'roles.names.guest' => 'Gast',
			'roles.names.recruiter' => 'Personalvermittler',
			'roles.names.assistant_hod' => 'Stellvertretende Abteilungsleitung',
			'roles.descriptions.department_head' => 'Leiter einer wissenschaftlichen Abteilung',
			'roles.descriptions.rector' => 'Universitätspräsident mit voller akademischer Aufsicht',
			'roles.descriptions.dean' => 'Leiter einer Hochschule/Fakultät',
			'roles.descriptions.teaching_assistant' => 'Unterstützt Professoren bei der Benotung, Laboren und Tutorials',
			'roles.descriptions.academic_coordinator' => 'Koordiniert akademische Programme und Terminplanung',
			'roles.descriptions.professor' => 'Fakultätsmitglied, das Kurse unterrichtet und verwaltet',
			'roles.descriptions.librarian' => 'Verwaltet Bibliotheksressourcen und -materialien',
			'roles.descriptions.academic_advisor' => 'Führt Studierende durch die akademische Planung',
			'roles.descriptions.freshman' => 'Studienanfänger mit eingeschränktem Systemzugriff',
			'roles.descriptions.lecturer' => 'Lehrt Kurse ohne volle Professorenprivilegien',
			'roles.descriptions.registrar_officer' => 'Verwaltet die Einschreibung und Registrierung von Studenten',
			'roles.descriptions.regular_student' => 'Vollständiger Student mit allen üblichen akademischen Privilegien',
			'roles.descriptions.alumni' => 'Absolvent mit eingeschränktem Zugang',
			'roles.descriptions.student' => 'Allgemeine Schülerrolle',
			'roles.descriptions.security_officer' => 'Campussicherheit und Zugangskontrolle',
			'roles.descriptions.class_representative' => 'Schülerführer, der die Klassengemeinschaft vertritt',
			'roles.descriptions.parent' => 'Kann den Fortschritt und die Noten der verknüpften Schüler anzeigen',
			'roles.descriptions.dorm_supervisor' => 'Verwaltet den Betrieb der Studentenwohnheime',
			'roles.descriptions.guest' => 'Temporärer Besucher mit minimalem Zugang',
			'roles.descriptions.recruiter' => 'Externe Rekrutierungsorganisation',
			'roles.descriptions.assistant_hod' => 'Unterstützt die Leitung einer akademischen Abteilung',
			'academic.academic_progress' => 'Akademischer Fortschritt',
			'academic.electives' => 'Wahlfächer',
			'academic.courses_title' => 'Meine Kurse',
			'academic.university_requirements' => 'Anforderungen der Universität',
			'academic.faculty_requirements' => 'Anforderungen der Fakultät',
			'academic.major_requirements' => 'Hauptanforderungen',
			'academic.remaining' => 'Übrig',
			'academic.action_plan_title' => 'Abschluss-Aktionsplan',
			'academic.grades_title' => 'Noten',
			'academic.completed' => 'Vollendet',
			'academic.attendance_title' => 'Teilnahme',
			'academic.subject_results_title' => 'Betreffergebnisse',
			'academic.schedule_title' => 'Zeitplan',
			'academic.schedule_builder' => 'Stundenplan bearbeiten',
			'academic.exam_schedule_title' => 'Prüfungsplan',
			'academic.tas' => 'Lehrassistenten',
			'academic.groups' => 'Gruppen',
			'academic.all_students' => 'Alle Studenten',
			'academic.office_hours' => 'Bürozeiten',
			'academic.no_groups' => 'Keine Gruppen',
			'academic.chat' => 'Chatten',
			'academic.courses' => 'Kurse',
			'academic.inactive' => 'Inaktiv',
			'academic.assignments' => 'Aufgaben',
			'academic.active' => 'Aktiv',
			'academic.add_ta' => 'TA hinzufügen',
			'academic.remove_ta' => 'TA entfernen',
			'academic.view_all' => 'Alle anzeigen',
			'academic.send_message' => 'Nachricht senden',
			'academic.feedback' => 'Rückmeldung',
			'academic.all' => 'Alle',
			'academic.upload_file' => 'Datei hochladen',
			'academic.urgent_announcement' => 'Dringende Ankündigung',
			'academic.group_label' => 'Gruppe',
			'academic.manage_tas' => 'Zuweisungen für Lehrassistenzen',
			'academic.section' => 'Abschnitt',
			'academic.manage_groups' => 'Gruppen verwalten',
			'academic.profile' => 'Profil',
			'academic.gpa' => 'Notendurchschnitt',
			'academic.grade_summary' => 'Notenzusammenfassung',
			'academic.credits' => 'Credits',
			'academic.midterm' => 'Halbzeit',
			'academic.semester_grades' => 'Semesternoten',
			'academic.total' => 'Gesamt',
			'academic.practical' => 'Praktisch',
			'academic.kFinal' => 'Abschlussprüfung',
			'academic.year_1' => 'Jahr 1',
			'academic.year_2' => 'Jahr 2',
			'academic.year_4' => 'Jahr 4',
			'academic.year_3' => 'Jahr 3',
			'academic.enrolled' => 'Eingeschrieben',
			'academic.available' => 'Verfügbar',
			'academic.instructor' => 'Lehrer',
			'academic.schedule_info' => 'Zeitplan',
			'academic.time' => 'Zeit',
			'academic.room' => 'Zimmer',
			'academic.seat' => 'Sitz',
			'academic.duration' => 'Dauer',
			'academic.exam_date' => 'Prüfungsdatum',
			'academic.present' => 'Gegenwärtig',
			'academic.absent' => 'Abwesend',
			'academic.late' => 'Spät',
			'academic.error' => 'Fehler',
			'academic.retry' => 'Wiederholen',
			'academic.no_data' => 'Keine Daten verfügbar',
			'academic.no_reviews_yet' => 'Noch keine Bewertungen',
			'academic.ratio' => 'Verhältnis',
			'academic.filter' => 'Filter',
			'academic.back' => 'Zurück',
			'academic.search' => 'Suchen',
			'academic.loading' => 'Laden...',
			'academic.cancel' => 'Stornieren',
			'academic.save' => 'Speichern',
			'academic.delete' => 'Löschen',
			'academic.edit' => 'Bearbeiten',
			'academic.add' => 'Hinzufügen',
			'academic.remove' => 'Entfernen',
			'academic.send' => 'Schicken',
			'academic.academic_journey' => 'Akademische Reise',
			'academic.academic_results' => 'Akademische Ergebnisse',
			'academic.close' => 'Schließen',
			'academic.confirm' => 'Bestätigen',
			'academic.academic_standing_excellent' => 'Exzellent',
			'academic.across_all_groups' => 'Über alle Gruppen hinweg',
			'academic.action_plan' => 'Abschluss-Aktionsplan',
			'academic.add_to_calendar' => 'Zum Kalender hinzufügen',
			'academic.advanced_learning' => 'Fortgeschrittenes Lernen',
			'academic.add_new_ta' => 'Neuen TA hinzufügen',
			'academic.added_successfully' => 'Erfolgreich hinzugefügt',
			'academic.advanced_mathematics' => 'Fortgeschrittene Mathematik',
			'academic.advisor_assignment' => 'Berateraufgabe',
			'academic.algorithms' => 'Algorithmen',
			_ => null,
		} ?? switch (path) {
			'academic.are_you_sure_you_want_to_remov' => 'Sind Sie sicher, dass Sie diesen TA entfernen möchten?',
			'academic.artificial_intelligence' => 'Künstliche Intelligenz',
			'academic.code_review' => 'Codeüberprüfung',
			'academic.clicked' => 'Angeklickt',
			'academic.calculus_i' => 'Kalkül I',
			'academic.completed_1' => 'Vollendet',
			'academic.completion_rate' => 'Abschlussrate',
			'academic.comp_organization' => 'Computerorganisation',
			'academic.computer_programming' => 'Computerprogrammierung',
			'academic.course_management' => 'Kursmanagement',
			'academic.coursework' => 'Kursarbeit',
			'academic.confirm_removal' => 'Bestätigen Sie das Entfernen',
			'academic.cs402_artificial_intelligence' => 'CS402 Künstliche Intelligenz',
			'academic.credits_1' => 'Credits',
			'academic.cs410_computer_vision' => 'CS410 Computer Vision',
			'academic.d_mmmm' => 'd MMMM',
			'academic.cumulative_gpa' => 'Kumulierter GPA',
			'academic.cs405_machine_learning' => 'CS405 Maschinelles Lernen',
			'academic.data_structures' => 'Datenstrukturen',
			'academic.database_systems' => 'Datenbanksysteme',
			'academic.days' => 'Tage',
			'academic.deep_learning' => 'Tiefes Lernen',
			'academic.english_composition' => 'Englische Komposition',
			'academic.ethics_in_it' => 'Ethik in der IT',
			'academic.exam_schedule' => 'Prüfungsplan',
			'academic.field_internship' => 'Feldpraktikum',
			'academic.file_title' => 'Dateititel',
			'academic.file_will_be_uploaded_to_cloud' => 'Die Datei wird in den Cloud-Speicher hochgeladen',
			'academic.fall_2023' => 'Herbst 2023',
			'academic.final_exam' => 'Abschlussprüfung',
			'academic.foundational_skills' => 'Grundlegende Fähigkeiten',
			'academic.general_physics' => 'Allgemeine Physik',
			'academic.frontend_ui' => 'Frontend-Benutzeroberfläche',
			'academic.graduation_mastery' => 'Abschluss-Meisterschaft',
			'academic.graduation_progress' => 'Abschlussfortschritt',
			'academic.graduation_project' => 'Abschlussprojekt',
			'academic.hall_1' => 'Halle 1',
			'academic.hum210_professional_ethics' => 'HUM210 Berufsethik',
			'academic.hours' => 'Std',
			'academic.hall_4' => 'Halle 4',
			'academic.intro_to_programming' => 'Einführung in die Programmierung',
			'academic.intro_to_ai' => 'Einführung in die KI',
			'academic.lab_12' => 'Labor 12',
			'academic.lab_final' => 'Laborfinale',
			'academic.lecture_hall_2' => 'Hörsaal 2',
			'academic.joined' => 'Beigetreten',
			'academic.lecture' => 'Vortrag',
			'academic.live_now' => 'Lebe jetzt',
			'academic.linear_algebra' => 'Lineare Algebra',
			'academic.logic_design' => 'Logikdesign',
			'academic.machine_learning' => 'Maschinelles Lernen',
			'academic.live' => 'Live',
			'academic.mathematics' => 'Mathematik',
			'academic.mat301_advanced_calculus' => 'MAT301 Erweiterte Berechnung',
			'academic.members' => 'Mitglieder',
			'academic.messages' => 'Nachrichten',
			'academic.midterm_exam' => 'Zwischenprüfung',
			'academic.mins' => 'Min',
			'academic.next_exam_in' => 'Nächste Prüfung in',
			'academic.network_security' => 'Netzwerksicherheit',
			'academic.no_available_tas_currently' => 'Derzeit sind keine TAs verfügbar',
			'academic.no_exams_scheduled' => 'Für das aktuelle Semester sind keine Prüfungen geplant.',
			'academic.no_tas_assigned_yet' => 'Noch keine TAs zugewiesen',
			'academic.performance_distribution' => 'Leistungsverteilung',
			'academic.points' => 'Punkte',
			'academic.overall_progress' => 'Gesamtfortschritt',
			'academic.overall_attendance' => 'Gesamtanwesenheit',
			'academic.practical_project' => 'Praktisches Projekt',
			'academic.prof_john_doe' => 'Prof. John Doe',
			'academic.programming_basics' => 'Programmiergrundlagen',
			'academic.progress' => 'Fortschritt',
			'academic.quick_actions' => 'Schnelle Aktionen',
			'academic.quiz_2' => 'Quiz 2',
			'academic.psychology' => 'Psychologie',
			'academic.quiz_1' => 'Quiz 1',
			'academic.rank' => 'Rang',
			'academic.rating' => 'Bewertung',
			'academic.removed_successfully' => 'Erfolgreich entfernt',
			'academic.score' => 'Punktzahl',
			'academic.select_a_ta_from_the_list_to_a' => 'Wählen Sie einen TA aus der Liste aus, den Sie hinzufügen möchten',
			'academic.results_analysis' => 'Ergebnisanalyse',
			'academic.sessions_this_week' => 'Sitzungen diese Woche',
			'academic.shared_files' => 'Freigegebene Dateien',
			'academic.specialization_projects' => 'Spezialisierungsprojekte',
			'academic.registration_requests' => 'Registrierungsanfragen',
			'academic.spring_2024' => 'Frühling 2024',
			'academic.start_by_adding_the_first_ta_f' => 'Fügen Sie zunächst den ersten TA für Ihren Kurs hinzu',
			'academic.sophomore' => 'Zweitsemester',
			'academic.students' => 'Studenten',
			'academic.summer_2024' => 'Sommer 2024',
			'academic.total_students' => 'Gesamtzahl der Studierenden',
			'academic.track_project_i' => 'Verfolgen Sie Projekt I',
			'academic.type_a_message' => 'Geben Sie eine Nachricht ein...',
			'academic.ta_team_chat' => 'TA-Team-Chat',
			'academic.upload' => 'Hochladen',
			'academic.upload_files' => 'Dateien hochladen',
			'academic.uploaded_successfully' => 'Erfolgreich hochgeladen',
			'academic.urgent_news' => 'Dringende Neuigkeiten',
			'academic.web_programming' => 'Webprogrammierung',
			'academic.upload_new_file' => 'Neue Datei hochladen',
			'academic.reviews_unavailable' => 'Bewertungen nicht verfügbar',
			'academic.reviews_unavailable_description' => 'Bewertungen von Lehrkräften sind derzeit nicht aktiviert. Es wurde keine Bewertung eingereicht.',
			'academic.select_file' => 'Datei auswählen',
			'academic.upload_file_size_error' => 'Wählen Sie eine nicht leere Datei mit höchstens 50 MB.',
			'academic.upload_file_type_error' => 'Dieser Dateityp wird nicht unterstützt. Wählen Sie eine andere Datei.',
			'enrollment.registration_title' => 'Kursanmeldung',
			'enrollment.advisor' => 'Akademischer Berater',
			'enrollment.payment_title' => 'Studiengebührenzahlung',
			'enrollment.advisor_approval' => 'Beratergenehmigung',
			'enrollment.dean_assignment' => 'Aufgabe des Dekanatsberaters',
			'enrollment.approve' => 'Genehmigen',
			'enrollment.reject' => 'Ablehnen',
			'enrollment.pending' => 'Ausstehend',
			'enrollment.invoices_title' => 'Finanzrechnungen',
			'enrollment.approved' => 'Genehmigt',
			'enrollment.student_name' => 'Name des Studenten',
			'enrollment.rejected' => 'Abgelehnt',
			'enrollment.student_id' => 'Studentenausweis',
			'enrollment.department' => 'Abteilung',
			'enrollment.college' => 'Hochschule',
			'enrollment.semester' => 'Semester',
			'enrollment.credits' => 'Credits',
			'enrollment.group' => 'Gruppe',
			'enrollment.registration_date' => 'Anmeldedatum',
			'enrollment.status' => 'Status',
			'enrollment.section' => 'Abschnitt',
			'enrollment.no_requests' => 'Keine Anfragen gefunden',
			'enrollment.search_students' => 'Studenten suchen...',
			'enrollment.filter_all' => 'Alle',
			'enrollment.filter_pending' => 'Ausstehend',
			'enrollment.filter_approved' => 'Genehmigt',
			'enrollment.filter_rejected' => 'Abgelehnt',
			'enrollment.view_details' => 'Details anzeigen',
			'enrollment.approve_all' => 'Alle genehmigen',
			'enrollment.advisor_name' => 'Name des Beraters',
			'enrollment.unassign' => 'Zuweisung aufheben',
			'enrollment.assigned' => 'Zugewiesen',
			'enrollment.save' => 'Speichern',
			'enrollment.cancel' => 'Stornieren',
			'enrollment.assign' => 'Zuordnen',
			'enrollment.success_approve' => 'Registrierung erfolgreich genehmigt',
			'enrollment.success_reject' => 'Registrierung abgelehnt',
			'enrollment.error_loading' => 'Fehler beim Laden der Daten',
			'enrollment.success_assign' => 'Berater erfolgreich zugewiesen',
			'enrollment.invoice_id' => 'Rechnungs-ID',
			'enrollment.invoice_date' => 'Datum',
			'enrollment.invoice_amount' => 'Menge',
			'enrollment.invoice_paid' => 'Bezahlt',
			'enrollment.unassigned' => 'Nicht zugewiesen',
			'enrollment.invoice_status' => 'Status',
			'enrollment.invoice_unpaid' => 'Unbezahlt',
			'enrollment.credit_card' => 'Kreditkarte',
			'enrollment.invoice_overdue' => 'Überfällig',
			'enrollment.payment_method' => 'Zahlungsmethode',
			'enrollment.pay_now' => 'Jetzt bezahlen',
			'enrollment.payment_success' => 'Zahlung erfolgreich',
			'enrollment.bank_transfer' => 'Banküberweisung',
			'enrollment.fawry' => 'Fawry',
			'enrollment.outstanding_balance' => 'Offener Betrag',
			'enrollment.payment_error' => 'Die Zahlung ist fehlgeschlagen',
			'enrollment.total_paid' => 'Gesamtbezahlt',
			'enrollment.no_invoices' => 'Keine Rechnungen gefunden',
			'enrollment.total' => 'Gesamt',
			'enrollment.tuition_fee' => 'Studiengebühr',
			'enrollment.late_fee' => 'Verspätungsgebühr',
			'enrollment.registration_fee' => 'Anmeldegebühr',
			'enrollment.semester_label' => ({required Object semester}) => 'Semester${semester}',
			'enrollment.submit_request' => 'Anfrage senden',
			'enrollment.request_submitted' => 'Anfrage erfolgreich übermittelt',
			'enrollment.all' => 'Alle',
			'enrollment.academic_year' => 'Akademisches Jahr',
			'enrollment.retry' => 'Wiederholen',
			'enrollment.loading' => 'Laden...',
			'enrollment.advisor_assignment' => _root.navigation.advisor_assignments,
			'enrollment.academic_advisor' => 'Akademischer Berater',
			'enrollment.advisor_requestadvisorfullname' => ({required Object name}) => 'Berater: ${name}',
			'enrollment.advisor_updated_successfully' => 'Advisor erfolgreich aktualisiert',
			'enrollment.approved_1' => 'Genehmigt',
			'enrollment.approved_courses_registered' => 'Genehmigt – Kurse angemeldet',
			'enrollment.choose_schedules' => 'Wählen Sie Zeitpläne',
			'enrollment.awaiting_advisor_review' => 'Warten auf die Bewertung durch den Berater',
			'enrollment.dormitory_fee' => 'Wohnheimgebühr',
			'enrollment.invoice_due_date' => ({required Object date}) => 'Fällig am ${date}',
			'enrollment.exam_fee' => 'Prüfungsgebühr',
			'enrollment.confirm_submit' => 'Bestätigen und absenden',
			'enrollment.error_loading_summary' => 'Fehler beim Laden der Zusammenfassung',
			'enrollment.download' => 'Herunterladen',
			'enrollment.failed_to_load_invoices' => 'Rechnungen konnten nicht geladen werden',
			'enrollment.financial_portal' => 'Finanzportal',
			'enrollment.cr' => 'CR',
			'enrollment.financial_summary' => 'Finanzielle Zusammenfassung',
			'enrollment.history' => 'Geschichte',
			'enrollment.help' => 'Helfen',
			'enrollment.invoices' => 'Rechnungen',
			'enrollment.library_fee' => 'Bibliotheksgebühr',
			'enrollment.mmm_dd_yyyy' => 'MMM dd, yyyy',
			'enrollment.my_invoices' => 'Meine Rechnungen',
			'enrollment.next_pick_schedules' => 'Als nächstes: Zeitpläne auswählen',
			'enrollment.manage_your_tuition_and_paymen' => 'Verwalten Sie Ihre Studiengebühren und Zahlungen',
			'enrollment.no_advisor' => 'Kein Berater',
			'enrollment.no_requests_found' => 'Keine Anfragen gefunden',
			'enrollment.no_invoices_found' => 'Keine Rechnungen gefunden',
			'enrollment.edit_plan_note' => 'Studienplannotiz bearbeiten',
			'enrollment.plan_note_visibility' => 'Die Notiz ist für die studierende Person im Studienplan sichtbar.',
			'enrollment.assigned_students' => 'Zugewiesene Studierende',
			'enrollment.no_students_found' => 'Keine Studenten gefunden',
			'enrollment.overdue' => 'Überfällig',
			'enrollment.refunded' => 'Erstattet',
			'enrollment.unknown_status' => 'Status nicht verfügbar',
			'enrollment.pay' => 'Zahlen',
			'enrollment.no_schedules_available_for_thi' => 'Für diesen Kurs sind keine Termine verfügbar',
			'enrollment.partial' => 'Teilweise',
			'enrollment.paid' => 'Bezahlt',
			'enrollment.pending_review' => 'Ausstehende Überprüfung',
			'enrollment.preparing_pdf_statement' => 'PDF-Kontoauszug wird vorbereitet...',
			'enrollment.remaining' => 'Übrig',
			'enrollment.registration_requests' => 'Registrierungsanfragen',
			'enrollment.notes_optional' => 'Notizen (optional)',
			'enrollment.other' => 'Andere',
			'enrollment.requested_courses' => 'Angefragte Kurse',
			'enrollment.request_rejected' => 'Anfrage abgelehnt',
			'enrollment.request_reviewed_at' => ({required Object value}) => 'Geprüft am ${value}',
			'enrollment.review_final_timetable' => 'Überprüfen Sie den endgültigen Zeitplan',
			'enrollment.reregister' => 'Registrieren Sie sich erneut',
			'enrollment.review_registration' => 'Überprüfen Sie die Registrierung',
			'enrollment.sec' => 'Sek',
			'enrollment.select_the_subjects_you_want_t' => 'Wählen Sie die Fächer aus, die Sie anmelden möchten',
			'enrollment.select_your_courses' => 'Wählen Sie Ihre Kurse aus',
			'enrollment.sub' => 'Sub',
			'enrollment.summaryoverduecount_overdue' => ({required Object count}) => '${count} Überfällig',
			'enrollment.semester_requestsemester' => ({required Object semester}) => 'Semester: ${semester}',
			'enrollment.total_invoices' => 'Gesamtrechnungen',
			'enrollment.selected_schedule_summary' => 'Zusammenfassung des ausgewählten Zeitplans',
			'enrollment.unassigned_only' => 'Nur nicht zugewiesen',
			'enrollment.room' => 'Zimmer',
			'enrollment.unpaid' => 'Unbezahlt',
			'enrollment.you_have_successfully_register' => 'Sie haben Ihre Kurse erfolgreich angemeldet!',
			'enrollment.your_account_is_clearnno_invoi' => 'Ihr Konto ist frei. Keine Rechnungen gefunden.',
			'enrollment.withdrawn' => 'Zurückgezogen',
			'enrollment.no_schedules_available' => 'No schedules available',
			'enrollment.registration_success_message' => 'Registration successful!',
			'enrollment.advisor_name_label' => ({required Object name}) => 'Advisor: ${name}',
			'enrollment.semester_label_with_value' => ({required Object semester}) => 'Semester: ${semester}',
			'shared.no_notifications_yet' => 'Noch keine Benachrichtigungen',
			'shared.security_title' => 'Sicherheitseinstellungen',
			'shared.notifications_empty' => 'Keine neuen Benachrichtigungen',
			'shared.biometrics_title' => 'Biometrie',
			'shared.notifications' => 'Benachrichtigungen',
			'shared.fingerprint' => 'Fingerabdruck',
			'shared.face_id' => 'Gesichtserkennung',
			'shared.enable_biometrics' => 'Aktivieren Sie Biometrie',
			'shared.end_all_sessions' => 'Alle Sitzungen beenden',
			'shared.current_session' => 'Aktuelle Sitzung',
			'shared.device' => 'Gerät',
			'shared.location' => 'Standort',
			'shared.sessions_title' => 'Aktive Sitzungen',
			'shared.last_active' => 'Zuletzt aktiv',
			'shared.support_title' => 'Support & Hilfe',
			'shared.end_session' => 'Sitzung beenden',
			'shared.contact_us' => 'Kontaktieren Sie uns',
			'shared.call_us' => 'Rufen Sie uns an',
			'shared.email_us' => 'Schicken Sie uns eine E-Mail',
			'shared.whatsapp' => 'WhatsApp',
			'shared.faq' => 'FAQ',
			'shared.tutorials_title' => 'Tutorials und Anleitungen',
			'shared.report_issue' => 'Melden Sie ein Problem',
			'shared.create_post' => 'Beitrag erstellen',
			'shared.search_forums' => 'Foren durchsuchen...',
			'shared.no_posts' => 'Keine Beiträge gefunden',
			'shared.forums_title' => 'Foren',
			'shared.transition_title' => 'Laden...',
			'shared.placeholder_title' => 'Demnächst verfügbar',
			'shared.coming_soon' => 'Demnächst verfügbar',
			'shared.placeholder_subtitle' => 'Dieser Abschnitt befindet sich in der Entwicklung',
			'shared.retry' => 'Wiederholen',
			'shared.back' => 'Zurück',
			'shared.under_development' => 'Diese Funktion befindet sich in der Entwicklung',
			'shared.loading' => 'Laden...',
			'shared.close' => 'Schließen',
			'shared.cancel' => 'Stornieren',
			'shared.save' => 'Speichern',
			'shared.confirm' => 'Bestätigen',
			'shared.active_sessions' => 'Aktive Sitzungen',
			'shared.edit' => 'Bearbeiten',
			'shared.delete' => 'Löschen',
			'shared.authentication' => 'Authentifizierung',
			'shared.biometric_login' => 'Biometrische Anmeldung',
			'shared.call_hotline' => 'Hotline anrufen',
			'shared.error' => 'Fehler',
			'shared.change_password' => 'Kennwort ändern',
			'shared.financial_aid' => 'Finanzielle Hilfe',
			'shared.email_support' => 'E-Mail-Support',
			'shared.forums' => 'Foren',
			'shared.library' => 'Bibliothek',
			'shared.logout' => 'Abmelden',
			'shared.manage_logged_in_devices' => 'Angemeldete Geräte verwalten',
			'shared.members' => 'Mitglieder',
			'shared.please_wait' => 'Bitte warten...',
			'shared.security' => 'Sicherheit',
			'shared.device_management' => 'Geräteverwaltung',
			'shared.protect_account_with_2fa' => 'Konto mit 2FA schützen',
			'shared.student_affairs' => 'Studentenangelegenheiten',
			'shared.support' => 'Unterstützung',
			'shared.this_feature_is_under_developm' => 'Diese Funktion befindet sich in der Entwicklung',
			'shared.threads' => 'Themen',
			'shared.twofactor_auth' => 'Zwei-Faktor-Authentifizierung',
			'shared.tutorials' => 'Tutorials',
			'shared.update_your_login_credentials' => 'Aktualisieren Sie Ihre Anmeldedaten',
			'shared.view_active_sessions' => 'Aktive Sitzungen anzeigen',
			'shared.use_fingerprint_or_face_id' => 'Verwenden Sie Fingerabdruck oder Face ID',
			'shared.biometrics' => 'Biometrie',
			'shared.contact_us_section' => 'Kontaktieren Sie uns',
			'shared.sessions' => 'Sitzungen',
			'shared.security_section' => 'Sicherheit',
			'shared.tutorials_section' => 'Tutorials',
			'shared.forums_section' => 'Foren',
			'shared.no_new_notifications' => 'Keine neuen Benachrichtigungen',
			'shared.support_section' => 'Unterstützung',
			'shared.security_access' => 'Sicherheitszugriff',
			'shared.tutorial_guides.intro' => 'Wähle einen Bereich, um seine Anleitung zu lesen und ihn zu öffnen. Die verfügbaren Bereiche richten sich nach deinen Kontoberechtigungen.',
			'shared.tutorial_guides.feed' => 'Lies Beiträge im Feed. Öffne einen Beitrag, um seine Kommentare zu lesen. Verfügbare Veröffentlichungsaktionen hängen von deinen Berechtigungen ab.',
			'shared.tutorial_guides.messages' => 'Öffne Nachrichten, um deine Unterhaltungen zu sehen. Wähle eine Unterhaltung, um den Verlauf zu lesen und eine Textnachricht zu senden.',
			'shared.tutorial_guides.courses' => 'Öffne Kurse und wähle einen Kurs, um seinen Arbeitsbereich zu betreten. Die verfügbaren Abschnitte zeigen Materialien, Stundenplan und erlaubte Kursaktivitäten.',
			'shared.tutorial_guides.university' => 'Öffne Universität für akademische Dienste, Unterlagen, Finanzen und Verzeichnis. Verfügbare Dienste und Vorgänge hängen von deinen Berechtigungen ab.',
			'shared.tutorial_guides.more' => 'Öffne Profil / Mehr für Konto, Einstellungen und Hilfe. Wähle unter Darstellung System, Hell oder Dunkel und unter Sprache die App-Sprache.',
			'shared.notifications_load_more' => 'Weitere Benachrichtigungen laden',
			'shared.notifications_retry' => 'Benachrichtigungen erneut laden',
			'shared.notifications_update_failed' => 'Die Benachrichtigung konnte nicht aktualisiert werden. Versuche es erneut.',
			'students.digital_id_title' => 'Digitaler Personalausweis',
			'students.student_id' => 'Studentenausweis',
			'students.college' => 'Hochschule',
			'students.department' => 'Abteilung',
			'students.level' => 'Ebene',
			'students.gpa' => 'Notendurchschnitt',
			'students.credits' => 'Credits',
			'students.verified' => 'Verifiziert',
			'students.university' => 'Horus-Universität',
			'students.download_id' => 'ID herunterladen',
			'students.share_id' => 'Freigabe-ID',
			'students.id_theme' => 'ID-Thema',
			'students.qr_code' => 'QR-Code',
			'students.scan_to_verify' => 'Zur Überprüfung scannen',
			'students.classic_theme' => 'Klassiker',
			'students.gradient_theme' => 'Gradient',
			'students.holographic_theme' => 'Holografisch',
			'students.dark_matter_theme' => 'Dunkle Materie',
			'students.neon_pulse_theme' => 'Neonpuls',
			'students.aurora_theme' => 'Aurora',
			'students.academic_section' => 'Akademisch',
			'students.enrollment_section' => 'Einschreibung',
			'students.utilities_section' => 'Dienstprogramme',
			'students.transcript' => 'Transkript',
			'students.student_name' => 'Name des Studenten',
			'students.progress' => 'Akademischer Fortschritt',
			'students.subject_results' => 'Betreffergebnisse',
			'students.action_plan' => 'Studienplan',
			'students.grades' => 'Noten',
			'students.courses' => 'Kurse',
			'students.attendance' => 'Teilnahme',
			'students.registration' => 'Anmeldung',
			'students.invoices' => 'Rechnungen',
			'students.schedule' => 'Zeitplan',
			'students.exam_schedule' => 'Prüfungsplan',
			'students.payment' => 'Zahlung',
			'students.security' => 'Sicherheit',
			'students.tutorials' => 'Tutorials',
			'students.forums' => 'Foren',
			'students.support' => 'Unterstützung',
			'students.digital_id' => 'Digitale ID',
			'students.notifications' => 'Benachrichtigungen',
			'students.no_lectures_today' => 'Heute keine Vorlesungen',
			'students.quick_stats' => 'Schnelle Statistiken',
			'students.gpa_label' => 'Notendurchschnitt',
			'students.view_full_schedule' => 'Vollständigen Zeitplan anzeigen',
			'students.level_label' => 'Ebene',
			'students.recent_grades' => 'Aktuelle Noten',
			'students.credits_label' => 'Credits',
			'students.all' => 'Alle',
			'students.upcoming_exams' => 'Kommende Prüfungen',
			'students.error' => 'Fehler',
			'students.back' => 'Zurück',
			'students.academic' => 'Akademisch',
			'students.loading' => 'Laden...',
			'students.active' => 'Aktiv',
			'students.artificial_intelligence' => 'Künstliche Intelligenz',
			'students.copy' => 'Kopie',
			'students.download' => 'Herunterladen',
			'students.daily_schedule' => 'Tagesplan',
			'students.retry' => 'Wiederholen',
			'students.access_logs' => 'Zugriffsprotokolle',
			'students.enrollment_finance' => 'Einschreibung und Finanzen',
			'students.horus_university' => 'Horus-Universität',
			'students.horus_university_1' => 'Horus-Universität',
			'students.id_no' => 'ID-Nr.',
			'students.identity_active_secure' => 'Identität aktiv und sicher',
			'students.offline_copy' => 'Offline-Kopie',
			'students.scan_for_secure_access' => 'Nach sicherem Zugriff suchen',
			'students.nfc_pass' => 'NFC-Pass',
			'students.send' => 'Schicken',
			'students.share_identity' => 'Identität teilen',
			'students.settings' => 'Einstellungen',
			'students.smart_digital_id' => 'Intelligente digitale ID',
			'students.id_unavailable' => 'Digitale Ausweisdaten sind für dieses Konto nicht verfügbar.',
			'students.student' => 'Student',
			'students.status' => 'Status',
			'students.utilities' => 'Dienstprogramme',
			'extracted.change_profile_photo' => 'Profilfoto ändern',
			'extracted.choose_from_gallery' => 'Wählen Sie aus der Galerie',
			'extracted.take_photo' => 'Machen Sie ein Foto',
			'extracted.save' => 'Speichern',
			'extracted.user' => 'Benutzer',
			'extracted.personal_info' => 'Persönliche Informationen',
			'extracted.email' => 'E-Mail',
			'extracted.full_name' => 'Vollständiger Name',
			'extracted.required' => 'Erforderlich',
			'extracted.national_id' => 'Nationaler Ausweis',
			'extracted.phone_number' => 'Telefonnummer',
			'extracted.role' => 'Rolle',
			'extracted.about_me' => 'Über mich',
			'extracted.save_changes' => 'Änderungen speichern',
			'extracted.active' => 'Aktiv',
			'extracted.account' => 'Konto',
			'extracted.account_status' => 'Kontostatus',
			'extracted.notifications' => 'Benachrichtigungen',
			'extracted.appearance' => 'Aussehen',
			'extracted.language_region' => 'Sprache und Region',
			'extracted.about' => 'Um',
			'extracted.edit_profile' => 'Profil bearbeiten',
			'extracted.password_recovery' => 'Passwortwiederherstellung',
			'extracted.send_password_recovery_link_to_your_emai' => 'Senden Sie den Link zur Passwortwiederherstellung per E-Mail',
			'extracted.dark_mode' => 'Dunkler Modus',
			'extracted.toggle_between_dark_and_light_mode' => 'Wechseln Sie zwischen dunklem und hellem Modus',
			'extracted.ui_style' => 'UI-Stil',
			'extracted.current_classic_design' => 'Aktuell: Klassisches Design',
			'extracted.kSwitch' => 'Schalten',
			'extracted.battery_saver_mode' => 'Batteriesparmodus',
			'extracted.current_glass_design' => 'Aktuell: Glasdesign',
			'extracted.test_notification' => 'Testbenachrichtigung',
			'extracted.send_a_test_notification' => 'Senden Sie eine Testbenachrichtigung',
			'extracted.app_language' => 'App-Sprache',
			'extracted.support_center' => 'Support-Center',
			'extracted.send_feedback' => 'Feedback senden',
			'extracted.rate_the_app' => 'Bewerten Sie die App',
			'extracted.about_app' => 'Über App',
			'extracted.app_notifications' => 'App-Benachrichtigungen',
			'extracted.account_info' => 'Kontoinformationen',
			'extracted.remove_photo' => 'Foto entfernen',
			'extracted.support_feedback' => 'Unterstützung und Feedback',
			'extracted.notifications_are_active' => 'Benachrichtigungen sind aktiv',
			'extracted.privacy_policy' => 'Datenschutzrichtlinie',
			'extracted.thank_you_for_your_support' => 'Vielen Dank für Ihre Unterstützung! 🎉',
			'extracted.version_details_and_developer_info' => 'Versionsdetails und Entwicklerinformationen',
			'extracted.terms_and_rules_for_data_usage' => 'Bedingungen und Regeln für die Datennutzung',
			'extracted.log_out' => 'Abmelden',
			'extracted.how_can_we_help_you' => 'Wie können wir Ihnen helfen?',
			'extracted.write_your_feedback_here' => 'Schreiben Sie hier Ihr Feedback...',
			'extracted.email_support' => 'E-Mail-Support',
			'extracted.write_something_about_yourself' => 'Schreiben Sie etwas über sich selbst...',
			'extracted.disable_complex_visual_effects' => 'Deaktivieren Sie komplexe visuelle Effekte',
			'extracted.update_your_personal_info_and_photo' => 'Aktualisieren Sie Ihre persönlichen Daten und Ihr Foto',
			'extracted.call_hotline' => 'Hotline anrufen',
			'extracted.submit_feedback' => 'Geben Sie Feedback ab',
			'extracted.departments' => 'Abteilungen',
			'extracted.add_department' => 'Abteilung hinzufügen',
			'extracted.description' => 'Beschreibung',
			'extracted.cancel' => 'Stornieren',
			'extracted.students' => 'Studenten',
			'extracted.est' => 'Schätzung:',
			'extracted.add' => 'Hinzufügen',
			'extracted.staff' => 'Personal',
			'extracted.building' => 'Gebäude',
			'extracted.test_notification_sent' => 'Testbenachrichtigung gesendet!',
			'extracted.notifications_are_off' => 'Benachrichtigungen sind deaktiviert',
			'extracted.your_support_matters' => '⭐ Ihre Unterstützung ist wichtig',
			'extracted.notification_center' => 'Benachrichtigungscenter',
			'extracted.chat_with_us_on_whatsapp' => 'Chatten Sie mit uns auf WhatsApp',
			'extracted.thank_you_feedback_submitted' => '✅ Danke! Feedback eingereicht.',
			'extracted.remove' => 'Entfernen',
			'extracted.head' => 'Kopf',
			'extracted.asst' => 'Asst.',
			'extracted.confirm_removal' => 'Bestätigen Sie das Entfernen',
			'extracted.your_opinion_helps_us_improve' => 'Ihre Meinung hilft uns, uns zu verbessern',
			'extracted.get_help_and_resolve_any_issues' => 'Holen Sie sich Hilfe und lösen Sie alle Probleme',
			'extracted.view_all_your_notifications' => 'Sehen Sie sich alle Ihre Benachrichtigungen an',
			'extracted.share_your_thoughts_to_help_improve_the_' => 'Teilen Sie Ihre Gedanken mit, um zur Verbesserung der App beizutragen',
			'extracted.add_new_department' => 'Neue Abteilung hinzufügen',
			'extracted.department_code' => 'Abteilungscode',
			'extracted.no_assistant_assigned' => 'Kein Assistent zugewiesen',
			'extracted.department_name_en' => 'Abteilungsname (EN)',
			'extracted.department_name_ar' => 'Abteilungsname (AR)',
			'extracted.add_staff' => 'Personal hinzufügen',
			'extracted.assistant_head' => 'Stellvertretender Leiter',
			'extracted.roles_management' => 'Rollenmanagement',
			'extracted.create_role' => 'Rolle erstellen',
			'extracted.no_results' => 'Keine Ergebnisse',
			'extracted.custom' => 'Brauch',
			'extracted.create' => 'Erstellen',
			'extracted.merge' => 'Verschmelzen',
			'extracted.please_assign_an_assistant_head_for_the_' => 'Bitte benennen Sie einen stellvertretenden Leiter für die Abteilung',
			'extracted.category' => 'Kategorie',
			'extracted.add_faculty' => 'Fakultät hinzufügen',
			'extracted.add_faculty_member' => 'Fakultätsmitglied hinzufügen',
			'extracted.description_english' => 'Beschreibung (Englisch)',
			'extracted.permissions' => 'Berechtigungen',
			'extracted.description_arabic' => 'Beschreibung (Arabisch)',
			'extracted.search_roles' => 'Rollen suchen...',
			'extracted.merge_roles' => 'Rollen zusammenführen',
			'extracted.make_sure_roles_table_exists_in_supabase' => 'Stellen Sie sicher, dass die Tabelle „Rollen“ in Supabase vorhanden ist',
			'extracted.could_not_load_custom_roles' => 'Benutzerdefinierte Rollen konnten nicht geladen werden',
			'extracted.remove_staff_fullname_from_this_departme' => ({required Object staff_fullName}) => '${staff_fullName}aus dieser Abteilung entfernen?',
			'extracted.no_faculty_members_assigned' => 'Keine Fakultätsmitglieder zugewiesen',
			'extracted.edit_role' => 'Rolle bearbeiten',
			_ => null,
		} ?? switch (path) {
			'extracted.no_roles' => 'Keine Rollen',
			'extracted.name_arabic' => 'Name (Arabisch)',
			'extracted.role_created' => 'Rolle erstellt',
			'extracted.name_english' => 'Name (Englisch)',
			'extracted.create_new_role' => 'Neue Rolle erstellen',
			'extracted.no_custom_roles_yet' => 'Noch keine benutzerdefinierten Rollen',
			'extracted.delete_role' => 'Rolle löschen',
			'extracted.delete' => 'Löschen',
			'extracted.role_updated' => 'Rolle aktualisiert',
			'extracted.leadership' => 'Führung',
			'extracted.teaching' => 'Lehre',
			'extracted.external' => 'Extern',
			'extracted.student_affairs' => 'Studentenangelegenheiten',
			'extracted.facilities' => 'Einrichtungen',
			'extracted.permissions_1' => 'Berechtigungen:',
			'extracted.merged' => 'VERSCHMELZT',
			'extracted.user_details' => 'Benutzerdetails',
			'extracted.quick_actions' => 'Schnelle Aktionen',
			'extracted.verification' => 'Überprüfung',
			'extracted.second_role' => 'Zweite Rolle',
			'extracted.merge_two_roles' => 'Zwei Rollen zusammenführen',
			'extracted.first_role' => 'Erste Rolle',
			'extracted.tags' => 'Schlagworte',
			'extracted.danger_zone' => 'Gefahrenzone',
			'extracted.warning_level' => 'Warnstufe',
			'extracted.banned' => 'Verboten',
			'extracted.verified' => 'Verifiziert',
			'extracted.deactivate' => 'Deaktivieren',
			'extracted.activate' => 'Aktivieren',
			'extracted.verify' => 'Verifizieren',
			'extracted.merged_role_name_arabic' => 'Zusammengeführter Rollenname (Arabisch)',
			'extracted.roles_merged_successfully' => 'Rollen erfolgreich zusammengeführt',
			'extracted.create_a_new_role_or_merge_two_roles' => 'Erstellen Sie eine neue Rolle oder führen Sie zwei Rollen zusammen',
			'extracted.ban' => 'Verbot',
			'extracted.unban' => 'Verbot aufheben',
			'extracted.select_two_roles_to_combine_their_permis' => 'Wählen Sie zwei Rollen aus, um ihre Berechtigungen zu kombinieren',
			'extracted.merged_permissions_preview' => 'Vorschau der zusammengeführten Berechtigungen',
			'extracted.not_verified' => 'Nicht verifiziert',
			'extracted.merged_role_name_english' => 'Zusammengeführter Rollenname (Englisch)',
			'extracted.nationality' => 'Nationalität',
			'extracted.add_tag' => 'Tag hinzufügen',
			'extracted.created' => 'Erstellt',
			'extracted.current_level' => 'Aktuelles Niveau',
			'extracted.verify_account' => 'Konto bestätigen',
			'extracted.delete_role_nameen_this_cannot_be_undone' => ({required Object role_nameEn}) => '„${role_nameEn}“ löschen? Dies kann nicht rückgängig gemacht werden.',
			'extracted.ban_management' => 'Verbotsverwaltung',
			'extracted.unverify' => 'Nicht bestätigen',
			'extracted.ban_user' => 'Benutzer sperren',
			'extracted.tag_name' => 'Tag-Name',
			'extracted.user_has_normal_access' => 'Der Benutzer hat normalen Zugriff',
			'extracted.not_banned' => 'Nicht verboten',
			'extracted.user_banned' => 'Benutzer gesperrt',
			'extracted.remove_verification' => 'Verifizierung entfernen',
			'extracted.account_verified' => 'Konto bestätigt',
			'extracted.permanently_delete' => 'Endgültig löschen',
			'extracted.no_tags_assigned' => 'Keine Tags zugewiesen',
			'extracted.last_login' => 'Letzte Anmeldung',
			'extracted.soft_delete_deactivate' => 'Vorläufiges Löschen (Deaktivieren)',
			'extracted.soft_delete' => 'Vorläufiges Löschen',
			'extracted.select_department' => 'Wählen Sie Abteilung aus',
			'extracted.institution' => 'Institution',
			'extracted.unban_user_fullname' => ({required Object user_fullName}) => '${user_fullName}entsperren?',
			'extracted.unban_user' => 'Benutzer entsperren',
			'extracted.tag_removed' => 'Tag entfernt',
			'extracted.verify_user_fullname' => ({required Object user_fullName}) => 'Überprüfen Sie${user_fullName}',
			'extracted.warning_level_set_to_level' => ({required Object level}) => 'Warnstufe auf ${level}',
			'extracted.permanent_delete' => 'Dauerhafte Löschung',
			'extracted.exceeding' => 'Überschreiten',
			'extracted.total' => 'Gesamt',
			'extracted.user_cannot_access_the_system' => 'Der Benutzer kann nicht auf das System zugreifen',
			'extracted.ban_user_fullname_they_will_lose_system_' => ({required Object user_fullName}) => '${user_fullName}verbieten? Sie verlieren den Systemzugriff.',
			'extracted.remove_verification_from_user_fullname' => ({required Object user_fullName}) => 'Verifizierung von${user_fullName}entfernen?',
			'extracted.user_identity_has_been_verified' => 'Die Benutzeridentität wurde überprüft',
			'extracted.grade' => 'Grad',
			'extracted.identity_not_yet_verified' => 'Identität noch nicht überprüft',
			'extracted.department_is_required' => 'Abteilung ist erforderlich',
			'extracted.college_is_required' => 'Hochschule ist erforderlich',
			'extracted.deactivate_user_fullname' => ({required Object user_fullName}) => '${user_fullName}\ deaktivieren',
			'extracted.select_college' => 'Wählen Sie Hochschule',
			'extracted.out_of_max' => ({required Object max}) => 'AUSSERHALB${max}',
			'extracted.permanently_delete_user_fullname_this_ca' => ({required Object user_fullName}) => '${user_fullName}endgültig löschen? Dies kann nicht rückgängig gemacht werden!',
			'extracted.top_5' => 'Top 5 %',
			'extracted.system_appearance' => 'System',
			'extracted.mark_all_as_read' => 'Alle als gelesen markieren',
			'extracted.read' => 'Gelesen',
			'extracted.unread' => 'Ungelesen',
			'extracted.profile_saved_successfully' => 'Profil erfolgreich gespeichert.',
			'extracted.profile_photo_updated' => 'Profilbild aktualisiert.',
			'extracted.remove_stafffullname_from_this_department' => ({required Object staff_fullName}) => '${staff_fullName}aus dieser Abteilung entfernen?',
			'extracted.delete_role_rolenameen_this_cannot_be_undone' => ({required Object role_nameEn}) => '„${role_nameEn}“ löschen? Dies kann nicht rückgängig gemacht werden.',
			'extracted.verify_userfullname' => ({required Object user_fullName}) => 'Überprüfen Sie${user_fullName}',
			'extracted.remove_verification_from_userfullname' => ({required Object user_fullName}) => 'Verifizierung von${user_fullName}entfernen?',
			'extracted.ban_userfullname_they_will_lose_system_access' => ({required Object user_fullName}) => '${user_fullName}verbieten? Sie verlieren den Systemzugriff.',
			'extracted.unban_userfullname' => ({required Object user_fullName}) => '${user_fullName}entsperren?',
			'extracted.permanently_delete_userfullname_this_cannot_be_undone' => ({required Object user_fullName}) => '${user_fullName}endgültig löschen? Dies kann nicht rückgängig gemacht werden!',
			'extracted.deactivate_userfullname' => ({required Object user_fullName}) => '${user_fullName}\ deaktivieren',
			'extracted.mmm_dd_yyyy' => 'MMM dd, yyyy',
			'extracted.no_projects_available_yet' => 'No projects available yet',
			'extracted.details' => 'Details',
			'extracted.completed' => 'Completed',
			'extracted.paused' => 'Paused',
			'extracted.cancelled' => 'Cancelled',
			'extracted.faculty_members' => 'Faculty Members',
			'extracted.please_assign_an_assistant_head_for_the' => 'Please assign an assistant head for the department',
			'extracted.roles' => 'Roles',
			'extracted.permissions_2' => 'Permissions',
			'extracted.academic_leadership' => 'Academic Leadership',
			'extracted.manage_grades' => 'Manage Grades',
			'extracted.manage_attendance' => 'Manage Attendance',
			'extracted.manage_tas' => 'Manage TAs',
			'extracted.loading_profile' => 'Loading Profile...',
			'extracted.manage_groups' => 'Manage Groups',
			'extracted.upload_materials' => 'Upload Materials',
			'extracted.professor_chat' => 'Professor Chat',
			'extracted.manage_courses' => 'Manage Courses',
			'extracted.manage_schedules' => 'Manage Schedules',
			'extracted.approve_enrollments' => 'Approve Enrollments',
			'extracted.announcements' => 'Ankündigungen',
			'extracted.manage_enrollments' => 'Manage Enrollments',
			'extracted.academic_advising' => 'Academic Advising',
			'extracted.manage_library' => 'Manage Library',
			'extracted.student_records' => 'Student Records',
			'extracted.manage_users' => 'Manage Users',
			'extracted.manage_colleges' => 'Manage Colleges',
			'extracted.manage_departments' => 'Manage Departments',
			'extracted.audit_logs' => 'Audit Logs',
			'extracted.manage_roles' => 'Manage Roles',
			'extracted.finances' => 'Finances',
			'extracted.you_do_not_have_permission_to_access_this_section' => 'You do not have permission to access this section',
			'extracted.personal_details' => 'Personal Details',
			'extracted.account_credentials' => 'Account Credentials',
			'extracted.roles_permissions' => 'Roles & Permissions',
			'extracted.academic_affiliation' => 'Academic Affiliation',
			'extracted.gender' => 'Gender',
			'extracted.male' => 'Male',
			'extracted.female' => 'Female',
			'extracted.enter_prefix_only' => 'Enter prefix only (e.g., ahmed123)',
			'extracted.previous' => 'Previous',
			'extracted.create_account' => 'Create Account',
			'extracted.next' => 'Next',
			'extracted.about_college' => 'Über die Fakultät',
			'extracted.origins_roots' => 'Origins & Roots',
			'extracted.vision_mission' => 'Vision & Mission',
			'extracted.strategic_goals' => 'Strategic Goals',
			'extracted.faculty_management' => 'Faculty Management',
			'extracted.faculty_staff' => 'Faculty & Staff',
			'extracted.no_staff_registered_yet' => 'No staff registered yet',
			'extracted.scientific_departments' => 'Scientific Departments',
			'extracted.posted_successfully' => 'Posted Successfully!',
			'extracted.your_post_is_now_live_on_the_feed' => 'Your post is now live on the feed',
			'extracted.create_post' => 'Create Post',
			'extracted.post' => 'Post',
			'extracted.as_college' => 'As College',
			'extracted.public' => 'Public',
			'extracted.mention_collegedept' => 'Mention College/Dept',
			'extracted.dept' => 'Dept',
			'extracted.whats_on_your_mind' => 'What\'s on your mind?',
			'extracted.paste_link_here' => 'Paste link here...',
			'extracted.add_to_your_post' => 'Add to your post',
			'extracted.en' => 'en',
			'extracted.news' => 'News',
			'extracted.edit_post' => 'Edit Post',
			'extracted.write_something' => 'Write something...',
			'extracted.share_your_thoughts_to_help_improve_the' => 'Share your thoughts to help improve the system',
			'messaging.gifs' => 'GIFs',
			'messaging.voice_call' => 'Sprachanruf',
			'messaging.video_call' => 'Videoanruf',
			'messaging.title' => 'Chats',
			'messaging.no_conversations' => 'Deine Unterhaltungen werden hier angezeigt.',
			'messaging.unavailable' => 'Diese Unterhaltung ist nicht verfügbar oder du bist kein Mitglied mehr.',
			'messaging.no_messages' => 'Noch keine Nachrichten. Beginne die Unterhaltung.',
			'messaging.message_hint' => 'Nachricht schreiben',
			'messaging.send_failed' => 'Die Nachricht konnte nicht gesendet werden. Prüfe die Verbindung und versuche es erneut.',
			'messaging.load_older' => 'Ältere Nachrichten laden',
			'messaging.refresh' => 'Nachrichten aktualisieren',
			'messaging.load_more' => 'Weitere Chats laden',
			'messaging.unread' => 'Ungelesen',
			'messaging.you' => 'Du',
			'messaging.info_unavailable' => 'Informationen zu dieser Unterhaltung sind nicht verfügbar.',
			'messaging.participant_count' => ({required Object count}) => 'Mitglieder: ${count}',
			'messaging.new_message' => 'Neue Nachricht',
			'messaging.people_search' => 'Hochschulmitglieder suchen',
			'messaging.people_role' => 'Rolle',
			'messaging.people_all_roles' => 'Alle Rollen',
			'messaging.people_empty' => 'Keine berechtigten Mitglieder entsprechen Ihrer Suche.',
			'messaging.start_failed' => 'Die Unterhaltung konnte nicht gestartet werden. Bitte versuchen Sie es erneut.',
			'messaging.team_conversation' => 'Team-Unterhaltung',
			'messaging.sent' => 'Gesendet',
			'messaging.delivered' => 'Zugestellt',
			'messaging.edited' => 'Bearbeitet',
			'messaging.deleted_message' => 'Diese Nachricht wurde gelöscht.',
			'messaging.attachment' => 'Anhang',
			'messaging.affiliation_required' => 'A verified college affiliation is required to discover new recipients. Existing conversations remain available.',
			'messaging.actions' => 'Message actions',
			'messaging.reply' => 'Reply',
			'messaging.editing' => 'Edit message',
			'messaging.copy' => 'Copy text',
			'messaging.copied' => 'Message copied',
			'messaging.delete_me' => 'Delete for me',
			'messaging.delete_everyone' => 'Delete for everyone',
			'messaging.confirm_delete' => 'Delete this message?',
			'messaging.delete_window' => 'Only your messages from the last 48 hours can be deleted for everyone.',
			'messaging.cancel_action' => 'Cancel',
			'messaging.save_edit' => 'Save edit',
			'messaging.action_failed' => 'The message could not be updated. Refresh and try again.',
			'messaging.react' => 'React',
			'messaging.remove_reaction' => 'Remove my reaction',
			'messaging.star' => 'Star message',
			'messaging.unstar' => 'Unstar message',
			'messaging.search_messages' => 'Search this conversation',
			'messaging.search_hint' => 'Search messages',
			'messaging.search_empty' => 'No matching messages.',
			'messaging.quote_unavailable' => 'Original message unavailable',
			'messaging.search_next' => 'More results',
			'messaging.return_latest' => 'Return to latest messages',
			'messaging.pin' => 'Pin message',
			'messaging.unpin' => 'Unpin message',
			'messaging.forward' => 'Forward message',
			'messaging.forwarded' => 'Forwarded',
			'messaging.report' => 'Report message',
			'messaging.report_privacy' => 'Only this message and your explanation are submitted to the restricted HORUS review queue. Other conversation history is not shared.',
			'messaging.report_reason' => 'Reason',
			'messaging.report_notes' => 'Additional details (optional)',
			'messaging.reason_spam' => 'Spam',
			'messaging.reason_harassment' => 'Harassment',
			'messaging.reason_inappropriate' => 'Inappropriate content',
			'messaging.reason_privacy' => 'Privacy concern',
			'messaging.reason_other' => 'Other',
			'messaging.block' => 'Block contact',
			'messaging.unblock' => 'Unblock contact',
			'messaging.block_explanation' => 'Blocking prevents new direct messages in both directions. Existing history and shared group conversations remain available.',
			'messaging.contact_updated' => 'Contact preference updated.',
			'messaging.contact_privacy' => 'Contact privacy',
			'messaging.locked_chat' => 'Protected chat',
			'messaging.unlock' => 'Unlock',
			'messaging.unlock_reason' => 'Authenticate to access your protected HORUS chat.',
			'messaging.unlock_failed' => 'Authentication was not completed. Try again.',
			'messaging.chat_lock' => 'Device chat lock',
			'messaging.lock_unavailable' => 'Device authentication is unavailable or secure storage could not be accessed. This chat has not been newly locked.',
			'messaging.draft_storage_failed' => 'The draft could not be stored securely on this device. Keep the chat open or copy your text.',
			'messaging.message_info' => 'Message information',
			'messaging.not_acknowledged' => 'Not yet acknowledged',
			'messaging.legacy_receipts' => 'Per-recipient receipts are unavailable for this earlier message.',
			'messaging.no_receipt_recipients' => 'No eligible recipients were recorded when this message was sent.',
			'messaging.former_participant' => 'Former participant',
			'messaging.receipt_failed' => 'Message acknowledgement could not be synchronized. Retry when connected.',
			'messaging.emoji' => 'Emoji',
			'messaging.outbox_title' => 'Ausstehende Nachrichten',
			'messaging.outbox_count' => ({required Object count}) => 'Ausstehende Nachrichten: ${count}',
			'messaging.outbox_sending' => 'Wird gesendet…',
			'messaging.outbox_review' => 'Benötigt Ihre Aufmerksamkeit',
			'messaging.outbox_waiting' => 'Zur Zustellung vorgemerkt',
			'messaging.outbox_unavailable' => 'Ausstehende Nachrichten nicht verfügbar. Erneut versuchen.',
			'messaging.outbox_remove' => 'Lokalen Eintrag entfernen',
			'messaging.outbox_remove_notice' => 'Ein früherer Versuch könnte den Server bereits erreicht haben. Prüfen Sie den Chat, bevor Sie erneut senden.',
			'messaging.outbox_empty' => 'Keine ausstehenden Nachrichten',
			'messaging.presence.online' => 'Online',
			'messaging.presence.away' => 'Abwesend',
			'messaging.presence.offline' => 'Offline',
			'messaging.presence.dnd' => 'Nicht stören',
			'messaging.presence.invisible' => 'Unsichtbar',
			'messaging.presence.settings' => 'Anwesenheit und Datenschutz',
			'messaging.presence.show_online' => 'Onlinestatus anzeigen',
			'messaging.presence.show_last_seen' => 'Zuletzt online anzeigen',
			'messaging.presence.invisible_help' => 'Deine Aktivität und dein letzter Onlinestatus bleiben für andere verborgen.',
			'messaging.presence.dnd_help' => 'Nachrichten und ungelesene Zähler bleiben verfügbar. Nicht notwendige Chat-Unterbrechungen werden stummgeschaltet.',
			'messaging.presence.duration' => 'Dauer',
			'messaging.presence.minutes' => ({required Object count}) => '${count} Minuten',
			'messaging.presence.schedule' => 'Täglicher Ruhezeitplan',
			'messaging.presence.start' => 'Startzeit',
			'messaging.presence.end' => 'Endzeit',
			'messaging.presence.timezone' => 'Zeitzone (IANA, zum Beispiel UTC)',
			'messaging.presence.last_seen' => ({required Object time}) => 'Zuletzt online: ${time}',
			'messaging.presence.clear_schedule' => 'Zeitplan löschen',
			'messaging.media.text_on_image' => 'Text auf Bild',
			'messaging.media.draw_image' => 'Auf Bild zeichnen',
			'messaging.media.crop_image' => 'Bild zuschneiden',
			'messaging.media.crop_horizontal' => 'Horizontaler Zuschnitt',
			'messaging.media.crop_vertical' => 'Vertikaler Zuschnitt',
			'messaging.media.edit_image' => 'Bild bearbeiten',
			'messaging.media.apply_edits' => 'Änderungen anwenden',
			'messaging.media.undo_edit' => 'Bearbeitung rückgängig',
			'messaging.media.redo_edit' => 'Bearbeitung wiederholen',
			'messaging.media.rotate_image' => 'Im Uhrzeigersinn drehen',
			'messaging.media.mirror_image' => 'Bild spiegeln',
			'messaging.media.crop_square' => 'Quadratisch zuschneiden',
			'messaging.media.photos_videos' => 'Fotos & Videos',
			'messaging.media.documents' => 'Dokumente',
			'messaging.media.audio' => 'Audio',
			'messaging.media.hold_to_record' => 'Zum Aufnehmen einer Sprachnachricht gedrückt halten',
			'messaging.media.recording' => 'Aufnahme läuft',
			'messaging.media.recording_locked' => 'Aufnahme gesperrt',
			'messaging.media.swipe_guidance' => 'Nach oben zum Sperren · Nach links zum Abbrechen',
			'messaging.media.lock_recording' => 'Aufnahme sperren',
			'messaging.media.attach' => 'Medien anhängen',
			'messaging.media.images' => 'Bilder',
			'messaging.media.videos' => 'Video',
			'messaging.media.files' => 'Dateien und Audio',
			'messaging.media.record_voice' => 'Sprachnachricht',
			'messaging.media.caption' => 'Beschriftung (optional)',
			'messaging.media.preview' => 'Anhangvorschau',
			'messaging.media.preparing' => 'Wird vorbereitet…',
			'messaging.media.limits' => 'Bis zu 10 Dateien mit jeweils 25 MB. Nach einer Browserunterbrechung muss möglicherweise die Originaldatei erneut ausgewählt werden.',
			'messaging.media.selection_error' => 'Datei konnte nicht vorbereitet werden. Prüfe Dateityp und 25-MB-Grenze und versuche es erneut.',
			'messaging.media.size_label' => ({required Object size}) => '${size} MB',
			'messaging.media.duration' => ({required Object time}) => '${time} Sekunden',
			'messaging.media.play' => 'Abspielen',
			'messaging.media.pause' => 'Pausieren',
			'messaging.media.resume' => 'Fortsetzen',
			'messaging.media.stop' => 'Stoppen',
			'messaging.media.seek' => 'Wiedergabeposition',
			'messaging.media.discard' => 'Verwerfen',
			'messaging.media.start_recording' => 'Aufnahme starten',
			'messaging.media.microphone_error' => 'Mikrofonzugriff oder Aufnahme nicht verfügbar. Prüfe die Berechtigung und versuche es erneut.',
			'messaging.media.uploading' => ({required Object name}) => '${name} wird hochgeladen',
			'messaging.media.processing' => 'Medien werden geprüft…',
			'messaging.media.cancel_upload' => 'Upload stoppen',
			'messaging.media.reselect' => 'Originaldatei auswählen',
			'messaging.media.missing_source' => 'Wähle die Originaldatei zum Fortsetzen oder entferne diesen ausstehenden Eintrag.',
			'messaging.media.download' => 'Herunterladen',
			'messaging.media.share' => 'Datei teilen',
			'messaging.media.export_notice' => 'Dies exportiert eine private Kopie außerhalb von HORUS. Der Zugriff auf diese Kopie kann nicht widerrufen werden.',
			'messaging.media.not_scanned' => 'Dateityp geprüft. Eine Schadsoftwareprüfung ist nicht eingerichtet.',
			'messaging.media.export_failed' => 'Datei konnte nicht exportiert werden. Prüfe den Zugriff und versuche es erneut.',
			'messaging.media.document' => 'Dokument',
			'messaging.media.camera' => 'Kamera',
			'messaging.media.contact' => 'Kontakt',
			'messaging.media.poll' => 'Umfrage',
			'messaging.media.event' => 'Veranstaltung',
			'messaging.media.new_sticker' => 'Neuer Sticker',
			'messaging.media.buffering' => 'Video wird gepuffert…',
			'messaging.media.buffered' => 'Gepufferte Medien',
			'messaging.media.mute' => 'Stummschalten',
			'messaging.media.unmute' => 'Ton einschalten',
			'messaging.media.fullscreen' => 'Vollbild',
			'messaging.media.playback_timeout' => 'Die Medien wurden nicht bereit. Verbindung prüfen und erneut versuchen.',
			'messaging.media.playback_unsupported' => 'Dieses Gerät hat keinen kompatiblen Decoder für diese Medien.',
			'messaging.media.playback_error' => 'Diese Medien konnten nicht dekodiert oder abgespielt werden. Erneut versuchen oder ein unterstütztes Videoformat wählen.',
			'messaging.media.permission_denied' => 'Mikrofonzugriff wurde verweigert. Mikrofonzugriff für HORUS erlauben und erneut versuchen.',
			'messaging.media.device_unavailable' => 'Kein Mikrofon verfügbar. Eingabegerät anschließen und erneut versuchen.',
			'messaging.media.no_signal' => 'Kein Mikrofonsignal aufgenommen. Hardware-Stummschaltung und Eingabequelle prüfen und erneut aufnehmen.',
			'messaging.media.recording_failed' => 'Die Aufnahme wurde unerwartet beendet. Mikrofon prüfen und erneut versuchen.',
			'messaging.media.format_unsupported' => 'Diese Laufzeit kann das erforderliche Audioformat nicht aufnehmen.',
			'messaging.media.requesting_permission' => 'Warten auf Mikrofonberechtigung und Aufnahmebereitschaft…',
			'messaging.media.cancel_recording' => 'Aufnahme abbrechen',
			'messaging.media.attachment_unavailable' => 'Diese Freigabefunktion ist noch nicht verbunden. Es wurde nichts gesendet.',
			'messaging.media.camera_unavailable' => 'Kameraaufnahme ist hier nicht verfügbar. Vorhandene Medien über Fotos & Videos auswählen.',
			'messaging.workspace.favorites' => 'Favoriten',
			'messaging.workspace.groups' => 'Gruppen',
			'messaging.workspace.communities' => 'Communitys',
			'messaging.workspace.my_communities' => 'Meine Communitys',
			'messaging.workspace.calls' => 'Anrufe',
			'messaging.workspace.new_call' => 'Neuer Anruf',
			'messaging.workspace.group_call' => 'Neuer Gruppenanruf',
			'messaging.workspace.call_link' => 'Anruflink senden',
			'messaging.workspace.new_group' => 'Gruppe erstellen',
			'messaging.workspace.new_community' => 'Community erstellen',
			'messaging.workspace.name' => 'Name',
			'messaging.workspace.description' => 'Beschreibung',
			'messaging.workspace.members' => 'Mitglieder',
			'messaging.workspace.manage_members' => 'Mitglieder verwalten',
			'messaging.workspace.manage_groups' => 'Gruppen verwalten',
			'messaging.workspace.preview' => 'Lokale Vorschau · nicht veröffentlicht',
			'messaging.workspace.no_calls' => 'Kein Anrufverlauf verfügbar',
			'messaging.workspace.no_communities' => 'Keine Communitys verfügbar',
			'messaging.workspace.no_favorites' => 'Konversationsfavoriten folgen bald',
			'messaging.workspace.create_poll' => 'Umfrage erstellen',
			'messaging.workspace.question' => 'Frage',
			'messaging.workspace.option' => 'Antwortoption',
			'messaging.workspace.add_option' => 'Option hinzufügen',
			'messaging.workspace.poll_validation' => 'Bitte eine Frage und mindestens zwei unterschiedliche Optionen eingeben.',
			'messaging.workspace.publish' => 'Veröffentlichen',
			'messaging.workspace.vote' => 'Abstimmen',
			'messaging.workspace.paused' => 'Aufnahme pausiert',
			'messaging.workspace.resume' => 'Aufnahme fortsetzen',
			'messaging.workspace.view_once' => 'Einmal ansehen',
			'messaging.workspace.privacy_unavailable' => 'Geschützter einmaliger Zugriff und Ablauf sind noch nicht verfügbar. Diese Vorschau aktiviert sie nicht.',
			'messaging.workspace.select_messages' => 'Nachrichten auswählen',
			'messaging.workspace.mute' => 'Benachrichtigungen stummschalten',
			'messaging.workspace.disappearing' => 'Selbstlöschende Nachrichten',
			'messaging.workspace.clear_chat' => 'Chat leeren',
			'messaging.workspace.delete_chat' => 'Chat löschen',
			'messaging.workspace.confirm_unavailable' => 'Diese Aktion ist noch nicht verfügbar. Nachrichten und Mitgliedschaften bleiben unverändert.',
			'messaging.workspace.stickers' => 'Sticker',
			'messaging.workspace.gifs' => 'GIFs',
			'messaging.workspace.selected' => 'Ausgewählte Nachrichten',
			'messaging.workspace.choose_people' => 'Teilnehmende auswählen',
			'messaging.workspace.no_people' => 'Keine berechtigten Teilnehmenden verfügbar',
			'messaging.workspace.call_link_help' => 'Bereite einen Anruflink vor. Links sind verfügbar, sobald Anrufe angebunden sind.',
			'messaging.workspace.calls_help' => 'Anrufe sind noch nicht angebunden. Es werden weder Anrufverläufe noch Links erzeugt.',
			'messaging.workspace.community_help' => 'Organisiere Gruppen an einem Ort. Eine lokale Vorschau ist möglich; Veröffentlichung folgt.',
			'messaging.workspace.name_required' => 'Gib einen Namen ein.',
			'messaging.workspace.group_admin' => 'Gruppenadministrator',
			'messaging.workspace.conversation_menu' => 'Unterhaltungsmenü',
			'messaging.workspace.group_details' => 'Gruppendetails',
			'messaging.workspace.report_conversation' => 'Unterhaltung melden',
			'messaging.workspace.poll_open' => 'Offene Umfrage',
			'messaging.workspace.poll_closed' => 'Umfrage geschlossen',
			'messaging.workspace.poll_expired' => 'Umfrage abgelaufen',
			'messaging.workspace.playback_speed' => 'Wiedergabegeschwindigkeit',
			'messaging.workspace.more_media' => ({required Object count}) => 'Weitere Anhänge: ${count}',
			'messaging.workspace.selection_count' => ({required Object count}) => 'Ausgewählte Anhänge: ${count}',
			'messaging.workspace.call_incoming' => 'Eingehender Anruf',
			'messaging.workspace.call_outgoing' => 'Ausgehender Anruf',
			'messaging.workspace.call_missed' => 'Verpasster Anruf',
			'messaging.workspace.off' => 'Aus',
			'messaging.workspace.one_day' => '24 Stunden',
			'messaging.workspace.one_week' => '7 Tage',
			'messaging.workspace.one_month' => '30 Tage',
			'messaging.workspace.quarter' => '90 Tage',
			'glass_ui.courses_title' => 'Jeder Kurs: Raum zum Wachsen.',
			'glass_ui.courses_subtitle' => 'Vorlesungen, Materialien, Lehrende und Gruppen im gemeinsamen Kontext.',
			'glass_ui.university_title' => 'Deine Universität, näher.',
			'glass_ui.university_subtitle' => 'Entdecke Fakultäten und nutze Studienangebote und Hochschulservices.',
			'glass_ui.feed_title' => 'Deine Gemeinschaft. Raum für Ziele.',
			'glass_ui.feed_subtitle' => 'Verfolge Hochschulneuigkeiten, teile Wissen und bleibe in Kontakt.',
			'glass_ui.weekly' => 'Wöchentlich',
			'glass_ui.daily' => 'Täglich',
			'glass_ui.today' => 'Heute',
			'glass_ui.previous_week' => 'Vorherige Woche',
			'glass_ui.next_week' => 'Nächste Woche',
			'glass_ui.show_password' => 'Passwort anzeigen',
			'glass_ui.hide_password' => 'Passwort ausblenden',
			'glass_ui.selected_count' => ({required Object count}) => '${count} ausgewählt',
			'glass_ui.my_workspace' => 'Mein Arbeitsbereich',
			'glass_ui.directory' => 'Universitätsverzeichnis',
			'glass_ui.administration' => 'Verwaltung',
			'glass_ui.workspace_subtitle' => 'Ihre Studienangebote an einem Ort.',
			'glass_ui.course_search' => 'Nach Kursname oder Code suchen',
			'glass_ui.no_search_results' => 'Keine passenden Kurse gefunden.',
			'glass_ui.courses_intro' => 'Ihre Kurse und Lerninhalte, übersichtlich geordnet.',
			'ui.welcome.horus' => 'HORUS',
			'ui.welcome.horus_university_egypt' => 'Horus Universität — Ägypten',
			'ui.welcome.horus_university' => 'HORUS UNIVERSITÄT',
			'ui.style.applying_classic_style' => 'Klassischer Stil wird angewendet…',
			'ui.style.applying_glass_style' => 'Glasstil wird angewendet…',
			'ui.language_switch.arabic' => 'جاري التحويل للعربية...',
			'ui.language_switch.german' => 'Wechsel zu Deutsch...',
			'ui.language_switch.chinese' => '正在切换到中文...',
			'ui.language_switch.english' => 'Switching to English...',
			'ui.languages.english' => 'English',
			'ui.languages.arabic' => 'العربية',
			'ui.languages.german' => 'Deutsch',
			'ui.languages.chinese' => '中文',
			'ui.digital_id_card_back.encrypted_verification_system' => 'VERSCHLÜSSELTES VERIFIZIERUNGSSYSTEM',
			'ui.schedule_builder.b1_b2_b3' => 'B1, B2, B3',
			'ui.schedule_builder.schedule_builder_could_not_be_loaded' => 'Der Stundenplaneditor konnte nicht geladen werden.',
			'ui.schedule_builder.priority_policy_is_unavailable' => 'Die Prioritätsregelung ist nicht verfügbar.',
			'ui.schedule_builder.choose_an_available_time_slot' => 'Wählen Sie einen verfügbaren Zeitraum.',
			'ui.schedule_builder.unable_to_verify_this_time_slot' => 'Dieser Zeitraum konnte nicht geprüft werden.',
			'ui.schedule_builder.the_schedule_item_could_not_be_saved' => 'Der Termineintrag konnte nicht gespeichert werden.',
			'ui.schedule_builder.the_schedule_item_could_not_be_removed' => 'Der Termineintrag konnte nicht entfernt werden.',
			'ui.schedule_builder.choose_a_valid_opening_and_closing_time' => 'Wählen Sie gültige Öffnungs- und Schließzeiten.',
			'ui.schedule_builder.registration_window_has_started' => 'Dieser Registrierungszeitraum hat bereits begonnen. Er kann mit dieser Aktion nicht geändert werden.',
			'ui.schedule_builder.registration_window_prerequisite' => 'Wählen Sie ein aktives Semester und veröffentlichen Sie die Prioritäten vor dem Speichern.',
			'ui.schedule_builder.registration_window_saved' => 'Registrierungszeitraum gespeichert.',
			'ui.schedule_builder.the_registration_window_could_not_be_saved' => 'Der Registrierungszeitraum konnte nicht gespeichert werden.',
			'ui.schedule_builder.gpa_priority_policy_saved' => 'Notendurchschnitts-Prioritätsregelung gespeichert.',
			'ui.schedule_builder.priority_policy_was_not_saved_check_gpa_and_offsets' => 'Die Prioritätsregelung wurde nicht gespeichert. Prüfen Sie Notendurchschnitt und Zeitversatz.',
			'ui.schedule_builder.registration_priority_snapshot_published' => 'Prioritätsstand der Registrierung veröffentlicht.',
			'ui.schedule_builder.the_priority_snapshot_could_not_be_published' => 'Der Prioritätsstand konnte nicht veröffentlicht werden.',
			'ui.schedule_builder.the_main_group_could_not_be_created' => 'Die Hauptgruppe konnte nicht erstellt werden.',
			'ui.schedule_builder.timetable' => 'Stundenplan',
			'ui.schedule_builder.registration_access' => 'Anmeldezeiträume',
			'ui.schedule_builder.course' => 'Kurs',
			'ui.schedule_builder.main_group' => 'Hauptgruppe',
			'ui.schedule_builder.section_sub_section' => 'Sektion / Untersektion',
			'ui.schedule_builder.all_sections_main_group_meeting' => 'Alle Sektionen / Hauptgruppentermin',
			'ui.schedule_builder.day' => 'Tag',
			'ui.schedule_builder.activity' => 'Aktivität',
			'ui.schedule_builder.lab' => 'Labor',
			'ui.schedule_builder.tutorial' => 'Übung',
			'ui.schedule_builder.none' => 'Keine',
			'ui.schedule_builder.building_campus' => 'Gebäude / Campus',
			'ui.schedule_builder.room_hall_lab' => 'Raum / Saal / Labor',
			'ui.schedule_builder.this_time_slot_is_available' => 'Dieser Zeitraum ist verfügbar',
			'ui.schedule_builder.saving' => 'Wird gespeichert…',
			'ui.schedule_builder.add_timetable_activity' => 'Termin hinzufügen',
			'ui.schedule_builder.published_timetable' => 'Veröffentlichter Stundenplan',
			'ui.schedule_builder.registration_window' => 'Anmeldezeitraum',
			'ui.schedule_builder.college_wide_window' => 'Fakultätsweiter Zeitraum',
			'ui.schedule_builder.window_for_your_assigned_course' => 'Zeitraum für Ihren zugewiesenen Kurs',
			'ui.schedule_builder.department_window' => 'Abteilungszeitraum',
			'ui.schedule_builder.window_scope_course' => 'Kurs des Registrierungsbereichs',
			'ui.schedule_builder.applicable_scope' => 'Geltungsbereich',
			'ui.schedule_builder.choose_opening_time' => 'Öffnungszeit wählen',
			'ui.schedule_builder.choose_closing_time' => 'Schließzeit wählen',
			'ui.schedule_builder.save_registration_window' => 'Anmeldezeitraum speichern',
			'ui.schedule_builder.college_gpa_priority_bands' => 'Notendurchschnitts-Prioritätsstufen der Fakultät',
			'ui.schedule_builder.minimum_gpa' => 'Minimaler Notendurchschnitt',
			'ui.schedule_builder.opens_after_min' => 'Öffnet nach (Min.)',
			'ui.schedule_builder.save_gpa_policy' => 'Notendurchschnittsregelung speichern',
			'ui.schedule_builder.publish_semester_gpa_snapshot' => 'Notendurchschnittsstand des Semesters veröffentlichen',
			'ui.schedule_builder.publish_once_at_the_approved_cutoff_before_opening_registration' => 'Einmal zum genehmigten Stichtag vor Registrierungsbeginn veröffentlichen. Der Stand bleibt für den Zeitraum unverändert.',
			'ui.schedule_builder.create_main_group' => 'Hauptgruppe erstellen',
			'ui.schedule_builder.group_name' => 'Gruppenname',
			'ui.schedule_builder.group_capacity' => 'Gruppenkapazität',
			'ui.schedule_builder.sections_comma_separated' => 'Sektionen (kommagetrennt)',
			'ui.schedule_builder.section_seats_are_distributed_evenly_any_remainder_is_spread' => 'Die Plätze werden gleichmäßig verteilt. Verbleibende Plätze werden der Reihe nach zugewiesen.',
			'ui.schedule_builder.create_group' => 'Gruppe erstellen',
			'ui.schedule_builder.all_group' => 'Gesamte Gruppe',
			'ui.schedule_builder.available_time_slot' => 'Verfügbares Zeitfenster',
			'ui.course_file_actions.file_launcher_unavailable' => 'Dateiöffnung nicht verfügbar.',
			'ui.registration.registration_could_not_be_loaded_try_again' => 'Die Registrierung konnte nicht geladen werden. Versuchen Sie es erneut.',
			'ui.registration.refreshing_registration_details' => 'Registrierungsdetails werden aktualisiert',
			'ui.registration.registration_details_could_not_be_refreshed' => 'Die Registrierungsdetails konnten nicht aktualisiert werden.',
			'ui.registration.awaiting_tuition_payment' => 'Die Registrierung wartet auf die Zahlung der Studiengebühren.',
			'ui.registration.paid_registration_pending' => 'Die Zahlung wurde empfangen. Die endgültige Registrierung steht aus.',
			'ui.registration.tuition_payment_under_review' => 'Die Zahlung der Studiengebühren wird geprüft.',
			'ui.registration.registration_hold_expired' => 'Die Reservierung für Ihre Registrierung ist abgelaufen.',
			'ui.registration.registration_confirmed_and_locked' => 'Registrierung bestätigt und gesperrt.',
			'ui.registration.registration_could_not_be_completed_refresh_and_review_your' => 'Die Registrierung konnte nicht abgeschlossen werden. Aktualisieren und prüfen Sie Ihre Auswahl.',
			_ => null,
		} ?? switch (path) {
			'ui.registration.registration_schedule_is_not_configured' => 'Der Registrierungszeitplan ist nicht eingerichtet.',
			'ui.registration.registration_closed' => 'Registrierung geschlossen',
			'ui.registration.registration_open' => 'Registrierung geöffnet',
			'ui.registration.your_registration_is_confirmed_and_locked_for_this_semester' => 'Ihre Registrierung ist für dieses Semester bestätigt und gesperrt.',
			'ui.registration.choose_courses' => 'Kurse auswählen',
			'ui.registration.one_group_for_all_selected_courses' => 'Eine Gruppe für alle ausgewählten Kurse',
			'ui.registration.live_timetable_preview' => 'Live-Vorschau des Stundenplans',
			'ui.registration.select_courses_to_preview_the_timetable' => 'Wählen Sie Kurse für die Stundenplanvorschau.',
			'ui.registration.no_published_timetable_is_available_for_this_combination_yet' => 'Für diese Auswahl ist noch kein veröffentlichter Stundenplan verfügbar.',
			'ui.registration.published_timetable_conflict_registration_is_blocked_contact_academic_affairs' => 'Konflikt im veröffentlichten Stundenplan. Die Registrierung ist gesperrt; wenden Sie sich an das Studienbüro.',
			'ui.registration.review_registration' => 'Registrierung prüfen',
			'ui.registration.confirmation_is_locked_until_the_server_authorized_priority_window' => 'Die Bestätigung ist bis zum Beginn des serverseitig freigegebenen Prioritätszeitraums gesperrt.',
			'ui.registration.review_before_confirming' => 'Vor Bestätigung prüfen',
			'ui.registration.weekly_timetable' => 'Wochenstundenplan',
			'ui.registration.back_to_edit' => 'Zurück zur Bearbeitung',
			'ui.registration.confirming' => 'Wird bestätigt…',
			'ui.registration.submit_registration' => 'Registrierung einreichen',
			'ui.registration.resolve_the_credit_capacity_or_timetable_requirement_before_confirmation' => 'Erfüllen Sie vor der Bestätigung die Anforderungen an Leistungspunkte, Kapazität oder Stundenplan.',
			'ui.registration.your_gpa' => 'Ihr Notendurchschnitt',
			'ui.registration.pending_publication' => 'Veröffentlichung ausstehend',
			'ui.registration.priority_tier' => 'Prioritätsstufe',
			'ui.registration.opens' => 'Öffnet',
			'ui.registration.closes' => 'Schließt',
			'ui.registration.class_activity' => 'Unterricht',
			'ui.about.developed_and_led_by_axe_under_gt' => 'Entwickelt und geleitet von Axe unter GT',
			'ui.about.flutter_dart' => 'Flutter / Dart',
			'ui.about.supabase' => 'Supabase',
			'ui.about.copyright_2026_gt_all_rights_reserved' => '© 2026 GT. Alle Rechte vorbehalten.',
			'ui.about.v1_0_0' => 'v1.0.0',
			'ui.horus_app.horus' => 'Horus',
			'ui.digital_id_theme_repository.applied_health_sciences' => 'Angewandte Gesundheitswissenschaften',
			'ui.digital_id_theme_repository.business_admin' => 'Betriebswirtschaft',
			'ui.digital_id_theme_repository.dentistry' => 'Zahnmedizin',
			'ui.digital_id_theme_repository.engineering' => 'Ingenieurwissenschaften',
			'ui.digital_id_theme_repository.fine_arts' => 'Bildende Kunst',
			'ui.digital_id_theme_repository.human_medicine' => 'Humanmedizin',
			'ui.digital_id_theme_repository.languages_translation' => 'Sprachen und Übersetzung',
			'ui.digital_id_theme_repository.pharmacy' => 'Pharmazie',
			'ui.digital_id_theme_repository.physical_therapy' => 'Physiotherapie',
			'ui.digital_id_theme_repository.medical_laboratories' => 'Medizinische Labore',
			'ui.digital_id_theme_repository.radiology_imaging' => 'Radiologie und Bildgebung',
			'ui.digital_id_theme_repository.respiratory_care' => 'Atemtherapie',
			'ui.digital_id_theme_repository.dental_prosthetics' => 'Zahnersatz',
			'ui.digital_id_theme_repository.health_admin' => 'Gesundheitsverwaltung',
			'ui.digital_id_theme_repository.management' => 'Management',
			'ui.digital_id_theme_repository.accounting_en' => 'Rechnungswesen (Englisch)',
			'ui.digital_id_theme_repository.business_en' => 'Betriebswirtschaft (Englisch)',
			'ui.digital_id_theme_repository.basic_dental_sciences' => 'Zahnmedizinische Grundlagen',
			'ui.digital_id_theme_repository.clinical_sciences' => 'Klinische Wissenschaften',
			'ui.digital_id_theme_repository.oral_surgery' => 'Oralchirurgie',
			'ui.digital_id_theme_repository.orthodontics' => 'Kieferorthopädie',
			'ui.digital_id_theme_repository.periodontology' => 'Parodontologie',
			'ui.digital_id_theme_repository.endodontics' => 'Endodontie',
			'ui.digital_id_theme_repository.architecture' => 'Architektur',
			'ui.digital_id_theme_repository.mechanical_eng' => 'Maschinenbau',
			'ui.digital_id_theme_repository.electrical_eng' => 'Elektrotechnik',
			'ui.digital_id_theme_repository.ai_engineering' => 'KI-Ingenieurwesen',
			'ui.digital_id_theme_repository.interior_design' => 'Innenarchitektur',
			'ui.digital_id_theme_repository.furniture_design' => 'Möbeldesign',
			'ui.digital_id_theme_repository.graphic_arts' => 'Grafische Kunst',
			'ui.digital_id_theme_repository.animation' => 'Animation',
			'ui.digital_id_theme_repository.histology' => 'Histologie',
			'ui.digital_id_theme_repository.anatomy' => 'Anatomie',
			'ui.digital_id_theme_repository.physiology' => 'Physiologie',
			'ui.digital_id_theme_repository.microbiology' => 'Mikrobiologie',
			'ui.digital_id_theme_repository.forensic_medicine' => 'Rechtsmedizin',
			'ui.digital_id_theme_repository.public_health' => 'Öffentliche Gesundheit',
			'ui.digital_id_theme_repository.english_program' => 'Englischprogramm',
			'ui.digital_id_theme_repository.german_program' => 'Deutschprogramm',
			'ui.digital_id_theme_repository.chinese_program' => 'Chinesischprogramm',
			'ui.digital_id_theme_repository.french_dept' => 'Französischabteilung',
			'ui.digital_id_theme_repository.translation' => 'Übersetzung',
			'ui.digital_id_theme_repository.pharma_chemistry' => 'Pharmazeutische Chemie',
			'ui.digital_id_theme_repository.pharmacology' => 'Pharmakologie',
			'ui.digital_id_theme_repository.pharma_micro' => 'Pharmazeutische Mikrobiologie',
			'ui.digital_id_theme_repository.pharma_tech' => 'Pharmazeutische Technologie',
			'ui.digital_id_theme_repository.internal_medicine' => 'Innere Medizin',
			'ui.digital_id_theme_repository.women_health' => 'Frauengesundheit',
			'ui.digital_id_theme_repository.surgery_derma' => 'Chirurgie/Dermatologie',
			'ui.digital_id_theme_repository.orthopedics' => 'Orthopädie',
			'ui.digital_id_theme_repository.neurology' => 'Neurologie',
			'ui.digital_id_theme_repository.pediatrics' => 'Pädiatrie',
			'ui.digital_id_theme_repository.biomedical_computing' => 'Biomedizinische Informatik',
			'ui.digital_id_theme_repository.data_science' => 'Datenwissenschaft',
			'ui.digital_id_theme_repository.robotics' => 'Robotik',
			'ui.formats.section_seats' => ({required Object value1, required Object value2}) => '${value1} (${value2} Plätze)',
			'ui.formats.duration_minutes' => ({required Object value}) => '${value} Minuten',
			'ui.formats.selected_time' => ({required Object value1, required Object value2}) => 'Ausgewählt: ${value1}–${value2}',
			'ui.formats.opens_at' => ({required Object value}) => 'Öffnet: ${value}',
			'ui.formats.closes_at' => ({required Object value}) => 'Schließt: ${value}',
			'ui.formats.priority_tier' => ({required Object value}) => 'Stufe ${value}',
			'ui.formats.unavailable_time' => ({required Object value1, required Object value2}) => 'Nicht verfügbar · ${value1}–${value2}',
			'ui.formats.out_of' => ({required Object value}) => 'VON ${value}',
			'ui.formats.student_count' => ({required Object value}) => '${value} Studierende',
			'ui.formats.staff_action' => ({required Object value}) => 'Aktion: ${value}',
			'ui.formats.invoice_amount' => ({required Object value}) => '${value} EGP',
			'ui.formats.student_identifier' => ({required Object value}) => 'ID: ${value}',
			'ui.formats.file_size_bytes' => ({required Object value}) => '${value} B',
			'ui.formats.file_size_kibibytes' => ({required Object value}) => '${value} KiB',
			'ui.formats.balance_amount' => ({required Object value}) => '${value} EGP',
			'ui.formats.registration_window_date_time' => ({required Object date, required Object time}) => '${date}, ${time}',
			'ui.formats.registration_opens_in' => ({required Object value}) => 'Die Registrierung öffnet in ${value}',
			'ui.formats.priority_opens_in' => ({required Object value}) => 'Die Prioritätsregistrierung öffnet in ${value}',
			'ui.formats.remaining_seats' => ({required Object value}) => '${value} Plätze verbleibend',
			'ui.formats.selected_credits' => ({required Object value1, required Object value2, required Object minimum}) => 'Gewählte Leistungspunkte: ${value1} / ${value2} (mindestens ${minimum})',
			'ui.formats.semester_label' => ({required Object value}) => 'Semester: ${value}',
			'ui.formats.selected_group_section' => ({required Object value1, required Object value2}) => 'Hauptgruppe: ${value1}  •  Sektion: ${value2}',
			'ui.formats.allowed_credits' => ({required Object minimum, required Object maximum, required Object selected}) => 'Erlaubte Leistungspunkte: ${minimum}–${maximum}  •  Gewählt: ${selected}',
			'ui.formats.capacity_remaining' => ({required Object value1, required Object value2, required Object value3}) => 'Kapazität: ${value1}/${value2}  •  ${value3} Plätze verbleibend',
			'ui.formats.course_registration_summary' => ({required Object value1, required Object value2, required Object value3, required Object value4, required Object value5}) => '${value1} — ${value2} (${value3} LP) · ${value4}/${value5}',
			'ui.formats.credit_hours' => ({required Object value}) => '${value} Leistungspunkte',
			'ui.formats.prerequisite_required' => ({required Object value1, required Object value2}) => '🔒 Voraussetzung: ${value1} — ${value2}',
			'ui.formats.professor_name' => ({required Object value}) => 'Lehrkraft: ${value}',
			'ui.formats.teaching_assistant_name' => ({required Object value}) => 'Tutor: ${value}',
			'ui.formats.system_alert' => ({required Object value}) => 'SYSTEMMELDUNG: ${value}',
			'ui.horus_top_bar.h' => 'H',
			'ui.privacy.collection.title' => 'Information We Collect',
			'ui.privacy.collection.content' => 'We collect personal information including your name, email address, student/staff ID, phone number, and academic records. This data is necessary to provide university services through the Horus application.',
			'ui.privacy.usage.title' => 'How We Use Your Data',
			'ui.privacy.usage.content' => 'Your information is used to: manage your academic records, facilitate course registration and enrollment, process financial transactions, send notifications about academic events, and provide access to university resources.',
			'ui.privacy.security.title' => 'Data Security',
			'ui.privacy.security.content' => 'We implement industry-standard security measures including encryption, secure authentication via Supabase, and row-level security on all database tables. Your data is stored securely and access is restricted based on your role.',
			'ui.privacy.sharing.title' => 'Data Sharing',
			'ui.privacy.sharing.content' => 'We do not sell or share your personal information with third parties. Your data may be shared with authorized university personnel (faculty, administration) only as necessary to provide academic services.',
			'ui.privacy.rights.title' => 'Your Rights',
			'ui.privacy.rights.content' => 'You have the right to: view your personal data, request corrections, export your data, and request deletion of your account. Contact the university administration for any data-related requests.',
			'ui.privacy.contact.title' => 'Contact Us',
			'ui.privacy.contact.content' => 'For privacy-related inquiries, contact us at: privacy@horus.edu.eg\nHorus University\nEl-Horreya, Cairo, Egypt',
			'ui.privacy.copyright' => '© 2026 Horus University',
			'ui.route_recovery.message' => 'Dieser Link muss in Horus geöffnet werden.',
			'ui.route_recovery.return_to_horus' => 'Zurück zu Horus',
			'reference_copy.colleges.dentistry.name_en' => 'Faculty of Oral and Dental Medicine',
			'reference_copy.colleges.dentistry.name_ar' => 'كلية طب الفم والأسنان',
			'reference_copy.colleges.dentistry.about.origins_ar' => 'تعد الكلية واحدة من المؤسسات الرائدة في تعليم طب الأسنان في المنطقة، تهدف إلى إعداد أطباء أكفاء متميزين علمياً ومهارياً.',
			'reference_copy.colleges.dentistry.about.origins_en' => 'The faculty is one of the leading institutions in dental education in the region, aiming to prepare scientifically and skillfully distinguished competent doctors.',
			'reference_copy.colleges.dentistry.about.vision_ar' => 'ريادة تعليم طب الأسنان والبحث العلمي على المستويين المحلي والدولي.',
			'reference_copy.colleges.dentistry.about.vision_en' => 'Leadership in dental education and scientific research at the local and international levels.',
			'reference_copy.colleges.dentistry.about.mission_ar' => 'تقديم برامج تعليمية وبحثية متميزة تلبي احتياجات المجتمع وتواكب التطور العالمي.',
			'reference_copy.colleges.dentistry.about.mission_en' => 'Providing distinguished educational and research programs that meet community needs and keep pace with global developments.',
			'reference_copy.colleges.dentistry.about.goals_ar.0' => 'تطوير المهارات السريرية للطلاب',
			'reference_copy.colleges.dentistry.about.goals_ar.1' => 'تشجيع البحث العلمي المبتكر',
			'reference_copy.colleges.dentistry.about.goals_ar.2' => 'خدمة المجتمع المحيط',
			'reference_copy.colleges.dentistry.about.goals_en.0' => 'Develop clinical skills for students',
			'reference_copy.colleges.dentistry.about.goals_en.1' => 'Encourage innovative scientific research',
			'reference_copy.colleges.dentistry.about.goals_en.2' => 'Serve the surrounding community',
			'reference_copy.colleges.dentistry.departments_ar.0' => 'قسم جراحة الفم والوجة والفكين',
			'reference_copy.colleges.dentistry.departments_ar.1' => 'قسم التقويم وطب أسنان الأطفال',
			'reference_copy.colleges.dentistry.departments_ar.2' => 'قسم أمراض اللثة وطب الفم',
			'reference_copy.colleges.dentistry.departments_en.0' => 'Oral and Maxillofacial Surgery',
			'reference_copy.colleges.dentistry.departments_en.1' => 'Orthodontics and Pediatric Dentistry',
			'reference_copy.colleges.dentistry.departments_en.2' => 'Periodontics and Oral Medicine',
			'reference_copy.colleges.pharmacy.name_en' => 'Faculty of Pharmacy',
			'reference_copy.colleges.pharmacy.name_ar' => 'كلية الصيدلة',
			'reference_copy.colleges.pharmacy.about.origins_ar' => 'تسعى الكلية للتميز في مجال العلوم الصيدلية وتخريج صيادلة مؤهلين للمنافسة في سوق العمل.',
			'reference_copy.colleges.pharmacy.about.origins_en' => 'The college strives for excellence in pharmaceutical sciences and graduating pharmacists qualified to compete in the labor market.',
			'reference_copy.colleges.pharmacy.about.vision_ar' => 'أن تكون الكلية مركزاً عالمياً للبحث والتعليم الصيدلي.',
			'reference_copy.colleges.pharmacy.about.vision_en' => 'To be an international center for pharmaceutical research and education.',
			'reference_copy.colleges.pharmacy.about.mission_ar' => 'توفير بيئة تعليمية محفزة للإبداع والابتكار في مجال الدواء.',
			'reference_copy.colleges.pharmacy.about.mission_en' => 'Providing a stimulating educational environment for creativity and innovation in the field of medicine.',
			'reference_copy.colleges.pharmacy.about.goals_ar.0' => 'تحسين جودة التعليم الصيدلي',
			'reference_copy.colleges.pharmacy.about.goals_ar.1' => 'دعم مشاريع البحث الدوائي',
			'reference_copy.colleges.pharmacy.about.goals_ar.2' => 'تحقيق المعايير الأكاديمية الدولية',
			'reference_copy.colleges.pharmacy.about.goals_en.0' => 'Improve the quality of pharmaceutical education',
			'reference_copy.colleges.pharmacy.about.goals_en.1' => 'Support drug research projects',
			'reference_copy.colleges.pharmacy.about.goals_en.2' => 'Achieve international academic standards',
			'reference_copy.colleges.pharmacy.departments_ar.0' => 'قسم الكيمياء الصيدلية',
			'reference_copy.colleges.pharmacy.departments_ar.1' => 'قسم العقاقير',
			'reference_copy.colleges.pharmacy.departments_ar.2' => 'قسم الصيدلة الإكلينيكية',
			'reference_copy.colleges.pharmacy.departments_en.0' => 'Pharmaceutical Chemistry',
			'reference_copy.colleges.pharmacy.departments_en.1' => 'Pharmacognosy',
			'reference_copy.colleges.pharmacy.departments_en.2' => 'Clinical Pharmacy',
			'reference_copy.colleges.engineering.name_en' => 'Faculty of Engineering',
			'reference_copy.colleges.engineering.name_ar' => 'كلية الهندسة',
			'reference_copy.colleges.engineering.about.origins_ar' => 'تأسست لتكون منارة للعلوم الهندسية والتكنولوجيا المتقدمة.',
			'reference_copy.colleges.engineering.about.origins_en' => 'Established to be a beacon for engineering sciences and advanced technology.',
			'reference_copy.colleges.engineering.about.vision_ar' => 'الريادة في الابتكار والحلول الهندسية المستدامة.',
			'reference_copy.colleges.engineering.about.vision_en' => 'Leadership in innovation and sustainable engineering solutions.',
			'reference_copy.colleges.engineering.about.mission_ar' => 'تخريج مهندسين قادرين على محاكاة احتياجات الثورة الصناعية الرابعة.',
			'reference_copy.colleges.engineering.about.mission_en' => 'Graduating engineers capable of simulating the needs of the fourth industrial revolution.',
			'reference_copy.colleges.engineering.about.goals_ar.0' => 'تعزيز الشراكات الصناعية',
			'reference_copy.colleges.engineering.about.goals_ar.1' => 'توفير تدريب ميداني متقدم',
			'reference_copy.colleges.engineering.about.goals_ar.2' => 'التميز في هندسة الذكاء الاصطناعي',
			'reference_copy.colleges.engineering.about.goals_en.0' => 'Enhance industrial partnerships',
			'reference_copy.colleges.engineering.about.goals_en.1' => 'Provide advanced field training',
			'reference_copy.colleges.engineering.about.goals_en.2' => 'Excellence in AI Engineering',
			'reference_copy.colleges.engineering.departments_ar.0' => 'قسم الهندسة المعمارية',
			'reference_copy.colleges.engineering.departments_ar.1' => 'قسم الهندسة المدنية',
			'reference_copy.colleges.engineering.departments_ar.2' => 'قسم هندسة الذكاء الاصطناعي',
			'reference_copy.colleges.engineering.departments_en.0' => 'Architectural Engineering',
			'reference_copy.colleges.engineering.departments_en.1' => 'Civil Engineering',
			'reference_copy.colleges.engineering.departments_en.2' => 'AI Engineering',
			'reference_copy.colleges.pt.name_en' => 'Faculty of Physical Therapy',
			'reference_copy.colleges.pt.name_ar' => 'كلية العلاج الطبيعي',
			'reference_copy.colleges.pt.about.origins_ar' => 'أكبر كلية علاج طبيعي في الدلتا، مجهزة بأحدث معامل التأهيل.',
			'reference_copy.colleges.pt.about.origins_en' => 'The largest faculty of physical therapy in the Delta, equipped with the latest rehabilitation laboratories.',
			'reference_copy.colleges.pt.about.vision_ar' => 'الوصول للعالمية في خدمات التأهيل والبحث العلمي الحركي.',
			'reference_copy.colleges.pt.about.vision_en' => 'Reach global levels in rehabilitation services and kinetic scientific research.',
			'reference_copy.colleges.pt.about.mission_ar' => 'إعداد أخصائي متميز في التشخيص والعلاج الحركي وفقاً للمعايير العالمية.',
			'reference_copy.colleges.pt.about.mission_en' => 'Preparing a distinguished specialist in diagnosis and movement therapy according to international standards.',
			'reference_copy.colleges.pt.about.goals_ar.0' => 'تطوير برامج التأهيل الرياضي',
			'reference_copy.colleges.pt.about.goals_ar.1' => 'تعزيز دور العيادات الخارجية',
			'reference_copy.colleges.pt.about.goals_ar.2' => 'الارتقاء بالبحث العلمي الإكلينيكي',
			'reference_copy.colleges.pt.about.goals_en.0' => 'Develop sports rehabilitation programs',
			'reference_copy.colleges.pt.about.goals_en.1' => 'Enhance the role of outpatient clinics',
			'reference_copy.colleges.pt.about.goals_en.2' => 'Raise the level of clinical scientific research',
			'reference_copy.colleges.pt.departments_ar.0' => 'قسم الميكانيكا الحيوية',
			'reference_copy.colleges.pt.departments_ar.1' => 'قسم العلاج الطبيعي لأمراض العظام',
			'reference_copy.colleges.pt.departments_ar.2' => 'قسم العلاج الطبيعي للأعصاب',
			'reference_copy.colleges.pt.departments_en.0' => 'Biomechanics',
			'reference_copy.colleges.pt.departments_en.1' => 'Orthopedic PT',
			'reference_copy.colleges.pt.departments_en.2' => 'Neurological PT',
			'reference_copy.colleges.business.name_en' => 'Faculty of Business Administration',
			'reference_copy.colleges.business.name_ar' => 'كلية إدارة الأعمال',
			'reference_copy.colleges.business.about.origins_ar' => 'كلية عصرية تهدف لتشكيل قادة المستقبل في عالم المال والأعمال.',
			'reference_copy.colleges.business.about.origins_en' => 'A modern faculty aiming to shape future leaders in the world of finance and business.',
			'reference_copy.colleges.business.about.vision_ar' => 'أن نكون الخيار الأول لتعليم الأعمال في مصر.',
			'reference_copy.colleges.business.about.vision_en' => 'To be the first choice for business education in Egypt.',
			'reference_copy.colleges.business.about.mission_ar' => 'دمج النظرية بالتطبيق العملي من خلال شراكات مع قطاع الأعمال.',
			'reference_copy.colleges.business.about.mission_en' => 'Integrating theory with practical application through partnerships with the business sector.',
			'reference_copy.colleges.business.about.goals_ar.0' => 'دعم ريادة الأعمال',
			'reference_copy.colleges.business.about.goals_ar.1' => 'تطوير المهارات القيادية',
			'reference_copy.colleges.business.about.goals_ar.2' => 'تحقيق التحول الرقمي الإداري',
			'reference_copy.colleges.business.about.goals_en.0' => 'Support entrepreneurship',
			'reference_copy.colleges.business.about.goals_en.1' => 'Develop leadership skills',
			'reference_copy.colleges.business.about.goals_en.2' => 'Achieve administrative digital transformation',
			'reference_copy.colleges.business.departments_ar.0' => 'قسم المحاسبة',
			'reference_copy.colleges.business.departments_ar.1' => 'قسم إدارة الأعمال',
			'reference_copy.colleges.business.departments_ar.2' => 'قسم الاقتصاد',
			'reference_copy.colleges.business.departments_en.0' => 'Accounting',
			'reference_copy.colleges.business.departments_en.1' => 'Business Management',
			'reference_copy.colleges.business.departments_en.2' => 'Economics',
			'reference_copy.colleges.arts.name_en' => 'Faculty of Fine Arts and Design',
			'reference_copy.colleges.arts.name_ar' => 'كلية الفنون الجميلة والتصميم',
			'reference_copy.colleges.arts.about.origins_ar' => 'أحدث كليات الجامعة، تعنى بالإبداع البصري والتصميم المعاصر.',
			'reference_copy.colleges.arts.about.origins_en' => 'The university\'s newest faculty, focused on visual creativity and contemporary design.',
			'reference_copy.colleges.arts.about.vision_ar' => 'مرجع فني رائد يجمع بين الأصالة والحداثة.',
			'reference_copy.colleges.arts.about.vision_en' => 'A leading artistic reference combining authenticity and modernity.',
			'reference_copy.colleges.arts.about.mission_ar' => 'تحفيز الخيال وتوفير مساحات إبداعية للفنانين والمصممين الواعدين.',
			'reference_copy.colleges.arts.about.mission_en' => 'Stimulating imagination and providing creative spaces for promising artists and designers.',
			'reference_copy.colleges.arts.about.goals_ar.0' => 'تعزيز الذوق الفني العام',
			'reference_copy.colleges.arts.about.goals_ar.1' => 'المشاركة في المعارض الدولية',
			'reference_copy.colleges.arts.about.goals_ar.2' => 'دمج التكنولوجيا في الفنون الرقمية',
			'reference_copy.colleges.arts.about.goals_en.0' => 'Enhance general artistic taste',
			'reference_copy.colleges.arts.about.goals_en.1' => 'Participate in international exhibitions',
			'reference_copy.colleges.arts.about.goals_en.2' => 'Integrate technology into digital arts',
			'reference_copy.colleges.arts.departments_ar.0' => 'برنامج العمارة الداخلية',
			'reference_copy.colleges.arts.departments_ar.1' => 'برنامج الجرافيك والفنون الرقمية',
			'reference_copy.colleges.arts.departments_ar.2' => 'برنامج الرسوم المتحركة',
			'reference_copy.colleges.arts.departments_en.0' => 'Interior Architecture',
			'reference_copy.colleges.arts.departments_en.1' => 'Graphics and Digital Arts',
			'reference_copy.colleges.arts.departments_en.2' => 'Animation',
			'reference_copy.colleges.medicine.name_en' => 'Faculty of Medicine',
			'reference_copy.colleges.medicine.name_ar' => 'كلية الطب البشري',
			'reference_copy.colleges.medicine.about.origins_ar' => 'نبض الجامعة الطبي، تسعى لإعداد أطباء بأعلى المستويات الكلينيكية.',
			'reference_copy.colleges.medicine.about.origins_en' => 'The medical pulse of the university, aiming to prepare doctors with the highest clinical levels.',
			'reference_copy.colleges.medicine.about.vision_ar' => 'الريادة والتميز في التعليم الطبي والرعاية الصحية بجمهورية مصر العربية.',
			'reference_copy.colleges.medicine.about.vision_en' => 'Leadership and excellence in medical education and healthcare in the Arab Republic of Egypt.',
			'reference_copy.colleges.medicine.about.mission_ar' => 'تخريج أطباء أكفاء وباحثين متميزين ذو أخلاقيات مهنية عالية.',
			'reference_copy.colleges.medicine.about.mission_en' => 'Graduating competent doctors and distinguished researchers with high professional ethics.',
			'reference_copy.colleges.medicine.about.goals_ar.0' => 'توفير تدريب طبي متميز',
			'reference_copy.colleges.medicine.about.goals_ar.1' => 'تطوير البحث العلمي الطبي',
			'reference_copy.colleges.medicine.about.goals_ar.2' => 'تحسين جودة حياة المجتمع',
			'reference_copy.colleges.medicine.about.goals_en.0' => 'Provide distinguished medical training',
			'reference_copy.colleges.medicine.about.goals_en.1' => 'Develop medical scientific research',
			'reference_copy.colleges.medicine.about.goals_en.2' => 'Improve society\'s quality of life',
			'reference_copy.colleges.medicine.departments_ar.0' => 'قسم التشريح البشري',
			'reference_copy.colleges.medicine.departments_ar.1' => 'قسم الكيمياء الحيوية',
			'reference_copy.colleges.medicine.departments_ar.2' => 'قسم علم الأمراض',
			'reference_copy.colleges.medicine.departments_en.0' => 'Human Anatomy',
			'reference_copy.colleges.medicine.departments_en.1' => 'Biochemistry',
			'reference_copy.colleges.medicine.departments_en.2' => 'Pathology',
			'reference_copy.colleges.health.name_en' => 'Faculty of Applied Health Sciences Technology',
			'reference_copy.colleges.health.name_ar' => 'كلية تكنولوجيا العلوم الصحية التطبيقية',
			'reference_copy.colleges.health.about.origins_ar' => 'تجمع بين التكنولوجيا والطب لتوفير كوادر تقنية طبية متخصصة.',
			'reference_copy.colleges.health.about.origins_en' => 'Combines technology and medicine to provide specialized medical technical cadres.',
			'reference_copy.colleges.health.about.vision_ar' => 'أن نكون الرواد في تكنولوجيا الرعاية الصحية الذكية.',
			'reference_copy.colleges.health.about.vision_en' => 'To be the pioneers in smart healthcare technology.',
			'reference_copy.colleges.health.about.mission_ar' => 'توفير تعليم تقني عالي الجودة يدعم المنظومة الصحية.',
			'reference_copy.colleges.health.about.mission_en' => 'Providing high-quality technical education that supports the health system.',
			'reference_copy.colleges.health.about.goals_ar.0' => 'تحديث المعامل التكنولوجية',
			'reference_copy.colleges.health.about.goals_ar.1' => 'تطوير مهارات التشخيص بالصور',
			'reference_copy.colleges.health.about.goals_ar.2' => 'تعزيز الرعاية التنفسية',
			'reference_copy.colleges.health.about.goals_en.0' => 'Update technological labs',
			'reference_copy.colleges.health.about.goals_en.1' => 'Develop imaging diagnosis skills',
			'reference_copy.colleges.health.about.goals_en.2' => 'Enhance respiratory care',
			'reference_copy.colleges.health.departments_ar.0' => 'تكنولوجيا المختبرات الطبية',
			'reference_copy.colleges.health.departments_ar.1' => 'تكنولوجيا الأشعة والتصوير',
			'reference_copy.colleges.health.departments_ar.2' => 'تكنولوجيا الرعاية التنفسية',
			'reference_copy.colleges.health.departments_en.0' => 'Medical Lab Tech',
			'reference_copy.colleges.health.departments_en.1' => 'Radiology and Imaging',
			'reference_copy.colleges.health.departments_en.2' => 'Respiratory Care',
			'reference_copy.colleges.ai.name_en' => 'Faculty of Artificial Intelligence and Informatics',
			'reference_copy.colleges.ai.name_ar' => 'كلية الذكاء الاصطناعي والمعلوماتية',
			'reference_copy.colleges.ai.about.origins_ar' => 'مركز الابتكار الرقمي، ترسم مستقبل التكنولوجيا في المنطقة.',
			'reference_copy.colleges.ai.about.origins_en' => 'The Digital Innovation Hub, mapping the future of technology in the region.',
			'reference_copy.colleges.ai.about.vision_ar' => 'صناعة عقول تبني المستقبل الذكي.',
			'reference_copy.colleges.ai.about.vision_en' => 'Building minds that create the smart future.',
			'reference_copy.colleges.ai.about.mission_ar' => 'تمكين الطلاب من أدوات الذكاء الاصطناعي لحل مشكلات العالم الحقيقي.',
			'reference_copy.colleges.ai.about.mission_en' => 'Empowering students with AI tools to solve real-world problems.',
			'reference_copy.colleges.ai.about.goals_ar.0' => 'بناء أنظمة ذكية مبتكرة',
			'reference_copy.colleges.ai.about.goals_ar.1' => 'تعزيز الأمن السيبراني',
			'reference_copy.colleges.ai.about.goals_ar.2' => 'تطوير أبحاث الروبوتات',
			'reference_copy.colleges.ai.about.goals_en.0' => 'Build innovative smart systems',
			'reference_copy.colleges.ai.about.goals_en.1' => 'Enhance cybersecurity',
			'reference_copy.colleges.ai.about.goals_en.2' => 'Develop robotics research',
			'reference_copy.colleges.ai.departments_ar.0' => 'الحوسبة الطبية الحيوية',
			'reference_copy.colleges.ai.departments_ar.1' => 'الأمن السيبراني',
			'reference_copy.colleges.ai.departments_ar.2' => 'روبوتات وذكاء اصطناعي',
			'reference_copy.colleges.ai.departments_en.0' => 'Biomedical Computing',
			'reference_copy.colleges.ai.departments_en.1' => 'Cybersecurity',
			'reference_copy.colleges.ai.departments_en.2' => 'Robotics and AI',
			'reference_copy.colleges.linguistics.name_en' => 'Faculty of Al-Alsun and Translation',
			'reference_copy.colleges.linguistics.name_ar' => 'كلية الألسن والترجمة',
			'reference_copy.colleges.linguistics.about.origins_ar' => 'جسر التواصل الحضاري، تعنى بدراسة اللغات والترجمة.',
			'reference_copy.colleges.linguistics.about.origins_en' => 'The bridge of cultural communication, concerned with the study of languages and translation.',
			'reference_copy.colleges.linguistics.about.vision_ar' => 'التميز في اكتساب اللغات والتبادل الثقافي.',
			'reference_copy.colleges.linguistics.about.vision_en' => 'Excellence in language acquisition and cultural exchange.',
			'reference_copy.colleges.linguistics.about.mission_ar' => 'إعداد مترجمين وكوادر لغوية قادرة على المنافسة دولياً.',
			'reference_copy.colleges.linguistics.about.mission_en' => 'Preparing translators and linguistic cadres capable of competing internationally.',
			'reference_copy.colleges.linguistics.about.goals_ar.0' => 'تطوير مختبرات اللغات',
			'reference_copy.colleges.linguistics.about.goals_ar.1' => 'تعزيز مهارات الترجمة الفورية',
			'reference_copy.colleges.linguistics.about.goals_ar.2' => 'دعم تعلم اللغات الأجنبية',
			'reference_copy.colleges.linguistics.about.goals_en.0' => 'Develop language labs',
			'reference_copy.colleges.linguistics.about.goals_en.1' => 'Enhance simultaneous translation skills',
			'reference_copy.colleges.linguistics.about.goals_en.2' => 'Support foreign language learning',
			'reference_copy.colleges.linguistics.departments_ar.0' => 'قسم اللغة الإنجليزية',
			'reference_copy.colleges.linguistics.departments_ar.1' => 'قسم اللغة الألمانية',
			'reference_copy.colleges.linguistics.departments_ar.2' => 'قسم اللغة الصينية',
			'reference_copy.colleges.linguistics.departments_en.0' => 'English Department',
			'reference_copy.colleges.linguistics.departments_en.1' => 'German Department',
			'reference_copy.colleges.linguistics.departments_en.2' => 'Chinese Department',
			'reference_copy.colleges.nursing.name_en' => 'Faculty of Nursing',
			'reference_copy.colleges.nursing.name_ar' => 'كلية التمريض',
			'reference_copy.identity.applied_health.name_en' => 'Applied Health',
			'reference_copy.identity.applied_health.name_ar' => 'العلوم الصحية التطبيقية',
			'reference_copy.identity.medical_laboratories_technology.name_en' => 'Medical Labs',
			'reference_copy.identity.medical_laboratories_technology.name_ar' => 'تكنولوجيا المختبرات الطبية',
			'reference_copy.identity.radiology_and_imaging_technology.name_en' => 'Radiology',
			'reference_copy.identity.radiology_and_imaging_technology.name_ar' => 'تكنولوجيا الأشعة والتصوير الطبي',
			'reference_copy.identity.respiratory_care_technology.name_en' => 'Respiratory Care',
			'reference_copy.identity.respiratory_care_technology.name_ar' => 'تكنولوجيا الرعاية التنفسية',
			'reference_copy.identity.dental_prosthetics_technology.name_en' => 'Dental Prosthetics',
			'reference_copy.identity.dental_prosthetics_technology.name_ar' => 'تكنولوجيا الاستعاضة الصناعية للأسنان',
			'reference_copy.identity.health_administration_and_informatics_technology.name_en' => 'Health Admin',
			'reference_copy.identity.health_administration_and_informatics_technology.name_ar' => 'تكنولوجيا الإدارة الصحية والمعلوماتية',
			'reference_copy.identity.business.name_en' => 'Business',
			'reference_copy.identity.business.name_ar' => 'إدارة الأعمال',
			'reference_copy.identity.accounting.name_en' => 'Accounting',
			'reference_copy.identity.accounting.name_ar' => 'المحاسبة',
			'reference_copy.identity.business_management.name_en' => 'Management',
			'reference_copy.identity.business_management.name_ar' => 'إدارة الأعمال',
			'reference_copy.identity.economics.name_en' => 'Economics',
			'reference_copy.identity.economics.name_ar' => 'الاقتصاد',
			'reference_copy.identity.marketing.name_en' => 'Marketing',
			'reference_copy.identity.marketing.name_ar' => 'التسويق',
			'reference_copy.identity.accounting_english.name_en' => 'Accounting (EN)',
			'reference_copy.identity.accounting_english.name_ar' => 'برنامج المحاسبة (الإنجليزية)',
			'reference_copy.identity.business_english.name_en' => 'Business (EN)',
			'reference_copy.identity.business_english.name_ar' => 'برنامج إدارة الأعمال (الإنجليزية)',
			'reference_copy.identity.dentistry.name_en' => 'Dentistry',
			'reference_copy.identity.dentistry.name_ar' => 'طب الأسنان',
			'reference_copy.identity.basic_dental_sciences.name_en' => 'Basic Dental',
			'reference_copy.identity.basic_dental_sciences.name_ar' => 'العلوم الأساسية في طب الأسنان',
			'reference_copy.identity.basic_medical_clinical_sciences.name_en' => 'Clinical Sciences',
			'reference_copy.identity.basic_medical_clinical_sciences.name_ar' => 'العلوم الطبية والسريرية',
			'reference_copy.identity.oral_maxillofacial_surgery.name_en' => 'Oral Surgery',
			'reference_copy.identity.oral_maxillofacial_surgery.name_ar' => 'جراحة الفم والوجه والفكين',
			'reference_copy.identity.orthodontics_pediatric_dentistry.name_en' => 'Orthodontics',
			'reference_copy.identity.orthodontics_pediatric_dentistry.name_ar' => 'تقويم الأسنان وطب الأطفال',
			'reference_copy.identity.periodontology_oral_medicine.name_en' => 'Periodontology',
			'reference_copy.identity.periodontology_oral_medicine.name_ar' => 'طب أمراض اللثة والفم',
			'reference_copy.identity.prosthodontics.name_en' => 'Prosthodontics',
			'reference_copy.identity.prosthodontics.name_ar' => 'الاستعاضة الصناعية',
			'reference_copy.identity.conservative_endodontics.name_en' => 'Endodontics',
			'reference_copy.identity.conservative_endodontics.name_ar' => 'العلاج التحفظي وعلاج الجذور',
			'reference_copy.identity.engineering.name_en' => 'Engineering',
			'reference_copy.identity.engineering.name_ar' => 'الهندسة',
			'reference_copy.identity.architectural_engineering.name_en' => 'Architecture',
			'reference_copy.identity.architectural_engineering.name_ar' => 'الهندسة المعمارية',
			'reference_copy.identity.basic_sciences_eng.name_en' => 'Basic Sciences',
			'reference_copy.identity.basic_sciences_eng.name_ar' => 'العلوم الأساسية',
			'reference_copy.identity.civil_engineering.name_en' => 'Civil Eng',
			'reference_copy.identity.civil_engineering.name_ar' => 'الهندسة المدنية',
			'reference_copy.identity.mechanical_engineering.name_en' => 'Mechanical Eng',
			'reference_copy.identity.mechanical_engineering.name_ar' => 'الهندسة الميكانيكية',
			'reference_copy.identity.electrical_engineering.name_en' => 'Electrical Eng',
			'reference_copy.identity.electrical_engineering.name_ar' => 'الهندسة الكهربائية',
			'reference_copy.identity.artificial_intelligence_engineering.name_en' => 'AI Eng',
			'reference_copy.identity.artificial_intelligence_engineering.name_ar' => 'هندسة الذكاء الاصطناعي',
			'reference_copy.identity.fine_arts.name_en' => 'Fine Arts',
			'reference_copy.identity.fine_arts.name_ar' => 'الفنون الجميلة',
			'reference_copy.identity.interior_design_architecture.name_en' => 'Interior Design',
			'reference_copy.identity.interior_design_architecture.name_ar' => 'التصميم الداخلي والعمارة',
			'reference_copy.identity.furniture_design_production.name_en' => 'Furniture Design',
			'reference_copy.identity.furniture_design_production.name_ar' => 'تكنولوجيا تصميم وإنتاج الأثاث',
			'reference_copy.identity.graphic_digital_arts.name_en' => 'Graphic Arts',
			'reference_copy.identity.graphic_digital_arts.name_ar' => 'الجرافيك والفنون الرقمية',
			'reference_copy.identity.animation_multimedia.name_en' => 'Animation',
			'reference_copy.identity.animation_multimedia.name_ar' => 'الرسوم المتحركة والوسائط المتعددة',
			'reference_copy.identity.medicine.name_en' => 'Medicine',
			'reference_copy.identity.medicine.name_ar' => 'الطب البشري',
			'reference_copy.identity.medical_education.name_en' => 'Med Education',
			'reference_copy.identity.medical_education.name_ar' => 'التعليم الطبي',
			'reference_copy.identity.histology_cell_biology.name_en' => 'Histology',
			'reference_copy.identity.histology_cell_biology.name_ar' => 'علم الأنسجة وبيولوجيا الخلية',
			'reference_copy.identity.human_anatomy_embryology.name_en' => 'Anatomy',
			'reference_copy.identity.human_anatomy_embryology.name_ar' => 'التشريح البشري وعلم الأجنة',
			'reference_copy.identity.medical_physiology.name_en' => 'Physiology',
			'reference_copy.identity.medical_physiology.name_ar' => 'الفسيولوجيا الطبية',
			'reference_copy.identity.medical_microbiology_immunology.name_en' => 'Microbiology',
			'reference_copy.identity.medical_microbiology_immunology.name_ar' => 'الميكروبيولوجيا والمناعة',
			'reference_copy.identity.forensic_medicine_toxicology.name_en' => 'Forensic',
			'reference_copy.identity.forensic_medicine_toxicology.name_ar' => 'الطب الشرعي والسموم',
			'reference_copy.identity.community_medicine_public_health.name_en' => 'Public Health',
			'reference_copy.identity.community_medicine_public_health.name_ar' => 'طب المجتمع والصحة العامة',
			'reference_copy.identity.biochemistry.name_en' => 'Biochemistry',
			'reference_copy.identity.biochemistry.name_ar' => 'الكيمياء الحيوية',
			'reference_copy.identity.pathology.name_en' => 'Pathology',
			'reference_copy.identity.pathology.name_ar' => 'الباثولوجيا (علم الأمراض)',
			'reference_copy.identity.linguistics.name_en' => 'Linguistics',
			'reference_copy.identity.linguistics.name_ar' => 'الألسن والترجمة',
			'reference_copy.identity.english_program.name_en' => 'English',
			'reference_copy.identity.english_program.name_ar' => 'برنامج اللغة الإنجليزية',
			'reference_copy.identity.german_program.name_en' => 'German',
			'reference_copy.identity.german_program.name_ar' => 'برنامج اللغة الألمانية',
			'reference_copy.identity.chinese_program.name_en' => 'Chinese',
			'reference_copy.identity.chinese_program.name_ar' => 'برنامج اللغة الصينية',
			'reference_copy.identity.french_department.name_en' => 'French',
			'reference_copy.identity.french_department.name_ar' => 'قسم اللغة الفرنسية',
			'reference_copy.identity.translation_department.name_en' => 'Translation',
			'reference_copy.identity.translation_department.name_ar' => 'قسم الترجمة',
			'reference_copy.identity.pharmacy.name_en' => 'Pharmacy',
			'reference_copy.identity.pharmacy.name_ar' => 'الصيدلة',
			'reference_copy.identity.clinical_pharmacy.name_en' => 'Clinical Pharmacy',
			'reference_copy.identity.clinical_pharmacy.name_ar' => 'الصيدلة الإكلينيكية',
			'reference_copy.identity.pharmaceutical_chemistry.name_en' => 'Pharma Chem',
			'reference_copy.identity.pharmaceutical_chemistry.name_ar' => 'الكيمياء الصيدلية',
			'reference_copy.identity.pharmacology_biochemistry.name_en' => 'Pharmacology',
			'reference_copy.identity.pharmacology_biochemistry.name_ar' => 'علم الأدوية والكيمياء الحيوية',
			'reference_copy.identity.pharmacognosy.name_en' => 'Pharmacognosy',
			'reference_copy.identity.pharmacognosy.name_ar' => 'العقاقير',
			'reference_copy.identity.pharm_microbiology_immunology.name_en' => 'Microbiology',
			'reference_copy.identity.pharm_microbiology_immunology.name_ar' => 'الميكروبيولوجيا والمناعة',
			'reference_copy.identity.pharmaceutical_technology.name_en' => 'Pharma Tech',
			'reference_copy.identity.pharmaceutical_technology.name_ar' => 'التكنولوجيا الصيدلية',
			'reference_copy.identity.pharmacy_practice.name_en' => 'Pharmacy Practice',
			'reference_copy.identity.pharmacy_practice.name_ar' => 'الممارسة الصيدلية',
			'reference_copy.identity.physical_therapy.name_en' => 'Physical Therapy',
			'reference_copy.identity.physical_therapy.name_ar' => 'العلاج الطبيعي',
			'reference_copy.identity.pt_basic_sciences.name_en' => 'Basic Sciences',
			'reference_copy.identity.pt_basic_sciences.name_ar' => 'العلوم الأساسية للعلاج الطبيعي',
			'reference_copy.identity.biomechanics.name_en' => 'Biomechanics',
			'reference_copy.identity.biomechanics.name_ar' => 'الميكانيكا الحيوية',
			'reference_copy.identity.pt_internal_medicine.name_en' => 'Internal Med',
			'reference_copy.identity.pt_internal_medicine.name_ar' => 'العلاج الطبيعي للباطنة والمسنين',
			'reference_copy.identity.pt_womens_health.name_en' => 'Womens Health',
			'reference_copy.identity.pt_womens_health.name_ar' => 'العلاج الطبيعي لصحة المرأة',
			'reference_copy.identity.pt_surgery_dermatology.name_en' => 'Surgery/Derma',
			'reference_copy.identity.pt_surgery_dermatology.name_ar' => 'العلاج الطبيعي للجراحة والجلدية',
			'reference_copy.identity.pt_orthopedics.name_en' => 'Orthopedics',
			'reference_copy.identity.pt_orthopedics.name_ar' => 'العلاج الطبيعي للعظام',
			'reference_copy.identity.pt_neurology.name_en' => 'Neurology',
			'reference_copy.identity.pt_neurology.name_ar' => 'العلاج الطبيعي للجهاز العصبي',
			'reference_copy.identity.pt_pediatrics.name_en' => 'Pediatrics',
			'reference_copy.identity.pt_pediatrics.name_ar' => 'العلاج الطبيعي للأطفال',
			'reference_copy.identity.ai.name_en' => 'Artificial Intelligence',
			'reference_copy.identity.ai.name_ar' => 'الذكاء الاصطناعي',
			'reference_copy.identity.ai_biomedical_computing.name_en' => 'Biomedical AI',
			'reference_copy.identity.ai_biomedical_computing.name_ar' => 'الحوسبة الحيوية الطبية',
			'reference_copy.identity.ai_cybersecurity.name_en' => 'Cyber Security',
			'reference_copy.identity.ai_cybersecurity.name_ar' => 'الأمن السيبراني الذكي',
			'reference_copy.identity.ai_data_science.name_en' => 'Data Science',
			'reference_copy.identity.ai_data_science.name_ar' => 'الذكاء الاصطناعي وعلوم البيانات',
			'reference_copy.identity.ai_robotics.name_en' => 'Robotics',
			'reference_copy.identity.ai_robotics.name_ar' => 'الذكاء الاصطناعي للروبوتات',
			'reference_copy.identity.ai_smart_systems.name_en' => 'Smart Systems',
			'reference_copy.identity.ai_smart_systems.name_ar' => 'الأنظمة الذكية',
			'academic_catalog.title' => 'Academic catalog',
			'academic_catalog.departments' => 'Departments',
			'academic_catalog.programs' => 'Specializations and programs',
			'academic_catalog.department' => 'Department',
			'academic_catalog.program' => 'Academic program',
			'academic_catalog.specialization' => 'Specialization',
			'academic_catalog.track' => 'Academic track',
			'academic_catalog.faculties' => 'Faculties',
			'academic_catalog.placeholder' => 'Illustrative placeholder',
			'academic_catalog.local_notice' => 'Explore published academic information. This catalog does not confirm current admissions or change your enrollment.',
			'academic_catalog.unconfirmed' => 'Details not yet verified',
			'academic_catalog.empty_departments' => 'No verified department information is available yet.',
			'academic_catalog.empty_programs' => 'No verified specialization or program information is available for this selection.',
			'academic_catalog.no_results' => 'No matching academic entries.',
			'academic_catalog.sources' => 'Academic sources',
			'academic_catalog.faculty_parent' => 'Faculty',
			'academic_catalog.department_parent' => 'Supervising department',
			'academic_catalog.overview' => 'Overview',
			'academic_catalog.curriculum' => 'Curriculum and academic details',
			'academic_catalog.curriculum_missing' => 'Verified curriculum, course requirements and operational details are not available in this browsing catalog.',
			'academic_catalog.documented' => 'Published in the source',
			'academic_catalog.historical' => 'Historical regulation; current availability unconfirmed',
			'academic_catalog.admissionListed' => 'Listed in admissions; operation unconfirmed',
			'academic_catalog.structureUnconfirmed' => 'Academic structure needs confirmation',
			'academic_catalog.view_directory' => 'Open directory',
			'academic_catalog.faculty_programs' => 'Browse all faculty programs',
			'academic_catalog.source_local' => 'User-provided academic regulation',
			'academic_catalog.relationship' => 'Academic affiliation',
			'academic_catalog.notes.nursing_unknown' => 'Nursing is included in the admissions list. Department names, academic offerings and operational status remain unconfirmed.',
			'academic_catalog.notes.engineering_structure' => 'Official engineering pages use different department groupings. This field follows the department navigation; the newer recruitment grouping requires confirmation.',
			'academic_catalog.notes.business_offerings' => 'Published study specializations are shown. Current admission or operation of each specialization is not independently confirmed.',
			'academic_catalog.notes.regulation_supervision' => 'Department supervision is documented in the user-provided 2024 regulation, page 5. This does not confirm current admissions.',
			'academic_catalog.notes.arts_offerings' => 'The degree page documents this program, while the faculty FAQ lists fewer active programs. Current operation requires confirmation.',
			'academic_catalog.notes.spanish_offering' => 'Spanish appears in the 2026–2027 application choices. Formal departmental affiliation and operational details are not confirmed.',
			'academic_catalog.notes.arabic_department' => 'Arabic appears as a staff-directory department label. Its formal department status and any degree program are unconfirmed.',
			_ => null,
		} ?? switch (path) {
			'academic_catalog.knowledge_areas' => 'Wissensbereiche',
			'academic_catalog.practical_skills' => 'Praktische Fähigkeiten',
			'academic_catalog.learning_activities' => 'Beispielhafte Lernaktivitäten',
			'academic_catalog.career_directions' => 'Berufliche Richtungen',
			'academic_catalog.educational_note' => 'Bildungsüberblick von HORUS. Die Themen beschreiben das Fachgebiet, keinen offiziellen Studienplan oder garantierten Berufserfolg.',
			'resource_errors.unauthorized' => 'Ihre Anmeldung konnte nicht überprüft werden. Bitte melden Sie sich erneut an.',
			'resource_errors.forbidden' => 'Sie haben keine Berechtigung für diese Aktion.',
			'resource_errors.notFound' => 'Die angeforderten Informationen wurden nicht gefunden.',
			'resource_errors.validation' => 'Einige Angaben sind ungültig. Überprüfen Sie sie und versuchen Sie es erneut.',
			'resource_errors.conflict' => 'Diese Änderung steht im Konflikt mit dem aktuellen Datensatz. Aktualisieren Sie und versuchen Sie es erneut.',
			'resource_errors.network' => 'Ein Netzwerkfehler ist aufgetreten. Prüfen Sie Ihre Verbindung und versuchen Sie es erneut.',
			'resource_errors.rateLimited' => 'Zu viele Anfragen. Bitte warten Sie kurz und versuchen Sie es erneut.',
			'resource_errors.server' => 'Der Dienst ist vorübergehend nicht verfügbar. Versuchen Sie es später erneut.',
			'resource_errors.unknown' => 'Ein Fehler ist aufgetreten. Bitte versuchen Sie es erneut.',
			'resource_errors.invalid_repository' => ({required Object label}) => 'Ungültige Repository-Angabe: ${label}.',
			'resource_errors.invalid_limit' => 'Ungültige Ergebnisbegrenzung.',
			'resource_errors.invalid_page' => 'Ungültiger Seitenbereich.',
			'resource_errors.record_missing' => 'Der angeforderte Datensatz wurde nicht gefunden.',
			'resource_errors.invalid_link_duration' => 'Ungültige Dateilinkdauer.',
			'resource_errors.course_file_unavailable' => 'Diese Kursdatei ist nicht verfügbar.',
			'resource_errors.upload_failed' => 'Der Datei-Upload konnte nicht abgeschlossen werden.',
			'resource_errors.unknown_name' => 'Unbekannt',
			'resource_errors.identifier_table' => 'Tabelle',
			'resource_errors.identifier_filter_column' => 'Filterspalte',
			'resource_errors.identifier_order_column' => 'Sortierspalte',
			'resource_errors.identifier_storage_bucket' => 'Speicher-Bucket',
			'registration_failures.registrationClosed' => 'Die Anmeldung ist geschlossen.',
			'registration_failures.priorityWindowNotOpen' => 'Die bevorzugte Anmeldung hat noch nicht begonnen.',
			'registration_failures.prerequisiteMissing' => 'Eine erforderliche Voraussetzung ist nicht erfüllt.',
			'registration_failures.belowMinimumCredits' => 'Die gewählten Leistungspunkte liegen unter der zulässigen Untergrenze.',
			'registration_failures.belowPolicyMinimum' => ({required Object credits}) => 'Wählen Sie mindestens ${credits} Leistungspunkte.',
			'registration_failures.abovePolicyMaximum' => ({required Object credits}) => 'Wählen Sie höchstens ${credits} Leistungspunkte.',
			'registration_failures.aboveMaximumCredits' => 'Die ausgewählten Kurse überschreiten Ihr Kreditlimit.',
			'registration_failures.sectionFull' => 'In diesem Abschnitt sind keine Plätze mehr frei.',
			'registration_failures.groupMismatch' => 'Die ausgewählte Hauptgruppe ist nicht mehr verfügbar.',
			'registration_failures.sectionMismatch' => 'Der ausgewählte Abschnitt ist nicht mehr verfügbar.',
			'registration_failures.scheduleConflict' => 'Der veröffentlichte Stundenplan enthält einen Konflikt. Wenden Sie sich an das Studienbüro.',
			'registration_failures.alreadyRegistered' => 'Ihre Anmeldung für dieses Semester ist bereits abgeschlossen.',
			'registration_failures.courseUnavailable' => 'Ein oder mehrere ausgewählte Kurse sind nicht verfügbar.',
			'registration_failures.unauthorized' => 'Bitte melden Sie sich erneut an, um fortzufahren.',
			'registration_failures.forbidden' => 'Sie haben keine Berechtigung, die Anmeldung abzuschließen.',
			'registration_failures.conflict' => 'Die Anmeldung wurde geändert. Aktualisieren und überprüfen Sie Ihre Auswahl.',
			'registration_failures.network' => 'Prüfen Sie Ihre Verbindung und versuchen Sie es erneut.',
			'registration_failures.unknown' => 'Die Anmeldung konnte nicht abgeschlossen werden. Versuchen Sie es erneut.',
			'access.permission_requests' => 'Berechtigungsanträge',
			'access.permission_requests_empty' => 'Sie haben keine Berechtigungsanträge.',
			'access.permission_request_draft' => 'Entwurf',
			'access.permission_request_submitted' => 'Eingereicht',
			'access.permission_request_withdrawn' => 'Zurückgezogen',
			'access.permission_request_expired' => 'Abgelaufen',
			'access.role_parent_add_for' => ({required Object role}) => '${role} als übergeordnete Rolle hinzufügen',
			'access.role_parent_remove_for' => ({required Object role}) => '${role} als übergeordnete Rolle entfernen',
			'access.role_hierarchy' => 'Rollenvererbung',
			'access.role_parent_empty' => 'Keine geeigneten übergeordneten Rollen in diesem Bereich.',
			'access.role_parent_inherited' => 'Geerbt',
			'access.role_parent_add' => 'Übergeordnete Rolle hinzufügen',
			'access.role_parent_remove' => 'Übergeordnete Rolle entfernen',
			'access.role_catalog' => 'Rollenkatalog',
			'access.role_catalog_empty' => 'In diesem Bereich sind keine Rollen definiert.',
			'access.role_catalog_next' => 'Nächste Seite',
			'access.role_catalog_previous' => 'Vorherige Seite',
			'access.role_catalog_active' => 'Aktiv',
			'access.role_catalog_inactive' => 'Inaktiv',
			'access.transfer_title' => 'Übertragung der Plattforminhaberschaft',
			'access.transfer_request' => 'Übertragung anfordern',
			'access.transfer_accept' => 'Inhaberschaft übernehmen',
			'access.transfer_cancel' => 'Übertragung abbrechen',
			'access.transfer_request_description' => 'Gib die bestätigte Kontokennung des Empfängers ein. Der Empfänger muss den Antrag nach Bestätigung mit dem Authenticator annehmen.',
			'access.transfer_accept_description' => 'Mit der Annahme wirst du Systemeigentümer. Die Plattformberechtigung des bisherigen Eigentümers endet.',
			'access.transfer_cancel_description' => 'Der Empfänger kann diesen Antrag anschließend nicht mehr annehmen.',
			'access.transfer_account_id' => 'Kontokennung des Empfängers',
			'access.transfer_account_invalid' => 'Gib eine gültige Kennung für ein anderes Konto ein.',
			'access.transfer_incoming' => 'Eingehende Übertragung',
			'access.transfer_outgoing' => 'Ausgehende Übertragung',
			'access.transfer_pending' => 'Antwort des Empfängers ausstehend',
			'access.transfer_accepted' => 'Angenommen',
			'access.transfer_cancelled' => 'Abgebrochen',
			'access.transfer_expired' => 'Abgelaufen',
			'access.transfer_deadline' => ({required Object date}) => 'Läuft am ${date} ab',
			'access.verify_authenticator' => 'Authenticator bestätigen',
			'access.authenticator' => 'Authenticator',
			'access.authenticator_code' => 'Authenticator-Code',
			'access.no_verified_authenticator' => 'Für dieses Konto ist kein bestätigter Authenticator verfügbar.',
			'access.authenticator_failed' => 'Bestätigung fehlgeschlagen. Versuche einen neuen Code.',
			'access.create_role' => 'Rolle erstellen',
			'access.create_role_inactive_description' => 'Neue Rollen bleiben inaktiv, bis sie separat genehmigt und zugewiesen wurden.',
			'access.technical_authority' => 'Technische Berechtigung',
			'access.academic_authority' => 'Akademische Berechtigung',
			'access.role_domain' => 'Berechtigungsbereich',
			'access.role_code' => 'Rollenkennung',
			'access.role_code_invalid' => 'Verwende 2–63 Kleinbuchstaben, Ziffern oder Unterstriche und beginne mit einem Buchstaben. Wähle einen anderen Namen als system_owner.',
			'access.role_created' => 'Die inaktive Rolle wurde erstellt.',
			'access.role_step_up_required' => 'Zum Erstellen von Rollen ist eine kürzlich per Authenticator bestätigte Sitzung erforderlich.',
			'access.platform_authority' => 'Plattformberechtigung',
			'access.system_owner' => 'Systemeigentümer',
			'access.reviewer_requests' => 'Bewerbungen als Prüfer',
			'access.no_reviewer_requests' => 'Sie haben keine Bewerbungen als Prüfer.',
			'access.reviewer_request_pending' => 'Zur Prüfung eingereicht',
			'access.reviewer_request_withdrawn' => 'Zurückgezogen',
			'access.withdraw_title' => 'Bewerbung zurückziehen',
			'access.withdraw_confirmation' => 'Möchten Sie diese Bewerbung zurückziehen?',
			'access.withdraw_failed' => 'Die Bewerbung konnte nicht zurückgezogen werden. Versuchen Sie es erneut.',
			'access.previous_requests' => 'Vorherige Bewerbungen',
			'access.next_requests' => 'Weitere Bewerbungen',
			'access.title' => 'Mein Zugriff',
			'access.subtitle' => 'Ihre aktuellen Kontorollen und Berechtigungsschlüssel.',
			'access.roles_title' => 'Kontorollen',
			'access.permissions_title' => 'Aktuelle Berechtigungsschlüssel',
			'access.scope_title' => 'So funktioniert der Zugriff',
			'access.scope_description' => 'Kontorollen und Berechtigungsschlüssel garantieren keinen Zugriff auf jeden Datensatz. Der Server prüft jede Aktion und ihren Geltungsbereich. Formelle akademische Befugnisse erfordern gesondert geprüfte institutionelle Nachweise.',
			'access.no_permissions' => 'Für dieses Konto wurden keine Berechtigungsschlüssel zurückgegeben.',
			'access.unavailable_title' => 'Kontozugriff ist nicht verfügbar',
			'access.unavailable_description' => 'Ihre Kontoinformationen müssen vollständig geladen sein und die aktuellen Zugriffsprüfungen bestehen.',
			'academic_projects.workspace' => 'Akademische Projekte',
			'academic_projects.new_project' => 'Neues Projekt',
			'academic_projects.edit_project' => 'Entwurf bearbeiten',
			'academic_projects.available' => 'Verfügbare Projekte',
			'academic_projects.myTeams' => 'Meine Teams',
			'academic_projects.invitations' => 'Einladungen',
			'academic_projects.manage' => 'Projekte verwalten',
			'academic_projects.search' => 'Projekt oder Kurs suchen',
			'academic_projects.project_kind' => 'Projektart',
			'academic_projects.all_types' => 'Alle Arten',
			'academic_projects.kind_course' => 'Kursprojekt',
			'academic_projects.kind_specialization' => 'Fachrichtungsprojekt',
			'academic_projects.kind_graduation' => 'Abschlussprojekt',
			'academic_projects.kind_general' => 'Allgemeines Projekt',
			'academic_projects.study_level' => 'Studienstufe',
			'academic_projects.team_size' => 'Teamgröße',
			'academic_projects.same_section' => 'Gleiche Gruppe und Sektion',
			'academic_projects.same_group' => 'Gleiche Gruppe',
			'academic_projects.same_specialization' => 'Gleiche Fachrichtung',
			'academic_projects.same_college' => 'Gleiche Fakultät',
			'academic_projects.team_scope' => 'Teamzulassung',
			'academic_projects.team_rules' => 'Teamregeln',
			'academic_projects.min_members' => 'Mindestmitglieder',
			'academic_projects.max_members' => 'Höchstmitglieder',
			'academic_projects.team_deadline' => 'Frist zur Teambildung',
			'academic_projects.submission_deadline' => 'Abgabefrist',
			'academic_projects.opens_at' => 'Öffnet am',
			'academic_projects.deadlines' => 'Termine und Fristen',
			'academic_projects.no_term' => 'Kein aktives Semester eingerichtet.',
			'academic_projects.no_projects' => 'Keine Projekte verfügbar.',
			'academic_projects.no_teams' => 'Noch keine Teams.',
			'academic_projects.no_invitations' => 'Noch keine Einladungen.',
			'academic_projects.refresh' => 'Aktualisieren',
			'academic_projects.expires' => 'Läuft ab',
			'academic_projects.accept' => 'Annehmen',
			'academic_projects.decline' => 'Ablehnen',
			'academic_projects.title_en' => 'Englischer Titel',
			'academic_projects.title_ar' => 'Arabischer Titel',
			'academic_projects.description' => 'Beschreibung',
			'academic_projects.academic_scope' => 'Akademischer Geltungsbereich',
			'academic_projects.course' => 'Kurs',
			'academic_projects.department' => 'Fachbereich',
			'academic_projects.program' => 'Studiengang',
			'academic_projects.all_programs' => 'Alle berechtigten Studiengänge',
			'academic_projects.requirements' => 'Anforderungen und Anweisungen',
			'academic_projects.deliverables' => 'Abgabeleistungen',
			'academic_projects.deliverable_title' => 'Name der Abgabeleistung',
			'academic_projects.deliverable_type' => 'Abgabeart',
			'academic_projects.type_text' => 'Text',
			'academic_projects.type_link' => 'HTTPS-Link',
			'academic_projects.type_file' => 'Datei',
			'academic_projects.required_field' => 'Erforderlich',
			'academic_projects.optional' => 'Optional',
			'academic_projects.add_deliverable' => 'Abgabeleistung hinzufügen',
			'academic_projects.remove' => 'Entfernen',
			'academic_projects.rubric' => 'Bewertungsraster',
			'academic_projects.criterion' => 'Kriterium',
			'academic_projects.points' => 'Maximalpunkte',
			'academic_projects.add_criterion' => 'Kriterium hinzufügen',
			'academic_projects.invalid_configuration' => 'Geltungsbereich, Teamgröße, Punkte und Fristen prüfen.',
			'academic_projects.save_draft' => 'Entwurf speichern',
			'academic_projects.project_details' => 'Projektdetails',
			'academic_projects.publish' => 'Projekt veröffentlichen',
			'academic_projects.close_project' => 'Projekt schließen',
			'academic_projects.cancel_project' => 'Projekt abbrechen',
			'academic_projects.confirm_action' => 'Bestätigen Sie diese Aktion.',
			'academic_projects.none' => 'Keine',
			'academic_projects.create_team' => 'Team erstellen',
			'academic_projects.create_team_help' => 'Team erstellen und berechtigte Studierende per Matrikelnummer einladen.',
			'academic_projects.team_registration_closed' => 'Teambildung geschlossen.',
			'academic_projects.team_name' => 'Teamname',
			'academic_projects.minimum_met' => 'Mindestgröße erreicht.',
			'academic_projects.minimum_not_met' => 'Weitere bestätigte Mitglieder erforderlich.',
			'academic_projects.leader' => 'Teamleitung',
			'academic_projects.transfer_leader' => 'Leitung übertragen',
			'academic_projects.remove_member' => 'Mitglied entfernen',
			'academic_projects.invite_help' => 'Genaue Matrikelnummern durch Kommas oder Zeilenumbrüche trennen. Einladungen reservieren keine Plätze.',
			'academic_projects.student_numbers' => 'Matrikelnummern',
			'academic_projects.send_invites' => 'Einladungen senden',
			'academic_projects.invalid_student_numbers' => '1–20 Matrikelnummern eingeben.',
			'academic_projects.team_full' => 'Das Team ist voll.',
			'academic_projects.lock' => 'Team bestätigen und sperren',
			'academic_projects.disband' => 'Team auflösen',
			'academic_projects.leave' => 'Team verlassen',
			'academic_projects.revoke_invite' => 'Einladung widerrufen',
			'academic_projects.teams' => 'Teams',
			'academic_projects.submissions' => 'Abgaben',
			'academic_projects.no_submissions' => 'Noch keine Abgaben.',
			'academic_projects.submit' => 'Projekt abgeben',
			'academic_projects.submit_revision' => 'Neue Version abgeben',
			'academic_projects.version' => 'Version',
			'academic_projects.grade' => 'Bewertung',
			'academic_projects.review' => 'Abgabe bewerten',
			'academic_projects.feedback' => 'Feedback',
			'academic_projects.invalid_score' => 'Punktzahl im zulässigen Bereich eingeben.',
			'academic_projects.https_required' => 'Gültigen HTTPS-Link eingeben.',
			'academic_projects.file_not_available' => 'Erforderliche Datei-Uploads sind noch nicht verfügbar. Betreuung kontaktieren.',
			'academic_projects.status_draft' => 'Entwurf',
			'academic_projects.status_published' => 'Veröffentlicht',
			'academic_projects.status_closed' => 'Geschlossen',
			'academic_projects.status_cancelled' => 'Abgebrochen',
			'academic_projects.status_forming' => 'In Bildung',
			'academic_projects.status_locked' => 'Bestätigt',
			'academic_projects.status_submitted' => 'Abgegeben',
			'academic_projects.status_disbanded' => 'Aufgelöst',
			'academic_projects.status_pending' => 'Ausstehend',
			'academic_projects.status_accepted' => 'Angenommen',
			'academic_projects.status_declined' => 'Abgelehnt',
			'academic_projects.status_revoked' => 'Widerrufen oder nicht mehr berechtigt',
			'academic_projects.status_expired' => 'Abgelaufen',
			'academic_projects.status_unavailable' => 'Studierende Person nicht verfügbar oder nicht berechtigt',
			'academic_projects.status_rate_limited' => 'Einladungslimit erreicht',
			'registration_receipt.request_submitted' => 'Registrierungsantrag eingereicht',
			'registration_receipt.checking_request' => 'Antrag wird geprüft. Nicht erneut einreichen.',
			'registration_receipt.schedule_confirmed' => 'Stundenplan bestätigt',
			'registration_receipt.schedule_waiting_payment' => 'Die Stundenplanauswahl wartet auf die Rechnungszahlung.',
			'registration_receipt.schedule_payment_review' => 'Stundenplan bleibt bis zur Zahlungsprüfung gesperrt.',
			'registration_receipt.schedule_finalization' => 'Zahlung eingegangen; endgültige Stundenplanbestätigung ausstehend.',
			'registration_receipt.schedule_hold_expired' => 'Stundenplanreservierung abgelaufen; Antrag bleibt gesperrt.',
			'registration_receipt.course_selection' => 'Kursauswahl',
			'registration_receipt.selection_locked' => 'Eingereichte Auswahl ist für dieses Semester gesperrt.',
			'registration_receipt.timetable_selection' => 'Stundenplanauswahl',
			'registration_receipt.hold_help' => 'Wenden Sie sich zur Klärung der Rechnung und des Antrags an die Studienverwaltung.',
			'registration_receipt.view_invoice' => 'Rechnung ansehen',
			'registration_receipt.check_status' => 'Registrierungsstatus prüfen',
			'registration_receipt.request_details' => 'Details des eingereichten Antrags',
			'registration_receipt.credit_price' => 'Preis pro Leistungspunkt',
			'registration_receipt.submitted_at' => 'Eingereicht am',
			'registration_receipt.hold_expires' => 'Reservierung läuft ab',
			'registration_receipt.submitted_courses' => 'Eingereichte Kurse',
			_ => null,
		};
	}
}
