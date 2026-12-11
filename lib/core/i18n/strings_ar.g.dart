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
class TranslationsAr extends Translations with BaseTranslations<AppLocale, Translations> {
	/// You can call this constructor and build your own translation instance of this locale.
	/// Constructing via the enum [AppLocale.build] is preferred.
	TranslationsAr({Map<String, Node>? overrides, PluralResolver? cardinalResolver, PluralResolver? ordinalResolver, TranslationMetadata<AppLocale, Translations>? meta})
		: assert(overrides == null, 'Set "translation_overrides: true" in order to enable this feature.'),
		  $meta = meta ?? TranslationMetadata(
		    locale: AppLocale.ar,
		    overrides: overrides ?? {},
		    cardinalResolver: cardinalResolver,
		    ordinalResolver: ordinalResolver,
		  ),
		  super(cardinalResolver: cardinalResolver, ordinalResolver: ordinalResolver) {
		super.$meta.setFlatMapFunction($meta.getTranslation); // copy base translations to super.$meta
		$meta.setFlatMapFunction(_flatMapFunction);
	}

	/// Metadata for the translations of <ar>.
	@override final TranslationMetadata<AppLocale, Translations> $meta;

	/// Access flat map
	@override dynamic operator[](String key) => $meta.getTranslation(key) ?? super.$meta.getTranslation(key);

	late final TranslationsAr _root = this; // ignore: unused_field

	@override 
	TranslationsAr $copyWith({TranslationMetadata<AppLocale, Translations>? meta}) => TranslationsAr(meta: meta ?? this.$meta);

	// Translations
	@override late final _TranslationsRegistrationGroupEditorAr registration_group_editor = _TranslationsRegistrationGroupEditorAr._(_root);
	@override late final _TranslationsCommonAr common = _TranslationsCommonAr._(_root);
	@override late final _TranslationsNavigationAr navigation = _TranslationsNavigationAr._(_root);
	@override late final _TranslationsWelcomeAr welcome = _TranslationsWelcomeAr._(_root);
	@override late final _TranslationsOnboardingAr onboarding = _TranslationsOnboardingAr._(_root);
	@override late final _TranslationsAuthAr auth = _TranslationsAuthAr._(_root);
	@override late final _TranslationsHomeAr home = _TranslationsHomeAr._(_root);
	@override late final _TranslationsFeedAr feed = _TranslationsFeedAr._(_root);
	@override late final _TranslationsSettingsAr settings = _TranslationsSettingsAr._(_root);
	@override late final _TranslationsCollegesAr colleges = _TranslationsCollegesAr._(_root);
	@override late final _TranslationsTranscriptAr transcript = _TranslationsTranscriptAr._(_root);
	@override late final _TranslationsAcademicProgressAr academic_progress = _TranslationsAcademicProgressAr._(_root);
	@override late final _TranslationsGradesAr grades = _TranslationsGradesAr._(_root);
	@override late final _TranslationsSubjectResultsAr subject_results = _TranslationsSubjectResultsAr._(_root);
	@override late final _TranslationsActionPlanAr action_plan = _TranslationsActionPlanAr._(_root);
	@override late final _TranslationsCoursesAr courses = _TranslationsCoursesAr._(_root);
	@override late final _TranslationsCourseWorkspaceAr course_workspace = _TranslationsCourseWorkspaceAr._(_root);
	@override late final _TranslationsScheduleAr schedule = _TranslationsScheduleAr._(_root);
	@override late final _TranslationsExamScheduleAr exam_schedule = _TranslationsExamScheduleAr._(_root);
	@override late final _TranslationsAttendanceAr attendance = _TranslationsAttendanceAr._(_root);
	@override late final _TranslationsRegistrationAr registration = _TranslationsRegistrationAr._(_root);
	@override late final _TranslationsPaymentAr payment = _TranslationsPaymentAr._(_root);
	@override late final _TranslationsInvoicesAr invoices = _TranslationsInvoicesAr._(_root);
	@override late final _TranslationsNotificationsAr notifications = _TranslationsNotificationsAr._(_root);
	@override late final _TranslationsSupportAr support = _TranslationsSupportAr._(_root);
	@override late final _TranslationsSecurityAr security = _TranslationsSecurityAr._(_root);
	@override late final _TranslationsTutorialsAr tutorials = _TranslationsTutorialsAr._(_root);
	@override late final _TranslationsForumsAr forums = _TranslationsForumsAr._(_root);
	@override late final _TranslationsStaffRatingsAr staff_ratings = _TranslationsStaffRatingsAr._(_root);
	@override late final _TranslationsProfessorAr professor = _TranslationsProfessorAr._(_root);
	@override late final _TranslationsRolesAr roles = _TranslationsRolesAr._(_root);
	@override late final _TranslationsExtractedAr extracted = _TranslationsExtractedAr._(_root);
	@override late final _TranslationsAcademicAr academic = _TranslationsAcademicAr._(_root);
	@override late final _TranslationsEnrollmentAr enrollment = _TranslationsEnrollmentAr._(_root);
	@override late final _TranslationsSharedAr shared = _TranslationsSharedAr._(_root);
	@override late final _TranslationsStudentsAr students = _TranslationsStudentsAr._(_root);
	@override late final _TranslationsMessagingAr messaging = _TranslationsMessagingAr._(_root);
	@override late final _TranslationsGlassUiAr glass_ui = _TranslationsGlassUiAr._(_root);
	@override late final _TranslationsUiAr ui = _TranslationsUiAr._(_root);
	@override late final _TranslationsReferenceCopyAr reference_copy = _TranslationsReferenceCopyAr._(_root);
	@override late final _TranslationsAcademicCatalogAr academic_catalog = _TranslationsAcademicCatalogAr._(_root);
	@override late final _TranslationsResourceErrorsAr resource_errors = _TranslationsResourceErrorsAr._(_root);
	@override late final _TranslationsRegistrationFailuresAr registration_failures = _TranslationsRegistrationFailuresAr._(_root);
	@override late final _TranslationsAccessAr access = _TranslationsAccessAr._(_root);
	@override late final _TranslationsAcademicProjectsAr academic_projects = _TranslationsAcademicProjectsAr._(_root);
	@override late final _TranslationsRegistrationReceiptAr registration_receipt = _TranslationsRegistrationReceiptAr._(_root);
}

// Path: registration_group_editor
class _TranslationsRegistrationGroupEditorAr extends TranslationsRegistrationGroupEditorEn {
	_TranslationsRegistrationGroupEditorAr._(TranslationsAr root) : this._root = root, super.internal(root);

	final TranslationsAr _root; // ignore: unused_field

	// Translations
	@override String get edit_allocations => 'تعديل توزيع المقاعد';
	@override String get confirm_allocations => 'هل تريد حفظ توزيع المقاعد؟';
	@override String get allocations_saved => 'تم حفظ توزيع المقاعد.';
	@override String get capacity_below_occupancy => 'إحدى السعات أقل من عدد المقاعد المشغولة أو المحجوزة.';
	@override String get allocations_unavailable => 'تعذّر حفظ توزيع المقاعد.';
	@override String get edit_seats_help => 'حدّد سعة كل شعبة مع الحفاظ على استقلال المجموعة والشعب.';
	@override String section({required Object number}) => 'الشعبة ${number}';
	@override String remove_section({required Object number}) => 'إزالة الشعبة ${number}';
	@override String get section_name => 'اسم الشعبة';
	@override String get section_capacity => 'سعة الشعبة';
	@override String get sections => 'الشعب';
	@override String get section_help => 'أضف شعب المجموعة ووزّع جميع المقاعد المتاحة.';
	@override String get add_section => 'إضافة شعبة';
	@override String get split_evenly => 'توزيع بالتساوي';
	@override String allocation({required Object allocated, required Object total}) => 'المقاعد الموزعة: ${allocated} من ${total}';
	@override String get confirm => 'هل تريد إنشاء هذه المجموعة بالشعب والسعات المعروضة؟';
	@override String get created => 'تم إنشاء المجموعة الرئيسية.';
	@override String get issue_groupName => 'أدخل اسمًا للمجموعة من حرف واحد إلى ١٠٠ حرف.';
	@override String get issue_groupCapacity => 'أدخل عددًا صحيحًا موجبًا لسعة المجموعة.';
	@override String get issue_sectionCount => 'أضف من شعبة واحدة إلى ٢٠ شعبة.';
	@override String get issue_sectionName => 'أدخل اسمًا من حرف واحد إلى ١٠٠ حرف لكل شعبة.';
	@override String get issue_duplicateSection => 'يجب أن يكون اسم كل شعبة فريدًا.';
	@override String get issue_sectionCapacity => 'أدخل عددًا صحيحًا موجبًا لسعة كل شعبة.';
	@override String get issue_capacityTotal => 'يجب أن يكون مجموع سعات الشعب مساويًا لسعة المجموعة.';
}

// Path: common
class _TranslationsCommonAr extends TranslationsCommonEn {
	_TranslationsCommonAr._(TranslationsAr root) : this._root = root, super.internal(root);

	final TranslationsAr _root; // ignore: unused_field

	// Translations
	@override String get close => 'إغلاق';
	@override String get cancel => 'إلغاء';
	@override String get confirm => 'تأكيد';
	@override String get save => 'حفظ';
	@override String get back => 'رجوع';
}

// Path: navigation
class _TranslationsNavigationAr extends TranslationsNavigationEn {
	_TranslationsNavigationAr._(TranslationsAr root) : this._root = root, super.internal(root);

	final TranslationsAr _root; // ignore: unused_field

	// Translations
	@override String get more => 'المزيد';
	@override String get university => 'الجامعة';
	@override String get feed => 'المنشورات';
	@override String get messages => 'الرسائل';
	@override String get courses => 'المقررات';
	@override String get university_academic => 'الشؤون الأكاديمية';
	@override String get university_services => 'الخدمات';
	@override String get university_operations => 'العمليات المؤسسية';
	@override String get profile_identity => 'الهوية';
	@override String get profile_settings => 'الإعدادات';
	@override String get profile_security => 'الأمان';
	@override String get profile_help => 'المساعدة';
	@override String get view_profile => 'الملف الشخصي';
	@override String get digital_id => 'الهوية الرقمية';
	@override String get active_sessions => 'الجلسات النشطة';
	@override String get about => 'حول التطبيق';
	@override String get app_navigation => 'التنقل الرئيسي';
	@override String get destination_unavailable => 'هذا القسم غير متاح للصلاحيات الحالية.';
	@override String get advisor_assignments => 'إدارة المرشدين الأكاديميين';
	@override String get university_academic_records => 'السجلات الأكاديمية';
	@override String get university_finance => 'الشؤون المالية';
	@override String get university_directory => 'الكليات والأقسام';
	@override String get university_scheduling => _root.academic.schedule_builder;
	@override String get workspace => 'الداش بورد';
	@override String get workspaceIntro => 'خدماتك الجامعية، مرتبة حول دورك.';
	@override String get workspaceHint => 'اختر المساحة التي تريد العمل فيها. تظهر الخدمات وفق صلاحياتك الفعلية.';
	@override String get studentSpace => 'مساحة الطالب';
	@override String get teachingSpace => 'مساحة التدريس';
	@override String get advisingSpace => 'الإرشاد الأكاديمي';
	@override String get administrationSpace => 'الإدارة الأكاديمية';
	@override String get registrationSpace => 'التسجيل الأكاديمي';
	@override String get account => 'الحساب';
	@override String get expand => 'توسيع قائمة التنقل';
	@override String get collapse => 'طي قائمة التنقل';
	@override String get quickSearch => 'انتقل إلى صفحة';
	@override String get searchHint => 'ابحث عن صفحة أو خدمة…';
	@override String get communicationIntro => 'كل طرق التواصل، في مكان واضح.';
	@override String get communicationHint => 'تابع النقاشات والمنتديات المتاحة لحسابك.';
	@override String get forums => 'المنتديات الجامعية';
	@override String get openForums => 'استعراض المنتديات';
	@override String get overview => 'نظرة عامة';
	@override String get yourServices => 'خدماتك المتاحة';
	@override String get navigation => 'التنقل الرئيسي';
	@override String get homeIntro => 'يوم جديد، وفرص أقرب.';
	@override String get homeHint => 'تابع أخبار مجتمعك الجامعي وما يستحق اهتمامك.';
	@override String get noServices => 'لا توجد خدمات متاحة لهذا الحساب حاليًا.';
	@override String get backToSection => 'العودة إلى القسم';
	@override String get appearance => 'المظهر واللغة';
	@override String get dean => 'عميد الكلية';
	@override String get departmentHeads => 'رؤساء الأقسام';
	@override String get expandDashboard => 'توسيع لوحة التحكم';
	@override String get collapseDashboard => 'طي لوحة التحكم';
}

// Path: welcome
class _TranslationsWelcomeAr extends TranslationsWelcomeEn {
	_TranslationsWelcomeAr._(TranslationsAr root) : this._root = root, super.internal(root);

	final TranslationsAr _root; // ignore: unused_field

	// Translations
	@override String get title => 'مرحبا بك في حورس';
	@override String get subtitle => 'أنر عالمك باتصالات ذات مغزى.';
	@override String get get_started => 'ابدأ الآن';
	@override String get have_account => 'لدي حساب بالفعل';
	@override String get i_already_have_an_account => 'لدي حساب بالفعل';
	@override String get student_portal => 'بوابة حورس';
	@override String get welcome_to_the_smart_universit => 'مرحبا بكم في الجامعة الذكية';
}

// Path: onboarding
class _TranslationsOnboardingAr extends TranslationsOnboardingEn {
	_TranslationsOnboardingAr._(TranslationsAr root) : this._root = root, super.internal(root);

	final TranslationsAr _root; // ignore: unused_field

	// Translations
	@override late final _TranslationsOnboardingLanguageAr language = _TranslationsOnboardingLanguageAr._(_root);
	@override late final _TranslationsOnboardingFacultiesDirectoryAr faculties_directory = _TranslationsOnboardingFacultiesDirectoryAr._(_root);
	@override late final _TranslationsOnboardingStyleAr style = _TranslationsOnboardingStyleAr._(_root);
	@override late final _TranslationsOnboardingThemeAr theme = _TranslationsOnboardingThemeAr._(_root);
	@override String get you_can_switch_styles_later_in => 'يمكنك تبديل الأنماط لاحقًا في الإعدادات';
	@override String get select_the_lighting_that_suits => 'اختر الإضاءة التي تناسبك';
	@override String get title => 'الإعداد';
	@override String get high_performance_flat_solid_co => 'ألوان صلبة مسطحة عالية الأداء';
	@override String get modern_glass => 'الزجاج الحديث';
	@override String get you_can_change_this_later_in_s => 'يمكنك تغيير هذا لاحقًا في الإعدادات';
	@override String get almost_there_just_one_more_ste => 'تقريبا هناك! مجرد خطوة واحدة أخرى.';
	@override String get recommended => 'مُستَحسَن';
	@override String get choose_app_theme => 'اختر الموضوع الخاص بك';
	@override String get dark_mode => 'الوضع المظلم';
	@override String get choose_app_style => 'اختر نمط التطبيق الخاص بك';
	@override String get light_mode => 'وضع الضوء';
	@override String get choose_language => 'اختر لغتك';
	@override String get classic_solid => 'كلاسيكي';
	@override String get premium_frosted_glass_blur_eff => 'تأثير طمس زجاجي بلوري ممتاز';
}

// Path: auth
class _TranslationsAuthAr extends TranslationsAuthEn {
	_TranslationsAuthAr._(TranslationsAr root) : this._root = root, super.internal(root);

	final TranslationsAr _root; // ignore: unused_field

	// Translations
	@override late final _TranslationsAuthSplashAr splash = _TranslationsAuthSplashAr._(_root);
	@override late final _TranslationsAuthGuestRegistrationAr guest_registration = _TranslationsAuthGuestRegistrationAr._(_root);
	@override late final _TranslationsAuthAccessPendingAr access_pending = _TranslationsAuthAccessPendingAr._(_root);
	@override late final _TranslationsAuthLoginAr login = _TranslationsAuthLoginAr._(_root);
	@override late final _TranslationsAuthForgotPasswordAr forgot_password = _TranslationsAuthForgotPasswordAr._(_root);
	@override String get back => 'خلف';
	@override String get choose_account_recovery_method => 'اختر طريقة استرداد الحساب';
	@override late final _TranslationsAuthPasswordPolicyAr password_policy = _TranslationsAuthPasswordPolicyAr._(_root);
	@override late final _TranslationsAuthRecoveryAr recovery = _TranslationsAuthRecoveryAr._(_root);
	@override late final _TranslationsAuthExperienceAr experience = _TranslationsAuthExperienceAr._(_root);
}

// Path: home
class _TranslationsHomeAr extends TranslationsHomeEn {
	_TranslationsHomeAr._(TranslationsAr root) : this._root = root, super.internal(root);

	final TranslationsAr _root; // ignore: unused_field

	// Translations
	@override late final _TranslationsHomeTabsAr tabs = _TranslationsHomeTabsAr._(_root);
	@override String get prof => 'أستاذ';
	@override String get home => 'الرئيسية';
	@override String get student_portal => 'بوابة الطالب';
	@override String get student => 'طالب';
	@override String get colleges => 'الكليات';
	@override String get faculty_portal => 'بوابة الكلية';
	@override String get post_text => 'نص';
	@override String get post_image => 'صورة';
	@override String get post_announcement => 'إعلان';
}

// Path: feed
class _TranslationsFeedAr extends TranslationsFeedEn {
	_TranslationsFeedAr._(TranslationsAr root) : this._root = root, super.internal(root);

	final TranslationsAr _root; // ignore: unused_field

	// Translations
	@override String get likes => 'إعجابات';
	@override String get caption_sample => 'هذا مثال لشرح المنشور';
	@override String get hours_ago => 'منذ ساعتين';
	@override String get title => 'المنشورات';
	@override String get latestUpdates => 'آخر التحديثات';
	@override String get searchUnavailable => 'البحث في المنشورات غير متاح حالياً';
	@override String get filterUnavailable => 'تصفية المنشورات غير متاحة حالياً';
	@override String get createPost => 'إنشاء منشور';
	@override String get addImage => 'إضافة صور';
	@override String get addVideo => 'إضافة فيديو';
	@override String get emptyTitle => 'لا توجد منشورات بعد';
	@override String get emptyMessage => 'كن أول من يشارك شيئاً مع مجتمع الجامعة.';
	@override String get officialAnnouncement => 'إعلان رسمي';
	@override String get userFallback => 'مستخدم';
	@override String get collegeFallback => 'الكلية';
	@override String get showMore => 'عرض المزيد';
	@override String get showLess => 'عرض أقل';
	@override String get like => 'إعجاب';
	@override String get comment => 'تعليق';
	@override String get comments => 'تعليقات';
	@override String commentCount({required Object count}) => 'التعليقات: ${count}';
	@override String get shareUnavailable => 'المشاركة غير متاحة حالياً';
	@override String get nonAuthorOptionsUnavailable => 'خيارات هذا المنشور غير متاحة.';
	@override String get share => 'مشاركة';
	@override String get mediaUnavailable => 'الوسائط غير متاحة';
	@override String get openMedia => 'فتح الوسائط';
	@override String get deletePostTitle => 'حذف المنشور؟';
	@override String get deletePostConfirmation => 'هل تريد بالتأكيد حذف هذا المنشور؟';
	@override String get commentsTitle => 'التعليقات';
	@override String get noComments => 'لا توجد تعليقات بعد';
	@override String get firstComment => 'كن أول من يعلق.';
	@override String get addComment => 'أضف تعليقاً';
	@override String get submitComment => 'إرسال التعليق';
	@override String get shareThoughts => 'شارك تحديثاً مع مجتمع الجامعة…';
	@override String get roleRector => 'رئيس الجامعة';
	@override String get roleDean => 'عميد';
	@override String get roleProfessor => 'أستاذ';
	@override String get roleTa => 'معيد';
	@override String get roleStudent => 'طالب';
	@override String get postingAsAnnouncement => 'النشر كإعلان رسمي';
	@override String get publicAudience => 'عام';
	@override String get asCollege => 'باسم الكلية';
	@override String get mention => 'ذكر';
	@override String get chooseCollege => 'اختر كلية';
	@override String get department => 'القسم';
	@override String get manualLinkHint => 'الصق رابطاً';
	@override String get contentHint => 'شارك تحديثاً مع مجتمع الجامعة…';
	@override String get addToPost => 'إضافة إلى المنشور';
	@override String get discardPostTitle => 'هل تريد تجاهل المنشور؟';
	@override String get discardPostMessage => 'ستفقد المسودة.';
	@override String get discardPostAction => 'تجاهل';
	@override String get invalidPostLink => 'أدخل رابطًا صالحًا يبدأ بـ http أو https.';
	@override String get postUploadFailed => 'تعذر رفع الوسائط. يرجى المحاولة مجددًا.';
	@override String get filterPhotos => 'الصور';
	@override String get filterVideos => 'الفيديوهات';
	@override String get filterLinks => 'الروابط';
	@override String get postMediaTooLarge => 'يجب ألا يتجاوز حجم كل مرفق 15 ميغابايت.';
}

// Path: settings
class _TranslationsSettingsAr extends TranslationsSettingsEn {
	_TranslationsSettingsAr._(TranslationsAr root) : this._root = root, super.internal(root);

	final TranslationsAr _root; // ignore: unused_field

	// Translations
	@override String get title => 'الإعدادات';
	@override late final _TranslationsSettingsSectionsAr sections = _TranslationsSettingsSectionsAr._(_root);
	@override late final _TranslationsSettingsTilesAr tiles = _TranslationsSettingsTilesAr._(_root);
	@override late final _TranslationsSettingsMessagesAr messages = _TranslationsSettingsMessagesAr._(_root);
	@override String get about_app => 'حول التطبيق';
	@override String get university => 'جامعة حورس';
	@override String get user => 'مستخدم';
	@override String get horus_university => 'جامعة حورس – مصر';
	@override String get developer => 'المطور';
	@override String get platform => 'منصة';
	@override String get horus_app_description => 'حورس هو التطبيق الرسمي للخدمات الأكاديمية والحياة الجامعية.';
	@override String get backend => 'الخلفية';
	@override String get change_password => 'تغيير كلمة المرور';
	@override String get passwords_do_not_match => 'كلمات المرور غير متطابقة';
	@override String get enter_your_new_password => 'أدخل كلمة المرور الجديدة أدناه';
	@override String get confirm_password => 'تأكيد كلمة المرور';
	@override String get privacy_policy => 'سياسة الخصوصية';
	@override String get password_changed_successfully => 'تم تغيير كلمة المرور بنجاح';
	@override String get new_password => 'كلمة المرور الجديدة';
	@override String get please_fill_all_fields => 'يرجى ملء جميع الحقول';
	@override String get last_updated_february_2026 => 'آخر تحديث: فبراير 2026';
	@override String get edit_profile => 'تحرير الملف الشخصي';
	@override String get role => 'دور';
	@override String get phone => 'هاتف';
	@override String get email => 'بريد إلكتروني';
	@override String get bio => 'السيرة الذاتية';
	@override String get full_name => 'الاسم الكامل';
	@override String get update_your_info_and_contact_d => 'قم بتحديث معلوماتك وتفاصيل الاتصال بك';
	@override String get change_password_and_security_l => 'تغيير كلمة المرور ومستوى الأمان';
	@override String get save => 'يحفظ';
	@override String get forgot_password => 'هل نسيت كلمة السر';
	@override String get send_password_recovery_link_to => 'أرسل رابط استعادة كلمة المرور إلى بريدك الإلكتروني';
	@override String get toggle_between_dark_and_light_ => 'التبديل بين الوضع الداكن والخفيف';
	@override String get control_the_types_of_incoming_ => 'التحكم في أنواع الإخطارات الواردة';
	@override String get current_glass_design => 'الحالي: تصميم الزجاج';
	@override String get disable_complex_visual_effects => 'قم بتعطيل التأثيرات المرئية المعقدة للحصول على أداء أفضل';
	@override String get current_classic_design => 'الحالي: تصميم كلاسيكي';
	@override String get test_notification_successful => 'تم إرسال إشعار الاختبار بنجاح!';
	@override String get battery_saver_mode => 'وضع توفير البطارية';
	@override String get switch_style => 'تبديل النمط';
	@override String get send_a_test_notification => 'إرسال إشعار الاختبار';
	@override String get version_details_and_developers => 'تفاصيل الإصدار ومعلومات المطور';
	@override String get terms_and_rules_for_data_usage => 'شروط وقواعد استخدام البيانات';
	@override String get help_support_center => 'مركز المساعدة والدعم';
	@override String get select_app_language => 'حدد لغة التطبيق';
	@override String get deutsch => 'الألمانية';
	@override String get dynamic_val => 'متحرك';
	@override String get contact_us_to_resolve_any_issu => 'اتصل بنا لحل أي مشكلة';
	@override String get kSwitch => 'يُحوّل';
	@override String get switch_label => 'يُحوّل';
}

// Path: colleges
class _TranslationsCollegesAr extends TranslationsCollegesEn {
	_TranslationsCollegesAr._(TranslationsAr root) : this._root = root, super.internal(root);

	final TranslationsAr _root; // ignore: unused_field

	// Translations
	@override late final _TranslationsCollegesDetailsAr details = _TranslationsCollegesDetailsAr._(_root);
	@override String get applied_health_sciences => 'كلية تكنولوجيا العلوم الصحية التطبيقية';
	@override String get business_administration => 'كلية إدارة الأعمال';
	@override String get dentistry => 'كلية طب الفم والأسنان';
	@override String get engineering => 'كلية الهندسة';
	@override String get fine_arts => 'كلية الفنون الجميلة';
	@override String get human_medicine => 'كلية الطب البشري';
	@override String get linguistics => 'كلية الألسن والترجمة';
	@override String get pharmacy => 'كلية الصيدلة';
	@override String get physical_therapy => 'كلية العلاج الطبيعي';
	@override String get ai => 'كلية الذكاء الاصطناعي';
	@override late final _TranslationsCollegesDepartmentsAr departments = _TranslationsCollegesDepartmentsAr._(_root);
}

// Path: transcript
class _TranslationsTranscriptAr extends TranslationsTranscriptEn {
	_TranslationsTranscriptAr._(TranslationsAr root) : this._root = root, super.internal(root);

	final TranslationsAr _root; // ignore: unused_field

	// Translations
	@override String get title => 'السجل الأكاديمي';
	@override late final _TranslationsTranscriptOverviewAr overview = _TranslationsTranscriptOverviewAr._(_root);
	@override late final _TranslationsTranscriptSemesterAr semester = _TranslationsTranscriptSemesterAr._(_root);
	@override late final _TranslationsTranscriptCourseAr course = _TranslationsTranscriptCourseAr._(_root);
}

// Path: academic_progress
class _TranslationsAcademicProgressAr extends TranslationsAcademicProgressEn {
	_TranslationsAcademicProgressAr._(TranslationsAr root) : this._root = root, super.internal(root);

	final TranslationsAr _root; // ignore: unused_field

	// Translations
	@override String get title => 'التقدم الدراسي';
	@override String get completion => 'نسبة إنجاز الدرجة العلمية';
	@override String get total_credits => 'إجمالي الساعات';
	@override late final _TranslationsAcademicProgressCategoriesAr categories = _TranslationsAcademicProgressCategoriesAr._(_root);
	@override late final _TranslationsAcademicProgressStatusAr status = _TranslationsAcademicProgressStatusAr._(_root);
}

// Path: grades
class _TranslationsGradesAr extends TranslationsGradesEn {
	_TranslationsGradesAr._(TranslationsAr root) : this._root = root, super.internal(root);

	final TranslationsAr _root; // ignore: unused_field

	// Translations
	@override String get title => 'الدرجات';
	@override String get summary => 'ملخص الدرجات';
	@override String get cumulative_gpa => 'المعدل التراكمي';
	@override String get gpa => 'المعدل الفصلي';
	@override String get credits => 'ساعات';
	@override String get grade_point => 'النقاط';
	@override String get letter_grade => 'التقدير';
}

// Path: subject_results
class _TranslationsSubjectResultsAr extends TranslationsSubjectResultsEn {
	_TranslationsSubjectResultsAr._(TranslationsAr root) : this._root = root, super.internal(root);

	final TranslationsAr _root; // ignore: unused_field

	// Translations
	@override String get title => 'نتائج المواد';
	@override String get midterm => 'منتصف الفصل';
	@override String get kFinal => 'الاختبار النهائي';
	@override String get practical => 'العملي';
	@override String get activities => 'أعمال الفصل';
	@override String get total => 'المجموع الكلي';
}

// Path: action_plan
class _TranslationsActionPlanAr extends TranslationsActionPlanEn {
	_TranslationsActionPlanAr._(TranslationsAr root) : this._root = root, super.internal(root);

	final TranslationsAr _root; // ignore: unused_field

	// Translations
	@override String get title => 'الخطة الدراسية';
	@override String get roadmap => 'خريطة المقررات';
	@override String get year_1 => 'السنة الأولى';
	@override String get year_2 => 'السنة الثانية';
	@override String get year_3 => 'السنة الثالثة';
	@override String get year_4 => 'السنة الرابعة';
	@override late final _TranslationsActionPlanStatusAr status = _TranslationsActionPlanStatusAr._(_root);
}

// Path: courses
class _TranslationsCoursesAr extends TranslationsCoursesEn {
	_TranslationsCoursesAr._(TranslationsAr root) : this._root = root, super.internal(root);

	final TranslationsAr _root; // ignore: unused_field

	// Translations
	@override String get title => 'مقرراتي';
	@override String get no_courses_available => 'لا توجد مقررات متاحة حالياً.';
	@override String get enrolled => 'المسجلة';
	@override String get available => 'المتاحة';
	@override String get instructor => 'المحاضر';
	@override String get schedule => 'الموعد';
}

// Path: course_workspace
class _TranslationsCourseWorkspaceAr extends TranslationsCourseWorkspaceEn {
	_TranslationsCourseWorkspaceAr._(TranslationsAr root) : this._root = root, super.internal(root);

	final TranslationsAr _root; // ignore: unused_field

	// Translations
	@override String get course_day => 'يوم المقرر';
	@override String get scheduled_session => 'لقاء مجدول';
	@override String get choose_session => 'اختر لقاءً مجدولًا';
	@override String get message_session_professor => 'راسل أستاذ الجلسة';
	@override String get no_sessions => 'لا توجد لقاءات مسندة إليك في هذا التاريخ.';
	@override String get session_time_zone => 'الأوقات حسب التوقيت المحلي للقاهرة.';
	@override String get session_not_started => 'يتاح تسجيل الحضور عند بدء اللقاء.';
	@override String get overview => 'نظرة عامة';
	@override String get posts => 'المنشورات والإعلانات';
	@override String get materials => 'المحتوى التعليمي';
	@override String get assignments => 'الواجبات';
	@override String get attendance => 'الحضور';
	@override String get grades => 'الدرجات';
	@override String get schedule => 'جدول المقرر';
	@override String get exams => 'اختبارات المقرر';
	@override String get people => 'الأشخاص';
	@override String get groups => 'المجموعات والشعب';
	@override String get not_available => 'هذا القسم من المقرر غير متاح في الإصدار الحالي.';
	@override String get access_denied => 'المقرر غير متاح أو ليس لديك صلاحية الوصول إليه.';
	@override String get no_announcements => 'لا توجد إعلانات لهذا المقرر بعد.';
	@override String get no_materials => 'لا توجد مواد لهذا المقرر بعد.';
	@override String get no_schedule => 'لا توجد محاضرات مجدولة لهذا المقرر في الفصل الحالي.';
	@override String get no_exams => 'لا توجد اختبارات مجدولة لهذا المقرر في الفصل الحالي.';
	@override String get upload_material => 'رفع مادة';
	@override String get draft_folders => 'مجلدات المسودات';
	@override String get new_folder => 'مجلد جديد';
	@override String get material_audience => 'الجمهور';
	@override String get material_audience_course => 'جميع الطلاب المسجلين';
	@override String get material_choose_section => 'اختر شعبة';
	@override String get material_choose_group => 'اختر مجموعة';
	@override String get material_choose_student => 'اختر طالبًا';
	@override String get material_recipient_search => 'ابحث عن المستفيدين المؤهلين';
	@override String get material_clear_recipient => 'مسح اختيار المستلم';
	@override String material_selected_recipients({required Object count}) => 'المستلمون المحددون (${count})';
	@override String get material_no_matching_recipients => 'لم يتم العثور على مستفيدين مؤهلين';
	@override String get material_inherited_audience => 'يرث هذا المجلد جمهور المجلد الأصل.';
	@override String get material_restore_file => 'استعادة الملف';
	@override String get material_replace_file => 'استبدال الملف';
	@override String get material_version_history => 'سجل الإصدارات';
	@override String get material_file_details => 'تفاصيل الملف';
	@override String get material_file_available => 'متاح منذ';
	@override String get material_file_modified => 'آخر تعديل';
	@override String get material_file_scope_section => 'الشعبة الدراسية';
	@override String get material_file_scope_group => 'مجموعة التسجيل';
	@override String get material_file_scope_student => 'الطلاب المحددون';
	@override String get material_file_scope_private => 'خاص بمن رفع الملف';
	@override String get material_no_previous_versions => 'لا توجد إصدارات سابقة لهذا الملف.';
	@override String get material_replace_help => 'اختر ملفًا بالتنسيق نفسه. ينتقل الإصدار السابق إلى الأرشيف بعد التحقق.';
	@override String get material_replace_same_format => 'اختر ملفًا بديلًا بالتنسيق نفسه.';
	@override String get material_replace_video_pending => 'استأنف نقل الفيديو الآخر في هذا المجلد أو ألغِه قبل اختيار بديل.';
	@override String get material_restore_folder => 'استعادة المجلد';
	@override String get material_delete_notice => 'حذف هذا الملف من مواد المقرر والأرشيف؟';
	@override String get material_assign_audience => 'تعيين الجمهور';
	@override String get material_find_folders => 'البحث في مجلدات المواد';
	@override String get material_show_folder_grid => 'عرض المجلدات في شبكة';
	@override String get material_show_folder_list => 'عرض المجلدات في قائمة';
	@override String get material_find_content => 'البحث في الملفات والمجلدات';
	@override String get material_sort => 'ترتيب المواد';
	@override String get material_filter => 'التصفية حسب نوع الملف';
	@override String get material_filter_all => 'كل أنواع الملفات';
	@override String get material_filter_image => 'الصور';
	@override String get material_filter_video => 'الفيديوهات';
	@override String get material_filter_document => 'المستندات';
	@override String get material_search_empty => 'لا توجد مواد مطابقة';
	@override String get material_legacy_audience_note => 'اختر من يمكنه قراءة الملفات المعتمدة في هذا المجلد ومجلداته الفرعية. يبقى المجلد خاصًا حتى تعيين الجمهور.';
	@override String get folder_name => 'اسم المجلد';
	@override String get no_draft_folders => 'لا توجد مجلدات مسودات هنا.';
	@override String get draft_files => 'ملفات المسودة';
	@override String get no_draft_files => 'لا توجد ملفات في هذا المجلد.';
	@override String get rename_draft => 'إعادة تسمية';
	@override String get draft_move => 'نقل';
	@override String get draft_move_destination => 'اختر الوجهة';
	@override String get draft_move_here => 'نقل إلى هنا';
	@override String get draft_copy => 'نسخ';
	@override String get draft_copy_here => 'نسخ إلى هنا';
	@override String get draft_copy_folder => 'نسخ المجلد';
	@override String get draft_archive => 'الأرشيف';
	@override String get draft_select_items => 'تحديد العناصر';
	@override String get draft_cancel_selection => 'إلغاء التحديد';
	@override String get draft_show_archive => 'عرض الأرشيف';
	@override String get draft_show_active => 'عرض العناصر النشطة';
	@override String get draft_archive_selected => 'أرشفة المحدد';
	@override String get draft_restore_selected => 'استعادة المحدد';
	@override String get draft_archive_empty => 'لا توجد عناصر مؤرشفة هنا.';
	@override String get draft_folder_copy_into_source => 'اختر وجهة خارج هذا المجلد.';
	@override String get draft_folder_copy_limit => 'يمكن نسخ 200 مجلد و1,000 ملف في المرة الواحدة. اختر مجلدًا أصغر.';
	@override String get draft_move_cycle => 'لا يمكن نقل مجلد إلى نفسه أو إلى أحد مجلداته الفرعية.';
	@override String get upload_draft_video => 'رفع مسودة فيديو';
	@override String get choose_draft_video => 'اختر فيديو بصيغة MP4';
	@override String get draft_video_size_error => 'اختر فيديو لا يزيد حجمه عن 50 ميبيبايت.';
	@override String get draft_video_format_error => 'اختر فيديو MP4 سليمًا بترميز H.264.';
	@override String get draft_video_discard => 'إلغاء الرفع نهائيًا';
	@override String get draft_video_discard_confirm => 'هل تريد إلغاء رفع الفيديو المعلّق نهائيًا؟';
	@override String get draft_video_pause => 'إيقاف الرفع مؤقتًا';
	@override String get draft_video_resume => 'استئناف الرفع';
	@override String get draft_video_reselect => 'اختر ملف MP4 الأصلي مرة أخرى';
	@override String get draft_video_source_changed => 'يختلف هذا الملف عن الفيديو الأصلي. اختر الملف الأصلي لاستئناف الرفع.';
	@override String get draft_video_verifying => 'جارٍ التحقق من الفيديو…';
	@override String get draft_search_files => 'ابحث في ملفات المسودة';
	@override String get draft_close_search => 'إغلاق البحث والترتيب';
	@override String get draft_clear_search => 'مسح البحث';
	@override String get draft_sort_files => 'ترتيب عناصر المسودة';
	@override String get draft_sort_recent => 'الأحدث';
	@override String get draft_sort_title => 'العنوان';
	@override String get draft_search_empty => 'لا توجد ملفات مسودة مطابقة';
	@override String get draft_sort_type => 'نوع الملف';
	@override String get draft_sort_size => 'حجم الملف';
	@override String get draft_sort_modified => 'تاريخ التعديل';
	@override String get draft_sort_created => 'تاريخ الإنشاء';
	@override String get draft_folder_search_empty => 'لا توجد مجلدات مسودة مطابقة';
	@override String get draft_search_folders => 'ابحث في مجلدات المسودة';
	@override String get upload_draft_pdf => 'رفع PDF للمسودة';
	@override String get upload_draft_text => 'رفع مستند نصي';
	@override String get choose_draft_text => 'اختر ملف TXT أو CSV أو Markdown';
	@override String get material_batch_upload => 'رفع عدة ملفات';
	@override String get material_batch_choose => 'اختيار صور وملفات PDF ومستندات نصية';
	@override String get material_batch_unsupported => 'نوع الملف غير مدعوم للرفع الجماعي.';
	@override String get material_batch_uploaded => 'تم الرفع';
	@override String get material_batch_queued => 'في قائمة الانتظار';
	@override String get material_batch_stop => 'التوقف بعد الملف الحالي';
	@override String get material_batch_continue => 'متابعة الملفات المتبقية';
	@override String get draft_text_format_error => 'اختر مستند TXT أو CSV أو Markdown صالحًا بترميز UTF-8.';
	@override String get draft_text_size_error => 'يجب ألا يزيد حجم المستند النصي عن 512 كيلوبايت.';
	@override String get preview_draft_text => 'معاينة المستند النصي';
	@override String get draft_text_preview_truncated => 'تُعرض بداية المستند. نزّله لقراءة الباقي.';
	@override String get draft_text_preview_empty => 'لا تحتوي هذه المعاينة على نص مرئي.';
	@override String get choose_draft_pdf => 'اختر مستند PDF';
	@override String get draft_pdf_size_error => 'اختر مستند PDF غير فارغ بحجم لا يتجاوز 5 ميغابايت.';
	@override String get draft_pdf_format_error => 'اختر مستند PDF صالحًا.';
	@override String get upload_draft_image => 'رفع صورة للمسودة';
	@override String get choose_draft_image => 'اختر PNG أو JPEG أو WebP ثابتة';
	@override String get draft_image_size_error => 'اختر صورة غير فارغة بحجم لا يتجاوز 5 ميغابايت.';
	@override String get draft_image_format_error => 'اختر صورة PNG أو JPEG أو WebP ثابتة صالحة.';
	@override String get folder_save_failed => 'تعذر إنشاء المجلد. تحقق من الاسم وحاول مجددًا.';
	@override String get legacy_scope_notice => 'تستخدم شاشات الإدارة الحالية نطاق ملفك التدريسي ولا تصفي السجلات حسب هذا المقرر بعد.';
	@override String course_enrollment_count({required Object count}) => 'الطلاب المسجلون في هذا المقرر (${count})';
	@override String get registered_section => 'المجموعة والشعبة المسجل بهما';
	@override String get exam_midterm => 'اختبار منتصف الفصل';
	@override String get exam_final => 'الاختبار النهائي';
	@override String get exam_quiz => 'اختبار قصير';
	@override String get exam_makeup => 'اختبار تعويضي';
	@override String get exam_unknown => 'اختبار';
	@override String get no_courses => 'لا توجد مقررات متاحة لحسابك حالياً.';
	@override late final _TranslationsCourseWorkspaceS2GradesAr s2_grades = _TranslationsCourseWorkspaceS2GradesAr._(_root);
	@override String get open_material => 'فتح الملف';
	@override String get preview_image => 'معاينة الصورة';
	@override String get preview_pdf => 'معاينة ملف PDF';
	@override String get pdf_preview_error => 'تعذّر فتح ملف PDF.';
	@override String get pdf_go_to_page => 'الانتقال إلى صفحة';
	@override String get pdf_search => 'البحث في ملف PDF';
	@override String pdf_page_count({required Object current, required Object total}) => 'صفحة ${current} من ${total}';
	@override String get pdf_zoom_in => 'تكبير';
	@override String get pdf_zoom_out => 'تصغير';
	@override String get pdf_fit_page => 'ملاءمة الصفحة';
	@override String get pdf_fit_width => 'ملاءمة العرض';
	@override String get pdf_no_match => 'لا توجد نتائج مطابقة في ملف PDF.';
	@override String get pdf_invalid_input => 'أدخل قيمة صالحة.';
	@override String get preview_video => 'معاينة الفيديو';
	@override String get video_volume => 'مستوى صوت الفيديو';
	@override String get video_exit_fullscreen => 'الخروج من ملء الشاشة';
	@override String get download_material => 'تنزيل الملف';
	@override String get file_action_failed => 'تعذر فتح الملف أو تنزيله. حاول مجددًا.';
}

// Path: schedule
class _TranslationsScheduleAr extends TranslationsScheduleEn {
	_TranslationsScheduleAr._(TranslationsAr root) : this._root = root, super.internal(root);

	final TranslationsAr _root; // ignore: unused_field

	// Translations
	@override String get title => 'جدول المحاضرات';
	@override String get daily_title => 'الجدول اليومي';
	@override String get no_lectures => 'لا توجد محاضرات اليوم';
	@override String get full_week => 'الأسبوع كاملًا';
	@override String get day_cards => 'بطاقات الأيام';
	@override String get empty_day => 'لا توجد محاضرات أو سكاشن';
	@override String get time => 'الوقت';
	@override String get room => 'القاعة';
	@override String get monday => 'الاثنين';
	@override String get tuesday => 'الثلاثاء';
	@override String get wednesday => 'الأربعاء';
	@override String get thursday => 'الخميس';
	@override String get friday => 'الجمعة';
	@override String get saturday => 'السبت';
	@override String get sunday => 'الأحد';
	@override String get instructor => 'المحاضر';
	@override String get doctor => 'د.';
	@override String get supervision => 'إشراف';
	@override String get type_lecture => 'محاضرة';
	@override String get type_section => 'سكشن';
	@override String get status_active => 'قادمة';
	@override String get status_started => 'بدأت';
	@override String get status_cancelled => 'ملغاة';
	@override String get status_online => 'أونلاين';
	@override String get status_substitute => 'دكتور بديل';
	@override String get morning => 'صباحي';
	@override String get afternoon => 'مسائي';
	@override String get evening => 'ليلي';
	@override String get all_periods => 'كل الفترات';
	@override String get floor => 'الدور';
	@override String get direction => 'الاتجاه';
	@override String get east => 'شرق';
	@override String get west => 'غرب';
	@override String get south => 'جنوب';
	@override String get north => 'شمال';
	@override String get service_unavailable => 'خدمة الجدول تحتاج إلى تحديث. تواصل مع دعم الجامعة إذا استمرت المشكلة بعد إعادة المحاولة.';
	@override String get upcoming_exam => 'الامتحان القادم';
}

// Path: exam_schedule
class _TranslationsExamScheduleAr extends TranslationsExamScheduleEn {
	_TranslationsExamScheduleAr._(TranslationsAr root) : this._root = root, super.internal(root);

	final TranslationsAr _root; // ignore: unused_field

	// Translations
	@override String get title => 'جدول الامتحانات';
	@override String get date => 'التاريخ';
	@override String get duration => 'المدة';
	@override String get seat => 'رقم الجلوس';
}

// Path: attendance
class _TranslationsAttendanceAr extends TranslationsAttendanceEn {
	_TranslationsAttendanceAr._(TranslationsAr root) : this._root = root, super.internal(root);

	final TranslationsAr _root; // ignore: unused_field

	// Translations
	@override String get title => 'إحصائيات الحضور';
	@override String get page_scope => 'إحصاءات هذه الصفحة';
	@override String get present => 'حاضر';
	@override String get absent => 'غائب';
	@override String get late => 'متأخر';
	@override String get ratio => 'نسبة الحضور';
	@override late final _TranslationsAttendanceSubjectsAr subjects = _TranslationsAttendanceSubjectsAr._(_root);
	@override String get excused => 'بعذر';
	@override String get unknown => 'غير متاح';
}

// Path: registration
class _TranslationsRegistrationAr extends TranslationsRegistrationEn {
	_TranslationsRegistrationAr._(TranslationsAr root) : this._root = root, super.internal(root);

	final TranslationsAr _root; // ignore: unused_field

	// Translations
	@override String get title => 'التسجيل الأكاديمي';
	@override String get submit => 'إرسال طلب التسجيل';
	@override String get enrolled_credits => 'الساعات المسجلة';
	@override String get step1_title => 'الخطوة ١: اختر المجموعة الرئيسية';
	@override String get step1_subtitle => 'اختر المجموعة التي ترغب بالتسجيل فيها لهذا الفصل الدراسي.';
	@override String group_label({required Object group}) => 'المجموعة ${group}';
	@override String get main_cohort => 'تسجيل المجموعة الرئيسية';
	@override String get step2_title => 'الخطوة ٢: اختر القسم الفرعي (السكشن)';
	@override String step2_subtitle({required Object group}) => 'المجموعة المختارة: ${group}. الآن اختر السكشن العملي والتطبيقي.';
	@override String section_label({required Object section}) => 'سكشن ${section}';
	@override String get labs_sessions => 'المعامل والدروس العملية';
	@override String get step3_title => 'الخطوة ٣: تأكيد التسجيل';
	@override String get review => 'مراجعة خياراتك';
	@override String get semester => 'الفصل';
	@override String get group => 'المجموعة';
	@override String get section => 'السكشن';
	@override String get auto_registered => 'المقررات التي سيتم تسجيلها تلقائياً:';
	@override String credits_count({required Object credits}) => '${credits} ساعات';
	@override String get confirm_final => 'تأكيد التسجيل النهائي';
	@override String get already_registered_title => 'مسجل بالفعل!';
	@override String success_message({required Object group, required Object section}) => 'لقد قمت بالتسجيل المسبق بنجاح في هذا الفصل.\nالمجموعة: ${group} | السكشن: ${section}';
	@override String get back_home => 'العودة للرئيسية';
	@override String get registration_success => 'تم التسجيل بنجاح!';
	@override String error_loading({required Object error}) => 'خطأ: ${error}\n\nاضغط لإعادة المحاولة';
}

// Path: payment
class _TranslationsPaymentAr extends TranslationsPaymentEn {
	_TranslationsPaymentAr._(TranslationsAr root) : this._root = root, super.internal(root);

	final TranslationsAr _root; // ignore: unused_field

	// Translations
	@override String get title => 'الدفع الإلكتروني';
	@override String get outstanding => 'المبلغ المستحق';
	@override String get pay_now => 'سداد الآن';
	@override String get methods => 'طرق الدفع';
	@override String get university_guaranteed => 'طرق الدفع بضمان الجامعة';
	@override String get credit_debit => 'بطاقة ائتمان / خصم مباشر';
	@override String get fawry => 'فوري / دفع إلكتروني';
	@override String get bank_transfer => 'تحويل بنكي';
	@override String currency({required Object amount}) => '${amount} ج.م';
}

// Path: invoices
class _TranslationsInvoicesAr extends TranslationsInvoicesEn {
	_TranslationsInvoicesAr._(TranslationsAr root) : this._root = root, super.internal(root);

	final TranslationsAr _root; // ignore: unused_field

	// Translations
	@override String get title => 'الفواتير والمالية';
	@override String get history => 'سجل الدفع';
	@override String get unpaid => 'غير مدفوع';
	@override String get paid => 'تم الدفع';
	@override String get id => 'رقم الفاتورة';
	@override String get date => 'التاريخ';
	@override String get amount => 'المبلغ';
	@override String get status => 'الحالة';
}

// Path: notifications
class _TranslationsNotificationsAr extends TranslationsNotificationsEn {
	_TranslationsNotificationsAr._(TranslationsAr root) : this._root = root, super.internal(root);

	final TranslationsAr _root; // ignore: unused_field

	// Translations
	@override String get title => 'الإشعارات';
	@override String get empty => 'لا توجد إشعارات جديدة';
}

// Path: support
class _TranslationsSupportAr extends TranslationsSupportEn {
	_TranslationsSupportAr._(TranslationsAr root) : this._root = root, super.internal(root);

	final TranslationsAr _root; // ignore: unused_field

	// Translations
	@override String get title => 'الدعم والمساعدة';
	@override String get contact_us => 'اتصل بنا';
}

// Path: security
class _TranslationsSecurityAr extends TranslationsSecurityEn {
	_TranslationsSecurityAr._(TranslationsAr root) : this._root = root, super.internal(root);

	final TranslationsAr _root; // ignore: unused_field

	// Translations
	@override String get title => 'الأمان';
	@override String get biometrics => 'البصمة';
	@override String get sessions => 'الجلسات النشطة';
}

// Path: tutorials
class _TranslationsTutorialsAr extends TranslationsTutorialsEn {
	_TranslationsTutorialsAr._(TranslationsAr root) : this._root = root, super.internal(root);

	final TranslationsAr _root; // ignore: unused_field

	// Translations
	@override String get title => 'التعليمات والدروس';
}

// Path: forums
class _TranslationsForumsAr extends TranslationsForumsEn {
	_TranslationsForumsAr._(TranslationsAr root) : this._root = root, super.internal(root);

	final TranslationsAr _root; // ignore: unused_field

	// Translations
	@override String get title => 'المنتديات';
	@override String get no_forums => 'لا توجد منتديات متاحة.';
}

// Path: staff_ratings
class _TranslationsStaffRatingsAr extends TranslationsStaffRatingsEn {
	_TranslationsStaffRatingsAr._(TranslationsAr root) : this._root = root, super.internal(root);

	final TranslationsAr _root; // ignore: unused_field

	// Translations
	@override String experience_prompt({required Object name}) => 'كيف كانت تجربتك مع ${name}؟';
	@override String get general_performance => 'الأداء العام';
	@override String get general_performance_help => 'أسلوب التدريس والتواصل والتوافر.';
	@override String get curriculum_quality => 'جودة المنهج';
	@override String get curriculum_quality_help => 'تحديث المواد ومدى ملاءمتها وتنظيمها.';
	@override String get optional_comments => 'تعليقات اختيارية';
	@override String get comment_hint => 'شارك تفاصيل إضافية...';
	@override String rating_value({required Object rating}) => '${rating} من 5';
}

// Path: professor
class _TranslationsProfessorAr extends TranslationsProfessorEn {
	_TranslationsProfessorAr._(TranslationsAr root) : this._root = root, super.internal(root);

	final TranslationsAr _root; // ignore: unused_field

	// Translations
	@override String welcome_back_name({required Object name}) => 'مرحباً بعودتك، ${name}';
	@override String active_tas_count({required Object count}) => '${count} معيد حالي';
	@override String total_students_count({required Object count}) => '${count} إجمالي الطلاب';
	@override String uploaded_files_count({required Object count}) => '${count} ملف مرفوع';
	@override String weekly_slots_count({required Object count}) => '${count} مواعيد أسبوعية';
	@override String announcement_to({required Object count}) => 'إرسال إعلان لـ ${count}';
	@override String get preparing_announcement => 'جاري تجهيز الإعلان...';
	@override String get no_groups => 'لا توجد مجموعات';
	@override String get select_all => 'تحديد الكل';
	@override String get deselect_all => 'إلغاء التحديد';
	@override String selected_count({required Object count}) => '${count} محدد';
	@override String action_clicked({required Object action}) => 'تم النقر: ${action}';
	@override String activating({required Object target}) => 'تفعيل: ${target}';
	@override String get add_new_ta => 'إضافة معيد جديد';
	@override String get no_available_tas => 'لا يوجد معيدون متاحون';
	@override String get no_active_tas => 'لا يوجد معيدون حالياً';
	@override String added({required Object name}) => 'تم إضافة: ${name}';
	@override String removed({required Object name}) => 'تم إزالة: ${name}';
	@override String get add => 'إضافة';
	@override String get urgent => 'عاجل';
	@override String get upload => 'رفع';
	@override String get message => 'مراسلة';
	@override String get downloading => 'جاري التحميل...';
	@override String get walk_in => 'بدون موعد';
	@override String joined({required Object name}) => 'تم الانضمام: ${name}';
	@override String get join => 'انضمام';
	@override late final _TranslationsProfessorStatsAr stats = _TranslationsProfessorStatsAr._(_root);
	@override late final _TranslationsProfessorQuickActionsAr quick_actions = _TranslationsProfessorQuickActionsAr._(_root);
	@override late final _TranslationsProfessorProfileAr profile = _TranslationsProfessorProfileAr._(_root);
}

// Path: roles
class _TranslationsRolesAr extends TranslationsRolesEn {
	_TranslationsRolesAr._(TranslationsAr root) : this._root = root, super.internal(root);

	final TranslationsAr _root; // ignore: unused_field

	// Translations
	@override late final _TranslationsRolesCategoriesAr categories = _TranslationsRolesCategoriesAr._(_root);
	@override late final _TranslationsRolesNamesAr names = _TranslationsRolesNamesAr._(_root);
	@override late final _TranslationsRolesDescriptionsAr descriptions = _TranslationsRolesDescriptionsAr._(_root);
}

// Path: extracted
class _TranslationsExtractedAr extends TranslationsExtractedEn {
	_TranslationsExtractedAr._(TranslationsAr root) : this._root = root, super.internal(root);

	final TranslationsAr _root; // ignore: unused_field

	// Translations
	@override String get change_profile_photo => 'تغيير الصورة الشخصية';
	@override String get take_photo => 'التقاط صورة';
	@override String get choose_from_gallery => 'اختيار من المعرض';
	@override String get remove_photo => 'حذف الصورة';
	@override String get save => 'حفظ';
	@override String get user => 'المستخدم';
	@override String get personal_info => 'المعلومات الشخصية';
	@override String get full_name => 'الاسم الكامل';
	@override String get required => 'مطلوب';
	@override String get email => 'البريد الإلكتروني';
	@override String get phone_number => 'رقم الجوال';
	@override String get national_id => 'رقم الهوية';
	@override String get about_me => 'نبذة شخصية';
	@override String get write_something_about_yourself => 'اكتب نبذة عن نفسك...';
	@override String get account_info => 'معلومات الحساب';
	@override String get role => 'الدور';
	@override String get account_status => 'حالة الحساب';
	@override String get active => 'نشط';
	@override String get save_changes => 'حفظ التغييرات';
	@override String get account => 'بيانات الحساب';
	@override String get appearance => 'المظهر';
	@override String get notifications => 'الإشعارات';
	@override String get language_region => 'اللغة والمنطقة';
	@override String get support_feedback => 'الدعم والتواصل';
	@override String get about => 'حول التطبيق';
	@override String get edit_profile => 'تعديل الملف الشخصي';
	@override String get update_your_personal_info_and_photo => 'تحديث معلوماتك وبياناتك الشخصية';
	@override String get password_recovery => 'استعادة كلمة المرور';
	@override String get send_password_recovery_link_to_your_emai => 'إرسال رابط استعادة كلمة المرور لبريدك الإلكتروني';
	@override String get dark_mode => 'الوضع المظلم';
	@override String get toggle_between_dark_and_light_mode => 'التبديل بين الوضع الداكن والفاتح';
	@override String get ui_style => 'نمط الواجهة';
	@override String get current_glass_design => 'الحالي: تصميم الزجاج';
	@override String get current_classic_design => 'الحالي: التصميم الكلاسيكي';
	@override String get kSwitch => 'تبديل';
	@override String get battery_saver_mode => 'وضع توفير البطارية';
	@override String get disable_complex_visual_effects => 'تعطيل التأثيرات البصرية لأداء أفضل';
	@override String get app_notifications => 'إشعارات التطبيق';
	@override String get notifications_are_active => 'الإشعارات مفعّلة';
	@override String get notifications_are_off => 'الإشعارات موقوفة';
	@override String get notification_center => 'مركز الإشعارات';
	@override String get view_all_your_notifications => 'عرض جميع الإشعارات والتنبيهات';
	@override String get test_notification => 'اختبار الإشعارات';
	@override String get send_a_test_notification => 'إرسال إشعار تجريبي';
	@override String get test_notification_sent => 'تم إرسال الإشعار بنجاح!';
	@override String get app_language => 'لغة التطبيق';
	@override String get support_center => 'مركز الدعم';
	@override String get get_help_and_resolve_any_issues => 'تواصل معنا لحل أي مشكلة';
	@override String get send_feedback => 'إرسال ملاحظة';
	@override String get share_your_thoughts_to_help_improve_the_ => 'شاركنا رأيك لتحسين التطبيق';
	@override String get rate_the_app => 'تقييم التطبيق';
	@override String get your_support_matters => '⭐ دعمك يهمنا';
	@override String get thank_you_for_your_support => 'شكراً على دعمك! 🎉';
	@override String get about_app => 'حول التطبيق';
	@override String get version_details_and_developer_info => 'تفاصيل الإصدار والمطورين';
	@override String get privacy_policy => 'سياسة الخصوصية';
	@override String get terms_and_rules_for_data_usage => 'شروط وقواعد استخدام بياناتك';
	@override String get log_out => 'تسجيل الخروج';
	@override String get how_can_we_help_you => 'كيف يمكننا مساعدتك؟';
	@override String get email_support => 'البريد الإلكتروني';
	@override String get call_hotline => 'خط الدعم الساخن';
	@override String get chat_with_us_on_whatsapp => 'تواصل معنا عبر واتساب';
	@override String get your_opinion_helps_us_improve => 'رأيك يساعدنا على التطوير';
	@override String get write_your_feedback_here => 'اكتب ملاحظتك هنا...';
	@override String get thank_you_feedback_submitted => '✅ شكراً! تم إرسال ملاحظتك بنجاح';
	@override String get submit_feedback => 'إرسال الملاحظة';
	@override String get departments => 'أقسام';
	@override String get students => 'الطلاب';
	@override String get est => 'تأسيس';
	@override String get add_department => 'إضافة قسم جديد';
	@override String get add_new_department => 'إضافة قسم جديد';
	@override String get department_name_en => 'اسم القسم (إنجليزي)';
	@override String get department_name_ar => 'اسم القسم (عربي)';
	@override String get department_code => 'رمز القسم';
	@override String get description => 'الوصف';
	@override String get cancel => 'إلغاء';
	@override String get add => 'إضافة';
	@override String get staff => 'أعضاء';
	@override String get building => 'مبنى';
	@override String get assistant_head => 'مساعد رئيس القسم';
	@override String get no_assistant_assigned => 'لم يتم تعيين مساعد';
	@override String get please_assign_an_assistant_head_for_the_ => 'يرجى تعيين مساعد لرئيس القسم';
	@override String get add_staff => 'إضافة عضو';
	@override String get no_faculty_members_assigned => 'لا يوجد أعضاء هيئة تدريس';
	@override String get add_faculty => 'إضافة عضو هيئة تدريس';
	@override String get head => 'رئيس';
	@override String get asst => 'مساعد';
	@override String get remove => 'إزالة';
	@override String get add_faculty_member => 'إضافة عضو هيئة تدريس';
	@override String get confirm_removal => 'تأكيد الإزالة';
	@override String remove_stafffullname_from_this_department({required Object staff_fullName}) => 'هل تريد إزالة ${staff_fullName} من هذا القسم؟';
	@override String get roles_management => 'إدارة الرتب';
	@override String get merge_roles => 'دمج رتبتين';
	@override String get create_role => 'إنشاء رتبة جديدة';
	@override String get search_roles => 'بحث عن رتبة...';
	@override String get custom => 'مخصصة';
	@override String get no_results => 'لا توجد نتائج';
	@override String get no_roles => 'لا توجد رتب';
	@override String get no_custom_roles_yet => 'لا توجد رتب مخصصة بعد';
	@override String get create_a_new_role_or_merge_two_roles => 'أنشئ رتبة جديدة أو ادمج رتبتين';
	@override String get create => 'إنشاء';
	@override String get merge => 'دمج';
	@override String get could_not_load_custom_roles => 'لا يمكن تحميل الرتب المخصصة';
	@override String get make_sure_roles_table_exists_in_supabase => 'تأكد من وجود جدول "roles" في Supabase';
	@override String get create_new_role => 'إنشاء رتبة جديدة';
	@override String get name_english => 'الاسم بالإنجليزية';
	@override String get name_arabic => 'الاسم بالعربية';
	@override String get category => 'القسم';
	@override String get description_english => 'الوصف بالإنجليزية';
	@override String get description_arabic => 'الوصف بالعربية';
	@override String get permissions => 'الصلاحيات';
	@override String get role_created => 'تم إنشاء الرتبة بنجاح';
	@override String get merge_two_roles => 'دمج رتبتين';
	@override String get select_two_roles_to_combine_their_permis => 'اختر رتبتين لدمجهما وإنشاء رتبة مدمجة جديدة';
	@override String get first_role => 'الرتبة الأولى';
	@override String get second_role => 'الرتبة الثانية';
	@override String get merged_role_name_english => 'اسم الرتبة المدمجة (إنجليزي)';
	@override String get merged_role_name_arabic => 'اسم الرتبة المدمجة (عربي)';
	@override String get merged_permissions_preview => 'معاينة الصلاحيات المدمجة';
	@override String get roles_merged_successfully => 'تم دمج الرتبتين بنجاح';
	@override String get edit_role => 'تعديل الرتبة';
	@override String get role_updated => 'تم تحديث الرتبة';
	@override String get delete_role => 'حذف الرتبة';
	@override String delete_role_rolenameen_this_cannot_be_undone({required Object role_nameEn}) => 'هل تريد حذف "${role_nameEn}"؟ لا يمكن التراجع.';
	@override String get delete => 'حذف';
	@override String get leadership => 'القيادة الأكاديمية';
	@override String get teaching => 'الهيئة التدريسية';
	@override String get student_affairs => 'شؤون الطلاب';
	@override String get facilities => 'المرافق والأمن';
	@override String get external => 'خارجي';
	@override String get permissions_1 => 'الصلاحيات:';
	@override String get merged => 'مدمجة';
	@override String get user_details => 'تفاصيل المستخدم';
	@override String get quick_actions => 'إجراءات سريعة';
	@override String get verification => 'التوثيق';
	@override String get ban_management => 'الحظر';
	@override String get tags => 'العلامات';
	@override String get warning_level => 'مستوى التحذير';
	@override String get danger_zone => 'منطقة الخطر';
	@override String get verified => 'موثق';
	@override String get banned => 'محظور';
	@override String get deactivate => 'تعطيل';
	@override String get activate => 'تفعيل';
	@override String get unverify => 'إلغاء التوثيق';
	@override String get verify => 'توثيق';
	@override String get unban => 'إلغاء الحظر';
	@override String get ban => 'حظر';
	@override String get account_verified => 'الحساب موثق';
	@override String get not_verified => 'الحساب غير موثق';
	@override String get user_identity_has_been_verified => 'تم التحقق من هوية المستخدم';
	@override String get identity_not_yet_verified => 'لم يتم التحقق بعد';
	@override String get user_banned => 'المستخدم محظور';
	@override String get not_banned => 'غير محظور';
	@override String get user_cannot_access_the_system => 'المستخدم لا يمكنه الوصول للنظام';
	@override String get user_has_normal_access => 'المستخدم يمكنه الوصول بشكل طبيعي';
	@override String get no_tags_assigned => 'لا توجد علامات';
	@override String get add_tag => 'إضافة علامة';
	@override String get current_level => 'المستوى الحالي';
	@override String get created => 'تاريخ الإنشاء';
	@override String get last_login => 'آخر تسجيل دخول';
	@override String get nationality => 'الجنسية';
	@override String get soft_delete_deactivate => 'تعطيل الحساب';
	@override String get permanently_delete => 'حذف نهائي';
	@override String get verify_account => 'توثيق الحساب';
	@override String get remove_verification => 'إلغاء التوثيق';
	@override String verify_userfullname({required Object user_fullName}) => 'هل تريد توثيق حساب ${user_fullName}؟';
	@override String remove_verification_from_userfullname({required Object user_fullName}) => 'هل تريد إلغاء توثيق حساب ${user_fullName}؟';
	@override String get ban_user => 'حظر المستخدم';
	@override String get unban_user => 'إلغاء الحظر';
	@override String ban_userfullname_they_will_lose_system_access({required Object user_fullName}) => 'هل تريد حظر ${user_fullName}؟ لن يتمكن من الوصول للنظام.';
	@override String unban_userfullname({required Object user_fullName}) => 'هل تريد إلغاء حظر ${user_fullName}؟';
	@override String warning_level_set_to_level({required Object level}) => 'تم تحديث مستوى التحذير إلى ${level}';
	@override String get tag_removed => 'تم إزالة العلامة';
	@override String get tag_name => 'اسم العلامة';
	@override String get permanent_delete => 'حذف نهائي';
	@override String get soft_delete => 'تعطيل الحساب';
	@override String permanently_delete_userfullname_this_cannot_be_undone({required Object user_fullName}) => 'هل أنت متأكد من حذف ${user_fullName} نهائياً؟ لا يمكن التراجع!';
	@override String deactivate_userfullname({required Object user_fullName}) => 'هل تريد تعطيل حساب ${user_fullName}؟';
	@override String get institution => 'الكلية والقسم';
	@override String get select_college => 'اختر الكلية';
	@override String get college_is_required => 'الكلية مطلوبة';
	@override String get select_department => 'اختر القسم';
	@override String get department_is_required => 'القسم مطلوب';
	@override String out_of_max({required Object max}) => 'من ${max}';
	@override String get exceeding => 'متفوق';
	@override String get top_5 => 'أفضل 5%';
	@override String get total => 'المجموع';
	@override String get grade => 'التقدير';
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
	@override String get announcements => 'إعلانات';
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
	@override String get about_college => 'عن الكلية';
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
	@override String get system_appearance => 'النظام';
	@override String get mark_all_as_read => 'تحديد الكل كمقروءة';
	@override String get read => 'مقروء';
	@override String get unread => 'غير مقروء';
	@override String get profile_saved_successfully => 'تم حفظ الملف الشخصي بنجاح.';
	@override String get profile_photo_updated => 'تم تحديث الصورة الشخصية.';
	@override String remove_staff_fullname_from_this_departme({required Object staff_fullName}) => 'هل تريد إزالة ${staff_fullName} من هذا القسم؟';
	@override String delete_role_nameen_this_cannot_be_undone({required Object role_nameEn}) => 'هل تريد حذف "${role_nameEn}"؟ لا يمكن التراجع.';
	@override String unban_user_fullname({required Object user_fullName}) => 'هل تريد إلغاء حظر ${user_fullName}؟';
	@override String verify_user_fullname({required Object user_fullName}) => 'هل تريد توثيق حساب ${user_fullName}؟';
	@override String ban_user_fullname_they_will_lose_system_({required Object user_fullName}) => 'هل تريد حظر ${user_fullName}؟ لن يتمكن من الوصول للنظام.';
	@override String remove_verification_from_user_fullname({required Object user_fullName}) => 'هل تريد إلغاء توثيق حساب ${user_fullName}؟';
	@override String deactivate_user_fullname({required Object user_fullName}) => 'هل تريد تعطيل حساب ${user_fullName}؟';
	@override String permanently_delete_user_fullname_this_ca({required Object user_fullName}) => 'هل أنت متأكد من حذف ${user_fullName} نهائياً؟ لا يمكن التراجع!';
}

// Path: academic
class _TranslationsAcademicAr extends TranslationsAcademicEn {
	_TranslationsAcademicAr._(TranslationsAr root) : this._root = root, super.internal(root);

	final TranslationsAr _root; // ignore: unused_field

	// Translations
	@override String get university_requirements => 'متطلبات الجامعة';
	@override String get academic_progress => 'التقدم الأكاديمي';
	@override String get faculty_requirements => 'متطلبات الكلية';
	@override String get major_requirements => 'المتطلبات الرئيسية';
	@override String get electives => 'الاختيارية';
	@override String get remaining => 'متبقي';
	@override String get completed => 'مكتمل';
	@override String get grades_title => 'الدرجات';
	@override String get exam_schedule_title => 'جدول الامتحانات';
	@override String get subject_results_title => 'نتائج الموضوع';
	@override String get attendance_title => 'حضور';
	@override String get schedule_title => 'جدول';
	@override String get schedule_builder => 'تحرير الجدول الدراسي';
	@override String get courses_title => 'دوراتي';
	@override String get action_plan_title => 'خطة عمل الدرجة';
	@override String get all_students => 'جميع الطلاب';
	@override String get tas => 'مساعدو التدريس';
	@override String get groups => 'المجموعات';
	@override String get no_groups => 'لا توجد مجموعات';
	@override String get chat => 'محادثة';
	@override String get office_hours => 'ساعات العمل';
	@override String get courses => 'الدورات';
	@override String get active => 'نشيط';
	@override String get upload_file => 'تحميل الملف';
	@override String get inactive => 'غير نشط';
	@override String get view_all => 'عرض الكل';
	@override String get assignments => 'المهام';
	@override String get add_ta => 'أضف تا';
	@override String get section => 'قسم';
	@override String get urgent_announcement => 'إعلان عاجل';
	@override String get send_message => 'أرسل رسالة';
	@override String get group_label => 'مجموعة';
	@override String get remove_ta => 'إزالة تا';
	@override String get manage_groups => 'إدارة المجموعات';
	@override String get all => 'الجميع';
	@override String get profile => 'حساب تعريفي';
	@override String get manage_tas => 'إدارة تكليفات المعيدين';
	@override String get semester_grades => 'درجات الفصل الدراسي';
	@override String get grade_summary => 'ملخص الصف';
	@override String get midterm => 'منتصف المدة';
	@override String get credits => 'الاعتمادات';
	@override String get total => 'المجموع';
	@override String get year_1 => 'السنة 1';
	@override String get practical => 'عملي';
	@override String get kFinal => 'الامتحان النهائي';
	@override String get year_2 => 'السنة 2';
	@override String get enrolled => 'مسجل';
	@override String get year_3 => 'السنة 3';
	@override String get available => 'متاح';
	@override String get year_4 => 'السنة 4';
	@override String get time => 'وقت';
	@override String get instructor => 'مدرب';
	@override String get duration => 'مدة';
	@override String get schedule_info => 'جدول';
	@override String get exam_date => 'تاريخ الامتحان';
	@override String get seat => 'مقعد';
	@override String get feedback => 'تعليق';
	@override String get absent => 'غائب';
	@override String get loading => 'تحميل...';
	@override String get room => 'غرفة';
	@override String get ratio => 'نسبة';
	@override String get search => 'يبحث';
	@override String get no_data => 'لا توجد بيانات متاحة';
	@override String get no_reviews_yet => 'لا توجد مراجعات بعد';
	@override String get late => 'متأخر';
	@override String get present => 'حاضر';
	@override String get error => 'خطأ';
	@override String get save => 'يحفظ';
	@override String get cancel => 'يلغي';
	@override String get retry => 'أعد المحاولة';
	@override String get filter => 'فلتر';
	@override String get back => 'خلف';
	@override String get confirm => 'يتأكد';
	@override String get delete => 'يمسح';
	@override String get edit => 'يحرر';
	@override String get send => 'يرسل';
	@override String get remove => 'يزيل';
	@override String get add => 'يضيف';
	@override String get close => 'يغلق';
	@override String get academic_journey => 'رحلة أكاديمية';
	@override String get academic_results => 'النتائج الأكاديمية';
	@override String get across_all_groups => 'عبر جميع المجموعات';
	@override String get academic_standing_excellent => 'ممتاز';
	@override String get add_to_calendar => 'أضف إلى التقويم';
	@override String get add_new_ta => 'إضافة تا جديد';
	@override String get advanced_learning => 'التعلم المتقدم';
	@override String get added_successfully => 'تمت الإضافة بنجاح';
	@override String get advanced_mathematics => 'الرياضيات المتقدمة';
	@override String get advisor_assignment => 'تعيين مستشار';
	@override String get action_plan => 'خطة عمل الدرجة';
	@override String get algorithms => 'الخوارزميات';
	@override String get gpa => 'المعدل التراكمي';
	@override String get are_you_sure_you_want_to_remov => 'هل أنت متأكد أنك تريد إزالة TA هذا؟';
	@override String get artificial_intelligence => 'الذكاء الاصطناعي';
	@override String get calculus_i => 'حساب التفاضل والتكامل أنا';
	@override String get clicked => 'تم النقر عليه';
	@override String get code_review => 'مراجعة الكود';
	@override String get completed_1 => 'مكتمل';
	@override String get completion_rate => 'معدل الإنجاز';
	@override String get computer_programming => 'برمجة الكمبيوتر';
	@override String get course_management => 'إدارة الدورة';
	@override String get confirm_removal => 'تأكيد الإزالة';
	@override String get coursework => 'الدورات الدراسية';
	@override String get credits_1 => 'الاعتمادات';
	@override String get cs405_machine_learning => 'التعلم الآلي CS405';
	@override String get cs402_artificial_intelligence => 'الذكاء الاصطناعي CS402';
	@override String get cs410_computer_vision => 'رؤية الكمبيوتر CS410';
	@override String get database_systems => 'أنظمة قواعد البيانات';
	@override String get data_structures => 'هياكل البيانات';
	@override String get d_mmmm => 'د ط ط ط ط';
	@override String get cumulative_gpa => 'المعدل التراكمي';
	@override String get deep_learning => 'التعلم العميق';
	@override String get days => 'أيام';
	@override String get ethics_in_it => 'الأخلاقيات في مجال تكنولوجيا المعلومات';
	@override String get english_composition => 'تكوين اللغة الإنجليزية';
	@override String get field_internship => 'التدريب الميداني';
	@override String get exam_schedule => 'جدول الامتحانات';
	@override String get fall_2023 => 'خريف 2023';
	@override String get file_will_be_uploaded_to_cloud => 'سيتم رفع الملف إلى التخزين السحابي';
	@override String get file_title => 'عنوان الملف';
	@override String get final_exam => 'الامتحان النهائي';
	@override String get foundational_skills => 'المهارات التأسيسية';
	@override String get general_physics => 'الفيزياء العامة';
	@override String get graduation_progress => 'تقدم التخرج';
	@override String get graduation_mastery => 'إتقان التخرج';
	@override String get frontend_ui => 'واجهة المستخدم الأمامية';
	@override String get hall_1 => 'القاعة 1';
	@override String get graduation_project => 'مشروع التخرج';
	@override String get hall_4 => 'القاعة 4';
	@override String get hum210_professional_ethics => 'HUM210 الأخلاقيات المهنية';
	@override String get hours => 'ساعات';
	@override String get intro_to_ai => 'مقدمة إلى الذكاء الاصطناعي';
	@override String get intro_to_programming => 'مقدمة في البرمجة';
	@override String get comp_organization => 'منظمة الكمبيوتر';
	@override String get joined => 'انضم';
	@override String get lab_12 => 'المختبر 12';
	@override String get lecture => 'محاضرة';
	@override String get lab_final => 'مختبر نهائي';
	@override String get linear_algebra => 'الجبر الخطي';
	@override String get live_now => 'عش الآن';
	@override String get lecture_hall_2 => 'قاعة المحاضرات 2';
	@override String get live => 'يعيش';
	@override String get logic_design => 'التصميم المنطقي';
	@override String get machine_learning => 'التعلم الآلي';
	@override String get mathematics => 'الرياضيات';
	@override String get mat301_advanced_calculus => 'MAT301 حساب التفاضل والتكامل المتقدم';
	@override String get members => 'أعضاء';
	@override String get midterm_exam => 'الامتحان النصفي';
	@override String get mins => 'دقيقة';
	@override String get network_security => 'أمن الشبكات';
	@override String get next_exam_in => 'الامتحان القادم في';
	@override String get messages => 'رسائل';
	@override String get no_available_tas_currently => 'لا توجد مساعدات مساعدة متاحة حاليًا';
	@override String get overall_attendance => 'الحضور الشامل';
	@override String get no_tas_assigned_yet => 'لم يتم تعيين مساعدات فنية حتى الآن';
	@override String get no_exams_scheduled => 'لا توجد اختبارات مجدولة لهذا الفصل الدراسي.';
	@override String get performance_distribution => 'توزيع الأداء';
	@override String get points => 'نقاط';
	@override String get practical_project => 'مشروع عملي';
	@override String get prof_john_doe => 'البروفيسور جون دو';
	@override String get programming_basics => 'أساسيات البرمجة';
	@override String get overall_progress => 'التقدم الشامل';
	@override String get progress => 'تقدم';
	@override String get psychology => 'علم النفس';
	@override String get quick_actions => 'إجراءات سريعة';
	@override String get quiz_1 => 'الاختبار 1';
	@override String get rank => 'رتبة';
	@override String get quiz_2 => 'الاختبار 2';
	@override String get registration_requests => 'طلبات التسجيل';
	@override String get rating => 'تصنيف';
	@override String get score => 'نتيجة';
	@override String get removed_successfully => 'تمت الإزالة بنجاح';
	@override String get select_a_ta_from_the_list_to_a => 'حدد TA من القائمة لإضافتها';
	@override String get shared_files => 'الملفات المشتركة';
	@override String get sessions_this_week => 'جلسات هذا الأسبوع';
	@override String get results_analysis => 'تحليل النتائج';
	@override String get specialization_projects => 'مشاريع التخصص';
	@override String get start_by_adding_the_first_ta_f => 'ابدأ بإضافة أول TA للدورة التدريبية الخاصة بك';
	@override String get students => 'طلاب';
	@override String get sophomore => 'طالبة';
	@override String get total_students => 'إجمالي الطلاب';
	@override String get ta_team_chat => 'دردشة فريق TA';
	@override String get track_project_i => 'تتبع المشروع I';
	@override String get type_a_message => 'اكتب رسالة...';
	@override String get upload_files => 'رفع الملفات';
	@override String get upload => 'رفع';
	@override String get upload_new_file => 'تحميل ملف جديد';
	@override String get uploaded_successfully => 'تم الرفع بنجاح';
	@override String get urgent_news => 'أخبار عاجلة';
	@override String get web_programming => 'برمجة الويب';
	@override String get spring_2024 => 'ربيع 2024';
	@override String get summer_2024 => 'صيف 2024';
	@override String get reviews_unavailable => 'التقييمات غير متاحة';
	@override String get reviews_unavailable_description => 'تقييمات أعضاء هيئة التدريس غير مفعّلة حالياً. لم يتم إرسال أي تقييم.';
	@override String get select_file => 'اختيار ملف';
	@override String get upload_file_size_error => 'اختر ملفاً غير فارغ بحجم لا يتجاوز ٥٠ ميجابايت.';
	@override String get upload_file_type_error => 'نوع الملف غير مدعوم. اختر ملفًا آخر.';
}

// Path: enrollment
class _TranslationsEnrollmentAr extends TranslationsEnrollmentEn {
	_TranslationsEnrollmentAr._(TranslationsAr root) : this._root = root, super.internal(root);

	final TranslationsAr _root; // ignore: unused_field

	// Translations
	@override String get registration_title => 'تسجيل الدورة';
	@override String get invoices_title => 'الفواتير المالية';
	@override String get payment_title => 'دفع الرسوم الدراسية';
	@override String get advisor => 'مستشار أكاديمي';
	@override String get advisor_approval => 'موافقة المستشار';
	@override String get dean_assignment => 'تعيين مستشار العميد';
	@override String get approve => 'يعتمد';
	@override String get reject => 'يرفض';
	@override String get approved => 'موافقة';
	@override String get rejected => 'مرفوض';
	@override String get student_name => 'اسم الطالب';
	@override String get pending => 'قيد الانتظار';
	@override String get college => 'كلية';
	@override String get department => 'قسم';
	@override String get student_id => 'معرف الطالب';
	@override String get semester => 'الفصل الدراسي';
	@override String get credits => 'الاعتمادات';
	@override String get status => 'حالة';
	@override String get section => 'قسم';
	@override String get group => 'مجموعة';
	@override String get registration_date => 'تاريخ التسجيل';
	@override String get search_students => 'بحث عن الطلاب...';
	@override String get filter_all => 'الجميع';
	@override String get filter_pending => 'قيد الانتظار';
	@override String get filter_rejected => 'مرفوض';
	@override String get filter_approved => 'موافقة';
	@override String get approve_all => 'الموافقة على الكل';
	@override String get advisor_name => 'اسم المستشار';
	@override String get view_details => 'عرض التفاصيل';
	@override String get assign => 'تعيين';
	@override String get unassign => 'إلغاء التعيين';
	@override String get assigned => 'مُكَلَّف';
	@override String get unassigned => 'غير معين';
	@override String get success_reject => 'تم رفض التسجيل';
	@override String get success_approve => 'تمت الموافقة على التسجيل بنجاح';
	@override String get success_assign => 'تم تعيين المستشار بنجاح';
	@override String get error_loading => 'حدث خطأ أثناء تحميل البيانات';
	@override String get save => 'يحفظ';
	@override String get cancel => 'يلغي';
	@override String get invoice_date => 'تاريخ';
	@override String get invoice_id => 'معرف الفاتورة';
	@override String get invoice_amount => 'كمية';
	@override String get invoice_paid => 'مدفوع';
	@override String get invoice_status => 'حالة';
	@override String get invoice_unpaid => 'غير مدفوعة الأجر';
	@override String get pay_now => 'ادفع الآن';
	@override String get invoice_overdue => 'تأخرت';
	@override String get payment_method => 'طريقة الدفع';
	@override String get credit_card => 'بطاقة إئتمان';
	@override String get bank_transfer => 'التحويل البنكي';
	@override String get fawry => 'فوري';
	@override String get no_invoices => 'لم يتم العثور على فواتير';
	@override String get payment_success => 'تم الدفع بنجاح';
	@override String get outstanding_balance => 'الرصيد المتميز';
	@override String get payment_error => 'فشل الدفع';
	@override String get total_paid => 'إجمالي المبلغ المدفوع';
	@override String get tuition_fee => 'الرسوم الدراسية';
	@override String get late_fee => 'الرسوم المتأخرة';
	@override String get registration_fee => 'رسوم التسجيل';
	@override String get academic_year => 'العام الدراسي';
	@override String semester_label({required Object semester}) => 'الفصل الدراسي${semester}';
	@override String get total => 'المجموع';
	@override String get submit_request => 'إرسال الطلب';
	@override String get all => 'الجميع';
	@override String get request_submitted => 'تم إرسال الطلب بنجاح';
	@override String get loading => 'تحميل...';
	@override String get academic_advisor => 'مستشار أكاديمي';
	@override String get retry => 'أعد المحاولة';
	@override String get advisor_assignment => _root.navigation.advisor_assignments;
	@override String advisor_requestadvisorfullname({required Object name}) => 'المستشار: ${name}';
	@override String get approved_courses_registered => 'تمت الموافقة عليه - الدورات المسجلة';
	@override String get approved_1 => 'موافقة';
	@override String get awaiting_advisor_review => 'في انتظار مراجعة المستشار';
	@override String get advisor_updated_successfully => 'تم تحديث المستشار بنجاح';
	@override String get choose_schedules => 'اختر الجداول الزمنية';
	@override String get confirm_submit => 'تأكيد وإرسال';
	@override String get cr => 'سي آر';
	@override String get download => 'تحميل';
	@override String get dormitory_fee => 'رسوم السكن';
	@override String invoice_due_date({required Object date}) => 'تاريخ الاستحقاق: ${date}';
	@override String get error_loading_summary => 'حدث خطأ أثناء تحميل الملخص';
	@override String get financial_portal => 'البوابة المالية';
	@override String get exam_fee => 'رسوم الامتحان';
	@override String get failed_to_load_invoices => 'فشل في تحميل الفواتير';
	@override String get financial_summary => 'الملخص المالي';
	@override String get history => 'تاريخ';
	@override String get invoices => 'الفواتير';
	@override String get help => 'يساعد';
	@override String get manage_your_tuition_and_paymen => 'إدارة الرسوم الدراسية والمدفوعات الخاصة بك';
	@override String get library_fee => 'رسوم المكتبة';
	@override String get my_invoices => 'فواتيري';
	@override String get next_pick_schedules => 'التالي: اختيار الجداول الزمنية';
	@override String get no_advisor => 'لا مستشار';
	@override String get no_invoices_found => 'لم يتم العثور على فواتير';
	@override String get no_requests_found => 'لم يتم العثور على أي طلبات';
	@override String get edit_plan_note => 'تعديل ملاحظة الخطة';
	@override String get plan_note_visibility => 'يمكن للطالب قراءة هذه الملاحظة في خطته الدراسية.';
	@override String get assigned_students => 'الطلاب المعيّنون لي';
	@override String get no_students_found => 'لم يتم العثور على أي طلاب';
	@override String get notes_optional => 'ملاحظات (اختياري)';
	@override String get other => 'آخر';
	@override String get no_schedules_available_for_thi => 'لا توجد جداول متاحة لهذه الدورة';
	@override String get overdue => 'تأخرت';
	@override String get refunded => 'مستردة';
	@override String get unknown_status => 'حالة غير متاحة';
	@override String get paid => 'مدفوع';
	@override String get partial => 'جزئي';
	@override String get pay => 'يدفع';
	@override String get preparing_pdf_statement => 'جارٍ تحضير بيان PDF...';
	@override String get pending_review => 'في انتظار المراجعة';
	@override String get remaining => 'متبقي';
	@override String get registration_requests => 'طلبات التسجيل';
	@override String get request_rejected => 'تم رفض الطلب';
	@override String request_reviewed_at({required Object value}) => 'تمت المراجعة في ${value}';
	@override String get reregister => 'إعادة التسجيل';
	@override String get review_final_timetable => 'مراجعة الجدول الزمني النهائي';
	@override String get sec => 'ثانية';
	@override String get review_registration => 'مراجعة التسجيل';
	@override String get room => 'غرفة';
	@override String get requested_courses => 'الدورات المطلوبة';
	@override String get select_the_subjects_you_want_t => 'اختر المواضيع التي تريد تسجيلها';
	@override String get selected_schedule_summary => 'ملخص الجدول المحدد';
	@override String get select_your_courses => 'حدد الدورات الخاصة بك';
	@override String semester_requestsemester({required Object semester}) => 'الفصل الدراسي: ${semester}';
	@override String get sub => 'الفرعية';
	@override String summaryoverduecount_overdue({required Object count}) => '${count} متأخر';
	@override String get unassigned_only => 'غير المعينة فقط';
	@override String get unpaid => 'غير مدفوعة الأجر';
	@override String get withdrawn => 'انسحبت';
	@override String get you_have_successfully_register => 'لقد قمت بتسجيل دوراتك بنجاح!';
	@override String get total_invoices => 'إجمالي الفواتير';
	@override String get your_account_is_clearnno_invoi => 'حسابك واضح لم يتم العثور على فواتير.';
	@override String get no_requests => 'لم يتم العثور على طلبات';
	@override String get mmm_dd_yyyy => 'ط ط ط ي ي، س س س';
	@override String get no_schedules_available => 'No schedules available';
	@override String get registration_success_message => 'Registration successful!';
	@override String advisor_name_label({required Object name}) => 'Advisor: ${name}';
	@override String semester_label_with_value({required Object semester}) => 'Semester: ${semester}';
}

// Path: shared
class _TranslationsSharedAr extends TranslationsSharedEn {
	_TranslationsSharedAr._(TranslationsAr root) : this._root = root, super.internal(root);

	final TranslationsAr _root; // ignore: unused_field

	// Translations
	@override String get no_notifications_yet => 'لا توجد إخطارات حتى الآن';
	@override String get notifications => 'إشعارات';
	@override String get notifications_empty => 'لا توجد إشعارات جديدة';
	@override String get security_title => 'إعدادات الأمان';
	@override String get biometrics_title => 'القياسات الحيوية';
	@override String get fingerprint => 'بصمة';
	@override String get face_id => 'معرف الوجه';
	@override String get sessions_title => 'الجلسات النشطة';
	@override String get current_session => 'الجلسة الحالية';
	@override String get enable_biometrics => 'تمكين القياسات الحيوية';
	@override String get end_session => 'نهاية الجلسة';
	@override String get end_all_sessions => 'إنهاء كافة الجلسات';
	@override String get device => 'جهاز';
	@override String get location => 'موقع';
	@override String get contact_us => 'اتصل بنا';
	@override String get support_title => 'الدعم والمساعدة';
	@override String get email_us => 'راسلنا عبر البريد الإلكتروني';
	@override String get call_us => 'اتصل بنا';
	@override String get whatsapp => 'واتساب';
	@override String get report_issue => 'الإبلاغ عن مشكلة';
	@override String get faq => 'التعليمات';
	@override String get tutorials_title => 'دروس وأدلة';
	@override String get last_active => 'آخر نشاط';
	@override String get forums_title => 'المنتديات';
	@override String get search_forums => 'البحث في المنتديات...';
	@override String get no_posts => 'لم يتم العثور على أي مشاركات';
	@override String get transition_title => 'تحميل...';
	@override String get create_post => 'إنشاء مشاركة';
	@override String get placeholder_title => 'قريباً';
	@override String get coming_soon => 'قريباً';
	@override String get placeholder_subtitle => 'هذا القسم قيد التطوير';
	@override String get back => 'خلف';
	@override String get under_development => 'هذه الميزة قيد التطوير';
	@override String get loading => 'تحميل...';
	@override String get retry => 'أعد المحاولة';
	@override String get error => 'خطأ';
	@override String get close => 'يغلق';
	@override String get cancel => 'يلغي';
	@override String get confirm => 'يتأكد';
	@override String get save => 'يحفظ';
	@override String get delete => 'يمسح';
	@override String get active_sessions => 'الجلسات النشطة';
	@override String get authentication => 'المصادقة';
	@override String get call_hotline => 'اتصل بالخط الساخن';
	@override String get edit => 'يحرر';
	@override String get change_password => 'تغيير كلمة المرور';
	@override String get biometric_login => 'تسجيل الدخول البيومتري';
	@override String get device_management => 'إدارة الجهاز';
	@override String get email_support => 'دعم البريد الإلكتروني';
	@override String get financial_aid => 'المساعدات المالية';
	@override String get forums => 'المنتديات';
	@override String get library => 'مكتبة';
	@override String get logout => 'تسجيل الخروج';
	@override String get members => 'أعضاء';
	@override String get protect_account_with_2fa => 'حماية الحساب باستخدام 2FA';
	@override String get manage_logged_in_devices => 'إدارة الأجهزة التي تم تسجيل الدخول إليها';
	@override String get please_wait => 'انتظر من فضلك...';
	@override String get student_affairs => 'شؤون الطلاب';
	@override String get security => 'حماية';
	@override String get this_feature_is_under_developm => 'هذه الميزة قيد التطوير';
	@override String get support => 'يدعم';
	@override String get tutorials => 'دروس';
	@override String get threads => 'المواضيع';
	@override String get update_your_login_credentials => 'قم بتحديث بيانات اعتماد تسجيل الدخول الخاصة بك';
	@override String get use_fingerprint_or_face_id => 'استخدام بصمة الإصبع أو Face ID';
	@override String get view_active_sessions => 'عرض الجلسات النشطة';
	@override String get biometrics => 'القياسات الحيوية';
	@override String get twofactor_auth => 'المصادقة الثنائية';
	@override String get sessions => 'الجلسات';
	@override String get security_section => 'حماية';
	@override String get support_section => 'يدعم';
	@override String get contact_us_section => 'اتصل بنا';
	@override String get tutorials_section => 'دروس';
	@override String get forums_section => 'المنتديات';
	@override String get no_new_notifications => 'لا توجد إشعارات جديدة';
	@override String get security_access => 'الوصول الأمني';
	@override late final _TranslationsSharedTutorialGuidesAr tutorial_guides = _TranslationsSharedTutorialGuidesAr._(_root);
	@override String get notifications_load_more => 'تحميل المزيد من الإشعارات';
	@override String get notifications_retry => 'إعادة تحميل الإشعارات';
	@override String get notifications_update_failed => 'تعذر تحديث الإشعار. حاول مجددًا.';
}

// Path: students
class _TranslationsStudentsAr extends TranslationsStudentsEn {
	_TranslationsStudentsAr._(TranslationsAr root) : this._root = root, super.internal(root);

	final TranslationsAr _root; // ignore: unused_field

	// Translations
	@override String get student_name => 'اسم الطالب';
	@override String get digital_id_title => 'بطاقة الهوية الرقمية';
	@override String get department => 'قسم';
	@override String get student_id => 'معرف الطالب';
	@override String get college => 'كلية';
	@override String get level => 'مستوى';
	@override String get gpa => 'المعدل التراكمي';
	@override String get university => 'جامعة حورس';
	@override String get credits => 'الاعتمادات';
	@override String get verified => 'تم التحقق منه';
	@override String get download_id => 'تحميل معرف';
	@override String get share_id => 'معرف المشاركة';
	@override String get qr_code => 'رمز الاستجابة السريعة';
	@override String get scan_to_verify => 'مسح للتحقق';
	@override String get id_theme => 'موضوع الهوية';
	@override String get gradient_theme => 'التدرج';
	@override String get classic_theme => 'كلاسيكي';
	@override String get holographic_theme => 'التصوير المجسم';
	@override String get dark_matter_theme => 'المادة المظلمة';
	@override String get neon_pulse_theme => 'نبض النيون';
	@override String get enrollment_section => 'التسجيل';
	@override String get utilities_section => 'المرافق';
	@override String get aurora_theme => 'أورورا';
	@override String get progress => 'التقدم الأكاديمي';
	@override String get academic_section => 'أكاديمي';
	@override String get action_plan => 'خطة الدرجة';
	@override String get grades => 'الدرجات';
	@override String get courses => 'الدورات';
	@override String get schedule => 'جدول';
	@override String get transcript => 'نص';
	@override String get exam_schedule => 'جدول الامتحانات';
	@override String get attendance => 'حضور';
	@override String get registration => 'تسجيل';
	@override String get subject_results => 'نتائج الموضوع';
	@override String get invoices => 'الفواتير';
	@override String get payment => 'قسط';
	@override String get tutorials => 'دروس';
	@override String get security => 'حماية';
	@override String get forums => 'المنتديات';
	@override String get support => 'يدعم';
	@override String get digital_id => 'الهوية الرقمية';
	@override String get view_full_schedule => 'عرض الجدول الزمني الكامل';
	@override String get notifications => 'إشعارات';
	@override String get no_lectures_today => 'لا يوجد محاضرات اليوم';
	@override String get gpa_label => 'المعدل التراكمي';
	@override String get credits_label => 'الاعتمادات';
	@override String get quick_stats => 'إحصائيات سريعة';
	@override String get level_label => 'مستوى';
	@override String get upcoming_exams => 'الامتحانات القادمة';
	@override String get recent_grades => 'الدرجات الأخيرة';
	@override String get all => 'الجميع';
	@override String get loading => 'تحميل...';
	@override String get error => 'خطأ';
	@override String get retry => 'أعد المحاولة';
	@override String get back => 'خلف';
	@override String get academic => 'أكاديمي';
	@override String get access_logs => 'سجلات الوصول';
	@override String get active => 'نشيط';
	@override String get artificial_intelligence => 'الذكاء الاصطناعي';
	@override String get copy => 'ينسخ';
	@override String get daily_schedule => 'الجدول اليومي';
	@override String get download => 'تحميل';
	@override String get horus_university => 'جامعة حورس';
	@override String get horus_university_1 => 'جامعة حورس';
	@override String get id_no => 'رقم الهوية';
	@override String get nfc_pass => 'ممر NFC';
	@override String get enrollment_finance => 'التسجيل والتمويل';
	@override String get offline_copy => 'نسخة دون اتصال';
	@override String get scan_for_secure_access => 'المسح للوصول الآمن';
	@override String get identity_active_secure => 'الهوية نشطة وآمنة';
	@override String get send => 'يرسل';
	@override String get settings => 'إعدادات';
	@override String get share_identity => 'مشاركة الهوية';
	@override String get student => 'طالب';
	@override String get status => 'حالة';
	@override String get smart_digital_id => 'الهوية الرقمية الذكية';
	@override String get id_unavailable => 'بيانات الهوية الرقمية غير متاحة لهذا الحساب.';
	@override String get utilities => 'المرافق';
}

// Path: messaging
class _TranslationsMessagingAr extends TranslationsMessagingEn {
	_TranslationsMessagingAr._(TranslationsAr root) : this._root = root, super.internal(root);

	final TranslationsAr _root; // ignore: unused_field

	// Translations
	@override String get gifs => 'صور متحركة';
	@override String get voice_call => 'مكالمة صوتية';
	@override String get video_call => 'مكالمة فيديو';
	@override String get title => 'المحادثات';
	@override String get no_conversations => 'ستظهر محادثاتك هنا.';
	@override String get unavailable => 'هذه المحادثة غير متاحة أو لم تعد عضوًا فيها.';
	@override String get no_messages => 'لا توجد رسائل بعد. ابدأ المحادثة.';
	@override String get message_hint => 'اكتب رسالة';
	@override String get send_failed => 'تعذر إرسال الرسالة. تحقق من الاتصال وحاول مجددًا.';
	@override String get load_older => 'تحميل رسائل أقدم';
	@override String get refresh => 'تحديث الرسائل';
	@override String get load_more => 'تحميل محادثات أخرى';
	@override String get unread => 'غير مقروءة';
	@override String get you => 'أنت';
	@override String get info_unavailable => 'معلومات المحادثة غير متاحة.';
	@override String participant_count({required Object count}) => 'الأعضاء: ${count}';
	@override String get new_message => 'رسالة جديدة';
	@override String get people_search => 'البحث عن أعضاء الكلية';
	@override String get people_role => 'الدور';
	@override String get people_all_roles => 'جميع الأدوار';
	@override String get people_empty => 'لا يوجد أعضاء مؤهلون في الكلية يطابقون البحث.';
	@override String get start_failed => 'تعذر بدء المحادثة. يرجى المحاولة مرة أخرى.';
	@override String get team_conversation => 'محادثة فريق التدريس';
	@override String get sent => 'تم الإرسال';
	@override String get delivered => 'تم التسليم';
	@override String get edited => 'معدلة';
	@override String get deleted_message => 'تم حذف هذه الرسالة.';
	@override String get attachment => 'مرفق';
	@override String get affiliation_required => 'يلزم انتساب موثق إلى كلية للعثور على مستلمين جدد. تظل المحادثات الحالية متاحة.';
	@override String get actions => 'إجراءات الرسالة';
	@override String get reply => 'رد';
	@override String get editing => 'تعديل الرسالة';
	@override String get copy => 'نسخ النص';
	@override String get copied => 'تم نسخ الرسالة';
	@override String get delete_me => 'حذف لدي';
	@override String get delete_everyone => 'حذف لدى الجميع';
	@override String get confirm_delete => 'هل تريد حذف هذه الرسالة؟';
	@override String get delete_window => 'يمكن حذف رسائلك لدى الجميع خلال 48 ساعة من إرسالها فقط.';
	@override String get cancel_action => 'إلغاء';
	@override String get save_edit => 'حفظ التعديل';
	@override String get action_failed => 'تعذر تحديث الرسالة. حدّث المحادثة وحاول مجددًا.';
	@override String get react => 'تفاعل';
	@override String get remove_reaction => 'إزالة تفاعلي';
	@override String get star => 'تمييز الرسالة بنجمة';
	@override String get unstar => 'إزالة النجمة';
	@override String get search_messages => 'البحث في المحادثة';
	@override String get search_hint => 'البحث في الرسائل';
	@override String get search_empty => 'لا توجد رسائل مطابقة.';
	@override String get quote_unavailable => 'الرسالة الأصلية غير متاحة';
	@override String get search_next => 'المزيد من النتائج';
	@override String get return_latest => 'العودة إلى أحدث الرسائل';
	@override String get pin => 'تثبيت الرسالة';
	@override String get unpin => 'إلغاء تثبيت الرسالة';
	@override String get forward => 'إعادة توجيه';
	@override String get forwarded => 'معاد توجيهها';
	@override String get report => 'الإبلاغ عن الرسالة';
	@override String get report_privacy => 'تُرسل هذه الرسالة وتوضيحك فقط إلى قائمة المراجعة المقيّدة في HORUS. لا تتم مشاركة بقية سجل المحادثة.';
	@override String get report_reason => 'السبب';
	@override String get report_notes => 'تفاصيل إضافية (اختياري)';
	@override String get reason_spam => 'رسائل مزعجة';
	@override String get reason_harassment => 'مضايقة';
	@override String get reason_inappropriate => 'محتوى غير مناسب';
	@override String get reason_privacy => 'مشكلة تتعلق بالخصوصية';
	@override String get reason_other => 'سبب آخر';
	@override String get block => 'حظر جهة الاتصال';
	@override String get unblock => 'إلغاء الحظر';
	@override String get block_explanation => 'يمنع الحظر إرسال رسائل مباشرة جديدة في الاتجاهين. يبقى السجل السابق والمحادثات الجماعية المشتركة متاحين.';
	@override String get contact_updated => 'تم تحديث تفضيل الاتصال.';
	@override String get contact_privacy => 'خصوصية الاتصال';
	@override String get locked_chat => 'محادثة محمية';
	@override String get unlock => 'فتح القفل';
	@override String get unlock_reason => 'تحقق من هويتك لفتح محادثتك المحمية في HORUS.';
	@override String get unlock_failed => 'لم يكتمل التحقق من الهوية. حاول مجددًا.';
	@override String get chat_lock => 'قفل المحادثة على الجهاز';
	@override String get lock_unavailable => 'التحقق على الجهاز غير متاح أو تعذر الوصول إلى التخزين الآمن. لم يتم تفعيل قفل جديد لهذه المحادثة.';
	@override String get draft_storage_failed => 'تعذر حفظ المسودة بشكل آمن على هذا الجهاز. أبقِ المحادثة مفتوحة أو انسخ نصك.';
	@override String get message_info => 'معلومات الرسالة';
	@override String get not_acknowledged => 'لم يتم التأكيد بعد';
	@override String get legacy_receipts => 'إيصالات الاستلام والقراءة لكل مستلم غير متاحة لهذه الرسالة السابقة.';
	@override String get no_receipt_recipients => 'لم يتم تسجيل مستلمين مؤهلين عند إرسال هذه الرسالة.';
	@override String get former_participant => 'مشارك سابق';
	@override String get receipt_failed => 'تعذرت مزامنة تأكيد الرسالة. أعد المحاولة عند الاتصال.';
	@override String get emoji => 'رموز تعبيرية';
	@override String get outbox_title => 'الرسائل قيد الإرسال';
	@override String outbox_count({required Object count}) => 'الرسائل قيد الإرسال: ${count}';
	@override String get outbox_sending => 'جارٍ الإرسال…';
	@override String get outbox_review => 'تحتاج إلى مراجعتك';
	@override String get outbox_waiting => 'في انتظار التسليم';
	@override String get outbox_unavailable => 'الرسائل المعلقة غير متاحة. أعد المحاولة.';
	@override String get outbox_remove => 'إزالة النسخة المحلية';
	@override String get outbox_remove_notice => 'قد تكون محاولة سابقة قد وصلت بالفعل إلى الخادم. تحقق من المحادثة قبل الإرسال مرة أخرى.';
	@override String get outbox_empty => 'لا توجد رسائل معلقة';
	@override late final _TranslationsMessagingPresenceAr presence = _TranslationsMessagingPresenceAr._(_root);
	@override late final _TranslationsMessagingMediaAr media = _TranslationsMessagingMediaAr._(_root);
	@override late final _TranslationsMessagingWorkspaceAr workspace = _TranslationsMessagingWorkspaceAr._(_root);
}

// Path: glass_ui
class _TranslationsGlassUiAr extends TranslationsGlassUiEn {
	_TranslationsGlassUiAr._(TranslationsAr root) : this._root = root, super.internal(root);

	final TranslationsAr _root; // ignore: unused_field

	// Translations
	@override String get courses_title => 'كل مقرر، مساحة لتقدّمك.';
	@override String get courses_subtitle => 'المحاضرات والملفات وفريق التدريس والمجموعات، في سياق واحد واضح.';
	@override String get university_title => 'الجامعة، أقرب إليك.';
	@override String get university_subtitle => 'اكتشف الكليات، وتابع رحلتك الأكاديمية وخدماتك من مكان واحد.';
	@override String get feed_title => 'مجتمعك، ومساحة لطموحك.';
	@override String get feed_subtitle => 'تابع مستجدات الجامعة، وشارك المعرفة، وابقَ على تواصل.';
	@override String get weekly => 'أسبوعي';
	@override String get daily => 'يومي';
	@override String get today => 'اليوم';
	@override String get previous_week => 'الأسبوع السابق';
	@override String get next_week => 'الأسبوع التالي';
	@override String get show_password => 'إظهار كلمة المرور';
	@override String get hide_password => 'إخفاء كلمة المرور';
	@override String selected_count({required Object count}) => '${count} محدد';
	@override String get my_workspace => 'الداش بورد';
	@override String get directory => 'دليل الجامعة';
	@override String get administration => 'مساحة الإدارة';
	@override String get workspace_subtitle => 'خدمات دراستك في مكان واحد.';
	@override String get course_search => 'ابحث باسم المقرر أو الكود';
	@override String get no_search_results => 'لا توجد مقررات تطابق بحثك.';
	@override String get courses_intro => 'المقررات المسجلة والمحتوى الأكاديمي، بوضوح.';
}

// Path: ui
class _TranslationsUiAr extends TranslationsUiEn {
	_TranslationsUiAr._(TranslationsAr root) : this._root = root, super.internal(root);

	final TranslationsAr _root; // ignore: unused_field

	// Translations
	@override late final _TranslationsUiWelcomeAr welcome = _TranslationsUiWelcomeAr._(_root);
	@override late final _TranslationsUiStyleAr style = _TranslationsUiStyleAr._(_root);
	@override late final _TranslationsUiLanguageSwitchAr language_switch = _TranslationsUiLanguageSwitchAr._(_root);
	@override late final _TranslationsUiLanguagesAr languages = _TranslationsUiLanguagesAr._(_root);
	@override late final _TranslationsUiDigitalIdCardBackAr digital_id_card_back = _TranslationsUiDigitalIdCardBackAr._(_root);
	@override late final _TranslationsUiScheduleBuilderAr schedule_builder = _TranslationsUiScheduleBuilderAr._(_root);
	@override late final _TranslationsUiCourseFileActionsAr course_file_actions = _TranslationsUiCourseFileActionsAr._(_root);
	@override late final _TranslationsUiRegistrationAr registration = _TranslationsUiRegistrationAr._(_root);
	@override late final _TranslationsUiAboutAr about = _TranslationsUiAboutAr._(_root);
	@override late final _TranslationsUiHorusAppAr horus_app = _TranslationsUiHorusAppAr._(_root);
	@override late final _TranslationsUiDigitalIdThemeRepositoryAr digital_id_theme_repository = _TranslationsUiDigitalIdThemeRepositoryAr._(_root);
	@override late final _TranslationsUiFormatsAr formats = _TranslationsUiFormatsAr._(_root);
	@override late final _TranslationsUiHorusTopBarAr horus_top_bar = _TranslationsUiHorusTopBarAr._(_root);
	@override late final _TranslationsUiPrivacyAr privacy = _TranslationsUiPrivacyAr._(_root);
	@override late final _TranslationsUiRouteRecoveryAr route_recovery = _TranslationsUiRouteRecoveryAr._(_root);
}

// Path: reference_copy
class _TranslationsReferenceCopyAr extends TranslationsReferenceCopyEn {
	_TranslationsReferenceCopyAr._(TranslationsAr root) : this._root = root, super.internal(root);

	final TranslationsAr _root; // ignore: unused_field

	// Translations
	@override late final _TranslationsReferenceCopyCollegesAr colleges = _TranslationsReferenceCopyCollegesAr._(_root);
	@override late final _TranslationsReferenceCopyIdentityAr identity = _TranslationsReferenceCopyIdentityAr._(_root);
}

// Path: academic_catalog
class _TranslationsAcademicCatalogAr extends TranslationsAcademicCatalogEn {
	_TranslationsAcademicCatalogAr._(TranslationsAr root) : this._root = root, super.internal(root);

	final TranslationsAr _root; // ignore: unused_field

	// Translations
	@override String get title => 'الدليل الأكاديمي';
	@override String get departments => 'الأقسام';
	@override String get programs => 'التخصصات والبرامج';
	@override String get department => 'قسم علمي';
	@override String get program => 'برنامج أكاديمي';
	@override String get specialization => 'تخصص';
	@override String get track => 'مسار أكاديمي';
	@override String get faculties => 'الكليات';
	@override String get placeholder => 'صورة توضيحية مؤقتة';
	@override String get local_notice => 'تصفح المعلومات الأكاديمية المنشورة. لا يؤكد الدليل القبول الحالي ولا يغير القيد الدراسي.';
	@override String get unconfirmed => 'تفاصيل لم يتم التحقق منها بعد';
	@override String get empty_departments => 'لا تتوفر معلومات موثقة عن الأقسام حتى الآن.';
	@override String get empty_programs => 'لا تتوفر معلومات موثقة عن التخصصات أو البرامج لهذا الاختيار.';
	@override String get no_results => 'لا توجد نتائج أكاديمية مطابقة.';
	@override String get sources => 'المصادر الأكاديمية';
	@override String get faculty_parent => 'الكلية';
	@override String get department_parent => 'القسم المشرف';
	@override String get overview => 'نظرة عامة';
	@override String get curriculum => 'الخطة والتفاصيل الأكاديمية';
	@override String get curriculum_missing => 'لا تتوفر في دليل التصفح خطة دراسية أو متطلبات مقررات أو تفاصيل تشغيلية تم التحقق منها.';
	@override String get documented => 'موثق في المصدر';
	@override String get historical => 'لائحة تاريخية؛ الإتاحة الحالية غير مؤكدة';
	@override String get admissionListed => 'مدرج في القبول؛ التشغيل غير مؤكد';
	@override String get structureUnconfirmed => 'الهيكل الأكاديمي يحتاج إلى تأكيد';
	@override String get view_directory => 'فتح الدليل';
	@override String get faculty_programs => 'تصفح جميع برامج الكلية';
	@override String get source_local => 'لائحة أكاديمية قدمها المستخدم';
	@override String get relationship => 'الارتباط الأكاديمي';
	@override late final _TranslationsAcademicCatalogNotesAr notes = _TranslationsAcademicCatalogNotesAr._(_root);
	@override String get knowledge_areas => 'مجالات المعرفة';
	@override String get practical_skills => 'المهارات العملية';
	@override String get learning_activities => 'أمثلة لأنشطة التعلم';
	@override String get career_directions => 'المسارات المهنية';
	@override String get educational_note => 'عرض تعليمي من HORUS. تصف هذه الموضوعات المجال العلمي، ولا تمثل خطة دراسية رسمية أو نتيجة مهنية مضمونة.';
}

// Path: resource_errors
class _TranslationsResourceErrorsAr extends TranslationsResourceErrorsEn {
	_TranslationsResourceErrorsAr._(TranslationsAr root) : this._root = root, super.internal(root);

	final TranslationsAr _root; // ignore: unused_field

	// Translations
	@override String get unauthorized => 'تعذر التحقق من تسجيل الدخول. يرجى تسجيل الدخول مرة أخرى.';
	@override String get forbidden => 'ليس لديك إذن لإكمال هذا الإجراء.';
	@override String get notFound => 'تعذر العثور على المعلومات المطلوبة.';
	@override String get validation => 'بعض المعلومات غير صحيحة. راجعها وحاول مجددًا.';
	@override String get conflict => 'يتعارض هذا التغيير مع السجل الحالي. حدّث الصفحة وحاول مجددًا.';
	@override String get network => 'حدث خطأ في الشبكة. تحقق من الاتصال وحاول مجددًا.';
	@override String get rateLimited => 'طلبات كثيرة جدًا. انتظر قليلًا وحاول مجددًا.';
	@override String get server => 'الخدمة غير متاحة مؤقتًا. حاول مجددًا لاحقًا.';
	@override String get unknown => 'حدث خطأ. يرجى المحاولة مجددًا.';
	@override String invalid_repository({required Object label}) => 'معرّف ${label} في المستودع غير صالح.';
	@override String get invalid_limit => 'حد النتائج غير صالح.';
	@override String get invalid_page => 'نطاق الصفحة غير صالح.';
	@override String get record_missing => 'تعذر العثور على السجل المطلوب.';
	@override String get invalid_link_duration => 'مدة رابط الملف غير صالحة.';
	@override String get course_file_unavailable => 'ملف المقرر هذا غير متاح.';
	@override String get upload_failed => 'تعذر إكمال رفع الملف.';
	@override String get unknown_name => 'غير معروف';
	@override String get identifier_table => 'الجدول';
	@override String get identifier_filter_column => 'عمود التصفية';
	@override String get identifier_order_column => 'عمود الترتيب';
	@override String get identifier_storage_bucket => 'حاوية التخزين';
}

// Path: registration_failures
class _TranslationsRegistrationFailuresAr extends TranslationsRegistrationFailuresEn {
	_TranslationsRegistrationFailuresAr._(TranslationsAr root) : this._root = root, super.internal(root);

	final TranslationsAr _root; // ignore: unused_field

	// Translations
	@override String get registrationClosed => 'التسجيل مغلق.';
	@override String get priorityWindowNotOpen => 'لم يبدأ التسجيل ذي الأولوية بعد.';
	@override String get prerequisiteMissing => 'لم يتحقق متطلب سابق مطلوب.';
	@override String get belowMinimumCredits => 'الساعات المختارة أقل من الحد الأدنى المسموح.';
	@override String belowPolicyMinimum({required Object credits}) => 'اختر ما لا يقل عن ${credits} من الساعات المعتمدة.';
	@override String abovePolicyMaximum({required Object credits}) => 'لا تختر أكثر من ${credits} من الساعات المعتمدة.';
	@override String get aboveMaximumCredits => 'تتجاوز المقررات المختارة الحد المسموح لساعاتك المعتمدة.';
	@override String get sectionFull => 'لا توجد أماكن متبقية في هذه الشعبة.';
	@override String get groupMismatch => 'المجموعة الرئيسية المختارة لم تعد متاحة.';
	@override String get sectionMismatch => 'الشعبة المختارة لم تعد متاحة.';
	@override String get scheduleConflict => 'يحتوي الجدول المنشور على تعارض. تواصل مع شؤون الطلاب.';
	@override String get alreadyRegistered => 'تم تثبيت تسجيلك لهذا الفصل الدراسي بالفعل.';
	@override String get courseUnavailable => 'مقرر واحد أو أكثر من المقررات المختارة غير متاح.';
	@override String get unauthorized => 'يرجى تسجيل الدخول مجددًا للمتابعة.';
	@override String get forbidden => 'ليس لديك إذن لإكمال التسجيل.';
	@override String get conflict => 'تغير التسجيل. حدّث الصفحة وراجع اختيارك.';
	@override String get network => 'تحقق من اتصالك وحاول مجددًا.';
	@override String get unknown => 'تعذر إكمال التسجيل. حاول مجددًا.';
}

// Path: access
class _TranslationsAccessAr extends TranslationsAccessEn {
	_TranslationsAccessAr._(TranslationsAr root) : this._root = root, super.internal(root);

	final TranslationsAr _root; // ignore: unused_field

	// Translations
	@override String get permission_requests => 'طلبات الصلاحيات';
	@override String get permission_requests_empty => 'لا توجد لديك طلبات صلاحيات.';
	@override String get permission_request_draft => 'مسودة';
	@override String get permission_request_submitted => 'تم الإرسال';
	@override String get permission_request_withdrawn => 'مسحوب';
	@override String get permission_request_expired => 'منتهي الصلاحية';
	@override String role_parent_add_for({required Object role}) => 'إضافة ${role} بصفته دورًا أصلًا';
	@override String role_parent_remove_for({required Object role}) => 'إزالة ${role} من الأدوار الأصل';
	@override String get role_hierarchy => 'توارث الأدوار';
	@override String get role_parent_empty => 'لا توجد أدوار أصل مؤهلة في هذا النطاق.';
	@override String get role_parent_inherited => 'موروث';
	@override String get role_parent_add => 'إضافة دور أصل';
	@override String get role_parent_remove => 'إزالة دور أصل';
	@override String get role_catalog => 'دليل الأدوار';
	@override String get role_catalog_empty => 'لا توجد تعريفات للأدوار في هذا النطاق.';
	@override String get role_catalog_next => 'الصفحة التالية';
	@override String get role_catalog_previous => 'الصفحة السابقة';
	@override String get role_catalog_active => 'نشط';
	@override String get role_catalog_inactive => 'غير نشط';
	@override String get transfer_title => 'نقل ملكية المنصة';
	@override String get transfer_request => 'طلب نقل الملكية';
	@override String get transfer_accept => 'قبول الملكية';
	@override String get transfer_cancel => 'إلغاء النقل';
	@override String get transfer_request_description => 'أدخل معرّف الحساب المتحقق منه للمستلم المقصود. يجب على المستلم قبول الطلب بعد التحقق من تطبيق المصادقة.';
	@override String get transfer_accept_description => 'عند القبول تصبح مالك النظام وتنتهي سلطة المالك السابق على المنصة.';
	@override String get transfer_cancel_description => 'لن يتمكن المستلم من قبول هذا الطلب بعد الآن.';
	@override String get transfer_account_id => 'معرّف حساب المستلم';
	@override String get transfer_account_invalid => 'أدخل معرّفًا صالحًا لحساب آخر.';
	@override String get transfer_incoming => 'طلب نقل وارد';
	@override String get transfer_outgoing => 'طلب نقل صادر';
	@override String get transfer_pending => 'بانتظار المستلم';
	@override String get transfer_accepted => 'تم القبول';
	@override String get transfer_cancelled => 'تم الإلغاء';
	@override String get transfer_expired => 'انتهت الصلاحية';
	@override String transfer_deadline({required Object date}) => 'تنتهي الصلاحية في ${date}';
	@override String get verify_authenticator => 'التحقق من تطبيق المصادقة';
	@override String get authenticator => 'تطبيق المصادقة';
	@override String get authenticator_code => 'رمز تطبيق المصادقة';
	@override String get no_verified_authenticator => 'لا يتوفر تطبيق مصادقة مُتحقق منه لهذا الحساب.';
	@override String get authenticator_failed => 'تعذر التحقق. جرّب رمزًا جديدًا.';
	@override String get create_role => 'إنشاء دور';
	@override String get create_role_inactive_description => 'تظل الأدوار الجديدة غير مفعّلة حتى اعتمادها وتعيينها بشكل منفصل.';
	@override String get technical_authority => 'السلطة التقنية';
	@override String get academic_authority => 'السلطة الأكاديمية';
	@override String get role_domain => 'مجال السلطة';
	@override String get role_code => 'معرّف الدور';
	@override String get role_code_invalid => 'استخدم ٢ إلى ٦٣ حرفًا إنجليزيًا صغيرًا أو رقمًا أو شرطة سفلية، وابدأ بحرف. اختر اسمًا غير system_owner.';
	@override String get role_created => 'تم إنشاء الدور غير المفعّل.';
	@override String get role_step_up_required => 'يتطلب إنشاء الأدوار جلسة تم التحقق من تطبيق المصادقة فيها مؤخرًا.';
	@override String get platform_authority => 'سلطة المنصة';
	@override String get system_owner => 'مالك النظام';
	@override String get reviewer_requests => 'طلبات تعيين المراجعين';
	@override String get no_reviewer_requests => 'ليس لديك طلبات لتعيين مراجع.';
	@override String get reviewer_request_pending => 'مقدّم للمراجعة';
	@override String get reviewer_request_withdrawn => 'تم السحب';
	@override String get withdraw_title => 'سحب الطلب';
	@override String get withdraw_confirmation => 'هل تريد سحب طلب التعيين هذا؟';
	@override String get withdraw_failed => 'تعذّر سحب الطلب. حاول مرة أخرى.';
	@override String get previous_requests => 'الطلبات السابقة';
	@override String get next_requests => 'الطلبات التالية';
	@override String get title => 'صلاحياتي';
	@override String get subtitle => 'أدوار حسابك الحالية ومفاتيح الصلاحيات.';
	@override String get roles_title => 'أدوار الحساب';
	@override String get permissions_title => 'مفاتيح الصلاحيات الحالية';
	@override String get scope_title => 'كيف يعمل الوصول';
	@override String get scope_description => 'لا تضمن أدوار الحساب ومفاتيح الصلاحيات الوصول إلى كل سجل. يتحقق الخادم من كل إجراء ونطاقه. وتتطلب السلطة الأكاديمية الرسمية أدلة مؤسسية موثقة بشكل مستقل.';
	@override String get no_permissions => 'لم يتم إرجاع مفاتيح صلاحيات لهذا الحساب.';
	@override String get unavailable_title => 'معلومات وصول الحساب غير متاحة';
	@override String get unavailable_description => 'يجب اكتمال تحميل معلومات حسابك واجتياز فحوصات الوصول الحالية.';
}

// Path: academic_projects
class _TranslationsAcademicProjectsAr extends TranslationsAcademicProjectsEn {
	_TranslationsAcademicProjectsAr._(TranslationsAr root) : this._root = root, super.internal(root);

	final TranslationsAr _root; // ignore: unused_field

	// Translations
	@override String get workspace => 'المشاريع الأكاديمية';
	@override String get new_project => 'مشروع جديد';
	@override String get edit_project => 'تعديل المسودة';
	@override String get available => 'المشاريع المتاحة';
	@override String get myTeams => 'فرقي';
	@override String get invitations => 'الدعوات';
	@override String get manage => 'إدارة المشاريع';
	@override String get search => 'ابحث باسم المشروع أو المادة';
	@override String get project_kind => 'نوع المشروع';
	@override String get all_types => 'كل الأنواع';
	@override String get kind_course => 'مشروع مادة';
	@override String get kind_specialization => 'مشروع تخصص';
	@override String get kind_graduation => 'مشروع تخرج';
	@override String get kind_general => 'مشروع عام';
	@override String get study_level => 'المستوى الدراسي';
	@override String get team_size => 'عدد أعضاء الفريق';
	@override String get same_section => 'نفس الجروب والسكشن';
	@override String get same_group => 'نفس الجروب';
	@override String get same_specialization => 'نفس التخصص';
	@override String get same_college => 'نفس الكلية';
	@override String get team_scope => 'نطاق اختيار الأعضاء';
	@override String get team_rules => 'شروط تكوين الفريق';
	@override String get min_members => 'الحد الأدنى للأعضاء';
	@override String get max_members => 'الحد الأقصى للأعضاء';
	@override String get team_deadline => 'آخر موعد لتكوين الفريق';
	@override String get submission_deadline => 'آخر موعد للتسليم';
	@override String get opens_at => 'موعد الفتح';
	@override String get deadlines => 'المواعيد النهائية';
	@override String get no_term => 'لم يُحدد فصل دراسي نشط.';
	@override String get no_projects => 'لا توجد مشاريع متاحة.';
	@override String get no_teams => 'لا توجد فرق حتى الآن.';
	@override String get no_invitations => 'لا توجد دعوات حتى الآن.';
	@override String get refresh => 'تحديث';
	@override String get expires => 'تنتهي في';
	@override String get accept => 'قبول';
	@override String get decline => 'رفض';
	@override String get title_en => 'العنوان بالإنجليزية';
	@override String get title_ar => 'العنوان بالعربية';
	@override String get description => 'الوصف';
	@override String get academic_scope => 'النطاق الأكاديمي';
	@override String get course => 'المادة';
	@override String get department => 'القسم';
	@override String get program => 'التخصص';
	@override String get all_programs => 'كل التخصصات المؤهلة';
	@override String get requirements => 'المتطلبات والتعليمات';
	@override String get deliverables => 'التسليمات المطلوبة';
	@override String get deliverable_title => 'اسم التسليم';
	@override String get deliverable_type => 'نوع التسليم';
	@override String get type_text => 'نص';
	@override String get type_link => 'رابط HTTPS';
	@override String get type_file => 'ملف';
	@override String get required_field => 'إلزامي';
	@override String get optional => 'اختياري';
	@override String get add_deliverable => 'إضافة تسليم';
	@override String get remove => 'إزالة';
	@override String get rubric => 'معايير التقييم';
	@override String get criterion => 'معيار التقييم';
	@override String get points => 'الدرجة القصوى';
	@override String get add_criterion => 'إضافة معيار تقييم';
	@override String get invalid_configuration => 'تحقق من النطاق والأعداد والدرجات وترتيب المواعيد.';
	@override String get save_draft => 'حفظ المسودة';
	@override String get project_details => 'تفاصيل المشروع';
	@override String get publish => 'نشر المشروع';
	@override String get close_project => 'إغلاق المشروع';
	@override String get cancel_project => 'إلغاء المشروع';
	@override String get confirm_action => 'أكد هذه العملية قبل المتابعة.';
	@override String get none => 'لا يوجد';
	@override String get create_team => 'إنشاء فريق';
	@override String get create_team_help => 'أنشئ فريقك ثم ادعُ الطلاب المؤهلين بالرقم الجامعي.';
	@override String get team_registration_closed => 'فترة تكوين الفرق مغلقة.';
	@override String get team_name => 'اسم الفريق';
	@override String get minimum_met => 'تم الوصول إلى الحد الأدنى للأعضاء.';
	@override String get minimum_not_met => 'يلزم قبول أعضاء إضافيين.';
	@override String get leader => 'قائد الفريق';
	@override String get transfer_leader => 'نقل قيادة الفريق';
	@override String get remove_member => 'إزالة عضو';
	@override String get invite_help => 'أدخل الأرقام الجامعية بدقة، وافصل بينها بفاصلة أو سطر جديد. الدعوات لا تحجز مقاعد.';
	@override String get student_numbers => 'الأرقام الجامعية';
	@override String get send_invites => 'إرسال الدعوات';
	@override String get invalid_student_numbers => 'أدخل من 1 إلى 20 رقمًا جامعيًا.';
	@override String get team_full => 'الفريق مكتمل العدد.';
	@override String get lock => 'اعتماد الفريق وإغلاق التكوين';
	@override String get disband => 'حل الفريق';
	@override String get leave => 'مغادرة الفريق';
	@override String get revoke_invite => 'إلغاء الدعوة';
	@override String get teams => 'الفرق';
	@override String get submissions => 'التسليمات';
	@override String get no_submissions => 'لا توجد تسليمات حتى الآن.';
	@override String get submit => 'تسليم المشروع';
	@override String get submit_revision => 'تسليم إصدار جديد';
	@override String get version => 'الإصدار';
	@override String get grade => 'الدرجة';
	@override String get review => 'مراجعة وتقييم التسليم';
	@override String get feedback => 'ملاحظات التقييم';
	@override String get invalid_score => 'أدخل درجة ضمن الحد المسموح.';
	@override String get https_required => 'أدخل رابط HTTPS صالحًا.';
	@override String get file_not_available => 'رفع الملفات المطلوبة غير متاح بعد. تواصل مع مشرف المشروع.';
	@override String get status_draft => 'مسودة';
	@override String get status_published => 'منشور';
	@override String get status_closed => 'مغلق';
	@override String get status_cancelled => 'ملغى';
	@override String get status_forming => 'قيد التكوين';
	@override String get status_locked => 'معتمد';
	@override String get status_submitted => 'تم التسليم';
	@override String get status_disbanded => 'تم حل الفريق';
	@override String get status_pending => 'قيد الانتظار';
	@override String get status_accepted => 'تم القبول';
	@override String get status_declined => 'تم الرفض';
	@override String get status_revoked => 'ملغاة أو لم تعد مؤهلة';
	@override String get status_expired => 'منتهية';
	@override String get status_unavailable => 'الطالب غير متاح أو غير مؤهل';
	@override String get status_rate_limited => 'تم بلوغ حد الدعوات';
}

// Path: registration_receipt
class _TranslationsRegistrationReceiptAr extends TranslationsRegistrationReceiptEn {
	_TranslationsRegistrationReceiptAr._(TranslationsAr root) : this._root = root, super.internal(root);

	final TranslationsAr _root; // ignore: unused_field

	// Translations
	@override String get request_submitted => 'تم إرسال طلب التسجيل';
	@override String get checking_request => 'جارٍ التحقق من استلام الطلب. لا تُرسل طلبًا آخر.';
	@override String get schedule_confirmed => 'تم اعتماد الجدول';
	@override String get schedule_waiting_payment => 'اختيار الجدول بانتظار دفع الفاتورة.';
	@override String get schedule_payment_review => 'الجدول مقفل حتى انتهاء مراجعة الدفع.';
	@override String get schedule_finalization => 'تم استلام الدفع؛ بانتظار اعتماد الجدول النهائي.';
	@override String get schedule_hold_expired => 'انتهت مهلة حجز الجدول؛ طلب التسجيل الحالي ما زال مقفلًا.';
	@override String get course_selection => 'اختيار المواد';
	@override String get selection_locked => 'الاختيارات المرسلة مقفلة لهذا الفصل الدراسي.';
	@override String get timetable_selection => 'اختيار الجدول';
	@override String get hold_help => 'تواصل مع الشؤون الأكاديمية لمعالجة الفاتورة وطلب التسجيل الحالي قبل أي إجراء آخر.';
	@override String get view_invoice => 'عرض الفاتورة';
	@override String get check_status => 'التحقق من حالة التسجيل';
	@override String get request_details => 'تفاصيل طلب التسجيل المرسل';
	@override String get credit_price => 'سعر الساعة المعتمدة';
	@override String get submitted_at => 'تاريخ إرسال الطلب';
	@override String get hold_expires => 'انتهاء مهلة الحجز';
	@override String get submitted_courses => 'المواد المرسلة';
}

// Path: onboarding.language
class _TranslationsOnboardingLanguageAr extends TranslationsOnboardingLanguageEn {
	_TranslationsOnboardingLanguageAr._(TranslationsAr root) : this._root = root, super.internal(root);

	final TranslationsAr _root; // ignore: unused_field

	// Translations
	@override String get title => 'اختر لغتك';
	@override String get subtitle => 'اختر لغتك المفضلة';
	@override String get english => 'الإنجليزية (English)';
	@override String get arabic => 'العربية';
	@override String get german => 'الألمانية (Deutsch)';
	@override String get chinese => 'الصينية (中文)';
	@override String get hint => 'يمكنك تغيير هذا لاحقاً من الإعدادات';
}

// Path: onboarding.faculties_directory
class _TranslationsOnboardingFacultiesDirectoryAr extends TranslationsOnboardingFacultiesDirectoryEn {
	_TranslationsOnboardingFacultiesDirectoryAr._(TranslationsAr root) : this._root = root, super.internal(root);

	final TranslationsAr _root; // ignore: unused_field

	// Translations
	@override String get title => 'كلياتنا';
	@override String get subtitle => 'استكشف بوابة جامعة حورس الأكاديمية المتنوعة';
}

// Path: onboarding.style
class _TranslationsOnboardingStyleAr extends TranslationsOnboardingStyleEn {
	_TranslationsOnboardingStyleAr._(TranslationsAr root) : this._root = root, super.internal(root);

	final TranslationsAr _root; // ignore: unused_field

	// Translations
	@override String get title => 'اختر النمط';
	@override String get subtitle => 'اختر تصميم الواجهة الذي تفضله';
	@override late final _TranslationsOnboardingStyleClassicAr classic = _TranslationsOnboardingStyleClassicAr._(_root);
	@override late final _TranslationsOnboardingStyleGlassAr glass = _TranslationsOnboardingStyleGlassAr._(_root);
}

// Path: onboarding.theme
class _TranslationsOnboardingThemeAr extends TranslationsOnboardingThemeEn {
	_TranslationsOnboardingThemeAr._(TranslationsAr root) : this._root = root, super.internal(root);

	final TranslationsAr _root; // ignore: unused_field

	// Translations
	@override String get title => 'اختر السمة';
	@override String get subtitle => 'فاتح أو داكن، الخيار لك';
	@override String get light => 'فاتح';
	@override String get dark => 'داكن';
}

// Path: auth.splash
class _TranslationsAuthSplashAr extends TranslationsAuthSplashEn {
	_TranslationsAuthSplashAr._(TranslationsAr root) : this._root = root, super.internal(root);

	final TranslationsAr _root; // ignore: unused_field

	// Translations
	@override String get welcome_prefix => 'مرحباً،';
}

// Path: auth.guest_registration
class _TranslationsAuthGuestRegistrationAr extends TranslationsAuthGuestRegistrationEn {
	_TranslationsAuthGuestRegistrationAr._(TranslationsAr root) : this._root = root, super.internal(root);

	final TranslationsAr _root; // ignore: unused_field

	// Translations
	@override String get title => 'إنشاء حساب زائر';
	@override String get subtitle => 'تتيح حسابات الزوار الوصول إلى المعلومات الجامعية العامة فقط.';
	@override String get full_name => 'الاسم الكامل';
	@override String get email => 'البريد الجامعي';
	@override String get password => 'كلمة المرور';
	@override String get confirm_password => 'تأكيد كلمة المرور';
	@override String get submit => 'إنشاء حساب زائر';
	@override String get validation => 'أكمل جميع الحقول واستخدم بريدًا صالحًا ينتهي بـ @horus.edu.eg.';
	@override String get password_mismatch => 'كلمتا المرور غير متطابقتين.';
	@override String get request_failed => 'تعذر إنشاء الحساب. تحقق من البيانات ثم حاول مجددًا.';
	@override String get already_have_account => 'لديك حساب بالفعل؟ سجّل الدخول';
	@override String get confirmation_required => 'راجع بريدك الإلكتروني لتأكيد حسابك قبل تسجيل الدخول.';
}

// Path: auth.access_pending
class _TranslationsAuthAccessPendingAr extends TranslationsAuthAccessPendingEn {
	_TranslationsAuthAccessPendingAr._(TranslationsAr root) : this._root = root, super.internal(root);

	final TranslationsAr _root; // ignore: unused_field

	// Translations
	@override String get title => 'الصلاحية قيد الانتظار';
	@override String get body => 'لا يملك هذا الحساب دورًا جامعيًا نشطًا. تواصل مع دعم الجامعة إذا كنت تعتقد أن هذا خطأ.';
	@override String get sign_out => 'تسجيل الخروج';
	@override String get profile_missing => 'هذا الحساب غير مرتبط بملف شخصي في هورس. تواصل مع دعم الجامعة.';
	@override String get profile_load_failed => 'تعذر تحميل صلاحيات الحساب. تحقق من الاتصال ثم سجّل الدخول مجددًا.';
}

// Path: auth.login
class _TranslationsAuthLoginAr extends TranslationsAuthLoginEn {
	_TranslationsAuthLoginAr._(TranslationsAr root) : this._root = root, super.internal(root);

	final TranslationsAr _root; // ignore: unused_field

	// Translations
	@override String get welcome => 'مرحباً بعودتك';
	@override String get subtitle => 'سجل الدخول للمتابعة';
	@override String get email => 'البريد الإلكتروني';
	@override String get email_hint => 'أدخل بريدك الجامعي الكامل أو اسم المستخدم';
	@override String get password => 'كلمة المرور';
	@override String get required_fields => 'أدخل البريد الإلكتروني وكلمة المرور.';
	@override String get invalid_email => 'استخدم بريدًا جامعيًا صالحًا ينتهي بـ @horus.edu.eg.';
	@override String get sign_in_failed => 'تعذر تسجيل الدخول. تحقق من بياناتك ثم حاول مجددًا.';
	@override String get forgot_password => 'نسيت كلمة المرور؟';
	@override String get submit => 'تسجيل الدخول';
	@override String get guest => 'تصفح كزائر';
	@override String get email_not_confirmed => 'أكد بريدك الإلكتروني قبل تسجيل الدخول.';
	@override String get network_error => 'تعذر الاتصال بهورس. تحقق من اتصالك بالإنترنت ثم حاول مجددًا.';
	@override String get too_many_attempts => 'تكررت محاولات تسجيل الدخول. انتظر قليلًا ثم حاول مجددًا.';
	@override String get account_unavailable => 'لا يمكن تسجيل الدخول بهذا الحساب. تواصل مع دعم الجامعة.';
}

// Path: auth.forgot_password
class _TranslationsAuthForgotPasswordAr extends TranslationsAuthForgotPasswordEn {
	_TranslationsAuthForgotPasswordAr._(TranslationsAr root) : this._root = root, super.internal(root);

	final TranslationsAr _root; // ignore: unused_field

	// Translations
	@override String get title => 'نسيت كلمة المرور';
	@override String get subtitle => 'اختر طريقة الاستعادة';
	@override String get method_online => 'طلب إلكتروني';
	@override String get phone_label => 'رقم الهاتف';
	@override String get upload_id => 'رفع صورة الهوية';
	@override String get upload_id_hint => 'اضغط لرفع صورة واضحة لهويتك الجامعية';
	@override String get submit => 'إرسال الطلب';
	@override String get back => 'العودة لتسجيل الدخول';
	@override String get error_empty_phone => 'الرجاء إدخال رقم الهاتف';
	@override String get error_empty_email => 'الرجاء إدخال البريد الإلكتروني';
	@override String get error_no_id => 'يرجى تحميل صورة الهوية';
	@override String get success => 'تم تقديم الطلب بنجاح';
	@override String get id_uploaded => 'تم تحميل الهوية';
	@override String get back_to_login => 'العودة إلى تسجيل الدخول';
	@override String get choose_account_recovery_method => 'اختر طريقة استرداد الحساب';
}

// Path: auth.password_policy
class _TranslationsAuthPasswordPolicyAr extends TranslationsAuthPasswordPolicyEn {
	_TranslationsAuthPasswordPolicyAr._(TranslationsAr root) : this._root = root, super.internal(root);

	final TranslationsAr _root; // ignore: unused_field

	// Translations
	@override String get requirements => 'استخدم 12 حرفًا على الأقل، تشمل أحرفًا إنجليزية كبيرة وصغيرة ورقمًا ورمزًا (مثل ! أو @).';
	@override String get rejected => 'رفض الخادم كلمة المرور. اختر كلمة مرور أقوى تستوفي المتطلبات.';
	@override String get network_error => 'تعذر تغيير كلمة المرور. تحقق من اتصالك وحاول مجددًا.';
	@override String get rate_limited => 'طلبات كثيرة. انتظر قليلًا وحاول مجددًا.';
	@override String get sign_in_again => 'سجّل الدخول مجددًا قبل تغيير كلمة المرور.';
	@override String get not_allowed => 'لا يمكنك تغيير كلمة المرور الآن. تواصل مع دعم الجامعة.';
	@override String get update_failed => 'تعذر تغيير كلمة المرور. حاول مجددًا.';
}

// Path: auth.recovery
class _TranslationsAuthRecoveryAr extends TranslationsAuthRecoveryEn {
	_TranslationsAuthRecoveryAr._(TranslationsAr root) : this._root = root, super.internal(root);

	final TranslationsAr _root; // ignore: unused_field

	// Translations
	@override String get intro => 'استعادة حسابك';
	@override String get identity => 'بيانات الحساب';
	@override String get student_id => 'الرقم الجامعي للطالب';
	@override String get phone => 'رقم الهاتف الموثق (+رمز الدولة)';
	@override String get email => 'البريد الإلكتروني المسجل بالكامل';
	@override String get kContinue => 'متابعة';
	@override String get image => 'البطاقة الجامعية';
	@override String get image_hint => 'اختر صورة واضحة بصيغة JPEG أو PNG أو WebP (حتى 5 ميغابايت). يمكنك استبدالها قبل المتابعة.';
	@override String get choose_image => 'اختر صورة';
	@override String get replace_image => 'استبدل الصورة';
	@override String get send_code => 'المتابعة إلى التحقق برسالة نصية';
	@override String get code => 'رمز التحقق عبر الرسائل النصية';
	@override String get code_hint => 'إذا طابقت بياناتك حسابًا نشطًا به هاتف موثق، سيصل الرمز إلى ذلك الهاتف. وإلا فتواصل مع تقنية المعلومات بالجامعة.';
	@override String get verify => 'تحقق من الرمز';
	@override String get resend => 'إعادة إرسال الرمز';
	@override String get password => 'كلمة المرور الجديدة';
	@override String get confirm_password => 'تأكيد كلمة المرور الجديدة';
	@override String get set_password => 'تعيين كلمة المرور';
	@override String get success_title => 'تم تغيير كلمة المرور';
	@override String get success_body => 'تم تغيير كلمة مرورك. سجل الدخول بكلمة المرور الجديدة.';
	@override String get login => 'العودة إلى تسجيل الدخول';
	@override String get it_title => 'هل تحتاج مساعدة تقنية المعلومات؟';
	@override String get it_body => 'إذا تعذر تلقي الرمز على هاتفك الموثق سابقًا، زر تقنية المعلومات بالجامعة مع بطاقتك الجامعية.';
	@override String get invalid_identity => 'أدخل البريد الكامل والرقم الجامعي والهاتف الموثق بالصيغة الدولية.';
	@override String get invalid_image => 'اختر صورة صالحة لا تتجاوز 5 ميغابايت.';
	@override String get missing_image => 'اختر صورة بطاقتك الجامعية أولًا.';
	@override String get invalid_code => 'أدخل الرمز المكون من ستة أرقام.';
	@override String get password_mismatch => 'كلمتا المرور غير متطابقتين.';
	@override String get service_error => 'خدمة الاستعادة غير متاحة. حاول لاحقًا أو تواصل مع تقنية المعلومات.';
	@override String get code_error => 'الرمز غير صحيح أو منتهي الصلاحية. حاول مجددًا أو اطلب رمزًا جديدًا.';
	@override String get reset_error => 'انتهت صلاحية طلب إعادة التعيين أو استُخدم سابقًا. ابدأ من جديد.';
	@override String get rate_limited => 'محاولات كثيرة. انتظر قبل المحاولة مجددًا.';
	@override String get pending => 'تحقق من هاتفك الموثق سابقًا إذا طابقت بياناتك.';
	@override String get cancel => 'إلغاء الاستعادة';
}

// Path: auth.experience
class _TranslationsAuthExperienceAr extends TranslationsAuthExperienceEn {
	_TranslationsAuthExperienceAr._(TranslationsAr root) : this._root = root, super.internal(root);

	final TranslationsAr _root; // ignore: unused_field

	// Translations
	@override String get hero_eyebrow => 'جامعة حورس';
	@override String get hero_title => 'مرحبا بكم في الجامعة الذكية';
	@override String get hero_body => 'سجل الدخول للمتابعة';
	@override String get welcome_title => 'بوابة حورس';
	@override String get welcome_body => 'مرحبا بكم في الجامعة الذكية';
	@override String get welcome_back_body => 'سجل الدخول للمتابعة';
	@override String get sign_in_title => 'تسجيل الدخول';
	@override String get feature_learning => 'المقررات';
	@override String get feature_community => 'الرسائل';
	@override String get enter_app => 'ابدأ الآن';
	@override String get confirm_email_title => 'تحقق من بريدك';
	@override String get automatic_preferences => 'تتبع اللغة والمظهر إعدادات جهازك تلقائيًا.';
	@override String greeting({required Object name}) => 'أهلًا، ${name}';
	@override String get recovery_body => 'استعد حسابك بالتحقق من هويتك والرمز، ثم تعيين كلمة مرور جديدة.';
	@override String recovery_progress({required Object current, required Object total}) => 'الخطوة ${current} من ${total}';
	@override String get email_domain => '@horus.edu.eg';
}

// Path: home.tabs
class _TranslationsHomeTabsAr extends TranslationsHomeTabsEn {
	_TranslationsHomeTabsAr._(TranslationsAr root) : this._root = root, super.internal(root);

	final TranslationsAr _root; // ignore: unused_field

	// Translations
	@override String get home => 'الرئيسية';
	@override String get colleges => 'الكليات';
	@override String get student => 'الطالب';
	@override String get search => 'بحث';
	@override String get notifications => 'الإشعارات';
	@override String get profile => 'الملف الشخصي';
}

// Path: settings.sections
class _TranslationsSettingsSectionsAr extends TranslationsSettingsSectionsEn {
	_TranslationsSettingsSectionsAr._(TranslationsAr root) : this._root = root, super.internal(root);

	final TranslationsAr _root; // ignore: unused_field

	// Translations
	@override String get account => 'الحساب';
	@override String get display => 'العرض';
	@override String get notifications => 'التنبيهات';
	@override String get about => 'حول';
}

// Path: settings.tiles
class _TranslationsSettingsTilesAr extends TranslationsSettingsTilesEn {
	_TranslationsSettingsTilesAr._(TranslationsAr root) : this._root = root, super.internal(root);

	final TranslationsAr _root; // ignore: unused_field

	// Translations
	@override String get edit_profile => 'تعديل الملف الشخصي';
	@override String get change_password => 'تغيير كلمة المرور';
	@override String get dark_mode => 'الوضع الليلي';
	@override String get language => 'اللغة';
	@override String get ui_style => 'نمط الواجهة';
	@override String get app_notifications => 'تنبيهات التطبيق';
	@override String get test_notifications => 'تجربة الإشعارات';
	@override String get about_app => 'عن التطبيق';
	@override String get privacy_policy => 'سياسة الخصوصية';
	@override String get logout => 'تسجيل الخروج';
}

// Path: settings.messages
class _TranslationsSettingsMessagesAr extends TranslationsSettingsMessagesEn {
	_TranslationsSettingsMessagesAr._(TranslationsAr root) : this._root = root, super.internal(root);

	final TranslationsAr _root; // ignore: unused_field

	// Translations
	@override String get switching_theme => 'جاري تغيير المظهر...';
	@override String get changing_language => 'جاري تغيير اللغة...';
	@override String get rebuilding_design => 'جاري إعادة بناء التصميم...';
}

// Path: colleges.details
class _TranslationsCollegesDetailsAr extends TranslationsCollegesDetailsEn {
	_TranslationsCollegesDetailsAr._(TranslationsAr root) : this._root = root, super.internal(root);

	final TranslationsAr _root; // ignore: unused_field

	// Translations
	@override String get dean => 'عميد الكلية';
	@override String get staff => 'الهيئة التدريسية';
	@override String get view_all => 'عرض الكل';
	@override String get departments => 'الأقسام العلمية';
	@override String get explore_majors => 'استكشف التخصصات المتاحة';
	@override String get majors => 'تخصص';
	@override String get dean_title => 'العميد';
	@override String get staff_member => 'عضو هيئة تدريس';
	@override String get vice_dean => 'وكيل الكلية';
	@override String get head_of_dept => 'رئيس قسم';
	@override String get assoc_prof => 'أستاذ مشارك';
	@override String get academic_statistics => 'الإحصائيات الأكاديمية';
	@override String get students => 'الطلاب';
	@override String get academic_staff => 'أعضاء هيئة التدريس';
	@override String get teaching_assistants => 'الهيئة المعاونة';
	@override String get published_articles => 'الأبحاث المنشورة';
}

// Path: colleges.departments
class _TranslationsCollegesDepartmentsAr extends TranslationsCollegesDepartmentsEn {
	_TranslationsCollegesDepartmentsAr._(TranslationsAr root) : this._root = root, super.internal(root);

	final TranslationsAr _root; // ignore: unused_field

	// Translations
	@override String get medical_laboratories_technology => 'تكنولوجيا المختبرات الطبية';
	@override String get radiology_and_imaging_technology => 'تكنولوجيا الأشعة والتصوير الطبي';
	@override String get respiratory_care_technology => 'تكنولوجيا الرعاية التنفسية';
	@override String get dental_prosthetics_technology => 'تكنولوجيا تركيبات الأسنان';
	@override String get health_administration_and_informatics_technology => 'تكنولوجيا الإدارة والمعلوماتية الصحية';
	@override String get accounting => 'المحاسبة';
	@override String get business_management => 'إدارة الأعمال';
	@override String get economics => 'الاقتصاد';
	@override String get marketing => 'التسويق';
	@override String get accounting_program_english => 'برنامج المحاسبة باللغة الإنجليزية';
	@override String get business_administration_program_english => 'برنامج إدارة الأعمال باللغة الإنجليزية';
	@override String get basic_sciences_in_dentistry => 'قسم العلوم الاساسية فى طب الاسنان';
	@override String get basic_medical_and_clinical_sciences => 'قسم العلوم الطبية الاساسية و السريرية';
	@override String get oral_and_maxillofacial_surgery => 'قسم جراحة الفم و الوجه و الفكين';
	@override String get orthodontics_and_pediatric_dentistry => 'قسم التقويم و طب اسنان الاطفال';
	@override String get periodontics_and_oral_medicine => 'قسم امراض اللثة وطب الفم';
	@override String get prosthodontics => 'قسم الاستعاضة الصناعية';
	@override String get conservative_dentistry_and_endodontics => 'قسم العلاج التحفظى وترميم الاسنان';
	@override String get architectural_engineering => 'قسم الهندسة المعمارية';
	@override String get basic_sciences => 'قسم العلوم الأساسية';
	@override String get civil_engineering => 'قسم الهندسة المدنية';
	@override String get mechanical_engineering => 'قسم الهندسة الميكانيكية';
	@override String get electrical_engineering => 'قسم الهندسة الكهربائية';
	@override String get artificial_intelligence_engineering => 'قسم هندسة الذكاء الاصطناعي';
	@override String get interior_design_and_architecture => 'برنامج التصميم والعمارة الداخلية';
	@override String get furniture_design_and_production_technology => 'برنامج تكنولوجيا تصميم وانتاج الاثاث';
	@override String get graphics_and_digital_arts => 'برنامج الجرافيك والفنون الرقمية';
	@override String get animation_and_multimedia => 'برنامج الرسوم المتحركة والوسائط المتعددة';
	@override String get medical_education => 'قسم التعليم الطبي';
	@override String get histology_and_cell_biology => 'قسم علم الأنسجة وبيولوجيا الخلية';
	@override String get clinical_pharmacy => 'قسم الصيدلة السريرية';
	@override String get human_anatomy_and_embryology => 'قسم التشريح البشري وعلم الأجنة';
	@override String get medical_physiology => 'قسم علم وظائف الأعضاء الطبية';
	@override String get medical_microbiology_and_immunology => 'قسم علم الأحياء الدقيقة الطبية وعلم المناعة';
	@override String get forensic_medicine_and_toxicology => 'قسم الطب الشرعي وعلم السموم السريري';
	@override String get community_medicine_and_public_health => 'قسم الطب المجتمعي والصحة العامة';
	@override String get biochemistry => 'قسم الكيمياء الحيوية';
	@override String get pathology => 'قسم علم الأمراض';
	@override String get english_language_program => 'برنامج اللغة الإنجليزية';
	@override String get german_language_program => 'برنامج اللغة الألمانية';
	@override String get chinese_language_program => 'برنامج اللغة الصينية';
	@override String get french_department => 'قسم اللغة الفرنسية';
	@override String get translation_department => 'قسم الترجمة';
	@override String get pharmaceutical_chemistry => 'الكيمياء الصيدلية';
	@override String get pharmacology_and_biochemistry => 'الأدوية و الكيمياء الحيوية';
	@override String get pharmacognosy => 'العقاقير';
	@override String get microbiology_and_immunology => 'الميكروبيولوجي والمناعة';
	@override String get pharmaceutical_technology => 'التكنولوجيا الصيدلية';
	@override String get pharmacy_practice => 'الممارسة الصيدلية';
	@override String get basic_sciences_pt => 'قسم العلوم الاساسية';
	@override String get biomechanics => 'قسم الميكانيكا الحيوية';
	@override String get pt_internal_medicine_and_geriatrics => 'قسم العلاج الطبيعي للأمراض الباطنية والمسنين';
	@override String get pt_womens_health => 'قسم العلاج الطبيعي لصحة المرأة';
	@override String get pt_surgery_and_integumentary => 'قسم العلاج الطبيعي للجراحة والأغشية';
	@override String get pt_orthopedics => 'قسم العلاج الطبيعي لأمراض العظام وجراحتها';
	@override String get pt_neurology => 'قسم العلاج الطبيعي لأمراض الأعصاب وجراحتها';
	@override String get pt_pediatrics => 'قسم العلاج الطبيعي لأمراض الأطفال';
	@override String get artificial_biomedical_computing => 'الحوسبة الطبية الحيوية الاصطناعية';
	@override String get artificial_cybersecurity => 'الأمن السيبراني';
	@override String get ai_and_data_science => 'الذكاء الاصطناعي وعلوم البيانات';
	@override String get ai_for_robotics => 'الذكاء الاصطناعي للروبوتات';
	@override String get smart_systems => 'الأنظمة الذكية';
}

// Path: transcript.overview
class _TranslationsTranscriptOverviewAr extends TranslationsTranscriptOverviewEn {
	_TranslationsTranscriptOverviewAr._(TranslationsAr root) : this._root = root, super.internal(root);

	final TranslationsAr _root; // ignore: unused_field

	// Translations
	@override String get gpa => 'المعدل التراكمي';
	@override String get credits => 'الساعات المكتسبة';
	@override String get standing => 'الحالة الأكاديمية';
	@override String get active => 'وضع جيد';
}

// Path: transcript.semester
class _TranslationsTranscriptSemesterAr extends TranslationsTranscriptSemesterEn {
	_TranslationsTranscriptSemesterAr._(TranslationsAr root) : this._root = root, super.internal(root);

	final TranslationsAr _root; // ignore: unused_field

	// Translations
	@override String get fall => 'الفصل الدراسي الأول';
	@override String get spring => 'الفصل الدراسي الثاني';
	@override String get summer => 'فصل دراسي صيفي';
}

// Path: transcript.course
class _TranslationsTranscriptCourseAr extends TranslationsTranscriptCourseEn {
	_TranslationsTranscriptCourseAr._(TranslationsAr root) : this._root = root, super.internal(root);

	final TranslationsAr _root; // ignore: unused_field

	// Translations
	@override String get grade => 'الدرجة';
	@override String get credits => 'ساعة';
	@override late final _TranslationsTranscriptCourseStatusAr status = _TranslationsTranscriptCourseStatusAr._(_root);
}

// Path: academic_progress.categories
class _TranslationsAcademicProgressCategoriesAr extends TranslationsAcademicProgressCategoriesEn {
	_TranslationsAcademicProgressCategoriesAr._(TranslationsAr root) : this._root = root, super.internal(root);

	final TranslationsAr _root; // ignore: unused_field

	// Translations
	@override String get university => 'متطلبات الجامعة';
	@override String get faculty => 'متطلبات الكلية';
	@override String get major => 'متطلبات التخصص';
	@override String get electives => 'المواد الاختيارية';
	@override String get university_name => 'جامعة حورس';
}

// Path: academic_progress.status
class _TranslationsAcademicProgressStatusAr extends TranslationsAcademicProgressStatusEn {
	_TranslationsAcademicProgressStatusAr._(TranslationsAr root) : this._root = root, super.internal(root);

	final TranslationsAr _root; // ignore: unused_field

	// Translations
	@override String get completed => 'مكتمل';
	@override String get in_progress => 'قيد الدراسة';
	@override String get remaining => 'متبقي';
	@override String get requirement_met => 'تم استيفاء المتطلب';
}

// Path: action_plan.status
class _TranslationsActionPlanStatusAr extends TranslationsActionPlanStatusEn {
	_TranslationsActionPlanStatusAr._(TranslationsAr root) : this._root = root, super.internal(root);

	final TranslationsAr _root; // ignore: unused_field

	// Translations
	@override String get planned => 'مخطط له';
	@override String get enrolled => 'مسجل';
	@override String get passed => 'ناجح';
	@override String get failed => 'راسب';
	@override String get withdrawn => 'منسحب';
	@override String get unknown => 'الحالة غير متاحة';
}

// Path: course_workspace.s2_grades
class _TranslationsCourseWorkspaceS2GradesAr extends TranslationsCourseWorkspaceS2GradesEn {
	_TranslationsCourseWorkspaceS2GradesAr._(TranslationsAr root) : this._root = root, super.internal(root);

	final TranslationsAr _root; // ignore: unused_field

	// Translations
	@override String get intro => 'إدخال الدرجات لأعضاء هيئة التدريس لهذا المقرر والفصل. ستظل نتائج الطلاب غير متاحة حتى مرحلة لاحقة من S2.';
	@override String get not_configured => 'لم يتم إعداد سياق درجات لهذا المقرر في الفصل الحالي.';
	@override String get permission_denied => 'ليست لديك صلاحية الوصول إلى سياق الدرجات هذا.';
	@override String get load_error => 'تعذر تحميل الدرجات. حاول مرة أخرى.';
	@override String get draft => 'مسودة';
	@override String get submitted => 'تم الإرسال — التعديل مقفل';
	@override String get returned => 'معاد للمراجعة — يمكن التعديل';
	@override String get published => 'منشور — التعديل مقفل';
	@override String get structure => 'هيكل الدرجات';
	@override String get component => 'المكوّن';
	@override String get maximum => 'الدرجة القصوى';
	@override String get kind => 'نوع المكوّن';
	@override String get standard => 'عادي';
	@override String get final_exam => 'اختبار نهائي';
	@override String get add_component => 'إضافة مكوّن';
	@override String get update_component => 'حفظ المكوّن';
	@override String get delete_component => 'حذف المكوّن';
	@override String get component_en => 'اسم المكوّن (بالإنجليزية)';
	@override String get component_ar => 'اسم المكوّن (بالعربية)';
	@override String get component_key => 'معرّف المكوّن';
	@override String get order => 'ترتيب العرض';
	@override String get total => 'مجموع الهيكل';
	@override String get student_marks => 'درجات الطلاب';
	@override String get not_entered => 'غير مدخلة';
	@override String get absent => 'غياب عن الاختبار النهائي';
	@override String get clear_absence => 'إلغاء الغياب';
	@override String get save_marks => 'حفظ الدرجات';
	@override String get submit => 'إرسال للمراجعة الأكاديمية';
	@override String get resubmit => 'إعادة الإرسال للمراجعة الأكاديمية';
	@override String get submit_confirm => 'هل تريد إرسال جميع درجات هذا المقرر والفصل الدراسي؟ سيُقفل تعديل الدرجات بعد الإرسال.';
	@override String get cancel => 'إلغاء';
	@override String get confirm => 'تأكيد الإرسال';
	@override String get incomplete => 'غير مكتمل — يلزم إدخال درجة لكل مكوّن أو تسجيل غياب مصرح به عن النهائي.';
	@override String get ready => 'مكتمل';
	@override String get invalid => 'غير صالح';
	@override String get no_students => 'لا توجد محاولات طلاب معتمدة لهذا المقرر والفصل.';
	@override String get student => 'الطالب';
	@override String get marks_saved => 'تم حفظ الدرجات على الخادم.';
	@override String get structure_saved => 'تم حفظ هيكل الدرجات.';
	@override String get submitted_ok => 'تم إرسال الدرجات وأصبح التعديل مقفلاً.';
	@override String get invalid_precision => 'يسمح بخانتين عشريتين كحد أقصى.';
	@override String get invalid_number => 'أدخل درجة غير سالبة ضمن الحد الأقصى للمكوّن.';
	@override String get server_error => 'تعذر الحفظ. تحقق من الصلاحية والقيم ثم أعد التحميل.';
	@override String get reload => 'إعادة التحميل';
	@override String get preview => 'معاينة الخادم';
	@override String get status => 'حالة التحقق';
	@override String get gpa_preview_notice => 'هذه معاينة تدريسية لمسودة وليست نتيجة منشورة للطالب.';
	@override String get locked => 'سياق الدرجات للقراءة فقط.';
	@override String get no_context => 'لم يتم إعداد الدرجات لهذا المقرر والفصل بعد.';
	@override String get select_student => 'اختر طالباً';
	@override String get student_total => 'المجموع العددي';
	@override String get abs_status => 'تم تسجيل الغياب عن النهائي';
	@override String get future_student => 'ستتوفر درجات الطالب المنشورة في مرحلة لاحقة من S2.';
	@override String get manage_structure => 'تعديل الهيكل';
	@override String get enter_marks => 'إدخال الدرجات';
	@override String get save => 'حفظ';
	@override String get edit => 'تعديل';
	@override String get remove => 'إزالة';
	@override String get not_classified => 'يتطلب تصنيف هذه الدرجة قراراً في مرحلة لاحقة من S2.';
	@override String get batch_too_large => 'احفظ 500 درجة معدلة كحد أقصى في كل مرة.';
	@override String get manage_ta_access => 'إدارة صلاحيات المعيدين';
	@override String get no_assigned_tas => 'لا يوجد معيدون مكلفون بهذا المقرر والفصل.';
	@override String get ta_access_saved => 'تم تحديث صلاحيات المعيد للمكوّن.';
}

// Path: attendance.subjects
class _TranslationsAttendanceSubjectsAr extends TranslationsAttendanceSubjectsEn {
	_TranslationsAttendanceSubjectsAr._(TranslationsAr root) : this._root = root, super.internal(root);

	final TranslationsAr _root; // ignore: unused_field

	// Translations
	@override String get ai => 'الذكاء الاصطناعي';
	@override String get machine_learning => 'تعلم الآلة';
	@override String get ethics => 'أخلاقيات المهنة';
	@override String get calculus => 'تفاضل متقدم';
}

// Path: professor.stats
class _TranslationsProfessorStatsAr extends TranslationsProfessorStatsEn {
	_TranslationsProfessorStatsAr._(TranslationsAr root) : this._root = root, super.internal(root);

	final TranslationsAr _root; // ignore: unused_field

	// Translations
	@override String get groups => 'المجموعات';
	@override String get students => 'إجمالي الطلاب';
	@override String get tas => 'المعيدين';
	@override String get rating => 'التقييم';
	@override String get shared_files => 'الملفات المشتركة';
	@override String get office_hours => 'الساعات المكتبية';
}

// Path: professor.quick_actions
class _TranslationsProfessorQuickActionsAr extends TranslationsProfessorQuickActionsEn {
	_TranslationsProfessorQuickActionsAr._(TranslationsAr root) : this._root = root, super.internal(root);

	final TranslationsAr _root; // ignore: unused_field

	// Translations
	@override String get urgent => 'عاجل';
	@override String get upload => 'رفع';
	@override String get message => 'مراسلة';
	@override String get action_clicked => 'تم النقر';
}

// Path: professor.profile
class _TranslationsProfessorProfileAr extends TranslationsProfessorProfileEn {
	_TranslationsProfessorProfileAr._(TranslationsAr root) : this._root = root, super.internal(root);

	final TranslationsAr _root; // ignore: unused_field

	// Translations
	@override String get urgent_announcements => 'التنبيهات العاجلة';
	@override String get teaching_assistants => 'المعيدين';
	@override String get shared_resources => 'المصادر المشتركة';
	@override String get office_hours => 'الساعات المكتبية';
}

// Path: roles.categories
class _TranslationsRolesCategoriesAr extends TranslationsRolesCategoriesEn {
	_TranslationsRolesCategoriesAr._(TranslationsAr root) : this._root = root, super.internal(root);

	final TranslationsAr _root; // ignore: unused_field

	// Translations
	@override String get academic_leadership => 'القيادة الأكاديمية';
	@override String get teaching_staff => 'الكادر التعليمي';
	@override String get student_affairs => 'الخدمات الطلابية';
	@override String get student_roles => 'رتب الطلاب';
	@override String get facilities_security => 'المرافق والأمن';
	@override String get external_roles => 'الخبراء الخارجيين';
}

// Path: roles.names
class _TranslationsRolesNamesAr extends TranslationsRolesNamesEn {
	_TranslationsRolesNamesAr._(TranslationsAr root) : this._root = root, super.internal(root);

	final TranslationsAr _root; // ignore: unused_field

	// Translations
	@override String get rector => 'مدير الجامعة';
	@override String get dean => 'عميد الكلية';
	@override String get department_head => 'رئيس القسم';
	@override String get academic_coordinator => 'المنسق الأكاديمي';
	@override String get professor => 'عضو هيئة تدريس';
	@override String get lecturer => 'محاضر';
	@override String get teaching_assistant => 'معيد / مساعد باحث';
	@override String get registrar_officer => 'مشرف القبول والتسجيل';
	@override String get academic_advisor => 'المرشد الأكاديمي';
	@override String get librarian => 'أمين المكتبة';
	@override String get freshman => 'طالب مستجد';
	@override String get regular_student => 'طالب منتظم';
	@override String get student => 'طالب';
	@override String get class_representative => 'رئيس الدفعة';
	@override String get alumni => 'خريج';
	@override String get dorm_supervisor => 'مشرف السكن';
	@override String get security_officer => 'مسؤول الأمن';
	@override String get guest => 'زائر';
	@override String get parent => 'ولي الأمر';
	@override String get recruiter => 'جهة توظيف';
	@override String get assistant_hod => 'مساعد رئيس القسم';
}

// Path: roles.descriptions
class _TranslationsRolesDescriptionsAr extends TranslationsRolesDescriptionsEn {
	_TranslationsRolesDescriptionsAr._(TranslationsAr root) : this._root = root, super.internal(root);

	final TranslationsAr _root; // ignore: unused_field

	// Translations
	@override String get rector => 'مدير الجامعة مع إشراف أكاديمي كامل';
	@override String get dean => 'رئيس كلية أو مجمع أكاديمي';
	@override String get department_head => 'رئيس قسم أكاديمي';
	@override String get academic_coordinator => 'تنسيق البرامج الأكاديمية والجداول';
	@override String get professor => 'عضو هيئة تدريس يقوم بالتدريس وإدارة المقررات';
	@override String get lecturer => 'يقوم بالتدريس بدون صلاحيات الأستاذ الكاملة';
	@override String get teaching_assistant => 'يساعد الأساتذة في التصحيح والمعامل والتمارين';
	@override String get registrar_officer => 'إدارة قبول وتسجيل الطلاب';
	@override String get academic_advisor => 'يرشد الطلاب خلال التخطيط الأكاديمي';
	@override String get librarian => 'إدارة الموارد والمواد المكتبية';
	@override String get freshman => 'طالب في السنة الأولى مع صلاحيات محدودة';
	@override String get regular_student => 'طالب منتظم مع جميع الصلاحيات الأكاديمية المعتادة';
	@override String get student => 'طالب عام';
	@override String get class_representative => 'قائد طلابي يمثل مجموعته الدراسية';
	@override String get alumni => 'طالب خريج مع صلاحيات محدودة';
	@override String get dorm_supervisor => 'إدارة عمليات السكن الطلابي';
	@override String get security_officer => 'أمن الحرم الجامعي والتحكم في الدخول';
	@override String get guest => 'زائر مؤقت مع صلاحيات محدودة';
	@override String get parent => 'يمكنه متابعة تقدم الطالب المرتبط ودرجاته';
	@override String get recruiter => 'جهة توظيف خارجية';
	@override String get assistant_hod => 'يساعد رئيس القسم الأكاديمي';
}

// Path: shared.tutorial_guides
class _TranslationsSharedTutorialGuidesAr extends TranslationsSharedTutorialGuidesEn {
	_TranslationsSharedTutorialGuidesAr._(TranslationsAr root) : this._root = root, super.internal(root);

	final TranslationsAr _root; // ignore: unused_field

	// Translations
	@override String get intro => 'اختر مجالًا أدناه لقراءة إرشاداته وفتحه. تظهر المجالات المتاحة وفق صلاحيات حسابك.';
	@override String get feed => 'اقرأ المنشورات في الخلاصة، وافتح المنشور لقراءة تعليقاته. تعتمد إجراءات النشر المتاحة على صلاحياتك.';
	@override String get messages => 'افتح الرسائل لعرض محادثاتك. اختر محادثة لقراءة سجلها وإرسال رسالة نصية.';
	@override String get courses => 'افتح المقررات واختر مقررًا للدخول إلى مساحة عمله. استخدم الأقسام المتاحة لعرض مواده وجدوله وأنشطة المقرر المسموح بها.';
	@override String get university => 'افتح الجامعة للوصول إلى خدمات الشؤون الأكاديمية والسجلات والمالية والدليل. تعتمد الخدمات والعمليات المتاحة على صلاحياتك.';
	@override String get more => 'افتح الملف الشخصي / المزيد للوصول إلى حسابك وتفضيلاتك والمساعدة. اختر النظام أو الفاتح أو الداكن من المظهر، وغيّر لغة التطبيق من اللغة.';
}

// Path: messaging.presence
class _TranslationsMessagingPresenceAr extends TranslationsMessagingPresenceEn {
	_TranslationsMessagingPresenceAr._(TranslationsAr root) : this._root = root, super.internal(root);

	final TranslationsAr _root; // ignore: unused_field

	// Translations
	@override String get online => 'متصل';
	@override String get away => 'بعيد';
	@override String get offline => 'غير متصل';
	@override String get dnd => 'عدم الإزعاج';
	@override String get invisible => 'التخفي';
	@override String get settings => 'الحضور والخصوصية';
	@override String get show_online => 'إظهار حالة الاتصال';
	@override String get show_last_seen => 'إظهار آخر ظهور';
	@override String get invisible_help => 'يتم إخفاء نشاطك وآخر ظهور عن المستخدمين الآخرين.';
	@override String get dnd_help => 'تظل الرسائل وأعداد الرسائل غير المقروءة متاحة. تُكتم مقاطعات المحادثة غير الضرورية.';
	@override String get duration => 'المدة';
	@override String minutes({required Object count}) => '${count} دقيقة';
	@override String get schedule => 'جدول عدم الإزعاج اليومي';
	@override String get start => 'وقت البدء';
	@override String get end => 'وقت الانتهاء';
	@override String get timezone => 'المنطقة الزمنية (IANA مثل UTC)';
	@override String last_seen({required Object time}) => 'آخر ظهور ${time}';
	@override String get clear_schedule => 'مسح الجدول';
}

// Path: messaging.media
class _TranslationsMessagingMediaAr extends TranslationsMessagingMediaEn {
	_TranslationsMessagingMediaAr._(TranslationsAr root) : this._root = root, super.internal(root);

	final TranslationsAr _root; // ignore: unused_field

	// Translations
	@override String get text_on_image => 'نص على الصورة';
	@override String get draw_image => 'الرسم على الصورة';
	@override String get crop_image => 'اقتصاص الصورة';
	@override String get crop_horizontal => 'الاقتصاص الأفقي';
	@override String get crop_vertical => 'الاقتصاص الرأسي';
	@override String get edit_image => 'تعديل الصورة';
	@override String get apply_edits => 'تطبيق التعديلات';
	@override String get undo_edit => 'تراجع عن التعديل';
	@override String get redo_edit => 'إعادة التعديل';
	@override String get rotate_image => 'تدوير باتجاه عقارب الساعة';
	@override String get mirror_image => 'عكس الصورة';
	@override String get crop_square => 'اقتصاص مربع';
	@override String get photos_videos => 'الصور والفيديوهات';
	@override String get documents => 'المستندات';
	@override String get audio => 'الصوتيات';
	@override String get hold_to_record => 'اضغط باستمرار لتسجيل رسالة صوتية';
	@override String get recording => 'جارٍ التسجيل';
	@override String get recording_locked => 'التسجيل مقفل';
	@override String get swipe_guidance => 'اسحب لأعلى للقفل · اسحب لليمين للإلغاء';
	@override String get lock_recording => 'قفل التسجيل';
	@override String get attach => 'إرفاق وسائط';
	@override String get images => 'صور';
	@override String get videos => 'فيديو';
	@override String get files => 'ملفات وصوت';
	@override String get record_voice => 'رسالة صوتية';
	@override String get caption => 'وصف اختياري';
	@override String get preview => 'معاينة المرفقات';
	@override String get preparing => 'جارٍ التجهيز…';
	@override String get limits => 'حتى 10 ملفات، بحد أقصى 25 م.ب لكل ملف. قد تحتاج إعادة تحديد الملف الأصلي لاستكمال الرفع بعد إغلاق المتصفح.';
	@override String get selection_error => 'تعذر تجهيز الملف. تحقق من نوعه وحجمه الذي لا يتجاوز 25 م.ب ثم أعد المحاولة.';
	@override String size_label({required Object size}) => '${size} م.ب';
	@override String duration({required Object time}) => '${time} ثانية';
	@override String get play => 'تشغيل';
	@override String get pause => 'إيقاف مؤقت';
	@override String get resume => 'استئناف';
	@override String get stop => 'إيقاف';
	@override String get seek => 'موضع التشغيل';
	@override String get discard => 'تجاهل';
	@override String get start_recording => 'بدء التسجيل';
	@override String get microphone_error => 'الميكروفون أو التسجيل غير متاح. تحقق من الإذن وأعد المحاولة.';
	@override String uploading({required Object name}) => 'جارٍ رفع ${name}';
	@override String get processing => 'جارٍ التحقق من الوسائط…';
	@override String get cancel_upload => 'إيقاف الرفع';
	@override String get reselect => 'تحديد الملف الأصلي';
	@override String get missing_source => 'حدد الملف الأصلي للاستكمال أو أزل العنصر المعلق.';
	@override String get download => 'تنزيل';
	@override String get share => 'مشاركة الملف';
	@override String get export_notice => 'يتم تصدير نسخة خاصة خارج HORUS، ولا يمكن إلغاء الوصول إلى النسخة المصدرة.';
	@override String get not_scanned => 'تم التحقق من نوع الملف. فحص البرمجيات الخبيثة غير مهيأ.';
	@override String get export_failed => 'تعذر تصدير الملف. تحقق من صلاحية الوصول وأعد المحاولة.';
	@override String get document => 'مستند';
	@override String get camera => 'الكاميرا';
	@override String get contact => 'جهة اتصال';
	@override String get poll => 'استطلاع رأي';
	@override String get event => 'حدث';
	@override String get new_sticker => 'ملصق جديد';
	@override String get buffering => 'جارٍ تحميل الفيديو…';
	@override String get buffered => 'الوسائط المحمّلة';
	@override String get mute => 'كتم الصوت';
	@override String get unmute => 'تشغيل الصوت';
	@override String get fullscreen => 'ملء الشاشة';
	@override String get playback_timeout => 'لم تصبح الوسائط جاهزة. تحقق من الاتصال ثم أعد المحاولة.';
	@override String get playback_unsupported => 'لا يتوفر على هذا الجهاز برنامج فك ترميز متوافق مع هذه الوسائط.';
	@override String get playback_error => 'تعذر فك ترميز الوسائط أو تشغيلها. أعد المحاولة أو اختر تنسيق فيديو مدعومًا.';
	@override String get permission_denied => 'رُفض إذن الميكروفون. اسمح لتطبيق HORUS باستخدام الميكروفون ثم أعد المحاولة.';
	@override String get device_unavailable => 'لا يتوفر ميكروفون. صِل جهاز إدخال ثم أعد المحاولة.';
	@override String get no_signal => 'لم تُلتقط إشارة من الميكروفون. تحقق من كتم الصوت في الجهاز ومصدر الإدخال ثم أعد التسجيل.';
	@override String get recording_failed => 'توقف التسجيل بشكل غير متوقع. تحقق من الميكروفون ثم أعد المحاولة.';
	@override String get format_unsupported => 'لا تدعم بيئة التشغيل هذه تسجيل تنسيق الصوت المطلوب.';
	@override String get requesting_permission => 'في انتظار إذن الميكروفون وجاهزية التسجيل…';
	@override String get cancel_recording => 'إلغاء التسجيل';
	@override String get attachment_unavailable => 'ميزة المشاركة هذه غير متصلة بعد. لم يُرسل أي محتوى.';
	@override String get camera_unavailable => 'التصوير بالكاميرا غير متاح هنا. استخدم الصور والفيديوهات لاختيار وسائط موجودة.';
}

// Path: messaging.workspace
class _TranslationsMessagingWorkspaceAr extends TranslationsMessagingWorkspaceEn {
	_TranslationsMessagingWorkspaceAr._(TranslationsAr root) : this._root = root, super.internal(root);

	final TranslationsAr _root; // ignore: unused_field

	// Translations
	@override String get favorites => 'المفضلة';
	@override String get groups => 'المجموعات';
	@override String get communities => 'المجتمعات';
	@override String get my_communities => 'مجتمعاتي';
	@override String get calls => 'المكالمات';
	@override String get new_call => 'مكالمة جديدة';
	@override String get group_call => 'مكالمة جماعية جديدة';
	@override String get call_link => 'إرسال رابط مكالمة';
	@override String get new_group => 'إنشاء مجموعة';
	@override String get new_community => 'إنشاء مجتمع';
	@override String get name => 'الاسم';
	@override String get description => 'الوصف';
	@override String get members => 'الأعضاء';
	@override String get manage_members => 'إدارة الأعضاء';
	@override String get manage_groups => 'إدارة المجموعات';
	@override String get preview => 'معاينة محلية · غير منشورة';
	@override String get no_calls => 'لا يوجد سجل مكالمات متاح';
	@override String get no_communities => 'لا توجد مجتمعات متاحة';
	@override String get no_favorites => 'مفضلة المحادثات قريبًا';
	@override String get create_poll => 'إنشاء استطلاع';
	@override String get question => 'السؤال';
	@override String get option => 'خيار الإجابة';
	@override String get add_option => 'إضافة خيار';
	@override String get poll_validation => 'أدخل سؤالًا وخيارين مختلفين على الأقل.';
	@override String get publish => 'نشر';
	@override String get vote => 'تصويت';
	@override String get paused => 'تم إيقاف التسجيل مؤقتًا';
	@override String get resume => 'استئناف التسجيل';
	@override String get view_once => 'عرض مرة واحدة';
	@override String get privacy_unavailable => 'الوصول المحمي لمرة واحدة وانتهاء الصلاحية غير متاحين بعد. هذه المعاينة لا تفعّلهما.';
	@override String get select_messages => 'تحديد الرسائل';
	@override String get mute => 'كتم الإشعارات';
	@override String get disappearing => 'الرسائل ذاتية الاختفاء';
	@override String get clear_chat => 'مسح المحادثة';
	@override String get delete_chat => 'حذف المحادثة';
	@override String get confirm_unavailable => 'هذا الإجراء غير متاح بعد. لن تتغير الرسائل أو العضويات.';
	@override String get stickers => 'الملصقات';
	@override String get gifs => 'صور GIF';
	@override String get selected => 'الرسائل المحددة';
	@override String get choose_people => 'اختيار المشاركين';
	@override String get no_people => 'لا يوجد مشاركون مخولون متاحون';
	@override String get call_link_help => 'جهّز رابط مكالمة. إنشاء الروابط سيتاح عند تفعيل خدمة المكالمات.';
	@override String get calls_help => 'المكالمات غير متصلة بالخدمة بعد. لا يتم إنشاء سجل مكالمات أو روابط.';
	@override String get community_help => 'نظّم المجموعات في مكان واحد. عاين مجتمعًا محليًا؛ النشر سيتاح قريبًا.';
	@override String get name_required => 'أدخل اسمًا.';
	@override String get group_admin => 'مسؤول المجموعة';
	@override String get conversation_menu => 'قائمة المحادثة';
	@override String get group_details => 'تفاصيل المجموعة';
	@override String get report_conversation => 'الإبلاغ عن المحادثة';
	@override String get poll_open => 'استطلاع مفتوح';
	@override String get poll_closed => 'الاستطلاع مغلق';
	@override String get poll_expired => 'انتهت صلاحية الاستطلاع';
	@override String get playback_speed => 'سرعة التشغيل';
	@override String more_media({required Object count}) => 'مرفقات إضافية: ${count}';
	@override String selection_count({required Object count}) => 'المرفقات المحددة: ${count}';
	@override String get call_incoming => 'مكالمة واردة';
	@override String get call_outgoing => 'مكالمة صادرة';
	@override String get call_missed => 'مكالمة فائتة';
	@override String get off => 'إيقاف';
	@override String get one_day => '٢٤ ساعة';
	@override String get one_week => '٧ أيام';
	@override String get one_month => '٣٠ يومًا';
	@override String get quarter => '٩٠ يومًا';
}

// Path: ui.welcome
class _TranslationsUiWelcomeAr extends TranslationsUiWelcomeEn {
	_TranslationsUiWelcomeAr._(TranslationsAr root) : this._root = root, super.internal(root);

	final TranslationsAr _root; // ignore: unused_field

	// Translations
	@override String get horus => 'HORUS';
	@override String get horus_university_egypt => 'جامعة حورس — مصر';
	@override String get horus_university => 'جامعة حورس';
}

// Path: ui.style
class _TranslationsUiStyleAr extends TranslationsUiStyleEn {
	_TranslationsUiStyleAr._(TranslationsAr root) : this._root = root, super.internal(root);

	final TranslationsAr _root; // ignore: unused_field

	// Translations
	@override String get applying_classic_style => 'جارٍ تطبيق النمط الكلاسيكي...';
	@override String get applying_glass_style => 'جارٍ تطبيق النمط الزجاجي...';
}

// Path: ui.language_switch
class _TranslationsUiLanguageSwitchAr extends TranslationsUiLanguageSwitchEn {
	_TranslationsUiLanguageSwitchAr._(TranslationsAr root) : this._root = root, super.internal(root);

	final TranslationsAr _root; // ignore: unused_field

	// Translations
	@override String get arabic => 'جاري التحويل للعربية...';
	@override String get german => 'Wechsel zu Deutsch...';
	@override String get chinese => '正在切换到中文...';
	@override String get english => 'Switching to English...';
}

// Path: ui.languages
class _TranslationsUiLanguagesAr extends TranslationsUiLanguagesEn {
	_TranslationsUiLanguagesAr._(TranslationsAr root) : this._root = root, super.internal(root);

	final TranslationsAr _root; // ignore: unused_field

	// Translations
	@override String get english => 'English';
	@override String get arabic => 'العربية';
	@override String get german => 'Deutsch';
	@override String get chinese => '中文';
}

// Path: ui.digital_id_card_back
class _TranslationsUiDigitalIdCardBackAr extends TranslationsUiDigitalIdCardBackEn {
	_TranslationsUiDigitalIdCardBackAr._(TranslationsAr root) : this._root = root, super.internal(root);

	final TranslationsAr _root; // ignore: unused_field

	// Translations
	@override String get encrypted_verification_system => 'نظام التحقق المشفّر';
}

// Path: ui.schedule_builder
class _TranslationsUiScheduleBuilderAr extends TranslationsUiScheduleBuilderEn {
	_TranslationsUiScheduleBuilderAr._(TranslationsAr root) : this._root = root, super.internal(root);

	final TranslationsAr _root; // ignore: unused_field

	// Translations
	@override String get b1_b2_b3 => 'B1, B2, B3';
	@override String get schedule_builder_could_not_be_loaded => 'تعذّر تحميل محرر الجدول الدراسي.';
	@override String get priority_policy_is_unavailable => 'سياسة أولوية التسجيل غير متاحة.';
	@override String get choose_an_available_time_slot => 'اختر فترة زمنية متاحة.';
	@override String get unable_to_verify_this_time_slot => 'تعذّر التحقق من هذه الفترة الزمنية.';
	@override String get the_schedule_item_could_not_be_saved => 'تعذّر حفظ نشاط الجدول.';
	@override String get the_schedule_item_could_not_be_removed => 'تعذّر حذف نشاط الجدول.';
	@override String get choose_a_valid_opening_and_closing_time => 'اختر وقتي فتح وإغلاق صالحين.';
	@override String get registration_window_has_started => 'بدأت فترة التسجيل هذه بالفعل. لا يمكن تعديلها عبر هذا الإجراء.';
	@override String get registration_window_prerequisite => 'اختر فصلاً نشطاً وانشر شرائح الأولوية قبل حفظ فترة التسجيل.';
	@override String get registration_window_saved => 'تم حفظ فترة التسجيل.';
	@override String get the_registration_window_could_not_be_saved => 'تعذّر حفظ فترة التسجيل.';
	@override String get gpa_priority_policy_saved => 'تم حفظ سياسة أولوية المعدل التراكمي.';
	@override String get priority_policy_was_not_saved_check_gpa_and_offsets => 'لم تُحفظ سياسة الأولوية. راجع المعدل والتأخيرات الزمنية.';
	@override String get registration_priority_snapshot_published => 'تم نشر لقطة أولوية التسجيل.';
	@override String get the_priority_snapshot_could_not_be_published => 'تعذّر نشر لقطة الأولوية.';
	@override String get the_main_group_could_not_be_created => 'تعذّر إنشاء المجموعة الرئيسية.';
	@override String get timetable => 'الجدول الدراسي';
	@override String get registration_access => 'فترات التسجيل الأكاديمي';
	@override String get course => 'المقرر';
	@override String get main_group => 'المجموعة الرئيسية';
	@override String get section_sub_section => 'الشعبة / الشعبة الفرعية';
	@override String get all_sections_main_group_meeting => 'جميع الشعب / لقاء المجموعة الرئيسية';
	@override String get day => 'اليوم';
	@override String get activity => 'النشاط';
	@override String get lab => 'معمل';
	@override String get tutorial => 'حصة تطبيقية';
	@override String get none => 'بدون';
	@override String get building_campus => 'المبنى / الحرم الجامعي';
	@override String get room_hall_lab => 'الغرفة / القاعة / المعمل';
	@override String get this_time_slot_is_available => 'هذه الفترة الزمنية متاحة';
	@override String get saving => 'جارٍ الحفظ…';
	@override String get add_timetable_activity => 'إضافة نشاط للجدول';
	@override String get published_timetable => 'الجدول المنشور';
	@override String get registration_window => 'فترة التسجيل الأكاديمي';
	@override String get college_wide_window => 'فترة تسجيل على مستوى الكلية';
	@override String get window_for_your_assigned_course => 'فترة تسجيل مقررك المكلّف به';
	@override String get department_window => 'فترة تسجيل القسم';
	@override String get window_scope_course => 'مقرر نطاق التسجيل';
	@override String get applicable_scope => 'النطاق المشمول';
	@override String get choose_opening_time => 'اختر وقت الفتح';
	@override String get choose_closing_time => 'اختر وقت الإغلاق';
	@override String get save_registration_window => 'حفظ فترة التسجيل';
	@override String get college_gpa_priority_bands => 'شرائح أولوية المعدل التراكمي بالكلية';
	@override String get minimum_gpa => 'الحد الأدنى للمعدل التراكمي';
	@override String get opens_after_min => 'الفتح بعد (دقيقة)';
	@override String get save_gpa_policy => 'حفظ سياسة المعدل التراكمي';
	@override String get publish_semester_gpa_snapshot => 'نشر لقطة المعدل التراكمي للفصل';
	@override String get publish_once_at_the_approved_cutoff_before_opening_registration => 'انشر مرة واحدة عند الموعد المعتمد قبل فتح التسجيل. تبقى اللقطة ثابتة طوال الفترة.';
	@override String get create_main_group => 'إنشاء مجموعة رئيسية';
	@override String get group_name => 'اسم المجموعة';
	@override String get group_capacity => 'سعة المجموعة';
	@override String get sections_comma_separated => 'الشعب (مفصولة بفواصل)';
	@override String get section_seats_are_distributed_evenly_any_remainder_is_spread => 'توزّع المقاعد بالتساوي على الشعب، وتوزّع المقاعد المتبقية بالترتيب.';
	@override String get create_group => 'إنشاء مجموعة';
	@override String get all_group => 'المجموعة كاملة';
	@override String get available_time_slot => 'الفترة الزمنية المتاحة';
}

// Path: ui.course_file_actions
class _TranslationsUiCourseFileActionsAr extends TranslationsUiCourseFileActionsEn {
	_TranslationsUiCourseFileActionsAr._(TranslationsAr root) : this._root = root, super.internal(root);

	final TranslationsAr _root; // ignore: unused_field

	// Translations
	@override String get file_launcher_unavailable => 'فتح الملفات غير متاح.';
}

// Path: ui.registration
class _TranslationsUiRegistrationAr extends TranslationsUiRegistrationEn {
	_TranslationsUiRegistrationAr._(TranslationsAr root) : this._root = root, super.internal(root);

	final TranslationsAr _root; // ignore: unused_field

	// Translations
	@override String get registration_could_not_be_loaded_try_again => 'تعذّر تحميل التسجيل. حاول مجددًا.';
	@override String get refreshing_registration_details => 'جارٍ تحديث تفاصيل التسجيل';
	@override String get registration_details_could_not_be_refreshed => 'تعذّر تحديث تفاصيل التسجيل.';
	@override String get awaiting_tuition_payment => 'التسجيل بانتظار سداد الرسوم الدراسية.';
	@override String get paid_registration_pending => 'تم استلام الدفعة. التسجيل النهائي قيد الانتظار.';
	@override String get tuition_payment_under_review => 'دفعة الرسوم الدراسية قيد المراجعة.';
	@override String get registration_hold_expired => 'انتهت مدة حجز التسجيل.';
	@override String get registration_confirmed_and_locked => 'تم تأكيد التسجيل وقَفله.';
	@override String get registration_could_not_be_completed_refresh_and_review_your => 'تعذّر إكمال التسجيل. حدّث الصفحة وراجع اختياراتك.';
	@override String get registration_schedule_is_not_configured => 'لم يُضبط جدول التسجيل بعد.';
	@override String get registration_closed => 'التسجيل مغلق';
	@override String get registration_open => 'التسجيل مفتوح';
	@override String get your_registration_is_confirmed_and_locked_for_this_semester => 'تسجيلك مؤكّد ومقفل لهذا الفصل الدراسي.';
	@override String get choose_courses => 'اختر المقررات';
	@override String get one_group_for_all_selected_courses => 'مجموعة واحدة لجميع المقررات المختارة';
	@override String get live_timetable_preview => 'معاينة مباشرة للجدول';
	@override String get select_courses_to_preview_the_timetable => 'اختر مقررات لمعاينة الجدول.';
	@override String get no_published_timetable_is_available_for_this_combination_yet => 'لا يوجد جدول منشور لهذه المجموعة من الاختيارات بعد.';
	@override String get published_timetable_conflict_registration_is_blocked_contact_academic_affairs => 'يوجد تعارض في الجدول المنشور. التسجيل متوقف؛ تواصل مع الشؤون الأكاديمية.';
	@override String get review_registration => 'مراجعة التسجيل';
	@override String get confirmation_is_locked_until_the_server_authorized_priority_window => 'التأكيد مغلق حتى تبدأ فترة الأولوية المعتمدة من الخادم.';
	@override String get review_before_confirming => 'راجع قبل التأكيد';
	@override String get weekly_timetable => 'الجدول الأسبوعي';
	@override String get back_to_edit => 'العودة للتعديل';
	@override String get confirming => 'جارٍ التأكيد…';
	@override String get submit_registration => 'إرسال طلب التسجيل';
	@override String get resolve_the_credit_capacity_or_timetable_requirement_before_confirmation => 'عالج متطلبات الساعات أو السعة أو الجدول قبل التأكيد.';
	@override String get your_gpa => 'معدلك التراكمي';
	@override String get pending_publication => 'بانتظار النشر';
	@override String get priority_tier => 'شريحة الأولوية';
	@override String get opens => 'يفتح';
	@override String get closes => 'يغلق';
	@override String get class_activity => 'حصة';
}

// Path: ui.about
class _TranslationsUiAboutAr extends TranslationsUiAboutEn {
	_TranslationsUiAboutAr._(TranslationsAr root) : this._root = root, super.internal(root);

	final TranslationsAr _root; // ignore: unused_field

	// Translations
	@override String get developed_and_led_by_axe_under_gt => 'تطوير وإدارة Axe تحت مظلة GT';
	@override String get flutter_dart => 'Flutter / Dart';
	@override String get supabase => 'Supabase';
	@override String get copyright_2026_gt_all_rights_reserved => '© 2026 GT. جميع الحقوق محفوظة.';
	@override String get v1_0_0 => 'v1.0.0';
}

// Path: ui.horus_app
class _TranslationsUiHorusAppAr extends TranslationsUiHorusAppEn {
	_TranslationsUiHorusAppAr._(TranslationsAr root) : this._root = root, super.internal(root);

	final TranslationsAr _root; // ignore: unused_field

	// Translations
	@override String get horus => 'Horus';
}

// Path: ui.digital_id_theme_repository
class _TranslationsUiDigitalIdThemeRepositoryAr extends TranslationsUiDigitalIdThemeRepositoryEn {
	_TranslationsUiDigitalIdThemeRepositoryAr._(TranslationsAr root) : this._root = root, super.internal(root);

	final TranslationsAr _root; // ignore: unused_field

	// Translations
	@override String get applied_health_sciences => 'العلوم الصحية التطبيقية';
	@override String get business_admin => 'إدارة الأعمال';
	@override String get dentistry => 'طب الأسنان';
	@override String get engineering => 'الهندسة';
	@override String get fine_arts => 'الفنون الجميلة';
	@override String get human_medicine => 'الطب البشري';
	@override String get languages_translation => 'اللغات والترجمة';
	@override String get pharmacy => 'الصيدلة';
	@override String get physical_therapy => 'العلاج الطبيعي';
	@override String get medical_laboratories => 'المختبرات الطبية';
	@override String get radiology_imaging => 'الأشعة والتصوير';
	@override String get respiratory_care => 'الرعاية التنفسية';
	@override String get dental_prosthetics => 'الاستعاضة الصناعية للأسنان';
	@override String get health_admin => 'الإدارة الصحية';
	@override String get management => 'الإدارة';
	@override String get accounting_en => 'المحاسبة (بالإنجليزية)';
	@override String get business_en => 'إدارة الأعمال (بالإنجليزية)';
	@override String get basic_dental_sciences => 'علوم طب الأسنان الأساسية';
	@override String get clinical_sciences => 'العلوم السريرية';
	@override String get oral_surgery => 'جراحة الفم';
	@override String get orthodontics => 'تقويم الأسنان';
	@override String get periodontology => 'أمراض اللثة';
	@override String get endodontics => 'علاج الجذور';
	@override String get architecture => 'الهندسة المعمارية';
	@override String get mechanical_eng => 'الهندسة الميكانيكية';
	@override String get electrical_eng => 'الهندسة الكهربائية';
	@override String get ai_engineering => 'هندسة الذكاء الاصطناعي';
	@override String get interior_design => 'التصميم الداخلي';
	@override String get furniture_design => 'تصميم الأثاث';
	@override String get graphic_arts => 'الفنون الجرافيكية';
	@override String get animation => 'الرسوم المتحركة';
	@override String get histology => 'علم الأنسجة';
	@override String get anatomy => 'علم التشريح';
	@override String get physiology => 'علم وظائف الأعضاء';
	@override String get microbiology => 'علم الأحياء الدقيقة';
	@override String get forensic_medicine => 'الطب الشرعي';
	@override String get public_health => 'الصحة العامة';
	@override String get english_program => 'برنامج الإنجليزية';
	@override String get german_program => 'برنامج الألمانية';
	@override String get chinese_program => 'برنامج الصينية';
	@override String get french_dept => 'قسم الفرنسية';
	@override String get translation => 'الترجمة';
	@override String get pharma_chemistry => 'الكيمياء الصيدلية';
	@override String get pharmacology => 'علم الأدوية';
	@override String get pharma_micro => 'الأحياء الدقيقة الصيدلية';
	@override String get pharma_tech => 'التكنولوجيا الصيدلية';
	@override String get internal_medicine => 'الباطنة';
	@override String get women_health => 'صحة المرأة';
	@override String get surgery_derma => 'الجراحة والجلدية';
	@override String get orthopedics => 'جراحة العظام';
	@override String get neurology => 'طب الأعصاب';
	@override String get pediatrics => 'طب الأطفال';
	@override String get biomedical_computing => 'الحوسبة الطبية الحيوية';
	@override String get data_science => 'علم البيانات';
	@override String get robotics => 'الروبوتات';
}

// Path: ui.formats
class _TranslationsUiFormatsAr extends TranslationsUiFormatsEn {
	_TranslationsUiFormatsAr._(TranslationsAr root) : this._root = root, super.internal(root);

	final TranslationsAr _root; // ignore: unused_field

	// Translations
	@override String section_seats({required Object value1, required Object value2}) => '${value1} (${value2} مقعدًا)';
	@override String duration_minutes({required Object value}) => '${value} دقيقة';
	@override String selected_time({required Object value1, required Object value2}) => 'المحدد: ${value1}–${value2}';
	@override String opens_at({required Object value}) => 'الفتح: ${value}';
	@override String closes_at({required Object value}) => 'الإغلاق: ${value}';
	@override String priority_tier({required Object value}) => 'الشريحة ${value}';
	@override String unavailable_time({required Object value1, required Object value2}) => 'غير متاح · ${value1}–${value2}';
	@override String out_of({required Object value}) => 'من ${value}';
	@override String student_count({required Object value}) => '${value} طالبًا';
	@override String staff_action({required Object value}) => 'إجراء: ${value}';
	@override String invoice_amount({required Object value}) => '${value} ج.م.';
	@override String student_identifier({required Object value}) => 'الرقم: ${value}';
	@override String file_size_bytes({required Object value}) => '${value} بايت';
	@override String file_size_kibibytes({required Object value}) => '${value} كيبيبايت';
	@override String balance_amount({required Object value}) => '${value} ج.م.';
	@override String registration_window_date_time({required Object date, required Object time}) => '${date}، ${time}';
	@override String registration_opens_in({required Object value}) => 'يفتح التسجيل بعد ${value}';
	@override String priority_opens_in({required Object value}) => 'يفتح التسجيل ذو الأولوية بعد ${value}';
	@override String remaining_seats({required Object value}) => '${value} مقعدًا متاحًا';
	@override String selected_credits({required Object value1, required Object value2, required Object minimum}) => 'الساعات المختارة: ${value1} من ${value2} (الحد الأدنى ${minimum})';
	@override String semester_label({required Object value}) => 'الفصل الدراسي: ${value}';
	@override String selected_group_section({required Object value1, required Object value2}) => 'المجموعة الرئيسية: ${value1}  •  الشعبة: ${value2}';
	@override String allowed_credits({required Object minimum, required Object maximum, required Object selected}) => 'الساعات المسموحة: من ${minimum} إلى ${maximum}  •  المختارة: ${selected}';
	@override String capacity_remaining({required Object value1, required Object value2, required Object value3}) => 'السعة: ${value1}/${value2}  •  المتاح: ${value3} مقعدًا';
	@override String course_registration_summary({required Object value1, required Object value2, required Object value3, required Object value4, required Object value5}) => '${value1} — ${value2} (${value3} ساعة) · ${value4}/${value5}';
	@override String credit_hours({required Object value}) => '${value} ساعة معتمدة';
	@override String prerequisite_required({required Object value1, required Object value2}) => '🔒 متطلب: ${value1} — ${value2}';
	@override String professor_name({required Object value}) => 'الأستاذ: ${value}';
	@override String teaching_assistant_name({required Object value}) => 'المعيد: ${value}';
	@override String system_alert({required Object value}) => 'تنبيه النظام: ${value}';
}

// Path: ui.horus_top_bar
class _TranslationsUiHorusTopBarAr extends TranslationsUiHorusTopBarEn {
	_TranslationsUiHorusTopBarAr._(TranslationsAr root) : this._root = root, super.internal(root);

	final TranslationsAr _root; // ignore: unused_field

	// Translations
	@override String get h => 'H';
}

// Path: ui.privacy
class _TranslationsUiPrivacyAr extends TranslationsUiPrivacyEn {
	_TranslationsUiPrivacyAr._(TranslationsAr root) : this._root = root, super.internal(root);

	final TranslationsAr _root; // ignore: unused_field

	// Translations
	@override late final _TranslationsUiPrivacyCollectionAr collection = _TranslationsUiPrivacyCollectionAr._(_root);
	@override late final _TranslationsUiPrivacyUsageAr usage = _TranslationsUiPrivacyUsageAr._(_root);
	@override late final _TranslationsUiPrivacySecurityAr security = _TranslationsUiPrivacySecurityAr._(_root);
	@override late final _TranslationsUiPrivacySharingAr sharing = _TranslationsUiPrivacySharingAr._(_root);
	@override late final _TranslationsUiPrivacyRightsAr rights = _TranslationsUiPrivacyRightsAr._(_root);
	@override late final _TranslationsUiPrivacyContactAr contact = _TranslationsUiPrivacyContactAr._(_root);
	@override String get copyright => '© 2026 جامعة حورس';
}

// Path: ui.route_recovery
class _TranslationsUiRouteRecoveryAr extends TranslationsUiRouteRecoveryEn {
	_TranslationsUiRouteRecoveryAr._(TranslationsAr root) : this._root = root, super.internal(root);

	final TranslationsAr _root; // ignore: unused_field

	// Translations
	@override String get message => 'يجب فتح هذا الرابط من داخل حورس.';
	@override String get return_to_horus => 'العودة إلى حورس';
}

// Path: reference_copy.colleges
class _TranslationsReferenceCopyCollegesAr extends TranslationsReferenceCopyCollegesEn {
	_TranslationsReferenceCopyCollegesAr._(TranslationsAr root) : this._root = root, super.internal(root);

	final TranslationsAr _root; // ignore: unused_field

	// Translations
	@override late final _TranslationsReferenceCopyCollegesDentistryAr dentistry = _TranslationsReferenceCopyCollegesDentistryAr._(_root);
	@override late final _TranslationsReferenceCopyCollegesPharmacyAr pharmacy = _TranslationsReferenceCopyCollegesPharmacyAr._(_root);
	@override late final _TranslationsReferenceCopyCollegesEngineeringAr engineering = _TranslationsReferenceCopyCollegesEngineeringAr._(_root);
	@override late final _TranslationsReferenceCopyCollegesPtAr pt = _TranslationsReferenceCopyCollegesPtAr._(_root);
	@override late final _TranslationsReferenceCopyCollegesBusinessAr business = _TranslationsReferenceCopyCollegesBusinessAr._(_root);
	@override late final _TranslationsReferenceCopyCollegesArtsAr arts = _TranslationsReferenceCopyCollegesArtsAr._(_root);
	@override late final _TranslationsReferenceCopyCollegesMedicineAr medicine = _TranslationsReferenceCopyCollegesMedicineAr._(_root);
	@override late final _TranslationsReferenceCopyCollegesHealthAr health = _TranslationsReferenceCopyCollegesHealthAr._(_root);
	@override late final _TranslationsReferenceCopyCollegesAiAr ai = _TranslationsReferenceCopyCollegesAiAr._(_root);
	@override late final _TranslationsReferenceCopyCollegesLinguisticsAr linguistics = _TranslationsReferenceCopyCollegesLinguisticsAr._(_root);
	@override late final _TranslationsReferenceCopyCollegesNursingAr nursing = _TranslationsReferenceCopyCollegesNursingAr._(_root);
}

// Path: reference_copy.identity
class _TranslationsReferenceCopyIdentityAr extends TranslationsReferenceCopyIdentityEn {
	_TranslationsReferenceCopyIdentityAr._(TranslationsAr root) : this._root = root, super.internal(root);

	final TranslationsAr _root; // ignore: unused_field

	// Translations
	@override late final _TranslationsReferenceCopyIdentityAppliedHealthAr applied_health = _TranslationsReferenceCopyIdentityAppliedHealthAr._(_root);
	@override late final _TranslationsReferenceCopyIdentityMedicalLaboratoriesTechnologyAr medical_laboratories_technology = _TranslationsReferenceCopyIdentityMedicalLaboratoriesTechnologyAr._(_root);
	@override late final _TranslationsReferenceCopyIdentityRadiologyAndImagingTechnologyAr radiology_and_imaging_technology = _TranslationsReferenceCopyIdentityRadiologyAndImagingTechnologyAr._(_root);
	@override late final _TranslationsReferenceCopyIdentityRespiratoryCareTechnologyAr respiratory_care_technology = _TranslationsReferenceCopyIdentityRespiratoryCareTechnologyAr._(_root);
	@override late final _TranslationsReferenceCopyIdentityDentalProstheticsTechnologyAr dental_prosthetics_technology = _TranslationsReferenceCopyIdentityDentalProstheticsTechnologyAr._(_root);
	@override late final _TranslationsReferenceCopyIdentityHealthAdministrationAndInformaticsTechnologyAr health_administration_and_informatics_technology = _TranslationsReferenceCopyIdentityHealthAdministrationAndInformaticsTechnologyAr._(_root);
	@override late final _TranslationsReferenceCopyIdentityBusinessAr business = _TranslationsReferenceCopyIdentityBusinessAr._(_root);
	@override late final _TranslationsReferenceCopyIdentityAccountingAr accounting = _TranslationsReferenceCopyIdentityAccountingAr._(_root);
	@override late final _TranslationsReferenceCopyIdentityBusinessManagementAr business_management = _TranslationsReferenceCopyIdentityBusinessManagementAr._(_root);
	@override late final _TranslationsReferenceCopyIdentityEconomicsAr economics = _TranslationsReferenceCopyIdentityEconomicsAr._(_root);
	@override late final _TranslationsReferenceCopyIdentityMarketingAr marketing = _TranslationsReferenceCopyIdentityMarketingAr._(_root);
	@override late final _TranslationsReferenceCopyIdentityAccountingEnglishAr accounting_english = _TranslationsReferenceCopyIdentityAccountingEnglishAr._(_root);
	@override late final _TranslationsReferenceCopyIdentityBusinessEnglishAr business_english = _TranslationsReferenceCopyIdentityBusinessEnglishAr._(_root);
	@override late final _TranslationsReferenceCopyIdentityDentistryAr dentistry = _TranslationsReferenceCopyIdentityDentistryAr._(_root);
	@override late final _TranslationsReferenceCopyIdentityBasicDentalSciencesAr basic_dental_sciences = _TranslationsReferenceCopyIdentityBasicDentalSciencesAr._(_root);
	@override late final _TranslationsReferenceCopyIdentityBasicMedicalClinicalSciencesAr basic_medical_clinical_sciences = _TranslationsReferenceCopyIdentityBasicMedicalClinicalSciencesAr._(_root);
	@override late final _TranslationsReferenceCopyIdentityOralMaxillofacialSurgeryAr oral_maxillofacial_surgery = _TranslationsReferenceCopyIdentityOralMaxillofacialSurgeryAr._(_root);
	@override late final _TranslationsReferenceCopyIdentityOrthodonticsPediatricDentistryAr orthodontics_pediatric_dentistry = _TranslationsReferenceCopyIdentityOrthodonticsPediatricDentistryAr._(_root);
	@override late final _TranslationsReferenceCopyIdentityPeriodontologyOralMedicineAr periodontology_oral_medicine = _TranslationsReferenceCopyIdentityPeriodontologyOralMedicineAr._(_root);
	@override late final _TranslationsReferenceCopyIdentityProsthodonticsAr prosthodontics = _TranslationsReferenceCopyIdentityProsthodonticsAr._(_root);
	@override late final _TranslationsReferenceCopyIdentityConservativeEndodonticsAr conservative_endodontics = _TranslationsReferenceCopyIdentityConservativeEndodonticsAr._(_root);
	@override late final _TranslationsReferenceCopyIdentityEngineeringAr engineering = _TranslationsReferenceCopyIdentityEngineeringAr._(_root);
	@override late final _TranslationsReferenceCopyIdentityArchitecturalEngineeringAr architectural_engineering = _TranslationsReferenceCopyIdentityArchitecturalEngineeringAr._(_root);
	@override late final _TranslationsReferenceCopyIdentityBasicSciencesEngAr basic_sciences_eng = _TranslationsReferenceCopyIdentityBasicSciencesEngAr._(_root);
	@override late final _TranslationsReferenceCopyIdentityCivilEngineeringAr civil_engineering = _TranslationsReferenceCopyIdentityCivilEngineeringAr._(_root);
	@override late final _TranslationsReferenceCopyIdentityMechanicalEngineeringAr mechanical_engineering = _TranslationsReferenceCopyIdentityMechanicalEngineeringAr._(_root);
	@override late final _TranslationsReferenceCopyIdentityElectricalEngineeringAr electrical_engineering = _TranslationsReferenceCopyIdentityElectricalEngineeringAr._(_root);
	@override late final _TranslationsReferenceCopyIdentityArtificialIntelligenceEngineeringAr artificial_intelligence_engineering = _TranslationsReferenceCopyIdentityArtificialIntelligenceEngineeringAr._(_root);
	@override late final _TranslationsReferenceCopyIdentityFineArtsAr fine_arts = _TranslationsReferenceCopyIdentityFineArtsAr._(_root);
	@override late final _TranslationsReferenceCopyIdentityInteriorDesignArchitectureAr interior_design_architecture = _TranslationsReferenceCopyIdentityInteriorDesignArchitectureAr._(_root);
	@override late final _TranslationsReferenceCopyIdentityFurnitureDesignProductionAr furniture_design_production = _TranslationsReferenceCopyIdentityFurnitureDesignProductionAr._(_root);
	@override late final _TranslationsReferenceCopyIdentityGraphicDigitalArtsAr graphic_digital_arts = _TranslationsReferenceCopyIdentityGraphicDigitalArtsAr._(_root);
	@override late final _TranslationsReferenceCopyIdentityAnimationMultimediaAr animation_multimedia = _TranslationsReferenceCopyIdentityAnimationMultimediaAr._(_root);
	@override late final _TranslationsReferenceCopyIdentityMedicineAr medicine = _TranslationsReferenceCopyIdentityMedicineAr._(_root);
	@override late final _TranslationsReferenceCopyIdentityMedicalEducationAr medical_education = _TranslationsReferenceCopyIdentityMedicalEducationAr._(_root);
	@override late final _TranslationsReferenceCopyIdentityHistologyCellBiologyAr histology_cell_biology = _TranslationsReferenceCopyIdentityHistologyCellBiologyAr._(_root);
	@override late final _TranslationsReferenceCopyIdentityHumanAnatomyEmbryologyAr human_anatomy_embryology = _TranslationsReferenceCopyIdentityHumanAnatomyEmbryologyAr._(_root);
	@override late final _TranslationsReferenceCopyIdentityMedicalPhysiologyAr medical_physiology = _TranslationsReferenceCopyIdentityMedicalPhysiologyAr._(_root);
	@override late final _TranslationsReferenceCopyIdentityMedicalMicrobiologyImmunologyAr medical_microbiology_immunology = _TranslationsReferenceCopyIdentityMedicalMicrobiologyImmunologyAr._(_root);
	@override late final _TranslationsReferenceCopyIdentityForensicMedicineToxicologyAr forensic_medicine_toxicology = _TranslationsReferenceCopyIdentityForensicMedicineToxicologyAr._(_root);
	@override late final _TranslationsReferenceCopyIdentityCommunityMedicinePublicHealthAr community_medicine_public_health = _TranslationsReferenceCopyIdentityCommunityMedicinePublicHealthAr._(_root);
	@override late final _TranslationsReferenceCopyIdentityBiochemistryAr biochemistry = _TranslationsReferenceCopyIdentityBiochemistryAr._(_root);
	@override late final _TranslationsReferenceCopyIdentityPathologyAr pathology = _TranslationsReferenceCopyIdentityPathologyAr._(_root);
	@override late final _TranslationsReferenceCopyIdentityLinguisticsAr linguistics = _TranslationsReferenceCopyIdentityLinguisticsAr._(_root);
	@override late final _TranslationsReferenceCopyIdentityEnglishProgramAr english_program = _TranslationsReferenceCopyIdentityEnglishProgramAr._(_root);
	@override late final _TranslationsReferenceCopyIdentityGermanProgramAr german_program = _TranslationsReferenceCopyIdentityGermanProgramAr._(_root);
	@override late final _TranslationsReferenceCopyIdentityChineseProgramAr chinese_program = _TranslationsReferenceCopyIdentityChineseProgramAr._(_root);
	@override late final _TranslationsReferenceCopyIdentityFrenchDepartmentAr french_department = _TranslationsReferenceCopyIdentityFrenchDepartmentAr._(_root);
	@override late final _TranslationsReferenceCopyIdentityTranslationDepartmentAr translation_department = _TranslationsReferenceCopyIdentityTranslationDepartmentAr._(_root);
	@override late final _TranslationsReferenceCopyIdentityPharmacyAr pharmacy = _TranslationsReferenceCopyIdentityPharmacyAr._(_root);
	@override late final _TranslationsReferenceCopyIdentityClinicalPharmacyAr clinical_pharmacy = _TranslationsReferenceCopyIdentityClinicalPharmacyAr._(_root);
	@override late final _TranslationsReferenceCopyIdentityPharmaceuticalChemistryAr pharmaceutical_chemistry = _TranslationsReferenceCopyIdentityPharmaceuticalChemistryAr._(_root);
	@override late final _TranslationsReferenceCopyIdentityPharmacologyBiochemistryAr pharmacology_biochemistry = _TranslationsReferenceCopyIdentityPharmacologyBiochemistryAr._(_root);
	@override late final _TranslationsReferenceCopyIdentityPharmacognosyAr pharmacognosy = _TranslationsReferenceCopyIdentityPharmacognosyAr._(_root);
	@override late final _TranslationsReferenceCopyIdentityPharmMicrobiologyImmunologyAr pharm_microbiology_immunology = _TranslationsReferenceCopyIdentityPharmMicrobiologyImmunologyAr._(_root);
	@override late final _TranslationsReferenceCopyIdentityPharmaceuticalTechnologyAr pharmaceutical_technology = _TranslationsReferenceCopyIdentityPharmaceuticalTechnologyAr._(_root);
	@override late final _TranslationsReferenceCopyIdentityPharmacyPracticeAr pharmacy_practice = _TranslationsReferenceCopyIdentityPharmacyPracticeAr._(_root);
	@override late final _TranslationsReferenceCopyIdentityPhysicalTherapyAr physical_therapy = _TranslationsReferenceCopyIdentityPhysicalTherapyAr._(_root);
	@override late final _TranslationsReferenceCopyIdentityPtBasicSciencesAr pt_basic_sciences = _TranslationsReferenceCopyIdentityPtBasicSciencesAr._(_root);
	@override late final _TranslationsReferenceCopyIdentityBiomechanicsAr biomechanics = _TranslationsReferenceCopyIdentityBiomechanicsAr._(_root);
	@override late final _TranslationsReferenceCopyIdentityPtInternalMedicineAr pt_internal_medicine = _TranslationsReferenceCopyIdentityPtInternalMedicineAr._(_root);
	@override late final _TranslationsReferenceCopyIdentityPtWomensHealthAr pt_womens_health = _TranslationsReferenceCopyIdentityPtWomensHealthAr._(_root);
	@override late final _TranslationsReferenceCopyIdentityPtSurgeryDermatologyAr pt_surgery_dermatology = _TranslationsReferenceCopyIdentityPtSurgeryDermatologyAr._(_root);
	@override late final _TranslationsReferenceCopyIdentityPtOrthopedicsAr pt_orthopedics = _TranslationsReferenceCopyIdentityPtOrthopedicsAr._(_root);
	@override late final _TranslationsReferenceCopyIdentityPtNeurologyAr pt_neurology = _TranslationsReferenceCopyIdentityPtNeurologyAr._(_root);
	@override late final _TranslationsReferenceCopyIdentityPtPediatricsAr pt_pediatrics = _TranslationsReferenceCopyIdentityPtPediatricsAr._(_root);
	@override late final _TranslationsReferenceCopyIdentityAiAr ai = _TranslationsReferenceCopyIdentityAiAr._(_root);
	@override late final _TranslationsReferenceCopyIdentityAiBiomedicalComputingAr ai_biomedical_computing = _TranslationsReferenceCopyIdentityAiBiomedicalComputingAr._(_root);
	@override late final _TranslationsReferenceCopyIdentityAiCybersecurityAr ai_cybersecurity = _TranslationsReferenceCopyIdentityAiCybersecurityAr._(_root);
	@override late final _TranslationsReferenceCopyIdentityAiDataScienceAr ai_data_science = _TranslationsReferenceCopyIdentityAiDataScienceAr._(_root);
	@override late final _TranslationsReferenceCopyIdentityAiRoboticsAr ai_robotics = _TranslationsReferenceCopyIdentityAiRoboticsAr._(_root);
	@override late final _TranslationsReferenceCopyIdentityAiSmartSystemsAr ai_smart_systems = _TranslationsReferenceCopyIdentityAiSmartSystemsAr._(_root);
}

// Path: academic_catalog.notes
class _TranslationsAcademicCatalogNotesAr extends TranslationsAcademicCatalogNotesEn {
	_TranslationsAcademicCatalogNotesAr._(TranslationsAr root) : this._root = root, super.internal(root);

	final TranslationsAr _root; // ignore: unused_field

	// Translations
	@override String get nursing_unknown => 'كلية التمريض مدرجة في قائمة القبول. لم يتم تأكيد أسماء الأقسام أو البرامج أو الحالة التشغيلية.';
	@override String get engineering_structure => 'تختلف تقسيمات الأقسام بين المصادر الرسمية للهندسة. يتبع هذا المجال قائمة الأقسام، ويحتاج تقسيم إعلان التوظيف الأحدث إلى تأكيد.';
	@override String get business_offerings => 'تعرض التخصصات الدراسية المنشورة. لم يتم التحقق بشكل مستقل من القبول أو التشغيل الحالي لكل تخصص.';
	@override String get regulation_supervision => 'إشراف القسم موثق في اللائحة المقدمة لعام 2024، الصفحة 5. لا يؤكد ذلك القبول الحالي.';
	@override String get arts_offerings => 'توثق صفحة الدرجات هذا البرنامج، بينما تعرض الأسئلة الشائعة عددًا أقل من البرامج النشطة. يلزم تأكيد التشغيل الحالي.';
	@override String get spanish_offering => 'تظهر اللغة الإسبانية في خيارات التقديم لعام 2026–2027. لم يتم تأكيد الارتباط بقسم رسمي أو التفاصيل التشغيلية.';
	@override String get arabic_department => 'تظهر العربية كاسم قسم في دليل أعضاء هيئة التدريس. لم يتم تأكيد وضعه كقسم رسمي أو وجود برنامج دراسي له.';
}

// Path: onboarding.style.classic
class _TranslationsOnboardingStyleClassicAr extends TranslationsOnboardingStyleClassicEn {
	_TranslationsOnboardingStyleClassicAr._(TranslationsAr root) : this._root = root, super.internal(root);

	final TranslationsAr _root; // ignore: unused_field

	// Translations
	@override String get title => 'كلاسيكي';
	@override String get desc => 'تصميم نظيف، بسيط، ومألوف';
}

// Path: onboarding.style.glass
class _TranslationsOnboardingStyleGlassAr extends TranslationsOnboardingStyleGlassEn {
	_TranslationsOnboardingStyleGlassAr._(TranslationsAr root) : this._root = root, super.internal(root);

	final TranslationsAr _root; // ignore: unused_field

	// Translations
	@override String get title => 'زجاجي';
	@override String get desc => 'جماليات حديثة، شفافة، وحيوية';
}

// Path: transcript.course.status
class _TranslationsTranscriptCourseStatusAr extends TranslationsTranscriptCourseStatusEn {
	_TranslationsTranscriptCourseStatusAr._(TranslationsAr root) : this._root = root, super.internal(root);

	final TranslationsAr _root; // ignore: unused_field

	// Translations
	@override String get completed => 'مكتمل';
	@override String get transferred => 'معادلة';
}

// Path: ui.privacy.collection
class _TranslationsUiPrivacyCollectionAr extends TranslationsUiPrivacyCollectionEn {
	_TranslationsUiPrivacyCollectionAr._(TranslationsAr root) : this._root = root, super.internal(root);

	final TranslationsAr _root; // ignore: unused_field

	// Translations
	@override String get title => 'المعلومات التي نجمعها';
	@override String get content => 'نجمع معلومات شخصية تشمل الاسم والبريد الإلكتروني ورقم الطالب/الموظف ورقم الهاتف والسجلات الأكاديمية. هذه البيانات ضرورية لتقديم خدمات الجامعة من خلال تطبيق بوابة حورس.';
}

// Path: ui.privacy.usage
class _TranslationsUiPrivacyUsageAr extends TranslationsUiPrivacyUsageEn {
	_TranslationsUiPrivacyUsageAr._(TranslationsAr root) : this._root = root, super.internal(root);

	final TranslationsAr _root; // ignore: unused_field

	// Translations
	@override String get title => 'كيف نستخدم بياناتك';
	@override String get content => 'تُستخدم معلوماتك لـ: إدارة سجلاتك الأكاديمية، تسهيل تسجيل المقررات والقبول، معالجة المعاملات المالية، إرسال إشعارات حول الأحداث الأكاديمية، وتوفير الوصول إلى موارد الجامعة.';
}

// Path: ui.privacy.security
class _TranslationsUiPrivacySecurityAr extends TranslationsUiPrivacySecurityEn {
	_TranslationsUiPrivacySecurityAr._(TranslationsAr root) : this._root = root, super.internal(root);

	final TranslationsAr _root; // ignore: unused_field

	// Translations
	@override String get title => 'أمان البيانات';
	@override String get content => 'نطبق معايير أمان عالية تشمل التشفير والمصادقة الآمنة عبر Supabase وأمان مستوى الصفوف على جميع جداول قاعدة البيانات. يتم تخزين بياناتك بشكل آمن ويُقيّد الوصول بناءً على دورك.';
}

// Path: ui.privacy.sharing
class _TranslationsUiPrivacySharingAr extends TranslationsUiPrivacySharingEn {
	_TranslationsUiPrivacySharingAr._(TranslationsAr root) : this._root = root, super.internal(root);

	final TranslationsAr _root; // ignore: unused_field

	// Translations
	@override String get title => 'مشاركة البيانات';
	@override String get content => 'لا نبيع أو نشارك معلوماتك الشخصية مع أطراف خارجية. قد تتم مشاركة بياناتك مع موظفي الجامعة المخولين (الأساتذة، الإدارة) فقط حسب الضرورة لتقديم الخدمات الأكاديمية.';
}

// Path: ui.privacy.rights
class _TranslationsUiPrivacyRightsAr extends TranslationsUiPrivacyRightsEn {
	_TranslationsUiPrivacyRightsAr._(TranslationsAr root) : this._root = root, super.internal(root);

	final TranslationsAr _root; // ignore: unused_field

	// Translations
	@override String get title => 'حقوقك';
	@override String get content => 'لديك الحق في: عرض بياناتك الشخصية، طلب التصحيحات، تصدير بياناتك، وطلب حذف حسابك. تواصل مع إدارة الجامعة لأي طلبات متعلقة بالبيانات.';
}

// Path: ui.privacy.contact
class _TranslationsUiPrivacyContactAr extends TranslationsUiPrivacyContactEn {
	_TranslationsUiPrivacyContactAr._(TranslationsAr root) : this._root = root, super.internal(root);

	final TranslationsAr _root; // ignore: unused_field

	// Translations
	@override String get title => 'تواصل معنا';
	@override String get content => 'للاستفسارات المتعلقة بالخصوصية، تواصل معنا على: privacy@horus.edu.eg\nجامعة حورس\nالحرية، القاهرة، مصر';
}

// Path: reference_copy.colleges.dentistry
class _TranslationsReferenceCopyCollegesDentistryAr extends TranslationsReferenceCopyCollegesDentistryEn {
	_TranslationsReferenceCopyCollegesDentistryAr._(TranslationsAr root) : this._root = root, super.internal(root);

	final TranslationsAr _root; // ignore: unused_field

	// Translations
	@override String get name_en => 'Faculty of Oral and Dental Medicine';
	@override String get name_ar => 'كلية طب الفم والأسنان';
	@override late final _TranslationsReferenceCopyCollegesDentistryAboutAr about = _TranslationsReferenceCopyCollegesDentistryAboutAr._(_root);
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
class _TranslationsReferenceCopyCollegesPharmacyAr extends TranslationsReferenceCopyCollegesPharmacyEn {
	_TranslationsReferenceCopyCollegesPharmacyAr._(TranslationsAr root) : this._root = root, super.internal(root);

	final TranslationsAr _root; // ignore: unused_field

	// Translations
	@override String get name_en => 'Faculty of Pharmacy';
	@override String get name_ar => 'كلية الصيدلة';
	@override late final _TranslationsReferenceCopyCollegesPharmacyAboutAr about = _TranslationsReferenceCopyCollegesPharmacyAboutAr._(_root);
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
class _TranslationsReferenceCopyCollegesEngineeringAr extends TranslationsReferenceCopyCollegesEngineeringEn {
	_TranslationsReferenceCopyCollegesEngineeringAr._(TranslationsAr root) : this._root = root, super.internal(root);

	final TranslationsAr _root; // ignore: unused_field

	// Translations
	@override String get name_en => 'Faculty of Engineering';
	@override String get name_ar => 'كلية الهندسة';
	@override late final _TranslationsReferenceCopyCollegesEngineeringAboutAr about = _TranslationsReferenceCopyCollegesEngineeringAboutAr._(_root);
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
class _TranslationsReferenceCopyCollegesPtAr extends TranslationsReferenceCopyCollegesPtEn {
	_TranslationsReferenceCopyCollegesPtAr._(TranslationsAr root) : this._root = root, super.internal(root);

	final TranslationsAr _root; // ignore: unused_field

	// Translations
	@override String get name_en => 'Faculty of Physical Therapy';
	@override String get name_ar => 'كلية العلاج الطبيعي';
	@override late final _TranslationsReferenceCopyCollegesPtAboutAr about = _TranslationsReferenceCopyCollegesPtAboutAr._(_root);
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
class _TranslationsReferenceCopyCollegesBusinessAr extends TranslationsReferenceCopyCollegesBusinessEn {
	_TranslationsReferenceCopyCollegesBusinessAr._(TranslationsAr root) : this._root = root, super.internal(root);

	final TranslationsAr _root; // ignore: unused_field

	// Translations
	@override String get name_en => 'Faculty of Business Administration';
	@override String get name_ar => 'كلية إدارة الأعمال';
	@override late final _TranslationsReferenceCopyCollegesBusinessAboutAr about = _TranslationsReferenceCopyCollegesBusinessAboutAr._(_root);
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
class _TranslationsReferenceCopyCollegesArtsAr extends TranslationsReferenceCopyCollegesArtsEn {
	_TranslationsReferenceCopyCollegesArtsAr._(TranslationsAr root) : this._root = root, super.internal(root);

	final TranslationsAr _root; // ignore: unused_field

	// Translations
	@override String get name_en => 'Faculty of Fine Arts and Design';
	@override String get name_ar => 'كلية الفنون الجميلة والتصميم';
	@override late final _TranslationsReferenceCopyCollegesArtsAboutAr about = _TranslationsReferenceCopyCollegesArtsAboutAr._(_root);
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
class _TranslationsReferenceCopyCollegesMedicineAr extends TranslationsReferenceCopyCollegesMedicineEn {
	_TranslationsReferenceCopyCollegesMedicineAr._(TranslationsAr root) : this._root = root, super.internal(root);

	final TranslationsAr _root; // ignore: unused_field

	// Translations
	@override String get name_en => 'Faculty of Medicine';
	@override String get name_ar => 'كلية الطب البشري';
	@override late final _TranslationsReferenceCopyCollegesMedicineAboutAr about = _TranslationsReferenceCopyCollegesMedicineAboutAr._(_root);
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
class _TranslationsReferenceCopyCollegesHealthAr extends TranslationsReferenceCopyCollegesHealthEn {
	_TranslationsReferenceCopyCollegesHealthAr._(TranslationsAr root) : this._root = root, super.internal(root);

	final TranslationsAr _root; // ignore: unused_field

	// Translations
	@override String get name_en => 'Faculty of Applied Health Sciences Technology';
	@override String get name_ar => 'كلية تكنولوجيا العلوم الصحية التطبيقية';
	@override late final _TranslationsReferenceCopyCollegesHealthAboutAr about = _TranslationsReferenceCopyCollegesHealthAboutAr._(_root);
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
class _TranslationsReferenceCopyCollegesAiAr extends TranslationsReferenceCopyCollegesAiEn {
	_TranslationsReferenceCopyCollegesAiAr._(TranslationsAr root) : this._root = root, super.internal(root);

	final TranslationsAr _root; // ignore: unused_field

	// Translations
	@override String get name_en => 'Faculty of Artificial Intelligence and Informatics';
	@override String get name_ar => 'كلية الذكاء الاصطناعي والمعلوماتية';
	@override late final _TranslationsReferenceCopyCollegesAiAboutAr about = _TranslationsReferenceCopyCollegesAiAboutAr._(_root);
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
class _TranslationsReferenceCopyCollegesLinguisticsAr extends TranslationsReferenceCopyCollegesLinguisticsEn {
	_TranslationsReferenceCopyCollegesLinguisticsAr._(TranslationsAr root) : this._root = root, super.internal(root);

	final TranslationsAr _root; // ignore: unused_field

	// Translations
	@override String get name_en => 'Faculty of Al-Alsun and Translation';
	@override String get name_ar => 'كلية الألسن والترجمة';
	@override late final _TranslationsReferenceCopyCollegesLinguisticsAboutAr about = _TranslationsReferenceCopyCollegesLinguisticsAboutAr._(_root);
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
class _TranslationsReferenceCopyCollegesNursingAr extends TranslationsReferenceCopyCollegesNursingEn {
	_TranslationsReferenceCopyCollegesNursingAr._(TranslationsAr root) : this._root = root, super.internal(root);

	final TranslationsAr _root; // ignore: unused_field

	// Translations
	@override String get name_en => 'Faculty of Nursing';
	@override String get name_ar => 'كلية التمريض';
}

// Path: reference_copy.identity.applied_health
class _TranslationsReferenceCopyIdentityAppliedHealthAr extends TranslationsReferenceCopyIdentityAppliedHealthEn {
	_TranslationsReferenceCopyIdentityAppliedHealthAr._(TranslationsAr root) : this._root = root, super.internal(root);

	final TranslationsAr _root; // ignore: unused_field

	// Translations
	@override String get name_en => 'Applied Health';
	@override String get name_ar => 'العلوم الصحية التطبيقية';
}

// Path: reference_copy.identity.medical_laboratories_technology
class _TranslationsReferenceCopyIdentityMedicalLaboratoriesTechnologyAr extends TranslationsReferenceCopyIdentityMedicalLaboratoriesTechnologyEn {
	_TranslationsReferenceCopyIdentityMedicalLaboratoriesTechnologyAr._(TranslationsAr root) : this._root = root, super.internal(root);

	final TranslationsAr _root; // ignore: unused_field

	// Translations
	@override String get name_en => 'Medical Labs';
	@override String get name_ar => 'تكنولوجيا المختبرات الطبية';
}

// Path: reference_copy.identity.radiology_and_imaging_technology
class _TranslationsReferenceCopyIdentityRadiologyAndImagingTechnologyAr extends TranslationsReferenceCopyIdentityRadiologyAndImagingTechnologyEn {
	_TranslationsReferenceCopyIdentityRadiologyAndImagingTechnologyAr._(TranslationsAr root) : this._root = root, super.internal(root);

	final TranslationsAr _root; // ignore: unused_field

	// Translations
	@override String get name_en => 'Radiology';
	@override String get name_ar => 'تكنولوجيا الأشعة والتصوير الطبي';
}

// Path: reference_copy.identity.respiratory_care_technology
class _TranslationsReferenceCopyIdentityRespiratoryCareTechnologyAr extends TranslationsReferenceCopyIdentityRespiratoryCareTechnologyEn {
	_TranslationsReferenceCopyIdentityRespiratoryCareTechnologyAr._(TranslationsAr root) : this._root = root, super.internal(root);

	final TranslationsAr _root; // ignore: unused_field

	// Translations
	@override String get name_en => 'Respiratory Care';
	@override String get name_ar => 'تكنولوجيا الرعاية التنفسية';
}

// Path: reference_copy.identity.dental_prosthetics_technology
class _TranslationsReferenceCopyIdentityDentalProstheticsTechnologyAr extends TranslationsReferenceCopyIdentityDentalProstheticsTechnologyEn {
	_TranslationsReferenceCopyIdentityDentalProstheticsTechnologyAr._(TranslationsAr root) : this._root = root, super.internal(root);

	final TranslationsAr _root; // ignore: unused_field

	// Translations
	@override String get name_en => 'Dental Prosthetics';
	@override String get name_ar => 'تكنولوجيا الاستعاضة الصناعية للأسنان';
}

// Path: reference_copy.identity.health_administration_and_informatics_technology
class _TranslationsReferenceCopyIdentityHealthAdministrationAndInformaticsTechnologyAr extends TranslationsReferenceCopyIdentityHealthAdministrationAndInformaticsTechnologyEn {
	_TranslationsReferenceCopyIdentityHealthAdministrationAndInformaticsTechnologyAr._(TranslationsAr root) : this._root = root, super.internal(root);

	final TranslationsAr _root; // ignore: unused_field

	// Translations
	@override String get name_en => 'Health Admin';
	@override String get name_ar => 'تكنولوجيا الإدارة الصحية والمعلوماتية';
}

// Path: reference_copy.identity.business
class _TranslationsReferenceCopyIdentityBusinessAr extends TranslationsReferenceCopyIdentityBusinessEn {
	_TranslationsReferenceCopyIdentityBusinessAr._(TranslationsAr root) : this._root = root, super.internal(root);

	final TranslationsAr _root; // ignore: unused_field

	// Translations
	@override String get name_en => 'Business';
	@override String get name_ar => 'إدارة الأعمال';
}

// Path: reference_copy.identity.accounting
class _TranslationsReferenceCopyIdentityAccountingAr extends TranslationsReferenceCopyIdentityAccountingEn {
	_TranslationsReferenceCopyIdentityAccountingAr._(TranslationsAr root) : this._root = root, super.internal(root);

	final TranslationsAr _root; // ignore: unused_field

	// Translations
	@override String get name_en => 'Accounting';
	@override String get name_ar => 'المحاسبة';
}

// Path: reference_copy.identity.business_management
class _TranslationsReferenceCopyIdentityBusinessManagementAr extends TranslationsReferenceCopyIdentityBusinessManagementEn {
	_TranslationsReferenceCopyIdentityBusinessManagementAr._(TranslationsAr root) : this._root = root, super.internal(root);

	final TranslationsAr _root; // ignore: unused_field

	// Translations
	@override String get name_en => 'Management';
	@override String get name_ar => 'إدارة الأعمال';
}

// Path: reference_copy.identity.economics
class _TranslationsReferenceCopyIdentityEconomicsAr extends TranslationsReferenceCopyIdentityEconomicsEn {
	_TranslationsReferenceCopyIdentityEconomicsAr._(TranslationsAr root) : this._root = root, super.internal(root);

	final TranslationsAr _root; // ignore: unused_field

	// Translations
	@override String get name_en => 'Economics';
	@override String get name_ar => 'الاقتصاد';
}

// Path: reference_copy.identity.marketing
class _TranslationsReferenceCopyIdentityMarketingAr extends TranslationsReferenceCopyIdentityMarketingEn {
	_TranslationsReferenceCopyIdentityMarketingAr._(TranslationsAr root) : this._root = root, super.internal(root);

	final TranslationsAr _root; // ignore: unused_field

	// Translations
	@override String get name_en => 'Marketing';
	@override String get name_ar => 'التسويق';
}

// Path: reference_copy.identity.accounting_english
class _TranslationsReferenceCopyIdentityAccountingEnglishAr extends TranslationsReferenceCopyIdentityAccountingEnglishEn {
	_TranslationsReferenceCopyIdentityAccountingEnglishAr._(TranslationsAr root) : this._root = root, super.internal(root);

	final TranslationsAr _root; // ignore: unused_field

	// Translations
	@override String get name_en => 'Accounting (EN)';
	@override String get name_ar => 'برنامج المحاسبة (الإنجليزية)';
}

// Path: reference_copy.identity.business_english
class _TranslationsReferenceCopyIdentityBusinessEnglishAr extends TranslationsReferenceCopyIdentityBusinessEnglishEn {
	_TranslationsReferenceCopyIdentityBusinessEnglishAr._(TranslationsAr root) : this._root = root, super.internal(root);

	final TranslationsAr _root; // ignore: unused_field

	// Translations
	@override String get name_en => 'Business (EN)';
	@override String get name_ar => 'برنامج إدارة الأعمال (الإنجليزية)';
}

// Path: reference_copy.identity.dentistry
class _TranslationsReferenceCopyIdentityDentistryAr extends TranslationsReferenceCopyIdentityDentistryEn {
	_TranslationsReferenceCopyIdentityDentistryAr._(TranslationsAr root) : this._root = root, super.internal(root);

	final TranslationsAr _root; // ignore: unused_field

	// Translations
	@override String get name_en => 'Dentistry';
	@override String get name_ar => 'طب الأسنان';
}

// Path: reference_copy.identity.basic_dental_sciences
class _TranslationsReferenceCopyIdentityBasicDentalSciencesAr extends TranslationsReferenceCopyIdentityBasicDentalSciencesEn {
	_TranslationsReferenceCopyIdentityBasicDentalSciencesAr._(TranslationsAr root) : this._root = root, super.internal(root);

	final TranslationsAr _root; // ignore: unused_field

	// Translations
	@override String get name_en => 'Basic Dental';
	@override String get name_ar => 'العلوم الأساسية في طب الأسنان';
}

// Path: reference_copy.identity.basic_medical_clinical_sciences
class _TranslationsReferenceCopyIdentityBasicMedicalClinicalSciencesAr extends TranslationsReferenceCopyIdentityBasicMedicalClinicalSciencesEn {
	_TranslationsReferenceCopyIdentityBasicMedicalClinicalSciencesAr._(TranslationsAr root) : this._root = root, super.internal(root);

	final TranslationsAr _root; // ignore: unused_field

	// Translations
	@override String get name_en => 'Clinical Sciences';
	@override String get name_ar => 'العلوم الطبية والسريرية';
}

// Path: reference_copy.identity.oral_maxillofacial_surgery
class _TranslationsReferenceCopyIdentityOralMaxillofacialSurgeryAr extends TranslationsReferenceCopyIdentityOralMaxillofacialSurgeryEn {
	_TranslationsReferenceCopyIdentityOralMaxillofacialSurgeryAr._(TranslationsAr root) : this._root = root, super.internal(root);

	final TranslationsAr _root; // ignore: unused_field

	// Translations
	@override String get name_en => 'Oral Surgery';
	@override String get name_ar => 'جراحة الفم والوجه والفكين';
}

// Path: reference_copy.identity.orthodontics_pediatric_dentistry
class _TranslationsReferenceCopyIdentityOrthodonticsPediatricDentistryAr extends TranslationsReferenceCopyIdentityOrthodonticsPediatricDentistryEn {
	_TranslationsReferenceCopyIdentityOrthodonticsPediatricDentistryAr._(TranslationsAr root) : this._root = root, super.internal(root);

	final TranslationsAr _root; // ignore: unused_field

	// Translations
	@override String get name_en => 'Orthodontics';
	@override String get name_ar => 'تقويم الأسنان وطب الأطفال';
}

// Path: reference_copy.identity.periodontology_oral_medicine
class _TranslationsReferenceCopyIdentityPeriodontologyOralMedicineAr extends TranslationsReferenceCopyIdentityPeriodontologyOralMedicineEn {
	_TranslationsReferenceCopyIdentityPeriodontologyOralMedicineAr._(TranslationsAr root) : this._root = root, super.internal(root);

	final TranslationsAr _root; // ignore: unused_field

	// Translations
	@override String get name_en => 'Periodontology';
	@override String get name_ar => 'طب أمراض اللثة والفم';
}

// Path: reference_copy.identity.prosthodontics
class _TranslationsReferenceCopyIdentityProsthodonticsAr extends TranslationsReferenceCopyIdentityProsthodonticsEn {
	_TranslationsReferenceCopyIdentityProsthodonticsAr._(TranslationsAr root) : this._root = root, super.internal(root);

	final TranslationsAr _root; // ignore: unused_field

	// Translations
	@override String get name_en => 'Prosthodontics';
	@override String get name_ar => 'الاستعاضة الصناعية';
}

// Path: reference_copy.identity.conservative_endodontics
class _TranslationsReferenceCopyIdentityConservativeEndodonticsAr extends TranslationsReferenceCopyIdentityConservativeEndodonticsEn {
	_TranslationsReferenceCopyIdentityConservativeEndodonticsAr._(TranslationsAr root) : this._root = root, super.internal(root);

	final TranslationsAr _root; // ignore: unused_field

	// Translations
	@override String get name_en => 'Endodontics';
	@override String get name_ar => 'العلاج التحفظي وعلاج الجذور';
}

// Path: reference_copy.identity.engineering
class _TranslationsReferenceCopyIdentityEngineeringAr extends TranslationsReferenceCopyIdentityEngineeringEn {
	_TranslationsReferenceCopyIdentityEngineeringAr._(TranslationsAr root) : this._root = root, super.internal(root);

	final TranslationsAr _root; // ignore: unused_field

	// Translations
	@override String get name_en => 'Engineering';
	@override String get name_ar => 'الهندسة';
}

// Path: reference_copy.identity.architectural_engineering
class _TranslationsReferenceCopyIdentityArchitecturalEngineeringAr extends TranslationsReferenceCopyIdentityArchitecturalEngineeringEn {
	_TranslationsReferenceCopyIdentityArchitecturalEngineeringAr._(TranslationsAr root) : this._root = root, super.internal(root);

	final TranslationsAr _root; // ignore: unused_field

	// Translations
	@override String get name_en => 'Architecture';
	@override String get name_ar => 'الهندسة المعمارية';
}

// Path: reference_copy.identity.basic_sciences_eng
class _TranslationsReferenceCopyIdentityBasicSciencesEngAr extends TranslationsReferenceCopyIdentityBasicSciencesEngEn {
	_TranslationsReferenceCopyIdentityBasicSciencesEngAr._(TranslationsAr root) : this._root = root, super.internal(root);

	final TranslationsAr _root; // ignore: unused_field

	// Translations
	@override String get name_en => 'Basic Sciences';
	@override String get name_ar => 'العلوم الأساسية';
}

// Path: reference_copy.identity.civil_engineering
class _TranslationsReferenceCopyIdentityCivilEngineeringAr extends TranslationsReferenceCopyIdentityCivilEngineeringEn {
	_TranslationsReferenceCopyIdentityCivilEngineeringAr._(TranslationsAr root) : this._root = root, super.internal(root);

	final TranslationsAr _root; // ignore: unused_field

	// Translations
	@override String get name_en => 'Civil Eng';
	@override String get name_ar => 'الهندسة المدنية';
}

// Path: reference_copy.identity.mechanical_engineering
class _TranslationsReferenceCopyIdentityMechanicalEngineeringAr extends TranslationsReferenceCopyIdentityMechanicalEngineeringEn {
	_TranslationsReferenceCopyIdentityMechanicalEngineeringAr._(TranslationsAr root) : this._root = root, super.internal(root);

	final TranslationsAr _root; // ignore: unused_field

	// Translations
	@override String get name_en => 'Mechanical Eng';
	@override String get name_ar => 'الهندسة الميكانيكية';
}

// Path: reference_copy.identity.electrical_engineering
class _TranslationsReferenceCopyIdentityElectricalEngineeringAr extends TranslationsReferenceCopyIdentityElectricalEngineeringEn {
	_TranslationsReferenceCopyIdentityElectricalEngineeringAr._(TranslationsAr root) : this._root = root, super.internal(root);

	final TranslationsAr _root; // ignore: unused_field

	// Translations
	@override String get name_en => 'Electrical Eng';
	@override String get name_ar => 'الهندسة الكهربائية';
}

// Path: reference_copy.identity.artificial_intelligence_engineering
class _TranslationsReferenceCopyIdentityArtificialIntelligenceEngineeringAr extends TranslationsReferenceCopyIdentityArtificialIntelligenceEngineeringEn {
	_TranslationsReferenceCopyIdentityArtificialIntelligenceEngineeringAr._(TranslationsAr root) : this._root = root, super.internal(root);

	final TranslationsAr _root; // ignore: unused_field

	// Translations
	@override String get name_en => 'AI Eng';
	@override String get name_ar => 'هندسة الذكاء الاصطناعي';
}

// Path: reference_copy.identity.fine_arts
class _TranslationsReferenceCopyIdentityFineArtsAr extends TranslationsReferenceCopyIdentityFineArtsEn {
	_TranslationsReferenceCopyIdentityFineArtsAr._(TranslationsAr root) : this._root = root, super.internal(root);

	final TranslationsAr _root; // ignore: unused_field

	// Translations
	@override String get name_en => 'Fine Arts';
	@override String get name_ar => 'الفنون الجميلة';
}

// Path: reference_copy.identity.interior_design_architecture
class _TranslationsReferenceCopyIdentityInteriorDesignArchitectureAr extends TranslationsReferenceCopyIdentityInteriorDesignArchitectureEn {
	_TranslationsReferenceCopyIdentityInteriorDesignArchitectureAr._(TranslationsAr root) : this._root = root, super.internal(root);

	final TranslationsAr _root; // ignore: unused_field

	// Translations
	@override String get name_en => 'Interior Design';
	@override String get name_ar => 'التصميم الداخلي والعمارة';
}

// Path: reference_copy.identity.furniture_design_production
class _TranslationsReferenceCopyIdentityFurnitureDesignProductionAr extends TranslationsReferenceCopyIdentityFurnitureDesignProductionEn {
	_TranslationsReferenceCopyIdentityFurnitureDesignProductionAr._(TranslationsAr root) : this._root = root, super.internal(root);

	final TranslationsAr _root; // ignore: unused_field

	// Translations
	@override String get name_en => 'Furniture Design';
	@override String get name_ar => 'تكنولوجيا تصميم وإنتاج الأثاث';
}

// Path: reference_copy.identity.graphic_digital_arts
class _TranslationsReferenceCopyIdentityGraphicDigitalArtsAr extends TranslationsReferenceCopyIdentityGraphicDigitalArtsEn {
	_TranslationsReferenceCopyIdentityGraphicDigitalArtsAr._(TranslationsAr root) : this._root = root, super.internal(root);

	final TranslationsAr _root; // ignore: unused_field

	// Translations
	@override String get name_en => 'Graphic Arts';
	@override String get name_ar => 'الجرافيك والفنون الرقمية';
}

// Path: reference_copy.identity.animation_multimedia
class _TranslationsReferenceCopyIdentityAnimationMultimediaAr extends TranslationsReferenceCopyIdentityAnimationMultimediaEn {
	_TranslationsReferenceCopyIdentityAnimationMultimediaAr._(TranslationsAr root) : this._root = root, super.internal(root);

	final TranslationsAr _root; // ignore: unused_field

	// Translations
	@override String get name_en => 'Animation';
	@override String get name_ar => 'الرسوم المتحركة والوسائط المتعددة';
}

// Path: reference_copy.identity.medicine
class _TranslationsReferenceCopyIdentityMedicineAr extends TranslationsReferenceCopyIdentityMedicineEn {
	_TranslationsReferenceCopyIdentityMedicineAr._(TranslationsAr root) : this._root = root, super.internal(root);

	final TranslationsAr _root; // ignore: unused_field

	// Translations
	@override String get name_en => 'Medicine';
	@override String get name_ar => 'الطب البشري';
}

// Path: reference_copy.identity.medical_education
class _TranslationsReferenceCopyIdentityMedicalEducationAr extends TranslationsReferenceCopyIdentityMedicalEducationEn {
	_TranslationsReferenceCopyIdentityMedicalEducationAr._(TranslationsAr root) : this._root = root, super.internal(root);

	final TranslationsAr _root; // ignore: unused_field

	// Translations
	@override String get name_en => 'Med Education';
	@override String get name_ar => 'التعليم الطبي';
}

// Path: reference_copy.identity.histology_cell_biology
class _TranslationsReferenceCopyIdentityHistologyCellBiologyAr extends TranslationsReferenceCopyIdentityHistologyCellBiologyEn {
	_TranslationsReferenceCopyIdentityHistologyCellBiologyAr._(TranslationsAr root) : this._root = root, super.internal(root);

	final TranslationsAr _root; // ignore: unused_field

	// Translations
	@override String get name_en => 'Histology';
	@override String get name_ar => 'علم الأنسجة وبيولوجيا الخلية';
}

// Path: reference_copy.identity.human_anatomy_embryology
class _TranslationsReferenceCopyIdentityHumanAnatomyEmbryologyAr extends TranslationsReferenceCopyIdentityHumanAnatomyEmbryologyEn {
	_TranslationsReferenceCopyIdentityHumanAnatomyEmbryologyAr._(TranslationsAr root) : this._root = root, super.internal(root);

	final TranslationsAr _root; // ignore: unused_field

	// Translations
	@override String get name_en => 'Anatomy';
	@override String get name_ar => 'التشريح البشري وعلم الأجنة';
}

// Path: reference_copy.identity.medical_physiology
class _TranslationsReferenceCopyIdentityMedicalPhysiologyAr extends TranslationsReferenceCopyIdentityMedicalPhysiologyEn {
	_TranslationsReferenceCopyIdentityMedicalPhysiologyAr._(TranslationsAr root) : this._root = root, super.internal(root);

	final TranslationsAr _root; // ignore: unused_field

	// Translations
	@override String get name_en => 'Physiology';
	@override String get name_ar => 'الفسيولوجيا الطبية';
}

// Path: reference_copy.identity.medical_microbiology_immunology
class _TranslationsReferenceCopyIdentityMedicalMicrobiologyImmunologyAr extends TranslationsReferenceCopyIdentityMedicalMicrobiologyImmunologyEn {
	_TranslationsReferenceCopyIdentityMedicalMicrobiologyImmunologyAr._(TranslationsAr root) : this._root = root, super.internal(root);

	final TranslationsAr _root; // ignore: unused_field

	// Translations
	@override String get name_en => 'Microbiology';
	@override String get name_ar => 'الميكروبيولوجيا والمناعة';
}

// Path: reference_copy.identity.forensic_medicine_toxicology
class _TranslationsReferenceCopyIdentityForensicMedicineToxicologyAr extends TranslationsReferenceCopyIdentityForensicMedicineToxicologyEn {
	_TranslationsReferenceCopyIdentityForensicMedicineToxicologyAr._(TranslationsAr root) : this._root = root, super.internal(root);

	final TranslationsAr _root; // ignore: unused_field

	// Translations
	@override String get name_en => 'Forensic';
	@override String get name_ar => 'الطب الشرعي والسموم';
}

// Path: reference_copy.identity.community_medicine_public_health
class _TranslationsReferenceCopyIdentityCommunityMedicinePublicHealthAr extends TranslationsReferenceCopyIdentityCommunityMedicinePublicHealthEn {
	_TranslationsReferenceCopyIdentityCommunityMedicinePublicHealthAr._(TranslationsAr root) : this._root = root, super.internal(root);

	final TranslationsAr _root; // ignore: unused_field

	// Translations
	@override String get name_en => 'Public Health';
	@override String get name_ar => 'طب المجتمع والصحة العامة';
}

// Path: reference_copy.identity.biochemistry
class _TranslationsReferenceCopyIdentityBiochemistryAr extends TranslationsReferenceCopyIdentityBiochemistryEn {
	_TranslationsReferenceCopyIdentityBiochemistryAr._(TranslationsAr root) : this._root = root, super.internal(root);

	final TranslationsAr _root; // ignore: unused_field

	// Translations
	@override String get name_en => 'Biochemistry';
	@override String get name_ar => 'الكيمياء الحيوية';
}

// Path: reference_copy.identity.pathology
class _TranslationsReferenceCopyIdentityPathologyAr extends TranslationsReferenceCopyIdentityPathologyEn {
	_TranslationsReferenceCopyIdentityPathologyAr._(TranslationsAr root) : this._root = root, super.internal(root);

	final TranslationsAr _root; // ignore: unused_field

	// Translations
	@override String get name_en => 'Pathology';
	@override String get name_ar => 'الباثولوجيا (علم الأمراض)';
}

// Path: reference_copy.identity.linguistics
class _TranslationsReferenceCopyIdentityLinguisticsAr extends TranslationsReferenceCopyIdentityLinguisticsEn {
	_TranslationsReferenceCopyIdentityLinguisticsAr._(TranslationsAr root) : this._root = root, super.internal(root);

	final TranslationsAr _root; // ignore: unused_field

	// Translations
	@override String get name_en => 'Linguistics';
	@override String get name_ar => 'الألسن والترجمة';
}

// Path: reference_copy.identity.english_program
class _TranslationsReferenceCopyIdentityEnglishProgramAr extends TranslationsReferenceCopyIdentityEnglishProgramEn {
	_TranslationsReferenceCopyIdentityEnglishProgramAr._(TranslationsAr root) : this._root = root, super.internal(root);

	final TranslationsAr _root; // ignore: unused_field

	// Translations
	@override String get name_en => 'English';
	@override String get name_ar => 'برنامج اللغة الإنجليزية';
}

// Path: reference_copy.identity.german_program
class _TranslationsReferenceCopyIdentityGermanProgramAr extends TranslationsReferenceCopyIdentityGermanProgramEn {
	_TranslationsReferenceCopyIdentityGermanProgramAr._(TranslationsAr root) : this._root = root, super.internal(root);

	final TranslationsAr _root; // ignore: unused_field

	// Translations
	@override String get name_en => 'German';
	@override String get name_ar => 'برنامج اللغة الألمانية';
}

// Path: reference_copy.identity.chinese_program
class _TranslationsReferenceCopyIdentityChineseProgramAr extends TranslationsReferenceCopyIdentityChineseProgramEn {
	_TranslationsReferenceCopyIdentityChineseProgramAr._(TranslationsAr root) : this._root = root, super.internal(root);

	final TranslationsAr _root; // ignore: unused_field

	// Translations
	@override String get name_en => 'Chinese';
	@override String get name_ar => 'برنامج اللغة الصينية';
}

// Path: reference_copy.identity.french_department
class _TranslationsReferenceCopyIdentityFrenchDepartmentAr extends TranslationsReferenceCopyIdentityFrenchDepartmentEn {
	_TranslationsReferenceCopyIdentityFrenchDepartmentAr._(TranslationsAr root) : this._root = root, super.internal(root);

	final TranslationsAr _root; // ignore: unused_field

	// Translations
	@override String get name_en => 'French';
	@override String get name_ar => 'قسم اللغة الفرنسية';
}

// Path: reference_copy.identity.translation_department
class _TranslationsReferenceCopyIdentityTranslationDepartmentAr extends TranslationsReferenceCopyIdentityTranslationDepartmentEn {
	_TranslationsReferenceCopyIdentityTranslationDepartmentAr._(TranslationsAr root) : this._root = root, super.internal(root);

	final TranslationsAr _root; // ignore: unused_field

	// Translations
	@override String get name_en => 'Translation';
	@override String get name_ar => 'قسم الترجمة';
}

// Path: reference_copy.identity.pharmacy
class _TranslationsReferenceCopyIdentityPharmacyAr extends TranslationsReferenceCopyIdentityPharmacyEn {
	_TranslationsReferenceCopyIdentityPharmacyAr._(TranslationsAr root) : this._root = root, super.internal(root);

	final TranslationsAr _root; // ignore: unused_field

	// Translations
	@override String get name_en => 'Pharmacy';
	@override String get name_ar => 'الصيدلة';
}

// Path: reference_copy.identity.clinical_pharmacy
class _TranslationsReferenceCopyIdentityClinicalPharmacyAr extends TranslationsReferenceCopyIdentityClinicalPharmacyEn {
	_TranslationsReferenceCopyIdentityClinicalPharmacyAr._(TranslationsAr root) : this._root = root, super.internal(root);

	final TranslationsAr _root; // ignore: unused_field

	// Translations
	@override String get name_en => 'Clinical Pharmacy';
	@override String get name_ar => 'الصيدلة الإكلينيكية';
}

// Path: reference_copy.identity.pharmaceutical_chemistry
class _TranslationsReferenceCopyIdentityPharmaceuticalChemistryAr extends TranslationsReferenceCopyIdentityPharmaceuticalChemistryEn {
	_TranslationsReferenceCopyIdentityPharmaceuticalChemistryAr._(TranslationsAr root) : this._root = root, super.internal(root);

	final TranslationsAr _root; // ignore: unused_field

	// Translations
	@override String get name_en => 'Pharma Chem';
	@override String get name_ar => 'الكيمياء الصيدلية';
}

// Path: reference_copy.identity.pharmacology_biochemistry
class _TranslationsReferenceCopyIdentityPharmacologyBiochemistryAr extends TranslationsReferenceCopyIdentityPharmacologyBiochemistryEn {
	_TranslationsReferenceCopyIdentityPharmacologyBiochemistryAr._(TranslationsAr root) : this._root = root, super.internal(root);

	final TranslationsAr _root; // ignore: unused_field

	// Translations
	@override String get name_en => 'Pharmacology';
	@override String get name_ar => 'علم الأدوية والكيمياء الحيوية';
}

// Path: reference_copy.identity.pharmacognosy
class _TranslationsReferenceCopyIdentityPharmacognosyAr extends TranslationsReferenceCopyIdentityPharmacognosyEn {
	_TranslationsReferenceCopyIdentityPharmacognosyAr._(TranslationsAr root) : this._root = root, super.internal(root);

	final TranslationsAr _root; // ignore: unused_field

	// Translations
	@override String get name_en => 'Pharmacognosy';
	@override String get name_ar => 'العقاقير';
}

// Path: reference_copy.identity.pharm_microbiology_immunology
class _TranslationsReferenceCopyIdentityPharmMicrobiologyImmunologyAr extends TranslationsReferenceCopyIdentityPharmMicrobiologyImmunologyEn {
	_TranslationsReferenceCopyIdentityPharmMicrobiologyImmunologyAr._(TranslationsAr root) : this._root = root, super.internal(root);

	final TranslationsAr _root; // ignore: unused_field

	// Translations
	@override String get name_en => 'Microbiology';
	@override String get name_ar => 'الميكروبيولوجيا والمناعة';
}

// Path: reference_copy.identity.pharmaceutical_technology
class _TranslationsReferenceCopyIdentityPharmaceuticalTechnologyAr extends TranslationsReferenceCopyIdentityPharmaceuticalTechnologyEn {
	_TranslationsReferenceCopyIdentityPharmaceuticalTechnologyAr._(TranslationsAr root) : this._root = root, super.internal(root);

	final TranslationsAr _root; // ignore: unused_field

	// Translations
	@override String get name_en => 'Pharma Tech';
	@override String get name_ar => 'التكنولوجيا الصيدلية';
}

// Path: reference_copy.identity.pharmacy_practice
class _TranslationsReferenceCopyIdentityPharmacyPracticeAr extends TranslationsReferenceCopyIdentityPharmacyPracticeEn {
	_TranslationsReferenceCopyIdentityPharmacyPracticeAr._(TranslationsAr root) : this._root = root, super.internal(root);

	final TranslationsAr _root; // ignore: unused_field

	// Translations
	@override String get name_en => 'Pharmacy Practice';
	@override String get name_ar => 'الممارسة الصيدلية';
}

// Path: reference_copy.identity.physical_therapy
class _TranslationsReferenceCopyIdentityPhysicalTherapyAr extends TranslationsReferenceCopyIdentityPhysicalTherapyEn {
	_TranslationsReferenceCopyIdentityPhysicalTherapyAr._(TranslationsAr root) : this._root = root, super.internal(root);

	final TranslationsAr _root; // ignore: unused_field

	// Translations
	@override String get name_en => 'Physical Therapy';
	@override String get name_ar => 'العلاج الطبيعي';
}

// Path: reference_copy.identity.pt_basic_sciences
class _TranslationsReferenceCopyIdentityPtBasicSciencesAr extends TranslationsReferenceCopyIdentityPtBasicSciencesEn {
	_TranslationsReferenceCopyIdentityPtBasicSciencesAr._(TranslationsAr root) : this._root = root, super.internal(root);

	final TranslationsAr _root; // ignore: unused_field

	// Translations
	@override String get name_en => 'Basic Sciences';
	@override String get name_ar => 'العلوم الأساسية للعلاج الطبيعي';
}

// Path: reference_copy.identity.biomechanics
class _TranslationsReferenceCopyIdentityBiomechanicsAr extends TranslationsReferenceCopyIdentityBiomechanicsEn {
	_TranslationsReferenceCopyIdentityBiomechanicsAr._(TranslationsAr root) : this._root = root, super.internal(root);

	final TranslationsAr _root; // ignore: unused_field

	// Translations
	@override String get name_en => 'Biomechanics';
	@override String get name_ar => 'الميكانيكا الحيوية';
}

// Path: reference_copy.identity.pt_internal_medicine
class _TranslationsReferenceCopyIdentityPtInternalMedicineAr extends TranslationsReferenceCopyIdentityPtInternalMedicineEn {
	_TranslationsReferenceCopyIdentityPtInternalMedicineAr._(TranslationsAr root) : this._root = root, super.internal(root);

	final TranslationsAr _root; // ignore: unused_field

	// Translations
	@override String get name_en => 'Internal Med';
	@override String get name_ar => 'العلاج الطبيعي للباطنة والمسنين';
}

// Path: reference_copy.identity.pt_womens_health
class _TranslationsReferenceCopyIdentityPtWomensHealthAr extends TranslationsReferenceCopyIdentityPtWomensHealthEn {
	_TranslationsReferenceCopyIdentityPtWomensHealthAr._(TranslationsAr root) : this._root = root, super.internal(root);

	final TranslationsAr _root; // ignore: unused_field

	// Translations
	@override String get name_en => 'Womens Health';
	@override String get name_ar => 'العلاج الطبيعي لصحة المرأة';
}

// Path: reference_copy.identity.pt_surgery_dermatology
class _TranslationsReferenceCopyIdentityPtSurgeryDermatologyAr extends TranslationsReferenceCopyIdentityPtSurgeryDermatologyEn {
	_TranslationsReferenceCopyIdentityPtSurgeryDermatologyAr._(TranslationsAr root) : this._root = root, super.internal(root);

	final TranslationsAr _root; // ignore: unused_field

	// Translations
	@override String get name_en => 'Surgery/Derma';
	@override String get name_ar => 'العلاج الطبيعي للجراحة والجلدية';
}

// Path: reference_copy.identity.pt_orthopedics
class _TranslationsReferenceCopyIdentityPtOrthopedicsAr extends TranslationsReferenceCopyIdentityPtOrthopedicsEn {
	_TranslationsReferenceCopyIdentityPtOrthopedicsAr._(TranslationsAr root) : this._root = root, super.internal(root);

	final TranslationsAr _root; // ignore: unused_field

	// Translations
	@override String get name_en => 'Orthopedics';
	@override String get name_ar => 'العلاج الطبيعي للعظام';
}

// Path: reference_copy.identity.pt_neurology
class _TranslationsReferenceCopyIdentityPtNeurologyAr extends TranslationsReferenceCopyIdentityPtNeurologyEn {
	_TranslationsReferenceCopyIdentityPtNeurologyAr._(TranslationsAr root) : this._root = root, super.internal(root);

	final TranslationsAr _root; // ignore: unused_field

	// Translations
	@override String get name_en => 'Neurology';
	@override String get name_ar => 'العلاج الطبيعي للجهاز العصبي';
}

// Path: reference_copy.identity.pt_pediatrics
class _TranslationsReferenceCopyIdentityPtPediatricsAr extends TranslationsReferenceCopyIdentityPtPediatricsEn {
	_TranslationsReferenceCopyIdentityPtPediatricsAr._(TranslationsAr root) : this._root = root, super.internal(root);

	final TranslationsAr _root; // ignore: unused_field

	// Translations
	@override String get name_en => 'Pediatrics';
	@override String get name_ar => 'العلاج الطبيعي للأطفال';
}

// Path: reference_copy.identity.ai
class _TranslationsReferenceCopyIdentityAiAr extends TranslationsReferenceCopyIdentityAiEn {
	_TranslationsReferenceCopyIdentityAiAr._(TranslationsAr root) : this._root = root, super.internal(root);

	final TranslationsAr _root; // ignore: unused_field

	// Translations
	@override String get name_en => 'Artificial Intelligence';
	@override String get name_ar => 'الذكاء الاصطناعي';
}

// Path: reference_copy.identity.ai_biomedical_computing
class _TranslationsReferenceCopyIdentityAiBiomedicalComputingAr extends TranslationsReferenceCopyIdentityAiBiomedicalComputingEn {
	_TranslationsReferenceCopyIdentityAiBiomedicalComputingAr._(TranslationsAr root) : this._root = root, super.internal(root);

	final TranslationsAr _root; // ignore: unused_field

	// Translations
	@override String get name_en => 'Biomedical AI';
	@override String get name_ar => 'الحوسبة الحيوية الطبية';
}

// Path: reference_copy.identity.ai_cybersecurity
class _TranslationsReferenceCopyIdentityAiCybersecurityAr extends TranslationsReferenceCopyIdentityAiCybersecurityEn {
	_TranslationsReferenceCopyIdentityAiCybersecurityAr._(TranslationsAr root) : this._root = root, super.internal(root);

	final TranslationsAr _root; // ignore: unused_field

	// Translations
	@override String get name_en => 'Cyber Security';
	@override String get name_ar => 'الأمن السيبراني الذكي';
}

// Path: reference_copy.identity.ai_data_science
class _TranslationsReferenceCopyIdentityAiDataScienceAr extends TranslationsReferenceCopyIdentityAiDataScienceEn {
	_TranslationsReferenceCopyIdentityAiDataScienceAr._(TranslationsAr root) : this._root = root, super.internal(root);

	final TranslationsAr _root; // ignore: unused_field

	// Translations
	@override String get name_en => 'Data Science';
	@override String get name_ar => 'الذكاء الاصطناعي وعلوم البيانات';
}

// Path: reference_copy.identity.ai_robotics
class _TranslationsReferenceCopyIdentityAiRoboticsAr extends TranslationsReferenceCopyIdentityAiRoboticsEn {
	_TranslationsReferenceCopyIdentityAiRoboticsAr._(TranslationsAr root) : this._root = root, super.internal(root);

	final TranslationsAr _root; // ignore: unused_field

	// Translations
	@override String get name_en => 'Robotics';
	@override String get name_ar => 'الذكاء الاصطناعي للروبوتات';
}

// Path: reference_copy.identity.ai_smart_systems
class _TranslationsReferenceCopyIdentityAiSmartSystemsAr extends TranslationsReferenceCopyIdentityAiSmartSystemsEn {
	_TranslationsReferenceCopyIdentityAiSmartSystemsAr._(TranslationsAr root) : this._root = root, super.internal(root);

	final TranslationsAr _root; // ignore: unused_field

	// Translations
	@override String get name_en => 'Smart Systems';
	@override String get name_ar => 'الأنظمة الذكية';
}

// Path: reference_copy.colleges.dentistry.about
class _TranslationsReferenceCopyCollegesDentistryAboutAr extends TranslationsReferenceCopyCollegesDentistryAboutEn {
	_TranslationsReferenceCopyCollegesDentistryAboutAr._(TranslationsAr root) : this._root = root, super.internal(root);

	final TranslationsAr _root; // ignore: unused_field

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
class _TranslationsReferenceCopyCollegesPharmacyAboutAr extends TranslationsReferenceCopyCollegesPharmacyAboutEn {
	_TranslationsReferenceCopyCollegesPharmacyAboutAr._(TranslationsAr root) : this._root = root, super.internal(root);

	final TranslationsAr _root; // ignore: unused_field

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
class _TranslationsReferenceCopyCollegesEngineeringAboutAr extends TranslationsReferenceCopyCollegesEngineeringAboutEn {
	_TranslationsReferenceCopyCollegesEngineeringAboutAr._(TranslationsAr root) : this._root = root, super.internal(root);

	final TranslationsAr _root; // ignore: unused_field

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
class _TranslationsReferenceCopyCollegesPtAboutAr extends TranslationsReferenceCopyCollegesPtAboutEn {
	_TranslationsReferenceCopyCollegesPtAboutAr._(TranslationsAr root) : this._root = root, super.internal(root);

	final TranslationsAr _root; // ignore: unused_field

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
class _TranslationsReferenceCopyCollegesBusinessAboutAr extends TranslationsReferenceCopyCollegesBusinessAboutEn {
	_TranslationsReferenceCopyCollegesBusinessAboutAr._(TranslationsAr root) : this._root = root, super.internal(root);

	final TranslationsAr _root; // ignore: unused_field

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
class _TranslationsReferenceCopyCollegesArtsAboutAr extends TranslationsReferenceCopyCollegesArtsAboutEn {
	_TranslationsReferenceCopyCollegesArtsAboutAr._(TranslationsAr root) : this._root = root, super.internal(root);

	final TranslationsAr _root; // ignore: unused_field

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
class _TranslationsReferenceCopyCollegesMedicineAboutAr extends TranslationsReferenceCopyCollegesMedicineAboutEn {
	_TranslationsReferenceCopyCollegesMedicineAboutAr._(TranslationsAr root) : this._root = root, super.internal(root);

	final TranslationsAr _root; // ignore: unused_field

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
class _TranslationsReferenceCopyCollegesHealthAboutAr extends TranslationsReferenceCopyCollegesHealthAboutEn {
	_TranslationsReferenceCopyCollegesHealthAboutAr._(TranslationsAr root) : this._root = root, super.internal(root);

	final TranslationsAr _root; // ignore: unused_field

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
class _TranslationsReferenceCopyCollegesAiAboutAr extends TranslationsReferenceCopyCollegesAiAboutEn {
	_TranslationsReferenceCopyCollegesAiAboutAr._(TranslationsAr root) : this._root = root, super.internal(root);

	final TranslationsAr _root; // ignore: unused_field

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
class _TranslationsReferenceCopyCollegesLinguisticsAboutAr extends TranslationsReferenceCopyCollegesLinguisticsAboutEn {
	_TranslationsReferenceCopyCollegesLinguisticsAboutAr._(TranslationsAr root) : this._root = root, super.internal(root);

	final TranslationsAr _root; // ignore: unused_field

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

/// The flat map containing all translations for locale <ar>.
/// Only for edge cases! For simple maps, use the map function of this library.
///
/// The Dart AOT compiler has issues with very large switch statements,
/// so the map is split into smaller functions (512 entries each).
extension on TranslationsAr {
	dynamic _flatMapFunction(String path) {
		return switch (path) {
			'registration_group_editor.edit_allocations' => 'تعديل توزيع المقاعد',
			'registration_group_editor.confirm_allocations' => 'هل تريد حفظ توزيع المقاعد؟',
			'registration_group_editor.allocations_saved' => 'تم حفظ توزيع المقاعد.',
			'registration_group_editor.capacity_below_occupancy' => 'إحدى السعات أقل من عدد المقاعد المشغولة أو المحجوزة.',
			'registration_group_editor.allocations_unavailable' => 'تعذّر حفظ توزيع المقاعد.',
			'registration_group_editor.edit_seats_help' => 'حدّد سعة كل شعبة مع الحفاظ على استقلال المجموعة والشعب.',
			'registration_group_editor.section' => ({required Object number}) => 'الشعبة ${number}',
			'registration_group_editor.remove_section' => ({required Object number}) => 'إزالة الشعبة ${number}',
			'registration_group_editor.section_name' => 'اسم الشعبة',
			'registration_group_editor.section_capacity' => 'سعة الشعبة',
			'registration_group_editor.sections' => 'الشعب',
			'registration_group_editor.section_help' => 'أضف شعب المجموعة ووزّع جميع المقاعد المتاحة.',
			'registration_group_editor.add_section' => 'إضافة شعبة',
			'registration_group_editor.split_evenly' => 'توزيع بالتساوي',
			'registration_group_editor.allocation' => ({required Object allocated, required Object total}) => 'المقاعد الموزعة: ${allocated} من ${total}',
			'registration_group_editor.confirm' => 'هل تريد إنشاء هذه المجموعة بالشعب والسعات المعروضة؟',
			'registration_group_editor.created' => 'تم إنشاء المجموعة الرئيسية.',
			'registration_group_editor.issue_groupName' => 'أدخل اسمًا للمجموعة من حرف واحد إلى ١٠٠ حرف.',
			'registration_group_editor.issue_groupCapacity' => 'أدخل عددًا صحيحًا موجبًا لسعة المجموعة.',
			'registration_group_editor.issue_sectionCount' => 'أضف من شعبة واحدة إلى ٢٠ شعبة.',
			'registration_group_editor.issue_sectionName' => 'أدخل اسمًا من حرف واحد إلى ١٠٠ حرف لكل شعبة.',
			'registration_group_editor.issue_duplicateSection' => 'يجب أن يكون اسم كل شعبة فريدًا.',
			'registration_group_editor.issue_sectionCapacity' => 'أدخل عددًا صحيحًا موجبًا لسعة كل شعبة.',
			'registration_group_editor.issue_capacityTotal' => 'يجب أن يكون مجموع سعات الشعب مساويًا لسعة المجموعة.',
			'common.close' => 'إغلاق',
			'common.cancel' => 'إلغاء',
			'common.confirm' => 'تأكيد',
			'common.save' => 'حفظ',
			'common.back' => 'رجوع',
			'navigation.more' => 'المزيد',
			'navigation.university' => 'الجامعة',
			'navigation.feed' => 'المنشورات',
			'navigation.messages' => 'الرسائل',
			'navigation.courses' => 'المقررات',
			'navigation.university_academic' => 'الشؤون الأكاديمية',
			'navigation.university_services' => 'الخدمات',
			'navigation.university_operations' => 'العمليات المؤسسية',
			'navigation.profile_identity' => 'الهوية',
			'navigation.profile_settings' => 'الإعدادات',
			'navigation.profile_security' => 'الأمان',
			'navigation.profile_help' => 'المساعدة',
			'navigation.view_profile' => 'الملف الشخصي',
			'navigation.digital_id' => 'الهوية الرقمية',
			'navigation.active_sessions' => 'الجلسات النشطة',
			'navigation.about' => 'حول التطبيق',
			'navigation.app_navigation' => 'التنقل الرئيسي',
			'navigation.destination_unavailable' => 'هذا القسم غير متاح للصلاحيات الحالية.',
			'navigation.advisor_assignments' => 'إدارة المرشدين الأكاديميين',
			'navigation.university_academic_records' => 'السجلات الأكاديمية',
			'navigation.university_finance' => 'الشؤون المالية',
			'navigation.university_directory' => 'الكليات والأقسام',
			'navigation.university_scheduling' => _root.academic.schedule_builder,
			'navigation.workspace' => 'الداش بورد',
			'navigation.workspaceIntro' => 'خدماتك الجامعية، مرتبة حول دورك.',
			'navigation.workspaceHint' => 'اختر المساحة التي تريد العمل فيها. تظهر الخدمات وفق صلاحياتك الفعلية.',
			'navigation.studentSpace' => 'مساحة الطالب',
			'navigation.teachingSpace' => 'مساحة التدريس',
			'navigation.advisingSpace' => 'الإرشاد الأكاديمي',
			'navigation.administrationSpace' => 'الإدارة الأكاديمية',
			'navigation.registrationSpace' => 'التسجيل الأكاديمي',
			'navigation.account' => 'الحساب',
			'navigation.expand' => 'توسيع قائمة التنقل',
			'navigation.collapse' => 'طي قائمة التنقل',
			'navigation.quickSearch' => 'انتقل إلى صفحة',
			'navigation.searchHint' => 'ابحث عن صفحة أو خدمة…',
			'navigation.communicationIntro' => 'كل طرق التواصل، في مكان واضح.',
			'navigation.communicationHint' => 'تابع النقاشات والمنتديات المتاحة لحسابك.',
			'navigation.forums' => 'المنتديات الجامعية',
			'navigation.openForums' => 'استعراض المنتديات',
			'navigation.overview' => 'نظرة عامة',
			'navigation.yourServices' => 'خدماتك المتاحة',
			'navigation.navigation' => 'التنقل الرئيسي',
			'navigation.homeIntro' => 'يوم جديد، وفرص أقرب.',
			'navigation.homeHint' => 'تابع أخبار مجتمعك الجامعي وما يستحق اهتمامك.',
			'navigation.noServices' => 'لا توجد خدمات متاحة لهذا الحساب حاليًا.',
			'navigation.backToSection' => 'العودة إلى القسم',
			'navigation.appearance' => 'المظهر واللغة',
			'navigation.dean' => 'عميد الكلية',
			'navigation.departmentHeads' => 'رؤساء الأقسام',
			'navigation.expandDashboard' => 'توسيع لوحة التحكم',
			'navigation.collapseDashboard' => 'طي لوحة التحكم',
			'welcome.title' => 'مرحبا بك في حورس',
			'welcome.subtitle' => 'أنر عالمك باتصالات ذات مغزى.',
			'welcome.get_started' => 'ابدأ الآن',
			'welcome.have_account' => 'لدي حساب بالفعل',
			'welcome.i_already_have_an_account' => 'لدي حساب بالفعل',
			'welcome.student_portal' => 'بوابة حورس',
			'welcome.welcome_to_the_smart_universit' => 'مرحبا بكم في الجامعة الذكية',
			'onboarding.language.title' => 'اختر لغتك',
			'onboarding.language.subtitle' => 'اختر لغتك المفضلة',
			'onboarding.language.english' => 'الإنجليزية (English)',
			'onboarding.language.arabic' => 'العربية',
			'onboarding.language.german' => 'الألمانية (Deutsch)',
			'onboarding.language.chinese' => 'الصينية (中文)',
			'onboarding.language.hint' => 'يمكنك تغيير هذا لاحقاً من الإعدادات',
			'onboarding.faculties_directory.title' => 'كلياتنا',
			'onboarding.faculties_directory.subtitle' => 'استكشف بوابة جامعة حورس الأكاديمية المتنوعة',
			'onboarding.style.title' => 'اختر النمط',
			'onboarding.style.subtitle' => 'اختر تصميم الواجهة الذي تفضله',
			'onboarding.style.classic.title' => 'كلاسيكي',
			'onboarding.style.classic.desc' => 'تصميم نظيف، بسيط، ومألوف',
			'onboarding.style.glass.title' => 'زجاجي',
			'onboarding.style.glass.desc' => 'جماليات حديثة، شفافة، وحيوية',
			'onboarding.theme.title' => 'اختر السمة',
			'onboarding.theme.subtitle' => 'فاتح أو داكن، الخيار لك',
			'onboarding.theme.light' => 'فاتح',
			'onboarding.theme.dark' => 'داكن',
			'onboarding.you_can_switch_styles_later_in' => 'يمكنك تبديل الأنماط لاحقًا في الإعدادات',
			'onboarding.select_the_lighting_that_suits' => 'اختر الإضاءة التي تناسبك',
			'onboarding.title' => 'الإعداد',
			'onboarding.high_performance_flat_solid_co' => 'ألوان صلبة مسطحة عالية الأداء',
			'onboarding.modern_glass' => 'الزجاج الحديث',
			'onboarding.you_can_change_this_later_in_s' => 'يمكنك تغيير هذا لاحقًا في الإعدادات',
			'onboarding.almost_there_just_one_more_ste' => 'تقريبا هناك! مجرد خطوة واحدة أخرى.',
			'onboarding.recommended' => 'مُستَحسَن',
			'onboarding.choose_app_theme' => 'اختر الموضوع الخاص بك',
			'onboarding.dark_mode' => 'الوضع المظلم',
			'onboarding.choose_app_style' => 'اختر نمط التطبيق الخاص بك',
			'onboarding.light_mode' => 'وضع الضوء',
			'onboarding.choose_language' => 'اختر لغتك',
			'onboarding.classic_solid' => 'كلاسيكي',
			'onboarding.premium_frosted_glass_blur_eff' => 'تأثير طمس زجاجي بلوري ممتاز',
			'auth.splash.welcome_prefix' => 'مرحباً،',
			'auth.guest_registration.title' => 'إنشاء حساب زائر',
			'auth.guest_registration.subtitle' => 'تتيح حسابات الزوار الوصول إلى المعلومات الجامعية العامة فقط.',
			'auth.guest_registration.full_name' => 'الاسم الكامل',
			'auth.guest_registration.email' => 'البريد الجامعي',
			'auth.guest_registration.password' => 'كلمة المرور',
			'auth.guest_registration.confirm_password' => 'تأكيد كلمة المرور',
			'auth.guest_registration.submit' => 'إنشاء حساب زائر',
			'auth.guest_registration.validation' => 'أكمل جميع الحقول واستخدم بريدًا صالحًا ينتهي بـ @horus.edu.eg.',
			'auth.guest_registration.password_mismatch' => 'كلمتا المرور غير متطابقتين.',
			'auth.guest_registration.request_failed' => 'تعذر إنشاء الحساب. تحقق من البيانات ثم حاول مجددًا.',
			'auth.guest_registration.already_have_account' => 'لديك حساب بالفعل؟ سجّل الدخول',
			'auth.guest_registration.confirmation_required' => 'راجع بريدك الإلكتروني لتأكيد حسابك قبل تسجيل الدخول.',
			'auth.access_pending.title' => 'الصلاحية قيد الانتظار',
			'auth.access_pending.body' => 'لا يملك هذا الحساب دورًا جامعيًا نشطًا. تواصل مع دعم الجامعة إذا كنت تعتقد أن هذا خطأ.',
			'auth.access_pending.sign_out' => 'تسجيل الخروج',
			'auth.access_pending.profile_missing' => 'هذا الحساب غير مرتبط بملف شخصي في هورس. تواصل مع دعم الجامعة.',
			'auth.access_pending.profile_load_failed' => 'تعذر تحميل صلاحيات الحساب. تحقق من الاتصال ثم سجّل الدخول مجددًا.',
			'auth.login.welcome' => 'مرحباً بعودتك',
			'auth.login.subtitle' => 'سجل الدخول للمتابعة',
			'auth.login.email' => 'البريد الإلكتروني',
			'auth.login.email_hint' => 'أدخل بريدك الجامعي الكامل أو اسم المستخدم',
			'auth.login.password' => 'كلمة المرور',
			'auth.login.required_fields' => 'أدخل البريد الإلكتروني وكلمة المرور.',
			'auth.login.invalid_email' => 'استخدم بريدًا جامعيًا صالحًا ينتهي بـ @horus.edu.eg.',
			'auth.login.sign_in_failed' => 'تعذر تسجيل الدخول. تحقق من بياناتك ثم حاول مجددًا.',
			'auth.login.forgot_password' => 'نسيت كلمة المرور؟',
			'auth.login.submit' => 'تسجيل الدخول',
			'auth.login.guest' => 'تصفح كزائر',
			'auth.login.email_not_confirmed' => 'أكد بريدك الإلكتروني قبل تسجيل الدخول.',
			'auth.login.network_error' => 'تعذر الاتصال بهورس. تحقق من اتصالك بالإنترنت ثم حاول مجددًا.',
			'auth.login.too_many_attempts' => 'تكررت محاولات تسجيل الدخول. انتظر قليلًا ثم حاول مجددًا.',
			'auth.login.account_unavailable' => 'لا يمكن تسجيل الدخول بهذا الحساب. تواصل مع دعم الجامعة.',
			'auth.forgot_password.title' => 'نسيت كلمة المرور',
			'auth.forgot_password.subtitle' => 'اختر طريقة الاستعادة',
			'auth.forgot_password.method_online' => 'طلب إلكتروني',
			'auth.forgot_password.phone_label' => 'رقم الهاتف',
			'auth.forgot_password.upload_id' => 'رفع صورة الهوية',
			'auth.forgot_password.upload_id_hint' => 'اضغط لرفع صورة واضحة لهويتك الجامعية',
			'auth.forgot_password.submit' => 'إرسال الطلب',
			'auth.forgot_password.back' => 'العودة لتسجيل الدخول',
			'auth.forgot_password.error_empty_phone' => 'الرجاء إدخال رقم الهاتف',
			'auth.forgot_password.error_empty_email' => 'الرجاء إدخال البريد الإلكتروني',
			'auth.forgot_password.error_no_id' => 'يرجى تحميل صورة الهوية',
			'auth.forgot_password.success' => 'تم تقديم الطلب بنجاح',
			'auth.forgot_password.id_uploaded' => 'تم تحميل الهوية',
			'auth.forgot_password.back_to_login' => 'العودة إلى تسجيل الدخول',
			'auth.forgot_password.choose_account_recovery_method' => 'اختر طريقة استرداد الحساب',
			'auth.back' => 'خلف',
			'auth.choose_account_recovery_method' => 'اختر طريقة استرداد الحساب',
			'auth.password_policy.requirements' => 'استخدم 12 حرفًا على الأقل، تشمل أحرفًا إنجليزية كبيرة وصغيرة ورقمًا ورمزًا (مثل ! أو @).',
			'auth.password_policy.rejected' => 'رفض الخادم كلمة المرور. اختر كلمة مرور أقوى تستوفي المتطلبات.',
			'auth.password_policy.network_error' => 'تعذر تغيير كلمة المرور. تحقق من اتصالك وحاول مجددًا.',
			'auth.password_policy.rate_limited' => 'طلبات كثيرة. انتظر قليلًا وحاول مجددًا.',
			'auth.password_policy.sign_in_again' => 'سجّل الدخول مجددًا قبل تغيير كلمة المرور.',
			'auth.password_policy.not_allowed' => 'لا يمكنك تغيير كلمة المرور الآن. تواصل مع دعم الجامعة.',
			'auth.password_policy.update_failed' => 'تعذر تغيير كلمة المرور. حاول مجددًا.',
			'auth.recovery.intro' => 'استعادة حسابك',
			'auth.recovery.identity' => 'بيانات الحساب',
			'auth.recovery.student_id' => 'الرقم الجامعي للطالب',
			'auth.recovery.phone' => 'رقم الهاتف الموثق (+رمز الدولة)',
			'auth.recovery.email' => 'البريد الإلكتروني المسجل بالكامل',
			'auth.recovery.kContinue' => 'متابعة',
			'auth.recovery.image' => 'البطاقة الجامعية',
			'auth.recovery.image_hint' => 'اختر صورة واضحة بصيغة JPEG أو PNG أو WebP (حتى 5 ميغابايت). يمكنك استبدالها قبل المتابعة.',
			'auth.recovery.choose_image' => 'اختر صورة',
			'auth.recovery.replace_image' => 'استبدل الصورة',
			'auth.recovery.send_code' => 'المتابعة إلى التحقق برسالة نصية',
			'auth.recovery.code' => 'رمز التحقق عبر الرسائل النصية',
			'auth.recovery.code_hint' => 'إذا طابقت بياناتك حسابًا نشطًا به هاتف موثق، سيصل الرمز إلى ذلك الهاتف. وإلا فتواصل مع تقنية المعلومات بالجامعة.',
			'auth.recovery.verify' => 'تحقق من الرمز',
			'auth.recovery.resend' => 'إعادة إرسال الرمز',
			'auth.recovery.password' => 'كلمة المرور الجديدة',
			'auth.recovery.confirm_password' => 'تأكيد كلمة المرور الجديدة',
			'auth.recovery.set_password' => 'تعيين كلمة المرور',
			'auth.recovery.success_title' => 'تم تغيير كلمة المرور',
			'auth.recovery.success_body' => 'تم تغيير كلمة مرورك. سجل الدخول بكلمة المرور الجديدة.',
			'auth.recovery.login' => 'العودة إلى تسجيل الدخول',
			'auth.recovery.it_title' => 'هل تحتاج مساعدة تقنية المعلومات؟',
			'auth.recovery.it_body' => 'إذا تعذر تلقي الرمز على هاتفك الموثق سابقًا، زر تقنية المعلومات بالجامعة مع بطاقتك الجامعية.',
			'auth.recovery.invalid_identity' => 'أدخل البريد الكامل والرقم الجامعي والهاتف الموثق بالصيغة الدولية.',
			'auth.recovery.invalid_image' => 'اختر صورة صالحة لا تتجاوز 5 ميغابايت.',
			'auth.recovery.missing_image' => 'اختر صورة بطاقتك الجامعية أولًا.',
			'auth.recovery.invalid_code' => 'أدخل الرمز المكون من ستة أرقام.',
			'auth.recovery.password_mismatch' => 'كلمتا المرور غير متطابقتين.',
			'auth.recovery.service_error' => 'خدمة الاستعادة غير متاحة. حاول لاحقًا أو تواصل مع تقنية المعلومات.',
			'auth.recovery.code_error' => 'الرمز غير صحيح أو منتهي الصلاحية. حاول مجددًا أو اطلب رمزًا جديدًا.',
			'auth.recovery.reset_error' => 'انتهت صلاحية طلب إعادة التعيين أو استُخدم سابقًا. ابدأ من جديد.',
			'auth.recovery.rate_limited' => 'محاولات كثيرة. انتظر قبل المحاولة مجددًا.',
			'auth.recovery.pending' => 'تحقق من هاتفك الموثق سابقًا إذا طابقت بياناتك.',
			'auth.recovery.cancel' => 'إلغاء الاستعادة',
			'auth.experience.hero_eyebrow' => 'جامعة حورس',
			'auth.experience.hero_title' => 'مرحبا بكم في الجامعة الذكية',
			'auth.experience.hero_body' => 'سجل الدخول للمتابعة',
			'auth.experience.welcome_title' => 'بوابة حورس',
			'auth.experience.welcome_body' => 'مرحبا بكم في الجامعة الذكية',
			'auth.experience.welcome_back_body' => 'سجل الدخول للمتابعة',
			'auth.experience.sign_in_title' => 'تسجيل الدخول',
			'auth.experience.feature_learning' => 'المقررات',
			'auth.experience.feature_community' => 'الرسائل',
			'auth.experience.enter_app' => 'ابدأ الآن',
			'auth.experience.confirm_email_title' => 'تحقق من بريدك',
			'auth.experience.automatic_preferences' => 'تتبع اللغة والمظهر إعدادات جهازك تلقائيًا.',
			'auth.experience.greeting' => ({required Object name}) => 'أهلًا، ${name}',
			'auth.experience.recovery_body' => 'استعد حسابك بالتحقق من هويتك والرمز، ثم تعيين كلمة مرور جديدة.',
			'auth.experience.recovery_progress' => ({required Object current, required Object total}) => 'الخطوة ${current} من ${total}',
			'auth.experience.email_domain' => '@horus.edu.eg',
			'home.tabs.home' => 'الرئيسية',
			'home.tabs.colleges' => 'الكليات',
			'home.tabs.student' => 'الطالب',
			'home.tabs.search' => 'بحث',
			'home.tabs.notifications' => 'الإشعارات',
			'home.tabs.profile' => 'الملف الشخصي',
			'home.prof' => 'أستاذ',
			'home.home' => 'الرئيسية',
			'home.student_portal' => 'بوابة الطالب',
			'home.student' => 'طالب',
			'home.colleges' => 'الكليات',
			'home.faculty_portal' => 'بوابة الكلية',
			'home.post_text' => 'نص',
			'home.post_image' => 'صورة',
			'home.post_announcement' => 'إعلان',
			'feed.likes' => 'إعجابات',
			'feed.caption_sample' => 'هذا مثال لشرح المنشور',
			'feed.hours_ago' => 'منذ ساعتين',
			'feed.title' => 'المنشورات',
			'feed.latestUpdates' => 'آخر التحديثات',
			'feed.searchUnavailable' => 'البحث في المنشورات غير متاح حالياً',
			'feed.filterUnavailable' => 'تصفية المنشورات غير متاحة حالياً',
			'feed.createPost' => 'إنشاء منشور',
			'feed.addImage' => 'إضافة صور',
			'feed.addVideo' => 'إضافة فيديو',
			'feed.emptyTitle' => 'لا توجد منشورات بعد',
			'feed.emptyMessage' => 'كن أول من يشارك شيئاً مع مجتمع الجامعة.',
			'feed.officialAnnouncement' => 'إعلان رسمي',
			'feed.userFallback' => 'مستخدم',
			'feed.collegeFallback' => 'الكلية',
			'feed.showMore' => 'عرض المزيد',
			'feed.showLess' => 'عرض أقل',
			'feed.like' => 'إعجاب',
			'feed.comment' => 'تعليق',
			'feed.comments' => 'تعليقات',
			'feed.commentCount' => ({required Object count}) => 'التعليقات: ${count}',
			'feed.shareUnavailable' => 'المشاركة غير متاحة حالياً',
			'feed.nonAuthorOptionsUnavailable' => 'خيارات هذا المنشور غير متاحة.',
			'feed.share' => 'مشاركة',
			'feed.mediaUnavailable' => 'الوسائط غير متاحة',
			'feed.openMedia' => 'فتح الوسائط',
			'feed.deletePostTitle' => 'حذف المنشور؟',
			'feed.deletePostConfirmation' => 'هل تريد بالتأكيد حذف هذا المنشور؟',
			'feed.commentsTitle' => 'التعليقات',
			'feed.noComments' => 'لا توجد تعليقات بعد',
			'feed.firstComment' => 'كن أول من يعلق.',
			'feed.addComment' => 'أضف تعليقاً',
			'feed.submitComment' => 'إرسال التعليق',
			'feed.shareThoughts' => 'شارك تحديثاً مع مجتمع الجامعة…',
			'feed.roleRector' => 'رئيس الجامعة',
			'feed.roleDean' => 'عميد',
			'feed.roleProfessor' => 'أستاذ',
			'feed.roleTa' => 'معيد',
			'feed.roleStudent' => 'طالب',
			'feed.postingAsAnnouncement' => 'النشر كإعلان رسمي',
			'feed.publicAudience' => 'عام',
			'feed.asCollege' => 'باسم الكلية',
			'feed.mention' => 'ذكر',
			'feed.chooseCollege' => 'اختر كلية',
			'feed.department' => 'القسم',
			'feed.manualLinkHint' => 'الصق رابطاً',
			'feed.contentHint' => 'شارك تحديثاً مع مجتمع الجامعة…',
			'feed.addToPost' => 'إضافة إلى المنشور',
			'feed.discardPostTitle' => 'هل تريد تجاهل المنشور؟',
			'feed.discardPostMessage' => 'ستفقد المسودة.',
			'feed.discardPostAction' => 'تجاهل',
			'feed.invalidPostLink' => 'أدخل رابطًا صالحًا يبدأ بـ http أو https.',
			'feed.postUploadFailed' => 'تعذر رفع الوسائط. يرجى المحاولة مجددًا.',
			'feed.filterPhotos' => 'الصور',
			'feed.filterVideos' => 'الفيديوهات',
			'feed.filterLinks' => 'الروابط',
			'feed.postMediaTooLarge' => 'يجب ألا يتجاوز حجم كل مرفق 15 ميغابايت.',
			'settings.title' => 'الإعدادات',
			'settings.sections.account' => 'الحساب',
			'settings.sections.display' => 'العرض',
			'settings.sections.notifications' => 'التنبيهات',
			'settings.sections.about' => 'حول',
			'settings.tiles.edit_profile' => 'تعديل الملف الشخصي',
			'settings.tiles.change_password' => 'تغيير كلمة المرور',
			'settings.tiles.dark_mode' => 'الوضع الليلي',
			'settings.tiles.language' => 'اللغة',
			'settings.tiles.ui_style' => 'نمط الواجهة',
			'settings.tiles.app_notifications' => 'تنبيهات التطبيق',
			'settings.tiles.test_notifications' => 'تجربة الإشعارات',
			'settings.tiles.about_app' => 'عن التطبيق',
			'settings.tiles.privacy_policy' => 'سياسة الخصوصية',
			'settings.tiles.logout' => 'تسجيل الخروج',
			'settings.messages.switching_theme' => 'جاري تغيير المظهر...',
			'settings.messages.changing_language' => 'جاري تغيير اللغة...',
			'settings.messages.rebuilding_design' => 'جاري إعادة بناء التصميم...',
			'settings.about_app' => 'حول التطبيق',
			'settings.university' => 'جامعة حورس',
			'settings.user' => 'مستخدم',
			'settings.horus_university' => 'جامعة حورس – مصر',
			'settings.developer' => 'المطور',
			'settings.platform' => 'منصة',
			'settings.horus_app_description' => 'حورس هو التطبيق الرسمي للخدمات الأكاديمية والحياة الجامعية.',
			'settings.backend' => 'الخلفية',
			'settings.change_password' => 'تغيير كلمة المرور',
			'settings.passwords_do_not_match' => 'كلمات المرور غير متطابقة',
			'settings.enter_your_new_password' => 'أدخل كلمة المرور الجديدة أدناه',
			'settings.confirm_password' => 'تأكيد كلمة المرور',
			'settings.privacy_policy' => 'سياسة الخصوصية',
			'settings.password_changed_successfully' => 'تم تغيير كلمة المرور بنجاح',
			'settings.new_password' => 'كلمة المرور الجديدة',
			'settings.please_fill_all_fields' => 'يرجى ملء جميع الحقول',
			'settings.last_updated_february_2026' => 'آخر تحديث: فبراير 2026',
			'settings.edit_profile' => 'تحرير الملف الشخصي',
			'settings.role' => 'دور',
			'settings.phone' => 'هاتف',
			'settings.email' => 'بريد إلكتروني',
			'settings.bio' => 'السيرة الذاتية',
			'settings.full_name' => 'الاسم الكامل',
			'settings.update_your_info_and_contact_d' => 'قم بتحديث معلوماتك وتفاصيل الاتصال بك',
			'settings.change_password_and_security_l' => 'تغيير كلمة المرور ومستوى الأمان',
			'settings.save' => 'يحفظ',
			'settings.forgot_password' => 'هل نسيت كلمة السر',
			'settings.send_password_recovery_link_to' => 'أرسل رابط استعادة كلمة المرور إلى بريدك الإلكتروني',
			'settings.toggle_between_dark_and_light_' => 'التبديل بين الوضع الداكن والخفيف',
			'settings.control_the_types_of_incoming_' => 'التحكم في أنواع الإخطارات الواردة',
			'settings.current_glass_design' => 'الحالي: تصميم الزجاج',
			'settings.disable_complex_visual_effects' => 'قم بتعطيل التأثيرات المرئية المعقدة للحصول على أداء أفضل',
			'settings.current_classic_design' => 'الحالي: تصميم كلاسيكي',
			'settings.test_notification_successful' => 'تم إرسال إشعار الاختبار بنجاح!',
			'settings.battery_saver_mode' => 'وضع توفير البطارية',
			'settings.switch_style' => 'تبديل النمط',
			'settings.send_a_test_notification' => 'إرسال إشعار الاختبار',
			'settings.version_details_and_developers' => 'تفاصيل الإصدار ومعلومات المطور',
			'settings.terms_and_rules_for_data_usage' => 'شروط وقواعد استخدام البيانات',
			'settings.help_support_center' => 'مركز المساعدة والدعم',
			'settings.select_app_language' => 'حدد لغة التطبيق',
			'settings.deutsch' => 'الألمانية',
			'settings.dynamic_val' => 'متحرك',
			'settings.contact_us_to_resolve_any_issu' => 'اتصل بنا لحل أي مشكلة',
			'settings.kSwitch' => 'يُحوّل',
			'settings.switch_label' => 'يُحوّل',
			'colleges.details.dean' => 'عميد الكلية',
			'colleges.details.staff' => 'الهيئة التدريسية',
			'colleges.details.view_all' => 'عرض الكل',
			'colleges.details.departments' => 'الأقسام العلمية',
			'colleges.details.explore_majors' => 'استكشف التخصصات المتاحة',
			'colleges.details.majors' => 'تخصص',
			'colleges.details.dean_title' => 'العميد',
			'colleges.details.staff_member' => 'عضو هيئة تدريس',
			'colleges.details.vice_dean' => 'وكيل الكلية',
			'colleges.details.head_of_dept' => 'رئيس قسم',
			'colleges.details.assoc_prof' => 'أستاذ مشارك',
			'colleges.details.academic_statistics' => 'الإحصائيات الأكاديمية',
			'colleges.details.students' => 'الطلاب',
			'colleges.details.academic_staff' => 'أعضاء هيئة التدريس',
			'colleges.details.teaching_assistants' => 'الهيئة المعاونة',
			'colleges.details.published_articles' => 'الأبحاث المنشورة',
			'colleges.applied_health_sciences' => 'كلية تكنولوجيا العلوم الصحية التطبيقية',
			'colleges.business_administration' => 'كلية إدارة الأعمال',
			'colleges.dentistry' => 'كلية طب الفم والأسنان',
			'colleges.engineering' => 'كلية الهندسة',
			'colleges.fine_arts' => 'كلية الفنون الجميلة',
			'colleges.human_medicine' => 'كلية الطب البشري',
			'colleges.linguistics' => 'كلية الألسن والترجمة',
			'colleges.pharmacy' => 'كلية الصيدلة',
			'colleges.physical_therapy' => 'كلية العلاج الطبيعي',
			'colleges.ai' => 'كلية الذكاء الاصطناعي',
			'colleges.departments.medical_laboratories_technology' => 'تكنولوجيا المختبرات الطبية',
			'colleges.departments.radiology_and_imaging_technology' => 'تكنولوجيا الأشعة والتصوير الطبي',
			'colleges.departments.respiratory_care_technology' => 'تكنولوجيا الرعاية التنفسية',
			'colleges.departments.dental_prosthetics_technology' => 'تكنولوجيا تركيبات الأسنان',
			'colleges.departments.health_administration_and_informatics_technology' => 'تكنولوجيا الإدارة والمعلوماتية الصحية',
			'colleges.departments.accounting' => 'المحاسبة',
			'colleges.departments.business_management' => 'إدارة الأعمال',
			'colleges.departments.economics' => 'الاقتصاد',
			'colleges.departments.marketing' => 'التسويق',
			'colleges.departments.accounting_program_english' => 'برنامج المحاسبة باللغة الإنجليزية',
			'colleges.departments.business_administration_program_english' => 'برنامج إدارة الأعمال باللغة الإنجليزية',
			'colleges.departments.basic_sciences_in_dentistry' => 'قسم العلوم الاساسية فى طب الاسنان',
			'colleges.departments.basic_medical_and_clinical_sciences' => 'قسم العلوم الطبية الاساسية و السريرية',
			'colleges.departments.oral_and_maxillofacial_surgery' => 'قسم جراحة الفم و الوجه و الفكين',
			'colleges.departments.orthodontics_and_pediatric_dentistry' => 'قسم التقويم و طب اسنان الاطفال',
			'colleges.departments.periodontics_and_oral_medicine' => 'قسم امراض اللثة وطب الفم',
			'colleges.departments.prosthodontics' => 'قسم الاستعاضة الصناعية',
			'colleges.departments.conservative_dentistry_and_endodontics' => 'قسم العلاج التحفظى وترميم الاسنان',
			'colleges.departments.architectural_engineering' => 'قسم الهندسة المعمارية',
			'colleges.departments.basic_sciences' => 'قسم العلوم الأساسية',
			'colleges.departments.civil_engineering' => 'قسم الهندسة المدنية',
			'colleges.departments.mechanical_engineering' => 'قسم الهندسة الميكانيكية',
			'colleges.departments.electrical_engineering' => 'قسم الهندسة الكهربائية',
			'colleges.departments.artificial_intelligence_engineering' => 'قسم هندسة الذكاء الاصطناعي',
			'colleges.departments.interior_design_and_architecture' => 'برنامج التصميم والعمارة الداخلية',
			'colleges.departments.furniture_design_and_production_technology' => 'برنامج تكنولوجيا تصميم وانتاج الاثاث',
			'colleges.departments.graphics_and_digital_arts' => 'برنامج الجرافيك والفنون الرقمية',
			'colleges.departments.animation_and_multimedia' => 'برنامج الرسوم المتحركة والوسائط المتعددة',
			'colleges.departments.medical_education' => 'قسم التعليم الطبي',
			'colleges.departments.histology_and_cell_biology' => 'قسم علم الأنسجة وبيولوجيا الخلية',
			'colleges.departments.clinical_pharmacy' => 'قسم الصيدلة السريرية',
			'colleges.departments.human_anatomy_and_embryology' => 'قسم التشريح البشري وعلم الأجنة',
			'colleges.departments.medical_physiology' => 'قسم علم وظائف الأعضاء الطبية',
			'colleges.departments.medical_microbiology_and_immunology' => 'قسم علم الأحياء الدقيقة الطبية وعلم المناعة',
			'colleges.departments.forensic_medicine_and_toxicology' => 'قسم الطب الشرعي وعلم السموم السريري',
			'colleges.departments.community_medicine_and_public_health' => 'قسم الطب المجتمعي والصحة العامة',
			'colleges.departments.biochemistry' => 'قسم الكيمياء الحيوية',
			'colleges.departments.pathology' => 'قسم علم الأمراض',
			'colleges.departments.english_language_program' => 'برنامج اللغة الإنجليزية',
			'colleges.departments.german_language_program' => 'برنامج اللغة الألمانية',
			'colleges.departments.chinese_language_program' => 'برنامج اللغة الصينية',
			'colleges.departments.french_department' => 'قسم اللغة الفرنسية',
			'colleges.departments.translation_department' => 'قسم الترجمة',
			'colleges.departments.pharmaceutical_chemistry' => 'الكيمياء الصيدلية',
			'colleges.departments.pharmacology_and_biochemistry' => 'الأدوية و الكيمياء الحيوية',
			'colleges.departments.pharmacognosy' => 'العقاقير',
			'colleges.departments.microbiology_and_immunology' => 'الميكروبيولوجي والمناعة',
			'colleges.departments.pharmaceutical_technology' => 'التكنولوجيا الصيدلية',
			'colleges.departments.pharmacy_practice' => 'الممارسة الصيدلية',
			'colleges.departments.basic_sciences_pt' => 'قسم العلوم الاساسية',
			'colleges.departments.biomechanics' => 'قسم الميكانيكا الحيوية',
			'colleges.departments.pt_internal_medicine_and_geriatrics' => 'قسم العلاج الطبيعي للأمراض الباطنية والمسنين',
			'colleges.departments.pt_womens_health' => 'قسم العلاج الطبيعي لصحة المرأة',
			'colleges.departments.pt_surgery_and_integumentary' => 'قسم العلاج الطبيعي للجراحة والأغشية',
			'colleges.departments.pt_orthopedics' => 'قسم العلاج الطبيعي لأمراض العظام وجراحتها',
			'colleges.departments.pt_neurology' => 'قسم العلاج الطبيعي لأمراض الأعصاب وجراحتها',
			'colleges.departments.pt_pediatrics' => 'قسم العلاج الطبيعي لأمراض الأطفال',
			'colleges.departments.artificial_biomedical_computing' => 'الحوسبة الطبية الحيوية الاصطناعية',
			'colleges.departments.artificial_cybersecurity' => 'الأمن السيبراني',
			'colleges.departments.ai_and_data_science' => 'الذكاء الاصطناعي وعلوم البيانات',
			'colleges.departments.ai_for_robotics' => 'الذكاء الاصطناعي للروبوتات',
			'colleges.departments.smart_systems' => 'الأنظمة الذكية',
			'transcript.title' => 'السجل الأكاديمي',
			'transcript.overview.gpa' => 'المعدل التراكمي',
			'transcript.overview.credits' => 'الساعات المكتسبة',
			'transcript.overview.standing' => 'الحالة الأكاديمية',
			'transcript.overview.active' => 'وضع جيد',
			'transcript.semester.fall' => 'الفصل الدراسي الأول',
			'transcript.semester.spring' => 'الفصل الدراسي الثاني',
			'transcript.semester.summer' => 'فصل دراسي صيفي',
			'transcript.course.grade' => 'الدرجة',
			'transcript.course.credits' => 'ساعة',
			'transcript.course.status.completed' => 'مكتمل',
			'transcript.course.status.transferred' => 'معادلة',
			'academic_progress.title' => 'التقدم الدراسي',
			'academic_progress.completion' => 'نسبة إنجاز الدرجة العلمية',
			'academic_progress.total_credits' => 'إجمالي الساعات',
			'academic_progress.categories.university' => 'متطلبات الجامعة',
			'academic_progress.categories.faculty' => 'متطلبات الكلية',
			'academic_progress.categories.major' => 'متطلبات التخصص',
			'academic_progress.categories.electives' => 'المواد الاختيارية',
			'academic_progress.categories.university_name' => 'جامعة حورس',
			'academic_progress.status.completed' => 'مكتمل',
			'academic_progress.status.in_progress' => 'قيد الدراسة',
			'academic_progress.status.remaining' => 'متبقي',
			'academic_progress.status.requirement_met' => 'تم استيفاء المتطلب',
			'grades.title' => 'الدرجات',
			'grades.summary' => 'ملخص الدرجات',
			'grades.cumulative_gpa' => 'المعدل التراكمي',
			'grades.gpa' => 'المعدل الفصلي',
			'grades.credits' => 'ساعات',
			'grades.grade_point' => 'النقاط',
			'grades.letter_grade' => 'التقدير',
			'subject_results.title' => 'نتائج المواد',
			'subject_results.midterm' => 'منتصف الفصل',
			'subject_results.kFinal' => 'الاختبار النهائي',
			'subject_results.practical' => 'العملي',
			'subject_results.activities' => 'أعمال الفصل',
			'subject_results.total' => 'المجموع الكلي',
			'action_plan.title' => 'الخطة الدراسية',
			'action_plan.roadmap' => 'خريطة المقررات',
			'action_plan.year_1' => 'السنة الأولى',
			'action_plan.year_2' => 'السنة الثانية',
			'action_plan.year_3' => 'السنة الثالثة',
			'action_plan.year_4' => 'السنة الرابعة',
			'action_plan.status.planned' => 'مخطط له',
			'action_plan.status.enrolled' => 'مسجل',
			'action_plan.status.passed' => 'ناجح',
			'action_plan.status.failed' => 'راسب',
			'action_plan.status.withdrawn' => 'منسحب',
			'action_plan.status.unknown' => 'الحالة غير متاحة',
			'courses.title' => 'مقرراتي',
			'courses.no_courses_available' => 'لا توجد مقررات متاحة حالياً.',
			'courses.enrolled' => 'المسجلة',
			'courses.available' => 'المتاحة',
			'courses.instructor' => 'المحاضر',
			'courses.schedule' => 'الموعد',
			'course_workspace.course_day' => 'يوم المقرر',
			'course_workspace.scheduled_session' => 'لقاء مجدول',
			'course_workspace.choose_session' => 'اختر لقاءً مجدولًا',
			'course_workspace.message_session_professor' => 'راسل أستاذ الجلسة',
			_ => null,
		} ?? switch (path) {
			'course_workspace.no_sessions' => 'لا توجد لقاءات مسندة إليك في هذا التاريخ.',
			'course_workspace.session_time_zone' => 'الأوقات حسب التوقيت المحلي للقاهرة.',
			'course_workspace.session_not_started' => 'يتاح تسجيل الحضور عند بدء اللقاء.',
			'course_workspace.overview' => 'نظرة عامة',
			'course_workspace.posts' => 'المنشورات والإعلانات',
			'course_workspace.materials' => 'المحتوى التعليمي',
			'course_workspace.assignments' => 'الواجبات',
			'course_workspace.attendance' => 'الحضور',
			'course_workspace.grades' => 'الدرجات',
			'course_workspace.schedule' => 'جدول المقرر',
			'course_workspace.exams' => 'اختبارات المقرر',
			'course_workspace.people' => 'الأشخاص',
			'course_workspace.groups' => 'المجموعات والشعب',
			'course_workspace.not_available' => 'هذا القسم من المقرر غير متاح في الإصدار الحالي.',
			'course_workspace.access_denied' => 'المقرر غير متاح أو ليس لديك صلاحية الوصول إليه.',
			'course_workspace.no_announcements' => 'لا توجد إعلانات لهذا المقرر بعد.',
			'course_workspace.no_materials' => 'لا توجد مواد لهذا المقرر بعد.',
			'course_workspace.no_schedule' => 'لا توجد محاضرات مجدولة لهذا المقرر في الفصل الحالي.',
			'course_workspace.no_exams' => 'لا توجد اختبارات مجدولة لهذا المقرر في الفصل الحالي.',
			'course_workspace.upload_material' => 'رفع مادة',
			'course_workspace.draft_folders' => 'مجلدات المسودات',
			'course_workspace.new_folder' => 'مجلد جديد',
			'course_workspace.material_audience' => 'الجمهور',
			'course_workspace.material_audience_course' => 'جميع الطلاب المسجلين',
			'course_workspace.material_choose_section' => 'اختر شعبة',
			'course_workspace.material_choose_group' => 'اختر مجموعة',
			'course_workspace.material_choose_student' => 'اختر طالبًا',
			'course_workspace.material_recipient_search' => 'ابحث عن المستفيدين المؤهلين',
			'course_workspace.material_clear_recipient' => 'مسح اختيار المستلم',
			'course_workspace.material_selected_recipients' => ({required Object count}) => 'المستلمون المحددون (${count})',
			'course_workspace.material_no_matching_recipients' => 'لم يتم العثور على مستفيدين مؤهلين',
			'course_workspace.material_inherited_audience' => 'يرث هذا المجلد جمهور المجلد الأصل.',
			'course_workspace.material_restore_file' => 'استعادة الملف',
			'course_workspace.material_replace_file' => 'استبدال الملف',
			'course_workspace.material_version_history' => 'سجل الإصدارات',
			'course_workspace.material_file_details' => 'تفاصيل الملف',
			'course_workspace.material_file_available' => 'متاح منذ',
			'course_workspace.material_file_modified' => 'آخر تعديل',
			'course_workspace.material_file_scope_section' => 'الشعبة الدراسية',
			'course_workspace.material_file_scope_group' => 'مجموعة التسجيل',
			'course_workspace.material_file_scope_student' => 'الطلاب المحددون',
			'course_workspace.material_file_scope_private' => 'خاص بمن رفع الملف',
			'course_workspace.material_no_previous_versions' => 'لا توجد إصدارات سابقة لهذا الملف.',
			'course_workspace.material_replace_help' => 'اختر ملفًا بالتنسيق نفسه. ينتقل الإصدار السابق إلى الأرشيف بعد التحقق.',
			'course_workspace.material_replace_same_format' => 'اختر ملفًا بديلًا بالتنسيق نفسه.',
			'course_workspace.material_replace_video_pending' => 'استأنف نقل الفيديو الآخر في هذا المجلد أو ألغِه قبل اختيار بديل.',
			'course_workspace.material_restore_folder' => 'استعادة المجلد',
			'course_workspace.material_delete_notice' => 'حذف هذا الملف من مواد المقرر والأرشيف؟',
			'course_workspace.material_assign_audience' => 'تعيين الجمهور',
			'course_workspace.material_find_folders' => 'البحث في مجلدات المواد',
			'course_workspace.material_show_folder_grid' => 'عرض المجلدات في شبكة',
			'course_workspace.material_show_folder_list' => 'عرض المجلدات في قائمة',
			'course_workspace.material_find_content' => 'البحث في الملفات والمجلدات',
			'course_workspace.material_sort' => 'ترتيب المواد',
			'course_workspace.material_filter' => 'التصفية حسب نوع الملف',
			'course_workspace.material_filter_all' => 'كل أنواع الملفات',
			'course_workspace.material_filter_image' => 'الصور',
			'course_workspace.material_filter_video' => 'الفيديوهات',
			'course_workspace.material_filter_document' => 'المستندات',
			'course_workspace.material_search_empty' => 'لا توجد مواد مطابقة',
			'course_workspace.material_legacy_audience_note' => 'اختر من يمكنه قراءة الملفات المعتمدة في هذا المجلد ومجلداته الفرعية. يبقى المجلد خاصًا حتى تعيين الجمهور.',
			'course_workspace.folder_name' => 'اسم المجلد',
			'course_workspace.no_draft_folders' => 'لا توجد مجلدات مسودات هنا.',
			'course_workspace.draft_files' => 'ملفات المسودة',
			'course_workspace.no_draft_files' => 'لا توجد ملفات في هذا المجلد.',
			'course_workspace.rename_draft' => 'إعادة تسمية',
			'course_workspace.draft_move' => 'نقل',
			'course_workspace.draft_move_destination' => 'اختر الوجهة',
			'course_workspace.draft_move_here' => 'نقل إلى هنا',
			'course_workspace.draft_copy' => 'نسخ',
			'course_workspace.draft_copy_here' => 'نسخ إلى هنا',
			'course_workspace.draft_copy_folder' => 'نسخ المجلد',
			'course_workspace.draft_archive' => 'الأرشيف',
			'course_workspace.draft_select_items' => 'تحديد العناصر',
			'course_workspace.draft_cancel_selection' => 'إلغاء التحديد',
			'course_workspace.draft_show_archive' => 'عرض الأرشيف',
			'course_workspace.draft_show_active' => 'عرض العناصر النشطة',
			'course_workspace.draft_archive_selected' => 'أرشفة المحدد',
			'course_workspace.draft_restore_selected' => 'استعادة المحدد',
			'course_workspace.draft_archive_empty' => 'لا توجد عناصر مؤرشفة هنا.',
			'course_workspace.draft_folder_copy_into_source' => 'اختر وجهة خارج هذا المجلد.',
			'course_workspace.draft_folder_copy_limit' => 'يمكن نسخ 200 مجلد و1,000 ملف في المرة الواحدة. اختر مجلدًا أصغر.',
			'course_workspace.draft_move_cycle' => 'لا يمكن نقل مجلد إلى نفسه أو إلى أحد مجلداته الفرعية.',
			'course_workspace.upload_draft_video' => 'رفع مسودة فيديو',
			'course_workspace.choose_draft_video' => 'اختر فيديو بصيغة MP4',
			'course_workspace.draft_video_size_error' => 'اختر فيديو لا يزيد حجمه عن 50 ميبيبايت.',
			'course_workspace.draft_video_format_error' => 'اختر فيديو MP4 سليمًا بترميز H.264.',
			'course_workspace.draft_video_discard' => 'إلغاء الرفع نهائيًا',
			'course_workspace.draft_video_discard_confirm' => 'هل تريد إلغاء رفع الفيديو المعلّق نهائيًا؟',
			'course_workspace.draft_video_pause' => 'إيقاف الرفع مؤقتًا',
			'course_workspace.draft_video_resume' => 'استئناف الرفع',
			'course_workspace.draft_video_reselect' => 'اختر ملف MP4 الأصلي مرة أخرى',
			'course_workspace.draft_video_source_changed' => 'يختلف هذا الملف عن الفيديو الأصلي. اختر الملف الأصلي لاستئناف الرفع.',
			'course_workspace.draft_video_verifying' => 'جارٍ التحقق من الفيديو…',
			'course_workspace.draft_search_files' => 'ابحث في ملفات المسودة',
			'course_workspace.draft_close_search' => 'إغلاق البحث والترتيب',
			'course_workspace.draft_clear_search' => 'مسح البحث',
			'course_workspace.draft_sort_files' => 'ترتيب عناصر المسودة',
			'course_workspace.draft_sort_recent' => 'الأحدث',
			'course_workspace.draft_sort_title' => 'العنوان',
			'course_workspace.draft_search_empty' => 'لا توجد ملفات مسودة مطابقة',
			'course_workspace.draft_sort_type' => 'نوع الملف',
			'course_workspace.draft_sort_size' => 'حجم الملف',
			'course_workspace.draft_sort_modified' => 'تاريخ التعديل',
			'course_workspace.draft_sort_created' => 'تاريخ الإنشاء',
			'course_workspace.draft_folder_search_empty' => 'لا توجد مجلدات مسودة مطابقة',
			'course_workspace.draft_search_folders' => 'ابحث في مجلدات المسودة',
			'course_workspace.upload_draft_pdf' => 'رفع PDF للمسودة',
			'course_workspace.upload_draft_text' => 'رفع مستند نصي',
			'course_workspace.choose_draft_text' => 'اختر ملف TXT أو CSV أو Markdown',
			'course_workspace.material_batch_upload' => 'رفع عدة ملفات',
			'course_workspace.material_batch_choose' => 'اختيار صور وملفات PDF ومستندات نصية',
			'course_workspace.material_batch_unsupported' => 'نوع الملف غير مدعوم للرفع الجماعي.',
			'course_workspace.material_batch_uploaded' => 'تم الرفع',
			'course_workspace.material_batch_queued' => 'في قائمة الانتظار',
			'course_workspace.material_batch_stop' => 'التوقف بعد الملف الحالي',
			'course_workspace.material_batch_continue' => 'متابعة الملفات المتبقية',
			'course_workspace.draft_text_format_error' => 'اختر مستند TXT أو CSV أو Markdown صالحًا بترميز UTF-8.',
			'course_workspace.draft_text_size_error' => 'يجب ألا يزيد حجم المستند النصي عن 512 كيلوبايت.',
			'course_workspace.preview_draft_text' => 'معاينة المستند النصي',
			'course_workspace.draft_text_preview_truncated' => 'تُعرض بداية المستند. نزّله لقراءة الباقي.',
			'course_workspace.draft_text_preview_empty' => 'لا تحتوي هذه المعاينة على نص مرئي.',
			'course_workspace.choose_draft_pdf' => 'اختر مستند PDF',
			'course_workspace.draft_pdf_size_error' => 'اختر مستند PDF غير فارغ بحجم لا يتجاوز 5 ميغابايت.',
			'course_workspace.draft_pdf_format_error' => 'اختر مستند PDF صالحًا.',
			'course_workspace.upload_draft_image' => 'رفع صورة للمسودة',
			'course_workspace.choose_draft_image' => 'اختر PNG أو JPEG أو WebP ثابتة',
			'course_workspace.draft_image_size_error' => 'اختر صورة غير فارغة بحجم لا يتجاوز 5 ميغابايت.',
			'course_workspace.draft_image_format_error' => 'اختر صورة PNG أو JPEG أو WebP ثابتة صالحة.',
			'course_workspace.folder_save_failed' => 'تعذر إنشاء المجلد. تحقق من الاسم وحاول مجددًا.',
			'course_workspace.legacy_scope_notice' => 'تستخدم شاشات الإدارة الحالية نطاق ملفك التدريسي ولا تصفي السجلات حسب هذا المقرر بعد.',
			'course_workspace.course_enrollment_count' => ({required Object count}) => 'الطلاب المسجلون في هذا المقرر (${count})',
			'course_workspace.registered_section' => 'المجموعة والشعبة المسجل بهما',
			'course_workspace.exam_midterm' => 'اختبار منتصف الفصل',
			'course_workspace.exam_final' => 'الاختبار النهائي',
			'course_workspace.exam_quiz' => 'اختبار قصير',
			'course_workspace.exam_makeup' => 'اختبار تعويضي',
			'course_workspace.exam_unknown' => 'اختبار',
			'course_workspace.no_courses' => 'لا توجد مقررات متاحة لحسابك حالياً.',
			'course_workspace.s2_grades.intro' => 'إدخال الدرجات لأعضاء هيئة التدريس لهذا المقرر والفصل. ستظل نتائج الطلاب غير متاحة حتى مرحلة لاحقة من S2.',
			'course_workspace.s2_grades.not_configured' => 'لم يتم إعداد سياق درجات لهذا المقرر في الفصل الحالي.',
			'course_workspace.s2_grades.permission_denied' => 'ليست لديك صلاحية الوصول إلى سياق الدرجات هذا.',
			'course_workspace.s2_grades.load_error' => 'تعذر تحميل الدرجات. حاول مرة أخرى.',
			'course_workspace.s2_grades.draft' => 'مسودة',
			'course_workspace.s2_grades.submitted' => 'تم الإرسال — التعديل مقفل',
			'course_workspace.s2_grades.returned' => 'معاد للمراجعة — يمكن التعديل',
			'course_workspace.s2_grades.published' => 'منشور — التعديل مقفل',
			'course_workspace.s2_grades.structure' => 'هيكل الدرجات',
			'course_workspace.s2_grades.component' => 'المكوّن',
			'course_workspace.s2_grades.maximum' => 'الدرجة القصوى',
			'course_workspace.s2_grades.kind' => 'نوع المكوّن',
			'course_workspace.s2_grades.standard' => 'عادي',
			'course_workspace.s2_grades.final_exam' => 'اختبار نهائي',
			'course_workspace.s2_grades.add_component' => 'إضافة مكوّن',
			'course_workspace.s2_grades.update_component' => 'حفظ المكوّن',
			'course_workspace.s2_grades.delete_component' => 'حذف المكوّن',
			'course_workspace.s2_grades.component_en' => 'اسم المكوّن (بالإنجليزية)',
			'course_workspace.s2_grades.component_ar' => 'اسم المكوّن (بالعربية)',
			'course_workspace.s2_grades.component_key' => 'معرّف المكوّن',
			'course_workspace.s2_grades.order' => 'ترتيب العرض',
			'course_workspace.s2_grades.total' => 'مجموع الهيكل',
			'course_workspace.s2_grades.student_marks' => 'درجات الطلاب',
			'course_workspace.s2_grades.not_entered' => 'غير مدخلة',
			'course_workspace.s2_grades.absent' => 'غياب عن الاختبار النهائي',
			'course_workspace.s2_grades.clear_absence' => 'إلغاء الغياب',
			'course_workspace.s2_grades.save_marks' => 'حفظ الدرجات',
			'course_workspace.s2_grades.submit' => 'إرسال للمراجعة الأكاديمية',
			'course_workspace.s2_grades.resubmit' => 'إعادة الإرسال للمراجعة الأكاديمية',
			'course_workspace.s2_grades.submit_confirm' => 'هل تريد إرسال جميع درجات هذا المقرر والفصل الدراسي؟ سيُقفل تعديل الدرجات بعد الإرسال.',
			'course_workspace.s2_grades.cancel' => 'إلغاء',
			'course_workspace.s2_grades.confirm' => 'تأكيد الإرسال',
			'course_workspace.s2_grades.incomplete' => 'غير مكتمل — يلزم إدخال درجة لكل مكوّن أو تسجيل غياب مصرح به عن النهائي.',
			'course_workspace.s2_grades.ready' => 'مكتمل',
			'course_workspace.s2_grades.invalid' => 'غير صالح',
			'course_workspace.s2_grades.no_students' => 'لا توجد محاولات طلاب معتمدة لهذا المقرر والفصل.',
			'course_workspace.s2_grades.student' => 'الطالب',
			'course_workspace.s2_grades.marks_saved' => 'تم حفظ الدرجات على الخادم.',
			'course_workspace.s2_grades.structure_saved' => 'تم حفظ هيكل الدرجات.',
			'course_workspace.s2_grades.submitted_ok' => 'تم إرسال الدرجات وأصبح التعديل مقفلاً.',
			'course_workspace.s2_grades.invalid_precision' => 'يسمح بخانتين عشريتين كحد أقصى.',
			'course_workspace.s2_grades.invalid_number' => 'أدخل درجة غير سالبة ضمن الحد الأقصى للمكوّن.',
			'course_workspace.s2_grades.server_error' => 'تعذر الحفظ. تحقق من الصلاحية والقيم ثم أعد التحميل.',
			'course_workspace.s2_grades.reload' => 'إعادة التحميل',
			'course_workspace.s2_grades.preview' => 'معاينة الخادم',
			'course_workspace.s2_grades.status' => 'حالة التحقق',
			'course_workspace.s2_grades.gpa_preview_notice' => 'هذه معاينة تدريسية لمسودة وليست نتيجة منشورة للطالب.',
			'course_workspace.s2_grades.locked' => 'سياق الدرجات للقراءة فقط.',
			'course_workspace.s2_grades.no_context' => 'لم يتم إعداد الدرجات لهذا المقرر والفصل بعد.',
			'course_workspace.s2_grades.select_student' => 'اختر طالباً',
			'course_workspace.s2_grades.student_total' => 'المجموع العددي',
			'course_workspace.s2_grades.abs_status' => 'تم تسجيل الغياب عن النهائي',
			'course_workspace.s2_grades.future_student' => 'ستتوفر درجات الطالب المنشورة في مرحلة لاحقة من S2.',
			'course_workspace.s2_grades.manage_structure' => 'تعديل الهيكل',
			'course_workspace.s2_grades.enter_marks' => 'إدخال الدرجات',
			'course_workspace.s2_grades.save' => 'حفظ',
			'course_workspace.s2_grades.edit' => 'تعديل',
			'course_workspace.s2_grades.remove' => 'إزالة',
			'course_workspace.s2_grades.not_classified' => 'يتطلب تصنيف هذه الدرجة قراراً في مرحلة لاحقة من S2.',
			'course_workspace.s2_grades.batch_too_large' => 'احفظ 500 درجة معدلة كحد أقصى في كل مرة.',
			'course_workspace.s2_grades.manage_ta_access' => 'إدارة صلاحيات المعيدين',
			'course_workspace.s2_grades.no_assigned_tas' => 'لا يوجد معيدون مكلفون بهذا المقرر والفصل.',
			'course_workspace.s2_grades.ta_access_saved' => 'تم تحديث صلاحيات المعيد للمكوّن.',
			'course_workspace.open_material' => 'فتح الملف',
			'course_workspace.preview_image' => 'معاينة الصورة',
			'course_workspace.preview_pdf' => 'معاينة ملف PDF',
			'course_workspace.pdf_preview_error' => 'تعذّر فتح ملف PDF.',
			'course_workspace.pdf_go_to_page' => 'الانتقال إلى صفحة',
			'course_workspace.pdf_search' => 'البحث في ملف PDF',
			'course_workspace.pdf_page_count' => ({required Object current, required Object total}) => 'صفحة ${current} من ${total}',
			'course_workspace.pdf_zoom_in' => 'تكبير',
			'course_workspace.pdf_zoom_out' => 'تصغير',
			'course_workspace.pdf_fit_page' => 'ملاءمة الصفحة',
			'course_workspace.pdf_fit_width' => 'ملاءمة العرض',
			'course_workspace.pdf_no_match' => 'لا توجد نتائج مطابقة في ملف PDF.',
			'course_workspace.pdf_invalid_input' => 'أدخل قيمة صالحة.',
			'course_workspace.preview_video' => 'معاينة الفيديو',
			'course_workspace.video_volume' => 'مستوى صوت الفيديو',
			'course_workspace.video_exit_fullscreen' => 'الخروج من ملء الشاشة',
			'course_workspace.download_material' => 'تنزيل الملف',
			'course_workspace.file_action_failed' => 'تعذر فتح الملف أو تنزيله. حاول مجددًا.',
			'schedule.title' => 'جدول المحاضرات',
			'schedule.daily_title' => 'الجدول اليومي',
			'schedule.no_lectures' => 'لا توجد محاضرات اليوم',
			'schedule.full_week' => 'الأسبوع كاملًا',
			'schedule.day_cards' => 'بطاقات الأيام',
			'schedule.empty_day' => 'لا توجد محاضرات أو سكاشن',
			'schedule.time' => 'الوقت',
			'schedule.room' => 'القاعة',
			'schedule.monday' => 'الاثنين',
			'schedule.tuesday' => 'الثلاثاء',
			'schedule.wednesday' => 'الأربعاء',
			'schedule.thursday' => 'الخميس',
			'schedule.friday' => 'الجمعة',
			'schedule.saturday' => 'السبت',
			'schedule.sunday' => 'الأحد',
			'schedule.instructor' => 'المحاضر',
			'schedule.doctor' => 'د.',
			'schedule.supervision' => 'إشراف',
			'schedule.type_lecture' => 'محاضرة',
			'schedule.type_section' => 'سكشن',
			'schedule.status_active' => 'قادمة',
			'schedule.status_started' => 'بدأت',
			'schedule.status_cancelled' => 'ملغاة',
			'schedule.status_online' => 'أونلاين',
			'schedule.status_substitute' => 'دكتور بديل',
			'schedule.morning' => 'صباحي',
			'schedule.afternoon' => 'مسائي',
			'schedule.evening' => 'ليلي',
			'schedule.all_periods' => 'كل الفترات',
			'schedule.floor' => 'الدور',
			'schedule.direction' => 'الاتجاه',
			'schedule.east' => 'شرق',
			'schedule.west' => 'غرب',
			'schedule.south' => 'جنوب',
			'schedule.north' => 'شمال',
			'schedule.service_unavailable' => 'خدمة الجدول تحتاج إلى تحديث. تواصل مع دعم الجامعة إذا استمرت المشكلة بعد إعادة المحاولة.',
			'schedule.upcoming_exam' => 'الامتحان القادم',
			'exam_schedule.title' => 'جدول الامتحانات',
			'exam_schedule.date' => 'التاريخ',
			'exam_schedule.duration' => 'المدة',
			'exam_schedule.seat' => 'رقم الجلوس',
			'attendance.title' => 'إحصائيات الحضور',
			'attendance.page_scope' => 'إحصاءات هذه الصفحة',
			'attendance.present' => 'حاضر',
			'attendance.absent' => 'غائب',
			'attendance.late' => 'متأخر',
			'attendance.ratio' => 'نسبة الحضور',
			'attendance.subjects.ai' => 'الذكاء الاصطناعي',
			'attendance.subjects.machine_learning' => 'تعلم الآلة',
			'attendance.subjects.ethics' => 'أخلاقيات المهنة',
			'attendance.subjects.calculus' => 'تفاضل متقدم',
			'attendance.excused' => 'بعذر',
			'attendance.unknown' => 'غير متاح',
			'registration.title' => 'التسجيل الأكاديمي',
			'registration.submit' => 'إرسال طلب التسجيل',
			'registration.enrolled_credits' => 'الساعات المسجلة',
			'registration.step1_title' => 'الخطوة ١: اختر المجموعة الرئيسية',
			'registration.step1_subtitle' => 'اختر المجموعة التي ترغب بالتسجيل فيها لهذا الفصل الدراسي.',
			'registration.group_label' => ({required Object group}) => 'المجموعة ${group}',
			'registration.main_cohort' => 'تسجيل المجموعة الرئيسية',
			'registration.step2_title' => 'الخطوة ٢: اختر القسم الفرعي (السكشن)',
			'registration.step2_subtitle' => ({required Object group}) => 'المجموعة المختارة: ${group}. الآن اختر السكشن العملي والتطبيقي.',
			'registration.section_label' => ({required Object section}) => 'سكشن ${section}',
			'registration.labs_sessions' => 'المعامل والدروس العملية',
			'registration.step3_title' => 'الخطوة ٣: تأكيد التسجيل',
			'registration.review' => 'مراجعة خياراتك',
			'registration.semester' => 'الفصل',
			'registration.group' => 'المجموعة',
			'registration.section' => 'السكشن',
			'registration.auto_registered' => 'المقررات التي سيتم تسجيلها تلقائياً:',
			'registration.credits_count' => ({required Object credits}) => '${credits} ساعات',
			'registration.confirm_final' => 'تأكيد التسجيل النهائي',
			'registration.already_registered_title' => 'مسجل بالفعل!',
			'registration.success_message' => ({required Object group, required Object section}) => 'لقد قمت بالتسجيل المسبق بنجاح في هذا الفصل.\nالمجموعة: ${group} | السكشن: ${section}',
			'registration.back_home' => 'العودة للرئيسية',
			'registration.registration_success' => 'تم التسجيل بنجاح!',
			'registration.error_loading' => ({required Object error}) => 'خطأ: ${error}\n\nاضغط لإعادة المحاولة',
			'payment.title' => 'الدفع الإلكتروني',
			'payment.outstanding' => 'المبلغ المستحق',
			'payment.pay_now' => 'سداد الآن',
			'payment.methods' => 'طرق الدفع',
			'payment.university_guaranteed' => 'طرق الدفع بضمان الجامعة',
			'payment.credit_debit' => 'بطاقة ائتمان / خصم مباشر',
			'payment.fawry' => 'فوري / دفع إلكتروني',
			'payment.bank_transfer' => 'تحويل بنكي',
			'payment.currency' => ({required Object amount}) => '${amount} ج.م',
			'invoices.title' => 'الفواتير والمالية',
			'invoices.history' => 'سجل الدفع',
			'invoices.unpaid' => 'غير مدفوع',
			'invoices.paid' => 'تم الدفع',
			'invoices.id' => 'رقم الفاتورة',
			'invoices.date' => 'التاريخ',
			'invoices.amount' => 'المبلغ',
			'invoices.status' => 'الحالة',
			'notifications.title' => 'الإشعارات',
			'notifications.empty' => 'لا توجد إشعارات جديدة',
			'support.title' => 'الدعم والمساعدة',
			'support.contact_us' => 'اتصل بنا',
			'security.title' => 'الأمان',
			'security.biometrics' => 'البصمة',
			'security.sessions' => 'الجلسات النشطة',
			'tutorials.title' => 'التعليمات والدروس',
			'forums.title' => 'المنتديات',
			'forums.no_forums' => 'لا توجد منتديات متاحة.',
			'staff_ratings.experience_prompt' => ({required Object name}) => 'كيف كانت تجربتك مع ${name}؟',
			'staff_ratings.general_performance' => 'الأداء العام',
			'staff_ratings.general_performance_help' => 'أسلوب التدريس والتواصل والتوافر.',
			'staff_ratings.curriculum_quality' => 'جودة المنهج',
			'staff_ratings.curriculum_quality_help' => 'تحديث المواد ومدى ملاءمتها وتنظيمها.',
			'staff_ratings.optional_comments' => 'تعليقات اختيارية',
			'staff_ratings.comment_hint' => 'شارك تفاصيل إضافية...',
			'staff_ratings.rating_value' => ({required Object rating}) => '${rating} من 5',
			'professor.welcome_back_name' => ({required Object name}) => 'مرحباً بعودتك، ${name}',
			'professor.active_tas_count' => ({required Object count}) => '${count} معيد حالي',
			'professor.total_students_count' => ({required Object count}) => '${count} إجمالي الطلاب',
			'professor.uploaded_files_count' => ({required Object count}) => '${count} ملف مرفوع',
			'professor.weekly_slots_count' => ({required Object count}) => '${count} مواعيد أسبوعية',
			'professor.announcement_to' => ({required Object count}) => 'إرسال إعلان لـ ${count}',
			'professor.preparing_announcement' => 'جاري تجهيز الإعلان...',
			'professor.no_groups' => 'لا توجد مجموعات',
			'professor.select_all' => 'تحديد الكل',
			'professor.deselect_all' => 'إلغاء التحديد',
			'professor.selected_count' => ({required Object count}) => '${count} محدد',
			'professor.action_clicked' => ({required Object action}) => 'تم النقر: ${action}',
			'professor.activating' => ({required Object target}) => 'تفعيل: ${target}',
			'professor.add_new_ta' => 'إضافة معيد جديد',
			'professor.no_available_tas' => 'لا يوجد معيدون متاحون',
			'professor.no_active_tas' => 'لا يوجد معيدون حالياً',
			'professor.added' => ({required Object name}) => 'تم إضافة: ${name}',
			'professor.removed' => ({required Object name}) => 'تم إزالة: ${name}',
			'professor.add' => 'إضافة',
			'professor.urgent' => 'عاجل',
			'professor.upload' => 'رفع',
			'professor.message' => 'مراسلة',
			'professor.downloading' => 'جاري التحميل...',
			'professor.walk_in' => 'بدون موعد',
			'professor.joined' => ({required Object name}) => 'تم الانضمام: ${name}',
			'professor.join' => 'انضمام',
			'professor.stats.groups' => 'المجموعات',
			'professor.stats.students' => 'إجمالي الطلاب',
			'professor.stats.tas' => 'المعيدين',
			'professor.stats.rating' => 'التقييم',
			'professor.stats.shared_files' => 'الملفات المشتركة',
			'professor.stats.office_hours' => 'الساعات المكتبية',
			'professor.quick_actions.urgent' => 'عاجل',
			'professor.quick_actions.upload' => 'رفع',
			'professor.quick_actions.message' => 'مراسلة',
			'professor.quick_actions.action_clicked' => 'تم النقر',
			'professor.profile.urgent_announcements' => 'التنبيهات العاجلة',
			'professor.profile.teaching_assistants' => 'المعيدين',
			'professor.profile.shared_resources' => 'المصادر المشتركة',
			'professor.profile.office_hours' => 'الساعات المكتبية',
			'roles.categories.academic_leadership' => 'القيادة الأكاديمية',
			'roles.categories.teaching_staff' => 'الكادر التعليمي',
			'roles.categories.student_affairs' => 'الخدمات الطلابية',
			'roles.categories.student_roles' => 'رتب الطلاب',
			'roles.categories.facilities_security' => 'المرافق والأمن',
			'roles.categories.external_roles' => 'الخبراء الخارجيين',
			'roles.names.rector' => 'مدير الجامعة',
			'roles.names.dean' => 'عميد الكلية',
			'roles.names.department_head' => 'رئيس القسم',
			'roles.names.academic_coordinator' => 'المنسق الأكاديمي',
			'roles.names.professor' => 'عضو هيئة تدريس',
			'roles.names.lecturer' => 'محاضر',
			'roles.names.teaching_assistant' => 'معيد / مساعد باحث',
			'roles.names.registrar_officer' => 'مشرف القبول والتسجيل',
			'roles.names.academic_advisor' => 'المرشد الأكاديمي',
			'roles.names.librarian' => 'أمين المكتبة',
			'roles.names.freshman' => 'طالب مستجد',
			'roles.names.regular_student' => 'طالب منتظم',
			'roles.names.student' => 'طالب',
			'roles.names.class_representative' => 'رئيس الدفعة',
			'roles.names.alumni' => 'خريج',
			'roles.names.dorm_supervisor' => 'مشرف السكن',
			'roles.names.security_officer' => 'مسؤول الأمن',
			'roles.names.guest' => 'زائر',
			'roles.names.parent' => 'ولي الأمر',
			'roles.names.recruiter' => 'جهة توظيف',
			'roles.names.assistant_hod' => 'مساعد رئيس القسم',
			'roles.descriptions.rector' => 'مدير الجامعة مع إشراف أكاديمي كامل',
			'roles.descriptions.dean' => 'رئيس كلية أو مجمع أكاديمي',
			'roles.descriptions.department_head' => 'رئيس قسم أكاديمي',
			'roles.descriptions.academic_coordinator' => 'تنسيق البرامج الأكاديمية والجداول',
			'roles.descriptions.professor' => 'عضو هيئة تدريس يقوم بالتدريس وإدارة المقررات',
			'roles.descriptions.lecturer' => 'يقوم بالتدريس بدون صلاحيات الأستاذ الكاملة',
			'roles.descriptions.teaching_assistant' => 'يساعد الأساتذة في التصحيح والمعامل والتمارين',
			'roles.descriptions.registrar_officer' => 'إدارة قبول وتسجيل الطلاب',
			'roles.descriptions.academic_advisor' => 'يرشد الطلاب خلال التخطيط الأكاديمي',
			'roles.descriptions.librarian' => 'إدارة الموارد والمواد المكتبية',
			'roles.descriptions.freshman' => 'طالب في السنة الأولى مع صلاحيات محدودة',
			'roles.descriptions.regular_student' => 'طالب منتظم مع جميع الصلاحيات الأكاديمية المعتادة',
			'roles.descriptions.student' => 'طالب عام',
			'roles.descriptions.class_representative' => 'قائد طلابي يمثل مجموعته الدراسية',
			'roles.descriptions.alumni' => 'طالب خريج مع صلاحيات محدودة',
			'roles.descriptions.dorm_supervisor' => 'إدارة عمليات السكن الطلابي',
			'roles.descriptions.security_officer' => 'أمن الحرم الجامعي والتحكم في الدخول',
			'roles.descriptions.guest' => 'زائر مؤقت مع صلاحيات محدودة',
			'roles.descriptions.parent' => 'يمكنه متابعة تقدم الطالب المرتبط ودرجاته',
			'roles.descriptions.recruiter' => 'جهة توظيف خارجية',
			'roles.descriptions.assistant_hod' => 'يساعد رئيس القسم الأكاديمي',
			'extracted.change_profile_photo' => 'تغيير الصورة الشخصية',
			'extracted.take_photo' => 'التقاط صورة',
			'extracted.choose_from_gallery' => 'اختيار من المعرض',
			'extracted.remove_photo' => 'حذف الصورة',
			'extracted.save' => 'حفظ',
			'extracted.user' => 'المستخدم',
			'extracted.personal_info' => 'المعلومات الشخصية',
			'extracted.full_name' => 'الاسم الكامل',
			'extracted.required' => 'مطلوب',
			'extracted.email' => 'البريد الإلكتروني',
			'extracted.phone_number' => 'رقم الجوال',
			'extracted.national_id' => 'رقم الهوية',
			'extracted.about_me' => 'نبذة شخصية',
			'extracted.write_something_about_yourself' => 'اكتب نبذة عن نفسك...',
			'extracted.account_info' => 'معلومات الحساب',
			'extracted.role' => 'الدور',
			'extracted.account_status' => 'حالة الحساب',
			'extracted.active' => 'نشط',
			'extracted.save_changes' => 'حفظ التغييرات',
			'extracted.account' => 'بيانات الحساب',
			'extracted.appearance' => 'المظهر',
			'extracted.notifications' => 'الإشعارات',
			'extracted.language_region' => 'اللغة والمنطقة',
			'extracted.support_feedback' => 'الدعم والتواصل',
			'extracted.about' => 'حول التطبيق',
			'extracted.edit_profile' => 'تعديل الملف الشخصي',
			'extracted.update_your_personal_info_and_photo' => 'تحديث معلوماتك وبياناتك الشخصية',
			'extracted.password_recovery' => 'استعادة كلمة المرور',
			'extracted.send_password_recovery_link_to_your_emai' => 'إرسال رابط استعادة كلمة المرور لبريدك الإلكتروني',
			'extracted.dark_mode' => 'الوضع المظلم',
			'extracted.toggle_between_dark_and_light_mode' => 'التبديل بين الوضع الداكن والفاتح',
			'extracted.ui_style' => 'نمط الواجهة',
			'extracted.current_glass_design' => 'الحالي: تصميم الزجاج',
			'extracted.current_classic_design' => 'الحالي: التصميم الكلاسيكي',
			'extracted.kSwitch' => 'تبديل',
			'extracted.battery_saver_mode' => 'وضع توفير البطارية',
			'extracted.disable_complex_visual_effects' => 'تعطيل التأثيرات البصرية لأداء أفضل',
			'extracted.app_notifications' => 'إشعارات التطبيق',
			'extracted.notifications_are_active' => 'الإشعارات مفعّلة',
			'extracted.notifications_are_off' => 'الإشعارات موقوفة',
			'extracted.notification_center' => 'مركز الإشعارات',
			'extracted.view_all_your_notifications' => 'عرض جميع الإشعارات والتنبيهات',
			'extracted.test_notification' => 'اختبار الإشعارات',
			'extracted.send_a_test_notification' => 'إرسال إشعار تجريبي',
			'extracted.test_notification_sent' => 'تم إرسال الإشعار بنجاح!',
			'extracted.app_language' => 'لغة التطبيق',
			'extracted.support_center' => 'مركز الدعم',
			'extracted.get_help_and_resolve_any_issues' => 'تواصل معنا لحل أي مشكلة',
			'extracted.send_feedback' => 'إرسال ملاحظة',
			'extracted.share_your_thoughts_to_help_improve_the_' => 'شاركنا رأيك لتحسين التطبيق',
			'extracted.rate_the_app' => 'تقييم التطبيق',
			'extracted.your_support_matters' => '⭐ دعمك يهمنا',
			'extracted.thank_you_for_your_support' => 'شكراً على دعمك! 🎉',
			'extracted.about_app' => 'حول التطبيق',
			'extracted.version_details_and_developer_info' => 'تفاصيل الإصدار والمطورين',
			'extracted.privacy_policy' => 'سياسة الخصوصية',
			'extracted.terms_and_rules_for_data_usage' => 'شروط وقواعد استخدام بياناتك',
			'extracted.log_out' => 'تسجيل الخروج',
			'extracted.how_can_we_help_you' => 'كيف يمكننا مساعدتك؟',
			'extracted.email_support' => 'البريد الإلكتروني',
			'extracted.call_hotline' => 'خط الدعم الساخن',
			'extracted.chat_with_us_on_whatsapp' => 'تواصل معنا عبر واتساب',
			'extracted.your_opinion_helps_us_improve' => 'رأيك يساعدنا على التطوير',
			'extracted.write_your_feedback_here' => 'اكتب ملاحظتك هنا...',
			'extracted.thank_you_feedback_submitted' => '✅ شكراً! تم إرسال ملاحظتك بنجاح',
			'extracted.submit_feedback' => 'إرسال الملاحظة',
			'extracted.departments' => 'أقسام',
			'extracted.students' => 'الطلاب',
			'extracted.est' => 'تأسيس',
			'extracted.add_department' => 'إضافة قسم جديد',
			'extracted.add_new_department' => 'إضافة قسم جديد',
			'extracted.department_name_en' => 'اسم القسم (إنجليزي)',
			'extracted.department_name_ar' => 'اسم القسم (عربي)',
			'extracted.department_code' => 'رمز القسم',
			'extracted.description' => 'الوصف',
			'extracted.cancel' => 'إلغاء',
			'extracted.add' => 'إضافة',
			'extracted.staff' => 'أعضاء',
			'extracted.building' => 'مبنى',
			'extracted.assistant_head' => 'مساعد رئيس القسم',
			'extracted.no_assistant_assigned' => 'لم يتم تعيين مساعد',
			'extracted.please_assign_an_assistant_head_for_the_' => 'يرجى تعيين مساعد لرئيس القسم',
			'extracted.add_staff' => 'إضافة عضو',
			'extracted.no_faculty_members_assigned' => 'لا يوجد أعضاء هيئة تدريس',
			'extracted.add_faculty' => 'إضافة عضو هيئة تدريس',
			'extracted.head' => 'رئيس',
			'extracted.asst' => 'مساعد',
			'extracted.remove' => 'إزالة',
			'extracted.add_faculty_member' => 'إضافة عضو هيئة تدريس',
			'extracted.confirm_removal' => 'تأكيد الإزالة',
			'extracted.remove_stafffullname_from_this_department' => ({required Object staff_fullName}) => 'هل تريد إزالة ${staff_fullName} من هذا القسم؟',
			'extracted.roles_management' => 'إدارة الرتب',
			_ => null,
		} ?? switch (path) {
			'extracted.merge_roles' => 'دمج رتبتين',
			'extracted.create_role' => 'إنشاء رتبة جديدة',
			'extracted.search_roles' => 'بحث عن رتبة...',
			'extracted.custom' => 'مخصصة',
			'extracted.no_results' => 'لا توجد نتائج',
			'extracted.no_roles' => 'لا توجد رتب',
			'extracted.no_custom_roles_yet' => 'لا توجد رتب مخصصة بعد',
			'extracted.create_a_new_role_or_merge_two_roles' => 'أنشئ رتبة جديدة أو ادمج رتبتين',
			'extracted.create' => 'إنشاء',
			'extracted.merge' => 'دمج',
			'extracted.could_not_load_custom_roles' => 'لا يمكن تحميل الرتب المخصصة',
			'extracted.make_sure_roles_table_exists_in_supabase' => 'تأكد من وجود جدول "roles" في Supabase',
			'extracted.create_new_role' => 'إنشاء رتبة جديدة',
			'extracted.name_english' => 'الاسم بالإنجليزية',
			'extracted.name_arabic' => 'الاسم بالعربية',
			'extracted.category' => 'القسم',
			'extracted.description_english' => 'الوصف بالإنجليزية',
			'extracted.description_arabic' => 'الوصف بالعربية',
			'extracted.permissions' => 'الصلاحيات',
			'extracted.role_created' => 'تم إنشاء الرتبة بنجاح',
			'extracted.merge_two_roles' => 'دمج رتبتين',
			'extracted.select_two_roles_to_combine_their_permis' => 'اختر رتبتين لدمجهما وإنشاء رتبة مدمجة جديدة',
			'extracted.first_role' => 'الرتبة الأولى',
			'extracted.second_role' => 'الرتبة الثانية',
			'extracted.merged_role_name_english' => 'اسم الرتبة المدمجة (إنجليزي)',
			'extracted.merged_role_name_arabic' => 'اسم الرتبة المدمجة (عربي)',
			'extracted.merged_permissions_preview' => 'معاينة الصلاحيات المدمجة',
			'extracted.roles_merged_successfully' => 'تم دمج الرتبتين بنجاح',
			'extracted.edit_role' => 'تعديل الرتبة',
			'extracted.role_updated' => 'تم تحديث الرتبة',
			'extracted.delete_role' => 'حذف الرتبة',
			'extracted.delete_role_rolenameen_this_cannot_be_undone' => ({required Object role_nameEn}) => 'هل تريد حذف "${role_nameEn}"؟ لا يمكن التراجع.',
			'extracted.delete' => 'حذف',
			'extracted.leadership' => 'القيادة الأكاديمية',
			'extracted.teaching' => 'الهيئة التدريسية',
			'extracted.student_affairs' => 'شؤون الطلاب',
			'extracted.facilities' => 'المرافق والأمن',
			'extracted.external' => 'خارجي',
			'extracted.permissions_1' => 'الصلاحيات:',
			'extracted.merged' => 'مدمجة',
			'extracted.user_details' => 'تفاصيل المستخدم',
			'extracted.quick_actions' => 'إجراءات سريعة',
			'extracted.verification' => 'التوثيق',
			'extracted.ban_management' => 'الحظر',
			'extracted.tags' => 'العلامات',
			'extracted.warning_level' => 'مستوى التحذير',
			'extracted.danger_zone' => 'منطقة الخطر',
			'extracted.verified' => 'موثق',
			'extracted.banned' => 'محظور',
			'extracted.deactivate' => 'تعطيل',
			'extracted.activate' => 'تفعيل',
			'extracted.unverify' => 'إلغاء التوثيق',
			'extracted.verify' => 'توثيق',
			'extracted.unban' => 'إلغاء الحظر',
			'extracted.ban' => 'حظر',
			'extracted.account_verified' => 'الحساب موثق',
			'extracted.not_verified' => 'الحساب غير موثق',
			'extracted.user_identity_has_been_verified' => 'تم التحقق من هوية المستخدم',
			'extracted.identity_not_yet_verified' => 'لم يتم التحقق بعد',
			'extracted.user_banned' => 'المستخدم محظور',
			'extracted.not_banned' => 'غير محظور',
			'extracted.user_cannot_access_the_system' => 'المستخدم لا يمكنه الوصول للنظام',
			'extracted.user_has_normal_access' => 'المستخدم يمكنه الوصول بشكل طبيعي',
			'extracted.no_tags_assigned' => 'لا توجد علامات',
			'extracted.add_tag' => 'إضافة علامة',
			'extracted.current_level' => 'المستوى الحالي',
			'extracted.created' => 'تاريخ الإنشاء',
			'extracted.last_login' => 'آخر تسجيل دخول',
			'extracted.nationality' => 'الجنسية',
			'extracted.soft_delete_deactivate' => 'تعطيل الحساب',
			'extracted.permanently_delete' => 'حذف نهائي',
			'extracted.verify_account' => 'توثيق الحساب',
			'extracted.remove_verification' => 'إلغاء التوثيق',
			'extracted.verify_userfullname' => ({required Object user_fullName}) => 'هل تريد توثيق حساب ${user_fullName}؟',
			'extracted.remove_verification_from_userfullname' => ({required Object user_fullName}) => 'هل تريد إلغاء توثيق حساب ${user_fullName}؟',
			'extracted.ban_user' => 'حظر المستخدم',
			'extracted.unban_user' => 'إلغاء الحظر',
			'extracted.ban_userfullname_they_will_lose_system_access' => ({required Object user_fullName}) => 'هل تريد حظر ${user_fullName}؟ لن يتمكن من الوصول للنظام.',
			'extracted.unban_userfullname' => ({required Object user_fullName}) => 'هل تريد إلغاء حظر ${user_fullName}؟',
			'extracted.warning_level_set_to_level' => ({required Object level}) => 'تم تحديث مستوى التحذير إلى ${level}',
			'extracted.tag_removed' => 'تم إزالة العلامة',
			'extracted.tag_name' => 'اسم العلامة',
			'extracted.permanent_delete' => 'حذف نهائي',
			'extracted.soft_delete' => 'تعطيل الحساب',
			'extracted.permanently_delete_userfullname_this_cannot_be_undone' => ({required Object user_fullName}) => 'هل أنت متأكد من حذف ${user_fullName} نهائياً؟ لا يمكن التراجع!',
			'extracted.deactivate_userfullname' => ({required Object user_fullName}) => 'هل تريد تعطيل حساب ${user_fullName}؟',
			'extracted.institution' => 'الكلية والقسم',
			'extracted.select_college' => 'اختر الكلية',
			'extracted.college_is_required' => 'الكلية مطلوبة',
			'extracted.select_department' => 'اختر القسم',
			'extracted.department_is_required' => 'القسم مطلوب',
			'extracted.out_of_max' => ({required Object max}) => 'من ${max}',
			'extracted.exceeding' => 'متفوق',
			'extracted.top_5' => 'أفضل 5%',
			'extracted.total' => 'المجموع',
			'extracted.grade' => 'التقدير',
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
			'extracted.announcements' => 'إعلانات',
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
			'extracted.about_college' => 'عن الكلية',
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
			'extracted.system_appearance' => 'النظام',
			'extracted.mark_all_as_read' => 'تحديد الكل كمقروءة',
			'extracted.read' => 'مقروء',
			'extracted.unread' => 'غير مقروء',
			'extracted.profile_saved_successfully' => 'تم حفظ الملف الشخصي بنجاح.',
			'extracted.profile_photo_updated' => 'تم تحديث الصورة الشخصية.',
			'extracted.remove_staff_fullname_from_this_departme' => ({required Object staff_fullName}) => 'هل تريد إزالة ${staff_fullName} من هذا القسم؟',
			'extracted.delete_role_nameen_this_cannot_be_undone' => ({required Object role_nameEn}) => 'هل تريد حذف "${role_nameEn}"؟ لا يمكن التراجع.',
			'extracted.unban_user_fullname' => ({required Object user_fullName}) => 'هل تريد إلغاء حظر ${user_fullName}؟',
			'extracted.verify_user_fullname' => ({required Object user_fullName}) => 'هل تريد توثيق حساب ${user_fullName}؟',
			'extracted.ban_user_fullname_they_will_lose_system_' => ({required Object user_fullName}) => 'هل تريد حظر ${user_fullName}؟ لن يتمكن من الوصول للنظام.',
			'extracted.remove_verification_from_user_fullname' => ({required Object user_fullName}) => 'هل تريد إلغاء توثيق حساب ${user_fullName}؟',
			'extracted.deactivate_user_fullname' => ({required Object user_fullName}) => 'هل تريد تعطيل حساب ${user_fullName}؟',
			'extracted.permanently_delete_user_fullname_this_ca' => ({required Object user_fullName}) => 'هل أنت متأكد من حذف ${user_fullName} نهائياً؟ لا يمكن التراجع!',
			'academic.university_requirements' => 'متطلبات الجامعة',
			'academic.academic_progress' => 'التقدم الأكاديمي',
			'academic.faculty_requirements' => 'متطلبات الكلية',
			'academic.major_requirements' => 'المتطلبات الرئيسية',
			'academic.electives' => 'الاختيارية',
			'academic.remaining' => 'متبقي',
			'academic.completed' => 'مكتمل',
			'academic.grades_title' => 'الدرجات',
			'academic.exam_schedule_title' => 'جدول الامتحانات',
			'academic.subject_results_title' => 'نتائج الموضوع',
			'academic.attendance_title' => 'حضور',
			'academic.schedule_title' => 'جدول',
			'academic.schedule_builder' => 'تحرير الجدول الدراسي',
			'academic.courses_title' => 'دوراتي',
			'academic.action_plan_title' => 'خطة عمل الدرجة',
			'academic.all_students' => 'جميع الطلاب',
			'academic.tas' => 'مساعدو التدريس',
			'academic.groups' => 'المجموعات',
			'academic.no_groups' => 'لا توجد مجموعات',
			'academic.chat' => 'محادثة',
			'academic.office_hours' => 'ساعات العمل',
			'academic.courses' => 'الدورات',
			'academic.active' => 'نشيط',
			'academic.upload_file' => 'تحميل الملف',
			'academic.inactive' => 'غير نشط',
			'academic.view_all' => 'عرض الكل',
			'academic.assignments' => 'المهام',
			'academic.add_ta' => 'أضف تا',
			'academic.section' => 'قسم',
			'academic.urgent_announcement' => 'إعلان عاجل',
			'academic.send_message' => 'أرسل رسالة',
			'academic.group_label' => 'مجموعة',
			'academic.remove_ta' => 'إزالة تا',
			'academic.manage_groups' => 'إدارة المجموعات',
			'academic.all' => 'الجميع',
			'academic.profile' => 'حساب تعريفي',
			'academic.manage_tas' => 'إدارة تكليفات المعيدين',
			'academic.semester_grades' => 'درجات الفصل الدراسي',
			'academic.grade_summary' => 'ملخص الصف',
			'academic.midterm' => 'منتصف المدة',
			'academic.credits' => 'الاعتمادات',
			'academic.total' => 'المجموع',
			'academic.year_1' => 'السنة 1',
			'academic.practical' => 'عملي',
			'academic.kFinal' => 'الامتحان النهائي',
			'academic.year_2' => 'السنة 2',
			'academic.enrolled' => 'مسجل',
			'academic.year_3' => 'السنة 3',
			'academic.available' => 'متاح',
			'academic.year_4' => 'السنة 4',
			'academic.time' => 'وقت',
			'academic.instructor' => 'مدرب',
			'academic.duration' => 'مدة',
			'academic.schedule_info' => 'جدول',
			'academic.exam_date' => 'تاريخ الامتحان',
			'academic.seat' => 'مقعد',
			'academic.feedback' => 'تعليق',
			'academic.absent' => 'غائب',
			'academic.loading' => 'تحميل...',
			'academic.room' => 'غرفة',
			'academic.ratio' => 'نسبة',
			'academic.search' => 'يبحث',
			'academic.no_data' => 'لا توجد بيانات متاحة',
			'academic.no_reviews_yet' => 'لا توجد مراجعات بعد',
			'academic.late' => 'متأخر',
			'academic.present' => 'حاضر',
			'academic.error' => 'خطأ',
			'academic.save' => 'يحفظ',
			'academic.cancel' => 'يلغي',
			'academic.retry' => 'أعد المحاولة',
			'academic.filter' => 'فلتر',
			'academic.back' => 'خلف',
			'academic.confirm' => 'يتأكد',
			'academic.delete' => 'يمسح',
			'academic.edit' => 'يحرر',
			'academic.send' => 'يرسل',
			'academic.remove' => 'يزيل',
			'academic.add' => 'يضيف',
			'academic.close' => 'يغلق',
			'academic.academic_journey' => 'رحلة أكاديمية',
			'academic.academic_results' => 'النتائج الأكاديمية',
			'academic.across_all_groups' => 'عبر جميع المجموعات',
			'academic.academic_standing_excellent' => 'ممتاز',
			'academic.add_to_calendar' => 'أضف إلى التقويم',
			'academic.add_new_ta' => 'إضافة تا جديد',
			'academic.advanced_learning' => 'التعلم المتقدم',
			'academic.added_successfully' => 'تمت الإضافة بنجاح',
			'academic.advanced_mathematics' => 'الرياضيات المتقدمة',
			'academic.advisor_assignment' => 'تعيين مستشار',
			'academic.action_plan' => 'خطة عمل الدرجة',
			'academic.algorithms' => 'الخوارزميات',
			'academic.gpa' => 'المعدل التراكمي',
			'academic.are_you_sure_you_want_to_remov' => 'هل أنت متأكد أنك تريد إزالة TA هذا؟',
			'academic.artificial_intelligence' => 'الذكاء الاصطناعي',
			'academic.calculus_i' => 'حساب التفاضل والتكامل أنا',
			'academic.clicked' => 'تم النقر عليه',
			'academic.code_review' => 'مراجعة الكود',
			'academic.completed_1' => 'مكتمل',
			'academic.completion_rate' => 'معدل الإنجاز',
			'academic.computer_programming' => 'برمجة الكمبيوتر',
			'academic.course_management' => 'إدارة الدورة',
			'academic.confirm_removal' => 'تأكيد الإزالة',
			'academic.coursework' => 'الدورات الدراسية',
			'academic.credits_1' => 'الاعتمادات',
			'academic.cs405_machine_learning' => 'التعلم الآلي CS405',
			'academic.cs402_artificial_intelligence' => 'الذكاء الاصطناعي CS402',
			'academic.cs410_computer_vision' => 'رؤية الكمبيوتر CS410',
			'academic.database_systems' => 'أنظمة قواعد البيانات',
			'academic.data_structures' => 'هياكل البيانات',
			'academic.d_mmmm' => 'د ط ط ط ط',
			'academic.cumulative_gpa' => 'المعدل التراكمي',
			'academic.deep_learning' => 'التعلم العميق',
			'academic.days' => 'أيام',
			'academic.ethics_in_it' => 'الأخلاقيات في مجال تكنولوجيا المعلومات',
			'academic.english_composition' => 'تكوين اللغة الإنجليزية',
			'academic.field_internship' => 'التدريب الميداني',
			'academic.exam_schedule' => 'جدول الامتحانات',
			'academic.fall_2023' => 'خريف 2023',
			'academic.file_will_be_uploaded_to_cloud' => 'سيتم رفع الملف إلى التخزين السحابي',
			'academic.file_title' => 'عنوان الملف',
			'academic.final_exam' => 'الامتحان النهائي',
			'academic.foundational_skills' => 'المهارات التأسيسية',
			'academic.general_physics' => 'الفيزياء العامة',
			'academic.graduation_progress' => 'تقدم التخرج',
			'academic.graduation_mastery' => 'إتقان التخرج',
			'academic.frontend_ui' => 'واجهة المستخدم الأمامية',
			'academic.hall_1' => 'القاعة 1',
			'academic.graduation_project' => 'مشروع التخرج',
			'academic.hall_4' => 'القاعة 4',
			'academic.hum210_professional_ethics' => 'HUM210 الأخلاقيات المهنية',
			'academic.hours' => 'ساعات',
			'academic.intro_to_ai' => 'مقدمة إلى الذكاء الاصطناعي',
			'academic.intro_to_programming' => 'مقدمة في البرمجة',
			'academic.comp_organization' => 'منظمة الكمبيوتر',
			'academic.joined' => 'انضم',
			'academic.lab_12' => 'المختبر 12',
			'academic.lecture' => 'محاضرة',
			'academic.lab_final' => 'مختبر نهائي',
			'academic.linear_algebra' => 'الجبر الخطي',
			'academic.live_now' => 'عش الآن',
			'academic.lecture_hall_2' => 'قاعة المحاضرات 2',
			'academic.live' => 'يعيش',
			'academic.logic_design' => 'التصميم المنطقي',
			'academic.machine_learning' => 'التعلم الآلي',
			'academic.mathematics' => 'الرياضيات',
			'academic.mat301_advanced_calculus' => 'MAT301 حساب التفاضل والتكامل المتقدم',
			'academic.members' => 'أعضاء',
			'academic.midterm_exam' => 'الامتحان النصفي',
			'academic.mins' => 'دقيقة',
			'academic.network_security' => 'أمن الشبكات',
			'academic.next_exam_in' => 'الامتحان القادم في',
			'academic.messages' => 'رسائل',
			'academic.no_available_tas_currently' => 'لا توجد مساعدات مساعدة متاحة حاليًا',
			'academic.overall_attendance' => 'الحضور الشامل',
			'academic.no_tas_assigned_yet' => 'لم يتم تعيين مساعدات فنية حتى الآن',
			'academic.no_exams_scheduled' => 'لا توجد اختبارات مجدولة لهذا الفصل الدراسي.',
			'academic.performance_distribution' => 'توزيع الأداء',
			'academic.points' => 'نقاط',
			'academic.practical_project' => 'مشروع عملي',
			'academic.prof_john_doe' => 'البروفيسور جون دو',
			'academic.programming_basics' => 'أساسيات البرمجة',
			'academic.overall_progress' => 'التقدم الشامل',
			'academic.progress' => 'تقدم',
			'academic.psychology' => 'علم النفس',
			'academic.quick_actions' => 'إجراءات سريعة',
			'academic.quiz_1' => 'الاختبار 1',
			'academic.rank' => 'رتبة',
			'academic.quiz_2' => 'الاختبار 2',
			'academic.registration_requests' => 'طلبات التسجيل',
			'academic.rating' => 'تصنيف',
			'academic.score' => 'نتيجة',
			'academic.removed_successfully' => 'تمت الإزالة بنجاح',
			'academic.select_a_ta_from_the_list_to_a' => 'حدد TA من القائمة لإضافتها',
			'academic.shared_files' => 'الملفات المشتركة',
			'academic.sessions_this_week' => 'جلسات هذا الأسبوع',
			'academic.results_analysis' => 'تحليل النتائج',
			'academic.specialization_projects' => 'مشاريع التخصص',
			'academic.start_by_adding_the_first_ta_f' => 'ابدأ بإضافة أول TA للدورة التدريبية الخاصة بك',
			'academic.students' => 'طلاب',
			'academic.sophomore' => 'طالبة',
			'academic.total_students' => 'إجمالي الطلاب',
			'academic.ta_team_chat' => 'دردشة فريق TA',
			'academic.track_project_i' => 'تتبع المشروع I',
			'academic.type_a_message' => 'اكتب رسالة...',
			'academic.upload_files' => 'رفع الملفات',
			'academic.upload' => 'رفع',
			'academic.upload_new_file' => 'تحميل ملف جديد',
			'academic.uploaded_successfully' => 'تم الرفع بنجاح',
			'academic.urgent_news' => 'أخبار عاجلة',
			'academic.web_programming' => 'برمجة الويب',
			'academic.spring_2024' => 'ربيع 2024',
			'academic.summer_2024' => 'صيف 2024',
			'academic.reviews_unavailable' => 'التقييمات غير متاحة',
			'academic.reviews_unavailable_description' => 'تقييمات أعضاء هيئة التدريس غير مفعّلة حالياً. لم يتم إرسال أي تقييم.',
			'academic.select_file' => 'اختيار ملف',
			'academic.upload_file_size_error' => 'اختر ملفاً غير فارغ بحجم لا يتجاوز ٥٠ ميجابايت.',
			'academic.upload_file_type_error' => 'نوع الملف غير مدعوم. اختر ملفًا آخر.',
			'enrollment.registration_title' => 'تسجيل الدورة',
			'enrollment.invoices_title' => 'الفواتير المالية',
			'enrollment.payment_title' => 'دفع الرسوم الدراسية',
			'enrollment.advisor' => 'مستشار أكاديمي',
			'enrollment.advisor_approval' => 'موافقة المستشار',
			'enrollment.dean_assignment' => 'تعيين مستشار العميد',
			'enrollment.approve' => 'يعتمد',
			'enrollment.reject' => 'يرفض',
			'enrollment.approved' => 'موافقة',
			'enrollment.rejected' => 'مرفوض',
			'enrollment.student_name' => 'اسم الطالب',
			'enrollment.pending' => 'قيد الانتظار',
			'enrollment.college' => 'كلية',
			'enrollment.department' => 'قسم',
			'enrollment.student_id' => 'معرف الطالب',
			'enrollment.semester' => 'الفصل الدراسي',
			'enrollment.credits' => 'الاعتمادات',
			'enrollment.status' => 'حالة',
			'enrollment.section' => 'قسم',
			'enrollment.group' => 'مجموعة',
			'enrollment.registration_date' => 'تاريخ التسجيل',
			'enrollment.search_students' => 'بحث عن الطلاب...',
			'enrollment.filter_all' => 'الجميع',
			'enrollment.filter_pending' => 'قيد الانتظار',
			'enrollment.filter_rejected' => 'مرفوض',
			'enrollment.filter_approved' => 'موافقة',
			'enrollment.approve_all' => 'الموافقة على الكل',
			'enrollment.advisor_name' => 'اسم المستشار',
			'enrollment.view_details' => 'عرض التفاصيل',
			'enrollment.assign' => 'تعيين',
			'enrollment.unassign' => 'إلغاء التعيين',
			'enrollment.assigned' => 'مُكَلَّف',
			'enrollment.unassigned' => 'غير معين',
			'enrollment.success_reject' => 'تم رفض التسجيل',
			'enrollment.success_approve' => 'تمت الموافقة على التسجيل بنجاح',
			'enrollment.success_assign' => 'تم تعيين المستشار بنجاح',
			'enrollment.error_loading' => 'حدث خطأ أثناء تحميل البيانات',
			'enrollment.save' => 'يحفظ',
			'enrollment.cancel' => 'يلغي',
			'enrollment.invoice_date' => 'تاريخ',
			'enrollment.invoice_id' => 'معرف الفاتورة',
			'enrollment.invoice_amount' => 'كمية',
			'enrollment.invoice_paid' => 'مدفوع',
			'enrollment.invoice_status' => 'حالة',
			'enrollment.invoice_unpaid' => 'غير مدفوعة الأجر',
			'enrollment.pay_now' => 'ادفع الآن',
			'enrollment.invoice_overdue' => 'تأخرت',
			'enrollment.payment_method' => 'طريقة الدفع',
			'enrollment.credit_card' => 'بطاقة إئتمان',
			'enrollment.bank_transfer' => 'التحويل البنكي',
			'enrollment.fawry' => 'فوري',
			'enrollment.no_invoices' => 'لم يتم العثور على فواتير',
			'enrollment.payment_success' => 'تم الدفع بنجاح',
			'enrollment.outstanding_balance' => 'الرصيد المتميز',
			'enrollment.payment_error' => 'فشل الدفع',
			'enrollment.total_paid' => 'إجمالي المبلغ المدفوع',
			'enrollment.tuition_fee' => 'الرسوم الدراسية',
			'enrollment.late_fee' => 'الرسوم المتأخرة',
			'enrollment.registration_fee' => 'رسوم التسجيل',
			'enrollment.academic_year' => 'العام الدراسي',
			'enrollment.semester_label' => ({required Object semester}) => 'الفصل الدراسي${semester}',
			'enrollment.total' => 'المجموع',
			'enrollment.submit_request' => 'إرسال الطلب',
			'enrollment.all' => 'الجميع',
			'enrollment.request_submitted' => 'تم إرسال الطلب بنجاح',
			'enrollment.loading' => 'تحميل...',
			'enrollment.academic_advisor' => 'مستشار أكاديمي',
			'enrollment.retry' => 'أعد المحاولة',
			'enrollment.advisor_assignment' => _root.navigation.advisor_assignments,
			'enrollment.advisor_requestadvisorfullname' => ({required Object name}) => 'المستشار: ${name}',
			'enrollment.approved_courses_registered' => 'تمت الموافقة عليه - الدورات المسجلة',
			'enrollment.approved_1' => 'موافقة',
			'enrollment.awaiting_advisor_review' => 'في انتظار مراجعة المستشار',
			'enrollment.advisor_updated_successfully' => 'تم تحديث المستشار بنجاح',
			'enrollment.choose_schedules' => 'اختر الجداول الزمنية',
			'enrollment.confirm_submit' => 'تأكيد وإرسال',
			'enrollment.cr' => 'سي آر',
			'enrollment.download' => 'تحميل',
			'enrollment.dormitory_fee' => 'رسوم السكن',
			'enrollment.invoice_due_date' => ({required Object date}) => 'تاريخ الاستحقاق: ${date}',
			'enrollment.error_loading_summary' => 'حدث خطأ أثناء تحميل الملخص',
			'enrollment.financial_portal' => 'البوابة المالية',
			'enrollment.exam_fee' => 'رسوم الامتحان',
			'enrollment.failed_to_load_invoices' => 'فشل في تحميل الفواتير',
			'enrollment.financial_summary' => 'الملخص المالي',
			'enrollment.history' => 'تاريخ',
			'enrollment.invoices' => 'الفواتير',
			'enrollment.help' => 'يساعد',
			'enrollment.manage_your_tuition_and_paymen' => 'إدارة الرسوم الدراسية والمدفوعات الخاصة بك',
			'enrollment.library_fee' => 'رسوم المكتبة',
			'enrollment.my_invoices' => 'فواتيري',
			'enrollment.next_pick_schedules' => 'التالي: اختيار الجداول الزمنية',
			'enrollment.no_advisor' => 'لا مستشار',
			'enrollment.no_invoices_found' => 'لم يتم العثور على فواتير',
			'enrollment.no_requests_found' => 'لم يتم العثور على أي طلبات',
			'enrollment.edit_plan_note' => 'تعديل ملاحظة الخطة',
			'enrollment.plan_note_visibility' => 'يمكن للطالب قراءة هذه الملاحظة في خطته الدراسية.',
			'enrollment.assigned_students' => 'الطلاب المعيّنون لي',
			'enrollment.no_students_found' => 'لم يتم العثور على أي طلاب',
			'enrollment.notes_optional' => 'ملاحظات (اختياري)',
			'enrollment.other' => 'آخر',
			'enrollment.no_schedules_available_for_thi' => 'لا توجد جداول متاحة لهذه الدورة',
			'enrollment.overdue' => 'تأخرت',
			'enrollment.refunded' => 'مستردة',
			'enrollment.unknown_status' => 'حالة غير متاحة',
			'enrollment.paid' => 'مدفوع',
			'enrollment.partial' => 'جزئي',
			'enrollment.pay' => 'يدفع',
			'enrollment.preparing_pdf_statement' => 'جارٍ تحضير بيان PDF...',
			'enrollment.pending_review' => 'في انتظار المراجعة',
			'enrollment.remaining' => 'متبقي',
			'enrollment.registration_requests' => 'طلبات التسجيل',
			'enrollment.request_rejected' => 'تم رفض الطلب',
			'enrollment.request_reviewed_at' => ({required Object value}) => 'تمت المراجعة في ${value}',
			'enrollment.reregister' => 'إعادة التسجيل',
			'enrollment.review_final_timetable' => 'مراجعة الجدول الزمني النهائي',
			'enrollment.sec' => 'ثانية',
			'enrollment.review_registration' => 'مراجعة التسجيل',
			'enrollment.room' => 'غرفة',
			'enrollment.requested_courses' => 'الدورات المطلوبة',
			'enrollment.select_the_subjects_you_want_t' => 'اختر المواضيع التي تريد تسجيلها',
			'enrollment.selected_schedule_summary' => 'ملخص الجدول المحدد',
			'enrollment.select_your_courses' => 'حدد الدورات الخاصة بك',
			'enrollment.semester_requestsemester' => ({required Object semester}) => 'الفصل الدراسي: ${semester}',
			'enrollment.sub' => 'الفرعية',
			'enrollment.summaryoverduecount_overdue' => ({required Object count}) => '${count} متأخر',
			'enrollment.unassigned_only' => 'غير المعينة فقط',
			'enrollment.unpaid' => 'غير مدفوعة الأجر',
			'enrollment.withdrawn' => 'انسحبت',
			'enrollment.you_have_successfully_register' => 'لقد قمت بتسجيل دوراتك بنجاح!',
			'enrollment.total_invoices' => 'إجمالي الفواتير',
			'enrollment.your_account_is_clearnno_invoi' => 'حسابك واضح لم يتم العثور على فواتير.',
			'enrollment.no_requests' => 'لم يتم العثور على طلبات',
			'enrollment.mmm_dd_yyyy' => 'ط ط ط ي ي، س س س',
			'enrollment.no_schedules_available' => 'No schedules available',
			'enrollment.registration_success_message' => 'Registration successful!',
			'enrollment.advisor_name_label' => ({required Object name}) => 'Advisor: ${name}',
			_ => null,
		} ?? switch (path) {
			'enrollment.semester_label_with_value' => ({required Object semester}) => 'Semester: ${semester}',
			'shared.no_notifications_yet' => 'لا توجد إخطارات حتى الآن',
			'shared.notifications' => 'إشعارات',
			'shared.notifications_empty' => 'لا توجد إشعارات جديدة',
			'shared.security_title' => 'إعدادات الأمان',
			'shared.biometrics_title' => 'القياسات الحيوية',
			'shared.fingerprint' => 'بصمة',
			'shared.face_id' => 'معرف الوجه',
			'shared.sessions_title' => 'الجلسات النشطة',
			'shared.current_session' => 'الجلسة الحالية',
			'shared.enable_biometrics' => 'تمكين القياسات الحيوية',
			'shared.end_session' => 'نهاية الجلسة',
			'shared.end_all_sessions' => 'إنهاء كافة الجلسات',
			'shared.device' => 'جهاز',
			'shared.location' => 'موقع',
			'shared.contact_us' => 'اتصل بنا',
			'shared.support_title' => 'الدعم والمساعدة',
			'shared.email_us' => 'راسلنا عبر البريد الإلكتروني',
			'shared.call_us' => 'اتصل بنا',
			'shared.whatsapp' => 'واتساب',
			'shared.report_issue' => 'الإبلاغ عن مشكلة',
			'shared.faq' => 'التعليمات',
			'shared.tutorials_title' => 'دروس وأدلة',
			'shared.last_active' => 'آخر نشاط',
			'shared.forums_title' => 'المنتديات',
			'shared.search_forums' => 'البحث في المنتديات...',
			'shared.no_posts' => 'لم يتم العثور على أي مشاركات',
			'shared.transition_title' => 'تحميل...',
			'shared.create_post' => 'إنشاء مشاركة',
			'shared.placeholder_title' => 'قريباً',
			'shared.coming_soon' => 'قريباً',
			'shared.placeholder_subtitle' => 'هذا القسم قيد التطوير',
			'shared.back' => 'خلف',
			'shared.under_development' => 'هذه الميزة قيد التطوير',
			'shared.loading' => 'تحميل...',
			'shared.retry' => 'أعد المحاولة',
			'shared.error' => 'خطأ',
			'shared.close' => 'يغلق',
			'shared.cancel' => 'يلغي',
			'shared.confirm' => 'يتأكد',
			'shared.save' => 'يحفظ',
			'shared.delete' => 'يمسح',
			'shared.active_sessions' => 'الجلسات النشطة',
			'shared.authentication' => 'المصادقة',
			'shared.call_hotline' => 'اتصل بالخط الساخن',
			'shared.edit' => 'يحرر',
			'shared.change_password' => 'تغيير كلمة المرور',
			'shared.biometric_login' => 'تسجيل الدخول البيومتري',
			'shared.device_management' => 'إدارة الجهاز',
			'shared.email_support' => 'دعم البريد الإلكتروني',
			'shared.financial_aid' => 'المساعدات المالية',
			'shared.forums' => 'المنتديات',
			'shared.library' => 'مكتبة',
			'shared.logout' => 'تسجيل الخروج',
			'shared.members' => 'أعضاء',
			'shared.protect_account_with_2fa' => 'حماية الحساب باستخدام 2FA',
			'shared.manage_logged_in_devices' => 'إدارة الأجهزة التي تم تسجيل الدخول إليها',
			'shared.please_wait' => 'انتظر من فضلك...',
			'shared.student_affairs' => 'شؤون الطلاب',
			'shared.security' => 'حماية',
			'shared.this_feature_is_under_developm' => 'هذه الميزة قيد التطوير',
			'shared.support' => 'يدعم',
			'shared.tutorials' => 'دروس',
			'shared.threads' => 'المواضيع',
			'shared.update_your_login_credentials' => 'قم بتحديث بيانات اعتماد تسجيل الدخول الخاصة بك',
			'shared.use_fingerprint_or_face_id' => 'استخدام بصمة الإصبع أو Face ID',
			'shared.view_active_sessions' => 'عرض الجلسات النشطة',
			'shared.biometrics' => 'القياسات الحيوية',
			'shared.twofactor_auth' => 'المصادقة الثنائية',
			'shared.sessions' => 'الجلسات',
			'shared.security_section' => 'حماية',
			'shared.support_section' => 'يدعم',
			'shared.contact_us_section' => 'اتصل بنا',
			'shared.tutorials_section' => 'دروس',
			'shared.forums_section' => 'المنتديات',
			'shared.no_new_notifications' => 'لا توجد إشعارات جديدة',
			'shared.security_access' => 'الوصول الأمني',
			'shared.tutorial_guides.intro' => 'اختر مجالًا أدناه لقراءة إرشاداته وفتحه. تظهر المجالات المتاحة وفق صلاحيات حسابك.',
			'shared.tutorial_guides.feed' => 'اقرأ المنشورات في الخلاصة، وافتح المنشور لقراءة تعليقاته. تعتمد إجراءات النشر المتاحة على صلاحياتك.',
			'shared.tutorial_guides.messages' => 'افتح الرسائل لعرض محادثاتك. اختر محادثة لقراءة سجلها وإرسال رسالة نصية.',
			'shared.tutorial_guides.courses' => 'افتح المقررات واختر مقررًا للدخول إلى مساحة عمله. استخدم الأقسام المتاحة لعرض مواده وجدوله وأنشطة المقرر المسموح بها.',
			'shared.tutorial_guides.university' => 'افتح الجامعة للوصول إلى خدمات الشؤون الأكاديمية والسجلات والمالية والدليل. تعتمد الخدمات والعمليات المتاحة على صلاحياتك.',
			'shared.tutorial_guides.more' => 'افتح الملف الشخصي / المزيد للوصول إلى حسابك وتفضيلاتك والمساعدة. اختر النظام أو الفاتح أو الداكن من المظهر، وغيّر لغة التطبيق من اللغة.',
			'shared.notifications_load_more' => 'تحميل المزيد من الإشعارات',
			'shared.notifications_retry' => 'إعادة تحميل الإشعارات',
			'shared.notifications_update_failed' => 'تعذر تحديث الإشعار. حاول مجددًا.',
			'students.student_name' => 'اسم الطالب',
			'students.digital_id_title' => 'بطاقة الهوية الرقمية',
			'students.department' => 'قسم',
			'students.student_id' => 'معرف الطالب',
			'students.college' => 'كلية',
			'students.level' => 'مستوى',
			'students.gpa' => 'المعدل التراكمي',
			'students.university' => 'جامعة حورس',
			'students.credits' => 'الاعتمادات',
			'students.verified' => 'تم التحقق منه',
			'students.download_id' => 'تحميل معرف',
			'students.share_id' => 'معرف المشاركة',
			'students.qr_code' => 'رمز الاستجابة السريعة',
			'students.scan_to_verify' => 'مسح للتحقق',
			'students.id_theme' => 'موضوع الهوية',
			'students.gradient_theme' => 'التدرج',
			'students.classic_theme' => 'كلاسيكي',
			'students.holographic_theme' => 'التصوير المجسم',
			'students.dark_matter_theme' => 'المادة المظلمة',
			'students.neon_pulse_theme' => 'نبض النيون',
			'students.enrollment_section' => 'التسجيل',
			'students.utilities_section' => 'المرافق',
			'students.aurora_theme' => 'أورورا',
			'students.progress' => 'التقدم الأكاديمي',
			'students.academic_section' => 'أكاديمي',
			'students.action_plan' => 'خطة الدرجة',
			'students.grades' => 'الدرجات',
			'students.courses' => 'الدورات',
			'students.schedule' => 'جدول',
			'students.transcript' => 'نص',
			'students.exam_schedule' => 'جدول الامتحانات',
			'students.attendance' => 'حضور',
			'students.registration' => 'تسجيل',
			'students.subject_results' => 'نتائج الموضوع',
			'students.invoices' => 'الفواتير',
			'students.payment' => 'قسط',
			'students.tutorials' => 'دروس',
			'students.security' => 'حماية',
			'students.forums' => 'المنتديات',
			'students.support' => 'يدعم',
			'students.digital_id' => 'الهوية الرقمية',
			'students.view_full_schedule' => 'عرض الجدول الزمني الكامل',
			'students.notifications' => 'إشعارات',
			'students.no_lectures_today' => 'لا يوجد محاضرات اليوم',
			'students.gpa_label' => 'المعدل التراكمي',
			'students.credits_label' => 'الاعتمادات',
			'students.quick_stats' => 'إحصائيات سريعة',
			'students.level_label' => 'مستوى',
			'students.upcoming_exams' => 'الامتحانات القادمة',
			'students.recent_grades' => 'الدرجات الأخيرة',
			'students.all' => 'الجميع',
			'students.loading' => 'تحميل...',
			'students.error' => 'خطأ',
			'students.retry' => 'أعد المحاولة',
			'students.back' => 'خلف',
			'students.academic' => 'أكاديمي',
			'students.access_logs' => 'سجلات الوصول',
			'students.active' => 'نشيط',
			'students.artificial_intelligence' => 'الذكاء الاصطناعي',
			'students.copy' => 'ينسخ',
			'students.daily_schedule' => 'الجدول اليومي',
			'students.download' => 'تحميل',
			'students.horus_university' => 'جامعة حورس',
			'students.horus_university_1' => 'جامعة حورس',
			'students.id_no' => 'رقم الهوية',
			'students.nfc_pass' => 'ممر NFC',
			'students.enrollment_finance' => 'التسجيل والتمويل',
			'students.offline_copy' => 'نسخة دون اتصال',
			'students.scan_for_secure_access' => 'المسح للوصول الآمن',
			'students.identity_active_secure' => 'الهوية نشطة وآمنة',
			'students.send' => 'يرسل',
			'students.settings' => 'إعدادات',
			'students.share_identity' => 'مشاركة الهوية',
			'students.student' => 'طالب',
			'students.status' => 'حالة',
			'students.smart_digital_id' => 'الهوية الرقمية الذكية',
			'students.id_unavailable' => 'بيانات الهوية الرقمية غير متاحة لهذا الحساب.',
			'students.utilities' => 'المرافق',
			'messaging.gifs' => 'صور متحركة',
			'messaging.voice_call' => 'مكالمة صوتية',
			'messaging.video_call' => 'مكالمة فيديو',
			'messaging.title' => 'المحادثات',
			'messaging.no_conversations' => 'ستظهر محادثاتك هنا.',
			'messaging.unavailable' => 'هذه المحادثة غير متاحة أو لم تعد عضوًا فيها.',
			'messaging.no_messages' => 'لا توجد رسائل بعد. ابدأ المحادثة.',
			'messaging.message_hint' => 'اكتب رسالة',
			'messaging.send_failed' => 'تعذر إرسال الرسالة. تحقق من الاتصال وحاول مجددًا.',
			'messaging.load_older' => 'تحميل رسائل أقدم',
			'messaging.refresh' => 'تحديث الرسائل',
			'messaging.load_more' => 'تحميل محادثات أخرى',
			'messaging.unread' => 'غير مقروءة',
			'messaging.you' => 'أنت',
			'messaging.info_unavailable' => 'معلومات المحادثة غير متاحة.',
			'messaging.participant_count' => ({required Object count}) => 'الأعضاء: ${count}',
			'messaging.new_message' => 'رسالة جديدة',
			'messaging.people_search' => 'البحث عن أعضاء الكلية',
			'messaging.people_role' => 'الدور',
			'messaging.people_all_roles' => 'جميع الأدوار',
			'messaging.people_empty' => 'لا يوجد أعضاء مؤهلون في الكلية يطابقون البحث.',
			'messaging.start_failed' => 'تعذر بدء المحادثة. يرجى المحاولة مرة أخرى.',
			'messaging.team_conversation' => 'محادثة فريق التدريس',
			'messaging.sent' => 'تم الإرسال',
			'messaging.delivered' => 'تم التسليم',
			'messaging.edited' => 'معدلة',
			'messaging.deleted_message' => 'تم حذف هذه الرسالة.',
			'messaging.attachment' => 'مرفق',
			'messaging.affiliation_required' => 'يلزم انتساب موثق إلى كلية للعثور على مستلمين جدد. تظل المحادثات الحالية متاحة.',
			'messaging.actions' => 'إجراءات الرسالة',
			'messaging.reply' => 'رد',
			'messaging.editing' => 'تعديل الرسالة',
			'messaging.copy' => 'نسخ النص',
			'messaging.copied' => 'تم نسخ الرسالة',
			'messaging.delete_me' => 'حذف لدي',
			'messaging.delete_everyone' => 'حذف لدى الجميع',
			'messaging.confirm_delete' => 'هل تريد حذف هذه الرسالة؟',
			'messaging.delete_window' => 'يمكن حذف رسائلك لدى الجميع خلال 48 ساعة من إرسالها فقط.',
			'messaging.cancel_action' => 'إلغاء',
			'messaging.save_edit' => 'حفظ التعديل',
			'messaging.action_failed' => 'تعذر تحديث الرسالة. حدّث المحادثة وحاول مجددًا.',
			'messaging.react' => 'تفاعل',
			'messaging.remove_reaction' => 'إزالة تفاعلي',
			'messaging.star' => 'تمييز الرسالة بنجمة',
			'messaging.unstar' => 'إزالة النجمة',
			'messaging.search_messages' => 'البحث في المحادثة',
			'messaging.search_hint' => 'البحث في الرسائل',
			'messaging.search_empty' => 'لا توجد رسائل مطابقة.',
			'messaging.quote_unavailable' => 'الرسالة الأصلية غير متاحة',
			'messaging.search_next' => 'المزيد من النتائج',
			'messaging.return_latest' => 'العودة إلى أحدث الرسائل',
			'messaging.pin' => 'تثبيت الرسالة',
			'messaging.unpin' => 'إلغاء تثبيت الرسالة',
			'messaging.forward' => 'إعادة توجيه',
			'messaging.forwarded' => 'معاد توجيهها',
			'messaging.report' => 'الإبلاغ عن الرسالة',
			'messaging.report_privacy' => 'تُرسل هذه الرسالة وتوضيحك فقط إلى قائمة المراجعة المقيّدة في HORUS. لا تتم مشاركة بقية سجل المحادثة.',
			'messaging.report_reason' => 'السبب',
			'messaging.report_notes' => 'تفاصيل إضافية (اختياري)',
			'messaging.reason_spam' => 'رسائل مزعجة',
			'messaging.reason_harassment' => 'مضايقة',
			'messaging.reason_inappropriate' => 'محتوى غير مناسب',
			'messaging.reason_privacy' => 'مشكلة تتعلق بالخصوصية',
			'messaging.reason_other' => 'سبب آخر',
			'messaging.block' => 'حظر جهة الاتصال',
			'messaging.unblock' => 'إلغاء الحظر',
			'messaging.block_explanation' => 'يمنع الحظر إرسال رسائل مباشرة جديدة في الاتجاهين. يبقى السجل السابق والمحادثات الجماعية المشتركة متاحين.',
			'messaging.contact_updated' => 'تم تحديث تفضيل الاتصال.',
			'messaging.contact_privacy' => 'خصوصية الاتصال',
			'messaging.locked_chat' => 'محادثة محمية',
			'messaging.unlock' => 'فتح القفل',
			'messaging.unlock_reason' => 'تحقق من هويتك لفتح محادثتك المحمية في HORUS.',
			'messaging.unlock_failed' => 'لم يكتمل التحقق من الهوية. حاول مجددًا.',
			'messaging.chat_lock' => 'قفل المحادثة على الجهاز',
			'messaging.lock_unavailable' => 'التحقق على الجهاز غير متاح أو تعذر الوصول إلى التخزين الآمن. لم يتم تفعيل قفل جديد لهذه المحادثة.',
			'messaging.draft_storage_failed' => 'تعذر حفظ المسودة بشكل آمن على هذا الجهاز. أبقِ المحادثة مفتوحة أو انسخ نصك.',
			'messaging.message_info' => 'معلومات الرسالة',
			'messaging.not_acknowledged' => 'لم يتم التأكيد بعد',
			'messaging.legacy_receipts' => 'إيصالات الاستلام والقراءة لكل مستلم غير متاحة لهذه الرسالة السابقة.',
			'messaging.no_receipt_recipients' => 'لم يتم تسجيل مستلمين مؤهلين عند إرسال هذه الرسالة.',
			'messaging.former_participant' => 'مشارك سابق',
			'messaging.receipt_failed' => 'تعذرت مزامنة تأكيد الرسالة. أعد المحاولة عند الاتصال.',
			'messaging.emoji' => 'رموز تعبيرية',
			'messaging.outbox_title' => 'الرسائل قيد الإرسال',
			'messaging.outbox_count' => ({required Object count}) => 'الرسائل قيد الإرسال: ${count}',
			'messaging.outbox_sending' => 'جارٍ الإرسال…',
			'messaging.outbox_review' => 'تحتاج إلى مراجعتك',
			'messaging.outbox_waiting' => 'في انتظار التسليم',
			'messaging.outbox_unavailable' => 'الرسائل المعلقة غير متاحة. أعد المحاولة.',
			'messaging.outbox_remove' => 'إزالة النسخة المحلية',
			'messaging.outbox_remove_notice' => 'قد تكون محاولة سابقة قد وصلت بالفعل إلى الخادم. تحقق من المحادثة قبل الإرسال مرة أخرى.',
			'messaging.outbox_empty' => 'لا توجد رسائل معلقة',
			'messaging.presence.online' => 'متصل',
			'messaging.presence.away' => 'بعيد',
			'messaging.presence.offline' => 'غير متصل',
			'messaging.presence.dnd' => 'عدم الإزعاج',
			'messaging.presence.invisible' => 'التخفي',
			'messaging.presence.settings' => 'الحضور والخصوصية',
			'messaging.presence.show_online' => 'إظهار حالة الاتصال',
			'messaging.presence.show_last_seen' => 'إظهار آخر ظهور',
			'messaging.presence.invisible_help' => 'يتم إخفاء نشاطك وآخر ظهور عن المستخدمين الآخرين.',
			'messaging.presence.dnd_help' => 'تظل الرسائل وأعداد الرسائل غير المقروءة متاحة. تُكتم مقاطعات المحادثة غير الضرورية.',
			'messaging.presence.duration' => 'المدة',
			'messaging.presence.minutes' => ({required Object count}) => '${count} دقيقة',
			'messaging.presence.schedule' => 'جدول عدم الإزعاج اليومي',
			'messaging.presence.start' => 'وقت البدء',
			'messaging.presence.end' => 'وقت الانتهاء',
			'messaging.presence.timezone' => 'المنطقة الزمنية (IANA مثل UTC)',
			'messaging.presence.last_seen' => ({required Object time}) => 'آخر ظهور ${time}',
			'messaging.presence.clear_schedule' => 'مسح الجدول',
			'messaging.media.text_on_image' => 'نص على الصورة',
			'messaging.media.draw_image' => 'الرسم على الصورة',
			'messaging.media.crop_image' => 'اقتصاص الصورة',
			'messaging.media.crop_horizontal' => 'الاقتصاص الأفقي',
			'messaging.media.crop_vertical' => 'الاقتصاص الرأسي',
			'messaging.media.edit_image' => 'تعديل الصورة',
			'messaging.media.apply_edits' => 'تطبيق التعديلات',
			'messaging.media.undo_edit' => 'تراجع عن التعديل',
			'messaging.media.redo_edit' => 'إعادة التعديل',
			'messaging.media.rotate_image' => 'تدوير باتجاه عقارب الساعة',
			'messaging.media.mirror_image' => 'عكس الصورة',
			'messaging.media.crop_square' => 'اقتصاص مربع',
			'messaging.media.photos_videos' => 'الصور والفيديوهات',
			'messaging.media.documents' => 'المستندات',
			'messaging.media.audio' => 'الصوتيات',
			'messaging.media.hold_to_record' => 'اضغط باستمرار لتسجيل رسالة صوتية',
			'messaging.media.recording' => 'جارٍ التسجيل',
			'messaging.media.recording_locked' => 'التسجيل مقفل',
			'messaging.media.swipe_guidance' => 'اسحب لأعلى للقفل · اسحب لليمين للإلغاء',
			'messaging.media.lock_recording' => 'قفل التسجيل',
			'messaging.media.attach' => 'إرفاق وسائط',
			'messaging.media.images' => 'صور',
			'messaging.media.videos' => 'فيديو',
			'messaging.media.files' => 'ملفات وصوت',
			'messaging.media.record_voice' => 'رسالة صوتية',
			'messaging.media.caption' => 'وصف اختياري',
			'messaging.media.preview' => 'معاينة المرفقات',
			'messaging.media.preparing' => 'جارٍ التجهيز…',
			'messaging.media.limits' => 'حتى 10 ملفات، بحد أقصى 25 م.ب لكل ملف. قد تحتاج إعادة تحديد الملف الأصلي لاستكمال الرفع بعد إغلاق المتصفح.',
			'messaging.media.selection_error' => 'تعذر تجهيز الملف. تحقق من نوعه وحجمه الذي لا يتجاوز 25 م.ب ثم أعد المحاولة.',
			'messaging.media.size_label' => ({required Object size}) => '${size} م.ب',
			'messaging.media.duration' => ({required Object time}) => '${time} ثانية',
			'messaging.media.play' => 'تشغيل',
			'messaging.media.pause' => 'إيقاف مؤقت',
			'messaging.media.resume' => 'استئناف',
			'messaging.media.stop' => 'إيقاف',
			'messaging.media.seek' => 'موضع التشغيل',
			'messaging.media.discard' => 'تجاهل',
			'messaging.media.start_recording' => 'بدء التسجيل',
			'messaging.media.microphone_error' => 'الميكروفون أو التسجيل غير متاح. تحقق من الإذن وأعد المحاولة.',
			'messaging.media.uploading' => ({required Object name}) => 'جارٍ رفع ${name}',
			'messaging.media.processing' => 'جارٍ التحقق من الوسائط…',
			'messaging.media.cancel_upload' => 'إيقاف الرفع',
			'messaging.media.reselect' => 'تحديد الملف الأصلي',
			'messaging.media.missing_source' => 'حدد الملف الأصلي للاستكمال أو أزل العنصر المعلق.',
			'messaging.media.download' => 'تنزيل',
			'messaging.media.share' => 'مشاركة الملف',
			'messaging.media.export_notice' => 'يتم تصدير نسخة خاصة خارج HORUS، ولا يمكن إلغاء الوصول إلى النسخة المصدرة.',
			'messaging.media.not_scanned' => 'تم التحقق من نوع الملف. فحص البرمجيات الخبيثة غير مهيأ.',
			'messaging.media.export_failed' => 'تعذر تصدير الملف. تحقق من صلاحية الوصول وأعد المحاولة.',
			'messaging.media.document' => 'مستند',
			'messaging.media.camera' => 'الكاميرا',
			'messaging.media.contact' => 'جهة اتصال',
			'messaging.media.poll' => 'استطلاع رأي',
			'messaging.media.event' => 'حدث',
			'messaging.media.new_sticker' => 'ملصق جديد',
			'messaging.media.buffering' => 'جارٍ تحميل الفيديو…',
			'messaging.media.buffered' => 'الوسائط المحمّلة',
			'messaging.media.mute' => 'كتم الصوت',
			'messaging.media.unmute' => 'تشغيل الصوت',
			'messaging.media.fullscreen' => 'ملء الشاشة',
			'messaging.media.playback_timeout' => 'لم تصبح الوسائط جاهزة. تحقق من الاتصال ثم أعد المحاولة.',
			'messaging.media.playback_unsupported' => 'لا يتوفر على هذا الجهاز برنامج فك ترميز متوافق مع هذه الوسائط.',
			'messaging.media.playback_error' => 'تعذر فك ترميز الوسائط أو تشغيلها. أعد المحاولة أو اختر تنسيق فيديو مدعومًا.',
			'messaging.media.permission_denied' => 'رُفض إذن الميكروفون. اسمح لتطبيق HORUS باستخدام الميكروفون ثم أعد المحاولة.',
			'messaging.media.device_unavailable' => 'لا يتوفر ميكروفون. صِل جهاز إدخال ثم أعد المحاولة.',
			'messaging.media.no_signal' => 'لم تُلتقط إشارة من الميكروفون. تحقق من كتم الصوت في الجهاز ومصدر الإدخال ثم أعد التسجيل.',
			'messaging.media.recording_failed' => 'توقف التسجيل بشكل غير متوقع. تحقق من الميكروفون ثم أعد المحاولة.',
			'messaging.media.format_unsupported' => 'لا تدعم بيئة التشغيل هذه تسجيل تنسيق الصوت المطلوب.',
			'messaging.media.requesting_permission' => 'في انتظار إذن الميكروفون وجاهزية التسجيل…',
			'messaging.media.cancel_recording' => 'إلغاء التسجيل',
			'messaging.media.attachment_unavailable' => 'ميزة المشاركة هذه غير متصلة بعد. لم يُرسل أي محتوى.',
			'messaging.media.camera_unavailable' => 'التصوير بالكاميرا غير متاح هنا. استخدم الصور والفيديوهات لاختيار وسائط موجودة.',
			'messaging.workspace.favorites' => 'المفضلة',
			'messaging.workspace.groups' => 'المجموعات',
			'messaging.workspace.communities' => 'المجتمعات',
			'messaging.workspace.my_communities' => 'مجتمعاتي',
			'messaging.workspace.calls' => 'المكالمات',
			'messaging.workspace.new_call' => 'مكالمة جديدة',
			'messaging.workspace.group_call' => 'مكالمة جماعية جديدة',
			'messaging.workspace.call_link' => 'إرسال رابط مكالمة',
			'messaging.workspace.new_group' => 'إنشاء مجموعة',
			'messaging.workspace.new_community' => 'إنشاء مجتمع',
			'messaging.workspace.name' => 'الاسم',
			'messaging.workspace.description' => 'الوصف',
			'messaging.workspace.members' => 'الأعضاء',
			'messaging.workspace.manage_members' => 'إدارة الأعضاء',
			'messaging.workspace.manage_groups' => 'إدارة المجموعات',
			'messaging.workspace.preview' => 'معاينة محلية · غير منشورة',
			'messaging.workspace.no_calls' => 'لا يوجد سجل مكالمات متاح',
			'messaging.workspace.no_communities' => 'لا توجد مجتمعات متاحة',
			'messaging.workspace.no_favorites' => 'مفضلة المحادثات قريبًا',
			'messaging.workspace.create_poll' => 'إنشاء استطلاع',
			'messaging.workspace.question' => 'السؤال',
			'messaging.workspace.option' => 'خيار الإجابة',
			'messaging.workspace.add_option' => 'إضافة خيار',
			'messaging.workspace.poll_validation' => 'أدخل سؤالًا وخيارين مختلفين على الأقل.',
			'messaging.workspace.publish' => 'نشر',
			'messaging.workspace.vote' => 'تصويت',
			'messaging.workspace.paused' => 'تم إيقاف التسجيل مؤقتًا',
			'messaging.workspace.resume' => 'استئناف التسجيل',
			'messaging.workspace.view_once' => 'عرض مرة واحدة',
			'messaging.workspace.privacy_unavailable' => 'الوصول المحمي لمرة واحدة وانتهاء الصلاحية غير متاحين بعد. هذه المعاينة لا تفعّلهما.',
			'messaging.workspace.select_messages' => 'تحديد الرسائل',
			'messaging.workspace.mute' => 'كتم الإشعارات',
			'messaging.workspace.disappearing' => 'الرسائل ذاتية الاختفاء',
			'messaging.workspace.clear_chat' => 'مسح المحادثة',
			'messaging.workspace.delete_chat' => 'حذف المحادثة',
			'messaging.workspace.confirm_unavailable' => 'هذا الإجراء غير متاح بعد. لن تتغير الرسائل أو العضويات.',
			'messaging.workspace.stickers' => 'الملصقات',
			'messaging.workspace.gifs' => 'صور GIF',
			'messaging.workspace.selected' => 'الرسائل المحددة',
			'messaging.workspace.choose_people' => 'اختيار المشاركين',
			'messaging.workspace.no_people' => 'لا يوجد مشاركون مخولون متاحون',
			'messaging.workspace.call_link_help' => 'جهّز رابط مكالمة. إنشاء الروابط سيتاح عند تفعيل خدمة المكالمات.',
			'messaging.workspace.calls_help' => 'المكالمات غير متصلة بالخدمة بعد. لا يتم إنشاء سجل مكالمات أو روابط.',
			'messaging.workspace.community_help' => 'نظّم المجموعات في مكان واحد. عاين مجتمعًا محليًا؛ النشر سيتاح قريبًا.',
			'messaging.workspace.name_required' => 'أدخل اسمًا.',
			'messaging.workspace.group_admin' => 'مسؤول المجموعة',
			'messaging.workspace.conversation_menu' => 'قائمة المحادثة',
			'messaging.workspace.group_details' => 'تفاصيل المجموعة',
			'messaging.workspace.report_conversation' => 'الإبلاغ عن المحادثة',
			'messaging.workspace.poll_open' => 'استطلاع مفتوح',
			'messaging.workspace.poll_closed' => 'الاستطلاع مغلق',
			'messaging.workspace.poll_expired' => 'انتهت صلاحية الاستطلاع',
			'messaging.workspace.playback_speed' => 'سرعة التشغيل',
			'messaging.workspace.more_media' => ({required Object count}) => 'مرفقات إضافية: ${count}',
			'messaging.workspace.selection_count' => ({required Object count}) => 'المرفقات المحددة: ${count}',
			'messaging.workspace.call_incoming' => 'مكالمة واردة',
			'messaging.workspace.call_outgoing' => 'مكالمة صادرة',
			'messaging.workspace.call_missed' => 'مكالمة فائتة',
			'messaging.workspace.off' => 'إيقاف',
			'messaging.workspace.one_day' => '٢٤ ساعة',
			'messaging.workspace.one_week' => '٧ أيام',
			'messaging.workspace.one_month' => '٣٠ يومًا',
			'messaging.workspace.quarter' => '٩٠ يومًا',
			'glass_ui.courses_title' => 'كل مقرر، مساحة لتقدّمك.',
			'glass_ui.courses_subtitle' => 'المحاضرات والملفات وفريق التدريس والمجموعات، في سياق واحد واضح.',
			'glass_ui.university_title' => 'الجامعة، أقرب إليك.',
			'glass_ui.university_subtitle' => 'اكتشف الكليات، وتابع رحلتك الأكاديمية وخدماتك من مكان واحد.',
			'glass_ui.feed_title' => 'مجتمعك، ومساحة لطموحك.',
			'glass_ui.feed_subtitle' => 'تابع مستجدات الجامعة، وشارك المعرفة، وابقَ على تواصل.',
			'glass_ui.weekly' => 'أسبوعي',
			'glass_ui.daily' => 'يومي',
			'glass_ui.today' => 'اليوم',
			'glass_ui.previous_week' => 'الأسبوع السابق',
			'glass_ui.next_week' => 'الأسبوع التالي',
			'glass_ui.show_password' => 'إظهار كلمة المرور',
			'glass_ui.hide_password' => 'إخفاء كلمة المرور',
			'glass_ui.selected_count' => ({required Object count}) => '${count} محدد',
			'glass_ui.my_workspace' => 'الداش بورد',
			'glass_ui.directory' => 'دليل الجامعة',
			'glass_ui.administration' => 'مساحة الإدارة',
			'glass_ui.workspace_subtitle' => 'خدمات دراستك في مكان واحد.',
			'glass_ui.course_search' => 'ابحث باسم المقرر أو الكود',
			'glass_ui.no_search_results' => 'لا توجد مقررات تطابق بحثك.',
			'glass_ui.courses_intro' => 'المقررات المسجلة والمحتوى الأكاديمي، بوضوح.',
			'ui.welcome.horus' => 'HORUS',
			'ui.welcome.horus_university_egypt' => 'جامعة حورس — مصر',
			'ui.welcome.horus_university' => 'جامعة حورس',
			'ui.style.applying_classic_style' => 'جارٍ تطبيق النمط الكلاسيكي...',
			'ui.style.applying_glass_style' => 'جارٍ تطبيق النمط الزجاجي...',
			'ui.language_switch.arabic' => 'جاري التحويل للعربية...',
			'ui.language_switch.german' => 'Wechsel zu Deutsch...',
			'ui.language_switch.chinese' => '正在切换到中文...',
			'ui.language_switch.english' => 'Switching to English...',
			'ui.languages.english' => 'English',
			'ui.languages.arabic' => 'العربية',
			'ui.languages.german' => 'Deutsch',
			'ui.languages.chinese' => '中文',
			'ui.digital_id_card_back.encrypted_verification_system' => 'نظام التحقق المشفّر',
			'ui.schedule_builder.b1_b2_b3' => 'B1, B2, B3',
			'ui.schedule_builder.schedule_builder_could_not_be_loaded' => 'تعذّر تحميل محرر الجدول الدراسي.',
			'ui.schedule_builder.priority_policy_is_unavailable' => 'سياسة أولوية التسجيل غير متاحة.',
			'ui.schedule_builder.choose_an_available_time_slot' => 'اختر فترة زمنية متاحة.',
			'ui.schedule_builder.unable_to_verify_this_time_slot' => 'تعذّر التحقق من هذه الفترة الزمنية.',
			'ui.schedule_builder.the_schedule_item_could_not_be_saved' => 'تعذّر حفظ نشاط الجدول.',
			'ui.schedule_builder.the_schedule_item_could_not_be_removed' => 'تعذّر حذف نشاط الجدول.',
			'ui.schedule_builder.choose_a_valid_opening_and_closing_time' => 'اختر وقتي فتح وإغلاق صالحين.',
			'ui.schedule_builder.registration_window_has_started' => 'بدأت فترة التسجيل هذه بالفعل. لا يمكن تعديلها عبر هذا الإجراء.',
			'ui.schedule_builder.registration_window_prerequisite' => 'اختر فصلاً نشطاً وانشر شرائح الأولوية قبل حفظ فترة التسجيل.',
			'ui.schedule_builder.registration_window_saved' => 'تم حفظ فترة التسجيل.',
			'ui.schedule_builder.the_registration_window_could_not_be_saved' => 'تعذّر حفظ فترة التسجيل.',
			'ui.schedule_builder.gpa_priority_policy_saved' => 'تم حفظ سياسة أولوية المعدل التراكمي.',
			'ui.schedule_builder.priority_policy_was_not_saved_check_gpa_and_offsets' => 'لم تُحفظ سياسة الأولوية. راجع المعدل والتأخيرات الزمنية.',
			'ui.schedule_builder.registration_priority_snapshot_published' => 'تم نشر لقطة أولوية التسجيل.',
			'ui.schedule_builder.the_priority_snapshot_could_not_be_published' => 'تعذّر نشر لقطة الأولوية.',
			'ui.schedule_builder.the_main_group_could_not_be_created' => 'تعذّر إنشاء المجموعة الرئيسية.',
			'ui.schedule_builder.timetable' => 'الجدول الدراسي',
			'ui.schedule_builder.registration_access' => 'فترات التسجيل الأكاديمي',
			'ui.schedule_builder.course' => 'المقرر',
			'ui.schedule_builder.main_group' => 'المجموعة الرئيسية',
			'ui.schedule_builder.section_sub_section' => 'الشعبة / الشعبة الفرعية',
			'ui.schedule_builder.all_sections_main_group_meeting' => 'جميع الشعب / لقاء المجموعة الرئيسية',
			'ui.schedule_builder.day' => 'اليوم',
			'ui.schedule_builder.activity' => 'النشاط',
			'ui.schedule_builder.lab' => 'معمل',
			'ui.schedule_builder.tutorial' => 'حصة تطبيقية',
			'ui.schedule_builder.none' => 'بدون',
			'ui.schedule_builder.building_campus' => 'المبنى / الحرم الجامعي',
			'ui.schedule_builder.room_hall_lab' => 'الغرفة / القاعة / المعمل',
			'ui.schedule_builder.this_time_slot_is_available' => 'هذه الفترة الزمنية متاحة',
			'ui.schedule_builder.saving' => 'جارٍ الحفظ…',
			'ui.schedule_builder.add_timetable_activity' => 'إضافة نشاط للجدول',
			'ui.schedule_builder.published_timetable' => 'الجدول المنشور',
			'ui.schedule_builder.registration_window' => 'فترة التسجيل الأكاديمي',
			'ui.schedule_builder.college_wide_window' => 'فترة تسجيل على مستوى الكلية',
			'ui.schedule_builder.window_for_your_assigned_course' => 'فترة تسجيل مقررك المكلّف به',
			'ui.schedule_builder.department_window' => 'فترة تسجيل القسم',
			'ui.schedule_builder.window_scope_course' => 'مقرر نطاق التسجيل',
			'ui.schedule_builder.applicable_scope' => 'النطاق المشمول',
			'ui.schedule_builder.choose_opening_time' => 'اختر وقت الفتح',
			'ui.schedule_builder.choose_closing_time' => 'اختر وقت الإغلاق',
			'ui.schedule_builder.save_registration_window' => 'حفظ فترة التسجيل',
			'ui.schedule_builder.college_gpa_priority_bands' => 'شرائح أولوية المعدل التراكمي بالكلية',
			'ui.schedule_builder.minimum_gpa' => 'الحد الأدنى للمعدل التراكمي',
			'ui.schedule_builder.opens_after_min' => 'الفتح بعد (دقيقة)',
			'ui.schedule_builder.save_gpa_policy' => 'حفظ سياسة المعدل التراكمي',
			'ui.schedule_builder.publish_semester_gpa_snapshot' => 'نشر لقطة المعدل التراكمي للفصل',
			'ui.schedule_builder.publish_once_at_the_approved_cutoff_before_opening_registration' => 'انشر مرة واحدة عند الموعد المعتمد قبل فتح التسجيل. تبقى اللقطة ثابتة طوال الفترة.',
			'ui.schedule_builder.create_main_group' => 'إنشاء مجموعة رئيسية',
			'ui.schedule_builder.group_name' => 'اسم المجموعة',
			'ui.schedule_builder.group_capacity' => 'سعة المجموعة',
			'ui.schedule_builder.sections_comma_separated' => 'الشعب (مفصولة بفواصل)',
			'ui.schedule_builder.section_seats_are_distributed_evenly_any_remainder_is_spread' => 'توزّع المقاعد بالتساوي على الشعب، وتوزّع المقاعد المتبقية بالترتيب.',
			'ui.schedule_builder.create_group' => 'إنشاء مجموعة',
			'ui.schedule_builder.all_group' => 'المجموعة كاملة',
			'ui.schedule_builder.available_time_slot' => 'الفترة الزمنية المتاحة',
			'ui.course_file_actions.file_launcher_unavailable' => 'فتح الملفات غير متاح.',
			'ui.registration.registration_could_not_be_loaded_try_again' => 'تعذّر تحميل التسجيل. حاول مجددًا.',
			'ui.registration.refreshing_registration_details' => 'جارٍ تحديث تفاصيل التسجيل',
			'ui.registration.registration_details_could_not_be_refreshed' => 'تعذّر تحديث تفاصيل التسجيل.',
			'ui.registration.awaiting_tuition_payment' => 'التسجيل بانتظار سداد الرسوم الدراسية.',
			'ui.registration.paid_registration_pending' => 'تم استلام الدفعة. التسجيل النهائي قيد الانتظار.',
			'ui.registration.tuition_payment_under_review' => 'دفعة الرسوم الدراسية قيد المراجعة.',
			'ui.registration.registration_hold_expired' => 'انتهت مدة حجز التسجيل.',
			'ui.registration.registration_confirmed_and_locked' => 'تم تأكيد التسجيل وقَفله.',
			'ui.registration.registration_could_not_be_completed_refresh_and_review_your' => 'تعذّر إكمال التسجيل. حدّث الصفحة وراجع اختياراتك.',
			_ => null,
		} ?? switch (path) {
			'ui.registration.registration_schedule_is_not_configured' => 'لم يُضبط جدول التسجيل بعد.',
			'ui.registration.registration_closed' => 'التسجيل مغلق',
			'ui.registration.registration_open' => 'التسجيل مفتوح',
			'ui.registration.your_registration_is_confirmed_and_locked_for_this_semester' => 'تسجيلك مؤكّد ومقفل لهذا الفصل الدراسي.',
			'ui.registration.choose_courses' => 'اختر المقررات',
			'ui.registration.one_group_for_all_selected_courses' => 'مجموعة واحدة لجميع المقررات المختارة',
			'ui.registration.live_timetable_preview' => 'معاينة مباشرة للجدول',
			'ui.registration.select_courses_to_preview_the_timetable' => 'اختر مقررات لمعاينة الجدول.',
			'ui.registration.no_published_timetable_is_available_for_this_combination_yet' => 'لا يوجد جدول منشور لهذه المجموعة من الاختيارات بعد.',
			'ui.registration.published_timetable_conflict_registration_is_blocked_contact_academic_affairs' => 'يوجد تعارض في الجدول المنشور. التسجيل متوقف؛ تواصل مع الشؤون الأكاديمية.',
			'ui.registration.review_registration' => 'مراجعة التسجيل',
			'ui.registration.confirmation_is_locked_until_the_server_authorized_priority_window' => 'التأكيد مغلق حتى تبدأ فترة الأولوية المعتمدة من الخادم.',
			'ui.registration.review_before_confirming' => 'راجع قبل التأكيد',
			'ui.registration.weekly_timetable' => 'الجدول الأسبوعي',
			'ui.registration.back_to_edit' => 'العودة للتعديل',
			'ui.registration.confirming' => 'جارٍ التأكيد…',
			'ui.registration.submit_registration' => 'إرسال طلب التسجيل',
			'ui.registration.resolve_the_credit_capacity_or_timetable_requirement_before_confirmation' => 'عالج متطلبات الساعات أو السعة أو الجدول قبل التأكيد.',
			'ui.registration.your_gpa' => 'معدلك التراكمي',
			'ui.registration.pending_publication' => 'بانتظار النشر',
			'ui.registration.priority_tier' => 'شريحة الأولوية',
			'ui.registration.opens' => 'يفتح',
			'ui.registration.closes' => 'يغلق',
			'ui.registration.class_activity' => 'حصة',
			'ui.about.developed_and_led_by_axe_under_gt' => 'تطوير وإدارة Axe تحت مظلة GT',
			'ui.about.flutter_dart' => 'Flutter / Dart',
			'ui.about.supabase' => 'Supabase',
			'ui.about.copyright_2026_gt_all_rights_reserved' => '© 2026 GT. جميع الحقوق محفوظة.',
			'ui.about.v1_0_0' => 'v1.0.0',
			'ui.horus_app.horus' => 'Horus',
			'ui.digital_id_theme_repository.applied_health_sciences' => 'العلوم الصحية التطبيقية',
			'ui.digital_id_theme_repository.business_admin' => 'إدارة الأعمال',
			'ui.digital_id_theme_repository.dentistry' => 'طب الأسنان',
			'ui.digital_id_theme_repository.engineering' => 'الهندسة',
			'ui.digital_id_theme_repository.fine_arts' => 'الفنون الجميلة',
			'ui.digital_id_theme_repository.human_medicine' => 'الطب البشري',
			'ui.digital_id_theme_repository.languages_translation' => 'اللغات والترجمة',
			'ui.digital_id_theme_repository.pharmacy' => 'الصيدلة',
			'ui.digital_id_theme_repository.physical_therapy' => 'العلاج الطبيعي',
			'ui.digital_id_theme_repository.medical_laboratories' => 'المختبرات الطبية',
			'ui.digital_id_theme_repository.radiology_imaging' => 'الأشعة والتصوير',
			'ui.digital_id_theme_repository.respiratory_care' => 'الرعاية التنفسية',
			'ui.digital_id_theme_repository.dental_prosthetics' => 'الاستعاضة الصناعية للأسنان',
			'ui.digital_id_theme_repository.health_admin' => 'الإدارة الصحية',
			'ui.digital_id_theme_repository.management' => 'الإدارة',
			'ui.digital_id_theme_repository.accounting_en' => 'المحاسبة (بالإنجليزية)',
			'ui.digital_id_theme_repository.business_en' => 'إدارة الأعمال (بالإنجليزية)',
			'ui.digital_id_theme_repository.basic_dental_sciences' => 'علوم طب الأسنان الأساسية',
			'ui.digital_id_theme_repository.clinical_sciences' => 'العلوم السريرية',
			'ui.digital_id_theme_repository.oral_surgery' => 'جراحة الفم',
			'ui.digital_id_theme_repository.orthodontics' => 'تقويم الأسنان',
			'ui.digital_id_theme_repository.periodontology' => 'أمراض اللثة',
			'ui.digital_id_theme_repository.endodontics' => 'علاج الجذور',
			'ui.digital_id_theme_repository.architecture' => 'الهندسة المعمارية',
			'ui.digital_id_theme_repository.mechanical_eng' => 'الهندسة الميكانيكية',
			'ui.digital_id_theme_repository.electrical_eng' => 'الهندسة الكهربائية',
			'ui.digital_id_theme_repository.ai_engineering' => 'هندسة الذكاء الاصطناعي',
			'ui.digital_id_theme_repository.interior_design' => 'التصميم الداخلي',
			'ui.digital_id_theme_repository.furniture_design' => 'تصميم الأثاث',
			'ui.digital_id_theme_repository.graphic_arts' => 'الفنون الجرافيكية',
			'ui.digital_id_theme_repository.animation' => 'الرسوم المتحركة',
			'ui.digital_id_theme_repository.histology' => 'علم الأنسجة',
			'ui.digital_id_theme_repository.anatomy' => 'علم التشريح',
			'ui.digital_id_theme_repository.physiology' => 'علم وظائف الأعضاء',
			'ui.digital_id_theme_repository.microbiology' => 'علم الأحياء الدقيقة',
			'ui.digital_id_theme_repository.forensic_medicine' => 'الطب الشرعي',
			'ui.digital_id_theme_repository.public_health' => 'الصحة العامة',
			'ui.digital_id_theme_repository.english_program' => 'برنامج الإنجليزية',
			'ui.digital_id_theme_repository.german_program' => 'برنامج الألمانية',
			'ui.digital_id_theme_repository.chinese_program' => 'برنامج الصينية',
			'ui.digital_id_theme_repository.french_dept' => 'قسم الفرنسية',
			'ui.digital_id_theme_repository.translation' => 'الترجمة',
			'ui.digital_id_theme_repository.pharma_chemistry' => 'الكيمياء الصيدلية',
			'ui.digital_id_theme_repository.pharmacology' => 'علم الأدوية',
			'ui.digital_id_theme_repository.pharma_micro' => 'الأحياء الدقيقة الصيدلية',
			'ui.digital_id_theme_repository.pharma_tech' => 'التكنولوجيا الصيدلية',
			'ui.digital_id_theme_repository.internal_medicine' => 'الباطنة',
			'ui.digital_id_theme_repository.women_health' => 'صحة المرأة',
			'ui.digital_id_theme_repository.surgery_derma' => 'الجراحة والجلدية',
			'ui.digital_id_theme_repository.orthopedics' => 'جراحة العظام',
			'ui.digital_id_theme_repository.neurology' => 'طب الأعصاب',
			'ui.digital_id_theme_repository.pediatrics' => 'طب الأطفال',
			'ui.digital_id_theme_repository.biomedical_computing' => 'الحوسبة الطبية الحيوية',
			'ui.digital_id_theme_repository.data_science' => 'علم البيانات',
			'ui.digital_id_theme_repository.robotics' => 'الروبوتات',
			'ui.formats.section_seats' => ({required Object value1, required Object value2}) => '${value1} (${value2} مقعدًا)',
			'ui.formats.duration_minutes' => ({required Object value}) => '${value} دقيقة',
			'ui.formats.selected_time' => ({required Object value1, required Object value2}) => 'المحدد: ${value1}–${value2}',
			'ui.formats.opens_at' => ({required Object value}) => 'الفتح: ${value}',
			'ui.formats.closes_at' => ({required Object value}) => 'الإغلاق: ${value}',
			'ui.formats.priority_tier' => ({required Object value}) => 'الشريحة ${value}',
			'ui.formats.unavailable_time' => ({required Object value1, required Object value2}) => 'غير متاح · ${value1}–${value2}',
			'ui.formats.out_of' => ({required Object value}) => 'من ${value}',
			'ui.formats.student_count' => ({required Object value}) => '${value} طالبًا',
			'ui.formats.staff_action' => ({required Object value}) => 'إجراء: ${value}',
			'ui.formats.invoice_amount' => ({required Object value}) => '${value} ج.م.',
			'ui.formats.student_identifier' => ({required Object value}) => 'الرقم: ${value}',
			'ui.formats.file_size_bytes' => ({required Object value}) => '${value} بايت',
			'ui.formats.file_size_kibibytes' => ({required Object value}) => '${value} كيبيبايت',
			'ui.formats.balance_amount' => ({required Object value}) => '${value} ج.م.',
			'ui.formats.registration_window_date_time' => ({required Object date, required Object time}) => '${date}، ${time}',
			'ui.formats.registration_opens_in' => ({required Object value}) => 'يفتح التسجيل بعد ${value}',
			'ui.formats.priority_opens_in' => ({required Object value}) => 'يفتح التسجيل ذو الأولوية بعد ${value}',
			'ui.formats.remaining_seats' => ({required Object value}) => '${value} مقعدًا متاحًا',
			'ui.formats.selected_credits' => ({required Object value1, required Object value2, required Object minimum}) => 'الساعات المختارة: ${value1} من ${value2} (الحد الأدنى ${minimum})',
			'ui.formats.semester_label' => ({required Object value}) => 'الفصل الدراسي: ${value}',
			'ui.formats.selected_group_section' => ({required Object value1, required Object value2}) => 'المجموعة الرئيسية: ${value1}  •  الشعبة: ${value2}',
			'ui.formats.allowed_credits' => ({required Object minimum, required Object maximum, required Object selected}) => 'الساعات المسموحة: من ${minimum} إلى ${maximum}  •  المختارة: ${selected}',
			'ui.formats.capacity_remaining' => ({required Object value1, required Object value2, required Object value3}) => 'السعة: ${value1}/${value2}  •  المتاح: ${value3} مقعدًا',
			'ui.formats.course_registration_summary' => ({required Object value1, required Object value2, required Object value3, required Object value4, required Object value5}) => '${value1} — ${value2} (${value3} ساعة) · ${value4}/${value5}',
			'ui.formats.credit_hours' => ({required Object value}) => '${value} ساعة معتمدة',
			'ui.formats.prerequisite_required' => ({required Object value1, required Object value2}) => '🔒 متطلب: ${value1} — ${value2}',
			'ui.formats.professor_name' => ({required Object value}) => 'الأستاذ: ${value}',
			'ui.formats.teaching_assistant_name' => ({required Object value}) => 'المعيد: ${value}',
			'ui.formats.system_alert' => ({required Object value}) => 'تنبيه النظام: ${value}',
			'ui.horus_top_bar.h' => 'H',
			'ui.privacy.collection.title' => 'المعلومات التي نجمعها',
			'ui.privacy.collection.content' => 'نجمع معلومات شخصية تشمل الاسم والبريد الإلكتروني ورقم الطالب/الموظف ورقم الهاتف والسجلات الأكاديمية. هذه البيانات ضرورية لتقديم خدمات الجامعة من خلال تطبيق بوابة حورس.',
			'ui.privacy.usage.title' => 'كيف نستخدم بياناتك',
			'ui.privacy.usage.content' => 'تُستخدم معلوماتك لـ: إدارة سجلاتك الأكاديمية، تسهيل تسجيل المقررات والقبول، معالجة المعاملات المالية، إرسال إشعارات حول الأحداث الأكاديمية، وتوفير الوصول إلى موارد الجامعة.',
			'ui.privacy.security.title' => 'أمان البيانات',
			'ui.privacy.security.content' => 'نطبق معايير أمان عالية تشمل التشفير والمصادقة الآمنة عبر Supabase وأمان مستوى الصفوف على جميع جداول قاعدة البيانات. يتم تخزين بياناتك بشكل آمن ويُقيّد الوصول بناءً على دورك.',
			'ui.privacy.sharing.title' => 'مشاركة البيانات',
			'ui.privacy.sharing.content' => 'لا نبيع أو نشارك معلوماتك الشخصية مع أطراف خارجية. قد تتم مشاركة بياناتك مع موظفي الجامعة المخولين (الأساتذة، الإدارة) فقط حسب الضرورة لتقديم الخدمات الأكاديمية.',
			'ui.privacy.rights.title' => 'حقوقك',
			'ui.privacy.rights.content' => 'لديك الحق في: عرض بياناتك الشخصية، طلب التصحيحات، تصدير بياناتك، وطلب حذف حسابك. تواصل مع إدارة الجامعة لأي طلبات متعلقة بالبيانات.',
			'ui.privacy.contact.title' => 'تواصل معنا',
			'ui.privacy.contact.content' => 'للاستفسارات المتعلقة بالخصوصية، تواصل معنا على: privacy@horus.edu.eg\nجامعة حورس\nالحرية، القاهرة، مصر',
			'ui.privacy.copyright' => '© 2026 جامعة حورس',
			'ui.route_recovery.message' => 'يجب فتح هذا الرابط من داخل حورس.',
			'ui.route_recovery.return_to_horus' => 'العودة إلى حورس',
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
			'academic_catalog.title' => 'الدليل الأكاديمي',
			'academic_catalog.departments' => 'الأقسام',
			'academic_catalog.programs' => 'التخصصات والبرامج',
			'academic_catalog.department' => 'قسم علمي',
			'academic_catalog.program' => 'برنامج أكاديمي',
			'academic_catalog.specialization' => 'تخصص',
			'academic_catalog.track' => 'مسار أكاديمي',
			'academic_catalog.faculties' => 'الكليات',
			'academic_catalog.placeholder' => 'صورة توضيحية مؤقتة',
			'academic_catalog.local_notice' => 'تصفح المعلومات الأكاديمية المنشورة. لا يؤكد الدليل القبول الحالي ولا يغير القيد الدراسي.',
			'academic_catalog.unconfirmed' => 'تفاصيل لم يتم التحقق منها بعد',
			'academic_catalog.empty_departments' => 'لا تتوفر معلومات موثقة عن الأقسام حتى الآن.',
			'academic_catalog.empty_programs' => 'لا تتوفر معلومات موثقة عن التخصصات أو البرامج لهذا الاختيار.',
			'academic_catalog.no_results' => 'لا توجد نتائج أكاديمية مطابقة.',
			'academic_catalog.sources' => 'المصادر الأكاديمية',
			'academic_catalog.faculty_parent' => 'الكلية',
			'academic_catalog.department_parent' => 'القسم المشرف',
			'academic_catalog.overview' => 'نظرة عامة',
			'academic_catalog.curriculum' => 'الخطة والتفاصيل الأكاديمية',
			'academic_catalog.curriculum_missing' => 'لا تتوفر في دليل التصفح خطة دراسية أو متطلبات مقررات أو تفاصيل تشغيلية تم التحقق منها.',
			'academic_catalog.documented' => 'موثق في المصدر',
			'academic_catalog.historical' => 'لائحة تاريخية؛ الإتاحة الحالية غير مؤكدة',
			'academic_catalog.admissionListed' => 'مدرج في القبول؛ التشغيل غير مؤكد',
			'academic_catalog.structureUnconfirmed' => 'الهيكل الأكاديمي يحتاج إلى تأكيد',
			'academic_catalog.view_directory' => 'فتح الدليل',
			'academic_catalog.faculty_programs' => 'تصفح جميع برامج الكلية',
			'academic_catalog.source_local' => 'لائحة أكاديمية قدمها المستخدم',
			'academic_catalog.relationship' => 'الارتباط الأكاديمي',
			'academic_catalog.notes.nursing_unknown' => 'كلية التمريض مدرجة في قائمة القبول. لم يتم تأكيد أسماء الأقسام أو البرامج أو الحالة التشغيلية.',
			'academic_catalog.notes.engineering_structure' => 'تختلف تقسيمات الأقسام بين المصادر الرسمية للهندسة. يتبع هذا المجال قائمة الأقسام، ويحتاج تقسيم إعلان التوظيف الأحدث إلى تأكيد.',
			'academic_catalog.notes.business_offerings' => 'تعرض التخصصات الدراسية المنشورة. لم يتم التحقق بشكل مستقل من القبول أو التشغيل الحالي لكل تخصص.',
			'academic_catalog.notes.regulation_supervision' => 'إشراف القسم موثق في اللائحة المقدمة لعام 2024، الصفحة 5. لا يؤكد ذلك القبول الحالي.',
			'academic_catalog.notes.arts_offerings' => 'توثق صفحة الدرجات هذا البرنامج، بينما تعرض الأسئلة الشائعة عددًا أقل من البرامج النشطة. يلزم تأكيد التشغيل الحالي.',
			'academic_catalog.notes.spanish_offering' => 'تظهر اللغة الإسبانية في خيارات التقديم لعام 2026–2027. لم يتم تأكيد الارتباط بقسم رسمي أو التفاصيل التشغيلية.',
			'academic_catalog.notes.arabic_department' => 'تظهر العربية كاسم قسم في دليل أعضاء هيئة التدريس. لم يتم تأكيد وضعه كقسم رسمي أو وجود برنامج دراسي له.',
			_ => null,
		} ?? switch (path) {
			'academic_catalog.knowledge_areas' => 'مجالات المعرفة',
			'academic_catalog.practical_skills' => 'المهارات العملية',
			'academic_catalog.learning_activities' => 'أمثلة لأنشطة التعلم',
			'academic_catalog.career_directions' => 'المسارات المهنية',
			'academic_catalog.educational_note' => 'عرض تعليمي من HORUS. تصف هذه الموضوعات المجال العلمي، ولا تمثل خطة دراسية رسمية أو نتيجة مهنية مضمونة.',
			'resource_errors.unauthorized' => 'تعذر التحقق من تسجيل الدخول. يرجى تسجيل الدخول مرة أخرى.',
			'resource_errors.forbidden' => 'ليس لديك إذن لإكمال هذا الإجراء.',
			'resource_errors.notFound' => 'تعذر العثور على المعلومات المطلوبة.',
			'resource_errors.validation' => 'بعض المعلومات غير صحيحة. راجعها وحاول مجددًا.',
			'resource_errors.conflict' => 'يتعارض هذا التغيير مع السجل الحالي. حدّث الصفحة وحاول مجددًا.',
			'resource_errors.network' => 'حدث خطأ في الشبكة. تحقق من الاتصال وحاول مجددًا.',
			'resource_errors.rateLimited' => 'طلبات كثيرة جدًا. انتظر قليلًا وحاول مجددًا.',
			'resource_errors.server' => 'الخدمة غير متاحة مؤقتًا. حاول مجددًا لاحقًا.',
			'resource_errors.unknown' => 'حدث خطأ. يرجى المحاولة مجددًا.',
			'resource_errors.invalid_repository' => ({required Object label}) => 'معرّف ${label} في المستودع غير صالح.',
			'resource_errors.invalid_limit' => 'حد النتائج غير صالح.',
			'resource_errors.invalid_page' => 'نطاق الصفحة غير صالح.',
			'resource_errors.record_missing' => 'تعذر العثور على السجل المطلوب.',
			'resource_errors.invalid_link_duration' => 'مدة رابط الملف غير صالحة.',
			'resource_errors.course_file_unavailable' => 'ملف المقرر هذا غير متاح.',
			'resource_errors.upload_failed' => 'تعذر إكمال رفع الملف.',
			'resource_errors.unknown_name' => 'غير معروف',
			'resource_errors.identifier_table' => 'الجدول',
			'resource_errors.identifier_filter_column' => 'عمود التصفية',
			'resource_errors.identifier_order_column' => 'عمود الترتيب',
			'resource_errors.identifier_storage_bucket' => 'حاوية التخزين',
			'registration_failures.registrationClosed' => 'التسجيل مغلق.',
			'registration_failures.priorityWindowNotOpen' => 'لم يبدأ التسجيل ذي الأولوية بعد.',
			'registration_failures.prerequisiteMissing' => 'لم يتحقق متطلب سابق مطلوب.',
			'registration_failures.belowMinimumCredits' => 'الساعات المختارة أقل من الحد الأدنى المسموح.',
			'registration_failures.belowPolicyMinimum' => ({required Object credits}) => 'اختر ما لا يقل عن ${credits} من الساعات المعتمدة.',
			'registration_failures.abovePolicyMaximum' => ({required Object credits}) => 'لا تختر أكثر من ${credits} من الساعات المعتمدة.',
			'registration_failures.aboveMaximumCredits' => 'تتجاوز المقررات المختارة الحد المسموح لساعاتك المعتمدة.',
			'registration_failures.sectionFull' => 'لا توجد أماكن متبقية في هذه الشعبة.',
			'registration_failures.groupMismatch' => 'المجموعة الرئيسية المختارة لم تعد متاحة.',
			'registration_failures.sectionMismatch' => 'الشعبة المختارة لم تعد متاحة.',
			'registration_failures.scheduleConflict' => 'يحتوي الجدول المنشور على تعارض. تواصل مع شؤون الطلاب.',
			'registration_failures.alreadyRegistered' => 'تم تثبيت تسجيلك لهذا الفصل الدراسي بالفعل.',
			'registration_failures.courseUnavailable' => 'مقرر واحد أو أكثر من المقررات المختارة غير متاح.',
			'registration_failures.unauthorized' => 'يرجى تسجيل الدخول مجددًا للمتابعة.',
			'registration_failures.forbidden' => 'ليس لديك إذن لإكمال التسجيل.',
			'registration_failures.conflict' => 'تغير التسجيل. حدّث الصفحة وراجع اختيارك.',
			'registration_failures.network' => 'تحقق من اتصالك وحاول مجددًا.',
			'registration_failures.unknown' => 'تعذر إكمال التسجيل. حاول مجددًا.',
			'access.permission_requests' => 'طلبات الصلاحيات',
			'access.permission_requests_empty' => 'لا توجد لديك طلبات صلاحيات.',
			'access.permission_request_draft' => 'مسودة',
			'access.permission_request_submitted' => 'تم الإرسال',
			'access.permission_request_withdrawn' => 'مسحوب',
			'access.permission_request_expired' => 'منتهي الصلاحية',
			'access.role_parent_add_for' => ({required Object role}) => 'إضافة ${role} بصفته دورًا أصلًا',
			'access.role_parent_remove_for' => ({required Object role}) => 'إزالة ${role} من الأدوار الأصل',
			'access.role_hierarchy' => 'توارث الأدوار',
			'access.role_parent_empty' => 'لا توجد أدوار أصل مؤهلة في هذا النطاق.',
			'access.role_parent_inherited' => 'موروث',
			'access.role_parent_add' => 'إضافة دور أصل',
			'access.role_parent_remove' => 'إزالة دور أصل',
			'access.role_catalog' => 'دليل الأدوار',
			'access.role_catalog_empty' => 'لا توجد تعريفات للأدوار في هذا النطاق.',
			'access.role_catalog_next' => 'الصفحة التالية',
			'access.role_catalog_previous' => 'الصفحة السابقة',
			'access.role_catalog_active' => 'نشط',
			'access.role_catalog_inactive' => 'غير نشط',
			'access.transfer_title' => 'نقل ملكية المنصة',
			'access.transfer_request' => 'طلب نقل الملكية',
			'access.transfer_accept' => 'قبول الملكية',
			'access.transfer_cancel' => 'إلغاء النقل',
			'access.transfer_request_description' => 'أدخل معرّف الحساب المتحقق منه للمستلم المقصود. يجب على المستلم قبول الطلب بعد التحقق من تطبيق المصادقة.',
			'access.transfer_accept_description' => 'عند القبول تصبح مالك النظام وتنتهي سلطة المالك السابق على المنصة.',
			'access.transfer_cancel_description' => 'لن يتمكن المستلم من قبول هذا الطلب بعد الآن.',
			'access.transfer_account_id' => 'معرّف حساب المستلم',
			'access.transfer_account_invalid' => 'أدخل معرّفًا صالحًا لحساب آخر.',
			'access.transfer_incoming' => 'طلب نقل وارد',
			'access.transfer_outgoing' => 'طلب نقل صادر',
			'access.transfer_pending' => 'بانتظار المستلم',
			'access.transfer_accepted' => 'تم القبول',
			'access.transfer_cancelled' => 'تم الإلغاء',
			'access.transfer_expired' => 'انتهت الصلاحية',
			'access.transfer_deadline' => ({required Object date}) => 'تنتهي الصلاحية في ${date}',
			'access.verify_authenticator' => 'التحقق من تطبيق المصادقة',
			'access.authenticator' => 'تطبيق المصادقة',
			'access.authenticator_code' => 'رمز تطبيق المصادقة',
			'access.no_verified_authenticator' => 'لا يتوفر تطبيق مصادقة مُتحقق منه لهذا الحساب.',
			'access.authenticator_failed' => 'تعذر التحقق. جرّب رمزًا جديدًا.',
			'access.create_role' => 'إنشاء دور',
			'access.create_role_inactive_description' => 'تظل الأدوار الجديدة غير مفعّلة حتى اعتمادها وتعيينها بشكل منفصل.',
			'access.technical_authority' => 'السلطة التقنية',
			'access.academic_authority' => 'السلطة الأكاديمية',
			'access.role_domain' => 'مجال السلطة',
			'access.role_code' => 'معرّف الدور',
			'access.role_code_invalid' => 'استخدم ٢ إلى ٦٣ حرفًا إنجليزيًا صغيرًا أو رقمًا أو شرطة سفلية، وابدأ بحرف. اختر اسمًا غير system_owner.',
			'access.role_created' => 'تم إنشاء الدور غير المفعّل.',
			'access.role_step_up_required' => 'يتطلب إنشاء الأدوار جلسة تم التحقق من تطبيق المصادقة فيها مؤخرًا.',
			'access.platform_authority' => 'سلطة المنصة',
			'access.system_owner' => 'مالك النظام',
			'access.reviewer_requests' => 'طلبات تعيين المراجعين',
			'access.no_reviewer_requests' => 'ليس لديك طلبات لتعيين مراجع.',
			'access.reviewer_request_pending' => 'مقدّم للمراجعة',
			'access.reviewer_request_withdrawn' => 'تم السحب',
			'access.withdraw_title' => 'سحب الطلب',
			'access.withdraw_confirmation' => 'هل تريد سحب طلب التعيين هذا؟',
			'access.withdraw_failed' => 'تعذّر سحب الطلب. حاول مرة أخرى.',
			'access.previous_requests' => 'الطلبات السابقة',
			'access.next_requests' => 'الطلبات التالية',
			'access.title' => 'صلاحياتي',
			'access.subtitle' => 'أدوار حسابك الحالية ومفاتيح الصلاحيات.',
			'access.roles_title' => 'أدوار الحساب',
			'access.permissions_title' => 'مفاتيح الصلاحيات الحالية',
			'access.scope_title' => 'كيف يعمل الوصول',
			'access.scope_description' => 'لا تضمن أدوار الحساب ومفاتيح الصلاحيات الوصول إلى كل سجل. يتحقق الخادم من كل إجراء ونطاقه. وتتطلب السلطة الأكاديمية الرسمية أدلة مؤسسية موثقة بشكل مستقل.',
			'access.no_permissions' => 'لم يتم إرجاع مفاتيح صلاحيات لهذا الحساب.',
			'access.unavailable_title' => 'معلومات وصول الحساب غير متاحة',
			'access.unavailable_description' => 'يجب اكتمال تحميل معلومات حسابك واجتياز فحوصات الوصول الحالية.',
			'academic_projects.workspace' => 'المشاريع الأكاديمية',
			'academic_projects.new_project' => 'مشروع جديد',
			'academic_projects.edit_project' => 'تعديل المسودة',
			'academic_projects.available' => 'المشاريع المتاحة',
			'academic_projects.myTeams' => 'فرقي',
			'academic_projects.invitations' => 'الدعوات',
			'academic_projects.manage' => 'إدارة المشاريع',
			'academic_projects.search' => 'ابحث باسم المشروع أو المادة',
			'academic_projects.project_kind' => 'نوع المشروع',
			'academic_projects.all_types' => 'كل الأنواع',
			'academic_projects.kind_course' => 'مشروع مادة',
			'academic_projects.kind_specialization' => 'مشروع تخصص',
			'academic_projects.kind_graduation' => 'مشروع تخرج',
			'academic_projects.kind_general' => 'مشروع عام',
			'academic_projects.study_level' => 'المستوى الدراسي',
			'academic_projects.team_size' => 'عدد أعضاء الفريق',
			'academic_projects.same_section' => 'نفس الجروب والسكشن',
			'academic_projects.same_group' => 'نفس الجروب',
			'academic_projects.same_specialization' => 'نفس التخصص',
			'academic_projects.same_college' => 'نفس الكلية',
			'academic_projects.team_scope' => 'نطاق اختيار الأعضاء',
			'academic_projects.team_rules' => 'شروط تكوين الفريق',
			'academic_projects.min_members' => 'الحد الأدنى للأعضاء',
			'academic_projects.max_members' => 'الحد الأقصى للأعضاء',
			'academic_projects.team_deadline' => 'آخر موعد لتكوين الفريق',
			'academic_projects.submission_deadline' => 'آخر موعد للتسليم',
			'academic_projects.opens_at' => 'موعد الفتح',
			'academic_projects.deadlines' => 'المواعيد النهائية',
			'academic_projects.no_term' => 'لم يُحدد فصل دراسي نشط.',
			'academic_projects.no_projects' => 'لا توجد مشاريع متاحة.',
			'academic_projects.no_teams' => 'لا توجد فرق حتى الآن.',
			'academic_projects.no_invitations' => 'لا توجد دعوات حتى الآن.',
			'academic_projects.refresh' => 'تحديث',
			'academic_projects.expires' => 'تنتهي في',
			'academic_projects.accept' => 'قبول',
			'academic_projects.decline' => 'رفض',
			'academic_projects.title_en' => 'العنوان بالإنجليزية',
			'academic_projects.title_ar' => 'العنوان بالعربية',
			'academic_projects.description' => 'الوصف',
			'academic_projects.academic_scope' => 'النطاق الأكاديمي',
			'academic_projects.course' => 'المادة',
			'academic_projects.department' => 'القسم',
			'academic_projects.program' => 'التخصص',
			'academic_projects.all_programs' => 'كل التخصصات المؤهلة',
			'academic_projects.requirements' => 'المتطلبات والتعليمات',
			'academic_projects.deliverables' => 'التسليمات المطلوبة',
			'academic_projects.deliverable_title' => 'اسم التسليم',
			'academic_projects.deliverable_type' => 'نوع التسليم',
			'academic_projects.type_text' => 'نص',
			'academic_projects.type_link' => 'رابط HTTPS',
			'academic_projects.type_file' => 'ملف',
			'academic_projects.required_field' => 'إلزامي',
			'academic_projects.optional' => 'اختياري',
			'academic_projects.add_deliverable' => 'إضافة تسليم',
			'academic_projects.remove' => 'إزالة',
			'academic_projects.rubric' => 'معايير التقييم',
			'academic_projects.criterion' => 'معيار التقييم',
			'academic_projects.points' => 'الدرجة القصوى',
			'academic_projects.add_criterion' => 'إضافة معيار تقييم',
			'academic_projects.invalid_configuration' => 'تحقق من النطاق والأعداد والدرجات وترتيب المواعيد.',
			'academic_projects.save_draft' => 'حفظ المسودة',
			'academic_projects.project_details' => 'تفاصيل المشروع',
			'academic_projects.publish' => 'نشر المشروع',
			'academic_projects.close_project' => 'إغلاق المشروع',
			'academic_projects.cancel_project' => 'إلغاء المشروع',
			'academic_projects.confirm_action' => 'أكد هذه العملية قبل المتابعة.',
			'academic_projects.none' => 'لا يوجد',
			'academic_projects.create_team' => 'إنشاء فريق',
			'academic_projects.create_team_help' => 'أنشئ فريقك ثم ادعُ الطلاب المؤهلين بالرقم الجامعي.',
			'academic_projects.team_registration_closed' => 'فترة تكوين الفرق مغلقة.',
			'academic_projects.team_name' => 'اسم الفريق',
			'academic_projects.minimum_met' => 'تم الوصول إلى الحد الأدنى للأعضاء.',
			'academic_projects.minimum_not_met' => 'يلزم قبول أعضاء إضافيين.',
			'academic_projects.leader' => 'قائد الفريق',
			'academic_projects.transfer_leader' => 'نقل قيادة الفريق',
			'academic_projects.remove_member' => 'إزالة عضو',
			'academic_projects.invite_help' => 'أدخل الأرقام الجامعية بدقة، وافصل بينها بفاصلة أو سطر جديد. الدعوات لا تحجز مقاعد.',
			'academic_projects.student_numbers' => 'الأرقام الجامعية',
			'academic_projects.send_invites' => 'إرسال الدعوات',
			'academic_projects.invalid_student_numbers' => 'أدخل من 1 إلى 20 رقمًا جامعيًا.',
			'academic_projects.team_full' => 'الفريق مكتمل العدد.',
			'academic_projects.lock' => 'اعتماد الفريق وإغلاق التكوين',
			'academic_projects.disband' => 'حل الفريق',
			'academic_projects.leave' => 'مغادرة الفريق',
			'academic_projects.revoke_invite' => 'إلغاء الدعوة',
			'academic_projects.teams' => 'الفرق',
			'academic_projects.submissions' => 'التسليمات',
			'academic_projects.no_submissions' => 'لا توجد تسليمات حتى الآن.',
			'academic_projects.submit' => 'تسليم المشروع',
			'academic_projects.submit_revision' => 'تسليم إصدار جديد',
			'academic_projects.version' => 'الإصدار',
			'academic_projects.grade' => 'الدرجة',
			'academic_projects.review' => 'مراجعة وتقييم التسليم',
			'academic_projects.feedback' => 'ملاحظات التقييم',
			'academic_projects.invalid_score' => 'أدخل درجة ضمن الحد المسموح.',
			'academic_projects.https_required' => 'أدخل رابط HTTPS صالحًا.',
			'academic_projects.file_not_available' => 'رفع الملفات المطلوبة غير متاح بعد. تواصل مع مشرف المشروع.',
			'academic_projects.status_draft' => 'مسودة',
			'academic_projects.status_published' => 'منشور',
			'academic_projects.status_closed' => 'مغلق',
			'academic_projects.status_cancelled' => 'ملغى',
			'academic_projects.status_forming' => 'قيد التكوين',
			'academic_projects.status_locked' => 'معتمد',
			'academic_projects.status_submitted' => 'تم التسليم',
			'academic_projects.status_disbanded' => 'تم حل الفريق',
			'academic_projects.status_pending' => 'قيد الانتظار',
			'academic_projects.status_accepted' => 'تم القبول',
			'academic_projects.status_declined' => 'تم الرفض',
			'academic_projects.status_revoked' => 'ملغاة أو لم تعد مؤهلة',
			'academic_projects.status_expired' => 'منتهية',
			'academic_projects.status_unavailable' => 'الطالب غير متاح أو غير مؤهل',
			'academic_projects.status_rate_limited' => 'تم بلوغ حد الدعوات',
			'registration_receipt.request_submitted' => 'تم إرسال طلب التسجيل',
			'registration_receipt.checking_request' => 'جارٍ التحقق من استلام الطلب. لا تُرسل طلبًا آخر.',
			'registration_receipt.schedule_confirmed' => 'تم اعتماد الجدول',
			'registration_receipt.schedule_waiting_payment' => 'اختيار الجدول بانتظار دفع الفاتورة.',
			'registration_receipt.schedule_payment_review' => 'الجدول مقفل حتى انتهاء مراجعة الدفع.',
			'registration_receipt.schedule_finalization' => 'تم استلام الدفع؛ بانتظار اعتماد الجدول النهائي.',
			'registration_receipt.schedule_hold_expired' => 'انتهت مهلة حجز الجدول؛ طلب التسجيل الحالي ما زال مقفلًا.',
			'registration_receipt.course_selection' => 'اختيار المواد',
			'registration_receipt.selection_locked' => 'الاختيارات المرسلة مقفلة لهذا الفصل الدراسي.',
			'registration_receipt.timetable_selection' => 'اختيار الجدول',
			'registration_receipt.hold_help' => 'تواصل مع الشؤون الأكاديمية لمعالجة الفاتورة وطلب التسجيل الحالي قبل أي إجراء آخر.',
			'registration_receipt.view_invoice' => 'عرض الفاتورة',
			'registration_receipt.check_status' => 'التحقق من حالة التسجيل',
			'registration_receipt.request_details' => 'تفاصيل طلب التسجيل المرسل',
			'registration_receipt.credit_price' => 'سعر الساعة المعتمدة',
			'registration_receipt.submitted_at' => 'تاريخ إرسال الطلب',
			'registration_receipt.hold_expires' => 'انتهاء مهلة الحجز',
			'registration_receipt.submitted_courses' => 'المواد المرسلة',
			_ => null,
		};
	}
}
