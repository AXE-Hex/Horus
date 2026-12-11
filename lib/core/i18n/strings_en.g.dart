///
/// Generated file. Do not edit.
///
// coverage:ignore-file
// ignore_for_file: type=lint, unused_import
// dart format off

part of 'strings.g.dart';

// Path: <root>
typedef TranslationsEn = Translations; // ignore: unused_element
class Translations with BaseTranslations<AppLocale, Translations> {
	/// Returns the current translations of the given [context].
	///
	/// Usage:
	/// final t = Translations.of(context);
	static Translations of(BuildContext context) => InheritedLocaleData.of<AppLocale, Translations>(context).translations;

	/// You can call this constructor and build your own translation instance of this locale.
	/// Constructing via the enum [AppLocale.build] is preferred.
	Translations({Map<String, Node>? overrides, PluralResolver? cardinalResolver, PluralResolver? ordinalResolver, TranslationMetadata<AppLocale, Translations>? meta})
		: assert(overrides == null, 'Set "translation_overrides: true" in order to enable this feature.'),
		  $meta = meta ?? TranslationMetadata(
		    locale: AppLocale.en,
		    overrides: overrides ?? {},
		    cardinalResolver: cardinalResolver,
		    ordinalResolver: ordinalResolver,
		  ) {
		$meta.setFlatMapFunction(_flatMapFunction);
	}

	/// Metadata for the translations of <en>.
	@override final TranslationMetadata<AppLocale, Translations> $meta;

	/// Access flat map
	dynamic operator[](String key) => $meta.getTranslation(key);

	late final Translations _root = this; // ignore: unused_field

	Translations $copyWith({TranslationMetadata<AppLocale, Translations>? meta}) => Translations(meta: meta ?? this.$meta);

	// Translations
	late final TranslationsRegistrationGroupEditorEn registration_group_editor = TranslationsRegistrationGroupEditorEn.internal(_root);
	late final TranslationsCommonEn common = TranslationsCommonEn.internal(_root);
	late final TranslationsNavigationEn navigation = TranslationsNavigationEn.internal(_root);
	late final TranslationsWelcomeEn welcome = TranslationsWelcomeEn.internal(_root);
	late final TranslationsOnboardingEn onboarding = TranslationsOnboardingEn.internal(_root);
	late final TranslationsAuthEn auth = TranslationsAuthEn.internal(_root);
	late final TranslationsHomeEn home = TranslationsHomeEn.internal(_root);
	late final TranslationsFeedEn feed = TranslationsFeedEn.internal(_root);
	late final TranslationsSettingsEn settings = TranslationsSettingsEn.internal(_root);
	late final TranslationsCollegesEn colleges = TranslationsCollegesEn.internal(_root);
	late final TranslationsTranscriptEn transcript = TranslationsTranscriptEn.internal(_root);
	late final TranslationsAcademicProgressEn academic_progress = TranslationsAcademicProgressEn.internal(_root);
	late final TranslationsGradesEn grades = TranslationsGradesEn.internal(_root);
	late final TranslationsSubjectResultsEn subject_results = TranslationsSubjectResultsEn.internal(_root);
	late final TranslationsActionPlanEn action_plan = TranslationsActionPlanEn.internal(_root);
	late final TranslationsCoursesEn courses = TranslationsCoursesEn.internal(_root);
	late final TranslationsCourseWorkspaceEn course_workspace = TranslationsCourseWorkspaceEn.internal(_root);
	late final TranslationsScheduleEn schedule = TranslationsScheduleEn.internal(_root);
	late final TranslationsExamScheduleEn exam_schedule = TranslationsExamScheduleEn.internal(_root);
	late final TranslationsAttendanceEn attendance = TranslationsAttendanceEn.internal(_root);
	late final TranslationsRegistrationEn registration = TranslationsRegistrationEn.internal(_root);
	late final TranslationsPaymentEn payment = TranslationsPaymentEn.internal(_root);
	late final TranslationsInvoicesEn invoices = TranslationsInvoicesEn.internal(_root);
	late final TranslationsNotificationsEn notifications = TranslationsNotificationsEn.internal(_root);
	late final TranslationsSupportEn support = TranslationsSupportEn.internal(_root);
	late final TranslationsSecurityEn security = TranslationsSecurityEn.internal(_root);
	late final TranslationsTutorialsEn tutorials = TranslationsTutorialsEn.internal(_root);
	late final TranslationsForumsEn forums = TranslationsForumsEn.internal(_root);
	late final TranslationsStaffRatingsEn staff_ratings = TranslationsStaffRatingsEn.internal(_root);
	late final TranslationsProfessorEn professor = TranslationsProfessorEn.internal(_root);
	late final TranslationsRolesEn roles = TranslationsRolesEn.internal(_root);
	late final TranslationsAcademicEn academic = TranslationsAcademicEn.internal(_root);
	late final TranslationsEnrollmentEn enrollment = TranslationsEnrollmentEn.internal(_root);
	late final TranslationsSharedEn shared = TranslationsSharedEn.internal(_root);
	late final TranslationsStudentsEn students = TranslationsStudentsEn.internal(_root);
	late final TranslationsExtractedEn extracted = TranslationsExtractedEn.internal(_root);
	late final TranslationsMessagingEn messaging = TranslationsMessagingEn.internal(_root);
	late final TranslationsGlassUiEn glass_ui = TranslationsGlassUiEn.internal(_root);
	late final TranslationsUiEn ui = TranslationsUiEn.internal(_root);
	late final TranslationsReferenceCopyEn reference_copy = TranslationsReferenceCopyEn.internal(_root);
	late final TranslationsAcademicCatalogEn academic_catalog = TranslationsAcademicCatalogEn.internal(_root);
	late final TranslationsResourceErrorsEn resource_errors = TranslationsResourceErrorsEn.internal(_root);
	late final TranslationsRegistrationFailuresEn registration_failures = TranslationsRegistrationFailuresEn.internal(_root);
	late final TranslationsAccessEn access = TranslationsAccessEn.internal(_root);
	late final TranslationsAcademicProjectsEn academic_projects = TranslationsAcademicProjectsEn.internal(_root);
	late final TranslationsRegistrationReceiptEn registration_receipt = TranslationsRegistrationReceiptEn.internal(_root);
}

// Path: registration_group_editor
class TranslationsRegistrationGroupEditorEn {
	TranslationsRegistrationGroupEditorEn.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Edit seat allocations'
	String get edit_allocations => 'Edit seat allocations';

	/// en: 'Save these seat allocations?'
	String get confirm_allocations => 'Save these seat allocations?';

	/// en: 'Seat allocations saved.'
	String get allocations_saved => 'Seat allocations saved.';

	/// en: 'A capacity is below the number of occupied or reserved seats.'
	String get capacity_below_occupancy => 'A capacity is below the number of occupied or reserved seats.';

	/// en: 'The seat allocations could not be saved.'
	String get allocations_unavailable => 'The seat allocations could not be saved.';

	/// en: 'Set each section’s capacity. Keep the group and sections separate.'
	String get edit_seats_help => 'Set each section’s capacity. Keep the group and sections separate.';

	/// en: 'Section ${number}'
	String section({required Object number}) => 'Section ${number}';

	/// en: 'Remove section ${number}'
	String remove_section({required Object number}) => 'Remove section ${number}';

	/// en: 'Section name'
	String get section_name => 'Section name';

	/// en: 'Section capacity'
	String get section_capacity => 'Section capacity';

	/// en: 'Sections'
	String get sections => 'Sections';

	/// en: 'Add the sections for this group and allocate all available seats.'
	String get section_help => 'Add the sections for this group and allocate all available seats.';

	/// en: 'Add section'
	String get add_section => 'Add section';

	/// en: 'Split evenly'
	String get split_evenly => 'Split evenly';

	/// en: 'Seats allocated: ${allocated} of ${total}'
	String allocation({required Object allocated, required Object total}) => 'Seats allocated: ${allocated} of ${total}';

	/// en: 'Create this group with the displayed sections and capacities?'
	String get confirm => 'Create this group with the displayed sections and capacities?';

	/// en: 'Main group created.'
	String get created => 'Main group created.';

	/// en: 'Enter a group name from 1 to 100 characters.'
	String get issue_groupName => 'Enter a group name from 1 to 100 characters.';

	/// en: 'Enter a positive whole number for group capacity.'
	String get issue_groupCapacity => 'Enter a positive whole number for group capacity.';

	/// en: 'Add between 1 and 20 sections.'
	String get issue_sectionCount => 'Add between 1 and 20 sections.';

	/// en: 'Enter a name from 1 to 100 characters for each section.'
	String get issue_sectionName => 'Enter a name from 1 to 100 characters for each section.';

	/// en: 'Each section needs a unique name.'
	String get issue_duplicateSection => 'Each section needs a unique name.';

	/// en: 'Enter a positive whole number for each section capacity.'
	String get issue_sectionCapacity => 'Enter a positive whole number for each section capacity.';

	/// en: 'The section capacities must add up to the group capacity.'
	String get issue_capacityTotal => 'The section capacities must add up to the group capacity.';
}

// Path: common
class TranslationsCommonEn {
	TranslationsCommonEn.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Close'
	String get close => 'Close';

	/// en: 'Cancel'
	String get cancel => 'Cancel';

	/// en: 'Confirm'
	String get confirm => 'Confirm';

	/// en: 'Save'
	String get save => 'Save';

	/// en: 'Back'
	String get back => 'Back';
}

// Path: navigation
class TranslationsNavigationEn {
	TranslationsNavigationEn.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'More'
	String get more => 'More';

	/// en: 'University'
	String get university => 'University';

	/// en: 'Feed'
	String get feed => 'Feed';

	/// en: 'Messages'
	String get messages => 'Messages';

	/// en: 'Courses'
	String get courses => 'Courses';

	/// en: 'Academic'
	String get university_academic => 'Academic';

	/// en: 'Services'
	String get university_services => 'Services';

	/// en: 'Operations'
	String get university_operations => 'Operations';

	/// en: 'Identity'
	String get profile_identity => 'Identity';

	/// en: 'Settings'
	String get profile_settings => 'Settings';

	/// en: 'Security'
	String get profile_security => 'Security';

	/// en: 'Help'
	String get profile_help => 'Help';

	/// en: 'Profile'
	String get view_profile => 'Profile';

	/// en: 'Digital ID'
	String get digital_id => 'Digital ID';

	/// en: 'Active sessions'
	String get active_sessions => 'Active sessions';

	/// en: 'About'
	String get about => 'About';

	/// en: 'Primary navigation'
	String get app_navigation => 'Primary navigation';

	/// en: 'This area is not available for your current access.'
	String get destination_unavailable => 'This area is not available for your current access.';

	/// en: 'Academic advisor assignments'
	String get advisor_assignments => 'Academic advisor assignments';

	/// en: 'Academic records'
	String get university_academic_records => 'Academic records';

	/// en: 'Finance'
	String get university_finance => 'Finance';

	/// en: 'Colleges and departments'
	String get university_directory => 'Colleges and departments';

	/// en: 'Timetable editor'
	String get university_scheduling => _root.academic.schedule_builder;

	/// en: 'Dashboard'
	String get workspace => 'Dashboard';

	/// en: 'Your university, organized around you.'
	String get workspaceIntro => 'Your university, organized around you.';

	/// en: 'Choose a workspace. Services reflect your actual permissions.'
	String get workspaceHint => 'Choose a workspace. Services reflect your actual permissions.';

	/// en: 'Student workspace'
	String get studentSpace => 'Student workspace';

	/// en: 'Teaching workspace'
	String get teachingSpace => 'Teaching workspace';

	/// en: 'Academic advising'
	String get advisingSpace => 'Academic advising';

	/// en: 'Academic administration'
	String get administrationSpace => 'Academic administration';

	/// en: 'Academic registration'
	String get registrationSpace => 'Academic registration';

	/// en: 'Account'
	String get account => 'Account';

	/// en: 'Expand navigation'
	String get expand => 'Expand navigation';

	/// en: 'Collapse navigation'
	String get collapse => 'Collapse navigation';

	/// en: 'Go to a page'
	String get quickSearch => 'Go to a page';

	/// en: 'Find a page or service…'
	String get searchHint => 'Find a page or service…';

	/// en: 'A clearer place to connect.'
	String get communicationIntro => 'A clearer place to connect.';

	/// en: 'Explore the discussions and forums available to your account.'
	String get communicationHint => 'Explore the discussions and forums available to your account.';

	/// en: 'University forums'
	String get forums => 'University forums';

	/// en: 'Browse forums'
	String get openForums => 'Browse forums';

	/// en: 'Overview'
	String get overview => 'Overview';

	/// en: 'Available services'
	String get yourServices => 'Available services';

	/// en: 'Primary navigation'
	String get navigation => 'Primary navigation';

	/// en: 'A new day. New possibilities.'
	String get homeIntro => 'A new day. New possibilities.';

	/// en: 'Follow your university community and the updates that matter.'
	String get homeHint => 'Follow your university community and the updates that matter.';

	/// en: 'No services are available for this account yet.'
	String get noServices => 'No services are available for this account yet.';

	/// en: 'Back to section'
	String get backToSection => 'Back to section';

	/// en: 'Appearance and language'
	String get appearance => 'Appearance and language';

	/// en: 'College dean'
	String get dean => 'College dean';

	/// en: 'Department heads'
	String get departmentHeads => 'Department heads';

	/// en: 'Expand Dashboard'
	String get expandDashboard => 'Expand Dashboard';

	/// en: 'Collapse Dashboard'
	String get collapseDashboard => 'Collapse Dashboard';
}

// Path: welcome
class TranslationsWelcomeEn {
	TranslationsWelcomeEn.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Welcome To Horus'
	String get title => 'Welcome To Horus';

	/// en: 'Light up your world with meaningful connections.'
	String get subtitle => 'Light up your world with meaningful connections.';

	/// en: 'Get Started'
	String get get_started => 'Get Started';

	/// en: 'I already have an account'
	String get have_account => 'I already have an account';

	/// en: 'Horus Portal'
	String get student_portal => 'Horus Portal';

	/// en: 'Welcome to the Smart University'
	String get welcome_to_the_smart_universit => 'Welcome to the Smart University';

	/// en: 'I already have an account'
	String get i_already_have_an_account => 'I already have an account';
}

// Path: onboarding
class TranslationsOnboardingEn {
	TranslationsOnboardingEn.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Onboarding'
	String get title => 'Onboarding';

	late final TranslationsOnboardingLanguageEn language = TranslationsOnboardingLanguageEn.internal(_root);

	/// en: 'Choose Your Language'
	String get choose_language => 'Choose Your Language';

	/// en: 'You can change this later in Settings'
	String get you_can_change_this_later_in_s => 'You can change this later in Settings';

	/// en: 'Choose Your App Style'
	String get choose_app_style => 'Choose Your App Style';

	/// en: 'You can switch styles later in Settings'
	String get you_can_switch_styles_later_in => 'You can switch styles later in Settings';

	/// en: 'Choose Your Theme'
	String get choose_app_theme => 'Choose Your Theme';

	/// en: 'Select the lighting that suits you best'
	String get select_the_lighting_that_suits => 'Select the lighting that suits you best';

	/// en: 'Classic'
	String get classic_solid => 'Classic';

	/// en: 'High-performance flat solid colors'
	String get high_performance_flat_solid_co => 'High-performance flat solid colors';

	/// en: 'Modern Glass'
	String get modern_glass => 'Modern Glass';

	/// en: 'Premium frosted glass blur effect'
	String get premium_frosted_glass_blur_eff => 'Premium frosted glass blur effect';

	/// en: 'Almost there! Just one more step.'
	String get almost_there_just_one_more_ste => 'Almost there! Just one more step.';

	/// en: 'Recommended'
	String get recommended => 'Recommended';

	/// en: 'Light Mode'
	String get light_mode => 'Light Mode';

	/// en: 'Dark Mode'
	String get dark_mode => 'Dark Mode';

	late final TranslationsOnboardingFacultiesDirectoryEn faculties_directory = TranslationsOnboardingFacultiesDirectoryEn.internal(_root);
	late final TranslationsOnboardingStyleEn style = TranslationsOnboardingStyleEn.internal(_root);
	late final TranslationsOnboardingThemeEn theme = TranslationsOnboardingThemeEn.internal(_root);
}

// Path: auth
class TranslationsAuthEn {
	TranslationsAuthEn.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations
	late final TranslationsAuthSplashEn splash = TranslationsAuthSplashEn.internal(_root);
	late final TranslationsAuthGuestRegistrationEn guest_registration = TranslationsAuthGuestRegistrationEn.internal(_root);
	late final TranslationsAuthAccessPendingEn access_pending = TranslationsAuthAccessPendingEn.internal(_root);
	late final TranslationsAuthLoginEn login = TranslationsAuthLoginEn.internal(_root);
	late final TranslationsAuthForgotPasswordEn forgot_password = TranslationsAuthForgotPasswordEn.internal(_root);

	/// en: 'Back'
	String get back => 'Back';

	/// en: 'Choose Account Recovery Method'
	String get choose_account_recovery_method => 'Choose Account Recovery Method';

	late final TranslationsAuthPasswordPolicyEn password_policy = TranslationsAuthPasswordPolicyEn.internal(_root);
	late final TranslationsAuthRecoveryEn recovery = TranslationsAuthRecoveryEn.internal(_root);
	late final TranslationsAuthExperienceEn experience = TranslationsAuthExperienceEn.internal(_root);
}

// Path: home
class TranslationsHomeEn {
	TranslationsHomeEn.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations
	late final TranslationsHomeTabsEn tabs = TranslationsHomeTabsEn.internal(_root);

	/// en: 'Home'
	String get home => 'Home';

	/// en: 'Colleges'
	String get colleges => 'Colleges';

	/// en: 'Student'
	String get student => 'Student';

	/// en: 'Professor'
	String get prof => 'Professor';

	/// en: 'Faculty Portal'
	String get faculty_portal => 'Faculty Portal';

	/// en: 'Student Portal'
	String get student_portal => 'Student Portal';

	/// en: 'Text'
	String get post_text => 'Text';

	/// en: 'Image'
	String get post_image => 'Image';

	/// en: 'Announcement'
	String get post_announcement => 'Announcement';
}

// Path: feed
class TranslationsFeedEn {
	TranslationsFeedEn.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'likes'
	String get likes => 'likes';

	/// en: 'This is a sample caption for post'
	String get caption_sample => 'This is a sample caption for post';

	/// en: 'hours ago'
	String get hours_ago => 'hours ago';

	/// en: 'Feed'
	String get title => 'Feed';

	/// en: 'Latest updates'
	String get latestUpdates => 'Latest updates';

	/// en: 'Post search is not available yet'
	String get searchUnavailable => 'Post search is not available yet';

	/// en: 'Feed filters are not available yet'
	String get filterUnavailable => 'Feed filters are not available yet';

	/// en: 'Create post'
	String get createPost => 'Create post';

	/// en: 'Add images'
	String get addImage => 'Add images';

	/// en: 'Add video'
	String get addVideo => 'Add video';

	/// en: 'No posts yet'
	String get emptyTitle => 'No posts yet';

	/// en: 'Be the first to share something with your university community.'
	String get emptyMessage => 'Be the first to share something with your university community.';

	/// en: 'Official announcement'
	String get officialAnnouncement => 'Official announcement';

	/// en: 'User'
	String get userFallback => 'User';

	/// en: 'College'
	String get collegeFallback => 'College';

	/// en: 'See more'
	String get showMore => 'See more';

	/// en: 'Show less'
	String get showLess => 'Show less';

	/// en: 'Like'
	String get like => 'Like';

	/// en: 'Comment'
	String get comment => 'Comment';

	/// en: 'comments'
	String get comments => 'comments';

	/// en: 'Comments: $count'
	String commentCount({required Object count}) => 'Comments: ${count}';

	/// en: 'Sharing is not available yet'
	String get shareUnavailable => 'Sharing is not available yet';

	/// en: 'Post options are not available for this post.'
	String get nonAuthorOptionsUnavailable => 'Post options are not available for this post.';

	/// en: 'Share'
	String get share => 'Share';

	/// en: 'Media unavailable'
	String get mediaUnavailable => 'Media unavailable';

	/// en: 'Open media'
	String get openMedia => 'Open media';

	/// en: 'Delete post?'
	String get deletePostTitle => 'Delete post?';

	/// en: 'Are you sure you want to delete this post?'
	String get deletePostConfirmation => 'Are you sure you want to delete this post?';

	/// en: 'Comments'
	String get commentsTitle => 'Comments';

	/// en: 'No comments yet'
	String get noComments => 'No comments yet';

	/// en: 'Be the first to comment.'
	String get firstComment => 'Be the first to comment.';

	/// en: 'Add a comment'
	String get addComment => 'Add a comment';

	/// en: 'Send comment'
	String get submitComment => 'Send comment';

	/// en: 'Share an update with your university community…'
	String get shareThoughts => 'Share an update with your university community…';

	/// en: 'Rector'
	String get roleRector => 'Rector';

	/// en: 'Dean'
	String get roleDean => 'Dean';

	/// en: 'Professor'
	String get roleProfessor => 'Professor';

	/// en: 'Teaching assistant'
	String get roleTa => 'Teaching assistant';

	/// en: 'Student'
	String get roleStudent => 'Student';

	/// en: 'Posting as an official announcement'
	String get postingAsAnnouncement => 'Posting as an official announcement';

	/// en: 'Public'
	String get publicAudience => 'Public';

	/// en: 'As college'
	String get asCollege => 'As college';

	/// en: 'Mention'
	String get mention => 'Mention';

	/// en: 'Choose a college'
	String get chooseCollege => 'Choose a college';

	/// en: 'Department'
	String get department => 'Department';

	/// en: 'Paste a link'
	String get manualLinkHint => 'Paste a link';

	/// en: 'Share an update with your university community…'
	String get contentHint => 'Share an update with your university community…';

	/// en: 'Add to post'
	String get addToPost => 'Add to post';

	/// en: 'Discard post?'
	String get discardPostTitle => 'Discard post?';

	/// en: 'Your draft will be lost.'
	String get discardPostMessage => 'Your draft will be lost.';

	/// en: 'Discard'
	String get discardPostAction => 'Discard';

	/// en: 'Enter a valid http or https link.'
	String get invalidPostLink => 'Enter a valid http or https link.';

	/// en: 'Could not upload media. Please try again.'
	String get postUploadFailed => 'Could not upload media. Please try again.';

	/// en: 'Photos'
	String get filterPhotos => 'Photos';

	/// en: 'Videos'
	String get filterVideos => 'Videos';

	/// en: 'Links'
	String get filterLinks => 'Links';

	/// en: 'Each attachment must be 15 MB or smaller.'
	String get postMediaTooLarge => 'Each attachment must be 15 MB or smaller.';
}

// Path: settings
class TranslationsSettingsEn {
	TranslationsSettingsEn.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Settings'
	String get title => 'Settings';

	late final TranslationsSettingsSectionsEn sections = TranslationsSettingsSectionsEn.internal(_root);
	late final TranslationsSettingsTilesEn tiles = TranslationsSettingsTilesEn.internal(_root);
	late final TranslationsSettingsMessagesEn messages = TranslationsSettingsMessagesEn.internal(_root);

	/// en: 'User'
	String get user => 'User';

	/// en: 'About App'
	String get about_app => 'About App';

	/// en: 'Horus University'
	String get university => 'Horus University';

	/// en: 'Horus University - Egypt'
	String get horus_university => 'Horus University - Egypt';

	/// en: 'Developer'
	String get developer => 'Developer';

	/// en: 'Platform'
	String get platform => 'Platform';

	/// en: 'Backend'
	String get backend => 'Backend';

	/// en: 'Horus is the official university app for academic services and campus life.'
	String get horus_app_description => 'Horus is the official university app for academic services and campus life.';

	/// en: 'Change Password'
	String get change_password => 'Change Password';

	/// en: 'Please fill all fields'
	String get please_fill_all_fields => 'Please fill all fields';

	/// en: 'Passwords do not match'
	String get passwords_do_not_match => 'Passwords do not match';

	/// en: 'Password changed successfully'
	String get password_changed_successfully => 'Password changed successfully';

	/// en: 'Enter your new password below'
	String get enter_your_new_password => 'Enter your new password below';

	/// en: 'New Password'
	String get new_password => 'New Password';

	/// en: 'Confirm Password'
	String get confirm_password => 'Confirm Password';

	/// en: 'Privacy Policy'
	String get privacy_policy => 'Privacy Policy';

	/// en: 'Last updated: February 2026'
	String get last_updated_february_2026 => 'Last updated: February 2026';

	/// en: 'Edit Profile'
	String get edit_profile => 'Edit Profile';

	/// en: 'Save'
	String get save => 'Save';

	/// en: 'Full Name'
	String get full_name => 'Full Name';

	/// en: 'Email'
	String get email => 'Email';

	/// en: 'Phone'
	String get phone => 'Phone';

	/// en: 'Bio'
	String get bio => 'Bio';

	/// en: 'Role'
	String get role => 'Role';

	/// en: 'Update your info and contact details'
	String get update_your_info_and_contact_d => 'Update your info and contact details';

	/// en: 'Change password and security level'
	String get change_password_and_security_l => 'Change password and security level';

	/// en: 'Forgot Password'
	String get forgot_password => 'Forgot Password';

	/// en: 'Send password recovery link to your email'
	String get send_password_recovery_link_to => 'Send password recovery link to your email';

	/// en: 'Toggle between dark and light mode'
	String get toggle_between_dark_and_light_ => 'Toggle between dark and light mode';

	/// en: 'Current: Glass Design'
	String get current_glass_design => 'Current: Glass Design';

	/// en: 'Current: Classic Design'
	String get current_classic_design => 'Current: Classic Design';

	/// en: 'Switch Style'
	String get switch_style => 'Switch Style';

	/// en: 'Control the types of incoming notifications'
	String get control_the_types_of_incoming_ => 'Control the types of incoming notifications';

	/// en: 'Send a test notification'
	String get send_a_test_notification => 'Send a test notification';

	/// en: 'Test notification sent successfully!'
	String get test_notification_successful => 'Test notification sent successfully!';

	/// en: 'Battery Saver Mode'
	String get battery_saver_mode => 'Battery Saver Mode';

	/// en: 'Disable complex visual effects for better performance'
	String get disable_complex_visual_effects => 'Disable complex visual effects for better performance';

	/// en: 'Help & Support Center'
	String get help_support_center => 'Help & Support Center';

	/// en: 'Contact us to resolve any issue'
	String get contact_us_to_resolve_any_issu => 'Contact us to resolve any issue';

	/// en: 'Version details and developer info'
	String get version_details_and_developers => 'Version details and developer info';

	/// en: 'Terms and rules for data usage'
	String get terms_and_rules_for_data_usage => 'Terms and rules for data usage';

	/// en: 'Select App Language'
	String get select_app_language => 'Select App Language';

	/// en: 'Deutsch'
	String get deutsch => 'Deutsch';

	/// en: 'Dynamic'
	String get dynamic_val => 'Dynamic';

	/// en: 'Switch'
	String get kSwitch => 'Switch';

	/// en: 'Switch'
	String get switch_label => 'Switch';
}

// Path: colleges
class TranslationsCollegesEn {
	TranslationsCollegesEn.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations
	late final TranslationsCollegesDetailsEn details = TranslationsCollegesDetailsEn.internal(_root);

	/// en: 'Faculty of Applied Health Sciences'
	String get applied_health_sciences => 'Faculty of Applied Health Sciences';

	/// en: 'Faculty of Business Administration'
	String get business_administration => 'Faculty of Business Administration';

	/// en: 'Faculty of Dentistry'
	String get dentistry => 'Faculty of Dentistry';

	/// en: 'Faculty of Engineering'
	String get engineering => 'Faculty of Engineering';

	/// en: 'Faculty of Fine Arts'
	String get fine_arts => 'Faculty of Fine Arts';

	/// en: 'Faculty of Human Medicine'
	String get human_medicine => 'Faculty of Human Medicine';

	/// en: 'Faculty of Linguistics & Translation'
	String get linguistics => 'Faculty of Linguistics & Translation';

	/// en: 'Faculty of Pharmacy'
	String get pharmacy => 'Faculty of Pharmacy';

	/// en: 'Faculty of Physical Therapy'
	String get physical_therapy => 'Faculty of Physical Therapy';

	/// en: 'Faculty of Artificial Intelligence'
	String get ai => 'Faculty of Artificial Intelligence';

	late final TranslationsCollegesDepartmentsEn departments = TranslationsCollegesDepartmentsEn.internal(_root);
}

// Path: transcript
class TranslationsTranscriptEn {
	TranslationsTranscriptEn.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Academic Transcript'
	String get title => 'Academic Transcript';

	late final TranslationsTranscriptOverviewEn overview = TranslationsTranscriptOverviewEn.internal(_root);
	late final TranslationsTranscriptSemesterEn semester = TranslationsTranscriptSemesterEn.internal(_root);
	late final TranslationsTranscriptCourseEn course = TranslationsTranscriptCourseEn.internal(_root);
}

// Path: academic_progress
class TranslationsAcademicProgressEn {
	TranslationsAcademicProgressEn.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Academic Progress'
	String get title => 'Academic Progress';

	/// en: 'Degree Completion'
	String get completion => 'Degree Completion';

	/// en: 'Total Credits'
	String get total_credits => 'Total Credits';

	late final TranslationsAcademicProgressCategoriesEn categories = TranslationsAcademicProgressCategoriesEn.internal(_root);
	late final TranslationsAcademicProgressStatusEn status = TranslationsAcademicProgressStatusEn.internal(_root);
}

// Path: grades
class TranslationsGradesEn {
	TranslationsGradesEn.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Semester Grades'
	String get title => 'Semester Grades';

	/// en: 'Grade Summary'
	String get summary => 'Grade Summary';

	/// en: 'Cumulative GPA'
	String get cumulative_gpa => 'Cumulative GPA';

	/// en: 'Semester GPA'
	String get gpa => 'Semester GPA';

	/// en: 'Credits'
	String get credits => 'Credits';

	/// en: 'Grade Point'
	String get grade_point => 'Grade Point';

	/// en: 'Letter Grade'
	String get letter_grade => 'Letter Grade';
}

// Path: subject_results
class TranslationsSubjectResultsEn {
	TranslationsSubjectResultsEn.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Subject Results'
	String get title => 'Subject Results';

	/// en: 'Midterm'
	String get midterm => 'Midterm';

	/// en: 'Final Exam'
	String get kFinal => 'Final Exam';

	/// en: 'Practical/Lab'
	String get practical => 'Practical/Lab';

	/// en: 'Semester Activities'
	String get activities => 'Semester Activities';

	/// en: 'Total Score'
	String get total => 'Total Score';
}

// Path: action_plan
class TranslationsActionPlanEn {
	TranslationsActionPlanEn.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Degree Action Plan'
	String get title => 'Degree Action Plan';

	/// en: 'Course Roadmap'
	String get roadmap => 'Course Roadmap';

	/// en: 'Freshman Year'
	String get year_1 => 'Freshman Year';

	/// en: 'Sophomore Year'
	String get year_2 => 'Sophomore Year';

	/// en: 'Junior Year'
	String get year_3 => 'Junior Year';

	/// en: 'Senior Year'
	String get year_4 => 'Senior Year';

	late final TranslationsActionPlanStatusEn status = TranslationsActionPlanStatusEn.internal(_root);
}

// Path: courses
class TranslationsCoursesEn {
	TranslationsCoursesEn.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'My Courses'
	String get title => 'My Courses';

	/// en: 'No courses are available yet.'
	String get no_courses_available => 'No courses are available yet.';

	/// en: 'Enrolled'
	String get enrolled => 'Enrolled';

	/// en: 'Available'
	String get available => 'Available';

	/// en: 'Instructor'
	String get instructor => 'Instructor';

	/// en: 'Schedule'
	String get schedule => 'Schedule';
}

// Path: course_workspace
class TranslationsCourseWorkspaceEn {
	TranslationsCourseWorkspaceEn.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Course day'
	String get course_day => 'Course day';

	/// en: 'Scheduled session'
	String get scheduled_session => 'Scheduled session';

	/// en: 'Choose a scheduled session'
	String get choose_session => 'Choose a scheduled session';

	/// en: 'Message session professor'
	String get message_session_professor => 'Message session professor';

	/// en: 'You have no assigned sessions on this date.'
	String get no_sessions => 'You have no assigned sessions on this date.';

	/// en: 'Times shown in Cairo local time.'
	String get session_time_zone => 'Times shown in Cairo local time.';

	/// en: 'Attendance opens when the session starts.'
	String get session_not_started => 'Attendance opens when the session starts.';

	/// en: 'Overview'
	String get overview => 'Overview';

	/// en: 'Posts & announcements'
	String get posts => 'Posts & announcements';

	/// en: 'Course materials'
	String get materials => 'Course materials';

	/// en: 'Assignments'
	String get assignments => 'Assignments';

	/// en: 'Attendance'
	String get attendance => 'Attendance';

	/// en: 'Grades'
	String get grades => 'Grades';

	/// en: 'Course schedule'
	String get schedule => 'Course schedule';

	/// en: 'Course exams'
	String get exams => 'Course exams';

	/// en: 'People'
	String get people => 'People';

	/// en: 'Groups & sections'
	String get groups => 'Groups & sections';

	/// en: 'This course area is not available in the current release.'
	String get not_available => 'This course area is not available in the current release.';

	/// en: 'This course is unavailable or you do not have access.'
	String get access_denied => 'This course is unavailable or you do not have access.';

	/// en: 'There are no course announcements yet.'
	String get no_announcements => 'There are no course announcements yet.';

	/// en: 'There are no course materials yet.'
	String get no_materials => 'There are no course materials yet.';

	/// en: 'No course meetings are scheduled for the current semester.'
	String get no_schedule => 'No course meetings are scheduled for the current semester.';

	/// en: 'No course exams are scheduled for the current semester.'
	String get no_exams => 'No course exams are scheduled for the current semester.';

	/// en: 'Upload material'
	String get upload_material => 'Upload material';

	/// en: 'Draft folders'
	String get draft_folders => 'Draft folders';

	/// en: 'New folder'
	String get new_folder => 'New folder';

	/// en: 'Audience'
	String get material_audience => 'Audience';

	/// en: 'All enrolled students'
	String get material_audience_course => 'All enrolled students';

	/// en: 'Choose a section'
	String get material_choose_section => 'Choose a section';

	/// en: 'Choose a group'
	String get material_choose_group => 'Choose a group';

	/// en: 'Choose a student'
	String get material_choose_student => 'Choose a student';

	/// en: 'Search eligible recipients'
	String get material_recipient_search => 'Search eligible recipients';

	/// en: 'Clear the selected recipient'
	String get material_clear_recipient => 'Clear the selected recipient';

	/// en: 'Selected recipients ($count)'
	String material_selected_recipients({required Object count}) => 'Selected recipients (${count})';

	/// en: 'No eligible recipients found'
	String get material_no_matching_recipients => 'No eligible recipients found';

	/// en: 'This folder inherits the audience of its parent.'
	String get material_inherited_audience => 'This folder inherits the audience of its parent.';

	/// en: 'Restore file'
	String get material_restore_file => 'Restore file';

	/// en: 'Replace file'
	String get material_replace_file => 'Replace file';

	/// en: 'Version history'
	String get material_version_history => 'Version history';

	/// en: 'File details'
	String get material_file_details => 'File details';

	/// en: 'Available since'
	String get material_file_available => 'Available since';

	/// en: 'Last modified'
	String get material_file_modified => 'Last modified';

	/// en: 'Course section'
	String get material_file_scope_section => 'Course section';

	/// en: 'Registration group'
	String get material_file_scope_group => 'Registration group';

	/// en: 'Selected students'
	String get material_file_scope_student => 'Selected students';

	/// en: 'Private to the uploader'
	String get material_file_scope_private => 'Private to the uploader';

	/// en: 'There are no previous versions of this file.'
	String get material_no_previous_versions => 'There are no previous versions of this file.';

	/// en: 'Choose a file in the same format. The previous version moves to the archive after verification.'
	String get material_replace_help => 'Choose a file in the same format. The previous version moves to the archive after verification.';

	/// en: 'Choose a replacement in the same format.'
	String get material_replace_same_format => 'Choose a replacement in the same format.';

	/// en: 'Resume or discard the other video transfer in this folder before choosing a replacement.'
	String get material_replace_video_pending => 'Resume or discard the other video transfer in this folder before choosing a replacement.';

	/// en: 'Restore folder'
	String get material_restore_folder => 'Restore folder';

	/// en: 'Delete this file from course materials and the archive?'
	String get material_delete_notice => 'Delete this file from course materials and the archive?';

	/// en: 'Assign audience'
	String get material_assign_audience => 'Assign audience';

	/// en: 'Find material folders'
	String get material_find_folders => 'Find material folders';

	/// en: 'Show folders as a grid'
	String get material_show_folder_grid => 'Show folders as a grid';

	/// en: 'Show folders as a list'
	String get material_show_folder_list => 'Show folders as a list';

	/// en: 'Find files and folders'
	String get material_find_content => 'Find files and folders';

	/// en: 'Sort materials'
	String get material_sort => 'Sort materials';

	/// en: 'Filter by file type'
	String get material_filter => 'Filter by file type';

	/// en: 'All file types'
	String get material_filter_all => 'All file types';

	/// en: 'Images'
	String get material_filter_image => 'Images';

	/// en: 'Videos'
	String get material_filter_video => 'Videos';

	/// en: 'Documents'
	String get material_filter_document => 'Documents';

	/// en: 'No matching materials'
	String get material_search_empty => 'No matching materials';

	/// en: 'Choose who may read the verified files in this folder and its subfolders. Until you assign an audience, the folder remains private.'
	String get material_legacy_audience_note => 'Choose who may read the verified files in this folder and its subfolders. Until you assign an audience, the folder remains private.';

	/// en: 'Folder name'
	String get folder_name => 'Folder name';

	/// en: 'No draft folders here.'
	String get no_draft_folders => 'No draft folders here.';

	/// en: 'Draft files'
	String get draft_files => 'Draft files';

	/// en: 'No files in this folder.'
	String get no_draft_files => 'No files in this folder.';

	/// en: 'Rename'
	String get rename_draft => 'Rename';

	/// en: 'Move'
	String get draft_move => 'Move';

	/// en: 'Choose a destination'
	String get draft_move_destination => 'Choose a destination';

	/// en: 'Move here'
	String get draft_move_here => 'Move here';

	/// en: 'Copy'
	String get draft_copy => 'Copy';

	/// en: 'Copy here'
	String get draft_copy_here => 'Copy here';

	/// en: 'Copy folder'
	String get draft_copy_folder => 'Copy folder';

	/// en: 'Archive'
	String get draft_archive => 'Archive';

	/// en: 'Select items'
	String get draft_select_items => 'Select items';

	/// en: 'Cancel selection'
	String get draft_cancel_selection => 'Cancel selection';

	/// en: 'Show archive'
	String get draft_show_archive => 'Show archive';

	/// en: 'Show active items'
	String get draft_show_active => 'Show active items';

	/// en: 'Archive selected'
	String get draft_archive_selected => 'Archive selected';

	/// en: 'Restore selected'
	String get draft_restore_selected => 'Restore selected';

	/// en: 'No archived items here.'
	String get draft_archive_empty => 'No archived items here.';

	/// en: 'Choose a destination outside this folder.'
	String get draft_folder_copy_into_source => 'Choose a destination outside this folder.';

	/// en: 'Copy at most 200 folders and 1,000 files at a time. Choose a smaller folder.'
	String get draft_folder_copy_limit => 'Copy at most 200 folders and 1,000 files at a time. Choose a smaller folder.';

	/// en: 'A folder cannot be moved into itself or one of its subfolders.'
	String get draft_move_cycle => 'A folder cannot be moved into itself or one of its subfolders.';

	/// en: 'Upload draft video'
	String get upload_draft_video => 'Upload draft video';

	/// en: 'Choose an MP4 video'
	String get choose_draft_video => 'Choose an MP4 video';

	/// en: 'Choose a video no larger than 50 MiB.'
	String get draft_video_size_error => 'Choose a video no larger than 50 MiB.';

	/// en: 'Choose a valid MP4 video encoded with H.264.'
	String get draft_video_format_error => 'Choose a valid MP4 video encoded with H.264.';

	/// en: 'Discard upload'
	String get draft_video_discard => 'Discard upload';

	/// en: 'Permanently discard this pending video upload?'
	String get draft_video_discard_confirm => 'Permanently discard this pending video upload?';

	/// en: 'Pause upload'
	String get draft_video_pause => 'Pause upload';

	/// en: 'Resume upload'
	String get draft_video_resume => 'Resume upload';

	/// en: 'Choose the original MP4 again'
	String get draft_video_reselect => 'Choose the original MP4 again';

	/// en: 'This file differs from the original video. Choose the original file to resume.'
	String get draft_video_source_changed => 'This file differs from the original video. Choose the original file to resume.';

	/// en: 'Verifying the video…'
	String get draft_video_verifying => 'Verifying the video…';

	/// en: 'Find draft files'
	String get draft_search_files => 'Find draft files';

	/// en: 'Close search and sort'
	String get draft_close_search => 'Close search and sort';

	/// en: 'Clear search'
	String get draft_clear_search => 'Clear search';

	/// en: 'Sort draft items'
	String get draft_sort_files => 'Sort draft items';

	/// en: 'Most recent'
	String get draft_sort_recent => 'Most recent';

	/// en: 'Title'
	String get draft_sort_title => 'Title';

	/// en: 'No matching draft files'
	String get draft_search_empty => 'No matching draft files';

	/// en: 'File type'
	String get draft_sort_type => 'File type';

	/// en: 'File size'
	String get draft_sort_size => 'File size';

	/// en: 'Modification date'
	String get draft_sort_modified => 'Modification date';

	/// en: 'Creation date'
	String get draft_sort_created => 'Creation date';

	/// en: 'No matching draft folders'
	String get draft_folder_search_empty => 'No matching draft folders';

	/// en: 'Find draft folders'
	String get draft_search_folders => 'Find draft folders';

	/// en: 'Upload draft PDF'
	String get upload_draft_pdf => 'Upload draft PDF';

	/// en: 'Upload text document'
	String get upload_draft_text => 'Upload text document';

	/// en: 'Choose TXT, CSV or Markdown'
	String get choose_draft_text => 'Choose TXT, CSV or Markdown';

	/// en: 'Upload multiple files'
	String get material_batch_upload => 'Upload multiple files';

	/// en: 'Choose images, PDFs, and text documents'
	String get material_batch_choose => 'Choose images, PDFs, and text documents';

	/// en: 'This file type is unavailable for batch upload.'
	String get material_batch_unsupported => 'This file type is unavailable for batch upload.';

	/// en: 'Uploaded'
	String get material_batch_uploaded => 'Uploaded';

	/// en: 'Queued'
	String get material_batch_queued => 'Queued';

	/// en: 'Stop after current file'
	String get material_batch_stop => 'Stop after current file';

	/// en: 'Continue remaining files'
	String get material_batch_continue => 'Continue remaining files';

	/// en: 'Choose a valid UTF-8 TXT, CSV or Markdown document.'
	String get draft_text_format_error => 'Choose a valid UTF-8 TXT, CSV or Markdown document.';

	/// en: 'Text documents must be no larger than 512 KB.'
	String get draft_text_size_error => 'Text documents must be no larger than 512 KB.';

	/// en: 'Preview text document'
	String get preview_draft_text => 'Preview text document';

	/// en: 'Showing the beginning of this document. Download it to read the rest.'
	String get draft_text_preview_truncated => 'Showing the beginning of this document. Download it to read the rest.';

	/// en: 'There is no visible text in this preview.'
	String get draft_text_preview_empty => 'There is no visible text in this preview.';

	/// en: 'Choose a PDF'
	String get choose_draft_pdf => 'Choose a PDF';

	/// en: 'Select a nonempty PDF of at most 5 MB.'
	String get draft_pdf_size_error => 'Select a nonempty PDF of at most 5 MB.';

	/// en: 'Choose a valid PDF document.'
	String get draft_pdf_format_error => 'Choose a valid PDF document.';

	/// en: 'Upload draft image'
	String get upload_draft_image => 'Upload draft image';

	/// en: 'Choose PNG, JPEG or still WebP'
	String get choose_draft_image => 'Choose PNG, JPEG or still WebP';

	/// en: 'Select a nonempty image of at most 5 MB.'
	String get draft_image_size_error => 'Select a nonempty image of at most 5 MB.';

	/// en: 'Select a valid PNG, JPEG or still WebP image.'
	String get draft_image_format_error => 'Select a valid PNG, JPEG or still WebP image.';

	/// en: 'Unable to create the folder. Check the name and try again.'
	String get folder_save_failed => 'Unable to create the folder. Check the name and try again.';

	/// en: 'These existing management views use your teaching profile scope; they do not filter records to this course yet.'
	String get legacy_scope_notice => 'These existing management views use your teaching profile scope; they do not filter records to this course yet.';

	/// en: 'Enrolled students in this course ($count)'
	String course_enrollment_count({required Object count}) => 'Enrolled students in this course (${count})';

	/// en: 'My registered group and section'
	String get registered_section => 'My registered group and section';

	/// en: 'Midterm'
	String get exam_midterm => 'Midterm';

	/// en: 'Final exam'
	String get exam_final => 'Final exam';

	/// en: 'Quiz'
	String get exam_quiz => 'Quiz';

	/// en: 'Make-up exam'
	String get exam_makeup => 'Make-up exam';

	/// en: 'Exam'
	String get exam_unknown => 'Exam';

	/// en: 'No courses are available for your account yet.'
	String get no_courses => 'No courses are available for your account yet.';

	late final TranslationsCourseWorkspaceS2GradesEn s2_grades = TranslationsCourseWorkspaceS2GradesEn.internal(_root);

	/// en: 'Open file'
	String get open_material => 'Open file';

	/// en: 'Preview image'
	String get preview_image => 'Preview image';

	/// en: 'Preview PDF'
	String get preview_pdf => 'Preview PDF';

	/// en: 'The PDF could not be opened.'
	String get pdf_preview_error => 'The PDF could not be opened.';

	/// en: 'Go to page'
	String get pdf_go_to_page => 'Go to page';

	/// en: 'Search in PDF'
	String get pdf_search => 'Search in PDF';

	/// en: 'Page $current of $total'
	String pdf_page_count({required Object current, required Object total}) => 'Page ${current} of ${total}';

	/// en: 'Zoom in'
	String get pdf_zoom_in => 'Zoom in';

	/// en: 'Zoom out'
	String get pdf_zoom_out => 'Zoom out';

	/// en: 'Fit to page'
	String get pdf_fit_page => 'Fit to page';

	/// en: 'Fit to width'
	String get pdf_fit_width => 'Fit to width';

	/// en: 'No matches in this PDF.'
	String get pdf_no_match => 'No matches in this PDF.';

	/// en: 'Enter a valid value.'
	String get pdf_invalid_input => 'Enter a valid value.';

	/// en: 'Preview video'
	String get preview_video => 'Preview video';

	/// en: 'Video volume'
	String get video_volume => 'Video volume';

	/// en: 'Exit full screen'
	String get video_exit_fullscreen => 'Exit full screen';

	/// en: 'Download file'
	String get download_material => 'Download file';

	/// en: 'Unable to open or download this file. Please try again.'
	String get file_action_failed => 'Unable to open or download this file. Please try again.';
}

// Path: schedule
class TranslationsScheduleEn {
	TranslationsScheduleEn.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Weekly Schedule'
	String get title => 'Weekly Schedule';

	/// en: 'Daily Schedule'
	String get daily_title => 'Daily Schedule';

	/// en: 'No lectures today'
	String get no_lectures => 'No lectures today';

	/// en: 'Full week'
	String get full_week => 'Full week';

	/// en: 'Day cards'
	String get day_cards => 'Day cards';

	/// en: 'No lectures or sections'
	String get empty_day => 'No lectures or sections';

	/// en: 'Time'
	String get time => 'Time';

	/// en: 'Room'
	String get room => 'Room';

	/// en: 'Monday'
	String get monday => 'Monday';

	/// en: 'Tuesday'
	String get tuesday => 'Tuesday';

	/// en: 'Wednesday'
	String get wednesday => 'Wednesday';

	/// en: 'Thursday'
	String get thursday => 'Thursday';

	/// en: 'Friday'
	String get friday => 'Friday';

	/// en: 'Saturday'
	String get saturday => 'Saturday';

	/// en: 'Sunday'
	String get sunday => 'Sunday';

	/// en: 'Instructor'
	String get instructor => 'Instructor';

	/// en: 'Dr.'
	String get doctor => 'Dr.';

	/// en: 'Supervision'
	String get supervision => 'Supervision';

	/// en: 'Lecture'
	String get type_lecture => 'Lecture';

	/// en: 'Section'
	String get type_section => 'Section';

	/// en: 'Upcoming'
	String get status_active => 'Upcoming';

	/// en: 'Now'
	String get status_started => 'Now';

	/// en: 'Cancelled'
	String get status_cancelled => 'Cancelled';

	/// en: 'Online'
	String get status_online => 'Online';

	/// en: 'Substitute'
	String get status_substitute => 'Substitute';

	/// en: 'Morning'
	String get morning => 'Morning';

	/// en: 'Afternoon'
	String get afternoon => 'Afternoon';

	/// en: 'Evening'
	String get evening => 'Evening';

	/// en: 'All Periods'
	String get all_periods => 'All Periods';

	/// en: 'Floor'
	String get floor => 'Floor';

	/// en: 'Direction'
	String get direction => 'Direction';

	/// en: 'East'
	String get east => 'East';

	/// en: 'West'
	String get west => 'West';

	/// en: 'South'
	String get south => 'South';

	/// en: 'North'
	String get north => 'North';

	/// en: 'The timetable service needs an update. Contact university support if retry does not resolve the problem.'
	String get service_unavailable => 'The timetable service needs an update. Contact university support if retry does not resolve the problem.';

	/// en: 'Next exam'
	String get upcoming_exam => 'Next exam';
}

// Path: exam_schedule
class TranslationsExamScheduleEn {
	TranslationsExamScheduleEn.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Exam Schedule'
	String get title => 'Exam Schedule';

	/// en: 'Date'
	String get date => 'Date';

	/// en: 'Duration'
	String get duration => 'Duration';

	/// en: 'Seat Number'
	String get seat => 'Seat Number';
}

// Path: attendance
class TranslationsAttendanceEn {
	TranslationsAttendanceEn.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Attendance Statistics'
	String get title => 'Attendance Statistics';

	/// en: 'Statistics for this page'
	String get page_scope => 'Statistics for this page';

	/// en: 'Present'
	String get present => 'Present';

	/// en: 'Absent'
	String get absent => 'Absent';

	/// en: 'Late'
	String get late => 'Late';

	/// en: 'Attendance Ratio'
	String get ratio => 'Attendance Ratio';

	late final TranslationsAttendanceSubjectsEn subjects = TranslationsAttendanceSubjectsEn.internal(_root);

	/// en: 'Excused'
	String get excused => 'Excused';

	/// en: 'Unavailable'
	String get unknown => 'Unavailable';
}

// Path: registration
class TranslationsRegistrationEn {
	TranslationsRegistrationEn.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Course Registration'
	String get title => 'Course Registration';

	/// en: 'Submit Registration'
	String get submit => 'Submit Registration';

	/// en: 'Enrolled Credits'
	String get enrolled_credits => 'Enrolled Credits';

	/// en: 'Step 1: Choose Main Group'
	String get step1_title => 'Step 1: Choose Main Group';

	/// en: 'Select the main group you wish to register for this semester.'
	String get step1_subtitle => 'Select the main group you wish to register for this semester.';

	/// en: 'Group ${group}'
	String group_label({required Object group}) => 'Group ${group}';

	/// en: 'Main cohort registration'
	String get main_cohort => 'Main cohort registration';

	/// en: 'Step 2: Choose Sub-section'
	String get step2_title => 'Step 2: Choose Sub-section';

	/// en: 'Selected Group: ${group}. Now select your practical sub-section.'
	String step2_subtitle({required Object group}) => 'Selected Group: ${group}. Now select your practical sub-section.';

	/// en: 'Section ${section}'
	String section_label({required Object section}) => 'Section ${section}';

	/// en: 'Labs and practical sessions'
	String get labs_sessions => 'Labs and practical sessions';

	/// en: 'Step 3: Confirm Registration'
	String get step3_title => 'Step 3: Confirm Registration';

	/// en: 'Review Selections'
	String get review => 'Review Selections';

	/// en: 'Semester'
	String get semester => 'Semester';

	/// en: 'Group'
	String get group => 'Group';

	/// en: 'Section'
	String get section => 'Section';

	/// en: 'Courses to be automatically registered:'
	String get auto_registered => 'Courses to be automatically registered:';

	/// en: '${credits} CR'
	String credits_count({required Object credits}) => '${credits} CR';

	/// en: 'Confirm Final Registration'
	String get confirm_final => 'Confirm Final Registration';

	/// en: 'Already Registered!'
	String get already_registered_title => 'Already Registered!';

	/// en: 'You have successfully registered for this semester. Group: ${group} | Section: ${section}'
	String success_message({required Object group, required Object section}) => 'You have successfully registered for this semester.\nGroup: ${group} | Section: ${section}';

	/// en: 'Back to Home'
	String get back_home => 'Back to Home';

	/// en: 'Registration Successful!'
	String get registration_success => 'Registration Successful!';

	/// en: 'Error: ${error} Tap to retry'
	String error_loading({required Object error}) => 'Error: ${error}\n\nTap to retry';
}

// Path: payment
class TranslationsPaymentEn {
	TranslationsPaymentEn.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Tuition Payment'
	String get title => 'Tuition Payment';

	/// en: 'Outstanding Balance'
	String get outstanding => 'Outstanding Balance';

	/// en: 'Pay Now'
	String get pay_now => 'Pay Now';

	/// en: 'Payment Methods'
	String get methods => 'Payment Methods';

	/// en: 'University Guaranteed Methods'
	String get university_guaranteed => 'University Guaranteed Methods';

	/// en: 'Credit / Debit Card'
	String get credit_debit => 'Credit / Debit Card';

	/// en: 'Fawry / E-Payment'
	String get fawry => 'Fawry / E-Payment';

	/// en: 'Bank Transfer'
	String get bank_transfer => 'Bank Transfer';

	/// en: '${amount} EGP'
	String currency({required Object amount}) => '${amount} EGP';
}

// Path: invoices
class TranslationsInvoicesEn {
	TranslationsInvoicesEn.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Financial Invoices'
	String get title => 'Financial Invoices';

	/// en: 'Payment History'
	String get history => 'Payment History';

	/// en: 'Unpaid'
	String get unpaid => 'Unpaid';

	/// en: 'Paid'
	String get paid => 'Paid';

	/// en: 'Invoice ID'
	String get id => 'Invoice ID';

	/// en: 'Date'
	String get date => 'Date';

	/// en: 'Amount'
	String get amount => 'Amount';

	/// en: 'Status'
	String get status => 'Status';
}

// Path: notifications
class TranslationsNotificationsEn {
	TranslationsNotificationsEn.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Notifications'
	String get title => 'Notifications';

	/// en: 'No new notifications'
	String get empty => 'No new notifications';
}

// Path: support
class TranslationsSupportEn {
	TranslationsSupportEn.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Support & Help'
	String get title => 'Support & Help';

	/// en: 'Contact Us'
	String get contact_us => 'Contact Us';
}

// Path: security
class TranslationsSecurityEn {
	TranslationsSecurityEn.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Security'
	String get title => 'Security';

	/// en: 'Biometrics'
	String get biometrics => 'Biometrics';

	/// en: 'Active Sessions'
	String get sessions => 'Active Sessions';
}

// Path: tutorials
class TranslationsTutorialsEn {
	TranslationsTutorialsEn.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Tutorials & Guides'
	String get title => 'Tutorials & Guides';
}

// Path: forums
class TranslationsForumsEn {
	TranslationsForumsEn.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Forums'
	String get title => 'Forums';

	/// en: 'No forums are available.'
	String get no_forums => 'No forums are available.';
}

// Path: staff_ratings
class TranslationsStaffRatingsEn {
	TranslationsStaffRatingsEn.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'How was your experience with ${name}?'
	String experience_prompt({required Object name}) => 'How was your experience with ${name}?';

	/// en: 'General Performance'
	String get general_performance => 'General Performance';

	/// en: 'Teaching style, communication, and availability.'
	String get general_performance_help => 'Teaching style, communication, and availability.';

	/// en: 'Curriculum Quality'
	String get curriculum_quality => 'Curriculum Quality';

	/// en: 'Material updates, relevance, and structure.'
	String get curriculum_quality_help => 'Material updates, relevance, and structure.';

	/// en: 'Optional Comments'
	String get optional_comments => 'Optional Comments';

	/// en: 'Share more details...'
	String get comment_hint => 'Share more details...';

	/// en: '${rating} out of 5'
	String rating_value({required Object rating}) => '${rating} out of 5';
}

// Path: professor
class TranslationsProfessorEn {
	TranslationsProfessorEn.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Welcome back, ${name}'
	String welcome_back_name({required Object name}) => 'Welcome back, ${name}';

	/// en: '${count} Active TAs'
	String active_tas_count({required Object count}) => '${count} Active TAs';

	/// en: '${count} Total Students'
	String total_students_count({required Object count}) => '${count} Total Students';

	/// en: '${count} Uploaded Files'
	String uploaded_files_count({required Object count}) => '${count} Uploaded Files';

	/// en: '${count} Weekly Slots'
	String weekly_slots_count({required Object count}) => '${count} Weekly Slots';

	/// en: 'Announce to ${count}'
	String announcement_to({required Object count}) => 'Announce to ${count}';

	/// en: 'Preparing Announcement...'
	String get preparing_announcement => 'Preparing Announcement...';

	/// en: 'No Groups Available'
	String get no_groups => 'No Groups Available';

	/// en: 'Select All'
	String get select_all => 'Select All';

	/// en: 'Deselect All'
	String get deselect_all => 'Deselect All';

	/// en: '${count} Selected'
	String selected_count({required Object count}) => '${count} Selected';

	/// en: 'Clicked: ${action}'
	String action_clicked({required Object action}) => 'Clicked: ${action}';

	/// en: 'Activating: ${target}'
	String activating({required Object target}) => 'Activating: ${target}';

	/// en: 'Add New TA'
	String get add_new_ta => 'Add New TA';

	/// en: 'No available TAs'
	String get no_available_tas => 'No available TAs';

	/// en: 'No Active TAs'
	String get no_active_tas => 'No Active TAs';

	/// en: 'Added: ${name}'
	String added({required Object name}) => 'Added: ${name}';

	/// en: 'Removed: ${name}'
	String removed({required Object name}) => 'Removed: ${name}';

	/// en: 'Add'
	String get add => 'Add';

	/// en: 'Urgent'
	String get urgent => 'Urgent';

	/// en: 'Upload'
	String get upload => 'Upload';

	/// en: 'Message'
	String get message => 'Message';

	/// en: 'Downloading...'
	String get downloading => 'Downloading...';

	/// en: 'Walk-in'
	String get walk_in => 'Walk-in';

	/// en: 'Joined: ${name}'
	String joined({required Object name}) => 'Joined: ${name}';

	/// en: 'Join'
	String get join => 'Join';

	late final TranslationsProfessorStatsEn stats = TranslationsProfessorStatsEn.internal(_root);
	late final TranslationsProfessorQuickActionsEn quick_actions = TranslationsProfessorQuickActionsEn.internal(_root);
	late final TranslationsProfessorProfileEn profile = TranslationsProfessorProfileEn.internal(_root);
}

// Path: roles
class TranslationsRolesEn {
	TranslationsRolesEn.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations
	late final TranslationsRolesCategoriesEn categories = TranslationsRolesCategoriesEn.internal(_root);
	late final TranslationsRolesNamesEn names = TranslationsRolesNamesEn.internal(_root);
	late final TranslationsRolesDescriptionsEn descriptions = TranslationsRolesDescriptionsEn.internal(_root);
}

// Path: academic
class TranslationsAcademicEn {
	TranslationsAcademicEn.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Academic Progress'
	String get academic_progress => 'Academic Progress';

	/// en: 'University Requirements'
	String get university_requirements => 'University Requirements';

	/// en: 'Faculty Requirements'
	String get faculty_requirements => 'Faculty Requirements';

	/// en: 'Major Requirements'
	String get major_requirements => 'Major Requirements';

	/// en: 'Electives'
	String get electives => 'Electives';

	/// en: 'Completed'
	String get completed => 'Completed';

	/// en: 'Remaining'
	String get remaining => 'Remaining';

	/// en: 'Grades'
	String get grades_title => 'Grades';

	/// en: 'My Courses'
	String get courses_title => 'My Courses';

	/// en: 'Degree Action Plan'
	String get action_plan_title => 'Degree Action Plan';

	/// en: 'Subject Results'
	String get subject_results_title => 'Subject Results';

	/// en: 'Attendance'
	String get attendance_title => 'Attendance';

	/// en: 'Schedule'
	String get schedule_title => 'Schedule';

	/// en: 'Timetable editor'
	String get schedule_builder => 'Timetable editor';

	/// en: 'Exam Schedule'
	String get exam_schedule_title => 'Exam Schedule';

	/// en: 'All Students'
	String get all_students => 'All Students';

	/// en: 'Groups'
	String get groups => 'Groups';

	/// en: 'Teaching Assistants'
	String get tas => 'Teaching Assistants';

	/// en: 'No Groups'
	String get no_groups => 'No Groups';

	/// en: 'Office Hours'
	String get office_hours => 'Office Hours';

	/// en: 'Chat'
	String get chat => 'Chat';

	/// en: 'Courses'
	String get courses => 'Courses';

	/// en: 'Assignments'
	String get assignments => 'Assignments';

	/// en: 'Feedback'
	String get feedback => 'Feedback';

	/// en: 'View All'
	String get view_all => 'View All';

	/// en: 'Active'
	String get active => 'Active';

	/// en: 'Inactive'
	String get inactive => 'Inactive';

	/// en: 'Add TA'
	String get add_ta => 'Add TA';

	/// en: 'Remove TA'
	String get remove_ta => 'Remove TA';

	/// en: 'Send Message'
	String get send_message => 'Send Message';

	/// en: 'Urgent Announcement'
	String get urgent_announcement => 'Urgent Announcement';

	/// en: 'Upload File'
	String get upload_file => 'Upload File';

	/// en: 'Section'
	String get section => 'Section';

	/// en: 'Group'
	String get group_label => 'Group';

	/// en: 'All'
	String get all => 'All';

	/// en: 'Manage Groups'
	String get manage_groups => 'Manage Groups';

	/// en: 'Teaching assistant assignments'
	String get manage_tas => 'Teaching assistant assignments';

	/// en: 'Profile'
	String get profile => 'Profile';

	/// en: 'Semester Grades'
	String get semester_grades => 'Semester Grades';

	/// en: 'Grade Summary'
	String get grade_summary => 'Grade Summary';

	/// en: 'GPA'
	String get gpa => 'GPA';

	/// en: 'Credits'
	String get credits => 'Credits';

	/// en: 'Midterm'
	String get midterm => 'Midterm';

	/// en: 'Final Exam'
	String get kFinal => 'Final Exam';

	/// en: 'Practical'
	String get practical => 'Practical';

	/// en: 'Total'
	String get total => 'Total';

	/// en: 'Year 1'
	String get year_1 => 'Year 1';

	/// en: 'Year 2'
	String get year_2 => 'Year 2';

	/// en: 'Year 3'
	String get year_3 => 'Year 3';

	/// en: 'Year 4'
	String get year_4 => 'Year 4';

	/// en: 'Enrolled'
	String get enrolled => 'Enrolled';

	/// en: 'Available'
	String get available => 'Available';

	/// en: 'Instructor'
	String get instructor => 'Instructor';

	/// en: 'Schedule'
	String get schedule_info => 'Schedule';

	/// en: 'Time'
	String get time => 'Time';

	/// en: 'Room'
	String get room => 'Room';

	/// en: 'Duration'
	String get duration => 'Duration';

	/// en: 'Seat'
	String get seat => 'Seat';

	/// en: 'Exam Date'
	String get exam_date => 'Exam Date';

	/// en: 'Present'
	String get present => 'Present';

	/// en: 'Absent'
	String get absent => 'Absent';

	/// en: 'Late'
	String get late => 'Late';

	/// en: 'Ratio'
	String get ratio => 'Ratio';

	/// en: 'Loading...'
	String get loading => 'Loading...';

	/// en: 'Error'
	String get error => 'Error';

	/// en: 'Retry'
	String get retry => 'Retry';

	/// en: 'No data available'
	String get no_data => 'No data available';

	/// en: 'No reviews yet'
	String get no_reviews_yet => 'No reviews yet';

	/// en: 'Back'
	String get back => 'Back';

	/// en: 'Search'
	String get search => 'Search';

	/// en: 'Filter'
	String get filter => 'Filter';

	/// en: 'Save'
	String get save => 'Save';

	/// en: 'Cancel'
	String get cancel => 'Cancel';

	/// en: 'Confirm'
	String get confirm => 'Confirm';

	/// en: 'Delete'
	String get delete => 'Delete';

	/// en: 'Edit'
	String get edit => 'Edit';

	/// en: 'Add'
	String get add => 'Add';

	/// en: 'Remove'
	String get remove => 'Remove';

	/// en: 'Send'
	String get send => 'Send';

	/// en: 'Close'
	String get close => 'Close';

	/// en: 'Academic Journey'
	String get academic_journey => 'Academic Journey';

	/// en: 'Academic Results'
	String get academic_results => 'Academic Results';

	/// en: 'Excellent'
	String get academic_standing_excellent => 'Excellent';

	/// en: 'Across All Groups'
	String get across_all_groups => 'Across All Groups';

	/// en: 'Degree Action Plan'
	String get action_plan => 'Degree Action Plan';

	/// en: 'Add New TA'
	String get add_new_ta => 'Add New TA';

	/// en: 'Add to Calendar'
	String get add_to_calendar => 'Add to Calendar';

	/// en: 'Added Successfully'
	String get added_successfully => 'Added Successfully';

	/// en: 'Advanced Learning'
	String get advanced_learning => 'Advanced Learning';

	/// en: 'Advanced Mathematics'
	String get advanced_mathematics => 'Advanced Mathematics';

	/// en: 'Advisor Assignment'
	String get advisor_assignment => 'Advisor Assignment';

	/// en: 'Algorithms'
	String get algorithms => 'Algorithms';

	/// en: 'Are you sure you want to remove this TA?'
	String get are_you_sure_you_want_to_remov => 'Are you sure you want to remove this TA?';

	/// en: 'Artificial Intelligence'
	String get artificial_intelligence => 'Artificial Intelligence';

	/// en: 'Calculus I'
	String get calculus_i => 'Calculus I';

	/// en: 'Clicked'
	String get clicked => 'Clicked';

	/// en: 'Code Review'
	String get code_review => 'Code Review';

	/// en: 'Computer Organization'
	String get comp_organization => 'Computer Organization';

	/// en: 'Completed'
	String get completed_1 => 'Completed';

	/// en: 'Completion Rate'
	String get completion_rate => 'Completion Rate';

	/// en: 'Computer Programming'
	String get computer_programming => 'Computer Programming';

	/// en: 'Confirm Removal'
	String get confirm_removal => 'Confirm Removal';

	/// en: 'Course Management'
	String get course_management => 'Course Management';

	/// en: 'Coursework'
	String get coursework => 'Coursework';

	/// en: 'Credits'
	String get credits_1 => 'Credits';

	/// en: 'CS402 Artificial Intelligence'
	String get cs402_artificial_intelligence => 'CS402 Artificial Intelligence';

	/// en: 'CS405 Machine Learning'
	String get cs405_machine_learning => 'CS405 Machine Learning';

	/// en: 'CS410 Computer Vision'
	String get cs410_computer_vision => 'CS410 Computer Vision';

	/// en: 'Cumulative GPA'
	String get cumulative_gpa => 'Cumulative GPA';

	/// en: 'd MMMM'
	String get d_mmmm => 'd MMMM';

	/// en: 'Data Structures'
	String get data_structures => 'Data Structures';

	/// en: 'Database Systems'
	String get database_systems => 'Database Systems';

	/// en: 'Days'
	String get days => 'Days';

	/// en: 'Deep Learning'
	String get deep_learning => 'Deep Learning';

	/// en: 'English Composition'
	String get english_composition => 'English Composition';

	/// en: 'Ethics in IT'
	String get ethics_in_it => 'Ethics in IT';

	/// en: 'Exam Schedule'
	String get exam_schedule => 'Exam Schedule';

	/// en: 'Fall 2023'
	String get fall_2023 => 'Fall 2023';

	/// en: 'Field Internship'
	String get field_internship => 'Field Internship';

	/// en: 'File Title'
	String get file_title => 'File Title';

	/// en: 'File will be uploaded to cloud storage'
	String get file_will_be_uploaded_to_cloud => 'File will be uploaded to cloud storage';

	/// en: 'Final Exam'
	String get final_exam => 'Final Exam';

	/// en: 'Foundational Skills'
	String get foundational_skills => 'Foundational Skills';

	/// en: 'Frontend UI'
	String get frontend_ui => 'Frontend UI';

	/// en: 'General Physics'
	String get general_physics => 'General Physics';

	/// en: 'Graduation Mastery'
	String get graduation_mastery => 'Graduation Mastery';

	/// en: 'Graduation Progress'
	String get graduation_progress => 'Graduation Progress';

	/// en: 'Graduation Project'
	String get graduation_project => 'Graduation Project';

	/// en: 'Hall 1'
	String get hall_1 => 'Hall 1';

	/// en: 'Hall 4'
	String get hall_4 => 'Hall 4';

	/// en: 'Hours'
	String get hours => 'Hours';

	/// en: 'HUM210 Professional Ethics'
	String get hum210_professional_ethics => 'HUM210 Professional Ethics';

	/// en: 'Intro to AI'
	String get intro_to_ai => 'Intro to AI';

	/// en: 'Intro to Programming'
	String get intro_to_programming => 'Intro to Programming';

	/// en: 'Joined'
	String get joined => 'Joined';

	/// en: 'Lab 12'
	String get lab_12 => 'Lab 12';

	/// en: 'Lab Final'
	String get lab_final => 'Lab Final';

	/// en: 'Lecture'
	String get lecture => 'Lecture';

	/// en: 'Lecture Hall 2'
	String get lecture_hall_2 => 'Lecture Hall 2';

	/// en: 'Linear Algebra'
	String get linear_algebra => 'Linear Algebra';

	/// en: 'Live'
	String get live => 'Live';

	/// en: 'Live Now'
	String get live_now => 'Live Now';

	/// en: 'Logic Design'
	String get logic_design => 'Logic Design';

	/// en: 'Machine Learning'
	String get machine_learning => 'Machine Learning';

	/// en: 'MAT301 Advanced Calculus'
	String get mat301_advanced_calculus => 'MAT301 Advanced Calculus';

	/// en: 'Mathematics'
	String get mathematics => 'Mathematics';

	/// en: 'Members'
	String get members => 'Members';

	/// en: 'Messages'
	String get messages => 'Messages';

	/// en: 'Midterm Exam'
	String get midterm_exam => 'Midterm Exam';

	/// en: 'Mins'
	String get mins => 'Mins';

	/// en: 'Network Security'
	String get network_security => 'Network Security';

	/// en: 'Next Exam In'
	String get next_exam_in => 'Next Exam In';

	/// en: 'No Available TAs Currently'
	String get no_available_tas_currently => 'No Available TAs Currently';

	/// en: 'No exams are scheduled for the current semester.'
	String get no_exams_scheduled => 'No exams are scheduled for the current semester.';

	/// en: 'No TAs Assigned Yet'
	String get no_tas_assigned_yet => 'No TAs Assigned Yet';

	/// en: 'Overall Attendance'
	String get overall_attendance => 'Overall Attendance';

	/// en: 'Overall Progress'
	String get overall_progress => 'Overall Progress';

	/// en: 'Performance Distribution'
	String get performance_distribution => 'Performance Distribution';

	/// en: 'Points'
	String get points => 'Points';

	/// en: 'Practical Project'
	String get practical_project => 'Practical Project';

	/// en: 'Prof. John Doe'
	String get prof_john_doe => 'Prof. John Doe';

	/// en: 'Programming Basics'
	String get programming_basics => 'Programming Basics';

	/// en: 'Progress'
	String get progress => 'Progress';

	/// en: 'Psychology'
	String get psychology => 'Psychology';

	/// en: 'Quick Actions'
	String get quick_actions => 'Quick Actions';

	/// en: 'Quiz 1'
	String get quiz_1 => 'Quiz 1';

	/// en: 'Quiz 2'
	String get quiz_2 => 'Quiz 2';

	/// en: 'Rank'
	String get rank => 'Rank';

	/// en: 'Rating'
	String get rating => 'Rating';

	/// en: 'Registration Requests'
	String get registration_requests => 'Registration Requests';

	/// en: 'Removed Successfully'
	String get removed_successfully => 'Removed Successfully';

	/// en: 'Results Analysis'
	String get results_analysis => 'Results Analysis';

	/// en: 'Score'
	String get score => 'Score';

	/// en: 'Select a TA from the list to add'
	String get select_a_ta_from_the_list_to_a => 'Select a TA from the list to add';

	/// en: 'Sessions This Week'
	String get sessions_this_week => 'Sessions This Week';

	/// en: 'Shared Files'
	String get shared_files => 'Shared Files';

	/// en: 'Sophomore'
	String get sophomore => 'Sophomore';

	/// en: 'Specialization Projects'
	String get specialization_projects => 'Specialization Projects';

	/// en: 'Spring 2024'
	String get spring_2024 => 'Spring 2024';

	/// en: 'Start by adding the first TA for your course'
	String get start_by_adding_the_first_ta_f => 'Start by adding the first TA for your course';

	/// en: 'Students'
	String get students => 'Students';

	/// en: 'Summer 2024'
	String get summer_2024 => 'Summer 2024';

	/// en: 'TA Team Chat'
	String get ta_team_chat => 'TA Team Chat';

	/// en: 'Total Students'
	String get total_students => 'Total Students';

	/// en: 'Track Project I'
	String get track_project_i => 'Track Project I';

	/// en: 'Type a message...'
	String get type_a_message => 'Type a message...';

	/// en: 'Upload'
	String get upload => 'Upload';

	/// en: 'Upload Files'
	String get upload_files => 'Upload Files';

	/// en: 'Upload New File'
	String get upload_new_file => 'Upload New File';

	/// en: 'Uploaded Successfully'
	String get uploaded_successfully => 'Uploaded Successfully';

	/// en: 'Urgent News'
	String get urgent_news => 'Urgent News';

	/// en: 'Web Programming'
	String get web_programming => 'Web Programming';

	/// en: 'Reviews unavailable'
	String get reviews_unavailable => 'Reviews unavailable';

	/// en: 'Staff reviews are not currently enabled. No review has been submitted.'
	String get reviews_unavailable_description => 'Staff reviews are not currently enabled. No review has been submitted.';

	/// en: 'Select a file'
	String get select_file => 'Select a file';

	/// en: 'Select a nonempty file of at most 50 MB.'
	String get upload_file_size_error => 'Select a nonempty file of at most 50 MB.';

	/// en: 'This file type is unsupported. Choose a different file.'
	String get upload_file_type_error => 'This file type is unsupported. Choose a different file.';
}

// Path: enrollment
class TranslationsEnrollmentEn {
	TranslationsEnrollmentEn.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Course Registration'
	String get registration_title => 'Course Registration';

	/// en: 'Financial Invoices'
	String get invoices_title => 'Financial Invoices';

	/// en: 'Tuition Payment'
	String get payment_title => 'Tuition Payment';

	/// en: 'Academic Advisor'
	String get advisor => 'Academic Advisor';

	/// en: 'Advisor Approval'
	String get advisor_approval => 'Advisor Approval';

	/// en: 'Dean Advisor Assignment'
	String get dean_assignment => 'Dean Advisor Assignment';

	/// en: 'Approve'
	String get approve => 'Approve';

	/// en: 'Reject'
	String get reject => 'Reject';

	/// en: 'Pending'
	String get pending => 'Pending';

	/// en: 'Approved'
	String get approved => 'Approved';

	/// en: 'Rejected'
	String get rejected => 'Rejected';

	/// en: 'Student Name'
	String get student_name => 'Student Name';

	/// en: 'Student ID'
	String get student_id => 'Student ID';

	/// en: 'College'
	String get college => 'College';

	/// en: 'Department'
	String get department => 'Department';

	/// en: 'Semester'
	String get semester => 'Semester';

	/// en: 'Credits'
	String get credits => 'Credits';

	/// en: 'Group'
	String get group => 'Group';

	/// en: 'Section'
	String get section => 'Section';

	/// en: 'Registration Date'
	String get registration_date => 'Registration Date';

	/// en: 'Status'
	String get status => 'Status';

	/// en: 'No requests found'
	String get no_requests => 'No requests found';

	/// en: 'Search students...'
	String get search_students => 'Search students...';

	/// en: 'All'
	String get filter_all => 'All';

	/// en: 'Pending'
	String get filter_pending => 'Pending';

	/// en: 'Approved'
	String get filter_approved => 'Approved';

	/// en: 'Rejected'
	String get filter_rejected => 'Rejected';

	/// en: 'Approve All'
	String get approve_all => 'Approve All';

	/// en: 'View Details'
	String get view_details => 'View Details';

	/// en: 'Advisor Name'
	String get advisor_name => 'Advisor Name';

	/// en: 'Assign'
	String get assign => 'Assign';

	/// en: 'Unassign'
	String get unassign => 'Unassign';

	/// en: 'Assigned'
	String get assigned => 'Assigned';

	/// en: 'Unassigned'
	String get unassigned => 'Unassigned';

	/// en: 'Save'
	String get save => 'Save';

	/// en: 'Cancel'
	String get cancel => 'Cancel';

	/// en: 'Registration approved successfully'
	String get success_approve => 'Registration approved successfully';

	/// en: 'Registration rejected'
	String get success_reject => 'Registration rejected';

	/// en: 'Advisor assigned successfully'
	String get success_assign => 'Advisor assigned successfully';

	/// en: 'Error loading data'
	String get error_loading => 'Error loading data';

	/// en: 'Invoice ID'
	String get invoice_id => 'Invoice ID';

	/// en: 'Date'
	String get invoice_date => 'Date';

	/// en: 'Amount'
	String get invoice_amount => 'Amount';

	/// en: 'Status'
	String get invoice_status => 'Status';

	/// en: 'Paid'
	String get invoice_paid => 'Paid';

	/// en: 'Unpaid'
	String get invoice_unpaid => 'Unpaid';

	/// en: 'Overdue'
	String get invoice_overdue => 'Overdue';

	/// en: 'Pay Now'
	String get pay_now => 'Pay Now';

	/// en: 'Payment Method'
	String get payment_method => 'Payment Method';

	/// en: 'Credit Card'
	String get credit_card => 'Credit Card';

	/// en: 'Fawry'
	String get fawry => 'Fawry';

	/// en: 'Bank Transfer'
	String get bank_transfer => 'Bank Transfer';

	/// en: 'Payment successful'
	String get payment_success => 'Payment successful';

	/// en: 'Payment failed'
	String get payment_error => 'Payment failed';

	/// en: 'Outstanding Balance'
	String get outstanding_balance => 'Outstanding Balance';

	/// en: 'Total Paid'
	String get total_paid => 'Total Paid';

	/// en: 'No invoices found'
	String get no_invoices => 'No invoices found';

	/// en: 'Tuition Fee'
	String get tuition_fee => 'Tuition Fee';

	/// en: 'Registration Fee'
	String get registration_fee => 'Registration Fee';

	/// en: 'Late Fee'
	String get late_fee => 'Late Fee';

	/// en: 'Total'
	String get total => 'Total';

	/// en: 'Semester ${semester}'
	String semester_label({required Object semester}) => 'Semester ${semester}';

	/// en: 'Academic Year'
	String get academic_year => 'Academic Year';

	/// en: 'Submit Request'
	String get submit_request => 'Submit Request';

	/// en: 'Request submitted successfully'
	String get request_submitted => 'Request submitted successfully';

	/// en: 'All'
	String get all => 'All';

	/// en: 'Loading...'
	String get loading => 'Loading...';

	/// en: 'Retry'
	String get retry => 'Retry';

	/// en: 'Academic Advisor'
	String get academic_advisor => 'Academic Advisor';

	/// en: 'Academic advisor assignments'
	String get advisor_assignment => _root.navigation.advisor_assignments;

	/// en: 'Advisor: ${name}'
	String advisor_requestadvisorfullname({required Object name}) => 'Advisor: ${name}';

	/// en: 'Advisor Updated Successfully'
	String get advisor_updated_successfully => 'Advisor Updated Successfully';

	/// en: 'Approved'
	String get approved_1 => 'Approved';

	/// en: 'Approved — Courses Registered'
	String get approved_courses_registered => 'Approved — Courses Registered';

	/// en: 'Awaiting Advisor Review'
	String get awaiting_advisor_review => 'Awaiting Advisor Review';

	/// en: 'Choose Schedules'
	String get choose_schedules => 'Choose Schedules';

	/// en: 'Confirm & Submit'
	String get confirm_submit => 'Confirm & Submit';

	/// en: 'CR'
	String get cr => 'CR';

	/// en: 'Dormitory Fee'
	String get dormitory_fee => 'Dormitory Fee';

	/// en: 'Download'
	String get download => 'Download';

	/// en: 'Due $date'
	String invoice_due_date({required Object date}) => 'Due ${date}';

	/// en: 'Error Loading Summary'
	String get error_loading_summary => 'Error Loading Summary';

	/// en: 'Exam Fee'
	String get exam_fee => 'Exam Fee';

	/// en: 'Failed to Load Invoices'
	String get failed_to_load_invoices => 'Failed to Load Invoices';

	/// en: 'Financial Portal'
	String get financial_portal => 'Financial Portal';

	/// en: 'Financial Summary'
	String get financial_summary => 'Financial Summary';

	/// en: 'Help'
	String get help => 'Help';

	/// en: 'History'
	String get history => 'History';

	/// en: 'Invoices'
	String get invoices => 'Invoices';

	/// en: 'Library Fee'
	String get library_fee => 'Library Fee';

	/// en: 'Manage your tuition and payments'
	String get manage_your_tuition_and_paymen => 'Manage your tuition and payments';

	/// en: 'MMM dd, yyyy'
	String get mmm_dd_yyyy => 'MMM dd, yyyy';

	/// en: 'My Invoices'
	String get my_invoices => 'My Invoices';

	/// en: 'Next: Pick Schedules'
	String get next_pick_schedules => 'Next: Pick Schedules';

	/// en: 'No Advisor'
	String get no_advisor => 'No Advisor';

	/// en: 'No Invoices Found'
	String get no_invoices_found => 'No Invoices Found';

	/// en: 'No Requests Found'
	String get no_requests_found => 'No Requests Found';

	/// en: 'No schedules available for this course'
	String get no_schedules_available_for_thi => 'No schedules available for this course';

	/// en: 'Edit plan note'
	String get edit_plan_note => 'Edit plan note';

	/// en: 'The student can read this note on their study plan.'
	String get plan_note_visibility => 'The student can read this note on their study plan.';

	/// en: 'Assigned Students'
	String get assigned_students => 'Assigned Students';

	/// en: 'No Students Found'
	String get no_students_found => 'No Students Found';

	/// en: 'Notes (Optional)'
	String get notes_optional => 'Notes (Optional)';

	/// en: 'Other'
	String get other => 'Other';

	/// en: 'Overdue'
	String get overdue => 'Overdue';

	/// en: 'Refunded'
	String get refunded => 'Refunded';

	/// en: 'Status unavailable'
	String get unknown_status => 'Status unavailable';

	/// en: 'Paid'
	String get paid => 'Paid';

	/// en: 'Partial'
	String get partial => 'Partial';

	/// en: 'Pay'
	String get pay => 'Pay';

	/// en: 'Pending Review'
	String get pending_review => 'Pending Review';

	/// en: 'Preparing PDF Statement...'
	String get preparing_pdf_statement => 'Preparing PDF Statement...';

	/// en: 'Registration Requests'
	String get registration_requests => 'Registration Requests';

	/// en: 'Remaining'
	String get remaining => 'Remaining';

	/// en: 'Request Rejected'
	String get request_rejected => 'Request Rejected';

	/// en: 'Reviewed on $value'
	String request_reviewed_at({required Object value}) => 'Reviewed on ${value}';

	/// en: 'Requested Courses'
	String get requested_courses => 'Requested Courses';

	/// en: 'Re-Register'
	String get reregister => 'Re-Register';

	/// en: 'Review Final Timetable'
	String get review_final_timetable => 'Review Final Timetable';

	/// en: 'Review Registration'
	String get review_registration => 'Review Registration';

	/// en: 'Room'
	String get room => 'Room';

	/// en: 'Sec'
	String get sec => 'Sec';

	/// en: 'Select the subjects you want to register'
	String get select_the_subjects_you_want_t => 'Select the subjects you want to register';

	/// en: 'Select Your Courses'
	String get select_your_courses => 'Select Your Courses';

	/// en: 'Selected Schedule Summary'
	String get selected_schedule_summary => 'Selected Schedule Summary';

	/// en: 'Semester: ${semester}'
	String semester_requestsemester({required Object semester}) => 'Semester: ${semester}';

	/// en: 'Sub'
	String get sub => 'Sub';

	/// en: '${count} Overdue'
	String summaryoverduecount_overdue({required Object count}) => '${count} Overdue';

	/// en: 'Total Invoices'
	String get total_invoices => 'Total Invoices';

	/// en: 'Unassigned Only'
	String get unassigned_only => 'Unassigned Only';

	/// en: 'Unpaid'
	String get unpaid => 'Unpaid';

	/// en: 'Withdrawn'
	String get withdrawn => 'Withdrawn';

	/// en: 'You have successfully registered your courses!'
	String get you_have_successfully_register => 'You have successfully registered your courses!';

	/// en: 'Your account is clear. No invoices found.'
	String get your_account_is_clearnno_invoi => 'Your account is clear. No invoices found.';

	/// en: 'No schedules available'
	String get no_schedules_available => 'No schedules available';

	/// en: 'Registration successful!'
	String get registration_success_message => 'Registration successful!';

	/// en: 'Advisor: ${name}'
	String advisor_name_label({required Object name}) => 'Advisor: ${name}';

	/// en: 'Semester: ${semester}'
	String semester_label_with_value({required Object semester}) => 'Semester: ${semester}';
}

// Path: shared
class TranslationsSharedEn {
	TranslationsSharedEn.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Notifications'
	String get notifications => 'Notifications';

	/// en: 'No Notifications Yet'
	String get no_notifications_yet => 'No Notifications Yet';

	/// en: 'No new notifications'
	String get notifications_empty => 'No new notifications';

	/// en: 'Security Settings'
	String get security_title => 'Security Settings';

	/// en: 'Biometrics'
	String get biometrics_title => 'Biometrics';

	/// en: 'Fingerprint'
	String get fingerprint => 'Fingerprint';

	/// en: 'Face ID'
	String get face_id => 'Face ID';

	/// en: 'Enable Biometrics'
	String get enable_biometrics => 'Enable Biometrics';

	/// en: 'Active Sessions'
	String get sessions_title => 'Active Sessions';

	/// en: 'Current Session'
	String get current_session => 'Current Session';

	/// en: 'End Session'
	String get end_session => 'End Session';

	/// en: 'End All Sessions'
	String get end_all_sessions => 'End All Sessions';

	/// en: 'Device'
	String get device => 'Device';

	/// en: 'Location'
	String get location => 'Location';

	/// en: 'Last Active'
	String get last_active => 'Last Active';

	/// en: 'Support & Help'
	String get support_title => 'Support & Help';

	/// en: 'Contact Us'
	String get contact_us => 'Contact Us';

	/// en: 'Email Us'
	String get email_us => 'Email Us';

	/// en: 'Call Us'
	String get call_us => 'Call Us';

	/// en: 'WhatsApp'
	String get whatsapp => 'WhatsApp';

	/// en: 'FAQ'
	String get faq => 'FAQ';

	/// en: 'Report an Issue'
	String get report_issue => 'Report an Issue';

	/// en: 'Tutorials & Guides'
	String get tutorials_title => 'Tutorials & Guides';

	/// en: 'Forums'
	String get forums_title => 'Forums';

	/// en: 'Create Post'
	String get create_post => 'Create Post';

	/// en: 'Search forums...'
	String get search_forums => 'Search forums...';

	/// en: 'No posts found'
	String get no_posts => 'No posts found';

	/// en: 'Loading...'
	String get transition_title => 'Loading...';

	/// en: 'Coming Soon'
	String get placeholder_title => 'Coming Soon';

	/// en: 'This section is under development'
	String get placeholder_subtitle => 'This section is under development';

	/// en: 'Coming Soon'
	String get coming_soon => 'Coming Soon';

	/// en: 'This feature is under development'
	String get under_development => 'This feature is under development';

	/// en: 'Back'
	String get back => 'Back';

	/// en: 'Retry'
	String get retry => 'Retry';

	/// en: 'Loading...'
	String get loading => 'Loading...';

	/// en: 'Error'
	String get error => 'Error';

	/// en: 'Close'
	String get close => 'Close';

	/// en: 'Cancel'
	String get cancel => 'Cancel';

	/// en: 'Confirm'
	String get confirm => 'Confirm';

	/// en: 'Save'
	String get save => 'Save';

	/// en: 'Delete'
	String get delete => 'Delete';

	/// en: 'Edit'
	String get edit => 'Edit';

	/// en: 'Active Sessions'
	String get active_sessions => 'Active Sessions';

	/// en: 'Authentication'
	String get authentication => 'Authentication';

	/// en: 'Biometric Login'
	String get biometric_login => 'Biometric Login';

	/// en: 'Call Hotline'
	String get call_hotline => 'Call Hotline';

	/// en: 'Change Password'
	String get change_password => 'Change Password';

	/// en: 'Device Management'
	String get device_management => 'Device Management';

	/// en: 'Email Support'
	String get email_support => 'Email Support';

	/// en: 'Financial Aid'
	String get financial_aid => 'Financial Aid';

	/// en: 'Forums'
	String get forums => 'Forums';

	/// en: 'Library'
	String get library => 'Library';

	/// en: 'Log Out'
	String get logout => 'Log Out';

	/// en: 'Manage logged-in devices'
	String get manage_logged_in_devices => 'Manage logged-in devices';

	/// en: 'Members'
	String get members => 'Members';

	/// en: 'Please Wait...'
	String get please_wait => 'Please Wait...';

	/// en: 'Protect account with 2FA'
	String get protect_account_with_2fa => 'Protect account with 2FA';

	/// en: 'Security'
	String get security => 'Security';

	/// en: 'Student Affairs'
	String get student_affairs => 'Student Affairs';

	/// en: 'Support'
	String get support => 'Support';

	/// en: 'This feature is under development'
	String get this_feature_is_under_developm => 'This feature is under development';

	/// en: 'Threads'
	String get threads => 'Threads';

	/// en: 'Tutorials'
	String get tutorials => 'Tutorials';

	/// en: 'Two-Factor Authentication'
	String get twofactor_auth => 'Two-Factor Authentication';

	/// en: 'Update your login credentials'
	String get update_your_login_credentials => 'Update your login credentials';

	/// en: 'Use fingerprint or Face ID'
	String get use_fingerprint_or_face_id => 'Use fingerprint or Face ID';

	/// en: 'View Active Sessions'
	String get view_active_sessions => 'View Active Sessions';

	/// en: 'Biometrics'
	String get biometrics => 'Biometrics';

	/// en: 'Sessions'
	String get sessions => 'Sessions';

	/// en: 'Security'
	String get security_section => 'Security';

	/// en: 'Support'
	String get support_section => 'Support';

	/// en: 'Contact Us'
	String get contact_us_section => 'Contact Us';

	/// en: 'Tutorials'
	String get tutorials_section => 'Tutorials';

	/// en: 'Forums'
	String get forums_section => 'Forums';

	/// en: 'No New Notifications'
	String get no_new_notifications => 'No New Notifications';

	/// en: 'Security Access'
	String get security_access => 'Security Access';

	late final TranslationsSharedTutorialGuidesEn tutorial_guides = TranslationsSharedTutorialGuidesEn.internal(_root);

	/// en: 'Load more notifications'
	String get notifications_load_more => 'Load more notifications';

	/// en: 'Retry loading notifications'
	String get notifications_retry => 'Retry loading notifications';

	/// en: 'Your notification could not be updated. Please try again.'
	String get notifications_update_failed => 'Your notification could not be updated. Please try again.';
}

// Path: students
class TranslationsStudentsEn {
	TranslationsStudentsEn.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Digital ID Card'
	String get digital_id_title => 'Digital ID Card';

	/// en: 'Student Name'
	String get student_name => 'Student Name';

	/// en: 'Student ID'
	String get student_id => 'Student ID';

	/// en: 'College'
	String get college => 'College';

	/// en: 'Department'
	String get department => 'Department';

	/// en: 'Level'
	String get level => 'Level';

	/// en: 'GPA'
	String get gpa => 'GPA';

	/// en: 'Credits'
	String get credits => 'Credits';

	/// en: 'Verified'
	String get verified => 'Verified';

	/// en: 'Horus University'
	String get university => 'Horus University';

	/// en: 'Download ID'
	String get download_id => 'Download ID';

	/// en: 'Share ID'
	String get share_id => 'Share ID';

	/// en: 'QR Code'
	String get qr_code => 'QR Code';

	/// en: 'Scan to verify'
	String get scan_to_verify => 'Scan to verify';

	/// en: 'ID Theme'
	String get id_theme => 'ID Theme';

	/// en: 'Classic'
	String get classic_theme => 'Classic';

	/// en: 'Gradient'
	String get gradient_theme => 'Gradient';

	/// en: 'Holographic'
	String get holographic_theme => 'Holographic';

	/// en: 'Dark Matter'
	String get dark_matter_theme => 'Dark Matter';

	/// en: 'Neon Pulse'
	String get neon_pulse_theme => 'Neon Pulse';

	/// en: 'Aurora'
	String get aurora_theme => 'Aurora';

	/// en: 'Academic'
	String get academic_section => 'Academic';

	/// en: 'Enrollment'
	String get enrollment_section => 'Enrollment';

	/// en: 'Utilities'
	String get utilities_section => 'Utilities';

	/// en: 'Transcript'
	String get transcript => 'Transcript';

	/// en: 'Academic Progress'
	String get progress => 'Academic Progress';

	/// en: 'Degree Plan'
	String get action_plan => 'Degree Plan';

	/// en: 'Subject Results'
	String get subject_results => 'Subject Results';

	/// en: 'Grades'
	String get grades => 'Grades';

	/// en: 'Courses'
	String get courses => 'Courses';

	/// en: 'Schedule'
	String get schedule => 'Schedule';

	/// en: 'Exam Schedule'
	String get exam_schedule => 'Exam Schedule';

	/// en: 'Attendance'
	String get attendance => 'Attendance';

	/// en: 'Registration'
	String get registration => 'Registration';

	/// en: 'Invoices'
	String get invoices => 'Invoices';

	/// en: 'Payment'
	String get payment => 'Payment';

	/// en: 'Tutorials'
	String get tutorials => 'Tutorials';

	/// en: 'Security'
	String get security => 'Security';

	/// en: 'Forums'
	String get forums => 'Forums';

	/// en: 'Support'
	String get support => 'Support';

	/// en: 'Notifications'
	String get notifications => 'Notifications';

	/// en: 'Digital ID'
	String get digital_id => 'Digital ID';

	/// en: 'No lectures today'
	String get no_lectures_today => 'No lectures today';

	/// en: 'View Full Schedule'
	String get view_full_schedule => 'View Full Schedule';

	/// en: 'Quick Stats'
	String get quick_stats => 'Quick Stats';

	/// en: 'GPA'
	String get gpa_label => 'GPA';

	/// en: 'Level'
	String get level_label => 'Level';

	/// en: 'Credits'
	String get credits_label => 'Credits';

	/// en: 'Upcoming Exams'
	String get upcoming_exams => 'Upcoming Exams';

	/// en: 'Recent Grades'
	String get recent_grades => 'Recent Grades';

	/// en: 'All'
	String get all => 'All';

	/// en: 'Loading...'
	String get loading => 'Loading...';

	/// en: 'Error'
	String get error => 'Error';

	/// en: 'Retry'
	String get retry => 'Retry';

	/// en: 'Back'
	String get back => 'Back';

	/// en: 'Academic'
	String get academic => 'Academic';

	/// en: 'Access Logs'
	String get access_logs => 'Access Logs';

	/// en: 'Active'
	String get active => 'Active';

	/// en: 'Artificial Intelligence'
	String get artificial_intelligence => 'Artificial Intelligence';

	/// en: 'Copy'
	String get copy => 'Copy';

	/// en: 'Daily Schedule'
	String get daily_schedule => 'Daily Schedule';

	/// en: 'Download'
	String get download => 'Download';

	/// en: 'Enrollment & Finance'
	String get enrollment_finance => 'Enrollment & Finance';

	/// en: 'Horus University'
	String get horus_university => 'Horus University';

	/// en: 'Horus University'
	String get horus_university_1 => 'Horus University';

	/// en: 'ID No.'
	String get id_no => 'ID No.';

	/// en: 'Identity Active & Secure'
	String get identity_active_secure => 'Identity Active & Secure';

	/// en: 'NFC Pass'
	String get nfc_pass => 'NFC Pass';

	/// en: 'Offline Copy'
	String get offline_copy => 'Offline Copy';

	/// en: 'Scan for Secure Access'
	String get scan_for_secure_access => 'Scan for Secure Access';

	/// en: 'Send'
	String get send => 'Send';

	/// en: 'Settings'
	String get settings => 'Settings';

	/// en: 'Share Identity'
	String get share_identity => 'Share Identity';

	/// en: 'Smart Digital ID'
	String get smart_digital_id => 'Smart Digital ID';

	/// en: 'Digital ID details are not available for this account.'
	String get id_unavailable => 'Digital ID details are not available for this account.';

	/// en: 'Status'
	String get status => 'Status';

	/// en: 'Student'
	String get student => 'Student';

	/// en: 'Utilities'
	String get utilities => 'Utilities';
}

// Path: extracted
class TranslationsExtractedEn {
	TranslationsExtractedEn.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Change Profile Photo'
	String get change_profile_photo => 'Change Profile Photo';

	/// en: 'Take Photo'
	String get take_photo => 'Take Photo';

	/// en: 'Choose from Gallery'
	String get choose_from_gallery => 'Choose from Gallery';

	/// en: 'Remove Photo'
	String get remove_photo => 'Remove Photo';

	/// en: 'Save'
	String get save => 'Save';

	/// en: 'User'
	String get user => 'User';

	/// en: 'Personal Info'
	String get personal_info => 'Personal Info';

	/// en: 'Full Name'
	String get full_name => 'Full Name';

	/// en: 'Required'
	String get required => 'Required';

	/// en: 'Email'
	String get email => 'Email';

	/// en: 'Phone Number'
	String get phone_number => 'Phone Number';

	/// en: 'National ID'
	String get national_id => 'National ID';

	/// en: 'About Me'
	String get about_me => 'About Me';

	/// en: 'Write something about yourself...'
	String get write_something_about_yourself => 'Write something about yourself...';

	/// en: 'Account Info'
	String get account_info => 'Account Info';

	/// en: 'Role'
	String get role => 'Role';

	/// en: 'Account Status'
	String get account_status => 'Account Status';

	/// en: 'Active'
	String get active => 'Active';

	/// en: 'Save Changes'
	String get save_changes => 'Save Changes';

	/// en: 'Account'
	String get account => 'Account';

	/// en: 'Appearance'
	String get appearance => 'Appearance';

	/// en: 'Notifications'
	String get notifications => 'Notifications';

	/// en: 'Language & Region'
	String get language_region => 'Language & Region';

	/// en: 'Support & Feedback'
	String get support_feedback => 'Support & Feedback';

	/// en: 'About'
	String get about => 'About';

	/// en: 'Edit Profile'
	String get edit_profile => 'Edit Profile';

	/// en: 'Update your personal info and photo'
	String get update_your_personal_info_and_photo => 'Update your personal info and photo';

	/// en: 'Password Recovery'
	String get password_recovery => 'Password Recovery';

	/// en: 'Send password recovery link to your email'
	String get send_password_recovery_link_to_your_emai => 'Send password recovery link to your email';

	/// en: 'Dark Mode'
	String get dark_mode => 'Dark Mode';

	/// en: 'Toggle between dark and light mode'
	String get toggle_between_dark_and_light_mode => 'Toggle between dark and light mode';

	/// en: 'UI Style'
	String get ui_style => 'UI Style';

	/// en: 'Current: Glass Design'
	String get current_glass_design => 'Current: Glass Design';

	/// en: 'Current: Classic Design'
	String get current_classic_design => 'Current: Classic Design';

	/// en: 'Switch'
	String get kSwitch => 'Switch';

	/// en: 'Battery Saver Mode'
	String get battery_saver_mode => 'Battery Saver Mode';

	/// en: 'Disable complex visual effects'
	String get disable_complex_visual_effects => 'Disable complex visual effects';

	/// en: 'App Notifications'
	String get app_notifications => 'App Notifications';

	/// en: 'Notifications are active'
	String get notifications_are_active => 'Notifications are active';

	/// en: 'Notifications are off'
	String get notifications_are_off => 'Notifications are off';

	/// en: 'Notification Center'
	String get notification_center => 'Notification Center';

	/// en: 'View all your notifications'
	String get view_all_your_notifications => 'View all your notifications';

	/// en: 'Test Notification'
	String get test_notification => 'Test Notification';

	/// en: 'Send a test notification'
	String get send_a_test_notification => 'Send a test notification';

	/// en: 'Test notification sent!'
	String get test_notification_sent => 'Test notification sent!';

	/// en: 'App Language'
	String get app_language => 'App Language';

	/// en: 'Support Center'
	String get support_center => 'Support Center';

	/// en: 'Get help and resolve any issues'
	String get get_help_and_resolve_any_issues => 'Get help and resolve any issues';

	/// en: 'Send Feedback'
	String get send_feedback => 'Send Feedback';

	/// en: 'Share your thoughts to help improve the app'
	String get share_your_thoughts_to_help_improve_the_ => 'Share your thoughts to help improve the app';

	/// en: 'Rate the App'
	String get rate_the_app => 'Rate the App';

	/// en: '⭐ Your support matters'
	String get your_support_matters => '⭐ Your support matters';

	/// en: 'Thank you for your support! 🎉'
	String get thank_you_for_your_support => 'Thank you for your support! 🎉';

	/// en: 'About App'
	String get about_app => 'About App';

	/// en: 'Version details and developer info'
	String get version_details_and_developer_info => 'Version details and developer info';

	/// en: 'Privacy Policy'
	String get privacy_policy => 'Privacy Policy';

	/// en: 'Terms and rules for data usage'
	String get terms_and_rules_for_data_usage => 'Terms and rules for data usage';

	/// en: 'Log Out'
	String get log_out => 'Log Out';

	/// en: 'How can we help you?'
	String get how_can_we_help_you => 'How can we help you?';

	/// en: 'Email Support'
	String get email_support => 'Email Support';

	/// en: 'Call Hotline'
	String get call_hotline => 'Call Hotline';

	/// en: 'Chat with us on WhatsApp'
	String get chat_with_us_on_whatsapp => 'Chat with us on WhatsApp';

	/// en: 'Your opinion helps us improve'
	String get your_opinion_helps_us_improve => 'Your opinion helps us improve';

	/// en: 'Write your feedback here...'
	String get write_your_feedback_here => 'Write your feedback here...';

	/// en: '✅ Thank you! Feedback submitted.'
	String get thank_you_feedback_submitted => '✅ Thank you! Feedback submitted.';

	/// en: 'Submit Feedback'
	String get submit_feedback => 'Submit Feedback';

	/// en: 'Departments'
	String get departments => 'Departments';

	/// en: 'Students'
	String get students => 'Students';

	/// en: 'Est.'
	String get est => 'Est.';

	/// en: 'Add Department'
	String get add_department => 'Add Department';

	/// en: 'Add New Department'
	String get add_new_department => 'Add New Department';

	/// en: 'Department Name (EN)'
	String get department_name_en => 'Department Name (EN)';

	/// en: 'Department Name (AR)'
	String get department_name_ar => 'Department Name (AR)';

	/// en: 'Department Code'
	String get department_code => 'Department Code';

	/// en: 'Description'
	String get description => 'Description';

	/// en: 'Cancel'
	String get cancel => 'Cancel';

	/// en: 'Add'
	String get add => 'Add';

	/// en: 'Staff'
	String get staff => 'Staff';

	/// en: 'Building'
	String get building => 'Building';

	/// en: 'Assistant Head'
	String get assistant_head => 'Assistant Head';

	/// en: 'No Assistant Assigned'
	String get no_assistant_assigned => 'No Assistant Assigned';

	/// en: 'Please assign an assistant head for the department'
	String get please_assign_an_assistant_head_for_the_ => 'Please assign an assistant head for the department';

	/// en: 'Add Staff'
	String get add_staff => 'Add Staff';

	/// en: 'No faculty members assigned'
	String get no_faculty_members_assigned => 'No faculty members assigned';

	/// en: 'Add Faculty'
	String get add_faculty => 'Add Faculty';

	/// en: 'Head'
	String get head => 'Head';

	/// en: 'Asst.'
	String get asst => 'Asst.';

	/// en: 'Remove'
	String get remove => 'Remove';

	/// en: 'Add Faculty Member'
	String get add_faculty_member => 'Add Faculty Member';

	/// en: 'Confirm Removal'
	String get confirm_removal => 'Confirm Removal';

	/// en: 'Remove ${staff_fullName} from this department?'
	String remove_stafffullname_from_this_department({required Object staff_fullName}) => 'Remove ${staff_fullName} from this department?';

	/// en: 'Roles Management'
	String get roles_management => 'Roles Management';

	/// en: 'Merge Roles'
	String get merge_roles => 'Merge Roles';

	/// en: 'Create Role'
	String get create_role => 'Create Role';

	/// en: 'Search roles...'
	String get search_roles => 'Search roles...';

	/// en: 'Custom'
	String get custom => 'Custom';

	/// en: 'No results'
	String get no_results => 'No results';

	/// en: 'No roles'
	String get no_roles => 'No roles';

	/// en: 'No custom roles yet'
	String get no_custom_roles_yet => 'No custom roles yet';

	/// en: 'Create a new role or merge two roles'
	String get create_a_new_role_or_merge_two_roles => 'Create a new role or merge two roles';

	/// en: 'Create'
	String get create => 'Create';

	/// en: 'Merge'
	String get merge => 'Merge';

	/// en: 'Could not load custom roles'
	String get could_not_load_custom_roles => 'Could not load custom roles';

	/// en: 'Make sure "roles" table exists in Supabase'
	String get make_sure_roles_table_exists_in_supabase => 'Make sure "roles" table exists in Supabase';

	/// en: 'Create New Role'
	String get create_new_role => 'Create New Role';

	/// en: 'Name (English)'
	String get name_english => 'Name (English)';

	/// en: 'Name (Arabic)'
	String get name_arabic => 'Name (Arabic)';

	/// en: 'Category'
	String get category => 'Category';

	/// en: 'Description (English)'
	String get description_english => 'Description (English)';

	/// en: 'Description (Arabic)'
	String get description_arabic => 'Description (Arabic)';

	/// en: 'Permissions'
	String get permissions => 'Permissions';

	/// en: 'Role created'
	String get role_created => 'Role created';

	/// en: 'Merge Two Roles'
	String get merge_two_roles => 'Merge Two Roles';

	/// en: 'Select two roles to combine their permissions'
	String get select_two_roles_to_combine_their_permis => 'Select two roles to combine their permissions';

	/// en: 'First Role'
	String get first_role => 'First Role';

	/// en: 'Second Role'
	String get second_role => 'Second Role';

	/// en: 'Merged Role Name (English)'
	String get merged_role_name_english => 'Merged Role Name (English)';

	/// en: 'Merged Role Name (Arabic)'
	String get merged_role_name_arabic => 'Merged Role Name (Arabic)';

	/// en: 'Merged Permissions Preview'
	String get merged_permissions_preview => 'Merged Permissions Preview';

	/// en: 'Roles merged successfully'
	String get roles_merged_successfully => 'Roles merged successfully';

	/// en: 'Edit Role'
	String get edit_role => 'Edit Role';

	/// en: 'Role updated'
	String get role_updated => 'Role updated';

	/// en: 'Delete Role'
	String get delete_role => 'Delete Role';

	/// en: 'Delete "${role_nameEn}"? This cannot be undone.'
	String delete_role_rolenameen_this_cannot_be_undone({required Object role_nameEn}) => 'Delete "${role_nameEn}"? This cannot be undone.';

	/// en: 'Delete'
	String get delete => 'Delete';

	/// en: 'Leadership'
	String get leadership => 'Leadership';

	/// en: 'Teaching'
	String get teaching => 'Teaching';

	/// en: 'Student Affairs'
	String get student_affairs => 'Student Affairs';

	/// en: 'Facilities'
	String get facilities => 'Facilities';

	/// en: 'External'
	String get external => 'External';

	/// en: 'Permissions:'
	String get permissions_1 => 'Permissions:';

	/// en: 'MERGED'
	String get merged => 'MERGED';

	/// en: 'User Details'
	String get user_details => 'User Details';

	/// en: 'Quick Actions'
	String get quick_actions => 'Quick Actions';

	/// en: 'Verification'
	String get verification => 'Verification';

	/// en: 'Ban Management'
	String get ban_management => 'Ban Management';

	/// en: 'Tags'
	String get tags => 'Tags';

	/// en: 'Warning Level'
	String get warning_level => 'Warning Level';

	/// en: 'Danger Zone'
	String get danger_zone => 'Danger Zone';

	/// en: 'Verified'
	String get verified => 'Verified';

	/// en: 'Banned'
	String get banned => 'Banned';

	/// en: 'Deactivate'
	String get deactivate => 'Deactivate';

	/// en: 'Activate'
	String get activate => 'Activate';

	/// en: 'Unverify'
	String get unverify => 'Unverify';

	/// en: 'Verify'
	String get verify => 'Verify';

	/// en: 'Unban'
	String get unban => 'Unban';

	/// en: 'Ban'
	String get ban => 'Ban';

	/// en: 'Account Verified'
	String get account_verified => 'Account Verified';

	/// en: 'Not Verified'
	String get not_verified => 'Not Verified';

	/// en: 'User identity has been verified'
	String get user_identity_has_been_verified => 'User identity has been verified';

	/// en: 'Identity not yet verified'
	String get identity_not_yet_verified => 'Identity not yet verified';

	/// en: 'User Banned'
	String get user_banned => 'User Banned';

	/// en: 'Not Banned'
	String get not_banned => 'Not Banned';

	/// en: 'User cannot access the system'
	String get user_cannot_access_the_system => 'User cannot access the system';

	/// en: 'User has normal access'
	String get user_has_normal_access => 'User has normal access';

	/// en: 'No tags assigned'
	String get no_tags_assigned => 'No tags assigned';

	/// en: 'Add Tag'
	String get add_tag => 'Add Tag';

	/// en: 'Current Level'
	String get current_level => 'Current Level';

	/// en: 'Created'
	String get created => 'Created';

	/// en: 'Last Login'
	String get last_login => 'Last Login';

	/// en: 'Nationality'
	String get nationality => 'Nationality';

	/// en: 'Soft Delete (Deactivate)'
	String get soft_delete_deactivate => 'Soft Delete (Deactivate)';

	/// en: 'Permanently Delete'
	String get permanently_delete => 'Permanently Delete';

	/// en: 'Verify Account'
	String get verify_account => 'Verify Account';

	/// en: 'Remove Verification'
	String get remove_verification => 'Remove Verification';

	/// en: 'Verify ${user_fullName}'
	String verify_userfullname({required Object user_fullName}) => 'Verify ${user_fullName}';

	/// en: 'Remove verification from ${user_fullName}?'
	String remove_verification_from_userfullname({required Object user_fullName}) => 'Remove verification from ${user_fullName}?';

	/// en: 'Ban User'
	String get ban_user => 'Ban User';

	/// en: 'Unban User'
	String get unban_user => 'Unban User';

	/// en: 'Ban ${user_fullName}? They will lose system access.'
	String ban_userfullname_they_will_lose_system_access({required Object user_fullName}) => 'Ban ${user_fullName}? They will lose system access.';

	/// en: 'Unban ${user_fullName}?'
	String unban_userfullname({required Object user_fullName}) => 'Unban ${user_fullName}?';

	/// en: 'Warning level set to ${level}'
	String warning_level_set_to_level({required Object level}) => 'Warning level set to ${level}';

	/// en: 'Tag removed'
	String get tag_removed => 'Tag removed';

	/// en: 'Tag name'
	String get tag_name => 'Tag name';

	/// en: 'Permanent Delete'
	String get permanent_delete => 'Permanent Delete';

	/// en: 'Soft Delete'
	String get soft_delete => 'Soft Delete';

	/// en: 'Permanently delete ${user_fullName}? This cannot be undone!'
	String permanently_delete_userfullname_this_cannot_be_undone({required Object user_fullName}) => 'Permanently delete ${user_fullName}? This cannot be undone!';

	/// en: 'Deactivate ${user_fullName}'
	String deactivate_userfullname({required Object user_fullName}) => 'Deactivate ${user_fullName}';

	/// en: 'Institution'
	String get institution => 'Institution';

	/// en: 'Select College'
	String get select_college => 'Select College';

	/// en: 'College is required'
	String get college_is_required => 'College is required';

	/// en: 'Select Department'
	String get select_department => 'Select Department';

	/// en: 'Department is required'
	String get department_is_required => 'Department is required';

	/// en: 'OUT OF ${max}'
	String out_of_max({required Object max}) => 'OUT OF ${max}';

	/// en: 'Exceeding'
	String get exceeding => 'Exceeding';

	/// en: 'Top 5%'
	String get top_5 => 'Top 5%';

	/// en: 'Total'
	String get total => 'Total';

	/// en: 'Grade'
	String get grade => 'Grade';

	/// en: 'MMM dd, yyyy'
	String get mmm_dd_yyyy => 'MMM dd, yyyy';

	/// en: 'No projects available yet'
	String get no_projects_available_yet => 'No projects available yet';

	/// en: 'Details'
	String get details => 'Details';

	/// en: 'Completed'
	String get completed => 'Completed';

	/// en: 'Paused'
	String get paused => 'Paused';

	/// en: 'Cancelled'
	String get cancelled => 'Cancelled';

	/// en: 'Faculty Members'
	String get faculty_members => 'Faculty Members';

	/// en: 'Please assign an assistant head for the department'
	String get please_assign_an_assistant_head_for_the => 'Please assign an assistant head for the department';

	/// en: 'Roles'
	String get roles => 'Roles';

	/// en: 'Permissions'
	String get permissions_2 => 'Permissions';

	/// en: 'Academic Leadership'
	String get academic_leadership => 'Academic Leadership';

	/// en: 'Manage Grades'
	String get manage_grades => 'Manage Grades';

	/// en: 'Manage Attendance'
	String get manage_attendance => 'Manage Attendance';

	/// en: 'Manage TAs'
	String get manage_tas => 'Manage TAs';

	/// en: 'Loading Profile...'
	String get loading_profile => 'Loading Profile...';

	/// en: 'Manage Groups'
	String get manage_groups => 'Manage Groups';

	/// en: 'Upload Materials'
	String get upload_materials => 'Upload Materials';

	/// en: 'Professor Chat'
	String get professor_chat => 'Professor Chat';

	/// en: 'Manage Courses'
	String get manage_courses => 'Manage Courses';

	/// en: 'Manage Schedules'
	String get manage_schedules => 'Manage Schedules';

	/// en: 'Approve Enrollments'
	String get approve_enrollments => 'Approve Enrollments';

	/// en: 'Announcements'
	String get announcements => 'Announcements';

	/// en: 'Manage Enrollments'
	String get manage_enrollments => 'Manage Enrollments';

	/// en: 'Academic Advising'
	String get academic_advising => 'Academic Advising';

	/// en: 'Manage Library'
	String get manage_library => 'Manage Library';

	/// en: 'Student Records'
	String get student_records => 'Student Records';

	/// en: 'Manage Users'
	String get manage_users => 'Manage Users';

	/// en: 'Manage Colleges'
	String get manage_colleges => 'Manage Colleges';

	/// en: 'Manage Departments'
	String get manage_departments => 'Manage Departments';

	/// en: 'Audit Logs'
	String get audit_logs => 'Audit Logs';

	/// en: 'Manage Roles'
	String get manage_roles => 'Manage Roles';

	/// en: 'Finances'
	String get finances => 'Finances';

	/// en: 'You do not have permission to access this section'
	String get you_do_not_have_permission_to_access_this_section => 'You do not have permission to access this section';

	/// en: 'Personal Details'
	String get personal_details => 'Personal Details';

	/// en: 'Account Credentials'
	String get account_credentials => 'Account Credentials';

	/// en: 'Roles & Permissions'
	String get roles_permissions => 'Roles & Permissions';

	/// en: 'Academic Affiliation'
	String get academic_affiliation => 'Academic Affiliation';

	/// en: 'Gender'
	String get gender => 'Gender';

	/// en: 'Male'
	String get male => 'Male';

	/// en: 'Female'
	String get female => 'Female';

	/// en: 'Enter prefix only (e.g., ahmed123)'
	String get enter_prefix_only => 'Enter prefix only (e.g., ahmed123)';

	/// en: 'Previous'
	String get previous => 'Previous';

	/// en: 'Create Account'
	String get create_account => 'Create Account';

	/// en: 'Next'
	String get next => 'Next';

	/// en: 'About College'
	String get about_college => 'About College';

	/// en: 'Origins & Roots'
	String get origins_roots => 'Origins & Roots';

	/// en: 'Vision & Mission'
	String get vision_mission => 'Vision & Mission';

	/// en: 'Strategic Goals'
	String get strategic_goals => 'Strategic Goals';

	/// en: 'Faculty Management'
	String get faculty_management => 'Faculty Management';

	/// en: 'Faculty & Staff'
	String get faculty_staff => 'Faculty & Staff';

	/// en: 'No staff registered yet'
	String get no_staff_registered_yet => 'No staff registered yet';

	/// en: 'Scientific Departments'
	String get scientific_departments => 'Scientific Departments';

	/// en: 'Posted Successfully!'
	String get posted_successfully => 'Posted Successfully!';

	/// en: 'Your post is now live on the feed'
	String get your_post_is_now_live_on_the_feed => 'Your post is now live on the feed';

	/// en: 'Create Post'
	String get create_post => 'Create Post';

	/// en: 'Post'
	String get post => 'Post';

	/// en: 'As College'
	String get as_college => 'As College';

	/// en: 'Public'
	String get public => 'Public';

	/// en: 'Mention College/Dept'
	String get mention_collegedept => 'Mention College/Dept';

	/// en: 'Dept'
	String get dept => 'Dept';

	/// en: 'What's on your mind?'
	String get whats_on_your_mind => 'What\'s on your mind?';

	/// en: 'Paste link here...'
	String get paste_link_here => 'Paste link here...';

	/// en: 'Add to your post'
	String get add_to_your_post => 'Add to your post';

	/// en: 'en'
	String get en => 'en';

	/// en: 'News'
	String get news => 'News';

	/// en: 'Edit Post'
	String get edit_post => 'Edit Post';

	/// en: 'Write something...'
	String get write_something => 'Write something...';

	/// en: 'Share your thoughts to help improve the system'
	String get share_your_thoughts_to_help_improve_the => 'Share your thoughts to help improve the system';

	/// en: 'System'
	String get system_appearance => 'System';

	/// en: 'Mark all as read'
	String get mark_all_as_read => 'Mark all as read';

	/// en: 'Read'
	String get read => 'Read';

	/// en: 'Unread'
	String get unread => 'Unread';

	/// en: 'Profile saved successfully.'
	String get profile_saved_successfully => 'Profile saved successfully.';

	/// en: 'Profile photo updated.'
	String get profile_photo_updated => 'Profile photo updated.';

	/// en: 'Remove ${staff_fullName} from this department?'
	String remove_staff_fullname_from_this_departme({required Object staff_fullName}) => 'Remove ${staff_fullName} from this department?';

	/// en: 'Delete "${role_nameEn}"? This cannot be undone.'
	String delete_role_nameen_this_cannot_be_undone({required Object role_nameEn}) => 'Delete "${role_nameEn}"? This cannot be undone.';

	/// en: 'Unban ${user_fullName}?'
	String unban_user_fullname({required Object user_fullName}) => 'Unban ${user_fullName}?';

	/// en: 'Verify ${user_fullName}'
	String verify_user_fullname({required Object user_fullName}) => 'Verify ${user_fullName}';

	/// en: 'Ban ${user_fullName}? They will lose system access.'
	String ban_user_fullname_they_will_lose_system_({required Object user_fullName}) => 'Ban ${user_fullName}? They will lose system access.';

	/// en: 'Remove verification from ${user_fullName}?'
	String remove_verification_from_user_fullname({required Object user_fullName}) => 'Remove verification from ${user_fullName}?';

	/// en: 'Deactivate ${user_fullName}'
	String deactivate_user_fullname({required Object user_fullName}) => 'Deactivate ${user_fullName}';

	/// en: 'Permanently delete ${user_fullName}? This cannot be undone!'
	String permanently_delete_user_fullname_this_ca({required Object user_fullName}) => 'Permanently delete ${user_fullName}? This cannot be undone!';
}

// Path: messaging
class TranslationsMessagingEn {
	TranslationsMessagingEn.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'GIFs'
	String get gifs => 'GIFs';

	/// en: 'Voice call'
	String get voice_call => 'Voice call';

	/// en: 'Video call'
	String get video_call => 'Video call';

	/// en: 'Chats'
	String get title => 'Chats';

	/// en: 'Your conversations will appear here.'
	String get no_conversations => 'Your conversations will appear here.';

	/// en: 'This conversation is unavailable or you are no longer a member.'
	String get unavailable => 'This conversation is unavailable or you are no longer a member.';

	/// en: 'No messages yet. Start the conversation.'
	String get no_messages => 'No messages yet. Start the conversation.';

	/// en: 'Write a message'
	String get message_hint => 'Write a message';

	/// en: 'Your message could not be sent. Check your connection and try again.'
	String get send_failed => 'Your message could not be sent. Check your connection and try again.';

	/// en: 'Load earlier messages'
	String get load_older => 'Load earlier messages';

	/// en: 'Refresh messages'
	String get refresh => 'Refresh messages';

	/// en: 'Load more conversations'
	String get load_more => 'Load more conversations';

	/// en: 'Unread'
	String get unread => 'Unread';

	/// en: 'You'
	String get you => 'You';

	/// en: 'Conversation information is unavailable.'
	String get info_unavailable => 'Conversation information is unavailable.';

	/// en: 'Members: ${count}'
	String participant_count({required Object count}) => 'Members: ${count}';

	/// en: 'New message'
	String get new_message => 'New message';

	/// en: 'Search college members'
	String get people_search => 'Search college members';

	/// en: 'Role'
	String get people_role => 'Role';

	/// en: 'All roles'
	String get people_all_roles => 'All roles';

	/// en: 'No eligible college members match your search.'
	String get people_empty => 'No eligible college members match your search.';

	/// en: 'Could not start the conversation. Please try again.'
	String get start_failed => 'Could not start the conversation. Please try again.';

	/// en: 'Team conversation'
	String get team_conversation => 'Team conversation';

	/// en: 'Sent'
	String get sent => 'Sent';

	/// en: 'Delivered'
	String get delivered => 'Delivered';

	/// en: 'Edited'
	String get edited => 'Edited';

	/// en: 'This message was deleted.'
	String get deleted_message => 'This message was deleted.';

	/// en: 'Attachment'
	String get attachment => 'Attachment';

	/// en: 'A verified college affiliation is required to discover new recipients. Existing conversations remain available.'
	String get affiliation_required => 'A verified college affiliation is required to discover new recipients. Existing conversations remain available.';

	/// en: 'Message actions'
	String get actions => 'Message actions';

	/// en: 'Reply'
	String get reply => 'Reply';

	/// en: 'Edit message'
	String get editing => 'Edit message';

	/// en: 'Copy text'
	String get copy => 'Copy text';

	/// en: 'Message copied'
	String get copied => 'Message copied';

	/// en: 'Delete for me'
	String get delete_me => 'Delete for me';

	/// en: 'Delete for everyone'
	String get delete_everyone => 'Delete for everyone';

	/// en: 'Delete this message?'
	String get confirm_delete => 'Delete this message?';

	/// en: 'Only your messages from the last 48 hours can be deleted for everyone.'
	String get delete_window => 'Only your messages from the last 48 hours can be deleted for everyone.';

	/// en: 'Cancel'
	String get cancel_action => 'Cancel';

	/// en: 'Save edit'
	String get save_edit => 'Save edit';

	/// en: 'The message could not be updated. Refresh and try again.'
	String get action_failed => 'The message could not be updated. Refresh and try again.';

	/// en: 'React'
	String get react => 'React';

	/// en: 'Remove my reaction'
	String get remove_reaction => 'Remove my reaction';

	/// en: 'Star message'
	String get star => 'Star message';

	/// en: 'Unstar message'
	String get unstar => 'Unstar message';

	/// en: 'Search this conversation'
	String get search_messages => 'Search this conversation';

	/// en: 'Search messages'
	String get search_hint => 'Search messages';

	/// en: 'No matching messages.'
	String get search_empty => 'No matching messages.';

	/// en: 'Original message unavailable'
	String get quote_unavailable => 'Original message unavailable';

	/// en: 'More results'
	String get search_next => 'More results';

	/// en: 'Return to latest messages'
	String get return_latest => 'Return to latest messages';

	/// en: 'Pin message'
	String get pin => 'Pin message';

	/// en: 'Unpin message'
	String get unpin => 'Unpin message';

	/// en: 'Forward message'
	String get forward => 'Forward message';

	/// en: 'Forwarded'
	String get forwarded => 'Forwarded';

	/// en: 'Report message'
	String get report => 'Report message';

	/// en: 'Only this message and your explanation are submitted to the restricted HORUS review queue. Other conversation history is not shared.'
	String get report_privacy => 'Only this message and your explanation are submitted to the restricted HORUS review queue. Other conversation history is not shared.';

	/// en: 'Reason'
	String get report_reason => 'Reason';

	/// en: 'Additional details (optional)'
	String get report_notes => 'Additional details (optional)';

	/// en: 'Spam'
	String get reason_spam => 'Spam';

	/// en: 'Harassment'
	String get reason_harassment => 'Harassment';

	/// en: 'Inappropriate content'
	String get reason_inappropriate => 'Inappropriate content';

	/// en: 'Privacy concern'
	String get reason_privacy => 'Privacy concern';

	/// en: 'Other'
	String get reason_other => 'Other';

	/// en: 'Block contact'
	String get block => 'Block contact';

	/// en: 'Unblock contact'
	String get unblock => 'Unblock contact';

	/// en: 'Blocking prevents new direct messages in both directions. Existing history and shared group conversations remain available.'
	String get block_explanation => 'Blocking prevents new direct messages in both directions. Existing history and shared group conversations remain available.';

	/// en: 'Contact preference updated.'
	String get contact_updated => 'Contact preference updated.';

	/// en: 'Contact privacy'
	String get contact_privacy => 'Contact privacy';

	/// en: 'Protected chat'
	String get locked_chat => 'Protected chat';

	/// en: 'Unlock'
	String get unlock => 'Unlock';

	/// en: 'Authenticate to access your protected HORUS chat.'
	String get unlock_reason => 'Authenticate to access your protected HORUS chat.';

	/// en: 'Authentication was not completed. Try again.'
	String get unlock_failed => 'Authentication was not completed. Try again.';

	/// en: 'Device chat lock'
	String get chat_lock => 'Device chat lock';

	/// en: 'Device authentication is unavailable or secure storage could not be accessed. This chat has not been newly locked.'
	String get lock_unavailable => 'Device authentication is unavailable or secure storage could not be accessed. This chat has not been newly locked.';

	/// en: 'The draft could not be stored securely on this device. Keep the chat open or copy your text.'
	String get draft_storage_failed => 'The draft could not be stored securely on this device. Keep the chat open or copy your text.';

	/// en: 'Message information'
	String get message_info => 'Message information';

	/// en: 'Not yet acknowledged'
	String get not_acknowledged => 'Not yet acknowledged';

	/// en: 'Per-recipient receipts are unavailable for this earlier message.'
	String get legacy_receipts => 'Per-recipient receipts are unavailable for this earlier message.';

	/// en: 'No eligible recipients were recorded when this message was sent.'
	String get no_receipt_recipients => 'No eligible recipients were recorded when this message was sent.';

	/// en: 'Former participant'
	String get former_participant => 'Former participant';

	/// en: 'Message acknowledgement could not be synchronized. Retry when connected.'
	String get receipt_failed => 'Message acknowledgement could not be synchronized. Retry when connected.';

	/// en: 'Emoji'
	String get emoji => 'Emoji';

	/// en: 'Pending messages'
	String get outbox_title => 'Pending messages';

	/// en: 'Pending messages: $count'
	String outbox_count({required Object count}) => 'Pending messages: ${count}';

	/// en: 'Sending…'
	String get outbox_sending => 'Sending…';

	/// en: 'Needs your attention'
	String get outbox_review => 'Needs your attention';

	/// en: 'Queued for delivery'
	String get outbox_waiting => 'Queued for delivery';

	/// en: 'Pending messages are unavailable. Retry.'
	String get outbox_unavailable => 'Pending messages are unavailable. Retry.';

	/// en: 'Remove local item'
	String get outbox_remove => 'Remove local item';

	/// en: 'A previous attempt may already have reached the server. Check the conversation before sending again.'
	String get outbox_remove_notice => 'A previous attempt may already have reached the server. Check the conversation before sending again.';

	/// en: 'No pending messages'
	String get outbox_empty => 'No pending messages';

	late final TranslationsMessagingPresenceEn presence = TranslationsMessagingPresenceEn.internal(_root);
	late final TranslationsMessagingMediaEn media = TranslationsMessagingMediaEn.internal(_root);
	late final TranslationsMessagingWorkspaceEn workspace = TranslationsMessagingWorkspaceEn.internal(_root);
}

// Path: glass_ui
class TranslationsGlassUiEn {
	TranslationsGlassUiEn.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Every course, a space to grow.'
	String get courses_title => 'Every course, a space to grow.';

	/// en: 'Lectures, materials, teaching teams and groups, all in context.'
	String get courses_subtitle => 'Lectures, materials, teaching teams and groups, all in context.';

	/// en: 'Your university, closer.'
	String get university_title => 'Your university, closer.';

	/// en: 'Explore colleges and access your academic journey and university services.'
	String get university_subtitle => 'Explore colleges and access your academic journey and university services.';

	/// en: 'Your community. Room for ambition.'
	String get feed_title => 'Your community. Room for ambition.';

	/// en: 'Follow university updates, share knowledge and stay connected.'
	String get feed_subtitle => 'Follow university updates, share knowledge and stay connected.';

	/// en: 'Weekly'
	String get weekly => 'Weekly';

	/// en: 'Daily'
	String get daily => 'Daily';

	/// en: 'Today'
	String get today => 'Today';

	/// en: 'Previous week'
	String get previous_week => 'Previous week';

	/// en: 'Next week'
	String get next_week => 'Next week';

	/// en: 'Show password'
	String get show_password => 'Show password';

	/// en: 'Hide password'
	String get hide_password => 'Hide password';

	/// en: '${count} selected'
	String selected_count({required Object count}) => '${count} selected';

	/// en: 'Dashboard'
	String get my_workspace => 'Dashboard';

	/// en: 'University directory'
	String get directory => 'University directory';

	/// en: 'Administration'
	String get administration => 'Administration';

	/// en: 'Your academic services, in one place.'
	String get workspace_subtitle => 'Your academic services, in one place.';

	/// en: 'Search by course name or code'
	String get course_search => 'Search by course name or code';

	/// en: 'No courses match your search.'
	String get no_search_results => 'No courses match your search.';

	/// en: 'Your courses and academic content, clearly organized.'
	String get courses_intro => 'Your courses and academic content, clearly organized.';
}

// Path: ui
class TranslationsUiEn {
	TranslationsUiEn.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations
	late final TranslationsUiWelcomeEn welcome = TranslationsUiWelcomeEn.internal(_root);
	late final TranslationsUiStyleEn style = TranslationsUiStyleEn.internal(_root);
	late final TranslationsUiLanguageSwitchEn language_switch = TranslationsUiLanguageSwitchEn.internal(_root);
	late final TranslationsUiLanguagesEn languages = TranslationsUiLanguagesEn.internal(_root);
	late final TranslationsUiDigitalIdCardBackEn digital_id_card_back = TranslationsUiDigitalIdCardBackEn.internal(_root);
	late final TranslationsUiScheduleBuilderEn schedule_builder = TranslationsUiScheduleBuilderEn.internal(_root);
	late final TranslationsUiCourseFileActionsEn course_file_actions = TranslationsUiCourseFileActionsEn.internal(_root);
	late final TranslationsUiRegistrationEn registration = TranslationsUiRegistrationEn.internal(_root);
	late final TranslationsUiAboutEn about = TranslationsUiAboutEn.internal(_root);
	late final TranslationsUiHorusAppEn horus_app = TranslationsUiHorusAppEn.internal(_root);
	late final TranslationsUiDigitalIdThemeRepositoryEn digital_id_theme_repository = TranslationsUiDigitalIdThemeRepositoryEn.internal(_root);
	late final TranslationsUiFormatsEn formats = TranslationsUiFormatsEn.internal(_root);
	late final TranslationsUiHorusTopBarEn horus_top_bar = TranslationsUiHorusTopBarEn.internal(_root);
	late final TranslationsUiPrivacyEn privacy = TranslationsUiPrivacyEn.internal(_root);
	late final TranslationsUiRouteRecoveryEn route_recovery = TranslationsUiRouteRecoveryEn.internal(_root);
}

// Path: reference_copy
class TranslationsReferenceCopyEn {
	TranslationsReferenceCopyEn.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations
	late final TranslationsReferenceCopyCollegesEn colleges = TranslationsReferenceCopyCollegesEn.internal(_root);
	late final TranslationsReferenceCopyIdentityEn identity = TranslationsReferenceCopyIdentityEn.internal(_root);
}

// Path: academic_catalog
class TranslationsAcademicCatalogEn {
	TranslationsAcademicCatalogEn.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Academic catalog'
	String get title => 'Academic catalog';

	/// en: 'Departments'
	String get departments => 'Departments';

	/// en: 'Specializations and programs'
	String get programs => 'Specializations and programs';

	/// en: 'Department'
	String get department => 'Department';

	/// en: 'Academic program'
	String get program => 'Academic program';

	/// en: 'Specialization'
	String get specialization => 'Specialization';

	/// en: 'Academic track'
	String get track => 'Academic track';

	/// en: 'Faculties'
	String get faculties => 'Faculties';

	/// en: 'Illustrative placeholder'
	String get placeholder => 'Illustrative placeholder';

	/// en: 'Explore published academic information. This catalog does not confirm current admissions or change your enrollment.'
	String get local_notice => 'Explore published academic information. This catalog does not confirm current admissions or change your enrollment.';

	/// en: 'Details not yet verified'
	String get unconfirmed => 'Details not yet verified';

	/// en: 'No verified department information is available yet.'
	String get empty_departments => 'No verified department information is available yet.';

	/// en: 'No verified specialization or program information is available for this selection.'
	String get empty_programs => 'No verified specialization or program information is available for this selection.';

	/// en: 'No matching academic entries.'
	String get no_results => 'No matching academic entries.';

	/// en: 'Academic sources'
	String get sources => 'Academic sources';

	/// en: 'Faculty'
	String get faculty_parent => 'Faculty';

	/// en: 'Supervising department'
	String get department_parent => 'Supervising department';

	/// en: 'Overview'
	String get overview => 'Overview';

	/// en: 'Curriculum and academic details'
	String get curriculum => 'Curriculum and academic details';

	/// en: 'Verified curriculum, course requirements and operational details are not available in this browsing catalog.'
	String get curriculum_missing => 'Verified curriculum, course requirements and operational details are not available in this browsing catalog.';

	/// en: 'Published in the source'
	String get documented => 'Published in the source';

	/// en: 'Historical regulation; current availability unconfirmed'
	String get historical => 'Historical regulation; current availability unconfirmed';

	/// en: 'Listed in admissions; operation unconfirmed'
	String get admissionListed => 'Listed in admissions; operation unconfirmed';

	/// en: 'Academic structure needs confirmation'
	String get structureUnconfirmed => 'Academic structure needs confirmation';

	/// en: 'Open directory'
	String get view_directory => 'Open directory';

	/// en: 'Browse all faculty programs'
	String get faculty_programs => 'Browse all faculty programs';

	/// en: 'User-provided academic regulation'
	String get source_local => 'User-provided academic regulation';

	/// en: 'Academic affiliation'
	String get relationship => 'Academic affiliation';

	late final TranslationsAcademicCatalogNotesEn notes = TranslationsAcademicCatalogNotesEn.internal(_root);

	/// en: 'Knowledge areas'
	String get knowledge_areas => 'Knowledge areas';

	/// en: 'Practical skills'
	String get practical_skills => 'Practical skills';

	/// en: 'Illustrative learning activities'
	String get learning_activities => 'Illustrative learning activities';

	/// en: 'Career directions'
	String get career_directions => 'Career directions';

	/// en: 'HORUS educational overview. These themes describe the discipline, not an official study plan or guaranteed career outcome.'
	String get educational_note => 'HORUS educational overview. These themes describe the discipline, not an official study plan or guaranteed career outcome.';
}

// Path: resource_errors
class TranslationsResourceErrorsEn {
	TranslationsResourceErrorsEn.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Your sign-in could not be verified. Please sign in again.'
	String get unauthorized => 'Your sign-in could not be verified. Please sign in again.';

	/// en: 'You do not have permission to complete this action.'
	String get forbidden => 'You do not have permission to complete this action.';

	/// en: 'The requested information could not be found.'
	String get notFound => 'The requested information could not be found.';

	/// en: 'Some information is invalid. Review it and try again.'
	String get validation => 'Some information is invalid. Review it and try again.';

	/// en: 'This change conflicts with the current record. Refresh and try again.'
	String get conflict => 'This change conflicts with the current record. Refresh and try again.';

	/// en: 'A network error occurred. Check your connection and try again.'
	String get network => 'A network error occurred. Check your connection and try again.';

	/// en: 'Too many requests. Wait a moment and try again.'
	String get rateLimited => 'Too many requests. Wait a moment and try again.';

	/// en: 'The service is temporarily unavailable. Try again later.'
	String get server => 'The service is temporarily unavailable. Try again later.';

	/// en: 'Something went wrong. Please try again.'
	String get unknown => 'Something went wrong. Please try again.';

	/// en: 'Invalid repository ${label}.'
	String invalid_repository({required Object label}) => 'Invalid repository ${label}.';

	/// en: 'Invalid result limit.'
	String get invalid_limit => 'Invalid result limit.';

	/// en: 'Invalid page range.'
	String get invalid_page => 'Invalid page range.';

	/// en: 'The requested record could not be found.'
	String get record_missing => 'The requested record could not be found.';

	/// en: 'Invalid file link duration.'
	String get invalid_link_duration => 'Invalid file link duration.';

	/// en: 'This course file is unavailable.'
	String get course_file_unavailable => 'This course file is unavailable.';

	/// en: 'File upload could not be completed.'
	String get upload_failed => 'File upload could not be completed.';

	/// en: 'Unknown'
	String get unknown_name => 'Unknown';

	/// en: 'table'
	String get identifier_table => 'table';

	/// en: 'filter column'
	String get identifier_filter_column => 'filter column';

	/// en: 'order column'
	String get identifier_order_column => 'order column';

	/// en: 'storage bucket'
	String get identifier_storage_bucket => 'storage bucket';
}

// Path: registration_failures
class TranslationsRegistrationFailuresEn {
	TranslationsRegistrationFailuresEn.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Registration is closed.'
	String get registrationClosed => 'Registration is closed.';

	/// en: 'Priority registration has not opened yet.'
	String get priorityWindowNotOpen => 'Priority registration has not opened yet.';

	/// en: 'A required prerequisite is not satisfied.'
	String get prerequisiteMissing => 'A required prerequisite is not satisfied.';

	/// en: 'The selected credits are below your minimum.'
	String get belowMinimumCredits => 'The selected credits are below your minimum.';

	/// en: 'Select at least ${credits} credit hours.'
	String belowPolicyMinimum({required Object credits}) => 'Select at least ${credits} credit hours.';

	/// en: 'Select no more than ${credits} credit hours.'
	String abovePolicyMaximum({required Object credits}) => 'Select no more than ${credits} credit hours.';

	/// en: 'The selected courses exceed your credit limit.'
	String get aboveMaximumCredits => 'The selected courses exceed your credit limit.';

	/// en: 'This section has no remaining seats.'
	String get sectionFull => 'This section has no remaining seats.';

	/// en: 'The selected main group is no longer available.'
	String get groupMismatch => 'The selected main group is no longer available.';

	/// en: 'The selected section is no longer available.'
	String get sectionMismatch => 'The selected section is no longer available.';

	/// en: 'The published timetable contains a conflict. Contact academic affairs.'
	String get scheduleConflict => 'The published timetable contains a conflict. Contact academic affairs.';

	/// en: 'Your registration is already locked for this semester.'
	String get alreadyRegistered => 'Your registration is already locked for this semester.';

	/// en: 'One or more selected courses are unavailable.'
	String get courseUnavailable => 'One or more selected courses are unavailable.';

	/// en: 'Please sign in again to continue.'
	String get unauthorized => 'Please sign in again to continue.';

	/// en: 'You do not have permission to complete registration.'
	String get forbidden => 'You do not have permission to complete registration.';

	/// en: 'Registration changed. Refresh and review your selection.'
	String get conflict => 'Registration changed. Refresh and review your selection.';

	/// en: 'Check your connection and try again.'
	String get network => 'Check your connection and try again.';

	/// en: 'Registration could not be completed. Try again.'
	String get unknown => 'Registration could not be completed. Try again.';
}

// Path: access
class TranslationsAccessEn {
	TranslationsAccessEn.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Permission requests'
	String get permission_requests => 'Permission requests';

	/// en: 'You have no permission requests.'
	String get permission_requests_empty => 'You have no permission requests.';

	/// en: 'Draft'
	String get permission_request_draft => 'Draft';

	/// en: 'Submitted'
	String get permission_request_submitted => 'Submitted';

	/// en: 'Withdrawn'
	String get permission_request_withdrawn => 'Withdrawn';

	/// en: 'Expired'
	String get permission_request_expired => 'Expired';

	/// en: 'Add $role as parent role'
	String role_parent_add_for({required Object role}) => 'Add ${role} as parent role';

	/// en: 'Remove $role as parent role'
	String role_parent_remove_for({required Object role}) => 'Remove ${role} as parent role';

	/// en: 'Role inheritance'
	String get role_hierarchy => 'Role inheritance';

	/// en: 'No eligible parent roles in this domain.'
	String get role_parent_empty => 'No eligible parent roles in this domain.';

	/// en: 'Inherited'
	String get role_parent_inherited => 'Inherited';

	/// en: 'Add parent role'
	String get role_parent_add => 'Add parent role';

	/// en: 'Remove parent role'
	String get role_parent_remove => 'Remove parent role';

	/// en: 'Role catalog'
	String get role_catalog => 'Role catalog';

	/// en: 'No role definitions in this domain.'
	String get role_catalog_empty => 'No role definitions in this domain.';

	/// en: 'Next page'
	String get role_catalog_next => 'Next page';

	/// en: 'Previous page'
	String get role_catalog_previous => 'Previous page';

	/// en: 'Active'
	String get role_catalog_active => 'Active';

	/// en: 'Inactive'
	String get role_catalog_inactive => 'Inactive';

	/// en: 'Platform ownership transfers'
	String get transfer_title => 'Platform ownership transfers';

	/// en: 'Request transfer'
	String get transfer_request => 'Request transfer';

	/// en: 'Accept ownership'
	String get transfer_accept => 'Accept ownership';

	/// en: 'Cancel transfer'
	String get transfer_cancel => 'Cancel transfer';

	/// en: 'Enter the intended recipient’s verified account identifier. They must accept the request after verifying their authenticator.'
	String get transfer_request_description => 'Enter the intended recipient’s verified account identifier. They must accept the request after verifying their authenticator.';

	/// en: 'Accepting makes you the System Owner and removes the previous owner’s platform authority.'
	String get transfer_accept_description => 'Accepting makes you the System Owner and removes the previous owner’s platform authority.';

	/// en: 'The recipient will no longer be able to accept this request.'
	String get transfer_cancel_description => 'The recipient will no longer be able to accept this request.';

	/// en: 'Recipient account identifier'
	String get transfer_account_id => 'Recipient account identifier';

	/// en: 'Enter a valid account identifier for a different account.'
	String get transfer_account_invalid => 'Enter a valid account identifier for a different account.';

	/// en: 'Incoming transfer'
	String get transfer_incoming => 'Incoming transfer';

	/// en: 'Outgoing transfer'
	String get transfer_outgoing => 'Outgoing transfer';

	/// en: 'Awaiting recipient'
	String get transfer_pending => 'Awaiting recipient';

	/// en: 'Accepted'
	String get transfer_accepted => 'Accepted';

	/// en: 'Cancelled'
	String get transfer_cancelled => 'Cancelled';

	/// en: 'Expired'
	String get transfer_expired => 'Expired';

	/// en: 'Expires $date'
	String transfer_deadline({required Object date}) => 'Expires ${date}';

	/// en: 'Verify authenticator'
	String get verify_authenticator => 'Verify authenticator';

	/// en: 'Authenticator'
	String get authenticator => 'Authenticator';

	/// en: 'Authenticator code'
	String get authenticator_code => 'Authenticator code';

	/// en: 'No verified authenticator is available for this account.'
	String get no_verified_authenticator => 'No verified authenticator is available for this account.';

	/// en: 'Verification failed. Try a new code.'
	String get authenticator_failed => 'Verification failed. Try a new code.';

	/// en: 'Create role'
	String get create_role => 'Create role';

	/// en: 'New roles are inactive until separately approved and assigned.'
	String get create_role_inactive_description => 'New roles are inactive until separately approved and assigned.';

	/// en: 'Technical authority'
	String get technical_authority => 'Technical authority';

	/// en: 'Academic authority'
	String get academic_authority => 'Academic authority';

	/// en: 'Authority domain'
	String get role_domain => 'Authority domain';

	/// en: 'Role identifier'
	String get role_code => 'Role identifier';

	/// en: 'Use 2–63 lowercase letters, numbers or underscores, starting with a letter. Choose a name other than system_owner.'
	String get role_code_invalid => 'Use 2–63 lowercase letters, numbers or underscores, starting with a letter. Choose a name other than system_owner.';

	/// en: 'The inactive role was created.'
	String get role_created => 'The inactive role was created.';

	/// en: 'Creating roles requires a recently verified authenticator session.'
	String get role_step_up_required => 'Creating roles requires a recently verified authenticator session.';

	/// en: 'Platform authority'
	String get platform_authority => 'Platform authority';

	/// en: 'System Owner'
	String get system_owner => 'System Owner';

	/// en: 'Reviewer applications'
	String get reviewer_requests => 'Reviewer applications';

	/// en: 'You have no reviewer applications.'
	String get no_reviewer_requests => 'You have no reviewer applications.';

	/// en: 'Submitted for review'
	String get reviewer_request_pending => 'Submitted for review';

	/// en: 'Withdrawn'
	String get reviewer_request_withdrawn => 'Withdrawn';

	/// en: 'Withdraw application'
	String get withdraw_title => 'Withdraw application';

	/// en: 'Withdraw this reviewer application?'
	String get withdraw_confirmation => 'Withdraw this reviewer application?';

	/// en: 'Withdrawal failed. Try again.'
	String get withdraw_failed => 'Withdrawal failed. Try again.';

	/// en: 'Previous applications'
	String get previous_requests => 'Previous applications';

	/// en: 'Next applications'
	String get next_requests => 'Next applications';

	/// en: 'My Access'
	String get title => 'My Access';

	/// en: 'Your current account roles and permission keys.'
	String get subtitle => 'Your current account roles and permission keys.';

	/// en: 'Account roles'
	String get roles_title => 'Account roles';

	/// en: 'Current permission keys'
	String get permissions_title => 'Current permission keys';

	/// en: 'How access works'
	String get scope_title => 'How access works';

	/// en: 'Account roles and permission keys do not guarantee access to every record. The server checks each action and its scope. Formal academic authority requires separately verified institutional evidence.'
	String get scope_description => 'Account roles and permission keys do not guarantee access to every record. The server checks each action and its scope. Formal academic authority requires separately verified institutional evidence.';

	/// en: 'No permission keys were returned for this account.'
	String get no_permissions => 'No permission keys were returned for this account.';

	/// en: 'Account access is unavailable'
	String get unavailable_title => 'Account access is unavailable';

	/// en: 'Your account information must finish loading and pass the current access checks.'
	String get unavailable_description => 'Your account information must finish loading and pass the current access checks.';
}

// Path: academic_projects
class TranslationsAcademicProjectsEn {
	TranslationsAcademicProjectsEn.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Academic projects'
	String get workspace => 'Academic projects';

	/// en: 'New project'
	String get new_project => 'New project';

	/// en: 'Edit draft'
	String get edit_project => 'Edit draft';

	/// en: 'Available projects'
	String get available => 'Available projects';

	/// en: 'My teams'
	String get myTeams => 'My teams';

	/// en: 'Invitations'
	String get invitations => 'Invitations';

	/// en: 'Manage projects'
	String get manage => 'Manage projects';

	/// en: 'Search by project or course'
	String get search => 'Search by project or course';

	/// en: 'Project type'
	String get project_kind => 'Project type';

	/// en: 'All types'
	String get all_types => 'All types';

	/// en: 'Course project'
	String get kind_course => 'Course project';

	/// en: 'Specialization project'
	String get kind_specialization => 'Specialization project';

	/// en: 'Graduation project'
	String get kind_graduation => 'Graduation project';

	/// en: 'General project'
	String get kind_general => 'General project';

	/// en: 'Academic level'
	String get study_level => 'Academic level';

	/// en: 'Team size'
	String get team_size => 'Team size';

	/// en: 'Same group and section'
	String get same_section => 'Same group and section';

	/// en: 'Same group'
	String get same_group => 'Same group';

	/// en: 'Same specialization'
	String get same_specialization => 'Same specialization';

	/// en: 'Same college'
	String get same_college => 'Same college';

	/// en: 'Team eligibility'
	String get team_scope => 'Team eligibility';

	/// en: 'Team rules'
	String get team_rules => 'Team rules';

	/// en: 'Minimum members'
	String get min_members => 'Minimum members';

	/// en: 'Maximum members'
	String get max_members => 'Maximum members';

	/// en: 'Team formation deadline'
	String get team_deadline => 'Team formation deadline';

	/// en: 'Submission deadline'
	String get submission_deadline => 'Submission deadline';

	/// en: 'Opens at'
	String get opens_at => 'Opens at';

	/// en: 'Dates and deadlines'
	String get deadlines => 'Dates and deadlines';

	/// en: 'No active semester is configured.'
	String get no_term => 'No active semester is configured.';

	/// en: 'No projects available.'
	String get no_projects => 'No projects available.';

	/// en: 'No teams yet.'
	String get no_teams => 'No teams yet.';

	/// en: 'No invitations yet.'
	String get no_invitations => 'No invitations yet.';

	/// en: 'Refresh'
	String get refresh => 'Refresh';

	/// en: 'Expires'
	String get expires => 'Expires';

	/// en: 'Accept'
	String get accept => 'Accept';

	/// en: 'Decline'
	String get decline => 'Decline';

	/// en: 'English title'
	String get title_en => 'English title';

	/// en: 'Arabic title'
	String get title_ar => 'Arabic title';

	/// en: 'Description'
	String get description => 'Description';

	/// en: 'Academic scope'
	String get academic_scope => 'Academic scope';

	/// en: 'Course'
	String get course => 'Course';

	/// en: 'Department'
	String get department => 'Department';

	/// en: 'Study program'
	String get program => 'Study program';

	/// en: 'All eligible programs'
	String get all_programs => 'All eligible programs';

	/// en: 'Requirements and instructions'
	String get requirements => 'Requirements and instructions';

	/// en: 'Deliverables'
	String get deliverables => 'Deliverables';

	/// en: 'Deliverable title'
	String get deliverable_title => 'Deliverable title';

	/// en: 'Deliverable type'
	String get deliverable_type => 'Deliverable type';

	/// en: 'Text'
	String get type_text => 'Text';

	/// en: 'HTTPS link'
	String get type_link => 'HTTPS link';

	/// en: 'File'
	String get type_file => 'File';

	/// en: 'Required'
	String get required_field => 'Required';

	/// en: 'Optional'
	String get optional => 'Optional';

	/// en: 'Add deliverable'
	String get add_deliverable => 'Add deliverable';

	/// en: 'Remove'
	String get remove => 'Remove';

	/// en: 'Assessment rubric'
	String get rubric => 'Assessment rubric';

	/// en: 'Criterion'
	String get criterion => 'Criterion';

	/// en: 'Maximum points'
	String get points => 'Maximum points';

	/// en: 'Add criterion'
	String get add_criterion => 'Add criterion';

	/// en: 'Check academic scope, team sizes, scores and deadline order.'
	String get invalid_configuration => 'Check academic scope, team sizes, scores and deadline order.';

	/// en: 'Save draft'
	String get save_draft => 'Save draft';

	/// en: 'Project details'
	String get project_details => 'Project details';

	/// en: 'Publish project'
	String get publish => 'Publish project';

	/// en: 'Close project'
	String get close_project => 'Close project';

	/// en: 'Cancel project'
	String get cancel_project => 'Cancel project';

	/// en: 'Confirm this action before continuing.'
	String get confirm_action => 'Confirm this action before continuing.';

	/// en: 'None'
	String get none => 'None';

	/// en: 'Create team'
	String get create_team => 'Create team';

	/// en: 'Create your team, then invite eligible students by their university number.'
	String get create_team_help => 'Create your team, then invite eligible students by their university number.';

	/// en: 'Team formation is closed.'
	String get team_registration_closed => 'Team formation is closed.';

	/// en: 'Team name'
	String get team_name => 'Team name';

	/// en: 'Minimum team size reached.'
	String get minimum_met => 'Minimum team size reached.';

	/// en: 'More accepted members are required.'
	String get minimum_not_met => 'More accepted members are required.';

	/// en: 'Team leader'
	String get leader => 'Team leader';

	/// en: 'Transfer leadership'
	String get transfer_leader => 'Transfer leadership';

	/// en: 'Remove member'
	String get remove_member => 'Remove member';

	/// en: 'Enter exact university student numbers, separated by commas or new lines. Invitations do not reserve seats.'
	String get invite_help => 'Enter exact university student numbers, separated by commas or new lines. Invitations do not reserve seats.';

	/// en: 'University student numbers'
	String get student_numbers => 'University student numbers';

	/// en: 'Send invitations'
	String get send_invites => 'Send invitations';

	/// en: 'Enter 1–20 student numbers.'
	String get invalid_student_numbers => 'Enter 1–20 student numbers.';

	/// en: 'The team is full.'
	String get team_full => 'The team is full.';

	/// en: 'Confirm and lock team'
	String get lock => 'Confirm and lock team';

	/// en: 'Disband team'
	String get disband => 'Disband team';

	/// en: 'Leave team'
	String get leave => 'Leave team';

	/// en: 'Revoke invitation'
	String get revoke_invite => 'Revoke invitation';

	/// en: 'Teams'
	String get teams => 'Teams';

	/// en: 'Submissions'
	String get submissions => 'Submissions';

	/// en: 'No submissions yet.'
	String get no_submissions => 'No submissions yet.';

	/// en: 'Submit project'
	String get submit => 'Submit project';

	/// en: 'Submit new version'
	String get submit_revision => 'Submit new version';

	/// en: 'Version'
	String get version => 'Version';

	/// en: 'Grade'
	String get grade => 'Grade';

	/// en: 'Review submission'
	String get review => 'Review submission';

	/// en: 'Feedback'
	String get feedback => 'Feedback';

	/// en: 'Enter a score within the allowed range.'
	String get invalid_score => 'Enter a score within the allowed range.';

	/// en: 'Enter a valid HTTPS link.'
	String get https_required => 'Enter a valid HTTPS link.';

	/// en: 'Required file uploads are not yet enabled. Contact the project supervisor.'
	String get file_not_available => 'Required file uploads are not yet enabled. Contact the project supervisor.';

	/// en: 'Draft'
	String get status_draft => 'Draft';

	/// en: 'Published'
	String get status_published => 'Published';

	/// en: 'Closed'
	String get status_closed => 'Closed';

	/// en: 'Cancelled'
	String get status_cancelled => 'Cancelled';

	/// en: 'Forming'
	String get status_forming => 'Forming';

	/// en: 'Locked'
	String get status_locked => 'Locked';

	/// en: 'Submitted'
	String get status_submitted => 'Submitted';

	/// en: 'Disbanded'
	String get status_disbanded => 'Disbanded';

	/// en: 'Pending'
	String get status_pending => 'Pending';

	/// en: 'Accepted'
	String get status_accepted => 'Accepted';

	/// en: 'Declined'
	String get status_declined => 'Declined';

	/// en: 'Revoked or no longer eligible'
	String get status_revoked => 'Revoked or no longer eligible';

	/// en: 'Expired'
	String get status_expired => 'Expired';

	/// en: 'Student unavailable or not eligible'
	String get status_unavailable => 'Student unavailable or not eligible';

	/// en: 'Invitation limit reached'
	String get status_rate_limited => 'Invitation limit reached';
}

// Path: registration_receipt
class TranslationsRegistrationReceiptEn {
	TranslationsRegistrationReceiptEn.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Registration request submitted'
	String get request_submitted => 'Registration request submitted';

	/// en: 'Checking whether the request was received. Do not submit again.'
	String get checking_request => 'Checking whether the request was received. Do not submit again.';

	/// en: 'Timetable confirmed'
	String get schedule_confirmed => 'Timetable confirmed';

	/// en: 'Timetable selection is awaiting invoice payment.'
	String get schedule_waiting_payment => 'Timetable selection is awaiting invoice payment.';

	/// en: 'Timetable is locked until payment review is complete.'
	String get schedule_payment_review => 'Timetable is locked until payment review is complete.';

	/// en: 'Payment received; waiting for final timetable confirmation.'
	String get schedule_finalization => 'Payment received; waiting for final timetable confirmation.';

	/// en: 'Timetable hold expired; existing registration request remains locked.'
	String get schedule_hold_expired => 'Timetable hold expired; existing registration request remains locked.';

	/// en: 'Course selection'
	String get course_selection => 'Course selection';

	/// en: 'Submitted choices are locked for this semester.'
	String get selection_locked => 'Submitted choices are locked for this semester.';

	/// en: 'Timetable selection'
	String get timetable_selection => 'Timetable selection';

	/// en: 'Contact academic affairs to resolve the existing invoice and registration request before taking further action.'
	String get hold_help => 'Contact academic affairs to resolve the existing invoice and registration request before taking further action.';

	/// en: 'View invoice'
	String get view_invoice => 'View invoice';

	/// en: 'Check registration status'
	String get check_status => 'Check registration status';

	/// en: 'Submitted registration details'
	String get request_details => 'Submitted registration details';

	/// en: 'Price per credit hour'
	String get credit_price => 'Price per credit hour';

	/// en: 'Submitted at'
	String get submitted_at => 'Submitted at';

	/// en: 'Reservation expires'
	String get hold_expires => 'Reservation expires';

	/// en: 'Submitted courses'
	String get submitted_courses => 'Submitted courses';
}

// Path: onboarding.language
class TranslationsOnboardingLanguageEn {
	TranslationsOnboardingLanguageEn.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Choose your language'
	String get title => 'Choose your language';

	/// en: 'اختر لغتك المفضلة'
	String get subtitle => 'اختر لغتك المفضلة';

	/// en: 'English'
	String get english => 'English';

	/// en: 'العربية'
	String get arabic => 'العربية';

	/// en: 'Deutsch'
	String get german => 'Deutsch';

	/// en: '中文'
	String get chinese => '中文';

	/// en: 'You can change this later in settings يمكنك تغيير هذا لاحقاً في الإعدادات'
	String get hint => 'You can change this later in settings\nيمكنك تغيير هذا لاحقاً في الإعدادات';
}

// Path: onboarding.faculties_directory
class TranslationsOnboardingFacultiesDirectoryEn {
	TranslationsOnboardingFacultiesDirectoryEn.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Our Faculties'
	String get title => 'Our Faculties';

	/// en: 'Discover Horus University portal.'
	String get subtitle => 'Discover Horus University portal.';
}

// Path: onboarding.style
class TranslationsOnboardingStyleEn {
	TranslationsOnboardingStyleEn.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Choose your style'
	String get title => 'Choose your style';

	/// en: 'Select the interface design you prefer'
	String get subtitle => 'Select the interface design you prefer';

	late final TranslationsOnboardingStyleClassicEn classic = TranslationsOnboardingStyleClassicEn.internal(_root);
	late final TranslationsOnboardingStyleGlassEn glass = TranslationsOnboardingStyleGlassEn.internal(_root);
}

// Path: onboarding.theme
class TranslationsOnboardingThemeEn {
	TranslationsOnboardingThemeEn.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Choose a theme'
	String get title => 'Choose a theme';

	/// en: 'Light or dark, your choice'
	String get subtitle => 'Light or dark, your choice';

	/// en: 'Light'
	String get light => 'Light';

	/// en: 'Dark'
	String get dark => 'Dark';
}

// Path: auth.splash
class TranslationsAuthSplashEn {
	TranslationsAuthSplashEn.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Welcome,'
	String get welcome_prefix => 'Welcome,';
}

// Path: auth.guest_registration
class TranslationsAuthGuestRegistrationEn {
	TranslationsAuthGuestRegistrationEn.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Create a guest account'
	String get title => 'Create a guest account';

	/// en: 'Guest accounts have access to public university information only.'
	String get subtitle => 'Guest accounts have access to public university information only.';

	/// en: 'Full name'
	String get full_name => 'Full name';

	/// en: 'University email'
	String get email => 'University email';

	/// en: 'Password'
	String get password => 'Password';

	/// en: 'Confirm password'
	String get confirm_password => 'Confirm password';

	/// en: 'Create guest account'
	String get submit => 'Create guest account';

	/// en: 'Complete all fields and use a valid @horus.edu.eg address.'
	String get validation => 'Complete all fields and use a valid @horus.edu.eg address.';

	/// en: 'Passwords do not match.'
	String get password_mismatch => 'Passwords do not match.';

	/// en: 'Unable to create the account. Check your details and try again.'
	String get request_failed => 'Unable to create the account. Check your details and try again.';

	/// en: 'Already have an account? Sign in'
	String get already_have_account => 'Already have an account? Sign in';

	/// en: 'Check your email to confirm your account before signing in.'
	String get confirmation_required => 'Check your email to confirm your account before signing in.';
}

// Path: auth.access_pending
class TranslationsAuthAccessPendingEn {
	TranslationsAuthAccessPendingEn.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Access is pending'
	String get title => 'Access is pending';

	/// en: 'This account does not have an active university role. Contact university support if you believe this is an error.'
	String get body => 'This account does not have an active university role. Contact university support if you believe this is an error.';

	/// en: 'Sign out'
	String get sign_out => 'Sign out';

	/// en: 'Your authenticated account is not linked to a Horus profile. Contact university support.'
	String get profile_missing => 'Your authenticated account is not linked to a Horus profile. Contact university support.';

	/// en: 'Horus could not load your account permissions. Check your connection, then sign in again.'
	String get profile_load_failed => 'Horus could not load your account permissions. Check your connection, then sign in again.';
}

// Path: auth.login
class TranslationsAuthLoginEn {
	TranslationsAuthLoginEn.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Welcome Back'
	String get welcome => 'Welcome Back';

	/// en: 'Sign in to continue'
	String get subtitle => 'Sign in to continue';

	/// en: 'Email'
	String get email => 'Email';

	/// en: 'Enter your university email or username'
	String get email_hint => 'Enter your university email or username';

	/// en: 'Password'
	String get password => 'Password';

	/// en: 'Enter your email and password.'
	String get required_fields => 'Enter your email and password.';

	/// en: 'Use a valid university email ending in @horus.edu.eg.'
	String get invalid_email => 'Use a valid university email ending in @horus.edu.eg.';

	/// en: 'Unable to sign in. Check your details and try again.'
	String get sign_in_failed => 'Unable to sign in. Check your details and try again.';

	/// en: 'Forgot Password?'
	String get forgot_password => 'Forgot Password?';

	/// en: 'Login'
	String get submit => 'Login';

	/// en: 'Browse as Guest'
	String get guest => 'Browse as Guest';

	/// en: 'Confirm your email address before signing in.'
	String get email_not_confirmed => 'Confirm your email address before signing in.';

	/// en: 'Couldn't reach Horus. Check your connection and try again.'
	String get network_error => 'Couldn\'t reach Horus. Check your connection and try again.';

	/// en: 'Too many sign-in attempts. Wait a moment and try again.'
	String get too_many_attempts => 'Too many sign-in attempts. Wait a moment and try again.';

	/// en: 'This account cannot sign in. Contact university support.'
	String get account_unavailable => 'This account cannot sign in. Contact university support.';
}

// Path: auth.forgot_password
class TranslationsAuthForgotPasswordEn {
	TranslationsAuthForgotPasswordEn.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Forgot Password'
	String get title => 'Forgot Password';

	/// en: 'Choose a recovery method'
	String get subtitle => 'Choose a recovery method';

	/// en: 'Online Request'
	String get method_online => 'Online Request';

	/// en: 'Phone Number'
	String get phone_label => 'Phone Number';

	/// en: 'Upload ID Photo'
	String get upload_id => 'Upload ID Photo';

	/// en: 'Tap to upload a clear photo of your university ID'
	String get upload_id_hint => 'Tap to upload a clear photo of your university ID';

	/// en: 'Submit Request'
	String get submit => 'Submit Request';

	/// en: 'Back to Login'
	String get back => 'Back to Login';

	/// en: 'Please enter your phone number'
	String get error_empty_phone => 'Please enter your phone number';

	/// en: 'Please enter your email'
	String get error_empty_email => 'Please enter your email';

	/// en: 'Please upload your ID photo'
	String get error_no_id => 'Please upload your ID photo';

	/// en: 'Request submitted successfully'
	String get success => 'Request submitted successfully';

	/// en: 'ID Uploaded'
	String get id_uploaded => 'ID Uploaded';

	/// en: 'Choose Account Recovery Method'
	String get choose_account_recovery_method => 'Choose Account Recovery Method';

	/// en: 'Back to Login'
	String get back_to_login => 'Back to Login';
}

// Path: auth.password_policy
class TranslationsAuthPasswordPolicyEn {
	TranslationsAuthPasswordPolicyEn.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Use at least 12 characters, including uppercase and lowercase English letters, a number, and a symbol (for example ! or @).'
	String get requirements => 'Use at least 12 characters, including uppercase and lowercase English letters, a number, and a symbol (for example ! or @).';

	/// en: 'The server rejected this password. Choose a stronger password that meets the requirements.'
	String get rejected => 'The server rejected this password. Choose a stronger password that meets the requirements.';

	/// en: 'Could not update your password. Check your connection and try again.'
	String get network_error => 'Could not update your password. Check your connection and try again.';

	/// en: 'Too many requests. Wait a moment and try again.'
	String get rate_limited => 'Too many requests. Wait a moment and try again.';

	/// en: 'Please sign in again before changing your password.'
	String get sign_in_again => 'Please sign in again before changing your password.';

	/// en: 'You cannot change your password right now. Contact university support.'
	String get not_allowed => 'You cannot change your password right now. Contact university support.';

	/// en: 'Could not update your password. Please try again.'
	String get update_failed => 'Could not update your password. Please try again.';
}

// Path: auth.recovery
class TranslationsAuthRecoveryEn {
	TranslationsAuthRecoveryEn.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Recover your account'
	String get intro => 'Recover your account';

	/// en: 'Account information'
	String get identity => 'Account information';

	/// en: 'University student ID'
	String get student_id => 'University student ID';

	/// en: 'Verified phone number (+country code)'
	String get phone => 'Verified phone number (+country code)';

	/// en: 'Full registered email'
	String get email => 'Full registered email';

	/// en: 'Continue'
	String get kContinue => 'Continue';

	/// en: 'University ID card'
	String get image => 'University ID card';

	/// en: 'Choose a clear JPEG, PNG, or WebP image (up to 5 MB). You may replace it before continuing.'
	String get image_hint => 'Choose a clear JPEG, PNG, or WebP image (up to 5 MB). You may replace it before continuing.';

	/// en: 'Choose image'
	String get choose_image => 'Choose image';

	/// en: 'Replace image'
	String get replace_image => 'Replace image';

	/// en: 'Continue to SMS verification'
	String get send_code => 'Continue to SMS verification';

	/// en: 'SMS verification code'
	String get code => 'SMS verification code';

	/// en: 'If your details match an active account with a verified phone, a code will arrive there. Otherwise, contact university IT.'
	String get code_hint => 'If your details match an active account with a verified phone, a code will arrive there. Otherwise, contact university IT.';

	/// en: 'Verify code'
	String get verify => 'Verify code';

	/// en: 'Resend code'
	String get resend => 'Resend code';

	/// en: 'New password'
	String get password => 'New password';

	/// en: 'Confirm new password'
	String get confirm_password => 'Confirm new password';

	/// en: 'Set new password'
	String get set_password => 'Set new password';

	/// en: 'Password changed'
	String get success_title => 'Password changed';

	/// en: 'Your password has been changed. Sign in with your new password.'
	String get success_body => 'Your password has been changed. Sign in with your new password.';

	/// en: 'Return to login'
	String get login => 'Return to login';

	/// en: 'Need university IT help?'
	String get it_title => 'Need university IT help?';

	/// en: 'If you cannot receive a code at your previously verified phone, visit university IT with your university ID.'
	String get it_body => 'If you cannot receive a code at your previously verified phone, visit university IT with your university ID.';

	/// en: 'Enter a full email, student ID, and verified phone in international format.'
	String get invalid_identity => 'Enter a full email, student ID, and verified phone in international format.';

	/// en: 'Choose a valid image no larger than 5 MB.'
	String get invalid_image => 'Choose a valid image no larger than 5 MB.';

	/// en: 'Choose your university ID image first.'
	String get missing_image => 'Choose your university ID image first.';

	/// en: 'Enter the six-digit code.'
	String get invalid_code => 'Enter the six-digit code.';

	/// en: 'The passwords do not match.'
	String get password_mismatch => 'The passwords do not match.';

	/// en: 'Recovery is unavailable. Please try again later or contact university IT.'
	String get service_error => 'Recovery is unavailable. Please try again later or contact university IT.';

	/// en: 'The code is invalid or expired. Try again or request a new code.'
	String get code_error => 'The code is invalid or expired. Try again or request a new code.';

	/// en: 'This reset request has expired or was already used. Start again.'
	String get reset_error => 'This reset request has expired or was already used. Start again.';

	/// en: 'Too many attempts. Wait before trying again.'
	String get rate_limited => 'Too many attempts. Wait before trying again.';

	/// en: 'Check your previously verified phone for a code if your details match.'
	String get pending => 'Check your previously verified phone for a code if your details match.';

	/// en: 'Cancel recovery'
	String get cancel => 'Cancel recovery';
}

// Path: auth.experience
class TranslationsAuthExperienceEn {
	TranslationsAuthExperienceEn.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Horus University'
	String get hero_eyebrow => 'Horus University';

	/// en: 'Welcome to the Smart University'
	String get hero_title => 'Welcome to the Smart University';

	/// en: 'Sign in to continue'
	String get hero_body => 'Sign in to continue';

	/// en: 'Horus Portal'
	String get welcome_title => 'Horus Portal';

	/// en: 'Welcome to the Smart University'
	String get welcome_body => 'Welcome to the Smart University';

	/// en: 'Sign in to continue'
	String get welcome_back_body => 'Sign in to continue';

	/// en: 'Login'
	String get sign_in_title => 'Login';

	/// en: 'Courses'
	String get feature_learning => 'Courses';

	/// en: 'Messages'
	String get feature_community => 'Messages';

	/// en: 'Get Started'
	String get enter_app => 'Get Started';

	/// en: 'Check your inbox'
	String get confirm_email_title => 'Check your inbox';

	/// en: 'Language and appearance follow your device by default.'
	String get automatic_preferences => 'Language and appearance follow your device by default.';

	/// en: 'Hello, ${name}'
	String greeting({required Object name}) => 'Hello, ${name}';

	/// en: 'Recover access through identity verification, a code, and a new password.'
	String get recovery_body => 'Recover access through identity verification, a code, and a new password.';

	/// en: 'Step ${current} of ${total}'
	String recovery_progress({required Object current, required Object total}) => 'Step ${current} of ${total}';

	/// en: '@horus.edu.eg'
	String get email_domain => '@horus.edu.eg';
}

// Path: home.tabs
class TranslationsHomeTabsEn {
	TranslationsHomeTabsEn.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Home'
	String get home => 'Home';

	/// en: 'Colleges'
	String get colleges => 'Colleges';

	/// en: 'Student'
	String get student => 'Student';

	/// en: 'Search'
	String get search => 'Search';

	/// en: 'Notifications'
	String get notifications => 'Notifications';

	/// en: 'Profile'
	String get profile => 'Profile';
}

// Path: settings.sections
class TranslationsSettingsSectionsEn {
	TranslationsSettingsSectionsEn.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Account'
	String get account => 'Account';

	/// en: 'Display'
	String get display => 'Display';

	/// en: 'Notifications'
	String get notifications => 'Notifications';

	/// en: 'About'
	String get about => 'About';
}

// Path: settings.tiles
class TranslationsSettingsTilesEn {
	TranslationsSettingsTilesEn.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Edit Profile'
	String get edit_profile => 'Edit Profile';

	/// en: 'Change Password'
	String get change_password => 'Change Password';

	/// en: 'Dark Mode'
	String get dark_mode => 'Dark Mode';

	/// en: 'Language'
	String get language => 'Language';

	/// en: 'UI Style'
	String get ui_style => 'UI Style';

	/// en: 'App Notifications'
	String get app_notifications => 'App Notifications';

	/// en: 'Test Notifications'
	String get test_notifications => 'Test Notifications';

	/// en: 'About App'
	String get about_app => 'About App';

	/// en: 'Privacy Policy'
	String get privacy_policy => 'Privacy Policy';

	/// en: 'Logout'
	String get logout => 'Logout';
}

// Path: settings.messages
class TranslationsSettingsMessagesEn {
	TranslationsSettingsMessagesEn.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Switching Theme...'
	String get switching_theme => 'Switching Theme...';

	/// en: 'Changing Language...'
	String get changing_language => 'Changing Language...';

	/// en: 'Rebuilding Design System...'
	String get rebuilding_design => 'Rebuilding Design System...';
}

// Path: colleges.details
class TranslationsCollegesDetailsEn {
	TranslationsCollegesDetailsEn.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Dean of College'
	String get dean => 'Dean of College';

	/// en: 'Academic Staff'
	String get staff => 'Academic Staff';

	/// en: 'View All'
	String get view_all => 'View All';

	/// en: 'Departments'
	String get departments => 'Departments';

	/// en: 'Explore available majors'
	String get explore_majors => 'Explore available majors';

	/// en: 'Majors'
	String get majors => 'Majors';

	/// en: 'The Dean'
	String get dean_title => 'The Dean';

	/// en: 'Staff Member'
	String get staff_member => 'Staff Member';

	/// en: 'Vice Dean'
	String get vice_dean => 'Vice Dean';

	/// en: 'Head of Dept'
	String get head_of_dept => 'Head of Dept';

	/// en: 'Assoc. Prof'
	String get assoc_prof => 'Assoc. Prof';

	/// en: 'Academic Statistics'
	String get academic_statistics => 'Academic Statistics';

	/// en: 'Students'
	String get students => 'Students';

	/// en: 'Academic Staff'
	String get academic_staff => 'Academic Staff';

	/// en: 'Teaching Assistants'
	String get teaching_assistants => 'Teaching Assistants';

	/// en: 'Published Articles'
	String get published_articles => 'Published Articles';
}

// Path: colleges.departments
class TranslationsCollegesDepartmentsEn {
	TranslationsCollegesDepartmentsEn.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Medical Laboratories Technology'
	String get medical_laboratories_technology => 'Medical Laboratories Technology';

	/// en: 'Radiology and Imaging Technology'
	String get radiology_and_imaging_technology => 'Radiology and Imaging Technology';

	/// en: 'Respiratory Care Technology'
	String get respiratory_care_technology => 'Respiratory Care Technology';

	/// en: 'Dental Prosthetics Technology'
	String get dental_prosthetics_technology => 'Dental Prosthetics Technology';

	/// en: 'Health Administration and Informatics Technology'
	String get health_administration_and_informatics_technology => 'Health Administration and Informatics Technology';

	/// en: 'Accounting'
	String get accounting => 'Accounting';

	/// en: 'Business Management'
	String get business_management => 'Business Management';

	/// en: 'Economics'
	String get economics => 'Economics';

	/// en: 'Marketing'
	String get marketing => 'Marketing';

	/// en: 'Accounting Program (English)'
	String get accounting_program_english => 'Accounting Program (English)';

	/// en: 'Business Administration Program (English)'
	String get business_administration_program_english => 'Business Administration Program (English)';

	/// en: 'Basic Sciences in Dentistry'
	String get basic_sciences_in_dentistry => 'Basic Sciences in Dentistry';

	/// en: 'Basic Medical and Clinical Sciences'
	String get basic_medical_and_clinical_sciences => 'Basic Medical and Clinical Sciences';

	/// en: 'Oral and Maxillofacial Surgery'
	String get oral_and_maxillofacial_surgery => 'Oral and Maxillofacial Surgery';

	/// en: 'Orthodontics and Pediatric Dentistry'
	String get orthodontics_and_pediatric_dentistry => 'Orthodontics and Pediatric Dentistry';

	/// en: 'Periodontics and Oral Medicine'
	String get periodontics_and_oral_medicine => 'Periodontics and Oral Medicine';

	/// en: 'Prosthodontics'
	String get prosthodontics => 'Prosthodontics';

	/// en: 'Conservative Dentistry and Endodontics'
	String get conservative_dentistry_and_endodontics => 'Conservative Dentistry and Endodontics';

	/// en: 'Architectural Engineering'
	String get architectural_engineering => 'Architectural Engineering';

	/// en: 'Basic Sciences'
	String get basic_sciences => 'Basic Sciences';

	/// en: 'Civil Engineering'
	String get civil_engineering => 'Civil Engineering';

	/// en: 'Mechanical Engineering'
	String get mechanical_engineering => 'Mechanical Engineering';

	/// en: 'Electrical Engineering'
	String get electrical_engineering => 'Electrical Engineering';

	/// en: 'Artificial Intelligence Engineering'
	String get artificial_intelligence_engineering => 'Artificial Intelligence Engineering';

	/// en: 'Interior Design and Architecture'
	String get interior_design_and_architecture => 'Interior Design and Architecture';

	/// en: 'Furniture Design and Production Technology'
	String get furniture_design_and_production_technology => 'Furniture Design and Production Technology';

	/// en: 'Graphics and Digital Arts'
	String get graphics_and_digital_arts => 'Graphics and Digital Arts';

	/// en: 'Animation and Multimedia'
	String get animation_and_multimedia => 'Animation and Multimedia';

	/// en: 'Medical Education'
	String get medical_education => 'Medical Education';

	/// en: 'Histology and Cell Biology'
	String get histology_and_cell_biology => 'Histology and Cell Biology';

	/// en: 'Clinical Pharmacy'
	String get clinical_pharmacy => 'Clinical Pharmacy';

	/// en: 'Human Anatomy and Embryology'
	String get human_anatomy_and_embryology => 'Human Anatomy and Embryology';

	/// en: 'Medical Physiology'
	String get medical_physiology => 'Medical Physiology';

	/// en: 'Medical Microbiology and Immunology'
	String get medical_microbiology_and_immunology => 'Medical Microbiology and Immunology';

	/// en: 'Forensic Medicine and Toxicology'
	String get forensic_medicine_and_toxicology => 'Forensic Medicine and Toxicology';

	/// en: 'Community Medicine and Public Health'
	String get community_medicine_and_public_health => 'Community Medicine and Public Health';

	/// en: 'Biochemistry'
	String get biochemistry => 'Biochemistry';

	/// en: 'Pathology'
	String get pathology => 'Pathology';

	/// en: 'English Language Program'
	String get english_language_program => 'English Language Program';

	/// en: 'German Language Program'
	String get german_language_program => 'German Language Program';

	/// en: 'Chinese Language Program'
	String get chinese_language_program => 'Chinese Language Program';

	/// en: 'French Department'
	String get french_department => 'French Department';

	/// en: 'Translation Department'
	String get translation_department => 'Translation Department';

	/// en: 'Pharmaceutical Chemistry'
	String get pharmaceutical_chemistry => 'Pharmaceutical Chemistry';

	/// en: 'Pharmacology and Biochemistry'
	String get pharmacology_and_biochemistry => 'Pharmacology and Biochemistry';

	/// en: 'Pharmacognosy'
	String get pharmacognosy => 'Pharmacognosy';

	/// en: 'Microbiology and Immunology'
	String get microbiology_and_immunology => 'Microbiology and Immunology';

	/// en: 'Pharmaceutical Technology'
	String get pharmaceutical_technology => 'Pharmaceutical Technology';

	/// en: 'Pharmacy Practice'
	String get pharmacy_practice => 'Pharmacy Practice';

	/// en: 'Basic Sciences'
	String get basic_sciences_pt => 'Basic Sciences';

	/// en: 'Biomechanics'
	String get biomechanics => 'Biomechanics';

	/// en: 'PT for Internal Medicine and Geriatrics'
	String get pt_internal_medicine_and_geriatrics => 'PT for Internal Medicine and Geriatrics';

	/// en: 'PT for Women's Health'
	String get pt_womens_health => 'PT for Women\'s Health';

	/// en: 'PT for Surgery and Integumentary'
	String get pt_surgery_and_integumentary => 'PT for Surgery and Integumentary';

	/// en: 'PT for Orthopedics'
	String get pt_orthopedics => 'PT for Orthopedics';

	/// en: 'PT for Neurology'
	String get pt_neurology => 'PT for Neurology';

	/// en: 'PT for Pediatrics'
	String get pt_pediatrics => 'PT for Pediatrics';

	/// en: 'Artificial Biomedical Computing'
	String get artificial_biomedical_computing => 'Artificial Biomedical Computing';

	/// en: 'Cyber Security'
	String get artificial_cybersecurity => 'Cyber Security';

	/// en: 'AI and Data Science'
	String get ai_and_data_science => 'AI and Data Science';

	/// en: 'AI for Robotics'
	String get ai_for_robotics => 'AI for Robotics';

	/// en: 'Smart Systems'
	String get smart_systems => 'Smart Systems';
}

// Path: transcript.overview
class TranslationsTranscriptOverviewEn {
	TranslationsTranscriptOverviewEn.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Cumulative GPA'
	String get gpa => 'Cumulative GPA';

	/// en: 'Earned Credits'
	String get credits => 'Earned Credits';

	/// en: 'Standing'
	String get standing => 'Standing';

	/// en: 'Good Standing'
	String get active => 'Good Standing';
}

// Path: transcript.semester
class TranslationsTranscriptSemesterEn {
	TranslationsTranscriptSemesterEn.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Fall Semester'
	String get fall => 'Fall Semester';

	/// en: 'Spring Semester'
	String get spring => 'Spring Semester';

	/// en: 'Summer Session'
	String get summer => 'Summer Session';
}

// Path: transcript.course
class TranslationsTranscriptCourseEn {
	TranslationsTranscriptCourseEn.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Grade'
	String get grade => 'Grade';

	/// en: 'Credits'
	String get credits => 'Credits';

	late final TranslationsTranscriptCourseStatusEn status = TranslationsTranscriptCourseStatusEn.internal(_root);
}

// Path: academic_progress.categories
class TranslationsAcademicProgressCategoriesEn {
	TranslationsAcademicProgressCategoriesEn.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Horus University'
	String get university_name => 'Horus University';

	/// en: 'Faculty Requirements'
	String get faculty => 'Faculty Requirements';

	/// en: 'Major Requirements'
	String get major => 'Major Requirements';

	/// en: 'Electives'
	String get electives => 'Electives';

	/// en: 'University Requirements'
	String get university => 'University Requirements';
}

// Path: academic_progress.status
class TranslationsAcademicProgressStatusEn {
	TranslationsAcademicProgressStatusEn.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Completed'
	String get completed => 'Completed';

	/// en: 'In Progress'
	String get in_progress => 'In Progress';

	/// en: 'Remaining'
	String get remaining => 'Remaining';

	/// en: 'Requirement Met'
	String get requirement_met => 'Requirement Met';
}

// Path: action_plan.status
class TranslationsActionPlanStatusEn {
	TranslationsActionPlanStatusEn.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Planned'
	String get planned => 'Planned';

	/// en: 'Enrolled'
	String get enrolled => 'Enrolled';

	/// en: 'Passed'
	String get passed => 'Passed';

	/// en: 'Failed'
	String get failed => 'Failed';

	/// en: 'Withdrawn'
	String get withdrawn => 'Withdrawn';

	/// en: 'Status unavailable'
	String get unknown => 'Status unavailable';
}

// Path: course_workspace.s2_grades
class TranslationsCourseWorkspaceS2GradesEn {
	TranslationsCourseWorkspaceS2GradesEn.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Teaching staff grade entry for this course and term. Student results remain unavailable until a later S2 phase.'
	String get intro => 'Teaching staff grade entry for this course and term. Student results remain unavailable until a later S2 phase.';

	/// en: 'A grading context has not been set up for this course in the current term.'
	String get not_configured => 'A grading context has not been set up for this course in the current term.';

	/// en: 'You do not have permission to access this grading context.'
	String get permission_denied => 'You do not have permission to access this grading context.';

	/// en: 'Grades could not be loaded. Try again.'
	String get load_error => 'Grades could not be loaded. Try again.';

	/// en: 'Draft'
	String get draft => 'Draft';

	/// en: 'Submitted — editing is locked'
	String get submitted => 'Submitted — editing is locked';

	/// en: 'Returned — editing is available'
	String get returned => 'Returned — editing is available';

	/// en: 'Published — editing is locked'
	String get published => 'Published — editing is locked';

	/// en: 'Grade structure'
	String get structure => 'Grade structure';

	/// en: 'Component'
	String get component => 'Component';

	/// en: 'Maximum mark'
	String get maximum => 'Maximum mark';

	/// en: 'Component type'
	String get kind => 'Component type';

	/// en: 'Standard'
	String get standard => 'Standard';

	/// en: 'Final exam'
	String get final_exam => 'Final exam';

	/// en: 'Add component'
	String get add_component => 'Add component';

	/// en: 'Save component'
	String get update_component => 'Save component';

	/// en: 'Delete component'
	String get delete_component => 'Delete component';

	/// en: 'Component name (English)'
	String get component_en => 'Component name (English)';

	/// en: 'Component name (Arabic)'
	String get component_ar => 'Component name (Arabic)';

	/// en: 'Component key'
	String get component_key => 'Component key';

	/// en: 'Display order'
	String get order => 'Display order';

	/// en: 'Structure total'
	String get total => 'Structure total';

	/// en: 'Student marks'
	String get student_marks => 'Student marks';

	/// en: 'Not entered'
	String get not_entered => 'Not entered';

	/// en: 'Absent from final exam'
	String get absent => 'Absent from final exam';

	/// en: 'Clear absence'
	String get clear_absence => 'Clear absence';

	/// en: 'Save marks'
	String get save_marks => 'Save marks';

	/// en: 'Submit for academic review'
	String get submit => 'Submit for academic review';

	/// en: 'Resubmit for academic review'
	String get resubmit => 'Resubmit for academic review';

	/// en: 'Submit all grades for this course and term? Teaching edits will lock after submission.'
	String get submit_confirm => 'Submit all grades for this course and term? Teaching edits will lock after submission.';

	/// en: 'Cancel'
	String get cancel => 'Cancel';

	/// en: 'Confirm submission'
	String get confirm => 'Confirm submission';

	/// en: 'Incomplete — every component mark is required, or record an authorized final exam absence.'
	String get incomplete => 'Incomplete — every component mark is required, or record an authorized final exam absence.';

	/// en: 'Complete'
	String get ready => 'Complete';

	/// en: 'Invalid'
	String get invalid => 'Invalid';

	/// en: 'No approved student attempts are available for this course and term.'
	String get no_students => 'No approved student attempts are available for this course and term.';

	/// en: 'Student'
	String get student => 'Student';

	/// en: 'Marks saved by the server.'
	String get marks_saved => 'Marks saved by the server.';

	/// en: 'Grade structure saved.'
	String get structure_saved => 'Grade structure saved.';

	/// en: 'Grades submitted. Teaching edits are now locked.'
	String get submitted_ok => 'Grades submitted. Teaching edits are now locked.';

	/// en: 'Only up to two decimal places are allowed.'
	String get invalid_precision => 'Only up to two decimal places are allowed.';

	/// en: 'Enter a valid non-negative mark within the component maximum.'
	String get invalid_number => 'Enter a valid non-negative mark within the component maximum.';

	/// en: 'The change could not be saved. Review access and values, then reload.'
	String get server_error => 'The change could not be saved. Review access and values, then reload.';

	/// en: 'Reload'
	String get reload => 'Reload';

	/// en: 'Server preview'
	String get preview => 'Server preview';

	/// en: 'Validation state'
	String get status => 'Validation state';

	/// en: 'This is a draft teaching preview, not a published student result.'
	String get gpa_preview_notice => 'This is a draft teaching preview, not a published student result.';

	/// en: 'This grading context is read-only.'
	String get locked => 'This grading context is read-only.';

	/// en: 'Grades are not configured yet for this course and term.'
	String get no_context => 'Grades are not configured yet for this course and term.';

	/// en: 'Choose a student'
	String get select_student => 'Choose a student';

	/// en: 'Numeric total'
	String get student_total => 'Numeric total';

	/// en: 'Final exam absence recorded'
	String get abs_status => 'Final exam absence recorded';

	/// en: 'Published student grades will be available in a later S2 phase.'
	String get future_student => 'Published student grades will be available in a later S2 phase.';

	/// en: 'Edit structure'
	String get manage_structure => 'Edit structure';

	/// en: 'Mark entry'
	String get enter_marks => 'Mark entry';

	/// en: 'Save'
	String get save => 'Save';

	/// en: 'Edit'
	String get edit => 'Edit';

	/// en: 'Remove'
	String get remove => 'Remove';

	/// en: 'A later S2 decision is required before this score can be classified.'
	String get not_classified => 'A later S2 decision is required before this score can be classified.';

	/// en: 'Save at most 500 changed marks at a time.'
	String get batch_too_large => 'Save at most 500 changed marks at a time.';

	/// en: 'Manage TA access'
	String get manage_ta_access => 'Manage TA access';

	/// en: 'No teaching assistants are assigned to this course and term.'
	String get no_assigned_tas => 'No teaching assistants are assigned to this course and term.';

	/// en: 'TA component access updated.'
	String get ta_access_saved => 'TA component access updated.';
}

// Path: attendance.subjects
class TranslationsAttendanceSubjectsEn {
	TranslationsAttendanceSubjectsEn.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Artificial Intelligence'
	String get ai => 'Artificial Intelligence';

	/// en: 'Machine Learning'
	String get machine_learning => 'Machine Learning';

	/// en: 'Ethics in IT'
	String get ethics => 'Ethics in IT';

	/// en: 'Advanced Calculus'
	String get calculus => 'Advanced Calculus';
}

// Path: professor.stats
class TranslationsProfessorStatsEn {
	TranslationsProfessorStatsEn.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Groups'
	String get groups => 'Groups';

	/// en: 'Total Students'
	String get students => 'Total Students';

	/// en: 'Teaching Assistants'
	String get tas => 'Teaching Assistants';

	/// en: 'Rating'
	String get rating => 'Rating';

	/// en: 'Shared Files'
	String get shared_files => 'Shared Files';

	/// en: 'Office Hours'
	String get office_hours => 'Office Hours';
}

// Path: professor.quick_actions
class TranslationsProfessorQuickActionsEn {
	TranslationsProfessorQuickActionsEn.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Urgent'
	String get urgent => 'Urgent';

	/// en: 'Upload'
	String get upload => 'Upload';

	/// en: 'Message'
	String get message => 'Message';

	/// en: 'Clicked'
	String get action_clicked => 'Clicked';
}

// Path: professor.profile
class TranslationsProfessorProfileEn {
	TranslationsProfessorProfileEn.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Urgent Announcements'
	String get urgent_announcements => 'Urgent Announcements';

	/// en: 'Teaching Assistants'
	String get teaching_assistants => 'Teaching Assistants';

	/// en: 'Shared Resources'
	String get shared_resources => 'Shared Resources';

	/// en: 'Office Hours'
	String get office_hours => 'Office Hours';
}

// Path: roles.categories
class TranslationsRolesCategoriesEn {
	TranslationsRolesCategoriesEn.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Academic Leadership'
	String get academic_leadership => 'Academic Leadership';

	/// en: 'Teaching Staff'
	String get teaching_staff => 'Teaching Staff';

	/// en: 'Student Affairs'
	String get student_affairs => 'Student Affairs';

	/// en: 'Student Roles'
	String get student_roles => 'Student Roles';

	/// en: 'Facilities & Security'
	String get facilities_security => 'Facilities & Security';

	/// en: 'External Roles'
	String get external_roles => 'External Roles';
}

// Path: roles.names
class TranslationsRolesNamesEn {
	TranslationsRolesNamesEn.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Rector / President'
	String get rector => 'Rector / President';

	/// en: 'Dean'
	String get dean => 'Dean';

	/// en: 'Department Head'
	String get department_head => 'Department Head';

	/// en: 'Academic Coordinator'
	String get academic_coordinator => 'Academic Coordinator';

	/// en: 'Professor / Instructor'
	String get professor => 'Professor / Instructor';

	/// en: 'Lecturer'
	String get lecturer => 'Lecturer';

	/// en: 'Teaching Assistant'
	String get teaching_assistant => 'Teaching Assistant';

	/// en: 'Registrar Officer'
	String get registrar_officer => 'Registrar Officer';

	/// en: 'Academic Advisor'
	String get academic_advisor => 'Academic Advisor';

	/// en: 'Librarian'
	String get librarian => 'Librarian';

	/// en: 'Freshman'
	String get freshman => 'Freshman';

	/// en: 'Regular Student'
	String get regular_student => 'Regular Student';

	/// en: 'Student'
	String get student => 'Student';

	/// en: 'Class Representative'
	String get class_representative => 'Class Representative';

	/// en: 'Alumni'
	String get alumni => 'Alumni';

	/// en: 'Dorm Supervisor'
	String get dorm_supervisor => 'Dorm Supervisor';

	/// en: 'Security Officer'
	String get security_officer => 'Security Officer';

	/// en: 'Guest'
	String get guest => 'Guest';

	/// en: 'Parent / Guardian'
	String get parent => 'Parent / Guardian';

	/// en: 'Recruiter'
	String get recruiter => 'Recruiter';

	/// en: 'Assistant Head of Department'
	String get assistant_hod => 'Assistant Head of Department';
}

// Path: roles.descriptions
class TranslationsRolesDescriptionsEn {
	TranslationsRolesDescriptionsEn.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'University president with full academic oversight'
	String get rector => 'University president with full academic oversight';

	/// en: 'Head of a college/faculty'
	String get dean => 'Head of a college/faculty';

	/// en: 'Head of an academic department'
	String get department_head => 'Head of an academic department';

	/// en: 'Coordinates academic programs and scheduling'
	String get academic_coordinator => 'Coordinates academic programs and scheduling';

	/// en: 'Faculty member who teaches and manages courses'
	String get professor => 'Faculty member who teaches and manages courses';

	/// en: 'Teaches courses without full professor privileges'
	String get lecturer => 'Teaches courses without full professor privileges';

	/// en: 'Assists professors with grading, labs, and tutorials'
	String get teaching_assistant => 'Assists professors with grading, labs, and tutorials';

	/// en: 'Manages student enrollment and registration'
	String get registrar_officer => 'Manages student enrollment and registration';

	/// en: 'Guides students through academic planning'
	String get academic_advisor => 'Guides students through academic planning';

	/// en: 'Manages library resources and materials'
	String get librarian => 'Manages library resources and materials';

	/// en: 'First-year student with limited system access'
	String get freshman => 'First-year student with limited system access';

	/// en: 'Full student with all standard academic privileges'
	String get regular_student => 'Full student with all standard academic privileges';

	/// en: 'General student role'
	String get student => 'General student role';

	/// en: 'Student leader who represents the class body'
	String get class_representative => 'Student leader who represents the class body';

	/// en: 'Graduated student with limited access'
	String get alumni => 'Graduated student with limited access';

	/// en: 'Manages student dormitory operations'
	String get dorm_supervisor => 'Manages student dormitory operations';

	/// en: 'Campus security and access control'
	String get security_officer => 'Campus security and access control';

	/// en: 'Temporary visitor with minimal access'
	String get guest => 'Temporary visitor with minimal access';

	/// en: 'Can view linked student progress and grades'
	String get parent => 'Can view linked student progress and grades';

	/// en: 'External recruitment organization'
	String get recruiter => 'External recruitment organization';

	/// en: 'Assists the head of an academic department'
	String get assistant_hod => 'Assists the head of an academic department';
}

// Path: shared.tutorial_guides
class TranslationsSharedTutorialGuidesEn {
	TranslationsSharedTutorialGuidesEn.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Choose an area below to read its guide and open it. The available areas follow your account permissions.'
	String get intro => 'Choose an area below to read its guide and open it. The available areas follow your account permissions.';

	/// en: 'Read posts in Feed. Open a post to read its comments. Available publishing actions depend on your permissions.'
	String get feed => 'Read posts in Feed. Open a post to read its comments. Available publishing actions depend on your permissions.';

	/// en: 'Open Messages to view your conversations. Choose a conversation to read its history and send a text message.'
	String get messages => 'Open Messages to view your conversations. Choose a conversation to read its history and send a text message.';

	/// en: 'Open Courses and choose a course to enter its workspace. Use the available sections to view its materials, schedule, and permitted course activities.'
	String get courses => 'Open Courses and choose a course to enter its workspace. Use the available sections to view its materials, schedule, and permitted course activities.';

	/// en: 'Open University to find academic, records, finance, and directory services. Available services and operations depend on your permissions.'
	String get university => 'Open University to find academic, records, finance, and directory services. Available services and operations depend on your permissions.';

	/// en: 'Open Profile / More to find your account, preferences, and help. Use Appearance to select System, Light, or Dark, and Language to change the app language.'
	String get more => 'Open Profile / More to find your account, preferences, and help. Use Appearance to select System, Light, or Dark, and Language to change the app language.';
}

// Path: messaging.presence
class TranslationsMessagingPresenceEn {
	TranslationsMessagingPresenceEn.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Online'
	String get online => 'Online';

	/// en: 'Away'
	String get away => 'Away';

	/// en: 'Offline'
	String get offline => 'Offline';

	/// en: 'Do Not Disturb'
	String get dnd => 'Do Not Disturb';

	/// en: 'Invisible'
	String get invisible => 'Invisible';

	/// en: 'Presence and privacy'
	String get settings => 'Presence and privacy';

	/// en: 'Show online status'
	String get show_online => 'Show online status';

	/// en: 'Show last seen'
	String get show_last_seen => 'Show last seen';

	/// en: 'Your activity and last seen are hidden from other users.'
	String get invisible_help => 'Your activity and last seen are hidden from other users.';

	/// en: 'Messages and unread counts remain available. Nonessential chat interruptions are silenced.'
	String get dnd_help => 'Messages and unread counts remain available. Nonessential chat interruptions are silenced.';

	/// en: 'Duration'
	String get duration => 'Duration';

	/// en: '${count} minutes'
	String minutes({required Object count}) => '${count} minutes';

	/// en: 'Daily DND schedule'
	String get schedule => 'Daily DND schedule';

	/// en: 'Start time'
	String get start => 'Start time';

	/// en: 'End time'
	String get end => 'End time';

	/// en: 'Time zone (IANA, for example UTC)'
	String get timezone => 'Time zone (IANA, for example UTC)';

	/// en: 'Last seen ${time}'
	String last_seen({required Object time}) => 'Last seen ${time}';

	/// en: 'Clear schedule'
	String get clear_schedule => 'Clear schedule';
}

// Path: messaging.media
class TranslationsMessagingMediaEn {
	TranslationsMessagingMediaEn.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Text on image'
	String get text_on_image => 'Text on image';

	/// en: 'Draw on image'
	String get draw_image => 'Draw on image';

	/// en: 'Crop image'
	String get crop_image => 'Crop image';

	/// en: 'Horizontal crop'
	String get crop_horizontal => 'Horizontal crop';

	/// en: 'Vertical crop'
	String get crop_vertical => 'Vertical crop';

	/// en: 'Edit image'
	String get edit_image => 'Edit image';

	/// en: 'Apply edits'
	String get apply_edits => 'Apply edits';

	/// en: 'Undo edit'
	String get undo_edit => 'Undo edit';

	/// en: 'Redo edit'
	String get redo_edit => 'Redo edit';

	/// en: 'Rotate clockwise'
	String get rotate_image => 'Rotate clockwise';

	/// en: 'Mirror image'
	String get mirror_image => 'Mirror image';

	/// en: 'Crop to square'
	String get crop_square => 'Crop to square';

	/// en: 'Photos & Videos'
	String get photos_videos => 'Photos & Videos';

	/// en: 'Documents'
	String get documents => 'Documents';

	/// en: 'Audio'
	String get audio => 'Audio';

	/// en: 'Hold to record a voice message'
	String get hold_to_record => 'Hold to record a voice message';

	/// en: 'Recording'
	String get recording => 'Recording';

	/// en: 'Recording locked'
	String get recording_locked => 'Recording locked';

	/// en: 'Swipe up to lock · Swipe left to cancel'
	String get swipe_guidance => 'Swipe up to lock · Swipe left to cancel';

	/// en: 'Lock recording'
	String get lock_recording => 'Lock recording';

	/// en: 'Attach media'
	String get attach => 'Attach media';

	/// en: 'Images'
	String get images => 'Images';

	/// en: 'Video'
	String get videos => 'Video';

	/// en: 'Files and audio'
	String get files => 'Files and audio';

	/// en: 'Voice message'
	String get record_voice => 'Voice message';

	/// en: 'Caption (optional)'
	String get caption => 'Caption (optional)';

	/// en: 'Attachment preview'
	String get preview => 'Attachment preview';

	/// en: 'Preparing…'
	String get preparing => 'Preparing…';

	/// en: 'Up to 10 files, 25 MB each. Interrupted browser uploads may require selecting the original file again.'
	String get limits => 'Up to 10 files, 25 MB each. Interrupted browser uploads may require selecting the original file again.';

	/// en: 'Unable to prepare this file. Check its type and 25 MB limit, then try again.'
	String get selection_error => 'Unable to prepare this file. Check its type and 25 MB limit, then try again.';

	/// en: '${size} MB'
	String size_label({required Object size}) => '${size} MB';

	/// en: '${time} seconds'
	String duration({required Object time}) => '${time} seconds';

	/// en: 'Play'
	String get play => 'Play';

	/// en: 'Pause'
	String get pause => 'Pause';

	/// en: 'Resume'
	String get resume => 'Resume';

	/// en: 'Stop'
	String get stop => 'Stop';

	/// en: 'Playback position'
	String get seek => 'Playback position';

	/// en: 'Discard'
	String get discard => 'Discard';

	/// en: 'Start recording'
	String get start_recording => 'Start recording';

	/// en: 'Microphone access or recording is unavailable. Check permission and try again.'
	String get microphone_error => 'Microphone access or recording is unavailable. Check permission and try again.';

	/// en: 'Uploading ${name}'
	String uploading({required Object name}) => 'Uploading ${name}';

	/// en: 'Verifying media…'
	String get processing => 'Verifying media…';

	/// en: 'Stop upload'
	String get cancel_upload => 'Stop upload';

	/// en: 'Select original file'
	String get reselect => 'Select original file';

	/// en: 'Select the original file to resume, or remove this pending item.'
	String get missing_source => 'Select the original file to resume, or remove this pending item.';

	/// en: 'Download'
	String get download => 'Download';

	/// en: 'Share file'
	String get share => 'Share file';

	/// en: 'This exports a private copy outside HORUS. Access to that copy cannot be revoked.'
	String get export_notice => 'This exports a private copy outside HORUS. Access to that copy cannot be revoked.';

	/// en: 'File type checked. Malware scanning is not configured.'
	String get not_scanned => 'File type checked. Malware scanning is not configured.';

	/// en: 'Unable to export this file. Check access and try again.'
	String get export_failed => 'Unable to export this file. Check access and try again.';

	/// en: 'Document'
	String get document => 'Document';

	/// en: 'Camera'
	String get camera => 'Camera';

	/// en: 'Contact'
	String get contact => 'Contact';

	/// en: 'Poll'
	String get poll => 'Poll';

	/// en: 'Event'
	String get event => 'Event';

	/// en: 'New sticker'
	String get new_sticker => 'New sticker';

	/// en: 'Buffering video…'
	String get buffering => 'Buffering video…';

	/// en: 'Buffered media'
	String get buffered => 'Buffered media';

	/// en: 'Mute'
	String get mute => 'Mute';

	/// en: 'Unmute'
	String get unmute => 'Unmute';

	/// en: 'Full screen'
	String get fullscreen => 'Full screen';

	/// en: 'Media did not become ready. Check your connection and retry.'
	String get playback_timeout => 'Media did not become ready. Check your connection and retry.';

	/// en: 'This device has no compatible decoder for this media.'
	String get playback_unsupported => 'This device has no compatible decoder for this media.';

	/// en: 'This media could not be decoded or played. Retry, or choose a supported video format.'
	String get playback_error => 'This media could not be decoded or played. Retry, or choose a supported video format.';

	/// en: 'Microphone permission was denied. Allow microphone access for HORUS and try again.'
	String get permission_denied => 'Microphone permission was denied. Allow microphone access for HORUS and try again.';

	/// en: 'No microphone is available. Connect an input device and try again.'
	String get device_unavailable => 'No microphone is available. Connect an input device and try again.';

	/// en: 'No microphone signal was captured. Check the hardware mute and selected input, then record again.'
	String get no_signal => 'No microphone signal was captured. Check the hardware mute and selected input, then record again.';

	/// en: 'Recording stopped unexpectedly. Check the microphone and try again.'
	String get recording_failed => 'Recording stopped unexpectedly. Check the microphone and try again.';

	/// en: 'This runtime cannot capture the required audio format.'
	String get format_unsupported => 'This runtime cannot capture the required audio format.';

	/// en: 'Waiting for microphone permission and capture readiness…'
	String get requesting_permission => 'Waiting for microphone permission and capture readiness…';

	/// en: 'Cancel recording'
	String get cancel_recording => 'Cancel recording';

	/// en: 'This sharing capability is not connected. Nothing has been sent.'
	String get attachment_unavailable => 'This sharing capability is not connected. Nothing has been sent.';

	/// en: 'Camera capture is unavailable here. Use Photos & Videos to select existing media.'
	String get camera_unavailable => 'Camera capture is unavailable here. Use Photos & Videos to select existing media.';
}

// Path: messaging.workspace
class TranslationsMessagingWorkspaceEn {
	TranslationsMessagingWorkspaceEn.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Favorites'
	String get favorites => 'Favorites';

	/// en: 'Groups'
	String get groups => 'Groups';

	/// en: 'Communities'
	String get communities => 'Communities';

	/// en: 'My communities'
	String get my_communities => 'My communities';

	/// en: 'Calls'
	String get calls => 'Calls';

	/// en: 'New call'
	String get new_call => 'New call';

	/// en: 'New group call'
	String get group_call => 'New group call';

	/// en: 'Send call link'
	String get call_link => 'Send call link';

	/// en: 'Create group'
	String get new_group => 'Create group';

	/// en: 'Create community'
	String get new_community => 'Create community';

	/// en: 'Name'
	String get name => 'Name';

	/// en: 'Description'
	String get description => 'Description';

	/// en: 'Members'
	String get members => 'Members';

	/// en: 'Manage members'
	String get manage_members => 'Manage members';

	/// en: 'Manage groups'
	String get manage_groups => 'Manage groups';

	/// en: 'Local preview · not published'
	String get preview => 'Local preview · not published';

	/// en: 'No call history available'
	String get no_calls => 'No call history available';

	/// en: 'No communities available'
	String get no_communities => 'No communities available';

	/// en: 'Conversation favorites are coming soon'
	String get no_favorites => 'Conversation favorites are coming soon';

	/// en: 'Create poll'
	String get create_poll => 'Create poll';

	/// en: 'Question'
	String get question => 'Question';

	/// en: 'Answer choice'
	String get option => 'Answer choice';

	/// en: 'Add choice'
	String get add_option => 'Add choice';

	/// en: 'Enter a question and at least two different choices.'
	String get poll_validation => 'Enter a question and at least two different choices.';

	/// en: 'Publish'
	String get publish => 'Publish';

	/// en: 'Vote'
	String get vote => 'Vote';

	/// en: 'Recording paused'
	String get paused => 'Recording paused';

	/// en: 'Resume recording'
	String get resume => 'Resume recording';

	/// en: 'View once'
	String get view_once => 'View once';

	/// en: 'Protected one-time access and expiration are not available yet. This preview does not enable them.'
	String get privacy_unavailable => 'Protected one-time access and expiration are not available yet. This preview does not enable them.';

	/// en: 'Select messages'
	String get select_messages => 'Select messages';

	/// en: 'Mute notifications'
	String get mute => 'Mute notifications';

	/// en: 'Disappearing messages'
	String get disappearing => 'Disappearing messages';

	/// en: 'Clear chat'
	String get clear_chat => 'Clear chat';

	/// en: 'Delete chat'
	String get delete_chat => 'Delete chat';

	/// en: 'This action is not available yet. No messages or memberships will be changed.'
	String get confirm_unavailable => 'This action is not available yet. No messages or memberships will be changed.';

	/// en: 'Stickers'
	String get stickers => 'Stickers';

	/// en: 'GIFs'
	String get gifs => 'GIFs';

	/// en: 'Selected messages'
	String get selected => 'Selected messages';

	/// en: 'Choose participants'
	String get choose_people => 'Choose participants';

	/// en: 'No authorized participants available'
	String get no_people => 'No authorized participants available';

	/// en: 'Prepare a call link. Link generation will be available when calling is connected.'
	String get call_link_help => 'Prepare a call link. Link generation will be available when calling is connected.';

	/// en: 'Calls are not connected yet. No call history or links are generated.'
	String get calls_help => 'Calls are not connected yet. No call history or links are generated.';

	/// en: 'Organize groups in one place. Preview a community locally; publishing is coming soon.'
	String get community_help => 'Organize groups in one place. Preview a community locally; publishing is coming soon.';

	/// en: 'Enter a name.'
	String get name_required => 'Enter a name.';

	/// en: 'Group administrator'
	String get group_admin => 'Group administrator';

	/// en: 'Conversation menu'
	String get conversation_menu => 'Conversation menu';

	/// en: 'Group details'
	String get group_details => 'Group details';

	/// en: 'Report conversation'
	String get report_conversation => 'Report conversation';

	/// en: 'Open poll'
	String get poll_open => 'Open poll';

	/// en: 'Poll closed'
	String get poll_closed => 'Poll closed';

	/// en: 'Poll expired'
	String get poll_expired => 'Poll expired';

	/// en: 'Playback speed'
	String get playback_speed => 'Playback speed';

	/// en: 'More attachments: $count'
	String more_media({required Object count}) => 'More attachments: ${count}';

	/// en: 'Selected attachments: $count'
	String selection_count({required Object count}) => 'Selected attachments: ${count}';

	/// en: 'Incoming call'
	String get call_incoming => 'Incoming call';

	/// en: 'Outgoing call'
	String get call_outgoing => 'Outgoing call';

	/// en: 'Missed call'
	String get call_missed => 'Missed call';

	/// en: 'Off'
	String get off => 'Off';

	/// en: '24 hours'
	String get one_day => '24 hours';

	/// en: '7 days'
	String get one_week => '7 days';

	/// en: '30 days'
	String get one_month => '30 days';

	/// en: '90 days'
	String get quarter => '90 days';
}

// Path: ui.welcome
class TranslationsUiWelcomeEn {
	TranslationsUiWelcomeEn.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'HORUS'
	String get horus => 'HORUS';

	/// en: 'Horus University — Egypt'
	String get horus_university_egypt => 'Horus University — Egypt';

	/// en: 'HORUS UNIVERSITY'
	String get horus_university => 'HORUS UNIVERSITY';
}

// Path: ui.style
class TranslationsUiStyleEn {
	TranslationsUiStyleEn.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Applying Classic Style...'
	String get applying_classic_style => 'Applying Classic Style...';

	/// en: 'Applying Glass Style...'
	String get applying_glass_style => 'Applying Glass Style...';
}

// Path: ui.language_switch
class TranslationsUiLanguageSwitchEn {
	TranslationsUiLanguageSwitchEn.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'جاري التحويل للعربية...'
	String get arabic => 'جاري التحويل للعربية...';

	/// en: 'Wechsel zu Deutsch...'
	String get german => 'Wechsel zu Deutsch...';

	/// en: '正在切换到中文...'
	String get chinese => '正在切换到中文...';

	/// en: 'Switching to English...'
	String get english => 'Switching to English...';
}

// Path: ui.languages
class TranslationsUiLanguagesEn {
	TranslationsUiLanguagesEn.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'English'
	String get english => 'English';

	/// en: 'العربية'
	String get arabic => 'العربية';

	/// en: 'Deutsch'
	String get german => 'Deutsch';

	/// en: '中文'
	String get chinese => '中文';
}

// Path: ui.digital_id_card_back
class TranslationsUiDigitalIdCardBackEn {
	TranslationsUiDigitalIdCardBackEn.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'ENCRYPTED VERIFICATION SYSTEM'
	String get encrypted_verification_system => 'ENCRYPTED VERIFICATION SYSTEM';
}

// Path: ui.schedule_builder
class TranslationsUiScheduleBuilderEn {
	TranslationsUiScheduleBuilderEn.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'B1, B2, B3'
	String get b1_b2_b3 => 'B1, B2, B3';

	/// en: 'The timetable editor could not be loaded.'
	String get schedule_builder_could_not_be_loaded => 'The timetable editor could not be loaded.';

	/// en: 'Priority policy is unavailable.'
	String get priority_policy_is_unavailable => 'Priority policy is unavailable.';

	/// en: 'Choose an available time slot.'
	String get choose_an_available_time_slot => 'Choose an available time slot.';

	/// en: 'Unable to verify this time slot.'
	String get unable_to_verify_this_time_slot => 'Unable to verify this time slot.';

	/// en: 'The schedule item could not be saved.'
	String get the_schedule_item_could_not_be_saved => 'The schedule item could not be saved.';

	/// en: 'The schedule item could not be removed.'
	String get the_schedule_item_could_not_be_removed => 'The schedule item could not be removed.';

	/// en: 'Choose a valid opening and closing time.'
	String get choose_a_valid_opening_and_closing_time => 'Choose a valid opening and closing time.';

	/// en: 'This registration period has already started. This action cannot change it.'
	String get registration_window_has_started => 'This registration period has already started. This action cannot change it.';

	/// en: 'Select an active term and publish the priority tiers before saving the registration period.'
	String get registration_window_prerequisite => 'Select an active term and publish the priority tiers before saving the registration period.';

	/// en: 'Registration window saved.'
	String get registration_window_saved => 'Registration window saved.';

	/// en: 'The registration window could not be saved.'
	String get the_registration_window_could_not_be_saved => 'The registration window could not be saved.';

	/// en: 'GPA priority policy saved.'
	String get gpa_priority_policy_saved => 'GPA priority policy saved.';

	/// en: 'Priority policy was not saved. Check GPA and offsets.'
	String get priority_policy_was_not_saved_check_gpa_and_offsets => 'Priority policy was not saved. Check GPA and offsets.';

	/// en: 'Registration priority snapshot published.'
	String get registration_priority_snapshot_published => 'Registration priority snapshot published.';

	/// en: 'The priority snapshot could not be published.'
	String get the_priority_snapshot_could_not_be_published => 'The priority snapshot could not be published.';

	/// en: 'The main group could not be created.'
	String get the_main_group_could_not_be_created => 'The main group could not be created.';

	/// en: 'Timetable'
	String get timetable => 'Timetable';

	/// en: 'Registration periods'
	String get registration_access => 'Registration periods';

	/// en: 'Course'
	String get course => 'Course';

	/// en: 'Main Group'
	String get main_group => 'Main Group';

	/// en: 'Section / Sub-section'
	String get section_sub_section => 'Section / Sub-section';

	/// en: 'All sections / Main Group meeting'
	String get all_sections_main_group_meeting => 'All sections / Main Group meeting';

	/// en: 'Day'
	String get day => 'Day';

	/// en: 'Activity'
	String get activity => 'Activity';

	/// en: 'Lab'
	String get lab => 'Lab';

	/// en: 'Tutorial'
	String get tutorial => 'Tutorial';

	/// en: 'None'
	String get none => 'None';

	/// en: 'Building / campus'
	String get building_campus => 'Building / campus';

	/// en: 'Room / hall / lab'
	String get room_hall_lab => 'Room / hall / lab';

	/// en: 'This time slot is available'
	String get this_time_slot_is_available => 'This time slot is available';

	/// en: 'Saving…'
	String get saving => 'Saving…';

	/// en: 'Add timetable activity'
	String get add_timetable_activity => 'Add timetable activity';

	/// en: 'Published timetable'
	String get published_timetable => 'Published timetable';

	/// en: 'Registration period'
	String get registration_window => 'Registration period';

	/// en: 'College-wide window'
	String get college_wide_window => 'College-wide window';

	/// en: 'Window for your assigned course'
	String get window_for_your_assigned_course => 'Window for your assigned course';

	/// en: 'Department window'
	String get department_window => 'Department window';

	/// en: 'Window scope course'
	String get window_scope_course => 'Window scope course';

	/// en: 'Applicable scope'
	String get applicable_scope => 'Applicable scope';

	/// en: 'Choose opening time'
	String get choose_opening_time => 'Choose opening time';

	/// en: 'Choose closing time'
	String get choose_closing_time => 'Choose closing time';

	/// en: 'Save registration period'
	String get save_registration_window => 'Save registration period';

	/// en: 'College GPA priority bands'
	String get college_gpa_priority_bands => 'College GPA priority bands';

	/// en: 'Minimum GPA'
	String get minimum_gpa => 'Minimum GPA';

	/// en: 'Opens after (min)'
	String get opens_after_min => 'Opens after (min)';

	/// en: 'Save GPA policy'
	String get save_gpa_policy => 'Save GPA policy';

	/// en: 'Publish semester GPA snapshot'
	String get publish_semester_gpa_snapshot => 'Publish semester GPA snapshot';

	/// en: 'Publish once at the approved cutoff before opening registration. The snapshot remains fixed for the period.'
	String get publish_once_at_the_approved_cutoff_before_opening_registration => 'Publish once at the approved cutoff before opening registration. The snapshot remains fixed for the period.';

	/// en: 'Create Main Group'
	String get create_main_group => 'Create Main Group';

	/// en: 'Group name'
	String get group_name => 'Group name';

	/// en: 'Group capacity'
	String get group_capacity => 'Group capacity';

	/// en: 'Sections (comma-separated)'
	String get sections_comma_separated => 'Sections (comma-separated)';

	/// en: 'Section seats are distributed evenly. Any remainder is spread in order.'
	String get section_seats_are_distributed_evenly_any_remainder_is_spread => 'Section seats are distributed evenly. Any remainder is spread in order.';

	/// en: 'Create group'
	String get create_group => 'Create group';

	/// en: 'All group'
	String get all_group => 'All group';

	/// en: 'Available time slot'
	String get available_time_slot => 'Available time slot';
}

// Path: ui.course_file_actions
class TranslationsUiCourseFileActionsEn {
	TranslationsUiCourseFileActionsEn.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'File launcher unavailable.'
	String get file_launcher_unavailable => 'File launcher unavailable.';
}

// Path: ui.registration
class TranslationsUiRegistrationEn {
	TranslationsUiRegistrationEn.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Registration could not be loaded. Try again.'
	String get registration_could_not_be_loaded_try_again => 'Registration could not be loaded. Try again.';

	/// en: 'Updating registration details'
	String get refreshing_registration_details => 'Updating registration details';

	/// en: 'Registration details could not be refreshed.'
	String get registration_details_could_not_be_refreshed => 'Registration details could not be refreshed.';

	/// en: 'Registration is awaiting tuition payment.'
	String get awaiting_tuition_payment => 'Registration is awaiting tuition payment.';

	/// en: 'Payment was received. Final registration is pending.'
	String get paid_registration_pending => 'Payment was received. Final registration is pending.';

	/// en: 'Your tuition payment is under review.'
	String get tuition_payment_under_review => 'Your tuition payment is under review.';

	/// en: 'Your registration hold has expired.'
	String get registration_hold_expired => 'Your registration hold has expired.';

	/// en: 'Registration confirmed and locked.'
	String get registration_confirmed_and_locked => 'Registration confirmed and locked.';

	/// en: 'Registration could not be completed. Refresh and review your selection.'
	String get registration_could_not_be_completed_refresh_and_review_your => 'Registration could not be completed. Refresh and review your selection.';

	/// en: 'Registration schedule is not configured.'
	String get registration_schedule_is_not_configured => 'Registration schedule is not configured.';

	/// en: 'Registration Closed'
	String get registration_closed => 'Registration Closed';

	/// en: 'Registration Open'
	String get registration_open => 'Registration Open';

	/// en: 'Your registration is confirmed and locked for this semester.'
	String get your_registration_is_confirmed_and_locked_for_this_semester => 'Your registration is confirmed and locked for this semester.';

	/// en: 'Choose courses'
	String get choose_courses => 'Choose courses';

	/// en: 'One group for all selected courses'
	String get one_group_for_all_selected_courses => 'One group for all selected courses';

	/// en: 'Live timetable preview'
	String get live_timetable_preview => 'Live timetable preview';

	/// en: 'Select courses to preview the timetable.'
	String get select_courses_to_preview_the_timetable => 'Select courses to preview the timetable.';

	/// en: 'No published timetable is available for this combination yet.'
	String get no_published_timetable_is_available_for_this_combination_yet => 'No published timetable is available for this combination yet.';

	/// en: 'Published timetable conflict. Registration is blocked; contact academic affairs.'
	String get published_timetable_conflict_registration_is_blocked_contact_academic_affairs => 'Published timetable conflict. Registration is blocked; contact academic affairs.';

	/// en: 'Review registration'
	String get review_registration => 'Review registration';

	/// en: 'Confirmation is locked until the server-authorized priority window opens.'
	String get confirmation_is_locked_until_the_server_authorized_priority_window => 'Confirmation is locked until the server-authorized priority window opens.';

	/// en: 'Review before confirming'
	String get review_before_confirming => 'Review before confirming';

	/// en: 'Weekly timetable'
	String get weekly_timetable => 'Weekly timetable';

	/// en: 'Back to edit'
	String get back_to_edit => 'Back to edit';

	/// en: 'Confirming…'
	String get confirming => 'Confirming…';

	/// en: 'Submit registration'
	String get submit_registration => 'Submit registration';

	/// en: 'Resolve the credit, capacity, or timetable requirement before confirmation.'
	String get resolve_the_credit_capacity_or_timetable_requirement_before_confirmation => 'Resolve the credit, capacity, or timetable requirement before confirmation.';

	/// en: 'Your GPA'
	String get your_gpa => 'Your GPA';

	/// en: 'Pending publication'
	String get pending_publication => 'Pending publication';

	/// en: 'Priority tier'
	String get priority_tier => 'Priority tier';

	/// en: 'Opens'
	String get opens => 'Opens';

	/// en: 'Closes'
	String get closes => 'Closes';

	/// en: 'class'
	String get class_activity => 'class';
}

// Path: ui.about
class TranslationsUiAboutEn {
	TranslationsUiAboutEn.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Developed and led by Axe under GT'
	String get developed_and_led_by_axe_under_gt => 'Developed and led by Axe under GT';

	/// en: 'Flutter / Dart'
	String get flutter_dart => 'Flutter / Dart';

	/// en: 'Supabase'
	String get supabase => 'Supabase';

	/// en: '© 2026 GT. All rights reserved.'
	String get copyright_2026_gt_all_rights_reserved => '© 2026 GT. All rights reserved.';

	/// en: 'v1.0.0'
	String get v1_0_0 => 'v1.0.0';
}

// Path: ui.horus_app
class TranslationsUiHorusAppEn {
	TranslationsUiHorusAppEn.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Horus'
	String get horus => 'Horus';
}

// Path: ui.digital_id_theme_repository
class TranslationsUiDigitalIdThemeRepositoryEn {
	TranslationsUiDigitalIdThemeRepositoryEn.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Applied Health Sciences'
	String get applied_health_sciences => 'Applied Health Sciences';

	/// en: 'Business Admin'
	String get business_admin => 'Business Admin';

	/// en: 'Dentistry'
	String get dentistry => 'Dentistry';

	/// en: 'Engineering'
	String get engineering => 'Engineering';

	/// en: 'Fine Arts'
	String get fine_arts => 'Fine Arts';

	/// en: 'Human Medicine'
	String get human_medicine => 'Human Medicine';

	/// en: 'Languages & Translation'
	String get languages_translation => 'Languages & Translation';

	/// en: 'Pharmacy'
	String get pharmacy => 'Pharmacy';

	/// en: 'Physical Therapy'
	String get physical_therapy => 'Physical Therapy';

	/// en: 'Medical Laboratories'
	String get medical_laboratories => 'Medical Laboratories';

	/// en: 'Radiology & Imaging'
	String get radiology_imaging => 'Radiology & Imaging';

	/// en: 'Respiratory Care'
	String get respiratory_care => 'Respiratory Care';

	/// en: 'Dental Prosthetics'
	String get dental_prosthetics => 'Dental Prosthetics';

	/// en: 'Health Admin'
	String get health_admin => 'Health Admin';

	/// en: 'Management'
	String get management => 'Management';

	/// en: 'Accounting (EN)'
	String get accounting_en => 'Accounting (EN)';

	/// en: 'Business (EN)'
	String get business_en => 'Business (EN)';

	/// en: 'Basic Dental Sciences'
	String get basic_dental_sciences => 'Basic Dental Sciences';

	/// en: 'Clinical Sciences'
	String get clinical_sciences => 'Clinical Sciences';

	/// en: 'Oral Surgery'
	String get oral_surgery => 'Oral Surgery';

	/// en: 'Orthodontics'
	String get orthodontics => 'Orthodontics';

	/// en: 'Periodontology'
	String get periodontology => 'Periodontology';

	/// en: 'Endodontics'
	String get endodontics => 'Endodontics';

	/// en: 'Architecture'
	String get architecture => 'Architecture';

	/// en: 'Mechanical Eng'
	String get mechanical_eng => 'Mechanical Eng';

	/// en: 'Electrical Eng'
	String get electrical_eng => 'Electrical Eng';

	/// en: 'AI Engineering'
	String get ai_engineering => 'AI Engineering';

	/// en: 'Interior Design'
	String get interior_design => 'Interior Design';

	/// en: 'Furniture Design'
	String get furniture_design => 'Furniture Design';

	/// en: 'Graphic Arts'
	String get graphic_arts => 'Graphic Arts';

	/// en: 'Animation'
	String get animation => 'Animation';

	/// en: 'Histology'
	String get histology => 'Histology';

	/// en: 'Anatomy'
	String get anatomy => 'Anatomy';

	/// en: 'Physiology'
	String get physiology => 'Physiology';

	/// en: 'Microbiology'
	String get microbiology => 'Microbiology';

	/// en: 'Forensic Medicine'
	String get forensic_medicine => 'Forensic Medicine';

	/// en: 'Public Health'
	String get public_health => 'Public Health';

	/// en: 'English Program'
	String get english_program => 'English Program';

	/// en: 'German Program'
	String get german_program => 'German Program';

	/// en: 'Chinese Program'
	String get chinese_program => 'Chinese Program';

	/// en: 'French Dept'
	String get french_dept => 'French Dept';

	/// en: 'Translation'
	String get translation => 'Translation';

	/// en: 'Pharma Chemistry'
	String get pharma_chemistry => 'Pharma Chemistry';

	/// en: 'Pharmacology'
	String get pharmacology => 'Pharmacology';

	/// en: 'Pharma Micro'
	String get pharma_micro => 'Pharma Micro';

	/// en: 'Pharma Tech'
	String get pharma_tech => 'Pharma Tech';

	/// en: 'Internal Medicine'
	String get internal_medicine => 'Internal Medicine';

	/// en: 'Women Health'
	String get women_health => 'Women Health';

	/// en: 'Surgery/Derma'
	String get surgery_derma => 'Surgery/Derma';

	/// en: 'Orthopedics'
	String get orthopedics => 'Orthopedics';

	/// en: 'Neurology'
	String get neurology => 'Neurology';

	/// en: 'Pediatrics'
	String get pediatrics => 'Pediatrics';

	/// en: 'Biomedical Computing'
	String get biomedical_computing => 'Biomedical Computing';

	/// en: 'Data Science'
	String get data_science => 'Data Science';

	/// en: 'Robotics'
	String get robotics => 'Robotics';
}

// Path: ui.formats
class TranslationsUiFormatsEn {
	TranslationsUiFormatsEn.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: '${value1} (${value2} seats)'
	String section_seats({required Object value1, required Object value2}) => '${value1} (${value2} seats)';

	/// en: '${value} minutes'
	String duration_minutes({required Object value}) => '${value} minutes';

	/// en: 'Selected: ${value1}–${value2}'
	String selected_time({required Object value1, required Object value2}) => 'Selected: ${value1}–${value2}';

	/// en: 'Opens: ${value}'
	String opens_at({required Object value}) => 'Opens: ${value}';

	/// en: 'Closes: ${value}'
	String closes_at({required Object value}) => 'Closes: ${value}';

	/// en: 'Tier ${value}'
	String priority_tier({required Object value}) => 'Tier ${value}';

	/// en: 'Unavailable · ${value1}–${value2}'
	String unavailable_time({required Object value1, required Object value2}) => 'Unavailable · ${value1}–${value2}';

	/// en: 'OUT OF ${value}'
	String out_of({required Object value}) => 'OUT OF ${value}';

	/// en: '${value} students'
	String student_count({required Object value}) => '${value} students';

	/// en: 'Action: ${value}'
	String staff_action({required Object value}) => 'Action: ${value}';

	/// en: '${value} EGP'
	String invoice_amount({required Object value}) => '${value} EGP';

	/// en: 'ID: ${value}'
	String student_identifier({required Object value}) => 'ID: ${value}';

	/// en: '${value} B'
	String file_size_bytes({required Object value}) => '${value} B';

	/// en: '${value} KiB'
	String file_size_kibibytes({required Object value}) => '${value} KiB';

	/// en: '${value} EGP'
	String balance_amount({required Object value}) => '${value} EGP';

	/// en: '${date}, ${time}'
	String registration_window_date_time({required Object date, required Object time}) => '${date}, ${time}';

	/// en: 'Registration opens in ${value}'
	String registration_opens_in({required Object value}) => 'Registration opens in ${value}';

	/// en: 'Priority registration opens in ${value}'
	String priority_opens_in({required Object value}) => 'Priority registration opens in ${value}';

	/// en: '${value} seats remaining'
	String remaining_seats({required Object value}) => '${value} seats remaining';

	/// en: 'Selected credits: ${value1} / ${value2} (minimum ${minimum})'
	String selected_credits({required Object value1, required Object value2, required Object minimum}) => 'Selected credits: ${value1} / ${value2} (minimum ${minimum})';

	/// en: 'Semester: ${value}'
	String semester_label({required Object value}) => 'Semester: ${value}';

	/// en: 'Main Group: ${value1} • Section: ${value2}'
	String selected_group_section({required Object value1, required Object value2}) => 'Main Group: ${value1}  •  Section: ${value2}';

	/// en: 'Allowed credits: ${minimum}–${maximum} • Selected: ${selected}'
	String allowed_credits({required Object minimum, required Object maximum, required Object selected}) => 'Allowed credits: ${minimum}–${maximum}  •  Selected: ${selected}';

	/// en: 'Capacity: ${value1}/${value2} • ${value3} seats remaining'
	String capacity_remaining({required Object value1, required Object value2, required Object value3}) => 'Capacity: ${value1}/${value2}  •  ${value3} seats remaining';

	/// en: '${value1} — ${value2} (${value3} cr) · ${value4}/${value5}'
	String course_registration_summary({required Object value1, required Object value2, required Object value3, required Object value4, required Object value5}) => '${value1} — ${value2} (${value3} cr) · ${value4}/${value5}';

	/// en: '${value} credit hours'
	String credit_hours({required Object value}) => '${value} credit hours';

	/// en: '🔒 Required: ${value1} — ${value2}'
	String prerequisite_required({required Object value1, required Object value2}) => '🔒 Required: ${value1} — ${value2}';

	/// en: 'Professor: ${value}'
	String professor_name({required Object value}) => 'Professor: ${value}';

	/// en: 'TA: ${value}'
	String teaching_assistant_name({required Object value}) => 'TA: ${value}';

	/// en: 'SYSTEM ALERT: ${value}'
	String system_alert({required Object value}) => 'SYSTEM ALERT: ${value}';
}

// Path: ui.horus_top_bar
class TranslationsUiHorusTopBarEn {
	TranslationsUiHorusTopBarEn.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'H'
	String get h => 'H';
}

// Path: ui.privacy
class TranslationsUiPrivacyEn {
	TranslationsUiPrivacyEn.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations
	late final TranslationsUiPrivacyCollectionEn collection = TranslationsUiPrivacyCollectionEn.internal(_root);
	late final TranslationsUiPrivacyUsageEn usage = TranslationsUiPrivacyUsageEn.internal(_root);
	late final TranslationsUiPrivacySecurityEn security = TranslationsUiPrivacySecurityEn.internal(_root);
	late final TranslationsUiPrivacySharingEn sharing = TranslationsUiPrivacySharingEn.internal(_root);
	late final TranslationsUiPrivacyRightsEn rights = TranslationsUiPrivacyRightsEn.internal(_root);
	late final TranslationsUiPrivacyContactEn contact = TranslationsUiPrivacyContactEn.internal(_root);

	/// en: '© 2026 Horus University'
	String get copyright => '© 2026 Horus University';
}

// Path: ui.route_recovery
class TranslationsUiRouteRecoveryEn {
	TranslationsUiRouteRecoveryEn.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'This link needs to be opened from Horus.'
	String get message => 'This link needs to be opened from Horus.';

	/// en: 'Return to Horus'
	String get return_to_horus => 'Return to Horus';
}

// Path: reference_copy.colleges
class TranslationsReferenceCopyCollegesEn {
	TranslationsReferenceCopyCollegesEn.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations
	late final TranslationsReferenceCopyCollegesDentistryEn dentistry = TranslationsReferenceCopyCollegesDentistryEn.internal(_root);
	late final TranslationsReferenceCopyCollegesPharmacyEn pharmacy = TranslationsReferenceCopyCollegesPharmacyEn.internal(_root);
	late final TranslationsReferenceCopyCollegesEngineeringEn engineering = TranslationsReferenceCopyCollegesEngineeringEn.internal(_root);
	late final TranslationsReferenceCopyCollegesPtEn pt = TranslationsReferenceCopyCollegesPtEn.internal(_root);
	late final TranslationsReferenceCopyCollegesBusinessEn business = TranslationsReferenceCopyCollegesBusinessEn.internal(_root);
	late final TranslationsReferenceCopyCollegesArtsEn arts = TranslationsReferenceCopyCollegesArtsEn.internal(_root);
	late final TranslationsReferenceCopyCollegesMedicineEn medicine = TranslationsReferenceCopyCollegesMedicineEn.internal(_root);
	late final TranslationsReferenceCopyCollegesHealthEn health = TranslationsReferenceCopyCollegesHealthEn.internal(_root);
	late final TranslationsReferenceCopyCollegesAiEn ai = TranslationsReferenceCopyCollegesAiEn.internal(_root);
	late final TranslationsReferenceCopyCollegesLinguisticsEn linguistics = TranslationsReferenceCopyCollegesLinguisticsEn.internal(_root);
	late final TranslationsReferenceCopyCollegesNursingEn nursing = TranslationsReferenceCopyCollegesNursingEn.internal(_root);
}

// Path: reference_copy.identity
class TranslationsReferenceCopyIdentityEn {
	TranslationsReferenceCopyIdentityEn.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations
	late final TranslationsReferenceCopyIdentityAppliedHealthEn applied_health = TranslationsReferenceCopyIdentityAppliedHealthEn.internal(_root);
	late final TranslationsReferenceCopyIdentityMedicalLaboratoriesTechnologyEn medical_laboratories_technology = TranslationsReferenceCopyIdentityMedicalLaboratoriesTechnologyEn.internal(_root);
	late final TranslationsReferenceCopyIdentityRadiologyAndImagingTechnologyEn radiology_and_imaging_technology = TranslationsReferenceCopyIdentityRadiologyAndImagingTechnologyEn.internal(_root);
	late final TranslationsReferenceCopyIdentityRespiratoryCareTechnologyEn respiratory_care_technology = TranslationsReferenceCopyIdentityRespiratoryCareTechnologyEn.internal(_root);
	late final TranslationsReferenceCopyIdentityDentalProstheticsTechnologyEn dental_prosthetics_technology = TranslationsReferenceCopyIdentityDentalProstheticsTechnologyEn.internal(_root);
	late final TranslationsReferenceCopyIdentityHealthAdministrationAndInformaticsTechnologyEn health_administration_and_informatics_technology = TranslationsReferenceCopyIdentityHealthAdministrationAndInformaticsTechnologyEn.internal(_root);
	late final TranslationsReferenceCopyIdentityBusinessEn business = TranslationsReferenceCopyIdentityBusinessEn.internal(_root);
	late final TranslationsReferenceCopyIdentityAccountingEn accounting = TranslationsReferenceCopyIdentityAccountingEn.internal(_root);
	late final TranslationsReferenceCopyIdentityBusinessManagementEn business_management = TranslationsReferenceCopyIdentityBusinessManagementEn.internal(_root);
	late final TranslationsReferenceCopyIdentityEconomicsEn economics = TranslationsReferenceCopyIdentityEconomicsEn.internal(_root);
	late final TranslationsReferenceCopyIdentityMarketingEn marketing = TranslationsReferenceCopyIdentityMarketingEn.internal(_root);
	late final TranslationsReferenceCopyIdentityAccountingEnglishEn accounting_english = TranslationsReferenceCopyIdentityAccountingEnglishEn.internal(_root);
	late final TranslationsReferenceCopyIdentityBusinessEnglishEn business_english = TranslationsReferenceCopyIdentityBusinessEnglishEn.internal(_root);
	late final TranslationsReferenceCopyIdentityDentistryEn dentistry = TranslationsReferenceCopyIdentityDentistryEn.internal(_root);
	late final TranslationsReferenceCopyIdentityBasicDentalSciencesEn basic_dental_sciences = TranslationsReferenceCopyIdentityBasicDentalSciencesEn.internal(_root);
	late final TranslationsReferenceCopyIdentityBasicMedicalClinicalSciencesEn basic_medical_clinical_sciences = TranslationsReferenceCopyIdentityBasicMedicalClinicalSciencesEn.internal(_root);
	late final TranslationsReferenceCopyIdentityOralMaxillofacialSurgeryEn oral_maxillofacial_surgery = TranslationsReferenceCopyIdentityOralMaxillofacialSurgeryEn.internal(_root);
	late final TranslationsReferenceCopyIdentityOrthodonticsPediatricDentistryEn orthodontics_pediatric_dentistry = TranslationsReferenceCopyIdentityOrthodonticsPediatricDentistryEn.internal(_root);
	late final TranslationsReferenceCopyIdentityPeriodontologyOralMedicineEn periodontology_oral_medicine = TranslationsReferenceCopyIdentityPeriodontologyOralMedicineEn.internal(_root);
	late final TranslationsReferenceCopyIdentityProsthodonticsEn prosthodontics = TranslationsReferenceCopyIdentityProsthodonticsEn.internal(_root);
	late final TranslationsReferenceCopyIdentityConservativeEndodonticsEn conservative_endodontics = TranslationsReferenceCopyIdentityConservativeEndodonticsEn.internal(_root);
	late final TranslationsReferenceCopyIdentityEngineeringEn engineering = TranslationsReferenceCopyIdentityEngineeringEn.internal(_root);
	late final TranslationsReferenceCopyIdentityArchitecturalEngineeringEn architectural_engineering = TranslationsReferenceCopyIdentityArchitecturalEngineeringEn.internal(_root);
	late final TranslationsReferenceCopyIdentityBasicSciencesEngEn basic_sciences_eng = TranslationsReferenceCopyIdentityBasicSciencesEngEn.internal(_root);
	late final TranslationsReferenceCopyIdentityCivilEngineeringEn civil_engineering = TranslationsReferenceCopyIdentityCivilEngineeringEn.internal(_root);
	late final TranslationsReferenceCopyIdentityMechanicalEngineeringEn mechanical_engineering = TranslationsReferenceCopyIdentityMechanicalEngineeringEn.internal(_root);
	late final TranslationsReferenceCopyIdentityElectricalEngineeringEn electrical_engineering = TranslationsReferenceCopyIdentityElectricalEngineeringEn.internal(_root);
	late final TranslationsReferenceCopyIdentityArtificialIntelligenceEngineeringEn artificial_intelligence_engineering = TranslationsReferenceCopyIdentityArtificialIntelligenceEngineeringEn.internal(_root);
	late final TranslationsReferenceCopyIdentityFineArtsEn fine_arts = TranslationsReferenceCopyIdentityFineArtsEn.internal(_root);
	late final TranslationsReferenceCopyIdentityInteriorDesignArchitectureEn interior_design_architecture = TranslationsReferenceCopyIdentityInteriorDesignArchitectureEn.internal(_root);
	late final TranslationsReferenceCopyIdentityFurnitureDesignProductionEn furniture_design_production = TranslationsReferenceCopyIdentityFurnitureDesignProductionEn.internal(_root);
	late final TranslationsReferenceCopyIdentityGraphicDigitalArtsEn graphic_digital_arts = TranslationsReferenceCopyIdentityGraphicDigitalArtsEn.internal(_root);
	late final TranslationsReferenceCopyIdentityAnimationMultimediaEn animation_multimedia = TranslationsReferenceCopyIdentityAnimationMultimediaEn.internal(_root);
	late final TranslationsReferenceCopyIdentityMedicineEn medicine = TranslationsReferenceCopyIdentityMedicineEn.internal(_root);
	late final TranslationsReferenceCopyIdentityMedicalEducationEn medical_education = TranslationsReferenceCopyIdentityMedicalEducationEn.internal(_root);
	late final TranslationsReferenceCopyIdentityHistologyCellBiologyEn histology_cell_biology = TranslationsReferenceCopyIdentityHistologyCellBiologyEn.internal(_root);
	late final TranslationsReferenceCopyIdentityHumanAnatomyEmbryologyEn human_anatomy_embryology = TranslationsReferenceCopyIdentityHumanAnatomyEmbryologyEn.internal(_root);
	late final TranslationsReferenceCopyIdentityMedicalPhysiologyEn medical_physiology = TranslationsReferenceCopyIdentityMedicalPhysiologyEn.internal(_root);
	late final TranslationsReferenceCopyIdentityMedicalMicrobiologyImmunologyEn medical_microbiology_immunology = TranslationsReferenceCopyIdentityMedicalMicrobiologyImmunologyEn.internal(_root);
	late final TranslationsReferenceCopyIdentityForensicMedicineToxicologyEn forensic_medicine_toxicology = TranslationsReferenceCopyIdentityForensicMedicineToxicologyEn.internal(_root);
	late final TranslationsReferenceCopyIdentityCommunityMedicinePublicHealthEn community_medicine_public_health = TranslationsReferenceCopyIdentityCommunityMedicinePublicHealthEn.internal(_root);
	late final TranslationsReferenceCopyIdentityBiochemistryEn biochemistry = TranslationsReferenceCopyIdentityBiochemistryEn.internal(_root);
	late final TranslationsReferenceCopyIdentityPathologyEn pathology = TranslationsReferenceCopyIdentityPathologyEn.internal(_root);
	late final TranslationsReferenceCopyIdentityLinguisticsEn linguistics = TranslationsReferenceCopyIdentityLinguisticsEn.internal(_root);
	late final TranslationsReferenceCopyIdentityEnglishProgramEn english_program = TranslationsReferenceCopyIdentityEnglishProgramEn.internal(_root);
	late final TranslationsReferenceCopyIdentityGermanProgramEn german_program = TranslationsReferenceCopyIdentityGermanProgramEn.internal(_root);
	late final TranslationsReferenceCopyIdentityChineseProgramEn chinese_program = TranslationsReferenceCopyIdentityChineseProgramEn.internal(_root);
	late final TranslationsReferenceCopyIdentityFrenchDepartmentEn french_department = TranslationsReferenceCopyIdentityFrenchDepartmentEn.internal(_root);
	late final TranslationsReferenceCopyIdentityTranslationDepartmentEn translation_department = TranslationsReferenceCopyIdentityTranslationDepartmentEn.internal(_root);
	late final TranslationsReferenceCopyIdentityPharmacyEn pharmacy = TranslationsReferenceCopyIdentityPharmacyEn.internal(_root);
	late final TranslationsReferenceCopyIdentityClinicalPharmacyEn clinical_pharmacy = TranslationsReferenceCopyIdentityClinicalPharmacyEn.internal(_root);
	late final TranslationsReferenceCopyIdentityPharmaceuticalChemistryEn pharmaceutical_chemistry = TranslationsReferenceCopyIdentityPharmaceuticalChemistryEn.internal(_root);
	late final TranslationsReferenceCopyIdentityPharmacologyBiochemistryEn pharmacology_biochemistry = TranslationsReferenceCopyIdentityPharmacologyBiochemistryEn.internal(_root);
	late final TranslationsReferenceCopyIdentityPharmacognosyEn pharmacognosy = TranslationsReferenceCopyIdentityPharmacognosyEn.internal(_root);
	late final TranslationsReferenceCopyIdentityPharmMicrobiologyImmunologyEn pharm_microbiology_immunology = TranslationsReferenceCopyIdentityPharmMicrobiologyImmunologyEn.internal(_root);
	late final TranslationsReferenceCopyIdentityPharmaceuticalTechnologyEn pharmaceutical_technology = TranslationsReferenceCopyIdentityPharmaceuticalTechnologyEn.internal(_root);
	late final TranslationsReferenceCopyIdentityPharmacyPracticeEn pharmacy_practice = TranslationsReferenceCopyIdentityPharmacyPracticeEn.internal(_root);
	late final TranslationsReferenceCopyIdentityPhysicalTherapyEn physical_therapy = TranslationsReferenceCopyIdentityPhysicalTherapyEn.internal(_root);
	late final TranslationsReferenceCopyIdentityPtBasicSciencesEn pt_basic_sciences = TranslationsReferenceCopyIdentityPtBasicSciencesEn.internal(_root);
	late final TranslationsReferenceCopyIdentityBiomechanicsEn biomechanics = TranslationsReferenceCopyIdentityBiomechanicsEn.internal(_root);
	late final TranslationsReferenceCopyIdentityPtInternalMedicineEn pt_internal_medicine = TranslationsReferenceCopyIdentityPtInternalMedicineEn.internal(_root);
	late final TranslationsReferenceCopyIdentityPtWomensHealthEn pt_womens_health = TranslationsReferenceCopyIdentityPtWomensHealthEn.internal(_root);
	late final TranslationsReferenceCopyIdentityPtSurgeryDermatologyEn pt_surgery_dermatology = TranslationsReferenceCopyIdentityPtSurgeryDermatologyEn.internal(_root);
	late final TranslationsReferenceCopyIdentityPtOrthopedicsEn pt_orthopedics = TranslationsReferenceCopyIdentityPtOrthopedicsEn.internal(_root);
	late final TranslationsReferenceCopyIdentityPtNeurologyEn pt_neurology = TranslationsReferenceCopyIdentityPtNeurologyEn.internal(_root);
	late final TranslationsReferenceCopyIdentityPtPediatricsEn pt_pediatrics = TranslationsReferenceCopyIdentityPtPediatricsEn.internal(_root);
	late final TranslationsReferenceCopyIdentityAiEn ai = TranslationsReferenceCopyIdentityAiEn.internal(_root);
	late final TranslationsReferenceCopyIdentityAiBiomedicalComputingEn ai_biomedical_computing = TranslationsReferenceCopyIdentityAiBiomedicalComputingEn.internal(_root);
	late final TranslationsReferenceCopyIdentityAiCybersecurityEn ai_cybersecurity = TranslationsReferenceCopyIdentityAiCybersecurityEn.internal(_root);
	late final TranslationsReferenceCopyIdentityAiDataScienceEn ai_data_science = TranslationsReferenceCopyIdentityAiDataScienceEn.internal(_root);
	late final TranslationsReferenceCopyIdentityAiRoboticsEn ai_robotics = TranslationsReferenceCopyIdentityAiRoboticsEn.internal(_root);
	late final TranslationsReferenceCopyIdentityAiSmartSystemsEn ai_smart_systems = TranslationsReferenceCopyIdentityAiSmartSystemsEn.internal(_root);
}

// Path: academic_catalog.notes
class TranslationsAcademicCatalogNotesEn {
	TranslationsAcademicCatalogNotesEn.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Nursing is included in the admissions list. Department names, academic offerings and operational status remain unconfirmed.'
	String get nursing_unknown => 'Nursing is included in the admissions list. Department names, academic offerings and operational status remain unconfirmed.';

	/// en: 'Official engineering pages use different department groupings. This field follows the department navigation; the newer recruitment grouping requires confirmation.'
	String get engineering_structure => 'Official engineering pages use different department groupings. This field follows the department navigation; the newer recruitment grouping requires confirmation.';

	/// en: 'Published study specializations are shown. Current admission or operation of each specialization is not independently confirmed.'
	String get business_offerings => 'Published study specializations are shown. Current admission or operation of each specialization is not independently confirmed.';

	/// en: 'Department supervision is documented in the user-provided 2024 regulation, page 5. This does not confirm current admissions.'
	String get regulation_supervision => 'Department supervision is documented in the user-provided 2024 regulation, page 5. This does not confirm current admissions.';

	/// en: 'The degree page documents this program, while the faculty FAQ lists fewer active programs. Current operation requires confirmation.'
	String get arts_offerings => 'The degree page documents this program, while the faculty FAQ lists fewer active programs. Current operation requires confirmation.';

	/// en: 'Spanish appears in the 2026–2027 application choices. Formal departmental affiliation and operational details are not confirmed.'
	String get spanish_offering => 'Spanish appears in the 2026–2027 application choices. Formal departmental affiliation and operational details are not confirmed.';

	/// en: 'Arabic appears as a staff-directory department label. Its formal department status and any degree program are unconfirmed.'
	String get arabic_department => 'Arabic appears as a staff-directory department label. Its formal department status and any degree program are unconfirmed.';
}

// Path: onboarding.style.classic
class TranslationsOnboardingStyleClassicEn {
	TranslationsOnboardingStyleClassicEn.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Classic'
	String get title => 'Classic';

	/// en: 'Clean, simple, and familiar Material Design'
	String get desc => 'Clean, simple, and familiar Material Design';
}

// Path: onboarding.style.glass
class TranslationsOnboardingStyleGlassEn {
	TranslationsOnboardingStyleGlassEn.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Glass'
	String get title => 'Glass';

	/// en: 'Modern, translucent, and vibrant aesthetics'
	String get desc => 'Modern, translucent, and vibrant aesthetics';
}

// Path: transcript.course.status
class TranslationsTranscriptCourseStatusEn {
	TranslationsTranscriptCourseStatusEn.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Completed'
	String get completed => 'Completed';

	/// en: 'Transferred'
	String get transferred => 'Transferred';
}

// Path: ui.privacy.collection
class TranslationsUiPrivacyCollectionEn {
	TranslationsUiPrivacyCollectionEn.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Information We Collect'
	String get title => 'Information We Collect';

	/// en: 'We collect personal information including your name, email address, student/staff ID, phone number, and academic records. This data is necessary to provide university services through the Horus application.'
	String get content => 'We collect personal information including your name, email address, student/staff ID, phone number, and academic records. This data is necessary to provide university services through the Horus application.';
}

// Path: ui.privacy.usage
class TranslationsUiPrivacyUsageEn {
	TranslationsUiPrivacyUsageEn.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'How We Use Your Data'
	String get title => 'How We Use Your Data';

	/// en: 'Your information is used to: manage your academic records, facilitate course registration and enrollment, process financial transactions, send notifications about academic events, and provide access to university resources.'
	String get content => 'Your information is used to: manage your academic records, facilitate course registration and enrollment, process financial transactions, send notifications about academic events, and provide access to university resources.';
}

// Path: ui.privacy.security
class TranslationsUiPrivacySecurityEn {
	TranslationsUiPrivacySecurityEn.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Data Security'
	String get title => 'Data Security';

	/// en: 'We implement industry-standard security measures including encryption, secure authentication via Supabase, and row-level security on all database tables. Your data is stored securely and access is restricted based on your role.'
	String get content => 'We implement industry-standard security measures including encryption, secure authentication via Supabase, and row-level security on all database tables. Your data is stored securely and access is restricted based on your role.';
}

// Path: ui.privacy.sharing
class TranslationsUiPrivacySharingEn {
	TranslationsUiPrivacySharingEn.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Data Sharing'
	String get title => 'Data Sharing';

	/// en: 'We do not sell or share your personal information with third parties. Your data may be shared with authorized university personnel (faculty, administration) only as necessary to provide academic services.'
	String get content => 'We do not sell or share your personal information with third parties. Your data may be shared with authorized university personnel (faculty, administration) only as necessary to provide academic services.';
}

// Path: ui.privacy.rights
class TranslationsUiPrivacyRightsEn {
	TranslationsUiPrivacyRightsEn.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Your Rights'
	String get title => 'Your Rights';

	/// en: 'You have the right to: view your personal data, request corrections, export your data, and request deletion of your account. Contact the university administration for any data-related requests.'
	String get content => 'You have the right to: view your personal data, request corrections, export your data, and request deletion of your account. Contact the university administration for any data-related requests.';
}

// Path: ui.privacy.contact
class TranslationsUiPrivacyContactEn {
	TranslationsUiPrivacyContactEn.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Contact Us'
	String get title => 'Contact Us';

	/// en: 'For privacy-related inquiries, contact us at: privacy@horus.edu.eg Horus University El-Horreya, Cairo, Egypt'
	String get content => 'For privacy-related inquiries, contact us at: privacy@horus.edu.eg\nHorus University\nEl-Horreya, Cairo, Egypt';
}

// Path: reference_copy.colleges.dentistry
class TranslationsReferenceCopyCollegesDentistryEn {
	TranslationsReferenceCopyCollegesDentistryEn.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Faculty of Oral and Dental Medicine'
	String get name_en => 'Faculty of Oral and Dental Medicine';

	/// en: 'كلية طب الفم والأسنان'
	String get name_ar => 'كلية طب الفم والأسنان';

	late final TranslationsReferenceCopyCollegesDentistryAboutEn about = TranslationsReferenceCopyCollegesDentistryAboutEn.internal(_root);
	List<String> get departments_ar => [
		'قسم جراحة الفم والوجة والفكين',
		'قسم التقويم وطب أسنان الأطفال',
		'قسم أمراض اللثة وطب الفم',
	];
	List<String> get departments_en => [
		'Oral and Maxillofacial Surgery',
		'Orthodontics and Pediatric Dentistry',
		'Periodontics and Oral Medicine',
	];
}

// Path: reference_copy.colleges.pharmacy
class TranslationsReferenceCopyCollegesPharmacyEn {
	TranslationsReferenceCopyCollegesPharmacyEn.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Faculty of Pharmacy'
	String get name_en => 'Faculty of Pharmacy';

	/// en: 'كلية الصيدلة'
	String get name_ar => 'كلية الصيدلة';

	late final TranslationsReferenceCopyCollegesPharmacyAboutEn about = TranslationsReferenceCopyCollegesPharmacyAboutEn.internal(_root);
	List<String> get departments_ar => [
		'قسم الكيمياء الصيدلية',
		'قسم العقاقير',
		'قسم الصيدلة الإكلينيكية',
	];
	List<String> get departments_en => [
		'Pharmaceutical Chemistry',
		'Pharmacognosy',
		'Clinical Pharmacy',
	];
}

// Path: reference_copy.colleges.engineering
class TranslationsReferenceCopyCollegesEngineeringEn {
	TranslationsReferenceCopyCollegesEngineeringEn.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Faculty of Engineering'
	String get name_en => 'Faculty of Engineering';

	/// en: 'كلية الهندسة'
	String get name_ar => 'كلية الهندسة';

	late final TranslationsReferenceCopyCollegesEngineeringAboutEn about = TranslationsReferenceCopyCollegesEngineeringAboutEn.internal(_root);
	List<String> get departments_ar => [
		'قسم الهندسة المعمارية',
		'قسم الهندسة المدنية',
		'قسم هندسة الذكاء الاصطناعي',
	];
	List<String> get departments_en => [
		'Architectural Engineering',
		'Civil Engineering',
		'AI Engineering',
	];
}

// Path: reference_copy.colleges.pt
class TranslationsReferenceCopyCollegesPtEn {
	TranslationsReferenceCopyCollegesPtEn.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Faculty of Physical Therapy'
	String get name_en => 'Faculty of Physical Therapy';

	/// en: 'كلية العلاج الطبيعي'
	String get name_ar => 'كلية العلاج الطبيعي';

	late final TranslationsReferenceCopyCollegesPtAboutEn about = TranslationsReferenceCopyCollegesPtAboutEn.internal(_root);
	List<String> get departments_ar => [
		'قسم الميكانيكا الحيوية',
		'قسم العلاج الطبيعي لأمراض العظام',
		'قسم العلاج الطبيعي للأعصاب',
	];
	List<String> get departments_en => [
		'Biomechanics',
		'Orthopedic PT',
		'Neurological PT',
	];
}

// Path: reference_copy.colleges.business
class TranslationsReferenceCopyCollegesBusinessEn {
	TranslationsReferenceCopyCollegesBusinessEn.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Faculty of Business Administration'
	String get name_en => 'Faculty of Business Administration';

	/// en: 'كلية إدارة الأعمال'
	String get name_ar => 'كلية إدارة الأعمال';

	late final TranslationsReferenceCopyCollegesBusinessAboutEn about = TranslationsReferenceCopyCollegesBusinessAboutEn.internal(_root);
	List<String> get departments_ar => [
		'قسم المحاسبة',
		'قسم إدارة الأعمال',
		'قسم الاقتصاد',
	];
	List<String> get departments_en => [
		'Accounting',
		'Business Management',
		'Economics',
	];
}

// Path: reference_copy.colleges.arts
class TranslationsReferenceCopyCollegesArtsEn {
	TranslationsReferenceCopyCollegesArtsEn.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Faculty of Fine Arts and Design'
	String get name_en => 'Faculty of Fine Arts and Design';

	/// en: 'كلية الفنون الجميلة والتصميم'
	String get name_ar => 'كلية الفنون الجميلة والتصميم';

	late final TranslationsReferenceCopyCollegesArtsAboutEn about = TranslationsReferenceCopyCollegesArtsAboutEn.internal(_root);
	List<String> get departments_ar => [
		'برنامج العمارة الداخلية',
		'برنامج الجرافيك والفنون الرقمية',
		'برنامج الرسوم المتحركة',
	];
	List<String> get departments_en => [
		'Interior Architecture',
		'Graphics and Digital Arts',
		'Animation',
	];
}

// Path: reference_copy.colleges.medicine
class TranslationsReferenceCopyCollegesMedicineEn {
	TranslationsReferenceCopyCollegesMedicineEn.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Faculty of Medicine'
	String get name_en => 'Faculty of Medicine';

	/// en: 'كلية الطب البشري'
	String get name_ar => 'كلية الطب البشري';

	late final TranslationsReferenceCopyCollegesMedicineAboutEn about = TranslationsReferenceCopyCollegesMedicineAboutEn.internal(_root);
	List<String> get departments_ar => [
		'قسم التشريح البشري',
		'قسم الكيمياء الحيوية',
		'قسم علم الأمراض',
	];
	List<String> get departments_en => [
		'Human Anatomy',
		'Biochemistry',
		'Pathology',
	];
}

// Path: reference_copy.colleges.health
class TranslationsReferenceCopyCollegesHealthEn {
	TranslationsReferenceCopyCollegesHealthEn.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Faculty of Applied Health Sciences Technology'
	String get name_en => 'Faculty of Applied Health Sciences Technology';

	/// en: 'كلية تكنولوجيا العلوم الصحية التطبيقية'
	String get name_ar => 'كلية تكنولوجيا العلوم الصحية التطبيقية';

	late final TranslationsReferenceCopyCollegesHealthAboutEn about = TranslationsReferenceCopyCollegesHealthAboutEn.internal(_root);
	List<String> get departments_ar => [
		'تكنولوجيا المختبرات الطبية',
		'تكنولوجيا الأشعة والتصوير',
		'تكنولوجيا الرعاية التنفسية',
	];
	List<String> get departments_en => [
		'Medical Lab Tech',
		'Radiology and Imaging',
		'Respiratory Care',
	];
}

// Path: reference_copy.colleges.ai
class TranslationsReferenceCopyCollegesAiEn {
	TranslationsReferenceCopyCollegesAiEn.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Faculty of Artificial Intelligence and Informatics'
	String get name_en => 'Faculty of Artificial Intelligence and Informatics';

	/// en: 'كلية الذكاء الاصطناعي والمعلوماتية'
	String get name_ar => 'كلية الذكاء الاصطناعي والمعلوماتية';

	late final TranslationsReferenceCopyCollegesAiAboutEn about = TranslationsReferenceCopyCollegesAiAboutEn.internal(_root);
	List<String> get departments_ar => [
		'الحوسبة الطبية الحيوية',
		'الأمن السيبراني',
		'روبوتات وذكاء اصطناعي',
	];
	List<String> get departments_en => [
		'Biomedical Computing',
		'Cybersecurity',
		'Robotics and AI',
	];
}

// Path: reference_copy.colleges.linguistics
class TranslationsReferenceCopyCollegesLinguisticsEn {
	TranslationsReferenceCopyCollegesLinguisticsEn.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Faculty of Al-Alsun and Translation'
	String get name_en => 'Faculty of Al-Alsun and Translation';

	/// en: 'كلية الألسن والترجمة'
	String get name_ar => 'كلية الألسن والترجمة';

	late final TranslationsReferenceCopyCollegesLinguisticsAboutEn about = TranslationsReferenceCopyCollegesLinguisticsAboutEn.internal(_root);
	List<String> get departments_ar => [
		'قسم اللغة الإنجليزية',
		'قسم اللغة الألمانية',
		'قسم اللغة الصينية',
	];
	List<String> get departments_en => [
		'English Department',
		'German Department',
		'Chinese Department',
	];
}

// Path: reference_copy.colleges.nursing
class TranslationsReferenceCopyCollegesNursingEn {
	TranslationsReferenceCopyCollegesNursingEn.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Faculty of Nursing'
	String get name_en => 'Faculty of Nursing';

	/// en: 'كلية التمريض'
	String get name_ar => 'كلية التمريض';
}

// Path: reference_copy.identity.applied_health
class TranslationsReferenceCopyIdentityAppliedHealthEn {
	TranslationsReferenceCopyIdentityAppliedHealthEn.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Applied Health'
	String get name_en => 'Applied Health';

	/// en: 'العلوم الصحية التطبيقية'
	String get name_ar => 'العلوم الصحية التطبيقية';
}

// Path: reference_copy.identity.medical_laboratories_technology
class TranslationsReferenceCopyIdentityMedicalLaboratoriesTechnologyEn {
	TranslationsReferenceCopyIdentityMedicalLaboratoriesTechnologyEn.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Medical Labs'
	String get name_en => 'Medical Labs';

	/// en: 'تكنولوجيا المختبرات الطبية'
	String get name_ar => 'تكنولوجيا المختبرات الطبية';
}

// Path: reference_copy.identity.radiology_and_imaging_technology
class TranslationsReferenceCopyIdentityRadiologyAndImagingTechnologyEn {
	TranslationsReferenceCopyIdentityRadiologyAndImagingTechnologyEn.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Radiology'
	String get name_en => 'Radiology';

	/// en: 'تكنولوجيا الأشعة والتصوير الطبي'
	String get name_ar => 'تكنولوجيا الأشعة والتصوير الطبي';
}

// Path: reference_copy.identity.respiratory_care_technology
class TranslationsReferenceCopyIdentityRespiratoryCareTechnologyEn {
	TranslationsReferenceCopyIdentityRespiratoryCareTechnologyEn.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Respiratory Care'
	String get name_en => 'Respiratory Care';

	/// en: 'تكنولوجيا الرعاية التنفسية'
	String get name_ar => 'تكنولوجيا الرعاية التنفسية';
}

// Path: reference_copy.identity.dental_prosthetics_technology
class TranslationsReferenceCopyIdentityDentalProstheticsTechnologyEn {
	TranslationsReferenceCopyIdentityDentalProstheticsTechnologyEn.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Dental Prosthetics'
	String get name_en => 'Dental Prosthetics';

	/// en: 'تكنولوجيا الاستعاضة الصناعية للأسنان'
	String get name_ar => 'تكنولوجيا الاستعاضة الصناعية للأسنان';
}

// Path: reference_copy.identity.health_administration_and_informatics_technology
class TranslationsReferenceCopyIdentityHealthAdministrationAndInformaticsTechnologyEn {
	TranslationsReferenceCopyIdentityHealthAdministrationAndInformaticsTechnologyEn.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Health Admin'
	String get name_en => 'Health Admin';

	/// en: 'تكنولوجيا الإدارة الصحية والمعلوماتية'
	String get name_ar => 'تكنولوجيا الإدارة الصحية والمعلوماتية';
}

// Path: reference_copy.identity.business
class TranslationsReferenceCopyIdentityBusinessEn {
	TranslationsReferenceCopyIdentityBusinessEn.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Business'
	String get name_en => 'Business';

	/// en: 'إدارة الأعمال'
	String get name_ar => 'إدارة الأعمال';
}

// Path: reference_copy.identity.accounting
class TranslationsReferenceCopyIdentityAccountingEn {
	TranslationsReferenceCopyIdentityAccountingEn.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Accounting'
	String get name_en => 'Accounting';

	/// en: 'المحاسبة'
	String get name_ar => 'المحاسبة';
}

// Path: reference_copy.identity.business_management
class TranslationsReferenceCopyIdentityBusinessManagementEn {
	TranslationsReferenceCopyIdentityBusinessManagementEn.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Management'
	String get name_en => 'Management';

	/// en: 'إدارة الأعمال'
	String get name_ar => 'إدارة الأعمال';
}

// Path: reference_copy.identity.economics
class TranslationsReferenceCopyIdentityEconomicsEn {
	TranslationsReferenceCopyIdentityEconomicsEn.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Economics'
	String get name_en => 'Economics';

	/// en: 'الاقتصاد'
	String get name_ar => 'الاقتصاد';
}

// Path: reference_copy.identity.marketing
class TranslationsReferenceCopyIdentityMarketingEn {
	TranslationsReferenceCopyIdentityMarketingEn.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Marketing'
	String get name_en => 'Marketing';

	/// en: 'التسويق'
	String get name_ar => 'التسويق';
}

// Path: reference_copy.identity.accounting_english
class TranslationsReferenceCopyIdentityAccountingEnglishEn {
	TranslationsReferenceCopyIdentityAccountingEnglishEn.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Accounting (EN)'
	String get name_en => 'Accounting (EN)';

	/// en: 'برنامج المحاسبة (الإنجليزية)'
	String get name_ar => 'برنامج المحاسبة (الإنجليزية)';
}

// Path: reference_copy.identity.business_english
class TranslationsReferenceCopyIdentityBusinessEnglishEn {
	TranslationsReferenceCopyIdentityBusinessEnglishEn.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Business (EN)'
	String get name_en => 'Business (EN)';

	/// en: 'برنامج إدارة الأعمال (الإنجليزية)'
	String get name_ar => 'برنامج إدارة الأعمال (الإنجليزية)';
}

// Path: reference_copy.identity.dentistry
class TranslationsReferenceCopyIdentityDentistryEn {
	TranslationsReferenceCopyIdentityDentistryEn.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Dentistry'
	String get name_en => 'Dentistry';

	/// en: 'طب الأسنان'
	String get name_ar => 'طب الأسنان';
}

// Path: reference_copy.identity.basic_dental_sciences
class TranslationsReferenceCopyIdentityBasicDentalSciencesEn {
	TranslationsReferenceCopyIdentityBasicDentalSciencesEn.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Basic Dental'
	String get name_en => 'Basic Dental';

	/// en: 'العلوم الأساسية في طب الأسنان'
	String get name_ar => 'العلوم الأساسية في طب الأسنان';
}

// Path: reference_copy.identity.basic_medical_clinical_sciences
class TranslationsReferenceCopyIdentityBasicMedicalClinicalSciencesEn {
	TranslationsReferenceCopyIdentityBasicMedicalClinicalSciencesEn.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Clinical Sciences'
	String get name_en => 'Clinical Sciences';

	/// en: 'العلوم الطبية والسريرية'
	String get name_ar => 'العلوم الطبية والسريرية';
}

// Path: reference_copy.identity.oral_maxillofacial_surgery
class TranslationsReferenceCopyIdentityOralMaxillofacialSurgeryEn {
	TranslationsReferenceCopyIdentityOralMaxillofacialSurgeryEn.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Oral Surgery'
	String get name_en => 'Oral Surgery';

	/// en: 'جراحة الفم والوجه والفكين'
	String get name_ar => 'جراحة الفم والوجه والفكين';
}

// Path: reference_copy.identity.orthodontics_pediatric_dentistry
class TranslationsReferenceCopyIdentityOrthodonticsPediatricDentistryEn {
	TranslationsReferenceCopyIdentityOrthodonticsPediatricDentistryEn.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Orthodontics'
	String get name_en => 'Orthodontics';

	/// en: 'تقويم الأسنان وطب الأطفال'
	String get name_ar => 'تقويم الأسنان وطب الأطفال';
}

// Path: reference_copy.identity.periodontology_oral_medicine
class TranslationsReferenceCopyIdentityPeriodontologyOralMedicineEn {
	TranslationsReferenceCopyIdentityPeriodontologyOralMedicineEn.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Periodontology'
	String get name_en => 'Periodontology';

	/// en: 'طب أمراض اللثة والفم'
	String get name_ar => 'طب أمراض اللثة والفم';
}

// Path: reference_copy.identity.prosthodontics
class TranslationsReferenceCopyIdentityProsthodonticsEn {
	TranslationsReferenceCopyIdentityProsthodonticsEn.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Prosthodontics'
	String get name_en => 'Prosthodontics';

	/// en: 'الاستعاضة الصناعية'
	String get name_ar => 'الاستعاضة الصناعية';
}

// Path: reference_copy.identity.conservative_endodontics
class TranslationsReferenceCopyIdentityConservativeEndodonticsEn {
	TranslationsReferenceCopyIdentityConservativeEndodonticsEn.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Endodontics'
	String get name_en => 'Endodontics';

	/// en: 'العلاج التحفظي وعلاج الجذور'
	String get name_ar => 'العلاج التحفظي وعلاج الجذور';
}

// Path: reference_copy.identity.engineering
class TranslationsReferenceCopyIdentityEngineeringEn {
	TranslationsReferenceCopyIdentityEngineeringEn.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Engineering'
	String get name_en => 'Engineering';

	/// en: 'الهندسة'
	String get name_ar => 'الهندسة';
}

// Path: reference_copy.identity.architectural_engineering
class TranslationsReferenceCopyIdentityArchitecturalEngineeringEn {
	TranslationsReferenceCopyIdentityArchitecturalEngineeringEn.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Architecture'
	String get name_en => 'Architecture';

	/// en: 'الهندسة المعمارية'
	String get name_ar => 'الهندسة المعمارية';
}

// Path: reference_copy.identity.basic_sciences_eng
class TranslationsReferenceCopyIdentityBasicSciencesEngEn {
	TranslationsReferenceCopyIdentityBasicSciencesEngEn.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Basic Sciences'
	String get name_en => 'Basic Sciences';

	/// en: 'العلوم الأساسية'
	String get name_ar => 'العلوم الأساسية';
}

// Path: reference_copy.identity.civil_engineering
class TranslationsReferenceCopyIdentityCivilEngineeringEn {
	TranslationsReferenceCopyIdentityCivilEngineeringEn.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Civil Eng'
	String get name_en => 'Civil Eng';

	/// en: 'الهندسة المدنية'
	String get name_ar => 'الهندسة المدنية';
}

// Path: reference_copy.identity.mechanical_engineering
class TranslationsReferenceCopyIdentityMechanicalEngineeringEn {
	TranslationsReferenceCopyIdentityMechanicalEngineeringEn.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Mechanical Eng'
	String get name_en => 'Mechanical Eng';

	/// en: 'الهندسة الميكانيكية'
	String get name_ar => 'الهندسة الميكانيكية';
}

// Path: reference_copy.identity.electrical_engineering
class TranslationsReferenceCopyIdentityElectricalEngineeringEn {
	TranslationsReferenceCopyIdentityElectricalEngineeringEn.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Electrical Eng'
	String get name_en => 'Electrical Eng';

	/// en: 'الهندسة الكهربائية'
	String get name_ar => 'الهندسة الكهربائية';
}

// Path: reference_copy.identity.artificial_intelligence_engineering
class TranslationsReferenceCopyIdentityArtificialIntelligenceEngineeringEn {
	TranslationsReferenceCopyIdentityArtificialIntelligenceEngineeringEn.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'AI Eng'
	String get name_en => 'AI Eng';

	/// en: 'هندسة الذكاء الاصطناعي'
	String get name_ar => 'هندسة الذكاء الاصطناعي';
}

// Path: reference_copy.identity.fine_arts
class TranslationsReferenceCopyIdentityFineArtsEn {
	TranslationsReferenceCopyIdentityFineArtsEn.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Fine Arts'
	String get name_en => 'Fine Arts';

	/// en: 'الفنون الجميلة'
	String get name_ar => 'الفنون الجميلة';
}

// Path: reference_copy.identity.interior_design_architecture
class TranslationsReferenceCopyIdentityInteriorDesignArchitectureEn {
	TranslationsReferenceCopyIdentityInteriorDesignArchitectureEn.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Interior Design'
	String get name_en => 'Interior Design';

	/// en: 'التصميم الداخلي والعمارة'
	String get name_ar => 'التصميم الداخلي والعمارة';
}

// Path: reference_copy.identity.furniture_design_production
class TranslationsReferenceCopyIdentityFurnitureDesignProductionEn {
	TranslationsReferenceCopyIdentityFurnitureDesignProductionEn.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Furniture Design'
	String get name_en => 'Furniture Design';

	/// en: 'تكنولوجيا تصميم وإنتاج الأثاث'
	String get name_ar => 'تكنولوجيا تصميم وإنتاج الأثاث';
}

// Path: reference_copy.identity.graphic_digital_arts
class TranslationsReferenceCopyIdentityGraphicDigitalArtsEn {
	TranslationsReferenceCopyIdentityGraphicDigitalArtsEn.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Graphic Arts'
	String get name_en => 'Graphic Arts';

	/// en: 'الجرافيك والفنون الرقمية'
	String get name_ar => 'الجرافيك والفنون الرقمية';
}

// Path: reference_copy.identity.animation_multimedia
class TranslationsReferenceCopyIdentityAnimationMultimediaEn {
	TranslationsReferenceCopyIdentityAnimationMultimediaEn.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Animation'
	String get name_en => 'Animation';

	/// en: 'الرسوم المتحركة والوسائط المتعددة'
	String get name_ar => 'الرسوم المتحركة والوسائط المتعددة';
}

// Path: reference_copy.identity.medicine
class TranslationsReferenceCopyIdentityMedicineEn {
	TranslationsReferenceCopyIdentityMedicineEn.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Medicine'
	String get name_en => 'Medicine';

	/// en: 'الطب البشري'
	String get name_ar => 'الطب البشري';
}

// Path: reference_copy.identity.medical_education
class TranslationsReferenceCopyIdentityMedicalEducationEn {
	TranslationsReferenceCopyIdentityMedicalEducationEn.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Med Education'
	String get name_en => 'Med Education';

	/// en: 'التعليم الطبي'
	String get name_ar => 'التعليم الطبي';
}

// Path: reference_copy.identity.histology_cell_biology
class TranslationsReferenceCopyIdentityHistologyCellBiologyEn {
	TranslationsReferenceCopyIdentityHistologyCellBiologyEn.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Histology'
	String get name_en => 'Histology';

	/// en: 'علم الأنسجة وبيولوجيا الخلية'
	String get name_ar => 'علم الأنسجة وبيولوجيا الخلية';
}

// Path: reference_copy.identity.human_anatomy_embryology
class TranslationsReferenceCopyIdentityHumanAnatomyEmbryologyEn {
	TranslationsReferenceCopyIdentityHumanAnatomyEmbryologyEn.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Anatomy'
	String get name_en => 'Anatomy';

	/// en: 'التشريح البشري وعلم الأجنة'
	String get name_ar => 'التشريح البشري وعلم الأجنة';
}

// Path: reference_copy.identity.medical_physiology
class TranslationsReferenceCopyIdentityMedicalPhysiologyEn {
	TranslationsReferenceCopyIdentityMedicalPhysiologyEn.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Physiology'
	String get name_en => 'Physiology';

	/// en: 'الفسيولوجيا الطبية'
	String get name_ar => 'الفسيولوجيا الطبية';
}

// Path: reference_copy.identity.medical_microbiology_immunology
class TranslationsReferenceCopyIdentityMedicalMicrobiologyImmunologyEn {
	TranslationsReferenceCopyIdentityMedicalMicrobiologyImmunologyEn.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Microbiology'
	String get name_en => 'Microbiology';

	/// en: 'الميكروبيولوجيا والمناعة'
	String get name_ar => 'الميكروبيولوجيا والمناعة';
}

// Path: reference_copy.identity.forensic_medicine_toxicology
class TranslationsReferenceCopyIdentityForensicMedicineToxicologyEn {
	TranslationsReferenceCopyIdentityForensicMedicineToxicologyEn.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Forensic'
	String get name_en => 'Forensic';

	/// en: 'الطب الشرعي والسموم'
	String get name_ar => 'الطب الشرعي والسموم';
}

// Path: reference_copy.identity.community_medicine_public_health
class TranslationsReferenceCopyIdentityCommunityMedicinePublicHealthEn {
	TranslationsReferenceCopyIdentityCommunityMedicinePublicHealthEn.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Public Health'
	String get name_en => 'Public Health';

	/// en: 'طب المجتمع والصحة العامة'
	String get name_ar => 'طب المجتمع والصحة العامة';
}

// Path: reference_copy.identity.biochemistry
class TranslationsReferenceCopyIdentityBiochemistryEn {
	TranslationsReferenceCopyIdentityBiochemistryEn.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Biochemistry'
	String get name_en => 'Biochemistry';

	/// en: 'الكيمياء الحيوية'
	String get name_ar => 'الكيمياء الحيوية';
}

// Path: reference_copy.identity.pathology
class TranslationsReferenceCopyIdentityPathologyEn {
	TranslationsReferenceCopyIdentityPathologyEn.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Pathology'
	String get name_en => 'Pathology';

	/// en: 'الباثولوجيا (علم الأمراض)'
	String get name_ar => 'الباثولوجيا (علم الأمراض)';
}

// Path: reference_copy.identity.linguistics
class TranslationsReferenceCopyIdentityLinguisticsEn {
	TranslationsReferenceCopyIdentityLinguisticsEn.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Linguistics'
	String get name_en => 'Linguistics';

	/// en: 'الألسن والترجمة'
	String get name_ar => 'الألسن والترجمة';
}

// Path: reference_copy.identity.english_program
class TranslationsReferenceCopyIdentityEnglishProgramEn {
	TranslationsReferenceCopyIdentityEnglishProgramEn.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'English'
	String get name_en => 'English';

	/// en: 'برنامج اللغة الإنجليزية'
	String get name_ar => 'برنامج اللغة الإنجليزية';
}

// Path: reference_copy.identity.german_program
class TranslationsReferenceCopyIdentityGermanProgramEn {
	TranslationsReferenceCopyIdentityGermanProgramEn.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'German'
	String get name_en => 'German';

	/// en: 'برنامج اللغة الألمانية'
	String get name_ar => 'برنامج اللغة الألمانية';
}

// Path: reference_copy.identity.chinese_program
class TranslationsReferenceCopyIdentityChineseProgramEn {
	TranslationsReferenceCopyIdentityChineseProgramEn.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Chinese'
	String get name_en => 'Chinese';

	/// en: 'برنامج اللغة الصينية'
	String get name_ar => 'برنامج اللغة الصينية';
}

// Path: reference_copy.identity.french_department
class TranslationsReferenceCopyIdentityFrenchDepartmentEn {
	TranslationsReferenceCopyIdentityFrenchDepartmentEn.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'French'
	String get name_en => 'French';

	/// en: 'قسم اللغة الفرنسية'
	String get name_ar => 'قسم اللغة الفرنسية';
}

// Path: reference_copy.identity.translation_department
class TranslationsReferenceCopyIdentityTranslationDepartmentEn {
	TranslationsReferenceCopyIdentityTranslationDepartmentEn.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Translation'
	String get name_en => 'Translation';

	/// en: 'قسم الترجمة'
	String get name_ar => 'قسم الترجمة';
}

// Path: reference_copy.identity.pharmacy
class TranslationsReferenceCopyIdentityPharmacyEn {
	TranslationsReferenceCopyIdentityPharmacyEn.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Pharmacy'
	String get name_en => 'Pharmacy';

	/// en: 'الصيدلة'
	String get name_ar => 'الصيدلة';
}

// Path: reference_copy.identity.clinical_pharmacy
class TranslationsReferenceCopyIdentityClinicalPharmacyEn {
	TranslationsReferenceCopyIdentityClinicalPharmacyEn.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Clinical Pharmacy'
	String get name_en => 'Clinical Pharmacy';

	/// en: 'الصيدلة الإكلينيكية'
	String get name_ar => 'الصيدلة الإكلينيكية';
}

// Path: reference_copy.identity.pharmaceutical_chemistry
class TranslationsReferenceCopyIdentityPharmaceuticalChemistryEn {
	TranslationsReferenceCopyIdentityPharmaceuticalChemistryEn.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Pharma Chem'
	String get name_en => 'Pharma Chem';

	/// en: 'الكيمياء الصيدلية'
	String get name_ar => 'الكيمياء الصيدلية';
}

// Path: reference_copy.identity.pharmacology_biochemistry
class TranslationsReferenceCopyIdentityPharmacologyBiochemistryEn {
	TranslationsReferenceCopyIdentityPharmacologyBiochemistryEn.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Pharmacology'
	String get name_en => 'Pharmacology';

	/// en: 'علم الأدوية والكيمياء الحيوية'
	String get name_ar => 'علم الأدوية والكيمياء الحيوية';
}

// Path: reference_copy.identity.pharmacognosy
class TranslationsReferenceCopyIdentityPharmacognosyEn {
	TranslationsReferenceCopyIdentityPharmacognosyEn.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Pharmacognosy'
	String get name_en => 'Pharmacognosy';

	/// en: 'العقاقير'
	String get name_ar => 'العقاقير';
}

// Path: reference_copy.identity.pharm_microbiology_immunology
class TranslationsReferenceCopyIdentityPharmMicrobiologyImmunologyEn {
	TranslationsReferenceCopyIdentityPharmMicrobiologyImmunologyEn.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Microbiology'
	String get name_en => 'Microbiology';

	/// en: 'الميكروبيولوجيا والمناعة'
	String get name_ar => 'الميكروبيولوجيا والمناعة';
}

// Path: reference_copy.identity.pharmaceutical_technology
class TranslationsReferenceCopyIdentityPharmaceuticalTechnologyEn {
	TranslationsReferenceCopyIdentityPharmaceuticalTechnologyEn.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Pharma Tech'
	String get name_en => 'Pharma Tech';

	/// en: 'التكنولوجيا الصيدلية'
	String get name_ar => 'التكنولوجيا الصيدلية';
}

// Path: reference_copy.identity.pharmacy_practice
class TranslationsReferenceCopyIdentityPharmacyPracticeEn {
	TranslationsReferenceCopyIdentityPharmacyPracticeEn.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Pharmacy Practice'
	String get name_en => 'Pharmacy Practice';

	/// en: 'الممارسة الصيدلية'
	String get name_ar => 'الممارسة الصيدلية';
}

// Path: reference_copy.identity.physical_therapy
class TranslationsReferenceCopyIdentityPhysicalTherapyEn {
	TranslationsReferenceCopyIdentityPhysicalTherapyEn.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Physical Therapy'
	String get name_en => 'Physical Therapy';

	/// en: 'العلاج الطبيعي'
	String get name_ar => 'العلاج الطبيعي';
}

// Path: reference_copy.identity.pt_basic_sciences
class TranslationsReferenceCopyIdentityPtBasicSciencesEn {
	TranslationsReferenceCopyIdentityPtBasicSciencesEn.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Basic Sciences'
	String get name_en => 'Basic Sciences';

	/// en: 'العلوم الأساسية للعلاج الطبيعي'
	String get name_ar => 'العلوم الأساسية للعلاج الطبيعي';
}

// Path: reference_copy.identity.biomechanics
class TranslationsReferenceCopyIdentityBiomechanicsEn {
	TranslationsReferenceCopyIdentityBiomechanicsEn.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Biomechanics'
	String get name_en => 'Biomechanics';

	/// en: 'الميكانيكا الحيوية'
	String get name_ar => 'الميكانيكا الحيوية';
}

// Path: reference_copy.identity.pt_internal_medicine
class TranslationsReferenceCopyIdentityPtInternalMedicineEn {
	TranslationsReferenceCopyIdentityPtInternalMedicineEn.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Internal Med'
	String get name_en => 'Internal Med';

	/// en: 'العلاج الطبيعي للباطنة والمسنين'
	String get name_ar => 'العلاج الطبيعي للباطنة والمسنين';
}

// Path: reference_copy.identity.pt_womens_health
class TranslationsReferenceCopyIdentityPtWomensHealthEn {
	TranslationsReferenceCopyIdentityPtWomensHealthEn.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Womens Health'
	String get name_en => 'Womens Health';

	/// en: 'العلاج الطبيعي لصحة المرأة'
	String get name_ar => 'العلاج الطبيعي لصحة المرأة';
}

// Path: reference_copy.identity.pt_surgery_dermatology
class TranslationsReferenceCopyIdentityPtSurgeryDermatologyEn {
	TranslationsReferenceCopyIdentityPtSurgeryDermatologyEn.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Surgery/Derma'
	String get name_en => 'Surgery/Derma';

	/// en: 'العلاج الطبيعي للجراحة والجلدية'
	String get name_ar => 'العلاج الطبيعي للجراحة والجلدية';
}

// Path: reference_copy.identity.pt_orthopedics
class TranslationsReferenceCopyIdentityPtOrthopedicsEn {
	TranslationsReferenceCopyIdentityPtOrthopedicsEn.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Orthopedics'
	String get name_en => 'Orthopedics';

	/// en: 'العلاج الطبيعي للعظام'
	String get name_ar => 'العلاج الطبيعي للعظام';
}

// Path: reference_copy.identity.pt_neurology
class TranslationsReferenceCopyIdentityPtNeurologyEn {
	TranslationsReferenceCopyIdentityPtNeurologyEn.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Neurology'
	String get name_en => 'Neurology';

	/// en: 'العلاج الطبيعي للجهاز العصبي'
	String get name_ar => 'العلاج الطبيعي للجهاز العصبي';
}

// Path: reference_copy.identity.pt_pediatrics
class TranslationsReferenceCopyIdentityPtPediatricsEn {
	TranslationsReferenceCopyIdentityPtPediatricsEn.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Pediatrics'
	String get name_en => 'Pediatrics';

	/// en: 'العلاج الطبيعي للأطفال'
	String get name_ar => 'العلاج الطبيعي للأطفال';
}

// Path: reference_copy.identity.ai
class TranslationsReferenceCopyIdentityAiEn {
	TranslationsReferenceCopyIdentityAiEn.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Artificial Intelligence'
	String get name_en => 'Artificial Intelligence';

	/// en: 'الذكاء الاصطناعي'
	String get name_ar => 'الذكاء الاصطناعي';
}

// Path: reference_copy.identity.ai_biomedical_computing
class TranslationsReferenceCopyIdentityAiBiomedicalComputingEn {
	TranslationsReferenceCopyIdentityAiBiomedicalComputingEn.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Biomedical AI'
	String get name_en => 'Biomedical AI';

	/// en: 'الحوسبة الحيوية الطبية'
	String get name_ar => 'الحوسبة الحيوية الطبية';
}

// Path: reference_copy.identity.ai_cybersecurity
class TranslationsReferenceCopyIdentityAiCybersecurityEn {
	TranslationsReferenceCopyIdentityAiCybersecurityEn.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Cyber Security'
	String get name_en => 'Cyber Security';

	/// en: 'الأمن السيبراني الذكي'
	String get name_ar => 'الأمن السيبراني الذكي';
}

// Path: reference_copy.identity.ai_data_science
class TranslationsReferenceCopyIdentityAiDataScienceEn {
	TranslationsReferenceCopyIdentityAiDataScienceEn.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Data Science'
	String get name_en => 'Data Science';

	/// en: 'الذكاء الاصطناعي وعلوم البيانات'
	String get name_ar => 'الذكاء الاصطناعي وعلوم البيانات';
}

// Path: reference_copy.identity.ai_robotics
class TranslationsReferenceCopyIdentityAiRoboticsEn {
	TranslationsReferenceCopyIdentityAiRoboticsEn.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Robotics'
	String get name_en => 'Robotics';

	/// en: 'الذكاء الاصطناعي للروبوتات'
	String get name_ar => 'الذكاء الاصطناعي للروبوتات';
}

// Path: reference_copy.identity.ai_smart_systems
class TranslationsReferenceCopyIdentityAiSmartSystemsEn {
	TranslationsReferenceCopyIdentityAiSmartSystemsEn.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Smart Systems'
	String get name_en => 'Smart Systems';

	/// en: 'الأنظمة الذكية'
	String get name_ar => 'الأنظمة الذكية';
}

// Path: reference_copy.colleges.dentistry.about
class TranslationsReferenceCopyCollegesDentistryAboutEn {
	TranslationsReferenceCopyCollegesDentistryAboutEn.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'تعد الكلية واحدة من المؤسسات الرائدة في تعليم طب الأسنان في المنطقة، تهدف إلى إعداد أطباء أكفاء متميزين علمياً ومهارياً.'
	String get origins_ar => 'تعد الكلية واحدة من المؤسسات الرائدة في تعليم طب الأسنان في المنطقة، تهدف إلى إعداد أطباء أكفاء متميزين علمياً ومهارياً.';

	/// en: 'The faculty is one of the leading institutions in dental education in the region, aiming to prepare scientifically and skillfully distinguished competent doctors.'
	String get origins_en => 'The faculty is one of the leading institutions in dental education in the region, aiming to prepare scientifically and skillfully distinguished competent doctors.';

	/// en: 'ريادة تعليم طب الأسنان والبحث العلمي على المستويين المحلي والدولي.'
	String get vision_ar => 'ريادة تعليم طب الأسنان والبحث العلمي على المستويين المحلي والدولي.';

	/// en: 'Leadership in dental education and scientific research at the local and international levels.'
	String get vision_en => 'Leadership in dental education and scientific research at the local and international levels.';

	/// en: 'تقديم برامج تعليمية وبحثية متميزة تلبي احتياجات المجتمع وتواكب التطور العالمي.'
	String get mission_ar => 'تقديم برامج تعليمية وبحثية متميزة تلبي احتياجات المجتمع وتواكب التطور العالمي.';

	/// en: 'Providing distinguished educational and research programs that meet community needs and keep pace with global developments.'
	String get mission_en => 'Providing distinguished educational and research programs that meet community needs and keep pace with global developments.';

	List<String> get goals_ar => [
		'تطوير المهارات السريرية للطلاب',
		'تشجيع البحث العلمي المبتكر',
		'خدمة المجتمع المحيط',
	];
	List<String> get goals_en => [
		'Develop clinical skills for students',
		'Encourage innovative scientific research',
		'Serve the surrounding community',
	];
}

// Path: reference_copy.colleges.pharmacy.about
class TranslationsReferenceCopyCollegesPharmacyAboutEn {
	TranslationsReferenceCopyCollegesPharmacyAboutEn.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'تسعى الكلية للتميز في مجال العلوم الصيدلية وتخريج صيادلة مؤهلين للمنافسة في سوق العمل.'
	String get origins_ar => 'تسعى الكلية للتميز في مجال العلوم الصيدلية وتخريج صيادلة مؤهلين للمنافسة في سوق العمل.';

	/// en: 'The college strives for excellence in pharmaceutical sciences and graduating pharmacists qualified to compete in the labor market.'
	String get origins_en => 'The college strives for excellence in pharmaceutical sciences and graduating pharmacists qualified to compete in the labor market.';

	/// en: 'أن تكون الكلية مركزاً عالمياً للبحث والتعليم الصيدلي.'
	String get vision_ar => 'أن تكون الكلية مركزاً عالمياً للبحث والتعليم الصيدلي.';

	/// en: 'To be an international center for pharmaceutical research and education.'
	String get vision_en => 'To be an international center for pharmaceutical research and education.';

	/// en: 'توفير بيئة تعليمية محفزة للإبداع والابتكار في مجال الدواء.'
	String get mission_ar => 'توفير بيئة تعليمية محفزة للإبداع والابتكار في مجال الدواء.';

	/// en: 'Providing a stimulating educational environment for creativity and innovation in the field of medicine.'
	String get mission_en => 'Providing a stimulating educational environment for creativity and innovation in the field of medicine.';

	List<String> get goals_ar => [
		'تحسين جودة التعليم الصيدلي',
		'دعم مشاريع البحث الدوائي',
		'تحقيق المعايير الأكاديمية الدولية',
	];
	List<String> get goals_en => [
		'Improve the quality of pharmaceutical education',
		'Support drug research projects',
		'Achieve international academic standards',
	];
}

// Path: reference_copy.colleges.engineering.about
class TranslationsReferenceCopyCollegesEngineeringAboutEn {
	TranslationsReferenceCopyCollegesEngineeringAboutEn.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'تأسست لتكون منارة للعلوم الهندسية والتكنولوجيا المتقدمة.'
	String get origins_ar => 'تأسست لتكون منارة للعلوم الهندسية والتكنولوجيا المتقدمة.';

	/// en: 'Established to be a beacon for engineering sciences and advanced technology.'
	String get origins_en => 'Established to be a beacon for engineering sciences and advanced technology.';

	/// en: 'الريادة في الابتكار والحلول الهندسية المستدامة.'
	String get vision_ar => 'الريادة في الابتكار والحلول الهندسية المستدامة.';

	/// en: 'Leadership in innovation and sustainable engineering solutions.'
	String get vision_en => 'Leadership in innovation and sustainable engineering solutions.';

	/// en: 'تخريج مهندسين قادرين على محاكاة احتياجات الثورة الصناعية الرابعة.'
	String get mission_ar => 'تخريج مهندسين قادرين على محاكاة احتياجات الثورة الصناعية الرابعة.';

	/// en: 'Graduating engineers capable of simulating the needs of the fourth industrial revolution.'
	String get mission_en => 'Graduating engineers capable of simulating the needs of the fourth industrial revolution.';

	List<String> get goals_ar => [
		'تعزيز الشراكات الصناعية',
		'توفير تدريب ميداني متقدم',
		'التميز في هندسة الذكاء الاصطناعي',
	];
	List<String> get goals_en => [
		'Enhance industrial partnerships',
		'Provide advanced field training',
		'Excellence in AI Engineering',
	];
}

// Path: reference_copy.colleges.pt.about
class TranslationsReferenceCopyCollegesPtAboutEn {
	TranslationsReferenceCopyCollegesPtAboutEn.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'أكبر كلية علاج طبيعي في الدلتا، مجهزة بأحدث معامل التأهيل.'
	String get origins_ar => 'أكبر كلية علاج طبيعي في الدلتا، مجهزة بأحدث معامل التأهيل.';

	/// en: 'The largest faculty of physical therapy in the Delta, equipped with the latest rehabilitation laboratories.'
	String get origins_en => 'The largest faculty of physical therapy in the Delta, equipped with the latest rehabilitation laboratories.';

	/// en: 'الوصول للعالمية في خدمات التأهيل والبحث العلمي الحركي.'
	String get vision_ar => 'الوصول للعالمية في خدمات التأهيل والبحث العلمي الحركي.';

	/// en: 'Reach global levels in rehabilitation services and kinetic scientific research.'
	String get vision_en => 'Reach global levels in rehabilitation services and kinetic scientific research.';

	/// en: 'إعداد أخصائي متميز في التشخيص والعلاج الحركي وفقاً للمعايير العالمية.'
	String get mission_ar => 'إعداد أخصائي متميز في التشخيص والعلاج الحركي وفقاً للمعايير العالمية.';

	/// en: 'Preparing a distinguished specialist in diagnosis and movement therapy according to international standards.'
	String get mission_en => 'Preparing a distinguished specialist in diagnosis and movement therapy according to international standards.';

	List<String> get goals_ar => [
		'تطوير برامج التأهيل الرياضي',
		'تعزيز دور العيادات الخارجية',
		'الارتقاء بالبحث العلمي الإكلينيكي',
	];
	List<String> get goals_en => [
		'Develop sports rehabilitation programs',
		'Enhance the role of outpatient clinics',
		'Raise the level of clinical scientific research',
	];
}

// Path: reference_copy.colleges.business.about
class TranslationsReferenceCopyCollegesBusinessAboutEn {
	TranslationsReferenceCopyCollegesBusinessAboutEn.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'كلية عصرية تهدف لتشكيل قادة المستقبل في عالم المال والأعمال.'
	String get origins_ar => 'كلية عصرية تهدف لتشكيل قادة المستقبل في عالم المال والأعمال.';

	/// en: 'A modern faculty aiming to shape future leaders in the world of finance and business.'
	String get origins_en => 'A modern faculty aiming to shape future leaders in the world of finance and business.';

	/// en: 'أن نكون الخيار الأول لتعليم الأعمال في مصر.'
	String get vision_ar => 'أن نكون الخيار الأول لتعليم الأعمال في مصر.';

	/// en: 'To be the first choice for business education in Egypt.'
	String get vision_en => 'To be the first choice for business education in Egypt.';

	/// en: 'دمج النظرية بالتطبيق العملي من خلال شراكات مع قطاع الأعمال.'
	String get mission_ar => 'دمج النظرية بالتطبيق العملي من خلال شراكات مع قطاع الأعمال.';

	/// en: 'Integrating theory with practical application through partnerships with the business sector.'
	String get mission_en => 'Integrating theory with practical application through partnerships with the business sector.';

	List<String> get goals_ar => [
		'دعم ريادة الأعمال',
		'تطوير المهارات القيادية',
		'تحقيق التحول الرقمي الإداري',
	];
	List<String> get goals_en => [
		'Support entrepreneurship',
		'Develop leadership skills',
		'Achieve administrative digital transformation',
	];
}

// Path: reference_copy.colleges.arts.about
class TranslationsReferenceCopyCollegesArtsAboutEn {
	TranslationsReferenceCopyCollegesArtsAboutEn.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'أحدث كليات الجامعة، تعنى بالإبداع البصري والتصميم المعاصر.'
	String get origins_ar => 'أحدث كليات الجامعة، تعنى بالإبداع البصري والتصميم المعاصر.';

	/// en: 'The university's newest faculty, focused on visual creativity and contemporary design.'
	String get origins_en => 'The university\'s newest faculty, focused on visual creativity and contemporary design.';

	/// en: 'مرجع فني رائد يجمع بين الأصالة والحداثة.'
	String get vision_ar => 'مرجع فني رائد يجمع بين الأصالة والحداثة.';

	/// en: 'A leading artistic reference combining authenticity and modernity.'
	String get vision_en => 'A leading artistic reference combining authenticity and modernity.';

	/// en: 'تحفيز الخيال وتوفير مساحات إبداعية للفنانين والمصممين الواعدين.'
	String get mission_ar => 'تحفيز الخيال وتوفير مساحات إبداعية للفنانين والمصممين الواعدين.';

	/// en: 'Stimulating imagination and providing creative spaces for promising artists and designers.'
	String get mission_en => 'Stimulating imagination and providing creative spaces for promising artists and designers.';

	List<String> get goals_ar => [
		'تعزيز الذوق الفني العام',
		'المشاركة في المعارض الدولية',
		'دمج التكنولوجيا في الفنون الرقمية',
	];
	List<String> get goals_en => [
		'Enhance general artistic taste',
		'Participate in international exhibitions',
		'Integrate technology into digital arts',
	];
}

// Path: reference_copy.colleges.medicine.about
class TranslationsReferenceCopyCollegesMedicineAboutEn {
	TranslationsReferenceCopyCollegesMedicineAboutEn.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'نبض الجامعة الطبي، تسعى لإعداد أطباء بأعلى المستويات الكلينيكية.'
	String get origins_ar => 'نبض الجامعة الطبي، تسعى لإعداد أطباء بأعلى المستويات الكلينيكية.';

	/// en: 'The medical pulse of the university, aiming to prepare doctors with the highest clinical levels.'
	String get origins_en => 'The medical pulse of the university, aiming to prepare doctors with the highest clinical levels.';

	/// en: 'الريادة والتميز في التعليم الطبي والرعاية الصحية بجمهورية مصر العربية.'
	String get vision_ar => 'الريادة والتميز في التعليم الطبي والرعاية الصحية بجمهورية مصر العربية.';

	/// en: 'Leadership and excellence in medical education and healthcare in the Arab Republic of Egypt.'
	String get vision_en => 'Leadership and excellence in medical education and healthcare in the Arab Republic of Egypt.';

	/// en: 'تخريج أطباء أكفاء وباحثين متميزين ذو أخلاقيات مهنية عالية.'
	String get mission_ar => 'تخريج أطباء أكفاء وباحثين متميزين ذو أخلاقيات مهنية عالية.';

	/// en: 'Graduating competent doctors and distinguished researchers with high professional ethics.'
	String get mission_en => 'Graduating competent doctors and distinguished researchers with high professional ethics.';

	List<String> get goals_ar => [
		'توفير تدريب طبي متميز',
		'تطوير البحث العلمي الطبي',
		'تحسين جودة حياة المجتمع',
	];
	List<String> get goals_en => [
		'Provide distinguished medical training',
		'Develop medical scientific research',
		'Improve society\'s quality of life',
	];
}

// Path: reference_copy.colleges.health.about
class TranslationsReferenceCopyCollegesHealthAboutEn {
	TranslationsReferenceCopyCollegesHealthAboutEn.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'تجمع بين التكنولوجيا والطب لتوفير كوادر تقنية طبية متخصصة.'
	String get origins_ar => 'تجمع بين التكنولوجيا والطب لتوفير كوادر تقنية طبية متخصصة.';

	/// en: 'Combines technology and medicine to provide specialized medical technical cadres.'
	String get origins_en => 'Combines technology and medicine to provide specialized medical technical cadres.';

	/// en: 'أن نكون الرواد في تكنولوجيا الرعاية الصحية الذكية.'
	String get vision_ar => 'أن نكون الرواد في تكنولوجيا الرعاية الصحية الذكية.';

	/// en: 'To be the pioneers in smart healthcare technology.'
	String get vision_en => 'To be the pioneers in smart healthcare technology.';

	/// en: 'توفير تعليم تقني عالي الجودة يدعم المنظومة الصحية.'
	String get mission_ar => 'توفير تعليم تقني عالي الجودة يدعم المنظومة الصحية.';

	/// en: 'Providing high-quality technical education that supports the health system.'
	String get mission_en => 'Providing high-quality technical education that supports the health system.';

	List<String> get goals_ar => [
		'تحديث المعامل التكنولوجية',
		'تطوير مهارات التشخيص بالصور',
		'تعزيز الرعاية التنفسية',
	];
	List<String> get goals_en => [
		'Update technological labs',
		'Develop imaging diagnosis skills',
		'Enhance respiratory care',
	];
}

// Path: reference_copy.colleges.ai.about
class TranslationsReferenceCopyCollegesAiAboutEn {
	TranslationsReferenceCopyCollegesAiAboutEn.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'مركز الابتكار الرقمي، ترسم مستقبل التكنولوجيا في المنطقة.'
	String get origins_ar => 'مركز الابتكار الرقمي، ترسم مستقبل التكنولوجيا في المنطقة.';

	/// en: 'The Digital Innovation Hub, mapping the future of technology in the region.'
	String get origins_en => 'The Digital Innovation Hub, mapping the future of technology in the region.';

	/// en: 'صناعة عقول تبني المستقبل الذكي.'
	String get vision_ar => 'صناعة عقول تبني المستقبل الذكي.';

	/// en: 'Building minds that create the smart future.'
	String get vision_en => 'Building minds that create the smart future.';

	/// en: 'تمكين الطلاب من أدوات الذكاء الاصطناعي لحل مشكلات العالم الحقيقي.'
	String get mission_ar => 'تمكين الطلاب من أدوات الذكاء الاصطناعي لحل مشكلات العالم الحقيقي.';

	/// en: 'Empowering students with AI tools to solve real-world problems.'
	String get mission_en => 'Empowering students with AI tools to solve real-world problems.';

	List<String> get goals_ar => [
		'بناء أنظمة ذكية مبتكرة',
		'تعزيز الأمن السيبراني',
		'تطوير أبحاث الروبوتات',
	];
	List<String> get goals_en => [
		'Build innovative smart systems',
		'Enhance cybersecurity',
		'Develop robotics research',
	];
}

// Path: reference_copy.colleges.linguistics.about
class TranslationsReferenceCopyCollegesLinguisticsAboutEn {
	TranslationsReferenceCopyCollegesLinguisticsAboutEn.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'جسر التواصل الحضاري، تعنى بدراسة اللغات والترجمة.'
	String get origins_ar => 'جسر التواصل الحضاري، تعنى بدراسة اللغات والترجمة.';

	/// en: 'The bridge of cultural communication, concerned with the study of languages and translation.'
	String get origins_en => 'The bridge of cultural communication, concerned with the study of languages and translation.';

	/// en: 'التميز في اكتساب اللغات والتبادل الثقافي.'
	String get vision_ar => 'التميز في اكتساب اللغات والتبادل الثقافي.';

	/// en: 'Excellence in language acquisition and cultural exchange.'
	String get vision_en => 'Excellence in language acquisition and cultural exchange.';

	/// en: 'إعداد مترجمين وكوادر لغوية قادرة على المنافسة دولياً.'
	String get mission_ar => 'إعداد مترجمين وكوادر لغوية قادرة على المنافسة دولياً.';

	/// en: 'Preparing translators and linguistic cadres capable of competing internationally.'
	String get mission_en => 'Preparing translators and linguistic cadres capable of competing internationally.';

	List<String> get goals_ar => [
		'تطوير مختبرات اللغات',
		'تعزيز مهارات الترجمة الفورية',
		'دعم تعلم اللغات الأجنبية',
	];
	List<String> get goals_en => [
		'Develop language labs',
		'Enhance simultaneous translation skills',
		'Support foreign language learning',
	];
}

/// The flat map containing all translations for locale <en>.
/// Only for edge cases! For simple maps, use the map function of this library.
///
/// The Dart AOT compiler has issues with very large switch statements,
/// so the map is split into smaller functions (512 entries each).
extension on Translations {
	dynamic _flatMapFunction(String path) {
		return switch (path) {
			'registration_group_editor.edit_allocations' => 'Edit seat allocations',
			'registration_group_editor.confirm_allocations' => 'Save these seat allocations?',
			'registration_group_editor.allocations_saved' => 'Seat allocations saved.',
			'registration_group_editor.capacity_below_occupancy' => 'A capacity is below the number of occupied or reserved seats.',
			'registration_group_editor.allocations_unavailable' => 'The seat allocations could not be saved.',
			'registration_group_editor.edit_seats_help' => 'Set each section’s capacity. Keep the group and sections separate.',
			'registration_group_editor.section' => ({required Object number}) => 'Section ${number}',
			'registration_group_editor.remove_section' => ({required Object number}) => 'Remove section ${number}',
			'registration_group_editor.section_name' => 'Section name',
			'registration_group_editor.section_capacity' => 'Section capacity',
			'registration_group_editor.sections' => 'Sections',
			'registration_group_editor.section_help' => 'Add the sections for this group and allocate all available seats.',
			'registration_group_editor.add_section' => 'Add section',
			'registration_group_editor.split_evenly' => 'Split evenly',
			'registration_group_editor.allocation' => ({required Object allocated, required Object total}) => 'Seats allocated: ${allocated} of ${total}',
			'registration_group_editor.confirm' => 'Create this group with the displayed sections and capacities?',
			'registration_group_editor.created' => 'Main group created.',
			'registration_group_editor.issue_groupName' => 'Enter a group name from 1 to 100 characters.',
			'registration_group_editor.issue_groupCapacity' => 'Enter a positive whole number for group capacity.',
			'registration_group_editor.issue_sectionCount' => 'Add between 1 and 20 sections.',
			'registration_group_editor.issue_sectionName' => 'Enter a name from 1 to 100 characters for each section.',
			'registration_group_editor.issue_duplicateSection' => 'Each section needs a unique name.',
			'registration_group_editor.issue_sectionCapacity' => 'Enter a positive whole number for each section capacity.',
			'registration_group_editor.issue_capacityTotal' => 'The section capacities must add up to the group capacity.',
			'common.close' => 'Close',
			'common.cancel' => 'Cancel',
			'common.confirm' => 'Confirm',
			'common.save' => 'Save',
			'common.back' => 'Back',
			'navigation.more' => 'More',
			'navigation.university' => 'University',
			'navigation.feed' => 'Feed',
			'navigation.messages' => 'Messages',
			'navigation.courses' => 'Courses',
			'navigation.university_academic' => 'Academic',
			'navigation.university_services' => 'Services',
			'navigation.university_operations' => 'Operations',
			'navigation.profile_identity' => 'Identity',
			'navigation.profile_settings' => 'Settings',
			'navigation.profile_security' => 'Security',
			'navigation.profile_help' => 'Help',
			'navigation.view_profile' => 'Profile',
			'navigation.digital_id' => 'Digital ID',
			'navigation.active_sessions' => 'Active sessions',
			'navigation.about' => 'About',
			'navigation.app_navigation' => 'Primary navigation',
			'navigation.destination_unavailable' => 'This area is not available for your current access.',
			'navigation.advisor_assignments' => 'Academic advisor assignments',
			'navigation.university_academic_records' => 'Academic records',
			'navigation.university_finance' => 'Finance',
			'navigation.university_directory' => 'Colleges and departments',
			'navigation.university_scheduling' => _root.academic.schedule_builder,
			'navigation.workspace' => 'Dashboard',
			'navigation.workspaceIntro' => 'Your university, organized around you.',
			'navigation.workspaceHint' => 'Choose a workspace. Services reflect your actual permissions.',
			'navigation.studentSpace' => 'Student workspace',
			'navigation.teachingSpace' => 'Teaching workspace',
			'navigation.advisingSpace' => 'Academic advising',
			'navigation.administrationSpace' => 'Academic administration',
			'navigation.registrationSpace' => 'Academic registration',
			'navigation.account' => 'Account',
			'navigation.expand' => 'Expand navigation',
			'navigation.collapse' => 'Collapse navigation',
			'navigation.quickSearch' => 'Go to a page',
			'navigation.searchHint' => 'Find a page or service…',
			'navigation.communicationIntro' => 'A clearer place to connect.',
			'navigation.communicationHint' => 'Explore the discussions and forums available to your account.',
			'navigation.forums' => 'University forums',
			'navigation.openForums' => 'Browse forums',
			'navigation.overview' => 'Overview',
			'navigation.yourServices' => 'Available services',
			'navigation.navigation' => 'Primary navigation',
			'navigation.homeIntro' => 'A new day. New possibilities.',
			'navigation.homeHint' => 'Follow your university community and the updates that matter.',
			'navigation.noServices' => 'No services are available for this account yet.',
			'navigation.backToSection' => 'Back to section',
			'navigation.appearance' => 'Appearance and language',
			'navigation.dean' => 'College dean',
			'navigation.departmentHeads' => 'Department heads',
			'navigation.expandDashboard' => 'Expand Dashboard',
			'navigation.collapseDashboard' => 'Collapse Dashboard',
			'welcome.title' => 'Welcome To Horus',
			'welcome.subtitle' => 'Light up your world with meaningful connections.',
			'welcome.get_started' => 'Get Started',
			'welcome.have_account' => 'I already have an account',
			'welcome.student_portal' => 'Horus Portal',
			'welcome.welcome_to_the_smart_universit' => 'Welcome to the Smart University',
			'welcome.i_already_have_an_account' => 'I already have an account',
			'onboarding.title' => 'Onboarding',
			'onboarding.language.title' => 'Choose your language',
			'onboarding.language.subtitle' => 'اختر لغتك المفضلة',
			'onboarding.language.english' => 'English',
			'onboarding.language.arabic' => 'العربية',
			'onboarding.language.german' => 'Deutsch',
			'onboarding.language.chinese' => '中文',
			'onboarding.language.hint' => 'You can change this later in settings\nيمكنك تغيير هذا لاحقاً في الإعدادات',
			'onboarding.choose_language' => 'Choose Your Language',
			'onboarding.you_can_change_this_later_in_s' => 'You can change this later in Settings',
			'onboarding.choose_app_style' => 'Choose Your App Style',
			'onboarding.you_can_switch_styles_later_in' => 'You can switch styles later in Settings',
			'onboarding.choose_app_theme' => 'Choose Your Theme',
			'onboarding.select_the_lighting_that_suits' => 'Select the lighting that suits you best',
			'onboarding.classic_solid' => 'Classic',
			'onboarding.high_performance_flat_solid_co' => 'High-performance flat solid colors',
			'onboarding.modern_glass' => 'Modern Glass',
			'onboarding.premium_frosted_glass_blur_eff' => 'Premium frosted glass blur effect',
			'onboarding.almost_there_just_one_more_ste' => 'Almost there! Just one more step.',
			'onboarding.recommended' => 'Recommended',
			'onboarding.light_mode' => 'Light Mode',
			'onboarding.dark_mode' => 'Dark Mode',
			'onboarding.faculties_directory.title' => 'Our Faculties',
			'onboarding.faculties_directory.subtitle' => 'Discover Horus University portal.',
			'onboarding.style.title' => 'Choose your style',
			'onboarding.style.subtitle' => 'Select the interface design you prefer',
			'onboarding.style.classic.title' => 'Classic',
			'onboarding.style.classic.desc' => 'Clean, simple, and familiar Material Design',
			'onboarding.style.glass.title' => 'Glass',
			'onboarding.style.glass.desc' => 'Modern, translucent, and vibrant aesthetics',
			'onboarding.theme.title' => 'Choose a theme',
			'onboarding.theme.subtitle' => 'Light or dark, your choice',
			'onboarding.theme.light' => 'Light',
			'onboarding.theme.dark' => 'Dark',
			'auth.splash.welcome_prefix' => 'Welcome,',
			'auth.guest_registration.title' => 'Create a guest account',
			'auth.guest_registration.subtitle' => 'Guest accounts have access to public university information only.',
			'auth.guest_registration.full_name' => 'Full name',
			'auth.guest_registration.email' => 'University email',
			'auth.guest_registration.password' => 'Password',
			'auth.guest_registration.confirm_password' => 'Confirm password',
			'auth.guest_registration.submit' => 'Create guest account',
			'auth.guest_registration.validation' => 'Complete all fields and use a valid @horus.edu.eg address.',
			'auth.guest_registration.password_mismatch' => 'Passwords do not match.',
			'auth.guest_registration.request_failed' => 'Unable to create the account. Check your details and try again.',
			'auth.guest_registration.already_have_account' => 'Already have an account? Sign in',
			'auth.guest_registration.confirmation_required' => 'Check your email to confirm your account before signing in.',
			'auth.access_pending.title' => 'Access is pending',
			'auth.access_pending.body' => 'This account does not have an active university role. Contact university support if you believe this is an error.',
			'auth.access_pending.sign_out' => 'Sign out',
			'auth.access_pending.profile_missing' => 'Your authenticated account is not linked to a Horus profile. Contact university support.',
			'auth.access_pending.profile_load_failed' => 'Horus could not load your account permissions. Check your connection, then sign in again.',
			'auth.login.welcome' => 'Welcome Back',
			'auth.login.subtitle' => 'Sign in to continue',
			'auth.login.email' => 'Email',
			'auth.login.email_hint' => 'Enter your university email or username',
			'auth.login.password' => 'Password',
			'auth.login.required_fields' => 'Enter your email and password.',
			'auth.login.invalid_email' => 'Use a valid university email ending in @horus.edu.eg.',
			'auth.login.sign_in_failed' => 'Unable to sign in. Check your details and try again.',
			'auth.login.forgot_password' => 'Forgot Password?',
			'auth.login.submit' => 'Login',
			'auth.login.guest' => 'Browse as Guest',
			'auth.login.email_not_confirmed' => 'Confirm your email address before signing in.',
			'auth.login.network_error' => 'Couldn\'t reach Horus. Check your connection and try again.',
			'auth.login.too_many_attempts' => 'Too many sign-in attempts. Wait a moment and try again.',
			'auth.login.account_unavailable' => 'This account cannot sign in. Contact university support.',
			'auth.forgot_password.title' => 'Forgot Password',
			'auth.forgot_password.subtitle' => 'Choose a recovery method',
			'auth.forgot_password.method_online' => 'Online Request',
			'auth.forgot_password.phone_label' => 'Phone Number',
			'auth.forgot_password.upload_id' => 'Upload ID Photo',
			'auth.forgot_password.upload_id_hint' => 'Tap to upload a clear photo of your university ID',
			'auth.forgot_password.submit' => 'Submit Request',
			'auth.forgot_password.back' => 'Back to Login',
			'auth.forgot_password.error_empty_phone' => 'Please enter your phone number',
			'auth.forgot_password.error_empty_email' => 'Please enter your email',
			'auth.forgot_password.error_no_id' => 'Please upload your ID photo',
			'auth.forgot_password.success' => 'Request submitted successfully',
			'auth.forgot_password.id_uploaded' => 'ID Uploaded',
			'auth.forgot_password.choose_account_recovery_method' => 'Choose Account Recovery Method',
			'auth.forgot_password.back_to_login' => 'Back to Login',
			'auth.back' => 'Back',
			'auth.choose_account_recovery_method' => 'Choose Account Recovery Method',
			'auth.password_policy.requirements' => 'Use at least 12 characters, including uppercase and lowercase English letters, a number, and a symbol (for example ! or @).',
			'auth.password_policy.rejected' => 'The server rejected this password. Choose a stronger password that meets the requirements.',
			'auth.password_policy.network_error' => 'Could not update your password. Check your connection and try again.',
			'auth.password_policy.rate_limited' => 'Too many requests. Wait a moment and try again.',
			'auth.password_policy.sign_in_again' => 'Please sign in again before changing your password.',
			'auth.password_policy.not_allowed' => 'You cannot change your password right now. Contact university support.',
			'auth.password_policy.update_failed' => 'Could not update your password. Please try again.',
			'auth.recovery.intro' => 'Recover your account',
			'auth.recovery.identity' => 'Account information',
			'auth.recovery.student_id' => 'University student ID',
			'auth.recovery.phone' => 'Verified phone number (+country code)',
			'auth.recovery.email' => 'Full registered email',
			'auth.recovery.kContinue' => 'Continue',
			'auth.recovery.image' => 'University ID card',
			'auth.recovery.image_hint' => 'Choose a clear JPEG, PNG, or WebP image (up to 5 MB). You may replace it before continuing.',
			'auth.recovery.choose_image' => 'Choose image',
			'auth.recovery.replace_image' => 'Replace image',
			'auth.recovery.send_code' => 'Continue to SMS verification',
			'auth.recovery.code' => 'SMS verification code',
			'auth.recovery.code_hint' => 'If your details match an active account with a verified phone, a code will arrive there. Otherwise, contact university IT.',
			'auth.recovery.verify' => 'Verify code',
			'auth.recovery.resend' => 'Resend code',
			'auth.recovery.password' => 'New password',
			'auth.recovery.confirm_password' => 'Confirm new password',
			'auth.recovery.set_password' => 'Set new password',
			'auth.recovery.success_title' => 'Password changed',
			'auth.recovery.success_body' => 'Your password has been changed. Sign in with your new password.',
			'auth.recovery.login' => 'Return to login',
			'auth.recovery.it_title' => 'Need university IT help?',
			'auth.recovery.it_body' => 'If you cannot receive a code at your previously verified phone, visit university IT with your university ID.',
			'auth.recovery.invalid_identity' => 'Enter a full email, student ID, and verified phone in international format.',
			'auth.recovery.invalid_image' => 'Choose a valid image no larger than 5 MB.',
			'auth.recovery.missing_image' => 'Choose your university ID image first.',
			'auth.recovery.invalid_code' => 'Enter the six-digit code.',
			'auth.recovery.password_mismatch' => 'The passwords do not match.',
			'auth.recovery.service_error' => 'Recovery is unavailable. Please try again later or contact university IT.',
			'auth.recovery.code_error' => 'The code is invalid or expired. Try again or request a new code.',
			'auth.recovery.reset_error' => 'This reset request has expired or was already used. Start again.',
			'auth.recovery.rate_limited' => 'Too many attempts. Wait before trying again.',
			'auth.recovery.pending' => 'Check your previously verified phone for a code if your details match.',
			'auth.recovery.cancel' => 'Cancel recovery',
			'auth.experience.hero_eyebrow' => 'Horus University',
			'auth.experience.hero_title' => 'Welcome to the Smart University',
			'auth.experience.hero_body' => 'Sign in to continue',
			'auth.experience.welcome_title' => 'Horus Portal',
			'auth.experience.welcome_body' => 'Welcome to the Smart University',
			'auth.experience.welcome_back_body' => 'Sign in to continue',
			'auth.experience.sign_in_title' => 'Login',
			'auth.experience.feature_learning' => 'Courses',
			'auth.experience.feature_community' => 'Messages',
			'auth.experience.enter_app' => 'Get Started',
			'auth.experience.confirm_email_title' => 'Check your inbox',
			'auth.experience.automatic_preferences' => 'Language and appearance follow your device by default.',
			'auth.experience.greeting' => ({required Object name}) => 'Hello, ${name}',
			'auth.experience.recovery_body' => 'Recover access through identity verification, a code, and a new password.',
			'auth.experience.recovery_progress' => ({required Object current, required Object total}) => 'Step ${current} of ${total}',
			'auth.experience.email_domain' => '@horus.edu.eg',
			'home.tabs.home' => 'Home',
			'home.tabs.colleges' => 'Colleges',
			'home.tabs.student' => 'Student',
			'home.tabs.search' => 'Search',
			'home.tabs.notifications' => 'Notifications',
			'home.tabs.profile' => 'Profile',
			'home.home' => 'Home',
			'home.colleges' => 'Colleges',
			'home.student' => 'Student',
			'home.prof' => 'Professor',
			'home.faculty_portal' => 'Faculty Portal',
			'home.student_portal' => 'Student Portal',
			'home.post_text' => 'Text',
			'home.post_image' => 'Image',
			'home.post_announcement' => 'Announcement',
			'feed.likes' => 'likes',
			'feed.caption_sample' => 'This is a sample caption for post',
			'feed.hours_ago' => 'hours ago',
			'feed.title' => 'Feed',
			'feed.latestUpdates' => 'Latest updates',
			'feed.searchUnavailable' => 'Post search is not available yet',
			'feed.filterUnavailable' => 'Feed filters are not available yet',
			'feed.createPost' => 'Create post',
			'feed.addImage' => 'Add images',
			'feed.addVideo' => 'Add video',
			'feed.emptyTitle' => 'No posts yet',
			'feed.emptyMessage' => 'Be the first to share something with your university community.',
			'feed.officialAnnouncement' => 'Official announcement',
			'feed.userFallback' => 'User',
			'feed.collegeFallback' => 'College',
			'feed.showMore' => 'See more',
			'feed.showLess' => 'Show less',
			'feed.like' => 'Like',
			'feed.comment' => 'Comment',
			'feed.comments' => 'comments',
			'feed.commentCount' => ({required Object count}) => 'Comments: ${count}',
			'feed.shareUnavailable' => 'Sharing is not available yet',
			'feed.nonAuthorOptionsUnavailable' => 'Post options are not available for this post.',
			'feed.share' => 'Share',
			'feed.mediaUnavailable' => 'Media unavailable',
			'feed.openMedia' => 'Open media',
			'feed.deletePostTitle' => 'Delete post?',
			'feed.deletePostConfirmation' => 'Are you sure you want to delete this post?',
			'feed.commentsTitle' => 'Comments',
			'feed.noComments' => 'No comments yet',
			'feed.firstComment' => 'Be the first to comment.',
			'feed.addComment' => 'Add a comment',
			'feed.submitComment' => 'Send comment',
			'feed.shareThoughts' => 'Share an update with your university community…',
			'feed.roleRector' => 'Rector',
			'feed.roleDean' => 'Dean',
			'feed.roleProfessor' => 'Professor',
			'feed.roleTa' => 'Teaching assistant',
			'feed.roleStudent' => 'Student',
			'feed.postingAsAnnouncement' => 'Posting as an official announcement',
			'feed.publicAudience' => 'Public',
			'feed.asCollege' => 'As college',
			'feed.mention' => 'Mention',
			'feed.chooseCollege' => 'Choose a college',
			'feed.department' => 'Department',
			'feed.manualLinkHint' => 'Paste a link',
			'feed.contentHint' => 'Share an update with your university community…',
			'feed.addToPost' => 'Add to post',
			'feed.discardPostTitle' => 'Discard post?',
			'feed.discardPostMessage' => 'Your draft will be lost.',
			'feed.discardPostAction' => 'Discard',
			'feed.invalidPostLink' => 'Enter a valid http or https link.',
			'feed.postUploadFailed' => 'Could not upload media. Please try again.',
			'feed.filterPhotos' => 'Photos',
			'feed.filterVideos' => 'Videos',
			'feed.filterLinks' => 'Links',
			'feed.postMediaTooLarge' => 'Each attachment must be 15 MB or smaller.',
			'settings.title' => 'Settings',
			'settings.sections.account' => 'Account',
			'settings.sections.display' => 'Display',
			'settings.sections.notifications' => 'Notifications',
			'settings.sections.about' => 'About',
			'settings.tiles.edit_profile' => 'Edit Profile',
			'settings.tiles.change_password' => 'Change Password',
			'settings.tiles.dark_mode' => 'Dark Mode',
			'settings.tiles.language' => 'Language',
			'settings.tiles.ui_style' => 'UI Style',
			'settings.tiles.app_notifications' => 'App Notifications',
			'settings.tiles.test_notifications' => 'Test Notifications',
			'settings.tiles.about_app' => 'About App',
			'settings.tiles.privacy_policy' => 'Privacy Policy',
			'settings.tiles.logout' => 'Logout',
			'settings.messages.switching_theme' => 'Switching Theme...',
			'settings.messages.changing_language' => 'Changing Language...',
			'settings.messages.rebuilding_design' => 'Rebuilding Design System...',
			'settings.user' => 'User',
			'settings.about_app' => 'About App',
			'settings.university' => 'Horus University',
			'settings.horus_university' => 'Horus University - Egypt',
			'settings.developer' => 'Developer',
			'settings.platform' => 'Platform',
			'settings.backend' => 'Backend',
			'settings.horus_app_description' => 'Horus is the official university app for academic services and campus life.',
			'settings.change_password' => 'Change Password',
			'settings.please_fill_all_fields' => 'Please fill all fields',
			'settings.passwords_do_not_match' => 'Passwords do not match',
			'settings.password_changed_successfully' => 'Password changed successfully',
			'settings.enter_your_new_password' => 'Enter your new password below',
			'settings.new_password' => 'New Password',
			'settings.confirm_password' => 'Confirm Password',
			'settings.privacy_policy' => 'Privacy Policy',
			'settings.last_updated_february_2026' => 'Last updated: February 2026',
			'settings.edit_profile' => 'Edit Profile',
			'settings.save' => 'Save',
			'settings.full_name' => 'Full Name',
			'settings.email' => 'Email',
			'settings.phone' => 'Phone',
			'settings.bio' => 'Bio',
			'settings.role' => 'Role',
			'settings.update_your_info_and_contact_d' => 'Update your info and contact details',
			'settings.change_password_and_security_l' => 'Change password and security level',
			'settings.forgot_password' => 'Forgot Password',
			'settings.send_password_recovery_link_to' => 'Send password recovery link to your email',
			'settings.toggle_between_dark_and_light_' => 'Toggle between dark and light mode',
			'settings.current_glass_design' => 'Current: Glass Design',
			'settings.current_classic_design' => 'Current: Classic Design',
			'settings.switch_style' => 'Switch Style',
			'settings.control_the_types_of_incoming_' => 'Control the types of incoming notifications',
			'settings.send_a_test_notification' => 'Send a test notification',
			'settings.test_notification_successful' => 'Test notification sent successfully!',
			'settings.battery_saver_mode' => 'Battery Saver Mode',
			'settings.disable_complex_visual_effects' => 'Disable complex visual effects for better performance',
			'settings.help_support_center' => 'Help & Support Center',
			'settings.contact_us_to_resolve_any_issu' => 'Contact us to resolve any issue',
			'settings.version_details_and_developers' => 'Version details and developer info',
			'settings.terms_and_rules_for_data_usage' => 'Terms and rules for data usage',
			'settings.select_app_language' => 'Select App Language',
			'settings.deutsch' => 'Deutsch',
			'settings.dynamic_val' => 'Dynamic',
			'settings.kSwitch' => 'Switch',
			'settings.switch_label' => 'Switch',
			'colleges.details.dean' => 'Dean of College',
			'colleges.details.staff' => 'Academic Staff',
			'colleges.details.view_all' => 'View All',
			'colleges.details.departments' => 'Departments',
			'colleges.details.explore_majors' => 'Explore available majors',
			'colleges.details.majors' => 'Majors',
			'colleges.details.dean_title' => 'The Dean',
			'colleges.details.staff_member' => 'Staff Member',
			'colleges.details.vice_dean' => 'Vice Dean',
			'colleges.details.head_of_dept' => 'Head of Dept',
			'colleges.details.assoc_prof' => 'Assoc. Prof',
			'colleges.details.academic_statistics' => 'Academic Statistics',
			'colleges.details.students' => 'Students',
			'colleges.details.academic_staff' => 'Academic Staff',
			'colleges.details.teaching_assistants' => 'Teaching Assistants',
			'colleges.details.published_articles' => 'Published Articles',
			'colleges.applied_health_sciences' => 'Faculty of Applied Health Sciences',
			'colleges.business_administration' => 'Faculty of Business Administration',
			'colleges.dentistry' => 'Faculty of Dentistry',
			'colleges.engineering' => 'Faculty of Engineering',
			'colleges.fine_arts' => 'Faculty of Fine Arts',
			'colleges.human_medicine' => 'Faculty of Human Medicine',
			'colleges.linguistics' => 'Faculty of Linguistics & Translation',
			'colleges.pharmacy' => 'Faculty of Pharmacy',
			'colleges.physical_therapy' => 'Faculty of Physical Therapy',
			'colleges.ai' => 'Faculty of Artificial Intelligence',
			'colleges.departments.medical_laboratories_technology' => 'Medical Laboratories Technology',
			'colleges.departments.radiology_and_imaging_technology' => 'Radiology and Imaging Technology',
			'colleges.departments.respiratory_care_technology' => 'Respiratory Care Technology',
			'colleges.departments.dental_prosthetics_technology' => 'Dental Prosthetics Technology',
			'colleges.departments.health_administration_and_informatics_technology' => 'Health Administration and Informatics Technology',
			'colleges.departments.accounting' => 'Accounting',
			'colleges.departments.business_management' => 'Business Management',
			'colleges.departments.economics' => 'Economics',
			'colleges.departments.marketing' => 'Marketing',
			'colleges.departments.accounting_program_english' => 'Accounting Program (English)',
			'colleges.departments.business_administration_program_english' => 'Business Administration Program (English)',
			'colleges.departments.basic_sciences_in_dentistry' => 'Basic Sciences in Dentistry',
			'colleges.departments.basic_medical_and_clinical_sciences' => 'Basic Medical and Clinical Sciences',
			'colleges.departments.oral_and_maxillofacial_surgery' => 'Oral and Maxillofacial Surgery',
			'colleges.departments.orthodontics_and_pediatric_dentistry' => 'Orthodontics and Pediatric Dentistry',
			'colleges.departments.periodontics_and_oral_medicine' => 'Periodontics and Oral Medicine',
			'colleges.departments.prosthodontics' => 'Prosthodontics',
			'colleges.departments.conservative_dentistry_and_endodontics' => 'Conservative Dentistry and Endodontics',
			'colleges.departments.architectural_engineering' => 'Architectural Engineering',
			'colleges.departments.basic_sciences' => 'Basic Sciences',
			'colleges.departments.civil_engineering' => 'Civil Engineering',
			'colleges.departments.mechanical_engineering' => 'Mechanical Engineering',
			'colleges.departments.electrical_engineering' => 'Electrical Engineering',
			'colleges.departments.artificial_intelligence_engineering' => 'Artificial Intelligence Engineering',
			'colleges.departments.interior_design_and_architecture' => 'Interior Design and Architecture',
			'colleges.departments.furniture_design_and_production_technology' => 'Furniture Design and Production Technology',
			'colleges.departments.graphics_and_digital_arts' => 'Graphics and Digital Arts',
			'colleges.departments.animation_and_multimedia' => 'Animation and Multimedia',
			'colleges.departments.medical_education' => 'Medical Education',
			'colleges.departments.histology_and_cell_biology' => 'Histology and Cell Biology',
			'colleges.departments.clinical_pharmacy' => 'Clinical Pharmacy',
			'colleges.departments.human_anatomy_and_embryology' => 'Human Anatomy and Embryology',
			'colleges.departments.medical_physiology' => 'Medical Physiology',
			'colleges.departments.medical_microbiology_and_immunology' => 'Medical Microbiology and Immunology',
			'colleges.departments.forensic_medicine_and_toxicology' => 'Forensic Medicine and Toxicology',
			'colleges.departments.community_medicine_and_public_health' => 'Community Medicine and Public Health',
			'colleges.departments.biochemistry' => 'Biochemistry',
			'colleges.departments.pathology' => 'Pathology',
			'colleges.departments.english_language_program' => 'English Language Program',
			'colleges.departments.german_language_program' => 'German Language Program',
			'colleges.departments.chinese_language_program' => 'Chinese Language Program',
			'colleges.departments.french_department' => 'French Department',
			'colleges.departments.translation_department' => 'Translation Department',
			'colleges.departments.pharmaceutical_chemistry' => 'Pharmaceutical Chemistry',
			'colleges.departments.pharmacology_and_biochemistry' => 'Pharmacology and Biochemistry',
			'colleges.departments.pharmacognosy' => 'Pharmacognosy',
			'colleges.departments.microbiology_and_immunology' => 'Microbiology and Immunology',
			'colleges.departments.pharmaceutical_technology' => 'Pharmaceutical Technology',
			'colleges.departments.pharmacy_practice' => 'Pharmacy Practice',
			'colleges.departments.basic_sciences_pt' => 'Basic Sciences',
			'colleges.departments.biomechanics' => 'Biomechanics',
			'colleges.departments.pt_internal_medicine_and_geriatrics' => 'PT for Internal Medicine and Geriatrics',
			'colleges.departments.pt_womens_health' => 'PT for Women\'s Health',
			'colleges.departments.pt_surgery_and_integumentary' => 'PT for Surgery and Integumentary',
			'colleges.departments.pt_orthopedics' => 'PT for Orthopedics',
			'colleges.departments.pt_neurology' => 'PT for Neurology',
			'colleges.departments.pt_pediatrics' => 'PT for Pediatrics',
			'colleges.departments.artificial_biomedical_computing' => 'Artificial Biomedical Computing',
			'colleges.departments.artificial_cybersecurity' => 'Cyber Security',
			'colleges.departments.ai_and_data_science' => 'AI and Data Science',
			'colleges.departments.ai_for_robotics' => 'AI for Robotics',
			'colleges.departments.smart_systems' => 'Smart Systems',
			'transcript.title' => 'Academic Transcript',
			'transcript.overview.gpa' => 'Cumulative GPA',
			'transcript.overview.credits' => 'Earned Credits',
			'transcript.overview.standing' => 'Standing',
			'transcript.overview.active' => 'Good Standing',
			'transcript.semester.fall' => 'Fall Semester',
			'transcript.semester.spring' => 'Spring Semester',
			'transcript.semester.summer' => 'Summer Session',
			'transcript.course.grade' => 'Grade',
			'transcript.course.credits' => 'Credits',
			'transcript.course.status.completed' => 'Completed',
			'transcript.course.status.transferred' => 'Transferred',
			'academic_progress.title' => 'Academic Progress',
			'academic_progress.completion' => 'Degree Completion',
			'academic_progress.total_credits' => 'Total Credits',
			'academic_progress.categories.university_name' => 'Horus University',
			'academic_progress.categories.faculty' => 'Faculty Requirements',
			'academic_progress.categories.major' => 'Major Requirements',
			'academic_progress.categories.electives' => 'Electives',
			'academic_progress.categories.university' => 'University Requirements',
			'academic_progress.status.completed' => 'Completed',
			'academic_progress.status.in_progress' => 'In Progress',
			'academic_progress.status.remaining' => 'Remaining',
			'academic_progress.status.requirement_met' => 'Requirement Met',
			'grades.title' => 'Semester Grades',
			'grades.summary' => 'Grade Summary',
			'grades.cumulative_gpa' => 'Cumulative GPA',
			'grades.gpa' => 'Semester GPA',
			'grades.credits' => 'Credits',
			'grades.grade_point' => 'Grade Point',
			'grades.letter_grade' => 'Letter Grade',
			'subject_results.title' => 'Subject Results',
			'subject_results.midterm' => 'Midterm',
			'subject_results.kFinal' => 'Final Exam',
			'subject_results.practical' => 'Practical/Lab',
			'subject_results.activities' => 'Semester Activities',
			'subject_results.total' => 'Total Score',
			'action_plan.title' => 'Degree Action Plan',
			'action_plan.roadmap' => 'Course Roadmap',
			'action_plan.year_1' => 'Freshman Year',
			'action_plan.year_2' => 'Sophomore Year',
			'action_plan.year_3' => 'Junior Year',
			'action_plan.year_4' => 'Senior Year',
			'action_plan.status.planned' => 'Planned',
			'action_plan.status.enrolled' => 'Enrolled',
			'action_plan.status.passed' => 'Passed',
			'action_plan.status.failed' => 'Failed',
			'action_plan.status.withdrawn' => 'Withdrawn',
			'action_plan.status.unknown' => 'Status unavailable',
			'courses.title' => 'My Courses',
			'courses.no_courses_available' => 'No courses are available yet.',
			'courses.enrolled' => 'Enrolled',
			'courses.available' => 'Available',
			'courses.instructor' => 'Instructor',
			'courses.schedule' => 'Schedule',
			'course_workspace.course_day' => 'Course day',
			'course_workspace.scheduled_session' => 'Scheduled session',
			'course_workspace.choose_session' => 'Choose a scheduled session',
			'course_workspace.message_session_professor' => 'Message session professor',
			_ => null,
		} ?? switch (path) {
			'course_workspace.no_sessions' => 'You have no assigned sessions on this date.',
			'course_workspace.session_time_zone' => 'Times shown in Cairo local time.',
			'course_workspace.session_not_started' => 'Attendance opens when the session starts.',
			'course_workspace.overview' => 'Overview',
			'course_workspace.posts' => 'Posts & announcements',
			'course_workspace.materials' => 'Course materials',
			'course_workspace.assignments' => 'Assignments',
			'course_workspace.attendance' => 'Attendance',
			'course_workspace.grades' => 'Grades',
			'course_workspace.schedule' => 'Course schedule',
			'course_workspace.exams' => 'Course exams',
			'course_workspace.people' => 'People',
			'course_workspace.groups' => 'Groups & sections',
			'course_workspace.not_available' => 'This course area is not available in the current release.',
			'course_workspace.access_denied' => 'This course is unavailable or you do not have access.',
			'course_workspace.no_announcements' => 'There are no course announcements yet.',
			'course_workspace.no_materials' => 'There are no course materials yet.',
			'course_workspace.no_schedule' => 'No course meetings are scheduled for the current semester.',
			'course_workspace.no_exams' => 'No course exams are scheduled for the current semester.',
			'course_workspace.upload_material' => 'Upload material',
			'course_workspace.draft_folders' => 'Draft folders',
			'course_workspace.new_folder' => 'New folder',
			'course_workspace.material_audience' => 'Audience',
			'course_workspace.material_audience_course' => 'All enrolled students',
			'course_workspace.material_choose_section' => 'Choose a section',
			'course_workspace.material_choose_group' => 'Choose a group',
			'course_workspace.material_choose_student' => 'Choose a student',
			'course_workspace.material_recipient_search' => 'Search eligible recipients',
			'course_workspace.material_clear_recipient' => 'Clear the selected recipient',
			'course_workspace.material_selected_recipients' => ({required Object count}) => 'Selected recipients (${count})',
			'course_workspace.material_no_matching_recipients' => 'No eligible recipients found',
			'course_workspace.material_inherited_audience' => 'This folder inherits the audience of its parent.',
			'course_workspace.material_restore_file' => 'Restore file',
			'course_workspace.material_replace_file' => 'Replace file',
			'course_workspace.material_version_history' => 'Version history',
			'course_workspace.material_file_details' => 'File details',
			'course_workspace.material_file_available' => 'Available since',
			'course_workspace.material_file_modified' => 'Last modified',
			'course_workspace.material_file_scope_section' => 'Course section',
			'course_workspace.material_file_scope_group' => 'Registration group',
			'course_workspace.material_file_scope_student' => 'Selected students',
			'course_workspace.material_file_scope_private' => 'Private to the uploader',
			'course_workspace.material_no_previous_versions' => 'There are no previous versions of this file.',
			'course_workspace.material_replace_help' => 'Choose a file in the same format. The previous version moves to the archive after verification.',
			'course_workspace.material_replace_same_format' => 'Choose a replacement in the same format.',
			'course_workspace.material_replace_video_pending' => 'Resume or discard the other video transfer in this folder before choosing a replacement.',
			'course_workspace.material_restore_folder' => 'Restore folder',
			'course_workspace.material_delete_notice' => 'Delete this file from course materials and the archive?',
			'course_workspace.material_assign_audience' => 'Assign audience',
			'course_workspace.material_find_folders' => 'Find material folders',
			'course_workspace.material_show_folder_grid' => 'Show folders as a grid',
			'course_workspace.material_show_folder_list' => 'Show folders as a list',
			'course_workspace.material_find_content' => 'Find files and folders',
			'course_workspace.material_sort' => 'Sort materials',
			'course_workspace.material_filter' => 'Filter by file type',
			'course_workspace.material_filter_all' => 'All file types',
			'course_workspace.material_filter_image' => 'Images',
			'course_workspace.material_filter_video' => 'Videos',
			'course_workspace.material_filter_document' => 'Documents',
			'course_workspace.material_search_empty' => 'No matching materials',
			'course_workspace.material_legacy_audience_note' => 'Choose who may read the verified files in this folder and its subfolders. Until you assign an audience, the folder remains private.',
			'course_workspace.folder_name' => 'Folder name',
			'course_workspace.no_draft_folders' => 'No draft folders here.',
			'course_workspace.draft_files' => 'Draft files',
			'course_workspace.no_draft_files' => 'No files in this folder.',
			'course_workspace.rename_draft' => 'Rename',
			'course_workspace.draft_move' => 'Move',
			'course_workspace.draft_move_destination' => 'Choose a destination',
			'course_workspace.draft_move_here' => 'Move here',
			'course_workspace.draft_copy' => 'Copy',
			'course_workspace.draft_copy_here' => 'Copy here',
			'course_workspace.draft_copy_folder' => 'Copy folder',
			'course_workspace.draft_archive' => 'Archive',
			'course_workspace.draft_select_items' => 'Select items',
			'course_workspace.draft_cancel_selection' => 'Cancel selection',
			'course_workspace.draft_show_archive' => 'Show archive',
			'course_workspace.draft_show_active' => 'Show active items',
			'course_workspace.draft_archive_selected' => 'Archive selected',
			'course_workspace.draft_restore_selected' => 'Restore selected',
			'course_workspace.draft_archive_empty' => 'No archived items here.',
			'course_workspace.draft_folder_copy_into_source' => 'Choose a destination outside this folder.',
			'course_workspace.draft_folder_copy_limit' => 'Copy at most 200 folders and 1,000 files at a time. Choose a smaller folder.',
			'course_workspace.draft_move_cycle' => 'A folder cannot be moved into itself or one of its subfolders.',
			'course_workspace.upload_draft_video' => 'Upload draft video',
			'course_workspace.choose_draft_video' => 'Choose an MP4 video',
			'course_workspace.draft_video_size_error' => 'Choose a video no larger than 50 MiB.',
			'course_workspace.draft_video_format_error' => 'Choose a valid MP4 video encoded with H.264.',
			'course_workspace.draft_video_discard' => 'Discard upload',
			'course_workspace.draft_video_discard_confirm' => 'Permanently discard this pending video upload?',
			'course_workspace.draft_video_pause' => 'Pause upload',
			'course_workspace.draft_video_resume' => 'Resume upload',
			'course_workspace.draft_video_reselect' => 'Choose the original MP4 again',
			'course_workspace.draft_video_source_changed' => 'This file differs from the original video. Choose the original file to resume.',
			'course_workspace.draft_video_verifying' => 'Verifying the video…',
			'course_workspace.draft_search_files' => 'Find draft files',
			'course_workspace.draft_close_search' => 'Close search and sort',
			'course_workspace.draft_clear_search' => 'Clear search',
			'course_workspace.draft_sort_files' => 'Sort draft items',
			'course_workspace.draft_sort_recent' => 'Most recent',
			'course_workspace.draft_sort_title' => 'Title',
			'course_workspace.draft_search_empty' => 'No matching draft files',
			'course_workspace.draft_sort_type' => 'File type',
			'course_workspace.draft_sort_size' => 'File size',
			'course_workspace.draft_sort_modified' => 'Modification date',
			'course_workspace.draft_sort_created' => 'Creation date',
			'course_workspace.draft_folder_search_empty' => 'No matching draft folders',
			'course_workspace.draft_search_folders' => 'Find draft folders',
			'course_workspace.upload_draft_pdf' => 'Upload draft PDF',
			'course_workspace.upload_draft_text' => 'Upload text document',
			'course_workspace.choose_draft_text' => 'Choose TXT, CSV or Markdown',
			'course_workspace.material_batch_upload' => 'Upload multiple files',
			'course_workspace.material_batch_choose' => 'Choose images, PDFs, and text documents',
			'course_workspace.material_batch_unsupported' => 'This file type is unavailable for batch upload.',
			'course_workspace.material_batch_uploaded' => 'Uploaded',
			'course_workspace.material_batch_queued' => 'Queued',
			'course_workspace.material_batch_stop' => 'Stop after current file',
			'course_workspace.material_batch_continue' => 'Continue remaining files',
			'course_workspace.draft_text_format_error' => 'Choose a valid UTF-8 TXT, CSV or Markdown document.',
			'course_workspace.draft_text_size_error' => 'Text documents must be no larger than 512 KB.',
			'course_workspace.preview_draft_text' => 'Preview text document',
			'course_workspace.draft_text_preview_truncated' => 'Showing the beginning of this document. Download it to read the rest.',
			'course_workspace.draft_text_preview_empty' => 'There is no visible text in this preview.',
			'course_workspace.choose_draft_pdf' => 'Choose a PDF',
			'course_workspace.draft_pdf_size_error' => 'Select a nonempty PDF of at most 5 MB.',
			'course_workspace.draft_pdf_format_error' => 'Choose a valid PDF document.',
			'course_workspace.upload_draft_image' => 'Upload draft image',
			'course_workspace.choose_draft_image' => 'Choose PNG, JPEG or still WebP',
			'course_workspace.draft_image_size_error' => 'Select a nonempty image of at most 5 MB.',
			'course_workspace.draft_image_format_error' => 'Select a valid PNG, JPEG or still WebP image.',
			'course_workspace.folder_save_failed' => 'Unable to create the folder. Check the name and try again.',
			'course_workspace.legacy_scope_notice' => 'These existing management views use your teaching profile scope; they do not filter records to this course yet.',
			'course_workspace.course_enrollment_count' => ({required Object count}) => 'Enrolled students in this course (${count})',
			'course_workspace.registered_section' => 'My registered group and section',
			'course_workspace.exam_midterm' => 'Midterm',
			'course_workspace.exam_final' => 'Final exam',
			'course_workspace.exam_quiz' => 'Quiz',
			'course_workspace.exam_makeup' => 'Make-up exam',
			'course_workspace.exam_unknown' => 'Exam',
			'course_workspace.no_courses' => 'No courses are available for your account yet.',
			'course_workspace.s2_grades.intro' => 'Teaching staff grade entry for this course and term. Student results remain unavailable until a later S2 phase.',
			'course_workspace.s2_grades.not_configured' => 'A grading context has not been set up for this course in the current term.',
			'course_workspace.s2_grades.permission_denied' => 'You do not have permission to access this grading context.',
			'course_workspace.s2_grades.load_error' => 'Grades could not be loaded. Try again.',
			'course_workspace.s2_grades.draft' => 'Draft',
			'course_workspace.s2_grades.submitted' => 'Submitted — editing is locked',
			'course_workspace.s2_grades.returned' => 'Returned — editing is available',
			'course_workspace.s2_grades.published' => 'Published — editing is locked',
			'course_workspace.s2_grades.structure' => 'Grade structure',
			'course_workspace.s2_grades.component' => 'Component',
			'course_workspace.s2_grades.maximum' => 'Maximum mark',
			'course_workspace.s2_grades.kind' => 'Component type',
			'course_workspace.s2_grades.standard' => 'Standard',
			'course_workspace.s2_grades.final_exam' => 'Final exam',
			'course_workspace.s2_grades.add_component' => 'Add component',
			'course_workspace.s2_grades.update_component' => 'Save component',
			'course_workspace.s2_grades.delete_component' => 'Delete component',
			'course_workspace.s2_grades.component_en' => 'Component name (English)',
			'course_workspace.s2_grades.component_ar' => 'Component name (Arabic)',
			'course_workspace.s2_grades.component_key' => 'Component key',
			'course_workspace.s2_grades.order' => 'Display order',
			'course_workspace.s2_grades.total' => 'Structure total',
			'course_workspace.s2_grades.student_marks' => 'Student marks',
			'course_workspace.s2_grades.not_entered' => 'Not entered',
			'course_workspace.s2_grades.absent' => 'Absent from final exam',
			'course_workspace.s2_grades.clear_absence' => 'Clear absence',
			'course_workspace.s2_grades.save_marks' => 'Save marks',
			'course_workspace.s2_grades.submit' => 'Submit for academic review',
			'course_workspace.s2_grades.resubmit' => 'Resubmit for academic review',
			'course_workspace.s2_grades.submit_confirm' => 'Submit all grades for this course and term? Teaching edits will lock after submission.',
			'course_workspace.s2_grades.cancel' => 'Cancel',
			'course_workspace.s2_grades.confirm' => 'Confirm submission',
			'course_workspace.s2_grades.incomplete' => 'Incomplete — every component mark is required, or record an authorized final exam absence.',
			'course_workspace.s2_grades.ready' => 'Complete',
			'course_workspace.s2_grades.invalid' => 'Invalid',
			'course_workspace.s2_grades.no_students' => 'No approved student attempts are available for this course and term.',
			'course_workspace.s2_grades.student' => 'Student',
			'course_workspace.s2_grades.marks_saved' => 'Marks saved by the server.',
			'course_workspace.s2_grades.structure_saved' => 'Grade structure saved.',
			'course_workspace.s2_grades.submitted_ok' => 'Grades submitted. Teaching edits are now locked.',
			'course_workspace.s2_grades.invalid_precision' => 'Only up to two decimal places are allowed.',
			'course_workspace.s2_grades.invalid_number' => 'Enter a valid non-negative mark within the component maximum.',
			'course_workspace.s2_grades.server_error' => 'The change could not be saved. Review access and values, then reload.',
			'course_workspace.s2_grades.reload' => 'Reload',
			'course_workspace.s2_grades.preview' => 'Server preview',
			'course_workspace.s2_grades.status' => 'Validation state',
			'course_workspace.s2_grades.gpa_preview_notice' => 'This is a draft teaching preview, not a published student result.',
			'course_workspace.s2_grades.locked' => 'This grading context is read-only.',
			'course_workspace.s2_grades.no_context' => 'Grades are not configured yet for this course and term.',
			'course_workspace.s2_grades.select_student' => 'Choose a student',
			'course_workspace.s2_grades.student_total' => 'Numeric total',
			'course_workspace.s2_grades.abs_status' => 'Final exam absence recorded',
			'course_workspace.s2_grades.future_student' => 'Published student grades will be available in a later S2 phase.',
			'course_workspace.s2_grades.manage_structure' => 'Edit structure',
			'course_workspace.s2_grades.enter_marks' => 'Mark entry',
			'course_workspace.s2_grades.save' => 'Save',
			'course_workspace.s2_grades.edit' => 'Edit',
			'course_workspace.s2_grades.remove' => 'Remove',
			'course_workspace.s2_grades.not_classified' => 'A later S2 decision is required before this score can be classified.',
			'course_workspace.s2_grades.batch_too_large' => 'Save at most 500 changed marks at a time.',
			'course_workspace.s2_grades.manage_ta_access' => 'Manage TA access',
			'course_workspace.s2_grades.no_assigned_tas' => 'No teaching assistants are assigned to this course and term.',
			'course_workspace.s2_grades.ta_access_saved' => 'TA component access updated.',
			'course_workspace.open_material' => 'Open file',
			'course_workspace.preview_image' => 'Preview image',
			'course_workspace.preview_pdf' => 'Preview PDF',
			'course_workspace.pdf_preview_error' => 'The PDF could not be opened.',
			'course_workspace.pdf_go_to_page' => 'Go to page',
			'course_workspace.pdf_search' => 'Search in PDF',
			'course_workspace.pdf_page_count' => ({required Object current, required Object total}) => 'Page ${current} of ${total}',
			'course_workspace.pdf_zoom_in' => 'Zoom in',
			'course_workspace.pdf_zoom_out' => 'Zoom out',
			'course_workspace.pdf_fit_page' => 'Fit to page',
			'course_workspace.pdf_fit_width' => 'Fit to width',
			'course_workspace.pdf_no_match' => 'No matches in this PDF.',
			'course_workspace.pdf_invalid_input' => 'Enter a valid value.',
			'course_workspace.preview_video' => 'Preview video',
			'course_workspace.video_volume' => 'Video volume',
			'course_workspace.video_exit_fullscreen' => 'Exit full screen',
			'course_workspace.download_material' => 'Download file',
			'course_workspace.file_action_failed' => 'Unable to open or download this file. Please try again.',
			'schedule.title' => 'Weekly Schedule',
			'schedule.daily_title' => 'Daily Schedule',
			'schedule.no_lectures' => 'No lectures today',
			'schedule.full_week' => 'Full week',
			'schedule.day_cards' => 'Day cards',
			'schedule.empty_day' => 'No lectures or sections',
			'schedule.time' => 'Time',
			'schedule.room' => 'Room',
			'schedule.monday' => 'Monday',
			'schedule.tuesday' => 'Tuesday',
			'schedule.wednesday' => 'Wednesday',
			'schedule.thursday' => 'Thursday',
			'schedule.friday' => 'Friday',
			'schedule.saturday' => 'Saturday',
			'schedule.sunday' => 'Sunday',
			'schedule.instructor' => 'Instructor',
			'schedule.doctor' => 'Dr.',
			'schedule.supervision' => 'Supervision',
			'schedule.type_lecture' => 'Lecture',
			'schedule.type_section' => 'Section',
			'schedule.status_active' => 'Upcoming',
			'schedule.status_started' => 'Now',
			'schedule.status_cancelled' => 'Cancelled',
			'schedule.status_online' => 'Online',
			'schedule.status_substitute' => 'Substitute',
			'schedule.morning' => 'Morning',
			'schedule.afternoon' => 'Afternoon',
			'schedule.evening' => 'Evening',
			'schedule.all_periods' => 'All Periods',
			'schedule.floor' => 'Floor',
			'schedule.direction' => 'Direction',
			'schedule.east' => 'East',
			'schedule.west' => 'West',
			'schedule.south' => 'South',
			'schedule.north' => 'North',
			'schedule.service_unavailable' => 'The timetable service needs an update. Contact university support if retry does not resolve the problem.',
			'schedule.upcoming_exam' => 'Next exam',
			'exam_schedule.title' => 'Exam Schedule',
			'exam_schedule.date' => 'Date',
			'exam_schedule.duration' => 'Duration',
			'exam_schedule.seat' => 'Seat Number',
			'attendance.title' => 'Attendance Statistics',
			'attendance.page_scope' => 'Statistics for this page',
			'attendance.present' => 'Present',
			'attendance.absent' => 'Absent',
			'attendance.late' => 'Late',
			'attendance.ratio' => 'Attendance Ratio',
			'attendance.subjects.ai' => 'Artificial Intelligence',
			'attendance.subjects.machine_learning' => 'Machine Learning',
			'attendance.subjects.ethics' => 'Ethics in IT',
			'attendance.subjects.calculus' => 'Advanced Calculus',
			'attendance.excused' => 'Excused',
			'attendance.unknown' => 'Unavailable',
			'registration.title' => 'Course Registration',
			'registration.submit' => 'Submit Registration',
			'registration.enrolled_credits' => 'Enrolled Credits',
			'registration.step1_title' => 'Step 1: Choose Main Group',
			'registration.step1_subtitle' => 'Select the main group you wish to register for this semester.',
			'registration.group_label' => ({required Object group}) => 'Group ${group}',
			'registration.main_cohort' => 'Main cohort registration',
			'registration.step2_title' => 'Step 2: Choose Sub-section',
			'registration.step2_subtitle' => ({required Object group}) => 'Selected Group: ${group}. Now select your practical sub-section.',
			'registration.section_label' => ({required Object section}) => 'Section ${section}',
			'registration.labs_sessions' => 'Labs and practical sessions',
			'registration.step3_title' => 'Step 3: Confirm Registration',
			'registration.review' => 'Review Selections',
			'registration.semester' => 'Semester',
			'registration.group' => 'Group',
			'registration.section' => 'Section',
			'registration.auto_registered' => 'Courses to be automatically registered:',
			'registration.credits_count' => ({required Object credits}) => '${credits} CR',
			'registration.confirm_final' => 'Confirm Final Registration',
			'registration.already_registered_title' => 'Already Registered!',
			'registration.success_message' => ({required Object group, required Object section}) => 'You have successfully registered for this semester.\nGroup: ${group} | Section: ${section}',
			'registration.back_home' => 'Back to Home',
			'registration.registration_success' => 'Registration Successful!',
			'registration.error_loading' => ({required Object error}) => 'Error: ${error}\n\nTap to retry',
			'payment.title' => 'Tuition Payment',
			'payment.outstanding' => 'Outstanding Balance',
			'payment.pay_now' => 'Pay Now',
			'payment.methods' => 'Payment Methods',
			'payment.university_guaranteed' => 'University Guaranteed Methods',
			'payment.credit_debit' => 'Credit / Debit Card',
			'payment.fawry' => 'Fawry / E-Payment',
			'payment.bank_transfer' => 'Bank Transfer',
			'payment.currency' => ({required Object amount}) => '${amount} EGP',
			'invoices.title' => 'Financial Invoices',
			'invoices.history' => 'Payment History',
			'invoices.unpaid' => 'Unpaid',
			'invoices.paid' => 'Paid',
			'invoices.id' => 'Invoice ID',
			'invoices.date' => 'Date',
			'invoices.amount' => 'Amount',
			'invoices.status' => 'Status',
			'notifications.title' => 'Notifications',
			'notifications.empty' => 'No new notifications',
			'support.title' => 'Support & Help',
			'support.contact_us' => 'Contact Us',
			'security.title' => 'Security',
			'security.biometrics' => 'Biometrics',
			'security.sessions' => 'Active Sessions',
			'tutorials.title' => 'Tutorials & Guides',
			'forums.title' => 'Forums',
			'forums.no_forums' => 'No forums are available.',
			'staff_ratings.experience_prompt' => ({required Object name}) => 'How was your experience with ${name}?',
			'staff_ratings.general_performance' => 'General Performance',
			'staff_ratings.general_performance_help' => 'Teaching style, communication, and availability.',
			'staff_ratings.curriculum_quality' => 'Curriculum Quality',
			'staff_ratings.curriculum_quality_help' => 'Material updates, relevance, and structure.',
			'staff_ratings.optional_comments' => 'Optional Comments',
			'staff_ratings.comment_hint' => 'Share more details...',
			'staff_ratings.rating_value' => ({required Object rating}) => '${rating} out of 5',
			'professor.welcome_back_name' => ({required Object name}) => 'Welcome back, ${name}',
			'professor.active_tas_count' => ({required Object count}) => '${count} Active TAs',
			'professor.total_students_count' => ({required Object count}) => '${count} Total Students',
			'professor.uploaded_files_count' => ({required Object count}) => '${count} Uploaded Files',
			'professor.weekly_slots_count' => ({required Object count}) => '${count} Weekly Slots',
			'professor.announcement_to' => ({required Object count}) => 'Announce to ${count}',
			'professor.preparing_announcement' => 'Preparing Announcement...',
			'professor.no_groups' => 'No Groups Available',
			'professor.select_all' => 'Select All',
			'professor.deselect_all' => 'Deselect All',
			'professor.selected_count' => ({required Object count}) => '${count} Selected',
			'professor.action_clicked' => ({required Object action}) => 'Clicked: ${action}',
			'professor.activating' => ({required Object target}) => 'Activating: ${target}',
			'professor.add_new_ta' => 'Add New TA',
			'professor.no_available_tas' => 'No available TAs',
			'professor.no_active_tas' => 'No Active TAs',
			'professor.added' => ({required Object name}) => 'Added: ${name}',
			'professor.removed' => ({required Object name}) => 'Removed: ${name}',
			'professor.add' => 'Add',
			'professor.urgent' => 'Urgent',
			'professor.upload' => 'Upload',
			'professor.message' => 'Message',
			'professor.downloading' => 'Downloading...',
			'professor.walk_in' => 'Walk-in',
			'professor.joined' => ({required Object name}) => 'Joined: ${name}',
			'professor.join' => 'Join',
			'professor.stats.groups' => 'Groups',
			'professor.stats.students' => 'Total Students',
			'professor.stats.tas' => 'Teaching Assistants',
			'professor.stats.rating' => 'Rating',
			'professor.stats.shared_files' => 'Shared Files',
			'professor.stats.office_hours' => 'Office Hours',
			'professor.quick_actions.urgent' => 'Urgent',
			'professor.quick_actions.upload' => 'Upload',
			'professor.quick_actions.message' => 'Message',
			'professor.quick_actions.action_clicked' => 'Clicked',
			'professor.profile.urgent_announcements' => 'Urgent Announcements',
			'professor.profile.teaching_assistants' => 'Teaching Assistants',
			'professor.profile.shared_resources' => 'Shared Resources',
			'professor.profile.office_hours' => 'Office Hours',
			'roles.categories.academic_leadership' => 'Academic Leadership',
			'roles.categories.teaching_staff' => 'Teaching Staff',
			'roles.categories.student_affairs' => 'Student Affairs',
			'roles.categories.student_roles' => 'Student Roles',
			'roles.categories.facilities_security' => 'Facilities & Security',
			'roles.categories.external_roles' => 'External Roles',
			'roles.names.rector' => 'Rector / President',
			'roles.names.dean' => 'Dean',
			'roles.names.department_head' => 'Department Head',
			'roles.names.academic_coordinator' => 'Academic Coordinator',
			'roles.names.professor' => 'Professor / Instructor',
			'roles.names.lecturer' => 'Lecturer',
			'roles.names.teaching_assistant' => 'Teaching Assistant',
			'roles.names.registrar_officer' => 'Registrar Officer',
			'roles.names.academic_advisor' => 'Academic Advisor',
			'roles.names.librarian' => 'Librarian',
			'roles.names.freshman' => 'Freshman',
			'roles.names.regular_student' => 'Regular Student',
			'roles.names.student' => 'Student',
			'roles.names.class_representative' => 'Class Representative',
			'roles.names.alumni' => 'Alumni',
			'roles.names.dorm_supervisor' => 'Dorm Supervisor',
			'roles.names.security_officer' => 'Security Officer',
			'roles.names.guest' => 'Guest',
			'roles.names.parent' => 'Parent / Guardian',
			'roles.names.recruiter' => 'Recruiter',
			'roles.names.assistant_hod' => 'Assistant Head of Department',
			'roles.descriptions.rector' => 'University president with full academic oversight',
			'roles.descriptions.dean' => 'Head of a college/faculty',
			'roles.descriptions.department_head' => 'Head of an academic department',
			'roles.descriptions.academic_coordinator' => 'Coordinates academic programs and scheduling',
			'roles.descriptions.professor' => 'Faculty member who teaches and manages courses',
			'roles.descriptions.lecturer' => 'Teaches courses without full professor privileges',
			'roles.descriptions.teaching_assistant' => 'Assists professors with grading, labs, and tutorials',
			'roles.descriptions.registrar_officer' => 'Manages student enrollment and registration',
			'roles.descriptions.academic_advisor' => 'Guides students through academic planning',
			'roles.descriptions.librarian' => 'Manages library resources and materials',
			'roles.descriptions.freshman' => 'First-year student with limited system access',
			'roles.descriptions.regular_student' => 'Full student with all standard academic privileges',
			'roles.descriptions.student' => 'General student role',
			'roles.descriptions.class_representative' => 'Student leader who represents the class body',
			'roles.descriptions.alumni' => 'Graduated student with limited access',
			'roles.descriptions.dorm_supervisor' => 'Manages student dormitory operations',
			'roles.descriptions.security_officer' => 'Campus security and access control',
			'roles.descriptions.guest' => 'Temporary visitor with minimal access',
			'roles.descriptions.parent' => 'Can view linked student progress and grades',
			'roles.descriptions.recruiter' => 'External recruitment organization',
			'roles.descriptions.assistant_hod' => 'Assists the head of an academic department',
			'academic.academic_progress' => 'Academic Progress',
			'academic.university_requirements' => 'University Requirements',
			'academic.faculty_requirements' => 'Faculty Requirements',
			'academic.major_requirements' => 'Major Requirements',
			'academic.electives' => 'Electives',
			'academic.completed' => 'Completed',
			'academic.remaining' => 'Remaining',
			'academic.grades_title' => 'Grades',
			'academic.courses_title' => 'My Courses',
			'academic.action_plan_title' => 'Degree Action Plan',
			'academic.subject_results_title' => 'Subject Results',
			'academic.attendance_title' => 'Attendance',
			'academic.schedule_title' => 'Schedule',
			'academic.schedule_builder' => 'Timetable editor',
			'academic.exam_schedule_title' => 'Exam Schedule',
			'academic.all_students' => 'All Students',
			'academic.groups' => 'Groups',
			'academic.tas' => 'Teaching Assistants',
			'academic.no_groups' => 'No Groups',
			'academic.office_hours' => 'Office Hours',
			'academic.chat' => 'Chat',
			'academic.courses' => 'Courses',
			'academic.assignments' => 'Assignments',
			'academic.feedback' => 'Feedback',
			'academic.view_all' => 'View All',
			'academic.active' => 'Active',
			'academic.inactive' => 'Inactive',
			'academic.add_ta' => 'Add TA',
			'academic.remove_ta' => 'Remove TA',
			'academic.send_message' => 'Send Message',
			'academic.urgent_announcement' => 'Urgent Announcement',
			'academic.upload_file' => 'Upload File',
			'academic.section' => 'Section',
			'academic.group_label' => 'Group',
			'academic.all' => 'All',
			'academic.manage_groups' => 'Manage Groups',
			'academic.manage_tas' => 'Teaching assistant assignments',
			'academic.profile' => 'Profile',
			'academic.semester_grades' => 'Semester Grades',
			'academic.grade_summary' => 'Grade Summary',
			'academic.gpa' => 'GPA',
			'academic.credits' => 'Credits',
			'academic.midterm' => 'Midterm',
			'academic.kFinal' => 'Final Exam',
			'academic.practical' => 'Practical',
			'academic.total' => 'Total',
			'academic.year_1' => 'Year 1',
			'academic.year_2' => 'Year 2',
			'academic.year_3' => 'Year 3',
			'academic.year_4' => 'Year 4',
			'academic.enrolled' => 'Enrolled',
			'academic.available' => 'Available',
			'academic.instructor' => 'Instructor',
			'academic.schedule_info' => 'Schedule',
			'academic.time' => 'Time',
			'academic.room' => 'Room',
			'academic.duration' => 'Duration',
			'academic.seat' => 'Seat',
			'academic.exam_date' => 'Exam Date',
			'academic.present' => 'Present',
			'academic.absent' => 'Absent',
			'academic.late' => 'Late',
			'academic.ratio' => 'Ratio',
			'academic.loading' => 'Loading...',
			'academic.error' => 'Error',
			'academic.retry' => 'Retry',
			'academic.no_data' => 'No data available',
			'academic.no_reviews_yet' => 'No reviews yet',
			'academic.back' => 'Back',
			'academic.search' => 'Search',
			'academic.filter' => 'Filter',
			'academic.save' => 'Save',
			'academic.cancel' => 'Cancel',
			'academic.confirm' => 'Confirm',
			'academic.delete' => 'Delete',
			'academic.edit' => 'Edit',
			'academic.add' => 'Add',
			'academic.remove' => 'Remove',
			'academic.send' => 'Send',
			'academic.close' => 'Close',
			'academic.academic_journey' => 'Academic Journey',
			'academic.academic_results' => 'Academic Results',
			'academic.academic_standing_excellent' => 'Excellent',
			'academic.across_all_groups' => 'Across All Groups',
			'academic.action_plan' => 'Degree Action Plan',
			'academic.add_new_ta' => 'Add New TA',
			'academic.add_to_calendar' => 'Add to Calendar',
			'academic.added_successfully' => 'Added Successfully',
			'academic.advanced_learning' => 'Advanced Learning',
			'academic.advanced_mathematics' => 'Advanced Mathematics',
			'academic.advisor_assignment' => 'Advisor Assignment',
			'academic.algorithms' => 'Algorithms',
			_ => null,
		} ?? switch (path) {
			'academic.are_you_sure_you_want_to_remov' => 'Are you sure you want to remove this TA?',
			'academic.artificial_intelligence' => 'Artificial Intelligence',
			'academic.calculus_i' => 'Calculus I',
			'academic.clicked' => 'Clicked',
			'academic.code_review' => 'Code Review',
			'academic.comp_organization' => 'Computer Organization',
			'academic.completed_1' => 'Completed',
			'academic.completion_rate' => 'Completion Rate',
			'academic.computer_programming' => 'Computer Programming',
			'academic.confirm_removal' => 'Confirm Removal',
			'academic.course_management' => 'Course Management',
			'academic.coursework' => 'Coursework',
			'academic.credits_1' => 'Credits',
			'academic.cs402_artificial_intelligence' => 'CS402 Artificial Intelligence',
			'academic.cs405_machine_learning' => 'CS405 Machine Learning',
			'academic.cs410_computer_vision' => 'CS410 Computer Vision',
			'academic.cumulative_gpa' => 'Cumulative GPA',
			'academic.d_mmmm' => 'd MMMM',
			'academic.data_structures' => 'Data Structures',
			'academic.database_systems' => 'Database Systems',
			'academic.days' => 'Days',
			'academic.deep_learning' => 'Deep Learning',
			'academic.english_composition' => 'English Composition',
			'academic.ethics_in_it' => 'Ethics in IT',
			'academic.exam_schedule' => 'Exam Schedule',
			'academic.fall_2023' => 'Fall 2023',
			'academic.field_internship' => 'Field Internship',
			'academic.file_title' => 'File Title',
			'academic.file_will_be_uploaded_to_cloud' => 'File will be uploaded to cloud storage',
			'academic.final_exam' => 'Final Exam',
			'academic.foundational_skills' => 'Foundational Skills',
			'academic.frontend_ui' => 'Frontend UI',
			'academic.general_physics' => 'General Physics',
			'academic.graduation_mastery' => 'Graduation Mastery',
			'academic.graduation_progress' => 'Graduation Progress',
			'academic.graduation_project' => 'Graduation Project',
			'academic.hall_1' => 'Hall 1',
			'academic.hall_4' => 'Hall 4',
			'academic.hours' => 'Hours',
			'academic.hum210_professional_ethics' => 'HUM210 Professional Ethics',
			'academic.intro_to_ai' => 'Intro to AI',
			'academic.intro_to_programming' => 'Intro to Programming',
			'academic.joined' => 'Joined',
			'academic.lab_12' => 'Lab 12',
			'academic.lab_final' => 'Lab Final',
			'academic.lecture' => 'Lecture',
			'academic.lecture_hall_2' => 'Lecture Hall 2',
			'academic.linear_algebra' => 'Linear Algebra',
			'academic.live' => 'Live',
			'academic.live_now' => 'Live Now',
			'academic.logic_design' => 'Logic Design',
			'academic.machine_learning' => 'Machine Learning',
			'academic.mat301_advanced_calculus' => 'MAT301 Advanced Calculus',
			'academic.mathematics' => 'Mathematics',
			'academic.members' => 'Members',
			'academic.messages' => 'Messages',
			'academic.midterm_exam' => 'Midterm Exam',
			'academic.mins' => 'Mins',
			'academic.network_security' => 'Network Security',
			'academic.next_exam_in' => 'Next Exam In',
			'academic.no_available_tas_currently' => 'No Available TAs Currently',
			'academic.no_exams_scheduled' => 'No exams are scheduled for the current semester.',
			'academic.no_tas_assigned_yet' => 'No TAs Assigned Yet',
			'academic.overall_attendance' => 'Overall Attendance',
			'academic.overall_progress' => 'Overall Progress',
			'academic.performance_distribution' => 'Performance Distribution',
			'academic.points' => 'Points',
			'academic.practical_project' => 'Practical Project',
			'academic.prof_john_doe' => 'Prof. John Doe',
			'academic.programming_basics' => 'Programming Basics',
			'academic.progress' => 'Progress',
			'academic.psychology' => 'Psychology',
			'academic.quick_actions' => 'Quick Actions',
			'academic.quiz_1' => 'Quiz 1',
			'academic.quiz_2' => 'Quiz 2',
			'academic.rank' => 'Rank',
			'academic.rating' => 'Rating',
			'academic.registration_requests' => 'Registration Requests',
			'academic.removed_successfully' => 'Removed Successfully',
			'academic.results_analysis' => 'Results Analysis',
			'academic.score' => 'Score',
			'academic.select_a_ta_from_the_list_to_a' => 'Select a TA from the list to add',
			'academic.sessions_this_week' => 'Sessions This Week',
			'academic.shared_files' => 'Shared Files',
			'academic.sophomore' => 'Sophomore',
			'academic.specialization_projects' => 'Specialization Projects',
			'academic.spring_2024' => 'Spring 2024',
			'academic.start_by_adding_the_first_ta_f' => 'Start by adding the first TA for your course',
			'academic.students' => 'Students',
			'academic.summer_2024' => 'Summer 2024',
			'academic.ta_team_chat' => 'TA Team Chat',
			'academic.total_students' => 'Total Students',
			'academic.track_project_i' => 'Track Project I',
			'academic.type_a_message' => 'Type a message...',
			'academic.upload' => 'Upload',
			'academic.upload_files' => 'Upload Files',
			'academic.upload_new_file' => 'Upload New File',
			'academic.uploaded_successfully' => 'Uploaded Successfully',
			'academic.urgent_news' => 'Urgent News',
			'academic.web_programming' => 'Web Programming',
			'academic.reviews_unavailable' => 'Reviews unavailable',
			'academic.reviews_unavailable_description' => 'Staff reviews are not currently enabled. No review has been submitted.',
			'academic.select_file' => 'Select a file',
			'academic.upload_file_size_error' => 'Select a nonempty file of at most 50 MB.',
			'academic.upload_file_type_error' => 'This file type is unsupported. Choose a different file.',
			'enrollment.registration_title' => 'Course Registration',
			'enrollment.invoices_title' => 'Financial Invoices',
			'enrollment.payment_title' => 'Tuition Payment',
			'enrollment.advisor' => 'Academic Advisor',
			'enrollment.advisor_approval' => 'Advisor Approval',
			'enrollment.dean_assignment' => 'Dean Advisor Assignment',
			'enrollment.approve' => 'Approve',
			'enrollment.reject' => 'Reject',
			'enrollment.pending' => 'Pending',
			'enrollment.approved' => 'Approved',
			'enrollment.rejected' => 'Rejected',
			'enrollment.student_name' => 'Student Name',
			'enrollment.student_id' => 'Student ID',
			'enrollment.college' => 'College',
			'enrollment.department' => 'Department',
			'enrollment.semester' => 'Semester',
			'enrollment.credits' => 'Credits',
			'enrollment.group' => 'Group',
			'enrollment.section' => 'Section',
			'enrollment.registration_date' => 'Registration Date',
			'enrollment.status' => 'Status',
			'enrollment.no_requests' => 'No requests found',
			'enrollment.search_students' => 'Search students...',
			'enrollment.filter_all' => 'All',
			'enrollment.filter_pending' => 'Pending',
			'enrollment.filter_approved' => 'Approved',
			'enrollment.filter_rejected' => 'Rejected',
			'enrollment.approve_all' => 'Approve All',
			'enrollment.view_details' => 'View Details',
			'enrollment.advisor_name' => 'Advisor Name',
			'enrollment.assign' => 'Assign',
			'enrollment.unassign' => 'Unassign',
			'enrollment.assigned' => 'Assigned',
			'enrollment.unassigned' => 'Unassigned',
			'enrollment.save' => 'Save',
			'enrollment.cancel' => 'Cancel',
			'enrollment.success_approve' => 'Registration approved successfully',
			'enrollment.success_reject' => 'Registration rejected',
			'enrollment.success_assign' => 'Advisor assigned successfully',
			'enrollment.error_loading' => 'Error loading data',
			'enrollment.invoice_id' => 'Invoice ID',
			'enrollment.invoice_date' => 'Date',
			'enrollment.invoice_amount' => 'Amount',
			'enrollment.invoice_status' => 'Status',
			'enrollment.invoice_paid' => 'Paid',
			'enrollment.invoice_unpaid' => 'Unpaid',
			'enrollment.invoice_overdue' => 'Overdue',
			'enrollment.pay_now' => 'Pay Now',
			'enrollment.payment_method' => 'Payment Method',
			'enrollment.credit_card' => 'Credit Card',
			'enrollment.fawry' => 'Fawry',
			'enrollment.bank_transfer' => 'Bank Transfer',
			'enrollment.payment_success' => 'Payment successful',
			'enrollment.payment_error' => 'Payment failed',
			'enrollment.outstanding_balance' => 'Outstanding Balance',
			'enrollment.total_paid' => 'Total Paid',
			'enrollment.no_invoices' => 'No invoices found',
			'enrollment.tuition_fee' => 'Tuition Fee',
			'enrollment.registration_fee' => 'Registration Fee',
			'enrollment.late_fee' => 'Late Fee',
			'enrollment.total' => 'Total',
			'enrollment.semester_label' => ({required Object semester}) => 'Semester ${semester}',
			'enrollment.academic_year' => 'Academic Year',
			'enrollment.submit_request' => 'Submit Request',
			'enrollment.request_submitted' => 'Request submitted successfully',
			'enrollment.all' => 'All',
			'enrollment.loading' => 'Loading...',
			'enrollment.retry' => 'Retry',
			'enrollment.academic_advisor' => 'Academic Advisor',
			'enrollment.advisor_assignment' => _root.navigation.advisor_assignments,
			'enrollment.advisor_requestadvisorfullname' => ({required Object name}) => 'Advisor: ${name}',
			'enrollment.advisor_updated_successfully' => 'Advisor Updated Successfully',
			'enrollment.approved_1' => 'Approved',
			'enrollment.approved_courses_registered' => 'Approved — Courses Registered',
			'enrollment.awaiting_advisor_review' => 'Awaiting Advisor Review',
			'enrollment.choose_schedules' => 'Choose Schedules',
			'enrollment.confirm_submit' => 'Confirm & Submit',
			'enrollment.cr' => 'CR',
			'enrollment.dormitory_fee' => 'Dormitory Fee',
			'enrollment.download' => 'Download',
			'enrollment.invoice_due_date' => ({required Object date}) => 'Due ${date}',
			'enrollment.error_loading_summary' => 'Error Loading Summary',
			'enrollment.exam_fee' => 'Exam Fee',
			'enrollment.failed_to_load_invoices' => 'Failed to Load Invoices',
			'enrollment.financial_portal' => 'Financial Portal',
			'enrollment.financial_summary' => 'Financial Summary',
			'enrollment.help' => 'Help',
			'enrollment.history' => 'History',
			'enrollment.invoices' => 'Invoices',
			'enrollment.library_fee' => 'Library Fee',
			'enrollment.manage_your_tuition_and_paymen' => 'Manage your tuition and payments',
			'enrollment.mmm_dd_yyyy' => 'MMM dd, yyyy',
			'enrollment.my_invoices' => 'My Invoices',
			'enrollment.next_pick_schedules' => 'Next: Pick Schedules',
			'enrollment.no_advisor' => 'No Advisor',
			'enrollment.no_invoices_found' => 'No Invoices Found',
			'enrollment.no_requests_found' => 'No Requests Found',
			'enrollment.no_schedules_available_for_thi' => 'No schedules available for this course',
			'enrollment.edit_plan_note' => 'Edit plan note',
			'enrollment.plan_note_visibility' => 'The student can read this note on their study plan.',
			'enrollment.assigned_students' => 'Assigned Students',
			'enrollment.no_students_found' => 'No Students Found',
			'enrollment.notes_optional' => 'Notes (Optional)',
			'enrollment.other' => 'Other',
			'enrollment.overdue' => 'Overdue',
			'enrollment.refunded' => 'Refunded',
			'enrollment.unknown_status' => 'Status unavailable',
			'enrollment.paid' => 'Paid',
			'enrollment.partial' => 'Partial',
			'enrollment.pay' => 'Pay',
			'enrollment.pending_review' => 'Pending Review',
			'enrollment.preparing_pdf_statement' => 'Preparing PDF Statement...',
			'enrollment.registration_requests' => 'Registration Requests',
			'enrollment.remaining' => 'Remaining',
			'enrollment.request_rejected' => 'Request Rejected',
			'enrollment.request_reviewed_at' => ({required Object value}) => 'Reviewed on ${value}',
			'enrollment.requested_courses' => 'Requested Courses',
			'enrollment.reregister' => 'Re-Register',
			'enrollment.review_final_timetable' => 'Review Final Timetable',
			'enrollment.review_registration' => 'Review Registration',
			'enrollment.room' => 'Room',
			'enrollment.sec' => 'Sec',
			'enrollment.select_the_subjects_you_want_t' => 'Select the subjects you want to register',
			'enrollment.select_your_courses' => 'Select Your Courses',
			'enrollment.selected_schedule_summary' => 'Selected Schedule Summary',
			'enrollment.semester_requestsemester' => ({required Object semester}) => 'Semester: ${semester}',
			'enrollment.sub' => 'Sub',
			'enrollment.summaryoverduecount_overdue' => ({required Object count}) => '${count} Overdue',
			'enrollment.total_invoices' => 'Total Invoices',
			'enrollment.unassigned_only' => 'Unassigned Only',
			'enrollment.unpaid' => 'Unpaid',
			'enrollment.withdrawn' => 'Withdrawn',
			'enrollment.you_have_successfully_register' => 'You have successfully registered your courses!',
			'enrollment.your_account_is_clearnno_invoi' => 'Your account is clear. No invoices found.',
			'enrollment.no_schedules_available' => 'No schedules available',
			'enrollment.registration_success_message' => 'Registration successful!',
			'enrollment.advisor_name_label' => ({required Object name}) => 'Advisor: ${name}',
			'enrollment.semester_label_with_value' => ({required Object semester}) => 'Semester: ${semester}',
			'shared.notifications' => 'Notifications',
			'shared.no_notifications_yet' => 'No Notifications Yet',
			'shared.notifications_empty' => 'No new notifications',
			'shared.security_title' => 'Security Settings',
			'shared.biometrics_title' => 'Biometrics',
			'shared.fingerprint' => 'Fingerprint',
			'shared.face_id' => 'Face ID',
			'shared.enable_biometrics' => 'Enable Biometrics',
			'shared.sessions_title' => 'Active Sessions',
			'shared.current_session' => 'Current Session',
			'shared.end_session' => 'End Session',
			'shared.end_all_sessions' => 'End All Sessions',
			'shared.device' => 'Device',
			'shared.location' => 'Location',
			'shared.last_active' => 'Last Active',
			'shared.support_title' => 'Support & Help',
			'shared.contact_us' => 'Contact Us',
			'shared.email_us' => 'Email Us',
			'shared.call_us' => 'Call Us',
			'shared.whatsapp' => 'WhatsApp',
			'shared.faq' => 'FAQ',
			'shared.report_issue' => 'Report an Issue',
			'shared.tutorials_title' => 'Tutorials & Guides',
			'shared.forums_title' => 'Forums',
			'shared.create_post' => 'Create Post',
			'shared.search_forums' => 'Search forums...',
			'shared.no_posts' => 'No posts found',
			'shared.transition_title' => 'Loading...',
			'shared.placeholder_title' => 'Coming Soon',
			'shared.placeholder_subtitle' => 'This section is under development',
			'shared.coming_soon' => 'Coming Soon',
			'shared.under_development' => 'This feature is under development',
			'shared.back' => 'Back',
			'shared.retry' => 'Retry',
			'shared.loading' => 'Loading...',
			'shared.error' => 'Error',
			'shared.close' => 'Close',
			'shared.cancel' => 'Cancel',
			'shared.confirm' => 'Confirm',
			'shared.save' => 'Save',
			'shared.delete' => 'Delete',
			'shared.edit' => 'Edit',
			'shared.active_sessions' => 'Active Sessions',
			'shared.authentication' => 'Authentication',
			'shared.biometric_login' => 'Biometric Login',
			'shared.call_hotline' => 'Call Hotline',
			'shared.change_password' => 'Change Password',
			'shared.device_management' => 'Device Management',
			'shared.email_support' => 'Email Support',
			'shared.financial_aid' => 'Financial Aid',
			'shared.forums' => 'Forums',
			'shared.library' => 'Library',
			'shared.logout' => 'Log Out',
			'shared.manage_logged_in_devices' => 'Manage logged-in devices',
			'shared.members' => 'Members',
			'shared.please_wait' => 'Please Wait...',
			'shared.protect_account_with_2fa' => 'Protect account with 2FA',
			'shared.security' => 'Security',
			'shared.student_affairs' => 'Student Affairs',
			'shared.support' => 'Support',
			'shared.this_feature_is_under_developm' => 'This feature is under development',
			'shared.threads' => 'Threads',
			'shared.tutorials' => 'Tutorials',
			'shared.twofactor_auth' => 'Two-Factor Authentication',
			'shared.update_your_login_credentials' => 'Update your login credentials',
			'shared.use_fingerprint_or_face_id' => 'Use fingerprint or Face ID',
			'shared.view_active_sessions' => 'View Active Sessions',
			'shared.biometrics' => 'Biometrics',
			'shared.sessions' => 'Sessions',
			'shared.security_section' => 'Security',
			'shared.support_section' => 'Support',
			'shared.contact_us_section' => 'Contact Us',
			'shared.tutorials_section' => 'Tutorials',
			'shared.forums_section' => 'Forums',
			'shared.no_new_notifications' => 'No New Notifications',
			'shared.security_access' => 'Security Access',
			'shared.tutorial_guides.intro' => 'Choose an area below to read its guide and open it. The available areas follow your account permissions.',
			'shared.tutorial_guides.feed' => 'Read posts in Feed. Open a post to read its comments. Available publishing actions depend on your permissions.',
			'shared.tutorial_guides.messages' => 'Open Messages to view your conversations. Choose a conversation to read its history and send a text message.',
			'shared.tutorial_guides.courses' => 'Open Courses and choose a course to enter its workspace. Use the available sections to view its materials, schedule, and permitted course activities.',
			'shared.tutorial_guides.university' => 'Open University to find academic, records, finance, and directory services. Available services and operations depend on your permissions.',
			'shared.tutorial_guides.more' => 'Open Profile / More to find your account, preferences, and help. Use Appearance to select System, Light, or Dark, and Language to change the app language.',
			'shared.notifications_load_more' => 'Load more notifications',
			'shared.notifications_retry' => 'Retry loading notifications',
			'shared.notifications_update_failed' => 'Your notification could not be updated. Please try again.',
			'students.digital_id_title' => 'Digital ID Card',
			'students.student_name' => 'Student Name',
			'students.student_id' => 'Student ID',
			'students.college' => 'College',
			'students.department' => 'Department',
			'students.level' => 'Level',
			'students.gpa' => 'GPA',
			'students.credits' => 'Credits',
			'students.verified' => 'Verified',
			'students.university' => 'Horus University',
			'students.download_id' => 'Download ID',
			'students.share_id' => 'Share ID',
			'students.qr_code' => 'QR Code',
			'students.scan_to_verify' => 'Scan to verify',
			'students.id_theme' => 'ID Theme',
			'students.classic_theme' => 'Classic',
			'students.gradient_theme' => 'Gradient',
			'students.holographic_theme' => 'Holographic',
			'students.dark_matter_theme' => 'Dark Matter',
			'students.neon_pulse_theme' => 'Neon Pulse',
			'students.aurora_theme' => 'Aurora',
			'students.academic_section' => 'Academic',
			'students.enrollment_section' => 'Enrollment',
			'students.utilities_section' => 'Utilities',
			'students.transcript' => 'Transcript',
			'students.progress' => 'Academic Progress',
			'students.action_plan' => 'Degree Plan',
			'students.subject_results' => 'Subject Results',
			'students.grades' => 'Grades',
			'students.courses' => 'Courses',
			'students.schedule' => 'Schedule',
			'students.exam_schedule' => 'Exam Schedule',
			'students.attendance' => 'Attendance',
			'students.registration' => 'Registration',
			'students.invoices' => 'Invoices',
			'students.payment' => 'Payment',
			'students.tutorials' => 'Tutorials',
			'students.security' => 'Security',
			'students.forums' => 'Forums',
			'students.support' => 'Support',
			'students.notifications' => 'Notifications',
			'students.digital_id' => 'Digital ID',
			'students.no_lectures_today' => 'No lectures today',
			'students.view_full_schedule' => 'View Full Schedule',
			'students.quick_stats' => 'Quick Stats',
			'students.gpa_label' => 'GPA',
			'students.level_label' => 'Level',
			'students.credits_label' => 'Credits',
			'students.upcoming_exams' => 'Upcoming Exams',
			'students.recent_grades' => 'Recent Grades',
			'students.all' => 'All',
			'students.loading' => 'Loading...',
			'students.error' => 'Error',
			'students.retry' => 'Retry',
			'students.back' => 'Back',
			'students.academic' => 'Academic',
			'students.access_logs' => 'Access Logs',
			'students.active' => 'Active',
			'students.artificial_intelligence' => 'Artificial Intelligence',
			'students.copy' => 'Copy',
			'students.daily_schedule' => 'Daily Schedule',
			'students.download' => 'Download',
			'students.enrollment_finance' => 'Enrollment & Finance',
			'students.horus_university' => 'Horus University',
			'students.horus_university_1' => 'Horus University',
			'students.id_no' => 'ID No.',
			'students.identity_active_secure' => 'Identity Active & Secure',
			'students.nfc_pass' => 'NFC Pass',
			'students.offline_copy' => 'Offline Copy',
			'students.scan_for_secure_access' => 'Scan for Secure Access',
			'students.send' => 'Send',
			'students.settings' => 'Settings',
			'students.share_identity' => 'Share Identity',
			'students.smart_digital_id' => 'Smart Digital ID',
			'students.id_unavailable' => 'Digital ID details are not available for this account.',
			'students.status' => 'Status',
			'students.student' => 'Student',
			'students.utilities' => 'Utilities',
			'extracted.change_profile_photo' => 'Change Profile Photo',
			'extracted.take_photo' => 'Take Photo',
			'extracted.choose_from_gallery' => 'Choose from Gallery',
			'extracted.remove_photo' => 'Remove Photo',
			'extracted.save' => 'Save',
			'extracted.user' => 'User',
			'extracted.personal_info' => 'Personal Info',
			'extracted.full_name' => 'Full Name',
			'extracted.required' => 'Required',
			'extracted.email' => 'Email',
			'extracted.phone_number' => 'Phone Number',
			'extracted.national_id' => 'National ID',
			'extracted.about_me' => 'About Me',
			'extracted.write_something_about_yourself' => 'Write something about yourself...',
			'extracted.account_info' => 'Account Info',
			'extracted.role' => 'Role',
			'extracted.account_status' => 'Account Status',
			'extracted.active' => 'Active',
			'extracted.save_changes' => 'Save Changes',
			'extracted.account' => 'Account',
			'extracted.appearance' => 'Appearance',
			'extracted.notifications' => 'Notifications',
			'extracted.language_region' => 'Language & Region',
			'extracted.support_feedback' => 'Support & Feedback',
			'extracted.about' => 'About',
			'extracted.edit_profile' => 'Edit Profile',
			'extracted.update_your_personal_info_and_photo' => 'Update your personal info and photo',
			'extracted.password_recovery' => 'Password Recovery',
			'extracted.send_password_recovery_link_to_your_emai' => 'Send password recovery link to your email',
			'extracted.dark_mode' => 'Dark Mode',
			'extracted.toggle_between_dark_and_light_mode' => 'Toggle between dark and light mode',
			'extracted.ui_style' => 'UI Style',
			'extracted.current_glass_design' => 'Current: Glass Design',
			'extracted.current_classic_design' => 'Current: Classic Design',
			'extracted.kSwitch' => 'Switch',
			'extracted.battery_saver_mode' => 'Battery Saver Mode',
			'extracted.disable_complex_visual_effects' => 'Disable complex visual effects',
			'extracted.app_notifications' => 'App Notifications',
			'extracted.notifications_are_active' => 'Notifications are active',
			'extracted.notifications_are_off' => 'Notifications are off',
			'extracted.notification_center' => 'Notification Center',
			'extracted.view_all_your_notifications' => 'View all your notifications',
			'extracted.test_notification' => 'Test Notification',
			'extracted.send_a_test_notification' => 'Send a test notification',
			'extracted.test_notification_sent' => 'Test notification sent!',
			'extracted.app_language' => 'App Language',
			'extracted.support_center' => 'Support Center',
			'extracted.get_help_and_resolve_any_issues' => 'Get help and resolve any issues',
			'extracted.send_feedback' => 'Send Feedback',
			'extracted.share_your_thoughts_to_help_improve_the_' => 'Share your thoughts to help improve the app',
			'extracted.rate_the_app' => 'Rate the App',
			'extracted.your_support_matters' => '⭐ Your support matters',
			'extracted.thank_you_for_your_support' => 'Thank you for your support! 🎉',
			'extracted.about_app' => 'About App',
			'extracted.version_details_and_developer_info' => 'Version details and developer info',
			'extracted.privacy_policy' => 'Privacy Policy',
			'extracted.terms_and_rules_for_data_usage' => 'Terms and rules for data usage',
			'extracted.log_out' => 'Log Out',
			'extracted.how_can_we_help_you' => 'How can we help you?',
			'extracted.email_support' => 'Email Support',
			'extracted.call_hotline' => 'Call Hotline',
			'extracted.chat_with_us_on_whatsapp' => 'Chat with us on WhatsApp',
			'extracted.your_opinion_helps_us_improve' => 'Your opinion helps us improve',
			'extracted.write_your_feedback_here' => 'Write your feedback here...',
			'extracted.thank_you_feedback_submitted' => '✅ Thank you! Feedback submitted.',
			'extracted.submit_feedback' => 'Submit Feedback',
			'extracted.departments' => 'Departments',
			'extracted.students' => 'Students',
			'extracted.est' => 'Est.',
			'extracted.add_department' => 'Add Department',
			'extracted.add_new_department' => 'Add New Department',
			'extracted.department_name_en' => 'Department Name (EN)',
			'extracted.department_name_ar' => 'Department Name (AR)',
			'extracted.department_code' => 'Department Code',
			'extracted.description' => 'Description',
			'extracted.cancel' => 'Cancel',
			'extracted.add' => 'Add',
			'extracted.staff' => 'Staff',
			'extracted.building' => 'Building',
			'extracted.assistant_head' => 'Assistant Head',
			'extracted.no_assistant_assigned' => 'No Assistant Assigned',
			'extracted.please_assign_an_assistant_head_for_the_' => 'Please assign an assistant head for the department',
			'extracted.add_staff' => 'Add Staff',
			'extracted.no_faculty_members_assigned' => 'No faculty members assigned',
			'extracted.add_faculty' => 'Add Faculty',
			'extracted.head' => 'Head',
			'extracted.asst' => 'Asst.',
			'extracted.remove' => 'Remove',
			'extracted.add_faculty_member' => 'Add Faculty Member',
			'extracted.confirm_removal' => 'Confirm Removal',
			'extracted.remove_stafffullname_from_this_department' => ({required Object staff_fullName}) => 'Remove ${staff_fullName} from this department?',
			'extracted.roles_management' => 'Roles Management',
			'extracted.merge_roles' => 'Merge Roles',
			'extracted.create_role' => 'Create Role',
			'extracted.search_roles' => 'Search roles...',
			'extracted.custom' => 'Custom',
			'extracted.no_results' => 'No results',
			'extracted.no_roles' => 'No roles',
			'extracted.no_custom_roles_yet' => 'No custom roles yet',
			'extracted.create_a_new_role_or_merge_two_roles' => 'Create a new role or merge two roles',
			'extracted.create' => 'Create',
			'extracted.merge' => 'Merge',
			'extracted.could_not_load_custom_roles' => 'Could not load custom roles',
			'extracted.make_sure_roles_table_exists_in_supabase' => 'Make sure "roles" table exists in Supabase',
			'extracted.create_new_role' => 'Create New Role',
			'extracted.name_english' => 'Name (English)',
			_ => null,
		} ?? switch (path) {
			'extracted.name_arabic' => 'Name (Arabic)',
			'extracted.category' => 'Category',
			'extracted.description_english' => 'Description (English)',
			'extracted.description_arabic' => 'Description (Arabic)',
			'extracted.permissions' => 'Permissions',
			'extracted.role_created' => 'Role created',
			'extracted.merge_two_roles' => 'Merge Two Roles',
			'extracted.select_two_roles_to_combine_their_permis' => 'Select two roles to combine their permissions',
			'extracted.first_role' => 'First Role',
			'extracted.second_role' => 'Second Role',
			'extracted.merged_role_name_english' => 'Merged Role Name (English)',
			'extracted.merged_role_name_arabic' => 'Merged Role Name (Arabic)',
			'extracted.merged_permissions_preview' => 'Merged Permissions Preview',
			'extracted.roles_merged_successfully' => 'Roles merged successfully',
			'extracted.edit_role' => 'Edit Role',
			'extracted.role_updated' => 'Role updated',
			'extracted.delete_role' => 'Delete Role',
			'extracted.delete_role_rolenameen_this_cannot_be_undone' => ({required Object role_nameEn}) => 'Delete "${role_nameEn}"? This cannot be undone.',
			'extracted.delete' => 'Delete',
			'extracted.leadership' => 'Leadership',
			'extracted.teaching' => 'Teaching',
			'extracted.student_affairs' => 'Student Affairs',
			'extracted.facilities' => 'Facilities',
			'extracted.external' => 'External',
			'extracted.permissions_1' => 'Permissions:',
			'extracted.merged' => 'MERGED',
			'extracted.user_details' => 'User Details',
			'extracted.quick_actions' => 'Quick Actions',
			'extracted.verification' => 'Verification',
			'extracted.ban_management' => 'Ban Management',
			'extracted.tags' => 'Tags',
			'extracted.warning_level' => 'Warning Level',
			'extracted.danger_zone' => 'Danger Zone',
			'extracted.verified' => 'Verified',
			'extracted.banned' => 'Banned',
			'extracted.deactivate' => 'Deactivate',
			'extracted.activate' => 'Activate',
			'extracted.unverify' => 'Unverify',
			'extracted.verify' => 'Verify',
			'extracted.unban' => 'Unban',
			'extracted.ban' => 'Ban',
			'extracted.account_verified' => 'Account Verified',
			'extracted.not_verified' => 'Not Verified',
			'extracted.user_identity_has_been_verified' => 'User identity has been verified',
			'extracted.identity_not_yet_verified' => 'Identity not yet verified',
			'extracted.user_banned' => 'User Banned',
			'extracted.not_banned' => 'Not Banned',
			'extracted.user_cannot_access_the_system' => 'User cannot access the system',
			'extracted.user_has_normal_access' => 'User has normal access',
			'extracted.no_tags_assigned' => 'No tags assigned',
			'extracted.add_tag' => 'Add Tag',
			'extracted.current_level' => 'Current Level',
			'extracted.created' => 'Created',
			'extracted.last_login' => 'Last Login',
			'extracted.nationality' => 'Nationality',
			'extracted.soft_delete_deactivate' => 'Soft Delete (Deactivate)',
			'extracted.permanently_delete' => 'Permanently Delete',
			'extracted.verify_account' => 'Verify Account',
			'extracted.remove_verification' => 'Remove Verification',
			'extracted.verify_userfullname' => ({required Object user_fullName}) => 'Verify ${user_fullName}',
			'extracted.remove_verification_from_userfullname' => ({required Object user_fullName}) => 'Remove verification from ${user_fullName}?',
			'extracted.ban_user' => 'Ban User',
			'extracted.unban_user' => 'Unban User',
			'extracted.ban_userfullname_they_will_lose_system_access' => ({required Object user_fullName}) => 'Ban ${user_fullName}? They will lose system access.',
			'extracted.unban_userfullname' => ({required Object user_fullName}) => 'Unban ${user_fullName}?',
			'extracted.warning_level_set_to_level' => ({required Object level}) => 'Warning level set to ${level}',
			'extracted.tag_removed' => 'Tag removed',
			'extracted.tag_name' => 'Tag name',
			'extracted.permanent_delete' => 'Permanent Delete',
			'extracted.soft_delete' => 'Soft Delete',
			'extracted.permanently_delete_userfullname_this_cannot_be_undone' => ({required Object user_fullName}) => 'Permanently delete ${user_fullName}? This cannot be undone!',
			'extracted.deactivate_userfullname' => ({required Object user_fullName}) => 'Deactivate ${user_fullName}',
			'extracted.institution' => 'Institution',
			'extracted.select_college' => 'Select College',
			'extracted.college_is_required' => 'College is required',
			'extracted.select_department' => 'Select Department',
			'extracted.department_is_required' => 'Department is required',
			'extracted.out_of_max' => ({required Object max}) => 'OUT OF ${max}',
			'extracted.exceeding' => 'Exceeding',
			'extracted.top_5' => 'Top 5%',
			'extracted.total' => 'Total',
			'extracted.grade' => 'Grade',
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
			'extracted.announcements' => 'Announcements',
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
			'extracted.about_college' => 'About College',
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
			'extracted.system_appearance' => 'System',
			'extracted.mark_all_as_read' => 'Mark all as read',
			'extracted.read' => 'Read',
			'extracted.unread' => 'Unread',
			'extracted.profile_saved_successfully' => 'Profile saved successfully.',
			'extracted.profile_photo_updated' => 'Profile photo updated.',
			'extracted.remove_staff_fullname_from_this_departme' => ({required Object staff_fullName}) => 'Remove ${staff_fullName} from this department?',
			'extracted.delete_role_nameen_this_cannot_be_undone' => ({required Object role_nameEn}) => 'Delete "${role_nameEn}"? This cannot be undone.',
			'extracted.unban_user_fullname' => ({required Object user_fullName}) => 'Unban ${user_fullName}?',
			'extracted.verify_user_fullname' => ({required Object user_fullName}) => 'Verify ${user_fullName}',
			'extracted.ban_user_fullname_they_will_lose_system_' => ({required Object user_fullName}) => 'Ban ${user_fullName}? They will lose system access.',
			'extracted.remove_verification_from_user_fullname' => ({required Object user_fullName}) => 'Remove verification from ${user_fullName}?',
			'extracted.deactivate_user_fullname' => ({required Object user_fullName}) => 'Deactivate ${user_fullName}',
			'extracted.permanently_delete_user_fullname_this_ca' => ({required Object user_fullName}) => 'Permanently delete ${user_fullName}? This cannot be undone!',
			'messaging.gifs' => 'GIFs',
			'messaging.voice_call' => 'Voice call',
			'messaging.video_call' => 'Video call',
			'messaging.title' => 'Chats',
			'messaging.no_conversations' => 'Your conversations will appear here.',
			'messaging.unavailable' => 'This conversation is unavailable or you are no longer a member.',
			'messaging.no_messages' => 'No messages yet. Start the conversation.',
			'messaging.message_hint' => 'Write a message',
			'messaging.send_failed' => 'Your message could not be sent. Check your connection and try again.',
			'messaging.load_older' => 'Load earlier messages',
			'messaging.refresh' => 'Refresh messages',
			'messaging.load_more' => 'Load more conversations',
			'messaging.unread' => 'Unread',
			'messaging.you' => 'You',
			'messaging.info_unavailable' => 'Conversation information is unavailable.',
			'messaging.participant_count' => ({required Object count}) => 'Members: ${count}',
			'messaging.new_message' => 'New message',
			'messaging.people_search' => 'Search college members',
			'messaging.people_role' => 'Role',
			'messaging.people_all_roles' => 'All roles',
			'messaging.people_empty' => 'No eligible college members match your search.',
			'messaging.start_failed' => 'Could not start the conversation. Please try again.',
			'messaging.team_conversation' => 'Team conversation',
			'messaging.sent' => 'Sent',
			'messaging.delivered' => 'Delivered',
			'messaging.edited' => 'Edited',
			'messaging.deleted_message' => 'This message was deleted.',
			'messaging.attachment' => 'Attachment',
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
			'messaging.outbox_title' => 'Pending messages',
			'messaging.outbox_count' => ({required Object count}) => 'Pending messages: ${count}',
			'messaging.outbox_sending' => 'Sending…',
			'messaging.outbox_review' => 'Needs your attention',
			'messaging.outbox_waiting' => 'Queued for delivery',
			'messaging.outbox_unavailable' => 'Pending messages are unavailable. Retry.',
			'messaging.outbox_remove' => 'Remove local item',
			'messaging.outbox_remove_notice' => 'A previous attempt may already have reached the server. Check the conversation before sending again.',
			'messaging.outbox_empty' => 'No pending messages',
			'messaging.presence.online' => 'Online',
			'messaging.presence.away' => 'Away',
			'messaging.presence.offline' => 'Offline',
			'messaging.presence.dnd' => 'Do Not Disturb',
			'messaging.presence.invisible' => 'Invisible',
			'messaging.presence.settings' => 'Presence and privacy',
			'messaging.presence.show_online' => 'Show online status',
			'messaging.presence.show_last_seen' => 'Show last seen',
			'messaging.presence.invisible_help' => 'Your activity and last seen are hidden from other users.',
			'messaging.presence.dnd_help' => 'Messages and unread counts remain available. Nonessential chat interruptions are silenced.',
			'messaging.presence.duration' => 'Duration',
			'messaging.presence.minutes' => ({required Object count}) => '${count} minutes',
			'messaging.presence.schedule' => 'Daily DND schedule',
			'messaging.presence.start' => 'Start time',
			'messaging.presence.end' => 'End time',
			'messaging.presence.timezone' => 'Time zone (IANA, for example UTC)',
			'messaging.presence.last_seen' => ({required Object time}) => 'Last seen ${time}',
			'messaging.presence.clear_schedule' => 'Clear schedule',
			'messaging.media.text_on_image' => 'Text on image',
			'messaging.media.draw_image' => 'Draw on image',
			'messaging.media.crop_image' => 'Crop image',
			'messaging.media.crop_horizontal' => 'Horizontal crop',
			'messaging.media.crop_vertical' => 'Vertical crop',
			'messaging.media.edit_image' => 'Edit image',
			'messaging.media.apply_edits' => 'Apply edits',
			'messaging.media.undo_edit' => 'Undo edit',
			'messaging.media.redo_edit' => 'Redo edit',
			'messaging.media.rotate_image' => 'Rotate clockwise',
			'messaging.media.mirror_image' => 'Mirror image',
			'messaging.media.crop_square' => 'Crop to square',
			'messaging.media.photos_videos' => 'Photos & Videos',
			'messaging.media.documents' => 'Documents',
			'messaging.media.audio' => 'Audio',
			'messaging.media.hold_to_record' => 'Hold to record a voice message',
			'messaging.media.recording' => 'Recording',
			'messaging.media.recording_locked' => 'Recording locked',
			'messaging.media.swipe_guidance' => 'Swipe up to lock · Swipe left to cancel',
			'messaging.media.lock_recording' => 'Lock recording',
			'messaging.media.attach' => 'Attach media',
			'messaging.media.images' => 'Images',
			'messaging.media.videos' => 'Video',
			'messaging.media.files' => 'Files and audio',
			'messaging.media.record_voice' => 'Voice message',
			'messaging.media.caption' => 'Caption (optional)',
			'messaging.media.preview' => 'Attachment preview',
			'messaging.media.preparing' => 'Preparing…',
			'messaging.media.limits' => 'Up to 10 files, 25 MB each. Interrupted browser uploads may require selecting the original file again.',
			'messaging.media.selection_error' => 'Unable to prepare this file. Check its type and 25 MB limit, then try again.',
			'messaging.media.size_label' => ({required Object size}) => '${size} MB',
			'messaging.media.duration' => ({required Object time}) => '${time} seconds',
			'messaging.media.play' => 'Play',
			'messaging.media.pause' => 'Pause',
			'messaging.media.resume' => 'Resume',
			'messaging.media.stop' => 'Stop',
			'messaging.media.seek' => 'Playback position',
			'messaging.media.discard' => 'Discard',
			'messaging.media.start_recording' => 'Start recording',
			'messaging.media.microphone_error' => 'Microphone access or recording is unavailable. Check permission and try again.',
			'messaging.media.uploading' => ({required Object name}) => 'Uploading ${name}',
			'messaging.media.processing' => 'Verifying media…',
			'messaging.media.cancel_upload' => 'Stop upload',
			'messaging.media.reselect' => 'Select original file',
			'messaging.media.missing_source' => 'Select the original file to resume, or remove this pending item.',
			'messaging.media.download' => 'Download',
			'messaging.media.share' => 'Share file',
			'messaging.media.export_notice' => 'This exports a private copy outside HORUS. Access to that copy cannot be revoked.',
			'messaging.media.not_scanned' => 'File type checked. Malware scanning is not configured.',
			'messaging.media.export_failed' => 'Unable to export this file. Check access and try again.',
			'messaging.media.document' => 'Document',
			'messaging.media.camera' => 'Camera',
			'messaging.media.contact' => 'Contact',
			'messaging.media.poll' => 'Poll',
			'messaging.media.event' => 'Event',
			'messaging.media.new_sticker' => 'New sticker',
			'messaging.media.buffering' => 'Buffering video…',
			'messaging.media.buffered' => 'Buffered media',
			'messaging.media.mute' => 'Mute',
			'messaging.media.unmute' => 'Unmute',
			'messaging.media.fullscreen' => 'Full screen',
			'messaging.media.playback_timeout' => 'Media did not become ready. Check your connection and retry.',
			'messaging.media.playback_unsupported' => 'This device has no compatible decoder for this media.',
			'messaging.media.playback_error' => 'This media could not be decoded or played. Retry, or choose a supported video format.',
			'messaging.media.permission_denied' => 'Microphone permission was denied. Allow microphone access for HORUS and try again.',
			'messaging.media.device_unavailable' => 'No microphone is available. Connect an input device and try again.',
			'messaging.media.no_signal' => 'No microphone signal was captured. Check the hardware mute and selected input, then record again.',
			'messaging.media.recording_failed' => 'Recording stopped unexpectedly. Check the microphone and try again.',
			'messaging.media.format_unsupported' => 'This runtime cannot capture the required audio format.',
			'messaging.media.requesting_permission' => 'Waiting for microphone permission and capture readiness…',
			'messaging.media.cancel_recording' => 'Cancel recording',
			'messaging.media.attachment_unavailable' => 'This sharing capability is not connected. Nothing has been sent.',
			'messaging.media.camera_unavailable' => 'Camera capture is unavailable here. Use Photos & Videos to select existing media.',
			'messaging.workspace.favorites' => 'Favorites',
			'messaging.workspace.groups' => 'Groups',
			'messaging.workspace.communities' => 'Communities',
			'messaging.workspace.my_communities' => 'My communities',
			'messaging.workspace.calls' => 'Calls',
			'messaging.workspace.new_call' => 'New call',
			'messaging.workspace.group_call' => 'New group call',
			'messaging.workspace.call_link' => 'Send call link',
			'messaging.workspace.new_group' => 'Create group',
			'messaging.workspace.new_community' => 'Create community',
			'messaging.workspace.name' => 'Name',
			'messaging.workspace.description' => 'Description',
			'messaging.workspace.members' => 'Members',
			'messaging.workspace.manage_members' => 'Manage members',
			'messaging.workspace.manage_groups' => 'Manage groups',
			'messaging.workspace.preview' => 'Local preview · not published',
			'messaging.workspace.no_calls' => 'No call history available',
			'messaging.workspace.no_communities' => 'No communities available',
			'messaging.workspace.no_favorites' => 'Conversation favorites are coming soon',
			'messaging.workspace.create_poll' => 'Create poll',
			'messaging.workspace.question' => 'Question',
			'messaging.workspace.option' => 'Answer choice',
			'messaging.workspace.add_option' => 'Add choice',
			'messaging.workspace.poll_validation' => 'Enter a question and at least two different choices.',
			'messaging.workspace.publish' => 'Publish',
			'messaging.workspace.vote' => 'Vote',
			'messaging.workspace.paused' => 'Recording paused',
			'messaging.workspace.resume' => 'Resume recording',
			'messaging.workspace.view_once' => 'View once',
			'messaging.workspace.privacy_unavailable' => 'Protected one-time access and expiration are not available yet. This preview does not enable them.',
			'messaging.workspace.select_messages' => 'Select messages',
			'messaging.workspace.mute' => 'Mute notifications',
			'messaging.workspace.disappearing' => 'Disappearing messages',
			'messaging.workspace.clear_chat' => 'Clear chat',
			'messaging.workspace.delete_chat' => 'Delete chat',
			'messaging.workspace.confirm_unavailable' => 'This action is not available yet. No messages or memberships will be changed.',
			'messaging.workspace.stickers' => 'Stickers',
			'messaging.workspace.gifs' => 'GIFs',
			'messaging.workspace.selected' => 'Selected messages',
			'messaging.workspace.choose_people' => 'Choose participants',
			'messaging.workspace.no_people' => 'No authorized participants available',
			'messaging.workspace.call_link_help' => 'Prepare a call link. Link generation will be available when calling is connected.',
			'messaging.workspace.calls_help' => 'Calls are not connected yet. No call history or links are generated.',
			'messaging.workspace.community_help' => 'Organize groups in one place. Preview a community locally; publishing is coming soon.',
			'messaging.workspace.name_required' => 'Enter a name.',
			'messaging.workspace.group_admin' => 'Group administrator',
			'messaging.workspace.conversation_menu' => 'Conversation menu',
			'messaging.workspace.group_details' => 'Group details',
			'messaging.workspace.report_conversation' => 'Report conversation',
			'messaging.workspace.poll_open' => 'Open poll',
			'messaging.workspace.poll_closed' => 'Poll closed',
			'messaging.workspace.poll_expired' => 'Poll expired',
			'messaging.workspace.playback_speed' => 'Playback speed',
			'messaging.workspace.more_media' => ({required Object count}) => 'More attachments: ${count}',
			'messaging.workspace.selection_count' => ({required Object count}) => 'Selected attachments: ${count}',
			'messaging.workspace.call_incoming' => 'Incoming call',
			'messaging.workspace.call_outgoing' => 'Outgoing call',
			'messaging.workspace.call_missed' => 'Missed call',
			'messaging.workspace.off' => 'Off',
			'messaging.workspace.one_day' => '24 hours',
			'messaging.workspace.one_week' => '7 days',
			'messaging.workspace.one_month' => '30 days',
			'messaging.workspace.quarter' => '90 days',
			'glass_ui.courses_title' => 'Every course, a space to grow.',
			'glass_ui.courses_subtitle' => 'Lectures, materials, teaching teams and groups, all in context.',
			'glass_ui.university_title' => 'Your university, closer.',
			'glass_ui.university_subtitle' => 'Explore colleges and access your academic journey and university services.',
			'glass_ui.feed_title' => 'Your community. Room for ambition.',
			'glass_ui.feed_subtitle' => 'Follow university updates, share knowledge and stay connected.',
			'glass_ui.weekly' => 'Weekly',
			'glass_ui.daily' => 'Daily',
			'glass_ui.today' => 'Today',
			'glass_ui.previous_week' => 'Previous week',
			'glass_ui.next_week' => 'Next week',
			'glass_ui.show_password' => 'Show password',
			'glass_ui.hide_password' => 'Hide password',
			'glass_ui.selected_count' => ({required Object count}) => '${count} selected',
			'glass_ui.my_workspace' => 'Dashboard',
			'glass_ui.directory' => 'University directory',
			'glass_ui.administration' => 'Administration',
			'glass_ui.workspace_subtitle' => 'Your academic services, in one place.',
			'glass_ui.course_search' => 'Search by course name or code',
			'glass_ui.no_search_results' => 'No courses match your search.',
			'glass_ui.courses_intro' => 'Your courses and academic content, clearly organized.',
			'ui.welcome.horus' => 'HORUS',
			'ui.welcome.horus_university_egypt' => 'Horus University — Egypt',
			'ui.welcome.horus_university' => 'HORUS UNIVERSITY',
			'ui.style.applying_classic_style' => 'Applying Classic Style...',
			'ui.style.applying_glass_style' => 'Applying Glass Style...',
			'ui.language_switch.arabic' => 'جاري التحويل للعربية...',
			'ui.language_switch.german' => 'Wechsel zu Deutsch...',
			'ui.language_switch.chinese' => '正在切换到中文...',
			'ui.language_switch.english' => 'Switching to English...',
			'ui.languages.english' => 'English',
			'ui.languages.arabic' => 'العربية',
			'ui.languages.german' => 'Deutsch',
			'ui.languages.chinese' => '中文',
			'ui.digital_id_card_back.encrypted_verification_system' => 'ENCRYPTED VERIFICATION SYSTEM',
			'ui.schedule_builder.b1_b2_b3' => 'B1, B2, B3',
			'ui.schedule_builder.schedule_builder_could_not_be_loaded' => 'The timetable editor could not be loaded.',
			'ui.schedule_builder.priority_policy_is_unavailable' => 'Priority policy is unavailable.',
			'ui.schedule_builder.choose_an_available_time_slot' => 'Choose an available time slot.',
			'ui.schedule_builder.unable_to_verify_this_time_slot' => 'Unable to verify this time slot.',
			'ui.schedule_builder.the_schedule_item_could_not_be_saved' => 'The schedule item could not be saved.',
			'ui.schedule_builder.the_schedule_item_could_not_be_removed' => 'The schedule item could not be removed.',
			'ui.schedule_builder.choose_a_valid_opening_and_closing_time' => 'Choose a valid opening and closing time.',
			'ui.schedule_builder.registration_window_has_started' => 'This registration period has already started. This action cannot change it.',
			'ui.schedule_builder.registration_window_prerequisite' => 'Select an active term and publish the priority tiers before saving the registration period.',
			'ui.schedule_builder.registration_window_saved' => 'Registration window saved.',
			'ui.schedule_builder.the_registration_window_could_not_be_saved' => 'The registration window could not be saved.',
			'ui.schedule_builder.gpa_priority_policy_saved' => 'GPA priority policy saved.',
			'ui.schedule_builder.priority_policy_was_not_saved_check_gpa_and_offsets' => 'Priority policy was not saved. Check GPA and offsets.',
			'ui.schedule_builder.registration_priority_snapshot_published' => 'Registration priority snapshot published.',
			'ui.schedule_builder.the_priority_snapshot_could_not_be_published' => 'The priority snapshot could not be published.',
			'ui.schedule_builder.the_main_group_could_not_be_created' => 'The main group could not be created.',
			'ui.schedule_builder.timetable' => 'Timetable',
			'ui.schedule_builder.registration_access' => 'Registration periods',
			'ui.schedule_builder.course' => 'Course',
			'ui.schedule_builder.main_group' => 'Main Group',
			'ui.schedule_builder.section_sub_section' => 'Section / Sub-section',
			'ui.schedule_builder.all_sections_main_group_meeting' => 'All sections / Main Group meeting',
			'ui.schedule_builder.day' => 'Day',
			'ui.schedule_builder.activity' => 'Activity',
			'ui.schedule_builder.lab' => 'Lab',
			'ui.schedule_builder.tutorial' => 'Tutorial',
			'ui.schedule_builder.none' => 'None',
			'ui.schedule_builder.building_campus' => 'Building / campus',
			'ui.schedule_builder.room_hall_lab' => 'Room / hall / lab',
			'ui.schedule_builder.this_time_slot_is_available' => 'This time slot is available',
			'ui.schedule_builder.saving' => 'Saving…',
			'ui.schedule_builder.add_timetable_activity' => 'Add timetable activity',
			'ui.schedule_builder.published_timetable' => 'Published timetable',
			'ui.schedule_builder.registration_window' => 'Registration period',
			'ui.schedule_builder.college_wide_window' => 'College-wide window',
			'ui.schedule_builder.window_for_your_assigned_course' => 'Window for your assigned course',
			'ui.schedule_builder.department_window' => 'Department window',
			'ui.schedule_builder.window_scope_course' => 'Window scope course',
			'ui.schedule_builder.applicable_scope' => 'Applicable scope',
			'ui.schedule_builder.choose_opening_time' => 'Choose opening time',
			'ui.schedule_builder.choose_closing_time' => 'Choose closing time',
			'ui.schedule_builder.save_registration_window' => 'Save registration period',
			'ui.schedule_builder.college_gpa_priority_bands' => 'College GPA priority bands',
			'ui.schedule_builder.minimum_gpa' => 'Minimum GPA',
			'ui.schedule_builder.opens_after_min' => 'Opens after (min)',
			'ui.schedule_builder.save_gpa_policy' => 'Save GPA policy',
			'ui.schedule_builder.publish_semester_gpa_snapshot' => 'Publish semester GPA snapshot',
			'ui.schedule_builder.publish_once_at_the_approved_cutoff_before_opening_registration' => 'Publish once at the approved cutoff before opening registration. The snapshot remains fixed for the period.',
			'ui.schedule_builder.create_main_group' => 'Create Main Group',
			'ui.schedule_builder.group_name' => 'Group name',
			'ui.schedule_builder.group_capacity' => 'Group capacity',
			'ui.schedule_builder.sections_comma_separated' => 'Sections (comma-separated)',
			'ui.schedule_builder.section_seats_are_distributed_evenly_any_remainder_is_spread' => 'Section seats are distributed evenly. Any remainder is spread in order.',
			'ui.schedule_builder.create_group' => 'Create group',
			'ui.schedule_builder.all_group' => 'All group',
			'ui.schedule_builder.available_time_slot' => 'Available time slot',
			'ui.course_file_actions.file_launcher_unavailable' => 'File launcher unavailable.',
			'ui.registration.registration_could_not_be_loaded_try_again' => 'Registration could not be loaded. Try again.',
			'ui.registration.refreshing_registration_details' => 'Updating registration details',
			'ui.registration.registration_details_could_not_be_refreshed' => 'Registration details could not be refreshed.',
			'ui.registration.awaiting_tuition_payment' => 'Registration is awaiting tuition payment.',
			'ui.registration.paid_registration_pending' => 'Payment was received. Final registration is pending.',
			'ui.registration.tuition_payment_under_review' => 'Your tuition payment is under review.',
			'ui.registration.registration_hold_expired' => 'Your registration hold has expired.',
			'ui.registration.registration_confirmed_and_locked' => 'Registration confirmed and locked.',
			'ui.registration.registration_could_not_be_completed_refresh_and_review_your' => 'Registration could not be completed. Refresh and review your selection.',
			_ => null,
		} ?? switch (path) {
			'ui.registration.registration_schedule_is_not_configured' => 'Registration schedule is not configured.',
			'ui.registration.registration_closed' => 'Registration Closed',
			'ui.registration.registration_open' => 'Registration Open',
			'ui.registration.your_registration_is_confirmed_and_locked_for_this_semester' => 'Your registration is confirmed and locked for this semester.',
			'ui.registration.choose_courses' => 'Choose courses',
			'ui.registration.one_group_for_all_selected_courses' => 'One group for all selected courses',
			'ui.registration.live_timetable_preview' => 'Live timetable preview',
			'ui.registration.select_courses_to_preview_the_timetable' => 'Select courses to preview the timetable.',
			'ui.registration.no_published_timetable_is_available_for_this_combination_yet' => 'No published timetable is available for this combination yet.',
			'ui.registration.published_timetable_conflict_registration_is_blocked_contact_academic_affairs' => 'Published timetable conflict. Registration is blocked; contact academic affairs.',
			'ui.registration.review_registration' => 'Review registration',
			'ui.registration.confirmation_is_locked_until_the_server_authorized_priority_window' => 'Confirmation is locked until the server-authorized priority window opens.',
			'ui.registration.review_before_confirming' => 'Review before confirming',
			'ui.registration.weekly_timetable' => 'Weekly timetable',
			'ui.registration.back_to_edit' => 'Back to edit',
			'ui.registration.confirming' => 'Confirming…',
			'ui.registration.submit_registration' => 'Submit registration',
			'ui.registration.resolve_the_credit_capacity_or_timetable_requirement_before_confirmation' => 'Resolve the credit, capacity, or timetable requirement before confirmation.',
			'ui.registration.your_gpa' => 'Your GPA',
			'ui.registration.pending_publication' => 'Pending publication',
			'ui.registration.priority_tier' => 'Priority tier',
			'ui.registration.opens' => 'Opens',
			'ui.registration.closes' => 'Closes',
			'ui.registration.class_activity' => 'class',
			'ui.about.developed_and_led_by_axe_under_gt' => 'Developed and led by Axe under GT',
			'ui.about.flutter_dart' => 'Flutter / Dart',
			'ui.about.supabase' => 'Supabase',
			'ui.about.copyright_2026_gt_all_rights_reserved' => '© 2026 GT. All rights reserved.',
			'ui.about.v1_0_0' => 'v1.0.0',
			'ui.horus_app.horus' => 'Horus',
			'ui.digital_id_theme_repository.applied_health_sciences' => 'Applied Health Sciences',
			'ui.digital_id_theme_repository.business_admin' => 'Business Admin',
			'ui.digital_id_theme_repository.dentistry' => 'Dentistry',
			'ui.digital_id_theme_repository.engineering' => 'Engineering',
			'ui.digital_id_theme_repository.fine_arts' => 'Fine Arts',
			'ui.digital_id_theme_repository.human_medicine' => 'Human Medicine',
			'ui.digital_id_theme_repository.languages_translation' => 'Languages & Translation',
			'ui.digital_id_theme_repository.pharmacy' => 'Pharmacy',
			'ui.digital_id_theme_repository.physical_therapy' => 'Physical Therapy',
			'ui.digital_id_theme_repository.medical_laboratories' => 'Medical Laboratories',
			'ui.digital_id_theme_repository.radiology_imaging' => 'Radiology & Imaging',
			'ui.digital_id_theme_repository.respiratory_care' => 'Respiratory Care',
			'ui.digital_id_theme_repository.dental_prosthetics' => 'Dental Prosthetics',
			'ui.digital_id_theme_repository.health_admin' => 'Health Admin',
			'ui.digital_id_theme_repository.management' => 'Management',
			'ui.digital_id_theme_repository.accounting_en' => 'Accounting (EN)',
			'ui.digital_id_theme_repository.business_en' => 'Business (EN)',
			'ui.digital_id_theme_repository.basic_dental_sciences' => 'Basic Dental Sciences',
			'ui.digital_id_theme_repository.clinical_sciences' => 'Clinical Sciences',
			'ui.digital_id_theme_repository.oral_surgery' => 'Oral Surgery',
			'ui.digital_id_theme_repository.orthodontics' => 'Orthodontics',
			'ui.digital_id_theme_repository.periodontology' => 'Periodontology',
			'ui.digital_id_theme_repository.endodontics' => 'Endodontics',
			'ui.digital_id_theme_repository.architecture' => 'Architecture',
			'ui.digital_id_theme_repository.mechanical_eng' => 'Mechanical Eng',
			'ui.digital_id_theme_repository.electrical_eng' => 'Electrical Eng',
			'ui.digital_id_theme_repository.ai_engineering' => 'AI Engineering',
			'ui.digital_id_theme_repository.interior_design' => 'Interior Design',
			'ui.digital_id_theme_repository.furniture_design' => 'Furniture Design',
			'ui.digital_id_theme_repository.graphic_arts' => 'Graphic Arts',
			'ui.digital_id_theme_repository.animation' => 'Animation',
			'ui.digital_id_theme_repository.histology' => 'Histology',
			'ui.digital_id_theme_repository.anatomy' => 'Anatomy',
			'ui.digital_id_theme_repository.physiology' => 'Physiology',
			'ui.digital_id_theme_repository.microbiology' => 'Microbiology',
			'ui.digital_id_theme_repository.forensic_medicine' => 'Forensic Medicine',
			'ui.digital_id_theme_repository.public_health' => 'Public Health',
			'ui.digital_id_theme_repository.english_program' => 'English Program',
			'ui.digital_id_theme_repository.german_program' => 'German Program',
			'ui.digital_id_theme_repository.chinese_program' => 'Chinese Program',
			'ui.digital_id_theme_repository.french_dept' => 'French Dept',
			'ui.digital_id_theme_repository.translation' => 'Translation',
			'ui.digital_id_theme_repository.pharma_chemistry' => 'Pharma Chemistry',
			'ui.digital_id_theme_repository.pharmacology' => 'Pharmacology',
			'ui.digital_id_theme_repository.pharma_micro' => 'Pharma Micro',
			'ui.digital_id_theme_repository.pharma_tech' => 'Pharma Tech',
			'ui.digital_id_theme_repository.internal_medicine' => 'Internal Medicine',
			'ui.digital_id_theme_repository.women_health' => 'Women Health',
			'ui.digital_id_theme_repository.surgery_derma' => 'Surgery/Derma',
			'ui.digital_id_theme_repository.orthopedics' => 'Orthopedics',
			'ui.digital_id_theme_repository.neurology' => 'Neurology',
			'ui.digital_id_theme_repository.pediatrics' => 'Pediatrics',
			'ui.digital_id_theme_repository.biomedical_computing' => 'Biomedical Computing',
			'ui.digital_id_theme_repository.data_science' => 'Data Science',
			'ui.digital_id_theme_repository.robotics' => 'Robotics',
			'ui.formats.section_seats' => ({required Object value1, required Object value2}) => '${value1} (${value2} seats)',
			'ui.formats.duration_minutes' => ({required Object value}) => '${value} minutes',
			'ui.formats.selected_time' => ({required Object value1, required Object value2}) => 'Selected: ${value1}–${value2}',
			'ui.formats.opens_at' => ({required Object value}) => 'Opens: ${value}',
			'ui.formats.closes_at' => ({required Object value}) => 'Closes: ${value}',
			'ui.formats.priority_tier' => ({required Object value}) => 'Tier ${value}',
			'ui.formats.unavailable_time' => ({required Object value1, required Object value2}) => 'Unavailable · ${value1}–${value2}',
			'ui.formats.out_of' => ({required Object value}) => 'OUT OF ${value}',
			'ui.formats.student_count' => ({required Object value}) => '${value} students',
			'ui.formats.staff_action' => ({required Object value}) => 'Action: ${value}',
			'ui.formats.invoice_amount' => ({required Object value}) => '${value} EGP',
			'ui.formats.student_identifier' => ({required Object value}) => 'ID: ${value}',
			'ui.formats.file_size_bytes' => ({required Object value}) => '${value} B',
			'ui.formats.file_size_kibibytes' => ({required Object value}) => '${value} KiB',
			'ui.formats.balance_amount' => ({required Object value}) => '${value} EGP',
			'ui.formats.registration_window_date_time' => ({required Object date, required Object time}) => '${date}, ${time}',
			'ui.formats.registration_opens_in' => ({required Object value}) => 'Registration opens in ${value}',
			'ui.formats.priority_opens_in' => ({required Object value}) => 'Priority registration opens in ${value}',
			'ui.formats.remaining_seats' => ({required Object value}) => '${value} seats remaining',
			'ui.formats.selected_credits' => ({required Object value1, required Object value2, required Object minimum}) => 'Selected credits: ${value1} / ${value2} (minimum ${minimum})',
			'ui.formats.semester_label' => ({required Object value}) => 'Semester: ${value}',
			'ui.formats.selected_group_section' => ({required Object value1, required Object value2}) => 'Main Group: ${value1}  •  Section: ${value2}',
			'ui.formats.allowed_credits' => ({required Object minimum, required Object maximum, required Object selected}) => 'Allowed credits: ${minimum}–${maximum}  •  Selected: ${selected}',
			'ui.formats.capacity_remaining' => ({required Object value1, required Object value2, required Object value3}) => 'Capacity: ${value1}/${value2}  •  ${value3} seats remaining',
			'ui.formats.course_registration_summary' => ({required Object value1, required Object value2, required Object value3, required Object value4, required Object value5}) => '${value1} — ${value2} (${value3} cr) · ${value4}/${value5}',
			'ui.formats.credit_hours' => ({required Object value}) => '${value} credit hours',
			'ui.formats.prerequisite_required' => ({required Object value1, required Object value2}) => '🔒 Required: ${value1} — ${value2}',
			'ui.formats.professor_name' => ({required Object value}) => 'Professor: ${value}',
			'ui.formats.teaching_assistant_name' => ({required Object value}) => 'TA: ${value}',
			'ui.formats.system_alert' => ({required Object value}) => 'SYSTEM ALERT: ${value}',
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
			'ui.route_recovery.message' => 'This link needs to be opened from Horus.',
			'ui.route_recovery.return_to_horus' => 'Return to Horus',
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
			'academic_catalog.knowledge_areas' => 'Knowledge areas',
			'academic_catalog.practical_skills' => 'Practical skills',
			'academic_catalog.learning_activities' => 'Illustrative learning activities',
			'academic_catalog.career_directions' => 'Career directions',
			'academic_catalog.educational_note' => 'HORUS educational overview. These themes describe the discipline, not an official study plan or guaranteed career outcome.',
			'resource_errors.unauthorized' => 'Your sign-in could not be verified. Please sign in again.',
			'resource_errors.forbidden' => 'You do not have permission to complete this action.',
			'resource_errors.notFound' => 'The requested information could not be found.',
			'resource_errors.validation' => 'Some information is invalid. Review it and try again.',
			'resource_errors.conflict' => 'This change conflicts with the current record. Refresh and try again.',
			'resource_errors.network' => 'A network error occurred. Check your connection and try again.',
			'resource_errors.rateLimited' => 'Too many requests. Wait a moment and try again.',
			'resource_errors.server' => 'The service is temporarily unavailable. Try again later.',
			'resource_errors.unknown' => 'Something went wrong. Please try again.',
			'resource_errors.invalid_repository' => ({required Object label}) => 'Invalid repository ${label}.',
			'resource_errors.invalid_limit' => 'Invalid result limit.',
			'resource_errors.invalid_page' => 'Invalid page range.',
			'resource_errors.record_missing' => 'The requested record could not be found.',
			'resource_errors.invalid_link_duration' => 'Invalid file link duration.',
			'resource_errors.course_file_unavailable' => 'This course file is unavailable.',
			'resource_errors.upload_failed' => 'File upload could not be completed.',
			'resource_errors.unknown_name' => 'Unknown',
			'resource_errors.identifier_table' => 'table',
			'resource_errors.identifier_filter_column' => 'filter column',
			'resource_errors.identifier_order_column' => 'order column',
			'resource_errors.identifier_storage_bucket' => 'storage bucket',
			'registration_failures.registrationClosed' => 'Registration is closed.',
			'registration_failures.priorityWindowNotOpen' => 'Priority registration has not opened yet.',
			'registration_failures.prerequisiteMissing' => 'A required prerequisite is not satisfied.',
			'registration_failures.belowMinimumCredits' => 'The selected credits are below your minimum.',
			'registration_failures.belowPolicyMinimum' => ({required Object credits}) => 'Select at least ${credits} credit hours.',
			'registration_failures.abovePolicyMaximum' => ({required Object credits}) => 'Select no more than ${credits} credit hours.',
			'registration_failures.aboveMaximumCredits' => 'The selected courses exceed your credit limit.',
			'registration_failures.sectionFull' => 'This section has no remaining seats.',
			'registration_failures.groupMismatch' => 'The selected main group is no longer available.',
			'registration_failures.sectionMismatch' => 'The selected section is no longer available.',
			'registration_failures.scheduleConflict' => 'The published timetable contains a conflict. Contact academic affairs.',
			'registration_failures.alreadyRegistered' => 'Your registration is already locked for this semester.',
			'registration_failures.courseUnavailable' => 'One or more selected courses are unavailable.',
			'registration_failures.unauthorized' => 'Please sign in again to continue.',
			'registration_failures.forbidden' => 'You do not have permission to complete registration.',
			'registration_failures.conflict' => 'Registration changed. Refresh and review your selection.',
			'registration_failures.network' => 'Check your connection and try again.',
			'registration_failures.unknown' => 'Registration could not be completed. Try again.',
			'access.permission_requests' => 'Permission requests',
			'access.permission_requests_empty' => 'You have no permission requests.',
			'access.permission_request_draft' => 'Draft',
			'access.permission_request_submitted' => 'Submitted',
			'access.permission_request_withdrawn' => 'Withdrawn',
			'access.permission_request_expired' => 'Expired',
			'access.role_parent_add_for' => ({required Object role}) => 'Add ${role} as parent role',
			'access.role_parent_remove_for' => ({required Object role}) => 'Remove ${role} as parent role',
			'access.role_hierarchy' => 'Role inheritance',
			'access.role_parent_empty' => 'No eligible parent roles in this domain.',
			'access.role_parent_inherited' => 'Inherited',
			'access.role_parent_add' => 'Add parent role',
			'access.role_parent_remove' => 'Remove parent role',
			'access.role_catalog' => 'Role catalog',
			'access.role_catalog_empty' => 'No role definitions in this domain.',
			'access.role_catalog_next' => 'Next page',
			'access.role_catalog_previous' => 'Previous page',
			'access.role_catalog_active' => 'Active',
			'access.role_catalog_inactive' => 'Inactive',
			'access.transfer_title' => 'Platform ownership transfers',
			'access.transfer_request' => 'Request transfer',
			'access.transfer_accept' => 'Accept ownership',
			'access.transfer_cancel' => 'Cancel transfer',
			'access.transfer_request_description' => 'Enter the intended recipient’s verified account identifier. They must accept the request after verifying their authenticator.',
			'access.transfer_accept_description' => 'Accepting makes you the System Owner and removes the previous owner’s platform authority.',
			'access.transfer_cancel_description' => 'The recipient will no longer be able to accept this request.',
			'access.transfer_account_id' => 'Recipient account identifier',
			'access.transfer_account_invalid' => 'Enter a valid account identifier for a different account.',
			'access.transfer_incoming' => 'Incoming transfer',
			'access.transfer_outgoing' => 'Outgoing transfer',
			'access.transfer_pending' => 'Awaiting recipient',
			'access.transfer_accepted' => 'Accepted',
			'access.transfer_cancelled' => 'Cancelled',
			'access.transfer_expired' => 'Expired',
			'access.transfer_deadline' => ({required Object date}) => 'Expires ${date}',
			'access.verify_authenticator' => 'Verify authenticator',
			'access.authenticator' => 'Authenticator',
			'access.authenticator_code' => 'Authenticator code',
			'access.no_verified_authenticator' => 'No verified authenticator is available for this account.',
			'access.authenticator_failed' => 'Verification failed. Try a new code.',
			'access.create_role' => 'Create role',
			'access.create_role_inactive_description' => 'New roles are inactive until separately approved and assigned.',
			'access.technical_authority' => 'Technical authority',
			'access.academic_authority' => 'Academic authority',
			'access.role_domain' => 'Authority domain',
			'access.role_code' => 'Role identifier',
			'access.role_code_invalid' => 'Use 2–63 lowercase letters, numbers or underscores, starting with a letter. Choose a name other than system_owner.',
			'access.role_created' => 'The inactive role was created.',
			'access.role_step_up_required' => 'Creating roles requires a recently verified authenticator session.',
			'access.platform_authority' => 'Platform authority',
			'access.system_owner' => 'System Owner',
			'access.reviewer_requests' => 'Reviewer applications',
			'access.no_reviewer_requests' => 'You have no reviewer applications.',
			'access.reviewer_request_pending' => 'Submitted for review',
			'access.reviewer_request_withdrawn' => 'Withdrawn',
			'access.withdraw_title' => 'Withdraw application',
			'access.withdraw_confirmation' => 'Withdraw this reviewer application?',
			'access.withdraw_failed' => 'Withdrawal failed. Try again.',
			'access.previous_requests' => 'Previous applications',
			'access.next_requests' => 'Next applications',
			'access.title' => 'My Access',
			'access.subtitle' => 'Your current account roles and permission keys.',
			'access.roles_title' => 'Account roles',
			'access.permissions_title' => 'Current permission keys',
			'access.scope_title' => 'How access works',
			'access.scope_description' => 'Account roles and permission keys do not guarantee access to every record. The server checks each action and its scope. Formal academic authority requires separately verified institutional evidence.',
			'access.no_permissions' => 'No permission keys were returned for this account.',
			'access.unavailable_title' => 'Account access is unavailable',
			'access.unavailable_description' => 'Your account information must finish loading and pass the current access checks.',
			'academic_projects.workspace' => 'Academic projects',
			'academic_projects.new_project' => 'New project',
			'academic_projects.edit_project' => 'Edit draft',
			'academic_projects.available' => 'Available projects',
			'academic_projects.myTeams' => 'My teams',
			'academic_projects.invitations' => 'Invitations',
			'academic_projects.manage' => 'Manage projects',
			'academic_projects.search' => 'Search by project or course',
			'academic_projects.project_kind' => 'Project type',
			'academic_projects.all_types' => 'All types',
			'academic_projects.kind_course' => 'Course project',
			'academic_projects.kind_specialization' => 'Specialization project',
			'academic_projects.kind_graduation' => 'Graduation project',
			'academic_projects.kind_general' => 'General project',
			'academic_projects.study_level' => 'Academic level',
			'academic_projects.team_size' => 'Team size',
			'academic_projects.same_section' => 'Same group and section',
			'academic_projects.same_group' => 'Same group',
			'academic_projects.same_specialization' => 'Same specialization',
			'academic_projects.same_college' => 'Same college',
			'academic_projects.team_scope' => 'Team eligibility',
			'academic_projects.team_rules' => 'Team rules',
			'academic_projects.min_members' => 'Minimum members',
			'academic_projects.max_members' => 'Maximum members',
			'academic_projects.team_deadline' => 'Team formation deadline',
			'academic_projects.submission_deadline' => 'Submission deadline',
			'academic_projects.opens_at' => 'Opens at',
			'academic_projects.deadlines' => 'Dates and deadlines',
			'academic_projects.no_term' => 'No active semester is configured.',
			'academic_projects.no_projects' => 'No projects available.',
			'academic_projects.no_teams' => 'No teams yet.',
			'academic_projects.no_invitations' => 'No invitations yet.',
			'academic_projects.refresh' => 'Refresh',
			'academic_projects.expires' => 'Expires',
			'academic_projects.accept' => 'Accept',
			'academic_projects.decline' => 'Decline',
			'academic_projects.title_en' => 'English title',
			'academic_projects.title_ar' => 'Arabic title',
			'academic_projects.description' => 'Description',
			'academic_projects.academic_scope' => 'Academic scope',
			'academic_projects.course' => 'Course',
			'academic_projects.department' => 'Department',
			'academic_projects.program' => 'Study program',
			'academic_projects.all_programs' => 'All eligible programs',
			'academic_projects.requirements' => 'Requirements and instructions',
			'academic_projects.deliverables' => 'Deliverables',
			'academic_projects.deliverable_title' => 'Deliverable title',
			'academic_projects.deliverable_type' => 'Deliverable type',
			'academic_projects.type_text' => 'Text',
			'academic_projects.type_link' => 'HTTPS link',
			'academic_projects.type_file' => 'File',
			'academic_projects.required_field' => 'Required',
			'academic_projects.optional' => 'Optional',
			'academic_projects.add_deliverable' => 'Add deliverable',
			'academic_projects.remove' => 'Remove',
			'academic_projects.rubric' => 'Assessment rubric',
			'academic_projects.criterion' => 'Criterion',
			'academic_projects.points' => 'Maximum points',
			'academic_projects.add_criterion' => 'Add criterion',
			'academic_projects.invalid_configuration' => 'Check academic scope, team sizes, scores and deadline order.',
			'academic_projects.save_draft' => 'Save draft',
			'academic_projects.project_details' => 'Project details',
			'academic_projects.publish' => 'Publish project',
			'academic_projects.close_project' => 'Close project',
			'academic_projects.cancel_project' => 'Cancel project',
			'academic_projects.confirm_action' => 'Confirm this action before continuing.',
			'academic_projects.none' => 'None',
			'academic_projects.create_team' => 'Create team',
			'academic_projects.create_team_help' => 'Create your team, then invite eligible students by their university number.',
			'academic_projects.team_registration_closed' => 'Team formation is closed.',
			'academic_projects.team_name' => 'Team name',
			'academic_projects.minimum_met' => 'Minimum team size reached.',
			'academic_projects.minimum_not_met' => 'More accepted members are required.',
			'academic_projects.leader' => 'Team leader',
			'academic_projects.transfer_leader' => 'Transfer leadership',
			'academic_projects.remove_member' => 'Remove member',
			'academic_projects.invite_help' => 'Enter exact university student numbers, separated by commas or new lines. Invitations do not reserve seats.',
			'academic_projects.student_numbers' => 'University student numbers',
			'academic_projects.send_invites' => 'Send invitations',
			'academic_projects.invalid_student_numbers' => 'Enter 1–20 student numbers.',
			'academic_projects.team_full' => 'The team is full.',
			'academic_projects.lock' => 'Confirm and lock team',
			'academic_projects.disband' => 'Disband team',
			'academic_projects.leave' => 'Leave team',
			'academic_projects.revoke_invite' => 'Revoke invitation',
			'academic_projects.teams' => 'Teams',
			'academic_projects.submissions' => 'Submissions',
			'academic_projects.no_submissions' => 'No submissions yet.',
			'academic_projects.submit' => 'Submit project',
			'academic_projects.submit_revision' => 'Submit new version',
			'academic_projects.version' => 'Version',
			'academic_projects.grade' => 'Grade',
			'academic_projects.review' => 'Review submission',
			'academic_projects.feedback' => 'Feedback',
			'academic_projects.invalid_score' => 'Enter a score within the allowed range.',
			'academic_projects.https_required' => 'Enter a valid HTTPS link.',
			'academic_projects.file_not_available' => 'Required file uploads are not yet enabled. Contact the project supervisor.',
			'academic_projects.status_draft' => 'Draft',
			'academic_projects.status_published' => 'Published',
			'academic_projects.status_closed' => 'Closed',
			'academic_projects.status_cancelled' => 'Cancelled',
			'academic_projects.status_forming' => 'Forming',
			'academic_projects.status_locked' => 'Locked',
			'academic_projects.status_submitted' => 'Submitted',
			'academic_projects.status_disbanded' => 'Disbanded',
			'academic_projects.status_pending' => 'Pending',
			'academic_projects.status_accepted' => 'Accepted',
			'academic_projects.status_declined' => 'Declined',
			'academic_projects.status_revoked' => 'Revoked or no longer eligible',
			'academic_projects.status_expired' => 'Expired',
			'academic_projects.status_unavailable' => 'Student unavailable or not eligible',
			'academic_projects.status_rate_limited' => 'Invitation limit reached',
			'registration_receipt.request_submitted' => 'Registration request submitted',
			'registration_receipt.checking_request' => 'Checking whether the request was received. Do not submit again.',
			'registration_receipt.schedule_confirmed' => 'Timetable confirmed',
			'registration_receipt.schedule_waiting_payment' => 'Timetable selection is awaiting invoice payment.',
			'registration_receipt.schedule_payment_review' => 'Timetable is locked until payment review is complete.',
			'registration_receipt.schedule_finalization' => 'Payment received; waiting for final timetable confirmation.',
			'registration_receipt.schedule_hold_expired' => 'Timetable hold expired; existing registration request remains locked.',
			'registration_receipt.course_selection' => 'Course selection',
			'registration_receipt.selection_locked' => 'Submitted choices are locked for this semester.',
			'registration_receipt.timetable_selection' => 'Timetable selection',
			'registration_receipt.hold_help' => 'Contact academic affairs to resolve the existing invoice and registration request before taking further action.',
			'registration_receipt.view_invoice' => 'View invoice',
			'registration_receipt.check_status' => 'Check registration status',
			'registration_receipt.request_details' => 'Submitted registration details',
			'registration_receipt.credit_price' => 'Price per credit hour',
			'registration_receipt.submitted_at' => 'Submitted at',
			'registration_receipt.hold_expires' => 'Reservation expires',
			'registration_receipt.submitted_courses' => 'Submitted courses',
			_ => null,
		};
	}
}
