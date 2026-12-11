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
class TranslationsZh extends Translations with BaseTranslations<AppLocale, Translations> {
	/// You can call this constructor and build your own translation instance of this locale.
	/// Constructing via the enum [AppLocale.build] is preferred.
	TranslationsZh({Map<String, Node>? overrides, PluralResolver? cardinalResolver, PluralResolver? ordinalResolver, TranslationMetadata<AppLocale, Translations>? meta})
		: assert(overrides == null, 'Set "translation_overrides: true" in order to enable this feature.'),
		  $meta = meta ?? TranslationMetadata(
		    locale: AppLocale.zh,
		    overrides: overrides ?? {},
		    cardinalResolver: cardinalResolver,
		    ordinalResolver: ordinalResolver,
		  ),
		  super(cardinalResolver: cardinalResolver, ordinalResolver: ordinalResolver) {
		super.$meta.setFlatMapFunction($meta.getTranslation); // copy base translations to super.$meta
		$meta.setFlatMapFunction(_flatMapFunction);
	}

	/// Metadata for the translations of <zh>.
	@override final TranslationMetadata<AppLocale, Translations> $meta;

	/// Access flat map
	@override dynamic operator[](String key) => $meta.getTranslation(key) ?? super.$meta.getTranslation(key);

	late final TranslationsZh _root = this; // ignore: unused_field

	@override 
	TranslationsZh $copyWith({TranslationMetadata<AppLocale, Translations>? meta}) => TranslationsZh(meta: meta ?? this.$meta);

	// Translations
	@override late final _TranslationsRegistrationGroupEditorZh registration_group_editor = _TranslationsRegistrationGroupEditorZh._(_root);
	@override late final _TranslationsCommonZh common = _TranslationsCommonZh._(_root);
	@override late final _TranslationsNavigationZh navigation = _TranslationsNavigationZh._(_root);
	@override late final _TranslationsWelcomeZh welcome = _TranslationsWelcomeZh._(_root);
	@override late final _TranslationsOnboardingZh onboarding = _TranslationsOnboardingZh._(_root);
	@override late final _TranslationsAuthZh auth = _TranslationsAuthZh._(_root);
	@override late final _TranslationsHomeZh home = _TranslationsHomeZh._(_root);
	@override late final _TranslationsSettingsZh settings = _TranslationsSettingsZh._(_root);
	@override late final _TranslationsCollegesZh colleges = _TranslationsCollegesZh._(_root);
	@override late final _TranslationsTranscriptZh transcript = _TranslationsTranscriptZh._(_root);
	@override late final _TranslationsAcademicProgressZh academic_progress = _TranslationsAcademicProgressZh._(_root);
	@override late final _TranslationsGradesZh grades = _TranslationsGradesZh._(_root);
	@override late final _TranslationsSubjectResultsZh subject_results = _TranslationsSubjectResultsZh._(_root);
	@override late final _TranslationsActionPlanZh action_plan = _TranslationsActionPlanZh._(_root);
	@override late final _TranslationsCoursesZh courses = _TranslationsCoursesZh._(_root);
	@override late final _TranslationsCourseWorkspaceZh course_workspace = _TranslationsCourseWorkspaceZh._(_root);
	@override late final _TranslationsScheduleZh schedule = _TranslationsScheduleZh._(_root);
	@override late final _TranslationsExamScheduleZh exam_schedule = _TranslationsExamScheduleZh._(_root);
	@override late final _TranslationsAttendanceZh attendance = _TranslationsAttendanceZh._(_root);
	@override late final _TranslationsRegistrationZh registration = _TranslationsRegistrationZh._(_root);
	@override late final _TranslationsPaymentZh payment = _TranslationsPaymentZh._(_root);
	@override late final _TranslationsInvoicesZh invoices = _TranslationsInvoicesZh._(_root);
	@override late final _TranslationsNotificationsZh notifications = _TranslationsNotificationsZh._(_root);
	@override late final _TranslationsSupportZh support = _TranslationsSupportZh._(_root);
	@override late final _TranslationsSecurityZh security = _TranslationsSecurityZh._(_root);
	@override late final _TranslationsTutorialsZh tutorials = _TranslationsTutorialsZh._(_root);
	@override late final _TranslationsForumsZh forums = _TranslationsForumsZh._(_root);
	@override late final _TranslationsFeedZh feed = _TranslationsFeedZh._(_root);
	@override late final _TranslationsStaffRatingsZh staff_ratings = _TranslationsStaffRatingsZh._(_root);
	@override late final _TranslationsProfessorZh professor = _TranslationsProfessorZh._(_root);
	@override late final _TranslationsRolesZh roles = _TranslationsRolesZh._(_root);
	@override late final _TranslationsAcademicZh academic = _TranslationsAcademicZh._(_root);
	@override late final _TranslationsEnrollmentZh enrollment = _TranslationsEnrollmentZh._(_root);
	@override late final _TranslationsSharedZh shared = _TranslationsSharedZh._(_root);
	@override late final _TranslationsStudentsZh students = _TranslationsStudentsZh._(_root);
	@override late final _TranslationsExtractedZh extracted = _TranslationsExtractedZh._(_root);
	@override late final _TranslationsMessagingZh messaging = _TranslationsMessagingZh._(_root);
	@override late final _TranslationsGlassUiZh glass_ui = _TranslationsGlassUiZh._(_root);
	@override late final _TranslationsUiZh ui = _TranslationsUiZh._(_root);
	@override late final _TranslationsReferenceCopyZh reference_copy = _TranslationsReferenceCopyZh._(_root);
	@override late final _TranslationsAcademicCatalogZh academic_catalog = _TranslationsAcademicCatalogZh._(_root);
	@override late final _TranslationsResourceErrorsZh resource_errors = _TranslationsResourceErrorsZh._(_root);
	@override late final _TranslationsRegistrationFailuresZh registration_failures = _TranslationsRegistrationFailuresZh._(_root);
	@override late final _TranslationsAccessZh access = _TranslationsAccessZh._(_root);
	@override late final _TranslationsAcademicProjectsZh academic_projects = _TranslationsAcademicProjectsZh._(_root);
	@override late final _TranslationsRegistrationReceiptZh registration_receipt = _TranslationsRegistrationReceiptZh._(_root);
}

// Path: registration_group_editor
class _TranslationsRegistrationGroupEditorZh extends TranslationsRegistrationGroupEditorEn {
	_TranslationsRegistrationGroupEditorZh._(TranslationsZh root) : this._root = root, super.internal(root);

	final TranslationsZh _root; // ignore: unused_field

	// Translations
	@override String get edit_allocations => '编辑名额分配';
	@override String get confirm_allocations => '保存此名额分配吗？';
	@override String get allocations_saved => '名额分配已保存。';
	@override String get capacity_below_occupancy => '容量小于已占用或已预留的名额。';
	@override String get allocations_unavailable => '无法保存名额分配。';
	@override String get edit_seats_help => '设置每个小节的容量。保留各组和小节的独立性。';
	@override String section({required Object number}) => '分组 ${number}';
	@override String remove_section({required Object number}) => '移除分组 ${number}';
	@override String get section_name => '分组名称';
	@override String get section_capacity => '分组容量';
	@override String get sections => '分组';
	@override String get section_help => '添加主组下的分组并分配所有可用名额。';
	@override String get add_section => '添加分组';
	@override String get split_evenly => '尽量均分';
	@override String allocation({required Object allocated, required Object total}) => '已分配名额：${allocated} / ${total}';
	@override String get confirm => '要按所显示的分组和容量创建此主组吗？';
	@override String get created => '已创建主组。';
	@override String get issue_groupName => '请输入 1 至 100 个字符的主组名称。';
	@override String get issue_groupCapacity => '请输入正整数作为主组容量。';
	@override String get issue_sectionCount => '请添加 1 至 20 个分组。';
	@override String get issue_sectionName => '请为每个分组输入 1 至 100 个字符的名称。';
	@override String get issue_duplicateSection => '各分组的名称不得重复。';
	@override String get issue_sectionCapacity => '请为每个分组输入正整数作为容量。';
	@override String get issue_capacityTotal => '各分组容量之和必须等于主组容量。';
}

// Path: common
class _TranslationsCommonZh extends TranslationsCommonEn {
	_TranslationsCommonZh._(TranslationsZh root) : this._root = root, super.internal(root);

	final TranslationsZh _root; // ignore: unused_field

	// Translations
	@override String get close => '关闭';
	@override String get cancel => '取消';
	@override String get confirm => '确认';
	@override String get save => '保存';
	@override String get back => '返回';
}

// Path: navigation
class _TranslationsNavigationZh extends TranslationsNavigationEn {
	_TranslationsNavigationZh._(TranslationsZh root) : this._root = root, super.internal(root);

	final TranslationsZh _root; // ignore: unused_field

	// Translations
	@override String get more => '更多';
	@override String get university => '大学';
	@override String get feed => '动态';
	@override String get messages => '消息';
	@override String get courses => '课程';
	@override String get university_academic => '学术事务';
	@override String get university_services => '服务';
	@override String get university_operations => '机构运营';
	@override String get profile_identity => '身份';
	@override String get profile_settings => '设置';
	@override String get profile_security => '安全';
	@override String get profile_help => '帮助';
	@override String get view_profile => '个人资料';
	@override String get digital_id => '数字证件';
	@override String get active_sessions => '活动会话';
	@override String get about => '关于';
	@override String get app_navigation => '主导航';
	@override String get destination_unavailable => '当前权限无法访问此区域。';
	@override String get advisor_assignments => '学业导师分配';
	@override String get university_academic_records => '学业记录';
	@override String get university_finance => '财务';
	@override String get university_directory => '学院与院系';
	@override String get university_scheduling => _root.academic.schedule_builder;
	@override String get workspace => '我的工作区';
	@override String get workspaceIntro => '围绕您的角色组织大学服务。';
	@override String get workspaceHint => '选择工作区。服务根据您的实际权限显示。';
	@override String get studentSpace => '学生工作区';
	@override String get teachingSpace => '教学工作区';
	@override String get advisingSpace => '学业指导';
	@override String get administrationSpace => '教务管理';
	@override String get registrationSpace => '课程注册';
	@override String get account => '账户';
	@override String get expand => '展开导航';
	@override String get collapse => '收起导航';
	@override String get quickSearch => '跳转页面';
	@override String get searchHint => '查找页面或服务…';
	@override String get communicationIntro => '更清晰地沟通。';
	@override String get communicationHint => '探索您有权访问的讨论与论坛。';
	@override String get forums => '大学论坛';
	@override String get openForums => '浏览论坛';
	@override String get overview => '概览';
	@override String get yourServices => '可用服务';
	@override String get navigation => '主导航';
	@override String get homeIntro => '新的一天，新的可能。';
	@override String get homeHint => '关注大学社区的重要动态。';
	@override String get noServices => '此账户暂无可用服务。';
	@override String get backToSection => '返回分区';
	@override String get appearance => '外观和语言';
	@override String get dean => '学院院长';
	@override String get departmentHeads => '系主任';
	@override String get expandDashboard => '展开仪表板';
	@override String get collapseDashboard => '收起仪表板';
}

// Path: welcome
class _TranslationsWelcomeZh extends TranslationsWelcomeEn {
	_TranslationsWelcomeZh._(TranslationsZh root) : this._root = root, super.internal(root);

	final TranslationsZh _root; // ignore: unused_field

	// Translations
	@override String get title => '欢迎来到 Horus';
	@override String get subtitle => '用有意义的联系点亮你的世界。';
	@override String get get_started => '开始使用';
	@override String get have_account => '我已经有账号了';
	@override String get welcome_to_the_smart_universit => '欢迎来到智慧大学';
	@override String get i_already_have_an_account => '我已经有一个帐户';
	@override String get student_portal => '学生门户';
}

// Path: onboarding
class _TranslationsOnboardingZh extends TranslationsOnboardingEn {
	_TranslationsOnboardingZh._(TranslationsZh root) : this._root = root, super.internal(root);

	final TranslationsZh _root; // ignore: unused_field

	// Translations
	@override late final _TranslationsOnboardingLanguageZh language = _TranslationsOnboardingLanguageZh._(_root);
	@override late final _TranslationsOnboardingFacultiesDirectoryZh faculties_directory = _TranslationsOnboardingFacultiesDirectoryZh._(_root);
	@override late final _TranslationsOnboardingStyleZh style = _TranslationsOnboardingStyleZh._(_root);
	@override late final _TranslationsOnboardingThemeZh theme = _TranslationsOnboardingThemeZh._(_root);
	@override String get choose_app_theme => '选择您的主题';
	@override String get you_can_change_this_later_in_s => '您可以稍后在“设置”中更改此设置';
	@override String get choose_language => '选择您的语言';
	@override String get high_performance_flat_solid_co => '高性能平面纯色';
	@override String get you_can_switch_styles_later_in => '您可以稍后在“设置”中切换样式';
	@override String get recommended => '受到推崇的';
	@override String get select_the_lighting_that_suits => '选择最适合您的照明';
	@override String get dark_mode => '深色模式';
	@override String get classic_solid => '经典的';
	@override String get title => '入职';
	@override String get modern_glass => '现代玻璃';
	@override String get choose_app_style => '选择您的应用程序风格';
	@override String get premium_frosted_glass_blur_eff => '优质磨砂玻璃模糊效果';
	@override String get almost_there_just_one_more_ste => '快到了！只需多一步。';
	@override String get light_mode => '灯光模式';
}

// Path: auth
class _TranslationsAuthZh extends TranslationsAuthEn {
	_TranslationsAuthZh._(TranslationsZh root) : this._root = root, super.internal(root);

	final TranslationsZh _root; // ignore: unused_field

	// Translations
	@override late final _TranslationsAuthSplashZh splash = _TranslationsAuthSplashZh._(_root);
	@override late final _TranslationsAuthGuestRegistrationZh guest_registration = _TranslationsAuthGuestRegistrationZh._(_root);
	@override late final _TranslationsAuthAccessPendingZh access_pending = _TranslationsAuthAccessPendingZh._(_root);
	@override late final _TranslationsAuthLoginZh login = _TranslationsAuthLoginZh._(_root);
	@override late final _TranslationsAuthForgotPasswordZh forgot_password = _TranslationsAuthForgotPasswordZh._(_root);
	@override String get back => '后退';
	@override String get choose_account_recovery_method => '选择帐户恢复方法';
	@override late final _TranslationsAuthPasswordPolicyZh password_policy = _TranslationsAuthPasswordPolicyZh._(_root);
	@override late final _TranslationsAuthRecoveryZh recovery = _TranslationsAuthRecoveryZh._(_root);
	@override late final _TranslationsAuthExperienceZh experience = _TranslationsAuthExperienceZh._(_root);
}

// Path: home
class _TranslationsHomeZh extends TranslationsHomeEn {
	_TranslationsHomeZh._(TranslationsZh root) : this._root = root, super.internal(root);

	final TranslationsZh _root; // ignore: unused_field

	// Translations
	@override late final _TranslationsHomeTabsZh tabs = _TranslationsHomeTabsZh._(_root);
	@override String get prof => '教授';
	@override String get faculty_portal => '教师门户';
	@override String get student => '学生';
	@override String get home => '家';
	@override String get student_portal => '学生门户';
	@override String get colleges => '学院';
	@override String get post_text => '文字';
	@override String get post_image => '图片';
	@override String get post_announcement => '公告';
}

// Path: settings
class _TranslationsSettingsZh extends TranslationsSettingsEn {
	_TranslationsSettingsZh._(TranslationsZh root) : this._root = root, super.internal(root);

	final TranslationsZh _root; // ignore: unused_field

	// Translations
	@override String get title => '设置';
	@override late final _TranslationsSettingsSectionsZh sections = _TranslationsSettingsSectionsZh._(_root);
	@override late final _TranslationsSettingsTilesZh tiles = _TranslationsSettingsTilesZh._(_root);
	@override late final _TranslationsSettingsMessagesZh messages = _TranslationsSettingsMessagesZh._(_root);
	@override String get about_app => '关于应用程序';
	@override String get user => '用户';
	@override String get university => '荷鲁斯大学';
	@override String get developer => '开发商';
	@override String get backend => '后端';
	@override String get passwords_do_not_match => '密码不匹配';
	@override String get platform => '平台';
	@override String get horus_app_description => 'Horus 是提供学术服务与校园生活信息的官方大学应用。';
	@override String get enter_your_new_password => '在下面输入您的新密码';
	@override String get password_changed_successfully => '密码修改成功';
	@override String get new_password => '新密码';
	@override String get horus_university => '荷鲁斯大学 - 埃及';
	@override String get please_fill_all_fields => '请填写所有字段';
	@override String get privacy_policy => '隐私政策';
	@override String get confirm_password => '确认密码';
	@override String get last_updated_february_2026 => '最后更新时间：2026 年 2 月';
	@override String get change_password => '更改密码';
	@override String get edit_profile => '编辑个人资料';
	@override String get save => '节省';
	@override String get phone => '电话';
	@override String get email => '电子邮件';
	@override String get bio => '简介';
	@override String get update_your_info_and_contact_d => '更新您的信息和联系方式';
	@override String get full_name => '姓名';
	@override String get send_a_test_notification => '发送测试通知';
	@override String get toggle_between_dark_and_light_ => '在深色和浅色模式之间切换';
	@override String get change_password_and_security_l => '更改密码和安全级别';
	@override String get current_glass_design => '当前： 玻璃设计';
	@override String get switch_style => '开关样式';
	@override String get control_the_types_of_incoming_ => '控制传入通知的类型';
	@override String get forgot_password => '忘记密码';
	@override String get role => '角色';
	@override String get test_notification_successful => '测试通知发送成功！';
	@override String get send_password_recovery_link_to => '将密码恢复链接发送到您的电子邮件';
	@override String get current_classic_design => '当前： 经典设计';
	@override String get battery_saver_mode => '省电模式';
	@override String get disable_complex_visual_effects => '禁用复杂的视觉效果以获得更好的性能';
	@override String get help_support_center => '帮助与支持中心';
	@override String get contact_us_to_resolve_any_issu => '联系我们解决任何问题';
	@override String get version_details_and_developers => '版本详细信息和开发者信息';
	@override String get select_app_language => '选择应用程序语言';
	@override String get terms_and_rules_for_data_usage => '数据使用条款和规则';
	@override String get deutsch => '德语';
	@override String get dynamic_val => '动态的';
	@override String get kSwitch => '转变';
	@override String get switch_label => '转变';
}

// Path: colleges
class _TranslationsCollegesZh extends TranslationsCollegesEn {
	_TranslationsCollegesZh._(TranslationsZh root) : this._root = root, super.internal(root);

	final TranslationsZh _root; // ignore: unused_field

	// Translations
	@override late final _TranslationsCollegesDetailsZh details = _TranslationsCollegesDetailsZh._(_root);
	@override String get applied_health_sciences => '应用健康科学学院';
	@override String get business_administration => '工商管理学院';
	@override String get dentistry => '口腔医学院';
	@override String get engineering => '工程学院';
	@override String get fine_arts => '美术学院';
	@override String get human_medicine => '医学院';
	@override String get linguistics => '语言与翻译学院';
	@override String get pharmacy => '药学院';
	@override String get physical_therapy => '物理治疗学院';
	@override String get ai => '人工智能学院';
	@override late final _TranslationsCollegesDepartmentsZh departments = _TranslationsCollegesDepartmentsZh._(_root);
}

// Path: transcript
class _TranslationsTranscriptZh extends TranslationsTranscriptEn {
	_TranslationsTranscriptZh._(TranslationsZh root) : this._root = root, super.internal(root);

	final TranslationsZh _root; // ignore: unused_field

	// Translations
	@override String get title => '学术成绩单';
	@override late final _TranslationsTranscriptOverviewZh overview = _TranslationsTranscriptOverviewZh._(_root);
	@override late final _TranslationsTranscriptSemesterZh semester = _TranslationsTranscriptSemesterZh._(_root);
	@override late final _TranslationsTranscriptCourseZh course = _TranslationsTranscriptCourseZh._(_root);
}

// Path: academic_progress
class _TranslationsAcademicProgressZh extends TranslationsAcademicProgressEn {
	_TranslationsAcademicProgressZh._(TranslationsZh root) : this._root = root, super.internal(root);

	final TranslationsZh _root; // ignore: unused_field

	// Translations
	@override String get title => '学习进度';
	@override String get completion => '学位完成度';
	@override String get total_credits => '总学分';
	@override late final _TranslationsAcademicProgressCategoriesZh categories = _TranslationsAcademicProgressCategoriesZh._(_root);
	@override late final _TranslationsAcademicProgressStatusZh status = _TranslationsAcademicProgressStatusZh._(_root);
}

// Path: grades
class _TranslationsGradesZh extends TranslationsGradesEn {
	_TranslationsGradesZh._(TranslationsZh root) : this._root = root, super.internal(root);

	final TranslationsZh _root; // ignore: unused_field

	// Translations
	@override String get title => '学期成绩';
	@override String get grade_point => '绩点';
	@override String get letter_grade => '等第';
	@override String get gpa => '学期 GPA';
	@override String get cumulative_gpa => '累积绩点';
	@override String get credits => '学分';
	@override String get summary => '成绩总结';
}

// Path: subject_results
class _TranslationsSubjectResultsZh extends TranslationsSubjectResultsEn {
	_TranslationsSubjectResultsZh._(TranslationsZh root) : this._root = root, super.internal(root);

	final TranslationsZh _root; // ignore: unused_field

	// Translations
	@override String get title => '科目结果';
	@override String get midterm => '期中';
	@override String get kFinal => '期末';
	@override String get practical => '实践';
	@override String get activities => '平时活动';
	@override String get total => '总分';
}

// Path: action_plan
class _TranslationsActionPlanZh extends TranslationsActionPlanEn {
	_TranslationsActionPlanZh._(TranslationsZh root) : this._root = root, super.internal(root);

	final TranslationsZh _root; // ignore: unused_field

	// Translations
	@override String get title => '学位行动计划';
	@override String get roadmap => '课程路线图';
	@override String get year_1 => '大一';
	@override String get year_2 => '大二';
	@override String get year_3 => '大三';
	@override String get year_4 => '大四';
	@override late final _TranslationsActionPlanStatusZh status = _TranslationsActionPlanStatusZh._(_root);
}

// Path: courses
class _TranslationsCoursesZh extends TranslationsCoursesEn {
	_TranslationsCoursesZh._(TranslationsZh root) : this._root = root, super.internal(root);

	final TranslationsZh _root; // ignore: unused_field

	// Translations
	@override String get title => '我的课程';
	@override String get no_courses_available => '暂无可用课程。';
	@override String get enrolled => '已修';
	@override String get available => '可选';
	@override String get instructor => '讲师';
	@override String get schedule => '安排';
}

// Path: course_workspace
class _TranslationsCourseWorkspaceZh extends TranslationsCourseWorkspaceEn {
	_TranslationsCourseWorkspaceZh._(TranslationsZh root) : this._root = root, super.internal(root);

	final TranslationsZh _root; // ignore: unused_field

	// Translations
	@override String get course_day => '课程日';
	@override String get scheduled_session => '排定课次';
	@override String get choose_session => '选择排定课次';
	@override String get message_session_professor => '联系本次课程的教师';
	@override String get no_sessions => '你在这一天没有被分配课次。';
	@override String get session_time_zone => '时间以开罗当地时间显示。';
	@override String get session_not_started => '课次开始后可登记考勤。';
	@override String get overview => '概览';
	@override String get posts => '帖子与公告';
	@override String get materials => '课程资料';
	@override String get assignments => '作业';
	@override String get attendance => '出勤';
	@override String get grades => '成绩';
	@override String get schedule => '课程安排';
	@override String get exams => '课程考试';
	@override String get people => '人员';
	@override String get groups => '小组与班级';
	@override String get not_available => '此课程区域在当前版本中不可用。';
	@override String get access_denied => '课程不可用，或您没有访问权限。';
	@override String get no_announcements => '此课程暂无公告。';
	@override String get no_materials => '此课程暂无资料。';
	@override String get no_schedule => '本学期没有安排课程会议。';
	@override String get no_exams => '本学期没有安排课程考试。';
	@override String get upload_material => '上传资料';
	@override String get draft_folders => '草稿文件夹';
	@override String get new_folder => '新建文件夹';
	@override String get material_audience => '受众';
	@override String get material_audience_course => '所有已选课学生';
	@override String get material_choose_section => '选择分班';
	@override String get material_choose_group => '选择小组';
	@override String get material_choose_student => '选择学生';
	@override String get material_recipient_search => '搜索符合条件的接收者';
	@override String get material_clear_recipient => '清除已选接收者';
	@override String material_selected_recipients({required Object count}) => '已选接收者（${count}）';
	@override String get material_no_matching_recipients => '未找到符合条件的接收者';
	@override String get material_inherited_audience => '此文件夹继承其父文件夹的受众。';
	@override String get material_restore_file => '恢复文件';
	@override String get material_replace_file => '替换文件';
	@override String get material_version_history => '版本历史';
	@override String get material_file_details => '文件详情';
	@override String get material_file_available => '可用时间';
	@override String get material_file_modified => '最后修改时间';
	@override String get material_file_scope_section => '课程分班';
	@override String get material_file_scope_group => '注册组';
	@override String get material_file_scope_student => '选定的学生';
	@override String get material_file_scope_private => '仅上传者可见';
	@override String get material_no_previous_versions => '此文件没有早期版本。';
	@override String get material_replace_help => '选择格式相同的文件。验证完成后，原版本将移至存档。';
	@override String get material_replace_same_format => '请选择格式相同的替换文件。';
	@override String get material_replace_video_pending => '请选择继续或放弃此文件夹中另一项视频传输，然后再选择替换文件。';
	@override String get material_restore_folder => '恢复文件夹';
	@override String get material_delete_notice => '从课程资料和存档中删除此文件吗？';
	@override String get material_assign_audience => '指定受众';
	@override String get material_find_folders => '查找资料文件夹';
	@override String get material_show_folder_grid => '以网格显示文件夹';
	@override String get material_show_folder_list => '以列表显示文件夹';
	@override String get material_find_content => '查找文件和文件夹';
	@override String get material_sort => '排序资料';
	@override String get material_filter => '按文件类型筛选';
	@override String get material_filter_all => '所有文件类型';
	@override String get material_filter_image => '图片';
	@override String get material_filter_video => '视频';
	@override String get material_filter_document => '文档';
	@override String get material_search_empty => '没有匹配的资料';
	@override String get material_legacy_audience_note => '请选择可以读取此文件夹及其子文件夹中已验证文件的人员。在指定受众之前，此文件夹保持私有。';
	@override String get folder_name => '文件夹名称';
	@override String get no_draft_folders => '此处没有草稿文件夹。';
	@override String get draft_files => '草稿文件';
	@override String get no_draft_files => '此文件夹中没有文件。';
	@override String get rename_draft => '重命名';
	@override String get draft_move => '移动';
	@override String get draft_move_destination => '选择目标位置';
	@override String get draft_move_here => '移动到这里';
	@override String get draft_copy => '复制';
	@override String get draft_copy_here => '复制到这里';
	@override String get draft_copy_folder => '复制文件夹';
	@override String get draft_archive => '归档';
	@override String get draft_select_items => '选择项目';
	@override String get draft_cancel_selection => '取消选择';
	@override String get draft_show_archive => '显示归档';
	@override String get draft_show_active => '显示未归档项目';
	@override String get draft_archive_selected => '归档所选项目';
	@override String get draft_restore_selected => '恢复所选项目';
	@override String get draft_archive_empty => '此处没有归档项目。';
	@override String get draft_folder_copy_into_source => '请选择此文件夹之外的位置。';
	@override String get draft_folder_copy_limit => '每次最多复制 200 个文件夹和 1,000 个文件。请选择更小的文件夹。';
	@override String get draft_move_cycle => '文件夹不能移动到自身或其子文件夹中。';
	@override String get upload_draft_video => '上传视频草稿';
	@override String get choose_draft_video => '选择 MP4 视频';
	@override String get draft_video_size_error => '请选择不超过 50 MiB 的视频。';
	@override String get draft_video_format_error => '请选择使用 H.264 编码的有效 MP4 视频。';
	@override String get draft_video_discard => '丢弃上传';
	@override String get draft_video_discard_confirm => '要永久丢弃此待处理的视频上传吗？';
	@override String get draft_video_pause => '暂停上传';
	@override String get draft_video_resume => '继续上传';
	@override String get draft_video_reselect => '重新选择原始 MP4 文件';
	@override String get draft_video_source_changed => '此文件与原始视频不同。请选择原始文件以继续上传。';
	@override String get draft_video_verifying => '正在验证视频…';
	@override String get draft_search_files => '查找草稿文件';
	@override String get draft_close_search => '关闭搜索与排序';
	@override String get draft_clear_search => '清除搜索';
	@override String get draft_sort_files => '排序草稿项目';
	@override String get draft_sort_recent => '最近更新';
	@override String get draft_sort_title => '标题';
	@override String get draft_search_empty => '没有匹配的草稿文件';
	@override String get draft_sort_type => '文件类型';
	@override String get draft_sort_size => '文件大小';
	@override String get draft_sort_modified => '修改日期';
	@override String get draft_sort_created => '创建日期';
	@override String get draft_folder_search_empty => '没有匹配的草稿文件夹';
	@override String get draft_search_folders => '查找草稿文件夹';
	@override String get upload_draft_pdf => '上传 PDF 草稿';
	@override String get upload_draft_text => '上传文本文档';
	@override String get choose_draft_text => '选择 TXT、CSV 或 Markdown';
	@override String get material_batch_upload => '上传多个文件';
	@override String get material_batch_choose => '选择图片、PDF 和文本文档';
	@override String get material_batch_unsupported => '此文件类型不支持批量上传。';
	@override String get material_batch_uploaded => '已上传';
	@override String get material_batch_queued => '等待上传';
	@override String get material_batch_stop => '上传完当前文件后停止';
	@override String get material_batch_continue => '继续上传剩余文件';
	@override String get draft_text_format_error => '请选择采用 UTF-8 编码的有效 TXT、CSV 或 Markdown 文档。';
	@override String get draft_text_size_error => '文本文档不得超过 512 KB。';
	@override String get preview_draft_text => '预览文本文档';
	@override String get draft_text_preview_truncated => '此处显示文档开头。请下载文档查看其余内容。';
	@override String get draft_text_preview_empty => '此预览中没有可见文本。';
	@override String get choose_draft_pdf => '选择 PDF';
	@override String get draft_pdf_size_error => '请选择不超过 5 MB 的非空 PDF 文件。';
	@override String get draft_pdf_format_error => '请选择有效的 PDF 文档。';
	@override String get upload_draft_image => '上传草稿图片';
	@override String get choose_draft_image => '选择 PNG、JPEG 或静态 WebP';
	@override String get draft_image_size_error => '请选择不超过 5 MB 的非空图片。';
	@override String get draft_image_format_error => '请选择有效的 PNG、JPEG 或静态 WebP 图像。';
	@override String get folder_save_failed => '无法创建文件夹。请检查名称后重试。';
	@override String get legacy_scope_notice => '这些现有管理页面使用您的教学档案范围，尚未按此课程筛选记录。';
	@override String course_enrollment_count({required Object count}) => '本课程已注册学生（${count}）';
	@override String get registered_section => '我已注册的小组和班级';
	@override String get exam_midterm => '期中考试';
	@override String get exam_final => '期末考试';
	@override String get exam_quiz => '测验';
	@override String get exam_makeup => '补考';
	@override String get exam_unknown => '考试';
	@override String get no_courses => '目前没有可用于您账户的课程。';
	@override late final _TranslationsCourseWorkspaceS2GradesZh s2_grades = _TranslationsCourseWorkspaceS2GradesZh._(_root);
	@override String get open_material => '打开文件';
	@override String get preview_image => '预览图片';
	@override String get preview_pdf => '预览 PDF';
	@override String get pdf_preview_error => '无法打开此 PDF。';
	@override String get pdf_go_to_page => '前往页面';
	@override String get pdf_search => '在 PDF 中搜索';
	@override String pdf_page_count({required Object current, required Object total}) => '第 ${current} 页，共 ${total} 页';
	@override String get pdf_zoom_in => '放大';
	@override String get pdf_zoom_out => '缩小';
	@override String get pdf_fit_page => '适应页面';
	@override String get pdf_fit_width => '适应宽度';
	@override String get pdf_no_match => '此 PDF 中未找到匹配内容。';
	@override String get pdf_invalid_input => '请输入有效的值。';
	@override String get preview_video => '预览视频';
	@override String get video_volume => '视频音量';
	@override String get video_exit_fullscreen => '退出全屏';
	@override String get download_material => '下载文件';
	@override String get file_action_failed => '无法打开或下载此文件。请重试。';
}

// Path: schedule
class _TranslationsScheduleZh extends TranslationsScheduleEn {
	_TranslationsScheduleZh._(TranslationsZh root) : this._root = root, super.internal(root);

	final TranslationsZh _root; // ignore: unused_field

	// Translations
	@override String get title => '课程表';
	@override String get time => '时间';
	@override String get room => '教室';
	@override String get monday => '星期一';
	@override String get tuesday => '星期二';
	@override String get wednesday => '星期三';
	@override String get thursday => '星期四';
	@override String get friday => '星期五';
	@override String get saturday => '星期六';
	@override String get sunday => '星期日';
	@override String get instructor => '讲师';
	@override String get doctor => '博士';
	@override String get supervision => '指导';
	@override String get type_lecture => '讲座';
	@override String get type_section => '小班课';
	@override String get status_active => '待开始';
	@override String get status_started => '正在进行';
	@override String get status_cancelled => '已取消';
	@override String get status_online => '在线';
	@override String get status_substitute => '代课';
	@override String get morning => '上午';
	@override String get afternoon => '下午';
	@override String get evening => '晚上';
	@override String get all_periods => '全部时段';
	@override String get floor => '楼层';
	@override String get direction => '方位';
	@override String get east => '东方';
	@override String get west => '西方';
	@override String get south => '南方';
	@override String get north => '北方';
	@override String get no_lectures => '未找到课程';
	@override String get full_week => '整周';
	@override String get day_cards => '每日卡片';
	@override String get empty_day => '没有课程或实践课';
	@override String get daily_title => '每日日程';
	@override String get service_unavailable => '课程表暂时不可用，请稍后重试。';
	@override String get upcoming_exam => '下一场考试';
}

// Path: exam_schedule
class _TranslationsExamScheduleZh extends TranslationsExamScheduleEn {
	_TranslationsExamScheduleZh._(TranslationsZh root) : this._root = root, super.internal(root);

	final TranslationsZh _root; // ignore: unused_field

	// Translations
	@override String get title => '考试安排';
	@override String get date => '日期';
	@override String get duration => '时长';
	@override String get seat => '座位号';
}

// Path: attendance
class _TranslationsAttendanceZh extends TranslationsAttendanceEn {
	_TranslationsAttendanceZh._(TranslationsZh root) : this._root = root, super.internal(root);

	final TranslationsZh _root; // ignore: unused_field

	// Translations
	@override String get title => '出勤统计';
	@override String get page_scope => '本页统计';
	@override String get present => '出勤';
	@override String get absent => '缺勤';
	@override String get late => '迟到';
	@override String get ratio => '出勤率';
	@override late final _TranslationsAttendanceSubjectsZh subjects = _TranslationsAttendanceSubjectsZh._(_root);
	@override String get excused => '已请假';
	@override String get unknown => '不可用';
}

// Path: registration
class _TranslationsRegistrationZh extends TranslationsRegistrationEn {
	_TranslationsRegistrationZh._(TranslationsZh root) : this._root = root, super.internal(root);

	final TranslationsZh _root; // ignore: unused_field

	// Translations
	@override String get title => '选课注册';
	@override String get submit => '提交注册';
	@override String get enrolled_credits => '已修学分';
	@override String get step1_title => '第 1 步：选择主要组';
	@override String get step1_subtitle => '选择您本学期想要注册的主要小组。';
	@override String group_label({required Object group}) => '${group}组';
	@override String get main_cohort => '主要队列注册';
	@override String section_label({required Object section}) => '${section}节';
	@override String get step2_title => '第 2 步：选择子部分';
	@override String get step3_title => '第三步：确认注册';
	@override String get labs_sessions => '实验室和实践课程';
	@override String step2_subtitle({required Object group}) => '所选组：${group}。现在选择您的实用子部分。';
	@override String credits_count({required Object credits}) => '${credits}CR';
	@override String get semester => '学期';
	@override String get review => '回顾选择';
	@override String get section => '部分';
	@override String get already_registered_title => '已经注册！';
	@override String get group => '团体';
	@override String get confirm_final => '确认最终注册';
	@override String get back_home => '返回首页';
	@override String success_message({required Object group, required Object section}) => '您已成功注册本学期。\n组：${group}|部分：${section}';
	@override String get auto_registered => '自动注册的课程：';
	@override String error_loading({required Object error}) => '错误：${error}点击重试';
	@override String get registration_success => '注册成功！';
}

// Path: payment
class _TranslationsPaymentZh extends TranslationsPaymentEn {
	_TranslationsPaymentZh._(TranslationsZh root) : this._root = root, super.internal(root);

	final TranslationsZh _root; // ignore: unused_field

	// Translations
	@override String get title => '学费缴纳';
	@override String get outstanding => '待缴余额';
	@override String get pay_now => '立即支付';
	@override String get methods => '支付方式';
	@override String get credit_debit => '信用卡/借记卡';
	@override String get university_guaranteed => '大学保证方法';
	@override String get fawry => '福里/电子支付';
	@override String get bank_transfer => '银行转账';
	@override String currency({required Object amount}) => '${amount}EGP';
}

// Path: invoices
class _TranslationsInvoicesZh extends TranslationsInvoicesEn {
	_TranslationsInvoicesZh._(TranslationsZh root) : this._root = root, super.internal(root);

	final TranslationsZh _root; // ignore: unused_field

	// Translations
	@override String get title => '账单';
	@override String get history => '支付历史';
	@override String get unpaid => '未付';
	@override String get paid => '已付';
	@override String get date => '日期';
	@override String get amount => '数量';
	@override String get id => '发票编号';
	@override String get status => '地位';
}

// Path: notifications
class _TranslationsNotificationsZh extends TranslationsNotificationsEn {
	_TranslationsNotificationsZh._(TranslationsZh root) : this._root = root, super.internal(root);

	final TranslationsZh _root; // ignore: unused_field

	// Translations
	@override String get title => '通知';
	@override String get empty => '无新通知';
}

// Path: support
class _TranslationsSupportZh extends TranslationsSupportEn {
	_TranslationsSupportZh._(TranslationsZh root) : this._root = root, super.internal(root);

	final TranslationsZh _root; // ignore: unused_field

	// Translations
	@override String get title => '支持与帮助';
	@override String get contact_us => '联系我们';
}

// Path: security
class _TranslationsSecurityZh extends TranslationsSecurityEn {
	_TranslationsSecurityZh._(TranslationsZh root) : this._root = root, super.internal(root);

	final TranslationsZh _root; // ignore: unused_field

	// Translations
	@override String get title => '安全';
	@override String get biometrics => '生物识别';
	@override String get sessions => '活动会话';
}

// Path: tutorials
class _TranslationsTutorialsZh extends TranslationsTutorialsEn {
	_TranslationsTutorialsZh._(TranslationsZh root) : this._root = root, super.internal(root);

	final TranslationsZh _root; // ignore: unused_field

	// Translations
	@override String get title => '教程与指南';
}

// Path: forums
class _TranslationsForumsZh extends TranslationsForumsEn {
	_TranslationsForumsZh._(TranslationsZh root) : this._root = root, super.internal(root);

	final TranslationsZh _root; // ignore: unused_field

	// Translations
	@override String get title => '论坛';
	@override String get no_forums => '暂无可用论坛。';
}

// Path: feed
class _TranslationsFeedZh extends TranslationsFeedEn {
	_TranslationsFeedZh._(TranslationsZh root) : this._root = root, super.internal(root);

	final TranslationsZh _root; // ignore: unused_field

	// Translations
	@override String get likes => '喜欢';
	@override String get hours_ago => '几小时前';
	@override String get caption_sample => '这是帖子的示例标题';
	@override String get title => '动态';
	@override String get latestUpdates => '最新动态';
	@override String get searchUnavailable => '暂不支持搜索动态';
	@override String get filterUnavailable => '暂不支持筛选动态';
	@override String get createPost => '发布动态';
	@override String get addImage => '添加图片';
	@override String get addVideo => '添加视频';
	@override String get emptyTitle => '暂无动态';
	@override String get emptyMessage => '与大学社区分享第一条动态。';
	@override String get officialAnnouncement => '官方公告';
	@override String get userFallback => '用户';
	@override String get collegeFallback => '学院';
	@override String get showMore => '展开';
	@override String get showLess => '收起';
	@override String get like => '点赞';
	@override String get comment => '评论';
	@override String get comments => '条评论';
	@override String commentCount({required Object count}) => '评论：${count} 条';
	@override String get shareUnavailable => '暂不支持分享';
	@override String get nonAuthorOptionsUnavailable => '此动态的更多选项暂不可用。';
	@override String get share => '分享';
	@override String get mediaUnavailable => '媒体不可用';
	@override String get openMedia => '打开媒体';
	@override String get deletePostTitle => '删除动态？';
	@override String get deletePostConfirmation => '确定要删除这条动态吗？';
	@override String get commentsTitle => '评论';
	@override String get noComments => '暂无评论';
	@override String get firstComment => '来发表第一条评论吧。';
	@override String get addComment => '添加评论';
	@override String get submitComment => '发送评论';
	@override String get shareThoughts => '与大学社区分享动态…';
	@override String get roleRector => '校长';
	@override String get roleDean => '院长';
	@override String get roleProfessor => '教授';
	@override String get roleTa => '助教';
	@override String get roleStudent => '学生';
	@override String get postingAsAnnouncement => '作为官方公告发布';
	@override String get publicAudience => '公开';
	@override String get asCollege => '以学院身份发布';
	@override String get mention => '提及';
	@override String get chooseCollege => '选择学院';
	@override String get department => '院系';
	@override String get manualLinkHint => '粘贴链接';
	@override String get contentHint => '与大学社区分享动态…';
	@override String get addToPost => '添加到动态';
	@override String get discardPostTitle => '放弃动态？';
	@override String get discardPostMessage => '您的草稿将丢失。';
	@override String get discardPostAction => '放弃';
	@override String get invalidPostLink => '请输入有效的 HTTP 或 HTTPS 链接。';
	@override String get postUploadFailed => '无法上传媒体。请重试。';
	@override String get filterPhotos => '照片';
	@override String get filterVideos => '视频';
	@override String get filterLinks => '链接';
	@override String get postMediaTooLarge => '每个附件不得超过 15 MB。';
}

// Path: staff_ratings
class _TranslationsStaffRatingsZh extends TranslationsStaffRatingsEn {
	_TranslationsStaffRatingsZh._(TranslationsZh root) : this._root = root, super.internal(root);

	final TranslationsZh _root; // ignore: unused_field

	// Translations
	@override String experience_prompt({required Object name}) => '您对 ${name} 的体验如何？';
	@override String get general_performance => '综合表现';
	@override String get general_performance_help => '教学风格、沟通和可联系性。';
	@override String get curriculum_quality => '课程质量';
	@override String get curriculum_quality_help => '材料更新、相关性和结构。';
	@override String get optional_comments => '可选评论';
	@override String get comment_hint => '分享更多详情……';
	@override String rating_value({required Object rating}) => '${rating} / 5';
}

// Path: professor
class _TranslationsProfessorZh extends TranslationsProfessorEn {
	_TranslationsProfessorZh._(TranslationsZh root) : this._root = root, super.internal(root);

	final TranslationsZh _root; // ignore: unused_field

	// Translations
	@override String active_tas_count({required Object count}) => '${count}主动 TA';
	@override String uploaded_files_count({required Object count}) => '${count}上传的文件';
	@override String total_students_count({required Object count}) => '${count}学生总数';
	@override String welcome_back_name({required Object name}) => '欢迎回来，${name}';
	@override String weekly_slots_count({required Object count}) => '${count}每周时段';
	@override String get select_all => '选择全部';
	@override String announcement_to({required Object count}) => '向${count}公告';
	@override String get no_groups => '没有可用的组';
	@override String get preparing_announcement => '正在准备公告...';
	@override String selected_count({required Object count}) => '${count}已选择';
	@override String activating({required Object target}) => '激活：${target}';
	@override String action_clicked({required Object action}) => '点击：${action}';
	@override String get add_new_ta => '添加新助教';
	@override String get deselect_all => '取消全选';
	@override String get no_available_tas => '没有可用的 TA';
	@override String get no_active_tas => '没有活跃的 TA';
	@override String added({required Object name}) => '添加：${name}';
	@override String removed({required Object name}) => '删除：${name}';
	@override String get urgent => '紧迫的';
	@override String get add => '添加';
	@override String joined({required Object name}) => '加入：${name}';
	@override String get message => '信息';
	@override String get walk_in => '步入式';
	@override String get upload => '上传';
	@override late final _TranslationsProfessorStatsZh stats = _TranslationsProfessorStatsZh._(_root);
	@override String get join => '加入';
	@override String get downloading => '正在下载...';
	@override late final _TranslationsProfessorQuickActionsZh quick_actions = _TranslationsProfessorQuickActionsZh._(_root);
	@override late final _TranslationsProfessorProfileZh profile = _TranslationsProfessorProfileZh._(_root);
}

// Path: roles
class _TranslationsRolesZh extends TranslationsRolesEn {
	_TranslationsRolesZh._(TranslationsZh root) : this._root = root, super.internal(root);

	final TranslationsZh _root; // ignore: unused_field

	// Translations
	@override late final _TranslationsRolesCategoriesZh categories = _TranslationsRolesCategoriesZh._(_root);
	@override late final _TranslationsRolesNamesZh names = _TranslationsRolesNamesZh._(_root);
	@override late final _TranslationsRolesDescriptionsZh descriptions = _TranslationsRolesDescriptionsZh._(_root);
}

// Path: academic
class _TranslationsAcademicZh extends TranslationsAcademicEn {
	_TranslationsAcademicZh._(TranslationsZh root) : this._root = root, super.internal(root);

	final TranslationsZh _root; // ignore: unused_field

	// Translations
	@override String get academic_progress => '学业进步';
	@override String get university_requirements => '大学要求';
	@override String get faculty_requirements => '师资要求';
	@override String get major_requirements => '主要要求';
	@override String get completed => '完全的';
	@override String get remaining => '其余的';
	@override String get grades_title => '成绩';
	@override String get courses_title => '我的课程';
	@override String get electives => '选修课';
	@override String get action_plan_title => '学位行动计划';
	@override String get attendance_title => '出席率';
	@override String get schedule_title => '日程';
	@override String get schedule_builder => '编辑教学课表';
	@override String get all_students => '所有学生';
	@override String get exam_schedule_title => '考试时间表';
	@override String get tas => '助教';
	@override String get subject_results_title => '科目结果';
	@override String get office_hours => '办公时间';
	@override String get no_groups => '没有团体';
	@override String get groups => '团体';
	@override String get chat => '聊天';
	@override String get assignments => '作业';
	@override String get courses => '课程';
	@override String get view_all => '查看全部';
	@override String get feedback => '反馈';
	@override String get active => '积极的';
	@override String get add_ta => '添加助教';
	@override String get remove_ta => '删除TA';
	@override String get inactive => '不活跃';
	@override String get all => '全部';
	@override String get urgent_announcement => '紧急公告';
	@override String get send_message => '发送消息';
	@override String get section => '部分';
	@override String get manage_groups => '管理群组';
	@override String get group_label => '团体';
	@override String get upload_file => '上传文件';
	@override String get manage_tas => '助教任务分配';
	@override String get profile => '轮廓';
	@override String get semester_grades => '学期成绩';
	@override String get grade_summary => '成绩总结';
	@override String get gpa => '平均绩点';
	@override String get credits => '学分';
	@override String get kFinal => '期末考试';
	@override String get practical => '实际的';
	@override String get total => '全部的';
	@override String get midterm => '期中考试';
	@override String get year_2 => '第二年';
	@override String get year_1 => '第一年';
	@override String get year_3 => '第三年';
	@override String get available => '可用的';
	@override String get instructor => '讲师';
	@override String get schedule_info => '日程';
	@override String get time => '时间';
	@override String get room => '房间';
	@override String get enrolled => '已注册';
	@override String get year_4 => '第四年';
	@override String get seat => '座位';
	@override String get exam_date => '考试日期';
	@override String get duration => '期间';
	@override String get present => '展示';
	@override String get absent => '缺席的';
	@override String get late => '晚的';
	@override String get ratio => '比率';
	@override String get back => '后退';
	@override String get no_data => '无可用数据';
	@override String get no_reviews_yet => '暂无评价';
	@override String get error => '错误';
	@override String get search => '搜索';
	@override String get retry => '重试';
	@override String get cancel => '取消';
	@override String get save => '节省';
	@override String get loading => '加载中...';
	@override String get delete => '删除';
	@override String get filter => '筛选';
	@override String get edit => '编辑';
	@override String get confirm => '确认';
	@override String get add => '添加';
	@override String get remove => '消除';
	@override String get close => '关闭';
	@override String get academic_journey => '学术之旅';
	@override String get academic_results => '学业成绩';
	@override String get send => '发送';
	@override String get academic_standing_excellent => '出色的';
	@override String get add_new_ta => '添加新助教';
	@override String get across_all_groups => '跨所有群体';
	@override String get add_to_calendar => '添加到日历';
	@override String get action_plan => '学位行动计划';
	@override String get advanced_learning => '进阶学习';
	@override String get advanced_mathematics => '高等数学';
	@override String get advisor_assignment => '顾问分配';
	@override String get added_successfully => '添加成功';
	@override String get algorithms => '算法';
	@override String get artificial_intelligence => '人工智能';
	@override String get are_you_sure_you_want_to_remov => '您确定要删除该 TA 吗？';
	@override String get calculus_i => '微积分一';
	@override String get clicked => '点击';
	@override String get code_review => '代码审查';
	@override String get completed_1 => '完全的';
	@override String get completion_rate => '完成率';
	@override String get confirm_removal => '确认删除';
	@override String get comp_organization => '计算机组织';
	@override String get computer_programming => '计算机编程';
	@override String get course_management => '课程管理';
	@override String get credits_1 => '学分';
	@override String get coursework => '课程作业';
	@override String get cs402_artificial_intelligence => 'CS402 人工智能';
	@override String get cs410_computer_vision => 'CS410 计算机视觉';
	@override String get cs405_machine_learning => 'CS405 机器学习';
	@override String get cumulative_gpa => '累积绩点';
	@override String get database_systems => '数据库系统';
	@override String get data_structures => '数据结构';
	@override String get d_mmmm => 'MMMM';
	@override String get deep_learning => '深度学习';
	@override String get days => '天';
	@override String get english_composition => '英语作文';
	@override String get ethics_in_it => 'IT 道德';
	@override String get fall_2023 => '2023 年秋季';
	@override String get exam_schedule => '考试时间表';
	@override String get field_internship => '实地实习';
	@override String get file_title => '文件标题';
	@override String get file_will_be_uploaded_to_cloud => '文件将上传到云存储';
	@override String get final_exam => '期末考试';
	@override String get foundational_skills => '基础技能';
	@override String get general_physics => '普通物理';
	@override String get graduation_progress => '毕业进度';
	@override String get graduation_mastery => '毕业精通';
	@override String get frontend_ui => '前端用户界面';
	@override String get graduation_project => '毕业设计';
	@override String get hall_1 => '1号馆';
	@override String get intro_to_ai => '人工智能简介';
	@override String get hum210_professional_ethics => 'HUM210 职业道德';
	@override String get hall_4 => '4号馆';
	@override String get hours => '时间';
	@override String get intro_to_programming => '编程入门';
	@override String get joined => '已加入';
	@override String get lab_12 => '实验室12';
	@override String get lab_final => '实验室决赛';
	@override String get lecture => '演讲';
	@override String get lecture_hall_2 => '报告厅2';
	@override String get linear_algebra => '线性代数';
	@override String get live => '居住';
	@override String get machine_learning => '机器学习';
	@override String get live_now => '现在直播';
	@override String get mat301_advanced_calculus => 'MAT301 高级微积分';
	@override String get members => '会员';
	@override String get messages => '留言';
	@override String get next_exam_in => '下次考试时间';
	@override String get network_security => '网络安全';
	@override String get no_available_tas_currently => '目前没有可用的助教';
	@override String get no_exams_scheduled => '本学期没有安排考试。';
	@override String get midterm_exam => '期中考试';
	@override String get mins => '分钟';
	@override String get mathematics => '数学';
	@override String get no_tas_assigned_yet => '尚未分配 TA';
	@override String get overall_attendance => '整体出席率';
	@override String get overall_progress => '总体进展';
	@override String get logic_design => '逻辑设计';
	@override String get points => '积分';
	@override String get performance_distribution => '业绩分布';
	@override String get programming_basics => '编程基础知识';
	@override String get prof_john_doe => '约翰·多伊教授';
	@override String get progress => '进步';
	@override String get psychology => '心理学';
	@override String get quick_actions => '快速行动';
	@override String get practical_project => '实际项目';
	@override String get rank => '秩';
	@override String get results_analysis => '结果分析';
	@override String get registration_requests => '注册请求';
	@override String get rating => '等级';
	@override String get score => '分数';
	@override String get sessions_this_week => '本周会议';
	@override String get removed_successfully => '删除成功';
	@override String get quiz_2 => '测验2';
	@override String get select_a_ta_from_the_list_to_a => '从列表中选择要添加的 TA';
	@override String get quiz_1 => '测验 1';
	@override String get shared_files => '共享文件';
	@override String get specialization_projects => '专业化项目';
	@override String get sophomore => '大二';
	@override String get spring_2024 => '2024 年春季';
	@override String get summer_2024 => '2024 年夏季';
	@override String get track_project_i => '跟踪项目 I';
	@override String get students => '学生';
	@override String get start_by_adding_the_first_ta_f => '首先为您的课程添加第一个助教';
	@override String get ta_team_chat => '助教团队聊天';
	@override String get total_students => '学生总数';
	@override String get upload_files => '上传文件';
	@override String get upload_new_file => '上传新文件';
	@override String get type_a_message => '输入消息...';
	@override String get web_programming => '网页编程';
	@override String get urgent_news => '紧急消息';
	@override String get upload => '上传';
	@override String get uploaded_successfully => '上传成功';
	@override String get reviews_unavailable => '评价暂不可用';
	@override String get reviews_unavailable_description => '教职员工评价功能暂未启用，未提交任何评价。';
	@override String get select_file => '选择文件';
	@override String get upload_file_size_error => '请选择不超过50 MB的非空文件。';
	@override String get upload_file_type_error => '不支持此文件类型。请选择其他文件。';
}

// Path: enrollment
class _TranslationsEnrollmentZh extends TranslationsEnrollmentEn {
	_TranslationsEnrollmentZh._(TranslationsZh root) : this._root = root, super.internal(root);

	final TranslationsZh _root; // ignore: unused_field

	// Translations
	@override String get registration_title => '课程注册';
	@override String get invoices_title => '财务发票';
	@override String get advisor_approval => '顾问批准';
	@override String get advisor => '学术顾问';
	@override String get approve => '批准';
	@override String get reject => '拒绝';
	@override String get dean_assignment => '院长顾问分配';
	@override String get payment_title => '缴纳学费';
	@override String get pending => '待办的';
	@override String get approved => '得到正式认可的';
	@override String get rejected => '被拒绝';
	@override String get student_name => '学生姓名';
	@override String get student_id => '学生证';
	@override String get college => '大学';
	@override String get department => '部门';
	@override String get semester => '学期';
	@override String get credits => '学分';
	@override String get group => '团体';
	@override String get section => '部分';
	@override String get status => '地位';
	@override String get no_requests => '没有找到请求';
	@override String get filter_rejected => '被拒绝';
	@override String get search_students => '搜索学生...';
	@override String get filter_approved => '得到正式认可的';
	@override String get registration_date => '报名日期';
	@override String get approve_all => '批准全部';
	@override String get assign => '分配';
	@override String get advisor_name => '顾问姓名';
	@override String get filter_all => '全部';
	@override String get unassign => '取消分配';
	@override String get view_details => '查看详情';
	@override String get unassigned => '未分配';
	@override String get filter_pending => '待办的';
	@override String get cancel => '取消';
	@override String get save => '节省';
	@override String get success_reject => '注册被拒绝';
	@override String get success_approve => '注册审核成功';
	@override String get success_assign => '顾问分配成功';
	@override String get error_loading => '加载数据时出错';
	@override String get assigned => '已分配';
	@override String get invoice_amount => '数量';
	@override String get invoice_status => '地位';
	@override String get invoice_date => '日期';
	@override String get invoice_id => '发票编号';
	@override String get invoice_paid => '有薪酬的';
	@override String get invoice_overdue => '逾期';
	@override String get pay_now => '立即付款';
	@override String get payment_method => '付款方式';
	@override String get invoice_unpaid => '未付';
	@override String get fawry => '福里';
	@override String get credit_card => '信用卡';
	@override String get payment_success => '付款成功';
	@override String get bank_transfer => '银行转账';
	@override String get payment_error => '付款失败';
	@override String get outstanding_balance => '未结余额';
	@override String get total_paid => '总付费';
	@override String get no_invoices => '没有找到发票';
	@override String get tuition_fee => '学费';
	@override String get registration_fee => '注册费';
	@override String get late_fee => '滞纳金';
	@override String get academic_year => '学年';
	@override String get submit_request => '提交请求';
	@override String get total => '全部的';
	@override String semester_label({required Object semester}) => '学期${semester}';
	@override String get all => '全部';
	@override String get academic_advisor => '学术顾问';
	@override String get request_submitted => '请求提交成功';
	@override String get approved_1 => '得到正式认可的';
	@override String get retry => '重试';
	@override String get approved_courses_registered => '批准 - 注册课程';
	@override String get advisor_assignment => _root.navigation.advisor_assignments;
	@override String get confirm_submit => '确认并提交';
	@override String get cr => 'CR';
	@override String advisor_requestadvisorfullname({required Object name}) => '顾问：${name}';
	@override String get advisor_updated_successfully => '顾问更新成功';
	@override String get dormitory_fee => '宿舍费';
	@override String get download => '下载';
	@override String get failed_to_load_invoices => '加载发票失败';
	@override String get exam_fee => '考试费';
	@override String get error_loading_summary => '加载摘要时出错';
	@override String invoice_due_date({required Object date}) => '到期日：${date}';
	@override String get financial_portal => '金融门户';
	@override String get awaiting_advisor_review => '等待顾问审核';
	@override String get choose_schedules => '选择时间表';
	@override String get financial_summary => '财务摘要';
	@override String get help => '帮助';
	@override String get history => '历史';
	@override String get library_fee => '图书馆费';
	@override String get invoices => '发票';
	@override String get manage_your_tuition_and_paymen => '管理您的学费和付款';
	@override String get mmm_dd_yyyy => '嗯 日、年';
	@override String get my_invoices => '我的发票';
	@override String get no_advisor => '无顾问';
	@override String get no_invoices_found => '未找到发票';
	@override String get next_pick_schedules => '下一页： 选择时间表';
	@override String get no_requests_found => '未找到请求';
	@override String get no_schedules_available_for_thi => '该课程没有可用的时间表';
	@override String get notes_optional => '注释（可选）';
	@override String get edit_plan_note => '编辑学习计划备注';
	@override String get plan_note_visibility => '学生可在自己的学习计划中看到这条备注。';
	@override String get assigned_students => '已分配的学生';
	@override String get no_students_found => '没有找到学生';
	@override String get overdue => '逾期';
	@override String get refunded => '已退款';
	@override String get unknown_status => '状态不可用';
	@override String get paid => '有薪酬的';
	@override String get partial => '部分的';
	@override String get other => '其他';
	@override String get loading => '加载中...';
	@override String get pay => '支付';
	@override String get preparing_pdf_statement => '正在准备 PDF 声明...';
	@override String get pending_review => '待审核';
	@override String get registration_requests => '注册请求';
	@override String get request_rejected => '请求被拒绝';
	@override String request_reviewed_at({required Object value}) => '审核时间：${value}';
	@override String get remaining => '其余的';
	@override String get reregister => '重新注册';
	@override String get requested_courses => '要求的课程';
	@override String get review_registration => '审核注册';
	@override String get room => '房间';
	@override String get sec => '秒';
	@override String get select_the_subjects_you_want_t => '选择您要报名的科目';
	@override String get review_final_timetable => '审查最终时间表';
	@override String get selected_schedule_summary => '选定的时间表摘要';
	@override String semester_requestsemester({required Object semester}) => '学期：${semester}';
	@override String summaryoverduecount_overdue({required Object count}) => '${count} 逾期';
	@override String get select_your_courses => '选择您的课程';
	@override String get total_invoices => '发票总数';
	@override String get sub => '子';
	@override String get unassigned_only => '仅未分配';
	@override String get unpaid => '未付';
	@override String get withdrawn => '撤回';
	@override String get you_have_successfully_register => '您已成功注册课程！';
	@override String get your_account_is_clearnno_invoi => '你的账目清清楚楚。没有找到发票。';
	@override String get no_schedules_available => 'No schedules available';
	@override String get registration_success_message => 'Registration successful!';
	@override String advisor_name_label({required Object name}) => 'Advisor: ${name}';
	@override String semester_label_with_value({required Object semester}) => 'Semester: ${semester}';
}

// Path: shared
class _TranslationsSharedZh extends TranslationsSharedEn {
	_TranslationsSharedZh._(TranslationsZh root) : this._root = root, super.internal(root);

	final TranslationsZh _root; // ignore: unused_field

	// Translations
	@override String get no_notifications_yet => '还没有通知';
	@override String get notifications_empty => '没有新通知';
	@override String get notifications => '通知';
	@override String get security_title => '安全设置';
	@override String get fingerprint => '指纹';
	@override String get biometrics_title => '生物识别技术';
	@override String get face_id => '人脸识别';
	@override String get enable_biometrics => '启用生物识别技术';
	@override String get sessions_title => '活跃会话';
	@override String get end_session => '结束会议';
	@override String get current_session => '当前会话';
	@override String get device => '设备';
	@override String get end_all_sessions => '结束所有会话';
	@override String get location => '地点';
	@override String get last_active => '最后活跃';
	@override String get contact_us => '联系我们';
	@override String get email_us => '给我们发电子邮件';
	@override String get whatsapp => 'WhatsApp';
	@override String get call_us => '致电我们';
	@override String get support_title => '支持与帮助';
	@override String get tutorials_title => '教程和指南';
	@override String get faq => '常问问题';
	@override String get forums_title => '论坛';
	@override String get report_issue => '报告问题';
	@override String get create_post => '创建帖子';
	@override String get search_forums => '搜索论坛...';
	@override String get no_posts => '没有找到帖子';
	@override String get placeholder_subtitle => '此部分正在开发中';
	@override String get back => '后退';
	@override String get placeholder_title => '即将推出';
	@override String get under_development => '该功能正在开发中';
	@override String get coming_soon => '即将推出';
	@override String get retry => '重试';
	@override String get transition_title => '加载中...';
	@override String get error => '错误';
	@override String get close => '关闭';
	@override String get cancel => '取消';
	@override String get confirm => '确认';
	@override String get loading => '加载中...';
	@override String get active_sessions => '活跃会话';
	@override String get authentication => '验证';
	@override String get delete => '删除';
	@override String get save => '节省';
	@override String get call_hotline => '拨打热线';
	@override String get biometric_login => '生物识别登录';
	@override String get change_password => '更改密码';
	@override String get email_support => '电子邮件支持';
	@override String get edit => '编辑';
	@override String get device_management => '设备管理';
	@override String get forums => '论坛';
	@override String get financial_aid => '经济援助';
	@override String get manage_logged_in_devices => '管理登录设备';
	@override String get members => '会员';
	@override String get logout => '退出';
	@override String get please_wait => '请稍等...';
	@override String get library => '图书馆';
	@override String get protect_account_with_2fa => '使用 2FA 保护帐户';
	@override String get security => '安全';
	@override String get threads => '线程数';
	@override String get student_affairs => '学生事务';
	@override String get support => '支持';
	@override String get this_feature_is_under_developm => '该功能正在开发中';
	@override String get tutorials => '教程';
	@override String get twofactor_auth => '双因素身份验证';
	@override String get use_fingerprint_or_face_id => '使用指纹或面容 ID';
	@override String get update_your_login_credentials => '更新您的登录凭据';
	@override String get biometrics => '生物识别技术';
	@override String get view_active_sessions => '查看活动会话';
	@override String get sessions => '会议';
	@override String get security_section => '安全';
	@override String get support_section => '支持';
	@override String get tutorials_section => '教程';
	@override String get contact_us_section => '联系我们';
	@override String get forums_section => '论坛';
	@override String get security_access => '安全访问';
	@override String get no_new_notifications => '没有新通知';
	@override late final _TranslationsSharedTutorialGuidesZh tutorial_guides = _TranslationsSharedTutorialGuidesZh._(_root);
	@override String get notifications_load_more => '加载更多通知';
	@override String get notifications_retry => '重新加载通知';
	@override String get notifications_update_failed => '无法更新通知。请重试。';
}

// Path: students
class _TranslationsStudentsZh extends TranslationsStudentsEn {
	_TranslationsStudentsZh._(TranslationsZh root) : this._root = root, super.internal(root);

	final TranslationsZh _root; // ignore: unused_field

	// Translations
	@override String get department => '部门';
	@override String get student_name => '学生姓名';
	@override String get college => '大学';
	@override String get gpa => '平均绩点';
	@override String get student_id => '学生证';
	@override String get digital_id_title => '数字身份证';
	@override String get level => '等级';
	@override String get credits => '学分';
	@override String get verified => '已验证';
	@override String get university => '荷鲁斯大学';
	@override String get download_id => '下载ID';
	@override String get share_id => '分享ID';
	@override String get qr_code => '二维码';
	@override String get scan_to_verify => '扫描验证';
	@override String get classic_theme => '经典的';
	@override String get id_theme => '身份主题';
	@override String get gradient_theme => '坡度';
	@override String get holographic_theme => '全息';
	@override String get dark_matter_theme => '暗物质';
	@override String get aurora_theme => '极光';
	@override String get neon_pulse_theme => '霓虹灯脉冲';
	@override String get academic_section => '学术的';
	@override String get enrollment_section => '注册';
	@override String get utilities_section => '公用事业';
	@override String get transcript => '成绩单';
	@override String get progress => '学业进步';
	@override String get subject_results => '科目结果';
	@override String get grades => '成绩';
	@override String get courses => '课程';
	@override String get schedule => '日程';
	@override String get action_plan => '学位计划';
	@override String get attendance => '出席率';
	@override String get exam_schedule => '考试时间表';
	@override String get invoices => '发票';
	@override String get registration => '登记';
	@override String get payment => '支付';
	@override String get security => '安全';
	@override String get tutorials => '教程';
	@override String get forums => '论坛';
	@override String get support => '支持';
	@override String get notifications => '通知';
	@override String get digital_id => '数字身份证';
	@override String get no_lectures_today => '今天没有讲座';
	@override String get view_full_schedule => '查看完整时间表';
	@override String get quick_stats => '快速统计';
	@override String get gpa_label => '平均绩点';
	@override String get credits_label => '学分';
	@override String get level_label => '等级';
	@override String get all => '全部';
	@override String get upcoming_exams => '即将举行的考试';
	@override String get error => '错误';
	@override String get back => '后退';
	@override String get retry => '重试';
	@override String get active => '积极的';
	@override String get recent_grades => '最近的成绩';
	@override String get artificial_intelligence => '人工智能';
	@override String get access_logs => '访问日志';
	@override String get daily_schedule => '每日日程';
	@override String get download => '下载';
	@override String get copy => '复制';
	@override String get enrollment_finance => '招生与财务';
	@override String get horus_university_1 => '荷鲁斯大学';
	@override String get academic => '学术的';
	@override String get horus_university => '荷鲁斯大学';
	@override String get id_no => '身份证号码';
	@override String get nfc_pass => 'NFC通行证';
	@override String get identity_active_secure => '身份主动且安全';
	@override String get offline_copy => '离线复制';
	@override String get send => '发送';
	@override String get loading => '加载中...';
	@override String get share_identity => '分享身份';
	@override String get settings => '设置';
	@override String get smart_digital_id => '智能数字身份证';
	@override String get id_unavailable => '此账户暂无电子身份信息。';
	@override String get student => '学生';
	@override String get status => '地位';
	@override String get utilities => '公用事业';
	@override String get scan_for_secure_access => '扫描安全访问';
}

// Path: extracted
class _TranslationsExtractedZh extends TranslationsExtractedEn {
	_TranslationsExtractedZh._(TranslationsZh root) : this._root = root, super.internal(root);

	final TranslationsZh _root; // ignore: unused_field

	// Translations
	@override String get full_name => '姓名';
	@override String get personal_info => '个人信息';
	@override String get about_me => '关于我';
	@override String get account_info => '账户信息';
	@override String get national_id => '国民身份证';
	@override String get take_photo => '拍照';
	@override String get required => '必需的';
	@override String get save => '节省';
	@override String get email => '电子邮件';
	@override String get account_status => '账户状态';
	@override String get role => '角色';
	@override String get choose_from_gallery => '从图库中选择';
	@override String get phone_number => '电话号码';
	@override String get user => '用户';
	@override String get account => '帐户';
	@override String get appearance => '外貌';
	@override String get edit_profile => '编辑个人资料';
	@override String get save_changes => '保存更改';
	@override String get notifications => '通知';
	@override String get dark_mode => '深色模式';
	@override String get toggle_between_dark_and_light_mode => '在深色和浅色模式之间切换';
	@override String get about => '关于';
	@override String get send_password_recovery_link_to_your_emai => '将密码恢复链接发送到您的电子邮件';
	@override String get current_classic_design => '当前： 经典设计';
	@override String get active => '积极的';
	@override String get current_glass_design => '当前： 玻璃设计';
	@override String get language_region => '语言及地区';
	@override String get write_something_about_yourself => '写一些关于你自己的事情...';
	@override String get password_recovery => '密码恢复';
	@override String get update_your_personal_info_and_photo => '更新您的个人信息和照片';
	@override String get battery_saver_mode => '省电模式';
	@override String get kSwitch => '转变';
	@override String get notification_center => '通知中心';
	@override String get send_a_test_notification => '发送测试通知';
	@override String get change_profile_photo => '更改个人资料照片';
	@override String get ui_style => '用户界面风格';
	@override String get notifications_are_off => '通知已关闭';
	@override String get remove_photo => '删除照片';
	@override String get support_feedback => '支持与反馈';
	@override String get app_notifications => '应用程序通知';
	@override String get notifications_are_active => '通知已激活';
	@override String get app_language => '应用程序语言';
	@override String get support_center => '支持中心';
	@override String get send_feedback => '发送反馈';
	@override String get thank_you_for_your_support => '感谢您的支持！ 🎉';
	@override String get privacy_policy => '隐私政策';
	@override String get terms_and_rules_for_data_usage => '数据使用条款和规则';
	@override String get version_details_and_developer_info => '版本详细信息和开发者信息';
	@override String get email_support => '电子邮件支持';
	@override String get log_out => '退出';
	@override String get about_app => '关于应用程序';
	@override String get how_can_we_help_you => '我们能为您提供什么帮助？';
	@override String get call_hotline => '拨打热线';
	@override String get write_your_feedback_here => '在这里写下您的反馈...';
	@override String get submit_feedback => '提交反馈';
	@override String get add_department => '添加部门';
	@override String get students => '学生';
	@override String get departments => '部门';
	@override String get est => '预计。';
	@override String get department_name_ar => '部门名称（AR）';
	@override String get chat_with_us_on_whatsapp => '通过 WhatsApp 与我们聊天';
	@override String get thank_you_feedback_submitted => '✅ 谢谢！已提交反馈。';
	@override String get add_new_department => '添加新部门';
	@override String get your_support_matters => '⭐ 您的支持很重要';
	@override String get rate_the_app => '评价应用程序';
	@override String get test_notification => '测试通知';
	@override String get test_notification_sent => '测试通知已发送！';
	@override String get staff => '职员';
	@override String get add => '添加';
	@override String get building => '建筑';
	@override String get cancel => '取消';
	@override String get description => '描述';
	@override String get get_help_and_resolve_any_issues => '获得帮助并解决任何问题';
	@override String get disable_complex_visual_effects => '禁用复杂的视觉效果';
	@override String get view_all_your_notifications => '查看您的所有通知';
	@override String get your_opinion_helps_us_improve => '您的意见有助于我们改进';
	@override String get remove => '消除';
	@override String get asst => '助理。';
	@override String get share_your_thoughts_to_help_improve_the_ => '分享您的想法以帮助改进应用程序';
	@override String get confirm_removal => '确认删除';
	@override String get roles_management => '角色管理';
	@override String get head => '头';
	@override String get custom => '风俗';
	@override String get create_role => '创建角色';
	@override String get no_results => '没有结果';
	@override String get merge_roles => '合并角色';
	@override String get assistant_head => '副主任';
	@override String get add_faculty_member => '添加教员';
	@override String get search_roles => '搜索角色...';
	@override String get add_staff => '添加员工';
	@override String get create => '创造';
	@override String get department_name_en => '部门名称（英文）';
	@override String get no_assistant_assigned => '没有分配助理';
	@override String get department_code => '部门代码';
	@override String get add_faculty => '添加教师';
	@override String get merge => '合并';
	@override String remove_staff_fullname_from_this_departme({required Object staff_fullName}) => '将${staff_fullName}从该部门中删除？';
	@override String get no_faculty_members_assigned => '没有分配教职人员';
	@override String get create_a_new_role_or_merge_two_roles => '创建新角色或合并两个角色';
	@override String get could_not_load_custom_roles => '无法加载自定义角色';
	@override String get please_assign_an_assistant_head_for_the_ => '请指派一名部门助理主任';
	@override String get category => '类别';
	@override String get make_sure_roles_table_exists_in_supabase => '确保 Supabase 中存在“角色”表';
	@override String get permissions => '权限';
	@override String get name_english => '姓名（英文）';
	@override String get role_created => '角色已创建';
	@override String get description_arabic => '说明（阿拉伯语）';
	@override String get description_english => '说明（英文）';
	@override String get no_roles => '没有角色';
	@override String get merge_two_roles => '合并两个角色';
	@override String get create_new_role => '创建新角色';
	@override String get first_role => '第一个角色';
	@override String get name_arabic => '姓名（阿拉伯语）';
	@override String get second_role => '第二个角色';
	@override String get no_custom_roles_yet => '还没有自定义角色';
	@override String get edit_role => '编辑角色';
	@override String get delete_role => '删除角色';
	@override String get facilities => '设施';
	@override String get student_affairs => '学生事务';
	@override String get teaching => '教学';
	@override String get leadership => '领导';
	@override String get external => '外部的';
	@override String get quick_actions => '快速行动';
	@override String get delete => '删除';
	@override String get merged => '合并';
	@override String get user_details => '用户详细信息';
	@override String get verification => '确认';
	@override String get tags => '标签';
	@override String get danger_zone => '危险区';
	@override String get warning_level => '警告级别';
	@override String get activate => '激活';
	@override String get verified => '已验证';
	@override String get banned => '禁止';
	@override String get verify => '核实';
	@override String get unban => '解禁';
	@override String get permissions_1 => '权限：';
	@override String get deactivate => '停用';
	@override String get unverify => '取消验证';
	@override String delete_role_nameen_this_cannot_be_undone({required Object role_nameEn}) => '删除“${role_nameEn}”？此操作无法撤消。';
	@override String get role_updated => '角色更新';
	@override String get ban_management => '禁令管理';
	@override String get ban => '禁止';
	@override String get not_verified => '未验证';
	@override String get created => '已创建';
	@override String get current_level => '当前级别';
	@override String get no_tags_assigned => '没有分配标签';
	@override String get nationality => '国籍';
	@override String get add_tag => '添加标签';
	@override String get last_login => '上次登录';
	@override String get merged_role_name_arabic => '合并的角色名称（阿拉伯语）';
	@override String get merged_role_name_english => '合并后的角色名称（英文）';
	@override String get merged_permissions_preview => '合并权限预览';
	@override String get roles_merged_successfully => '角色合并成功';
	@override String get select_two_roles_to_combine_their_permis => '选择两个角色来组合他们的权限';
	@override String get ban_user => '禁止用户';
	@override String get permanently_delete => '永久删除';
	@override String get verify_account => '验证账户';
	@override String unban_user_fullname({required Object user_fullName}) => '解禁${user_fullName}？';
	@override String get user_has_normal_access => '用户可以正常访问';
	@override String get soft_delete_deactivate => '软删除（停用）';
	@override String get remove_verification => '删除验证';
	@override String get not_banned => '未禁止';
	@override String verify_user_fullname({required Object user_fullName}) => '验证${user_fullName}';
	@override String get account_verified => '账户已验证';
	@override String get user_banned => '用户被禁止';
	@override String get tag_name => '标签名称';
	@override String warning_level_set_to_level({required Object level}) => '警告级别设置为${level}';
	@override String get tag_removed => '标签已删除';
	@override String get unban_user => '解封用户';
	@override String ban_user_fullname_they_will_lose_system_({required Object user_fullName}) => '禁止${user_fullName}？他们将失去系统访问权限。';
	@override String get identity_not_yet_verified => '身份尚未验证';
	@override String get user_identity_has_been_verified => '用户身份已验证';
	@override String remove_verification_from_user_fullname({required Object user_fullName}) => '从${user_fullName}中删除验证？';
	@override String get institution => '机构';
	@override String get user_cannot_access_the_system => '用户无法访问系统';
	@override String get exceeding => '超越';
	@override String get top_5 => '前 5%';
	@override String get total => '全部的';
	@override String get grade => '年级';
	@override String get college_is_required => '需要大学学历';
	@override String out_of_max({required Object max}) => '超出${max}';
	@override String deactivate_user_fullname({required Object user_fullName}) => '停用${user_fullName}';
	@override String get select_college => '选择学院';
	@override String get select_department => '选择部门';
	@override String get department_is_required => '部门为必填项';
	@override String permanently_delete_user_fullname_this_ca({required Object user_fullName}) => '永久删除${user_fullName}？这无法撤销！';
	@override String get soft_delete => '软删除';
	@override String get permanent_delete => '永久删除';
	@override String get system_appearance => '跟随系统';
	@override String get mark_all_as_read => '全部标为已读';
	@override String get read => '已读';
	@override String get unread => '未读';
	@override String get profile_saved_successfully => '个人资料已保存。';
	@override String get profile_photo_updated => '头像已更新。';
	@override String remove_stafffullname_from_this_department({required Object staff_fullName}) => '将${staff_fullName}从该部门中删除？';
	@override String delete_role_rolenameen_this_cannot_be_undone({required Object role_nameEn}) => '删除“${role_nameEn}”？此操作无法撤消。';
	@override String verify_userfullname({required Object user_fullName}) => '验证${user_fullName}';
	@override String remove_verification_from_userfullname({required Object user_fullName}) => '从${user_fullName}中删除验证？';
	@override String ban_userfullname_they_will_lose_system_access({required Object user_fullName}) => '禁止${user_fullName}？他们将失去系统访问权限。';
	@override String unban_userfullname({required Object user_fullName}) => '解禁${user_fullName}？';
	@override String permanently_delete_userfullname_this_cannot_be_undone({required Object user_fullName}) => '永久删除${user_fullName}？这无法撤销！';
	@override String deactivate_userfullname({required Object user_fullName}) => '停用${user_fullName}';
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
	@override String get announcements => '公告';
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
	@override String get about_college => '关于学院';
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
class _TranslationsMessagingZh extends TranslationsMessagingEn {
	_TranslationsMessagingZh._(TranslationsZh root) : this._root = root, super.internal(root);

	final TranslationsZh _root; // ignore: unused_field

	// Translations
	@override String get gifs => '动图';
	@override String get voice_call => '语音通话';
	@override String get video_call => '视频通话';
	@override String get title => '聊天';
	@override String get no_conversations => '你的对话会显示在这里。';
	@override String get unavailable => '此对话不可用，或你已不再是成员。';
	@override String get no_messages => '暂无消息，开始聊天吧。';
	@override String get message_hint => '输入消息';
	@override String get send_failed => '消息发送失败。请检查网络后重试。';
	@override String get load_older => '加载更早的消息';
	@override String get refresh => '刷新消息';
	@override String get load_more => '加载更多对话';
	@override String get unread => '未读';
	@override String get you => '你';
	@override String get info_unavailable => '会话信息不可用。';
	@override String participant_count({required Object count}) => '成员：${count}';
	@override String get new_message => '新消息';
	@override String get people_search => '搜索学院成员';
	@override String get people_role => '角色';
	@override String get people_all_roles => '所有角色';
	@override String get people_empty => '没有符合搜索条件的合格学院成员。';
	@override String get start_failed => '无法开始对话，请重试。';
	@override String get team_conversation => '教学团队会话';
	@override String get sent => '已发送';
	@override String get delivered => '已送达';
	@override String get edited => '已编辑';
	@override String get deleted_message => '此消息已删除。';
	@override String get attachment => '附件';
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
	@override String get emoji => '表情符号';
	@override String get outbox_title => '待发送消息';
	@override String outbox_count({required Object count}) => '待发送消息：${count}';
	@override String get outbox_sending => '正在发送…';
	@override String get outbox_review => '需要处理';
	@override String get outbox_waiting => '等待发送';
	@override String get outbox_unavailable => '待发送消息暂不可用，请重试。';
	@override String get outbox_remove => '移除本地项目';
	@override String get outbox_remove_notice => '之前的尝试可能已到达服务器。再次发送前请检查会话。';
	@override String get outbox_empty => '没有待发送消息';
	@override late final _TranslationsMessagingPresenceZh presence = _TranslationsMessagingPresenceZh._(_root);
	@override late final _TranslationsMessagingMediaZh media = _TranslationsMessagingMediaZh._(_root);
	@override late final _TranslationsMessagingWorkspaceZh workspace = _TranslationsMessagingWorkspaceZh._(_root);
}

// Path: glass_ui
class _TranslationsGlassUiZh extends TranslationsGlassUiEn {
	_TranslationsGlassUiZh._(TranslationsZh root) : this._root = root, super.internal(root);

	final TranslationsZh _root; // ignore: unused_field

	// Translations
	@override String get courses_title => '每门课程，都是成长的空间。';
	@override String get courses_subtitle => '讲座、资料、教学团队与学习小组，尽在课程空间。';
	@override String get university_title => '大学生活，触手可及。';
	@override String get university_subtitle => '探索学院，查看学业进展并使用校园服务。';
	@override String get feed_title => '你的社区，承载你的志向。';
	@override String get feed_subtitle => '关注校园动态、分享知识、保持联系。';
	@override String get weekly => '每周';
	@override String get daily => '每日';
	@override String get today => '今天';
	@override String get previous_week => '上一周';
	@override String get next_week => '下一周';
	@override String get show_password => '显示密码';
	@override String get hide_password => '隐藏密码';
	@override String selected_count({required Object count}) => '已选择 ${count} 项';
	@override String get my_workspace => '我的工作区';
	@override String get directory => '大学目录';
	@override String get administration => '管理工作区';
	@override String get workspace_subtitle => '所有学业服务集中于此。';
	@override String get course_search => '按课程名称或代码搜索';
	@override String get no_search_results => '没有符合搜索条件的课程。';
	@override String get courses_intro => '课程与学习内容，清晰有序。';
}

// Path: ui
class _TranslationsUiZh extends TranslationsUiEn {
	_TranslationsUiZh._(TranslationsZh root) : this._root = root, super.internal(root);

	final TranslationsZh _root; // ignore: unused_field

	// Translations
	@override late final _TranslationsUiWelcomeZh welcome = _TranslationsUiWelcomeZh._(_root);
	@override late final _TranslationsUiStyleZh style = _TranslationsUiStyleZh._(_root);
	@override late final _TranslationsUiLanguageSwitchZh language_switch = _TranslationsUiLanguageSwitchZh._(_root);
	@override late final _TranslationsUiLanguagesZh languages = _TranslationsUiLanguagesZh._(_root);
	@override late final _TranslationsUiDigitalIdCardBackZh digital_id_card_back = _TranslationsUiDigitalIdCardBackZh._(_root);
	@override late final _TranslationsUiScheduleBuilderZh schedule_builder = _TranslationsUiScheduleBuilderZh._(_root);
	@override late final _TranslationsUiCourseFileActionsZh course_file_actions = _TranslationsUiCourseFileActionsZh._(_root);
	@override late final _TranslationsUiRegistrationZh registration = _TranslationsUiRegistrationZh._(_root);
	@override late final _TranslationsUiAboutZh about = _TranslationsUiAboutZh._(_root);
	@override late final _TranslationsUiHorusAppZh horus_app = _TranslationsUiHorusAppZh._(_root);
	@override late final _TranslationsUiDigitalIdThemeRepositoryZh digital_id_theme_repository = _TranslationsUiDigitalIdThemeRepositoryZh._(_root);
	@override late final _TranslationsUiFormatsZh formats = _TranslationsUiFormatsZh._(_root);
	@override late final _TranslationsUiHorusTopBarZh horus_top_bar = _TranslationsUiHorusTopBarZh._(_root);
	@override late final _TranslationsUiPrivacyZh privacy = _TranslationsUiPrivacyZh._(_root);
	@override late final _TranslationsUiRouteRecoveryZh route_recovery = _TranslationsUiRouteRecoveryZh._(_root);
}

// Path: reference_copy
class _TranslationsReferenceCopyZh extends TranslationsReferenceCopyEn {
	_TranslationsReferenceCopyZh._(TranslationsZh root) : this._root = root, super.internal(root);

	final TranslationsZh _root; // ignore: unused_field

	// Translations
	@override late final _TranslationsReferenceCopyCollegesZh colleges = _TranslationsReferenceCopyCollegesZh._(_root);
	@override late final _TranslationsReferenceCopyIdentityZh identity = _TranslationsReferenceCopyIdentityZh._(_root);
}

// Path: academic_catalog
class _TranslationsAcademicCatalogZh extends TranslationsAcademicCatalogEn {
	_TranslationsAcademicCatalogZh._(TranslationsZh root) : this._root = root, super.internal(root);

	final TranslationsZh _root; // ignore: unused_field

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
	@override late final _TranslationsAcademicCatalogNotesZh notes = _TranslationsAcademicCatalogNotesZh._(_root);
	@override String get knowledge_areas => '知识领域';
	@override String get practical_skills => '实践技能';
	@override String get learning_activities => '学习活动示例';
	@override String get career_directions => '职业方向';
	@override String get educational_note => 'HORUS 教育概览。这些主题介绍该学科，并非官方培养方案或就业保证。';
}

// Path: resource_errors
class _TranslationsResourceErrorsZh extends TranslationsResourceErrorsEn {
	_TranslationsResourceErrorsZh._(TranslationsZh root) : this._root = root, super.internal(root);

	final TranslationsZh _root; // ignore: unused_field

	// Translations
	@override String get unauthorized => '无法验证您的登录。请重新登录。';
	@override String get forbidden => '您没有执行此操作的权限。';
	@override String get notFound => '找不到请求的信息。';
	@override String get validation => '部分信息无效。请检查后重试。';
	@override String get conflict => '此更改与当前记录冲突。请刷新后重试。';
	@override String get network => '发生网络错误。请检查连接后重试。';
	@override String get rateLimited => '请求过多。请稍候重试。';
	@override String get server => '服务暂时不可用。请稍后重试。';
	@override String get unknown => '出现错误。请重试。';
	@override String invalid_repository({required Object label}) => '无效的存储库${label}。';
	@override String get invalid_limit => '结果数量限制无效。';
	@override String get invalid_page => '分页范围无效。';
	@override String get record_missing => '找不到请求的记录。';
	@override String get invalid_link_duration => '文件链接有效期无效。';
	@override String get course_file_unavailable => '此课程文件不可用。';
	@override String get upload_failed => '无法完成文件上传。';
	@override String get unknown_name => '未知';
	@override String get identifier_table => '表';
	@override String get identifier_filter_column => '筛选列';
	@override String get identifier_order_column => '排序列';
	@override String get identifier_storage_bucket => '存储桶';
}

// Path: registration_failures
class _TranslationsRegistrationFailuresZh extends TranslationsRegistrationFailuresEn {
	_TranslationsRegistrationFailuresZh._(TranslationsZh root) : this._root = root, super.internal(root);

	final TranslationsZh _root; // ignore: unused_field

	// Translations
	@override String get registrationClosed => '注册已关闭。';
	@override String get priorityWindowNotOpen => '优先注册尚未开始。';
	@override String get prerequisiteMissing => '未满足必需的先修条件。';
	@override String get belowMinimumCredits => '已选学分低于规定的最低学分。';
	@override String belowPolicyMinimum({required Object credits}) => '请至少选择 ${credits} 个学分。';
	@override String abovePolicyMaximum({required Object credits}) => '最多可选 ${credits} 个学分。';
	@override String get aboveMaximumCredits => '所选课程超过您的学分上限。';
	@override String get sectionFull => '该班次已无剩余名额。';
	@override String get groupMismatch => '所选主组已不可用。';
	@override String get sectionMismatch => '所选班次已不可用。';
	@override String get scheduleConflict => '已发布的课表存在冲突。请联系教务处。';
	@override String get alreadyRegistered => '您本学期的注册已锁定。';
	@override String get courseUnavailable => '一个或多个所选课程不可用。';
	@override String get unauthorized => '请重新登录以继续。';
	@override String get forbidden => '您没有完成注册的权限。';
	@override String get conflict => '注册信息已更改。请刷新并检查您的选择。';
	@override String get network => '请检查连接后重试。';
	@override String get unknown => '无法完成注册。请重试。';
}

// Path: access
class _TranslationsAccessZh extends TranslationsAccessEn {
	_TranslationsAccessZh._(TranslationsZh root) : this._root = root, super.internal(root);

	final TranslationsZh _root; // ignore: unused_field

	// Translations
	@override String get permission_requests => '权限申请';
	@override String get permission_requests_empty => '你没有权限申请。';
	@override String get permission_request_draft => '草稿';
	@override String get permission_request_submitted => '已提交';
	@override String get permission_request_withdrawn => '已撤回';
	@override String get permission_request_expired => '已过期';
	@override String role_parent_add_for({required Object role}) => '将 ${role} 添加为父角色';
	@override String role_parent_remove_for({required Object role}) => '移除父角色 ${role}';
	@override String get role_hierarchy => '角色继承';
	@override String get role_parent_empty => '此权限域中没有符合条件的父角色。';
	@override String get role_parent_inherited => '已继承';
	@override String get role_parent_add => '添加父角色';
	@override String get role_parent_remove => '移除父角色';
	@override String get role_catalog => '角色目录';
	@override String get role_catalog_empty => '此权限域中没有角色定义。';
	@override String get role_catalog_next => '下一页';
	@override String get role_catalog_previous => '上一页';
	@override String get role_catalog_active => '启用';
	@override String get role_catalog_inactive => '停用';
	@override String get transfer_title => '平台所有权转让';
	@override String get transfer_request => '请求转让';
	@override String get transfer_accept => '接受所有权';
	@override String get transfer_cancel => '取消转让';
	@override String get transfer_request_description => '请输入预定接收者已验证的账户标识符。接收者必须通过身份验证器验证后接受请求。';
	@override String get transfer_accept_description => '接受后，你将成为系统所有者，原所有者的平台权限将被撤销。';
	@override String get transfer_cancel_description => '接收者将无法再接受此请求。';
	@override String get transfer_account_id => '接收者账户标识符';
	@override String get transfer_account_invalid => '请输入另一个账户的有效标识符。';
	@override String get transfer_incoming => '收到的转让';
	@override String get transfer_outgoing => '发出的转让';
	@override String get transfer_pending => '等待接收者';
	@override String get transfer_accepted => '已接受';
	@override String get transfer_cancelled => '已取消';
	@override String get transfer_expired => '已过期';
	@override String transfer_deadline({required Object date}) => '${date} 到期';
	@override String get verify_authenticator => '验证身份验证器';
	@override String get authenticator => '身份验证器';
	@override String get authenticator_code => '身份验证器验证码';
	@override String get no_verified_authenticator => '此账户没有可用的已验证身份验证器。';
	@override String get authenticator_failed => '验证失败。请尝试新的验证码。';
	@override String get create_role => '创建角色';
	@override String get create_role_inactive_description => '新角色处于停用状态，直到另行批准并分配。';
	@override String get technical_authority => '技术权限';
	@override String get academic_authority => '学术权限';
	@override String get role_domain => '权限域';
	@override String get role_code => '角色标识符';
	@override String get role_code_invalid => '请输入以字母开头的 2 至 63 个小写字母、数字或下划线。请勿使用 system_owner。';
	@override String get role_created => '已创建停用的角色。';
	@override String get role_step_up_required => '创建角色需要最近通过身份验证器验证的会话。';
	@override String get platform_authority => '平台权限';
	@override String get system_owner => '系统所有者';
	@override String get reviewer_requests => '审核员申请';
	@override String get no_reviewer_requests => '您没有审核员申请。';
	@override String get reviewer_request_pending => '已提交审核';
	@override String get reviewer_request_withdrawn => '已撤回';
	@override String get withdraw_title => '撤回申请';
	@override String get withdraw_confirmation => '要撤回此审核员申请吗？';
	@override String get withdraw_failed => '撤回失败，请重试。';
	@override String get previous_requests => '上一页申请';
	@override String get next_requests => '下一页申请';
	@override String get title => '我的访问权限';
	@override String get subtitle => '您当前的账户角色和权限标识。';
	@override String get roles_title => '账户角色';
	@override String get permissions_title => '当前权限标识';
	@override String get scope_title => '访问权限的运作方式';
	@override String get scope_description => '账户角色和权限标识并不保证您可以访问所有记录。服务器会检查每项操作及其适用范围。正式的学术授权需要经过独立核验的机构证明。';
	@override String get no_permissions => '未返回此账户的权限标识。';
	@override String get unavailable_title => '账户访问信息不可用';
	@override String get unavailable_description => '账户信息必须完成加载，并通过当前的访问检查。';
}

// Path: academic_projects
class _TranslationsAcademicProjectsZh extends TranslationsAcademicProjectsEn {
	_TranslationsAcademicProjectsZh._(TranslationsZh root) : this._root = root, super.internal(root);

	final TranslationsZh _root; // ignore: unused_field

	// Translations
	@override String get workspace => '学术项目';
	@override String get new_project => '新建项目';
	@override String get edit_project => '编辑草稿';
	@override String get available => '可选项目';
	@override String get myTeams => '我的团队';
	@override String get invitations => '邀请';
	@override String get manage => '管理项目';
	@override String get search => '搜索项目或课程';
	@override String get project_kind => '项目类型';
	@override String get all_types => '全部类型';
	@override String get kind_course => '课程项目';
	@override String get kind_specialization => '专业项目';
	@override String get kind_graduation => '毕业项目';
	@override String get kind_general => '通用项目';
	@override String get study_level => '年级';
	@override String get team_size => '团队人数';
	@override String get same_section => '同组同小班';
	@override String get same_group => '同组';
	@override String get same_specialization => '同专业';
	@override String get same_college => '同学院';
	@override String get team_scope => '组队资格';
	@override String get team_rules => '组队规则';
	@override String get min_members => '最少人数';
	@override String get max_members => '最多人数';
	@override String get team_deadline => '组队截止时间';
	@override String get submission_deadline => '提交截止时间';
	@override String get opens_at => '开放时间';
	@override String get deadlines => '日期与截止时间';
	@override String get no_term => '未配置有效学期。';
	@override String get no_projects => '没有可用项目。';
	@override String get no_teams => '暂无团队。';
	@override String get no_invitations => '暂无邀请。';
	@override String get refresh => '刷新';
	@override String get expires => '到期';
	@override String get accept => '接受';
	@override String get decline => '拒绝';
	@override String get title_en => '英文标题';
	@override String get title_ar => '阿拉伯语标题';
	@override String get description => '描述';
	@override String get academic_scope => '学术范围';
	@override String get course => '课程';
	@override String get department => '系';
	@override String get program => '专业';
	@override String get all_programs => '所有符合资格的专业';
	@override String get requirements => '要求与说明';
	@override String get deliverables => '交付成果';
	@override String get deliverable_title => '交付成果名称';
	@override String get deliverable_type => '交付类型';
	@override String get type_text => '文本';
	@override String get type_link => 'HTTPS 链接';
	@override String get type_file => '文件';
	@override String get required_field => '必填';
	@override String get optional => '可选';
	@override String get add_deliverable => '添加交付成果';
	@override String get remove => '移除';
	@override String get rubric => '评分标准';
	@override String get criterion => '评分项';
	@override String get points => '最高分';
	@override String get add_criterion => '添加评分项';
	@override String get invalid_configuration => '请检查范围、人数、分数与截止时间。';
	@override String get save_draft => '保存草稿';
	@override String get project_details => '项目详情';
	@override String get publish => '发布项目';
	@override String get close_project => '关闭项目';
	@override String get cancel_project => '取消项目';
	@override String get confirm_action => '确认后继续。';
	@override String get none => '无';
	@override String get create_team => '创建团队';
	@override String get create_team_help => '创建团队后，通过学号邀请符合资格的学生。';
	@override String get team_registration_closed => '组队已关闭。';
	@override String get team_name => '团队名称';
	@override String get minimum_met => '已达到最少人数。';
	@override String get minimum_not_met => '需要更多已接受邀请的成员。';
	@override String get leader => '队长';
	@override String get transfer_leader => '转让队长';
	@override String get remove_member => '移除成员';
	@override String get invite_help => '输入准确学号，以逗号或换行分隔。邀请不预留名额。';
	@override String get student_numbers => '学号';
	@override String get send_invites => '发送邀请';
	@override String get invalid_student_numbers => '请输入 1 至 20 个学号。';
	@override String get team_full => '团队人数已满。';
	@override String get lock => '确认并锁定团队';
	@override String get disband => '解散团队';
	@override String get leave => '退出团队';
	@override String get revoke_invite => '撤回邀请';
	@override String get teams => '团队';
	@override String get submissions => '提交记录';
	@override String get no_submissions => '暂无提交。';
	@override String get submit => '提交项目';
	@override String get submit_revision => '提交新版本';
	@override String get version => '版本';
	@override String get grade => '成绩';
	@override String get review => '评审提交';
	@override String get feedback => '反馈';
	@override String get invalid_score => '请输入允许范围内的分数。';
	@override String get https_required => '请输入有效的 HTTPS 链接。';
	@override String get file_not_available => '必需文件上传尚未启用。请联系项目导师。';
	@override String get status_draft => '草稿';
	@override String get status_published => '已发布';
	@override String get status_closed => '已关闭';
	@override String get status_cancelled => '已取消';
	@override String get status_forming => '组队中';
	@override String get status_locked => '已锁定';
	@override String get status_submitted => '已提交';
	@override String get status_disbanded => '已解散';
	@override String get status_pending => '待处理';
	@override String get status_accepted => '已接受';
	@override String get status_declined => '已拒绝';
	@override String get status_revoked => '已撤回或不再符合资格';
	@override String get status_expired => '已过期';
	@override String get status_unavailable => '学生不可用或不符合资格';
	@override String get status_rate_limited => '已达邀请限制';
}

// Path: registration_receipt
class _TranslationsRegistrationReceiptZh extends TranslationsRegistrationReceiptEn {
	_TranslationsRegistrationReceiptZh._(TranslationsZh root) : this._root = root, super.internal(root);

	final TranslationsZh _root; // ignore: unused_field

	// Translations
	@override String get request_submitted => '选课申请已提交';
	@override String get checking_request => '正在确认申请是否收到，请勿重复提交。';
	@override String get schedule_confirmed => '课表已确认';
	@override String get schedule_waiting_payment => '课表选择正在等待账单付款。';
	@override String get schedule_payment_review => '课表在付款审核完成前保持锁定。';
	@override String get schedule_finalization => '已收到付款，等待最终确认课表。';
	@override String get schedule_hold_expired => '课表预留已过期，现有申请仍锁定。';
	@override String get course_selection => '课程选择';
	@override String get selection_locked => '本学期已提交的选择已锁定。';
	@override String get timetable_selection => '课表选择';
	@override String get hold_help => '请联系教务部门处理现有账单及选课申请。';
	@override String get view_invoice => '查看账单';
	@override String get check_status => '检查选课状态';
	@override String get request_details => '已提交的选课详情';
	@override String get credit_price => '每学分费用';
	@override String get submitted_at => '提交时间';
	@override String get hold_expires => '预留到期时间';
	@override String get submitted_courses => '已提交课程';
}

// Path: onboarding.language
class _TranslationsOnboardingLanguageZh extends TranslationsOnboardingLanguageEn {
	_TranslationsOnboardingLanguageZh._(TranslationsZh root) : this._root = root, super.internal(root);

	final TranslationsZh _root; // ignore: unused_field

	// Translations
	@override String get title => '选择你的语言';
	@override String get subtitle => '选择你喜欢的界面语言';
	@override String get english => '英语';
	@override String get arabic => '阿拉伯语';
	@override String get german => '德语';
	@override String get chinese => '中文';
	@override String get hint => '你以后可以在设置中更改此设置';
}

// Path: onboarding.faculties_directory
class _TranslationsOnboardingFacultiesDirectoryZh extends TranslationsOnboardingFacultiesDirectoryEn {
	_TranslationsOnboardingFacultiesDirectoryZh._(TranslationsZh root) : this._root = root, super.internal(root);

	final TranslationsZh _root; // ignore: unused_field

	// Translations
	@override String get title => '我们的学院';
	@override String get subtitle => '探索我们多样化的学术部门';
}

// Path: onboarding.style
class _TranslationsOnboardingStyleZh extends TranslationsOnboardingStyleEn {
	_TranslationsOnboardingStyleZh._(TranslationsZh root) : this._root = root, super.internal(root);

	final TranslationsZh _root; // ignore: unused_field

	// Translations
	@override String get title => '选择你的风格';
	@override String get subtitle => '选择你喜欢的界面设计';
	@override late final _TranslationsOnboardingStyleClassicZh classic = _TranslationsOnboardingStyleClassicZh._(_root);
	@override late final _TranslationsOnboardingStyleGlassZh glass = _TranslationsOnboardingStyleGlassZh._(_root);
}

// Path: onboarding.theme
class _TranslationsOnboardingThemeZh extends TranslationsOnboardingThemeEn {
	_TranslationsOnboardingThemeZh._(TranslationsZh root) : this._root = root, super.internal(root);

	final TranslationsZh _root; // ignore: unused_field

	// Translations
	@override String get title => '选择一个主题';
	@override String get subtitle => '明亮或黑暗，由你选择';
	@override String get light => '明亮';
	@override String get dark => '黑暗';
}

// Path: auth.splash
class _TranslationsAuthSplashZh extends TranslationsAuthSplashEn {
	_TranslationsAuthSplashZh._(TranslationsZh root) : this._root = root, super.internal(root);

	final TranslationsZh _root; // ignore: unused_field

	// Translations
	@override String get welcome_prefix => '欢迎，';
}

// Path: auth.guest_registration
class _TranslationsAuthGuestRegistrationZh extends TranslationsAuthGuestRegistrationEn {
	_TranslationsAuthGuestRegistrationZh._(TranslationsZh root) : this._root = root, super.internal(root);

	final TranslationsZh _root; // ignore: unused_field

	// Translations
	@override String get title => '创建访客账户';
	@override String get subtitle => '访客账户只能访问大学公开信息。';
	@override String get full_name => '姓名';
	@override String get email => '大学邮箱';
	@override String get password => '密码';
	@override String get confirm_password => '确认密码';
	@override String get submit => '创建访客账户';
	@override String get validation => '请填写所有字段并使用有效的 @horus.edu.eg 邮箱。';
	@override String get password_mismatch => '两次输入的密码不一致。';
	@override String get request_failed => '无法创建账户。请检查信息后重试。';
	@override String get already_have_account => '已有账户？登录';
	@override String get confirmation_required => '请先通过邮件确认账户，再登录。';
}

// Path: auth.access_pending
class _TranslationsAuthAccessPendingZh extends TranslationsAuthAccessPendingEn {
	_TranslationsAuthAccessPendingZh._(TranslationsZh root) : this._root = root, super.internal(root);

	final TranslationsZh _root; // ignore: unused_field

	// Translations
	@override String get title => '访问权限待审核';
	@override String get body => '此账户没有有效的大学角色。如认为有误，请联系大学支持。';
	@override String get sign_out => '退出登录';
	@override String get profile_missing => '此认证账户未关联 Horus 个人资料。请联系大学支持。';
	@override String get profile_load_failed => 'Horus 无法加载账户权限。请检查网络后重新登录。';
}

// Path: auth.login
class _TranslationsAuthLoginZh extends TranslationsAuthLoginEn {
	_TranslationsAuthLoginZh._(TranslationsZh root) : this._root = root, super.internal(root);

	final TranslationsZh _root; // ignore: unused_field

	// Translations
	@override String get welcome => '欢迎回来';
	@override String get subtitle => '登录以继续';
	@override String get email => '电子邮件';
	@override String get email_hint => '输入大学邮箱或用户名';
	@override String get password => '密码';
	@override String get required_fields => '请输入邮箱和密码。';
	@override String get invalid_email => '请使用以 @horus.edu.eg 结尾的有效大学邮箱。';
	@override String get sign_in_failed => '无法登录。请检查信息后重试。';
	@override String get forgot_password => '忘记密码？';
	@override String get submit => '登录';
	@override String get guest => '作为访客浏览';
	@override String get email_not_confirmed => '请先验证电子邮件地址，然后再登录。';
	@override String get network_error => '无法连接 Horus。请检查网络连接后重试。';
	@override String get too_many_attempts => '登录尝试次数过多。请稍候再试。';
	@override String get account_unavailable => '此账户无法登录。请联系大学支持。';
}

// Path: auth.forgot_password
class _TranslationsAuthForgotPasswordZh extends TranslationsAuthForgotPasswordEn {
	_TranslationsAuthForgotPasswordZh._(TranslationsZh root) : this._root = root, super.internal(root);

	final TranslationsZh _root; // ignore: unused_field

	// Translations
	@override String get title => '忘记密码';
	@override String get subtitle => '选择恢复方法';
	@override String get method_online => '在线申请';
	@override String get phone_label => '电话号码';
	@override String get upload_id => '上传证件照';
	@override String get upload_id_hint => '点击上传清晰的大学身份证照片';
	@override String get submit => '提交申请';
	@override String get back => '返回登录';
	@override String get error_empty_phone => '请输入你的电话号码';
	@override String get error_empty_email => '请输入你的电子邮件';
	@override String get error_no_id => '请上传你的证件照';
	@override String get success => '申请提交成功';
	@override String get id_uploaded => '证件已上传';
	@override String get choose_account_recovery_method => '选择帐户恢复方法';
	@override String get back_to_login => '返回登录';
}

// Path: auth.password_policy
class _TranslationsAuthPasswordPolicyZh extends TranslationsAuthPasswordPolicyEn {
	_TranslationsAuthPasswordPolicyZh._(TranslationsZh root) : this._root = root, super.internal(root);

	final TranslationsZh _root; // ignore: unused_field

	// Translations
	@override String get requirements => '请使用至少12个字符，包含英文大写和小写字母、数字和符号（例如 ! 或 @）。';
	@override String get rejected => '服务器拒绝了此密码。请选择符合要求的更强密码。';
	@override String get network_error => '无法更新密码。请检查网络连接后重试。';
	@override String get rate_limited => '请求过多。请稍候再试。';
	@override String get sign_in_again => '更改密码前请重新登录。';
	@override String get not_allowed => '目前无法更改密码。请联系大学支持团队。';
	@override String get update_failed => '无法更新密码。请重试。';
}

// Path: auth.recovery
class _TranslationsAuthRecoveryZh extends TranslationsAuthRecoveryEn {
	_TranslationsAuthRecoveryZh._(TranslationsZh root) : this._root = root, super.internal(root);

	final TranslationsZh _root; // ignore: unused_field

	// Translations
	@override String get intro => '恢复账户';
	@override String get identity => '账户信息';
	@override String get student_id => '大学学号';
	@override String get phone => '已验证手机号（含国际区号）';
	@override String get email => '完整的注册邮箱';
	@override String get kContinue => '继续';
	@override String get image => '大学学生证';
	@override String get image_hint => '选择清晰的 JPEG、PNG 或 WebP 图片（不超过 5 MB）。继续前可更换。';
	@override String get choose_image => '选择图片';
	@override String get replace_image => '更换图片';
	@override String get send_code => '继续短信验证';
	@override String get code => '短信验证码';
	@override String get code_hint => '如果信息与已验证手机号的有效账户匹配，验证码将发送至该号码。否则请联系大学 IT 部门。';
	@override String get verify => '验证代码';
	@override String get resend => '重新发送';
	@override String get password => '新密码';
	@override String get confirm_password => '确认新密码';
	@override String get set_password => '设置新密码';
	@override String get success_title => '密码已更改';
	@override String get success_body => '密码已更改。请使用新密码登录。';
	@override String get login => '返回登录';
	@override String get it_title => '需要大学 IT 协助？';
	@override String get it_body => '如果无法在之前验证的手机上接收验证码，请携带学生证前往大学 IT 部门。';
	@override String get invalid_identity => '请输入完整邮箱、学号和国际格式的已验证手机号。';
	@override String get invalid_image => '请选择不超过 5 MB 的有效图片。';
	@override String get missing_image => '请先选择学生证图片。';
	@override String get invalid_code => '请输入六位验证码。';
	@override String get password_mismatch => '两次输入的密码不一致。';
	@override String get service_error => '恢复服务不可用。请稍后重试或联系大学 IT。';
	@override String get code_error => '验证码无效或已过期。请重试或获取新验证码。';
	@override String get reset_error => '重置请求已过期或已使用。请重新开始。';
	@override String get rate_limited => '尝试次数过多，请稍后重试。';
	@override String get pending => '如果信息匹配，请查看之前验证的手机。';
	@override String get cancel => '取消恢复';
}

// Path: auth.experience
class _TranslationsAuthExperienceZh extends TranslationsAuthExperienceEn {
	_TranslationsAuthExperienceZh._(TranslationsZh root) : this._root = root, super.internal(root);

	final TranslationsZh _root; // ignore: unused_field

	// Translations
	@override String get hero_eyebrow => '荷鲁斯大学';
	@override String get hero_title => '欢迎来到智慧大学';
	@override String get hero_body => '登录以继续';
	@override String get welcome_title => '学生门户';
	@override String get welcome_body => '欢迎来到智慧大学';
	@override String get welcome_back_body => '登录以继续';
	@override String get sign_in_title => '登录';
	@override String get feature_learning => '课程';
	@override String get feature_community => '消息';
	@override String get enter_app => '开始使用';
	@override String get confirm_email_title => '请查收邮件';
	@override String get automatic_preferences => '语言和外观默认跟随设备设置。';
	@override String greeting({required Object name}) => '你好，${name}';
	@override String get recovery_body => '通过身份验证和验证码重设密码。';
	@override String recovery_progress({required Object current, required Object total}) => '第 ${current} 步，共 ${total} 步';
	@override String get email_domain => '@horus.edu.eg';
}

// Path: home.tabs
class _TranslationsHomeTabsZh extends TranslationsHomeTabsEn {
	_TranslationsHomeTabsZh._(TranslationsZh root) : this._root = root, super.internal(root);

	final TranslationsZh _root; // ignore: unused_field

	// Translations
	@override String get home => '首页';
	@override String get search => '搜索';
	@override String get notifications => '通知';
	@override String get profile => '个人资料';
	@override String get colleges => '学院';
	@override String get student => '学生';
}

// Path: settings.sections
class _TranslationsSettingsSectionsZh extends TranslationsSettingsSectionsEn {
	_TranslationsSettingsSectionsZh._(TranslationsZh root) : this._root = root, super.internal(root);

	final TranslationsZh _root; // ignore: unused_field

	// Translations
	@override String get account => '账户';
	@override String get display => '显示';
	@override String get notifications => '通知';
	@override String get about => '关于';
}

// Path: settings.tiles
class _TranslationsSettingsTilesZh extends TranslationsSettingsTilesEn {
	_TranslationsSettingsTilesZh._(TranslationsZh root) : this._root = root, super.internal(root);

	final TranslationsZh _root; // ignore: unused_field

	// Translations
	@override String get edit_profile => '编辑资料';
	@override String get change_password => '修改密码';
	@override String get dark_mode => '深色模式';
	@override String get language => '语言';
	@override String get ui_style => '界面风格';
	@override String get app_notifications => '应用通知';
	@override String get test_notifications => '测试通知';
	@override String get about_app => '关于应用';
	@override String get privacy_policy => '隐私政策';
	@override String get logout => '退出登录';
}

// Path: settings.messages
class _TranslationsSettingsMessagesZh extends TranslationsSettingsMessagesEn {
	_TranslationsSettingsMessagesZh._(TranslationsZh root) : this._root = root, super.internal(root);

	final TranslationsZh _root; // ignore: unused_field

	// Translations
	@override String get switching_theme => '正在切换主题...';
	@override String get changing_language => '正在更改语言...';
	@override String get rebuilding_design => '正在重建设计系统...';
}

// Path: colleges.details
class _TranslationsCollegesDetailsZh extends TranslationsCollegesDetailsEn {
	_TranslationsCollegesDetailsZh._(TranslationsZh root) : this._root = root, super.internal(root);

	final TranslationsZh _root; // ignore: unused_field

	// Translations
	@override String get dean => '院長';
	@override String get staff => '学术人员';
	@override String get view_all => '查看全部';
	@override String get departments => '系别';
	@override String get explore_majors => '探索可用专业';
	@override String get majors => '专业';
	@override String get dean_title => '院长';
	@override String get staff_member => '教职员工';
	@override String get vice_dean => '副院长';
	@override String get head_of_dept => '系主任';
	@override String get assoc_prof => '副教授';
	@override String get academic_statistics => '学术统计';
	@override String get students => '学生';
	@override String get academic_staff => '学术人员';
	@override String get teaching_assistants => '助教';
	@override String get published_articles => '已发表文章';
}

// Path: colleges.departments
class _TranslationsCollegesDepartmentsZh extends TranslationsCollegesDepartmentsEn {
	_TranslationsCollegesDepartmentsZh._(TranslationsZh root) : this._root = root, super.internal(root);

	final TranslationsZh _root; // ignore: unused_field

	// Translations
	@override String get medical_laboratories_technology => '医学检验技术';
	@override String get radiology_and_imaging_technology => '放射与影像技术';
	@override String get respiratory_care_technology => '呼吸治疗技术';
	@override String get dental_prosthetics_technology => '口腔修复技术';
	@override String get health_administration_and_informatics_technology => '健康管理与信息技术';
	@override String get accounting => '会计学';
	@override String get business_management => '工商管理';
	@override String get economics => '经济学';
	@override String get marketing => '市场营销';
	@override String get accounting_program_english => '会计学项目（英语）';
	@override String get business_administration_program_english => '工商管理项目（英语）';
	@override String get basic_sciences_in_dentistry => '牙科基础科学';
	@override String get basic_medical_and_clinical_sciences => '基础医学与临床科学';
	@override String get oral_and_maxillofacial_surgery => '口腔颌面外科';
	@override String get orthodontics_and_pediatric_dentistry => '正畸与儿童牙科';
	@override String get periodontics_and_oral_medicine => '牙周病与口腔医学';
	@override String get prosthodontics => '口腔修复学';
	@override String get conservative_dentistry_and_endodontics => '牙科保守治疗与牙髓病学';
	@override String get architectural_engineering => '建筑工程';
	@override String get basic_sciences => '基础科学';
	@override String get civil_engineering => '土木工程';
	@override String get mechanical_engineering => '机械工程';
	@override String get electrical_engineering => '电气工程';
	@override String get artificial_intelligence_engineering => '人工智能工程';
	@override String get interior_design_and_architecture => '室内设计与建筑';
	@override String get furniture_design_and_production_technology => '家具设计与生产技术';
	@override String get graphics_and_digital_arts => '平面与数字艺术';
	@override String get animation_and_multimedia => '动画与多媒体';
	@override String get medical_education => '医学教育';
	@override String get histology_and_cell_biology => '组织学与细胞生物学';
	@override String get clinical_pharmacy => '临床药学';
	@override String get human_anatomy_and_embryology => '人体解剖学与胚胎学';
	@override String get medical_physiology => '医学生理学';
	@override String get medical_microbiology_and_immunology => '医学微生物学与免疫学';
	@override String get forensic_medicine_and_toxicology => '法医学与毒理学';
	@override String get community_medicine_and_public_health => '社区医学与公共卫生';
	@override String get biochemistry => '生物化学';
	@override String get pathology => '病理学';
	@override String get english_language_program => '英语语言项目';
	@override String get german_language_program => '德语语言项目';
	@override String get chinese_language_program => '汉语语言项目';
	@override String get french_department => '法语系';
	@override String get translation_department => '翻译系';
	@override String get pharmaceutical_chemistry => '药物化学';
	@override String get pharmacology_and_biochemistry => '药理学与生物化学';
	@override String get pharmacognosy => '生药学';
	@override String get microbiology_and_immunology => '微生物学与免疫学';
	@override String get pharmaceutical_technology => '制药技术';
	@override String get pharmacy_practice => '药剂实践';
	@override String get basic_sciences_pt => '物理治疗基础科学';
	@override String get biomechanics => '生物力学';
	@override String get pt_internal_medicine_and_geriatrics => '内科与老年物理治疗';
	@override String get pt_womens_health => '女性健康物理治疗';
	@override String get pt_surgery_and_integumentary => '外科物理治疗';
	@override String get pt_orthopedics => '骨科物理治疗';
	@override String get pt_neurology => '神经物理治疗';
	@override String get pt_pediatrics => '儿科物理治疗';
	@override String get artificial_biomedical_computing => '人工智能生物医学计算';
	@override String get artificial_cybersecurity => '人工智能网络安全';
	@override String get ai_and_data_science => '人工智能与数据科学';
	@override String get ai_for_robotics => '机器人人工智能';
	@override String get smart_systems => '智能系统';
}

// Path: transcript.overview
class _TranslationsTranscriptOverviewZh extends TranslationsTranscriptOverviewEn {
	_TranslationsTranscriptOverviewZh._(TranslationsZh root) : this._root = root, super.internal(root);

	final TranslationsZh _root; // ignore: unused_field

	// Translations
	@override String get gpa => '累计 GPA';
	@override String get credits => '已修学分';
	@override String get standing => '学术状态';
	@override String get active => '状态良好';
}

// Path: transcript.semester
class _TranslationsTranscriptSemesterZh extends TranslationsTranscriptSemesterEn {
	_TranslationsTranscriptSemesterZh._(TranslationsZh root) : this._root = root, super.internal(root);

	final TranslationsZh _root; // ignore: unused_field

	// Translations
	@override String get fall => '秋季学期';
	@override String get spring => '春季学期';
	@override String get summer => '夏季学期';
}

// Path: transcript.course
class _TranslationsTranscriptCourseZh extends TranslationsTranscriptCourseEn {
	_TranslationsTranscriptCourseZh._(TranslationsZh root) : this._root = root, super.internal(root);

	final TranslationsZh _root; // ignore: unused_field

	// Translations
	@override String get grade => '成绩';
	@override String get credits => '学分';
	@override late final _TranslationsTranscriptCourseStatusZh status = _TranslationsTranscriptCourseStatusZh._(_root);
}

// Path: academic_progress.categories
class _TranslationsAcademicProgressCategoriesZh extends TranslationsAcademicProgressCategoriesEn {
	_TranslationsAcademicProgressCategoriesZh._(TranslationsZh root) : this._root = root, super.internal(root);

	final TranslationsZh _root; // ignore: unused_field

	// Translations
	@override String get university => '大学要求';
	@override String get faculty => '学院要求';
	@override String get major => '专业要求';
	@override String get electives => '选修课';
	@override String get university_name => '荷鲁斯大学';
}

// Path: academic_progress.status
class _TranslationsAcademicProgressStatusZh extends TranslationsAcademicProgressStatusEn {
	_TranslationsAcademicProgressStatusZh._(TranslationsZh root) : this._root = root, super.internal(root);

	final TranslationsZh _root; // ignore: unused_field

	// Translations
	@override String get completed => '已完成';
	@override String get in_progress => '进行中';
	@override String get remaining => '剩余';
	@override String get requirement_met => '要求已满足';
}

// Path: action_plan.status
class _TranslationsActionPlanStatusZh extends TranslationsActionPlanStatusEn {
	_TranslationsActionPlanStatusZh._(TranslationsZh root) : this._root = root, super.internal(root);

	final TranslationsZh _root; // ignore: unused_field

	// Translations
	@override String get planned => '已规划';
	@override String get enrolled => '已选课';
	@override String get passed => '已通过';
	@override String get failed => '未通过';
	@override String get withdrawn => '已退课';
	@override String get unknown => '状态不可用';
}

// Path: course_workspace.s2_grades
class _TranslationsCourseWorkspaceS2GradesZh extends TranslationsCourseWorkspaceS2GradesEn {
	_TranslationsCourseWorkspaceS2GradesZh._(TranslationsZh root) : this._root = root, super.internal(root);

	final TranslationsZh _root; // ignore: unused_field

	// Translations
	@override String get intro => '教师在本课程和学期内录入成绩。学生成绩将在后续 S2 阶段开放前保持不可用。';
	@override String get not_configured => '当前学期尚未为此课程设置评分上下文。';
	@override String get permission_denied => '您无权访问此评分上下文。';
	@override String get load_error => '无法加载成绩，请重试。';
	@override String get draft => '草稿';
	@override String get submitted => '已提交 — 编辑已锁定';
	@override String get returned => '已退回 — 可编辑';
	@override String get published => '已发布 — 编辑已锁定';
	@override String get structure => '评分结构';
	@override String get component => '项目';
	@override String get maximum => '最高分';
	@override String get kind => '项目类型';
	@override String get standard => '普通';
	@override String get final_exam => '期末考试';
	@override String get add_component => '添加项目';
	@override String get update_component => '保存项目';
	@override String get delete_component => '删除项目';
	@override String get component_en => '项目名称（英文）';
	@override String get component_ar => '项目名称（阿拉伯文）';
	@override String get component_key => '项目键';
	@override String get order => '显示顺序';
	@override String get total => '结构总分';
	@override String get student_marks => '学生成绩';
	@override String get not_entered => '未录入';
	@override String get absent => '期末考试缺席';
	@override String get clear_absence => '清除缺席记录';
	@override String get save_marks => '保存成绩';
	@override String get submit => '提交学业审核';
	@override String get resubmit => '重新提交学业审核';
	@override String get submit_confirm => '要提交此课程在本学期的所有成绩吗？提交后，教师将无法编辑成绩。';
	@override String get cancel => '取消';
	@override String get confirm => '确认提交';
	@override String get incomplete => '未完成 — 必须录入每项成绩，或记录经授权的期末考试缺席。';
	@override String get ready => '完整';
	@override String get invalid => '无效';
	@override String get no_students => '此课程和学期没有已批准的学生修读记录。';
	@override String get student => '学生';
	@override String get marks_saved => '成绩已由服务器保存。';
	@override String get structure_saved => '评分结构已保存。';
	@override String get submitted_ok => '成绩已提交，教学编辑已锁定。';
	@override String get invalid_precision => '最多允许两位小数。';
	@override String get invalid_number => '请输入不小于零且不超过项目最高分的有效成绩。';
	@override String get server_error => '无法保存。请检查权限和值，然后重新加载。';
	@override String get reload => '重新加载';
	@override String get preview => '服务器预览';
	@override String get status => '验证状态';
	@override String get gpa_preview_notice => '这是教师草稿预览，不是已发布的学生成绩。';
	@override String get locked => '此评分上下文为只读。';
	@override String get no_context => '此课程和学期尚未配置成绩。';
	@override String get select_student => '选择学生';
	@override String get student_total => '数值总分';
	@override String get abs_status => '已记录期末考试缺席';
	@override String get future_student => '已发布的学生成绩将在后续 S2 阶段开放。';
	@override String get manage_structure => '编辑结构';
	@override String get enter_marks => '录入成绩';
	@override String get save => '保存';
	@override String get edit => '编辑';
	@override String get remove => '移除';
	@override String get not_classified => '此分数的等级判定需要后续 S2 决策。';
	@override String get batch_too_large => '每次最多保存 500 条已更改成绩。';
	@override String get manage_ta_access => '管理助教权限';
	@override String get no_assigned_tas => '此课程和学期没有已分配的助教。';
	@override String get ta_access_saved => '助教项目权限已更新。';
}

// Path: attendance.subjects
class _TranslationsAttendanceSubjectsZh extends TranslationsAttendanceSubjectsEn {
	_TranslationsAttendanceSubjectsZh._(TranslationsZh root) : this._root = root, super.internal(root);

	final TranslationsZh _root; // ignore: unused_field

	// Translations
	@override String get ai => '人工智能';
	@override String get machine_learning => '机器学习';
	@override String get calculus => '高级微积分';
	@override String get ethics => 'IT 道德';
}

// Path: professor.stats
class _TranslationsProfessorStatsZh extends TranslationsProfessorStatsEn {
	_TranslationsProfessorStatsZh._(TranslationsZh root) : this._root = root, super.internal(root);

	final TranslationsZh _root; // ignore: unused_field

	// Translations
	@override String get groups => '团体';
	@override String get students => '学生总数';
	@override String get tas => '助教';
	@override String get rating => '等级';
	@override String get shared_files => '共享文件';
	@override String get office_hours => '办公时间';
}

// Path: professor.quick_actions
class _TranslationsProfessorQuickActionsZh extends TranslationsProfessorQuickActionsEn {
	_TranslationsProfessorQuickActionsZh._(TranslationsZh root) : this._root = root, super.internal(root);

	final TranslationsZh _root; // ignore: unused_field

	// Translations
	@override String get urgent => '紧迫的';
	@override String get upload => '上传';
	@override String get message => '信息';
	@override String get action_clicked => '点击';
}

// Path: professor.profile
class _TranslationsProfessorProfileZh extends TranslationsProfessorProfileEn {
	_TranslationsProfessorProfileZh._(TranslationsZh root) : this._root = root, super.internal(root);

	final TranslationsZh _root; // ignore: unused_field

	// Translations
	@override String get urgent_announcements => '紧急公告';
	@override String get teaching_assistants => '助教';
	@override String get shared_resources => '共享资源';
	@override String get office_hours => '办公时间';
}

// Path: roles.categories
class _TranslationsRolesCategoriesZh extends TranslationsRolesCategoriesEn {
	_TranslationsRolesCategoriesZh._(TranslationsZh root) : this._root = root, super.internal(root);

	final TranslationsZh _root; // ignore: unused_field

	// Translations
	@override String get academic_leadership => '学术领导力';
	@override String get teaching_staff => '师资队伍';
	@override String get student_affairs => '学生事务';
	@override String get facilities_security => '设施与安全';
	@override String get student_roles => '学生角色';
	@override String get external_roles => '外部角色';
}

// Path: roles.names
class _TranslationsRolesNamesZh extends TranslationsRolesNamesEn {
	_TranslationsRolesNamesZh._(TranslationsZh root) : this._root = root, super.internal(root);

	final TranslationsZh _root; // ignore: unused_field

	// Translations
	@override String get dean => '院长';
	@override String get academic_coordinator => '学术协调员';
	@override String get rector => '校长/主席';
	@override String get department_head => '系主任';
	@override String get professor => '教授/讲师';
	@override String get lecturer => '讲师';
	@override String get teaching_assistant => '助教';
	@override String get registrar_officer => '登记官';
	@override String get academic_advisor => '学术顾问';
	@override String get freshman => '新生';
	@override String get dorm_supervisor => '宿舍主管';
	@override String get student => '学生';
	@override String get librarian => '图书管理员';
	@override String get class_representative => '班代表';
	@override String get parent => '家长/监护人';
	@override String get security_officer => '保安员';
	@override String get guest => '客人';
	@override String get alumni => '校友';
	@override String get recruiter => '招聘人员';
	@override String get regular_student => '普通学生';
	@override String get assistant_hod => '院系副主任';
}

// Path: roles.descriptions
class _TranslationsRolesDescriptionsZh extends TranslationsRolesDescriptionsEn {
	_TranslationsRolesDescriptionsZh._(TranslationsZh root) : this._root = root, super.internal(root);

	final TranslationsZh _root; // ignore: unused_field

	// Translations
	@override String get rector => '大学校长拥有全面的学术监督权';
	@override String get dean => '学院/学院院长';
	@override String get department_head => '学术部门负责人';
	@override String get academic_coordinator => '协调学术课程和日程安排';
	@override String get professor => '教授和管理课程的教员';
	@override String get lecturer => '在没有完全教授特权的情况下教授课程';
	@override String get teaching_assistant => '协助教授进行评分、实验室和教程';
	@override String get registrar_officer => '管理学生入学和注册';
	@override String get librarian => '管理图书馆资源和资料';
	@override String get regular_student => '拥有所有标准学术特权的正式学生';
	@override String get alumni => '访问权限有限的毕业生';
	@override String get class_representative => '代表班级的学生领袖';
	@override String get student => '一般学生角色';
	@override String get academic_advisor => '指导学生完成学业规划';
	@override String get security_officer => '校园安全和访问控制';
	@override String get parent => '可以查看链接的学生进度和成绩';
	@override String get freshman => '系统访问权限有限的一年级学生';
	@override String get dorm_supervisor => '管理学生宿舍运营';
	@override String get guest => '具有最小访问权限的临时访客';
	@override String get recruiter => '外部招聘机构';
	@override String get assistant_hod => '协助学术院系主任';
}

// Path: shared.tutorial_guides
class _TranslationsSharedTutorialGuidesZh extends TranslationsSharedTutorialGuidesEn {
	_TranslationsSharedTutorialGuidesZh._(TranslationsZh root) : this._root = root, super.internal(root);

	final TranslationsZh _root; // ignore: unused_field

	// Translations
	@override String get intro => '选择以下区域以阅读指南并打开它。可用区域取决于你的账户权限。';
	@override String get feed => '在动态中阅读帖子。打开帖子以查看评论。可用的发布操作取决于你的权限。';
	@override String get messages => '打开消息以查看对话。选择一个对话以阅读历史记录并发送文字消息。';
	@override String get courses => '打开课程并选择一门课程以进入其工作区。通过可用部分查看资料、课表和获准的课程活动。';
	@override String get university => '打开大学以查找学术、学籍、财务和目录服务。可用服务和操作取决于你的权限。';
	@override String get more => '打开个人资料 / 更多以查找账户、偏好设置和帮助。在外观中选择系统、浅色或深色，在语言中更改应用语言。';
}

// Path: messaging.presence
class _TranslationsMessagingPresenceZh extends TranslationsMessagingPresenceEn {
	_TranslationsMessagingPresenceZh._(TranslationsZh root) : this._root = root, super.internal(root);

	final TranslationsZh _root; // ignore: unused_field

	// Translations
	@override String get online => '在线';
	@override String get away => '离开';
	@override String get offline => '离线';
	@override String get dnd => '勿扰';
	@override String get invisible => '隐身';
	@override String get settings => '在线状态与隐私';
	@override String get show_online => '显示在线状态';
	@override String get show_last_seen => '显示最后在线时间';
	@override String get invisible_help => '其他用户无法查看你的活动和最后在线时间。';
	@override String get dnd_help => '消息和未读数量保持可用。非必要聊天提醒将静音。';
	@override String get duration => '时长';
	@override String minutes({required Object count}) => '${count} 分钟';
	@override String get schedule => '每日勿扰计划';
	@override String get start => '开始时间';
	@override String get end => '结束时间';
	@override String get timezone => '时区（IANA，例如 UTC）';
	@override String last_seen({required Object time}) => '最后在线：${time}';
	@override String get clear_schedule => '清除计划';
}

// Path: messaging.media
class _TranslationsMessagingMediaZh extends TranslationsMessagingMediaEn {
	_TranslationsMessagingMediaZh._(TranslationsZh root) : this._root = root, super.internal(root);

	final TranslationsZh _root; // ignore: unused_field

	// Translations
	@override String get text_on_image => '图片文字';
	@override String get draw_image => '在图片上绘画';
	@override String get crop_image => '裁剪图片';
	@override String get crop_horizontal => '水平裁剪';
	@override String get crop_vertical => '垂直裁剪';
	@override String get edit_image => '编辑图片';
	@override String get apply_edits => '应用编辑';
	@override String get undo_edit => '撤销编辑';
	@override String get redo_edit => '重做编辑';
	@override String get rotate_image => '顺时针旋转';
	@override String get mirror_image => '镜像图片';
	@override String get crop_square => '裁剪为正方形';
	@override String get photos_videos => '照片和视频';
	@override String get documents => '文档';
	@override String get audio => '音频';
	@override String get hold_to_record => '按住录制语音消息';
	@override String get recording => '正在录音';
	@override String get recording_locked => '录音已锁定';
	@override String get swipe_guidance => '向上滑动锁定 · 向左滑动取消';
	@override String get lock_recording => '锁定录音';
	@override String get attach => '添加媒体';
	@override String get images => '图片';
	@override String get videos => '视频';
	@override String get files => '文件和音频';
	@override String get record_voice => '语音消息';
	@override String get caption => '说明（可选）';
	@override String get preview => '附件预览';
	@override String get preparing => '正在准备…';
	@override String get limits => '最多10个文件，每个25 MB。浏览器上传中断后可能需要重新选择原始文件。';
	@override String get selection_error => '无法准备文件。请检查格式及25 MB大小限制，然后重试。';
	@override String size_label({required Object size}) => '${size} MB';
	@override String duration({required Object time}) => '${time} 秒';
	@override String get play => '播放';
	@override String get pause => '暂停';
	@override String get resume => '继续';
	@override String get stop => '停止';
	@override String get seek => '播放位置';
	@override String get discard => '丢弃';
	@override String get start_recording => '开始录音';
	@override String get microphone_error => '无法使用麦克风或录音功能。请检查权限后重试。';
	@override String uploading({required Object name}) => '正在上传 ${name}';
	@override String get processing => '正在验证媒体…';
	@override String get cancel_upload => '停止上传';
	@override String get reselect => '选择原始文件';
	@override String get missing_source => '请选择原始文件以继续，或移除此待处理项目。';
	@override String get download => '下载';
	@override String get share => '分享文件';
	@override String get export_notice => '这会将私人副本导出到HORUS之外，无法撤销对该副本的访问权限。';
	@override String get not_scanned => '已检查文件类型。尚未配置恶意软件扫描。';
	@override String get export_failed => '无法导出文件。请检查访问权限后重试。';
	@override String get document => '文档';
	@override String get camera => '相机';
	@override String get contact => '联系人';
	@override String get poll => '投票';
	@override String get event => '活动';
	@override String get new_sticker => '新贴纸';
	@override String get buffering => '正在缓冲视频…';
	@override String get buffered => '已缓冲的媒体';
	@override String get mute => '静音';
	@override String get unmute => '取消静音';
	@override String get fullscreen => '全屏';
	@override String get playback_timeout => '媒体未能就绪。请检查网络连接后重试。';
	@override String get playback_unsupported => '此设备没有适用于该媒体的兼容解码器。';
	@override String get playback_error => '无法解码或播放此媒体。请重试或选择受支持的视频格式。';
	@override String get permission_denied => '麦克风权限被拒绝。请允许 HORUS 使用麦克风后重试。';
	@override String get device_unavailable => '没有可用的麦克风。请连接输入设备后重试。';
	@override String get no_signal => '未采集到麦克风信号。请检查硬件静音和所选输入设备，然后重新录制。';
	@override String get recording_failed => '录制意外停止。请检查麦克风后重试。';
	@override String get format_unsupported => '当前运行环境无法录制所需的音频格式。';
	@override String get requesting_permission => '正在等待麦克风权限和录制就绪…';
	@override String get cancel_recording => '取消录制';
	@override String get attachment_unavailable => '此分享功能尚未连接。未发送任何内容。';
	@override String get camera_unavailable => '此处无法使用相机拍摄。请通过“照片和视频”选择现有媒体。';
}

// Path: messaging.workspace
class _TranslationsMessagingWorkspaceZh extends TranslationsMessagingWorkspaceEn {
	_TranslationsMessagingWorkspaceZh._(TranslationsZh root) : this._root = root, super.internal(root);

	final TranslationsZh _root; // ignore: unused_field

	// Translations
	@override String get favorites => '收藏';
	@override String get groups => '群组';
	@override String get communities => '社区';
	@override String get my_communities => '我的社区';
	@override String get calls => '通话';
	@override String get new_call => '新通话';
	@override String get group_call => '新群组通话';
	@override String get call_link => '发送通话链接';
	@override String get new_group => '创建群组';
	@override String get new_community => '创建社区';
	@override String get name => '名称';
	@override String get description => '描述';
	@override String get members => '成员';
	@override String get manage_members => '管理成员';
	@override String get manage_groups => '管理群组';
	@override String get preview => '本地预览 · 未发布';
	@override String get no_calls => '暂无通话记录';
	@override String get no_communities => '暂无社区';
	@override String get no_favorites => '会话收藏即将推出';
	@override String get create_poll => '创建投票';
	@override String get question => '问题';
	@override String get option => '答案选项';
	@override String get add_option => '添加选项';
	@override String get poll_validation => '请输入问题和至少两个不同的选项。';
	@override String get publish => '发布';
	@override String get vote => '投票';
	@override String get paused => '录音已暂停';
	@override String get resume => '继续录音';
	@override String get view_once => '查看一次';
	@override String get privacy_unavailable => '受保护的单次访问和过期功能尚不可用。此预览不会启用这些功能。';
	@override String get select_messages => '选择消息';
	@override String get mute => '静音通知';
	@override String get disappearing => '阅后即焚消息';
	@override String get clear_chat => '清空聊天';
	@override String get delete_chat => '删除聊天';
	@override String get confirm_unavailable => '此操作尚不可用。消息和成员关系不会更改。';
	@override String get stickers => '贴纸';
	@override String get gifs => '动图';
	@override String get selected => '已选消息';
	@override String get choose_people => '选择参与者';
	@override String get no_people => '暂无有权限的参与者';
	@override String get call_link_help => '准备通话链接。通话服务接入后即可生成链接。';
	@override String get calls_help => '通话服务尚未接入。不会生成通话记录或链接。';
	@override String get community_help => '集中管理群组。可在本地预览社区；发布功能即将推出。';
	@override String get name_required => '请输入名称。';
	@override String get group_admin => '群管理员';
	@override String get conversation_menu => '会话菜单';
	@override String get group_details => '群组详情';
	@override String get report_conversation => '举报会话';
	@override String get poll_open => '进行中的投票';
	@override String get poll_closed => '投票已关闭';
	@override String get poll_expired => '投票已过期';
	@override String get playback_speed => '播放速度';
	@override String more_media({required Object count}) => '更多附件：${count}';
	@override String selection_count({required Object count}) => '已选附件：${count}';
	@override String get call_incoming => '来电';
	@override String get call_outgoing => '去电';
	@override String get call_missed => '未接来电';
	@override String get off => '关闭';
	@override String get one_day => '24 小时';
	@override String get one_week => '7 天';
	@override String get one_month => '30 天';
	@override String get quarter => '90 天';
}

// Path: ui.welcome
class _TranslationsUiWelcomeZh extends TranslationsUiWelcomeEn {
	_TranslationsUiWelcomeZh._(TranslationsZh root) : this._root = root, super.internal(root);

	final TranslationsZh _root; // ignore: unused_field

	// Translations
	@override String get horus => 'HORUS';
	@override String get horus_university_egypt => '荷鲁斯大学 — 埃及';
	@override String get horus_university => '荷鲁斯大学';
}

// Path: ui.style
class _TranslationsUiStyleZh extends TranslationsUiStyleEn {
	_TranslationsUiStyleZh._(TranslationsZh root) : this._root = root, super.internal(root);

	final TranslationsZh _root; // ignore: unused_field

	// Translations
	@override String get applying_classic_style => '正在应用经典样式…';
	@override String get applying_glass_style => '正在应用玻璃样式…';
}

// Path: ui.language_switch
class _TranslationsUiLanguageSwitchZh extends TranslationsUiLanguageSwitchEn {
	_TranslationsUiLanguageSwitchZh._(TranslationsZh root) : this._root = root, super.internal(root);

	final TranslationsZh _root; // ignore: unused_field

	// Translations
	@override String get arabic => 'جاري التحويل للعربية...';
	@override String get german => 'Wechsel zu Deutsch...';
	@override String get chinese => '正在切换到中文...';
	@override String get english => 'Switching to English...';
}

// Path: ui.languages
class _TranslationsUiLanguagesZh extends TranslationsUiLanguagesEn {
	_TranslationsUiLanguagesZh._(TranslationsZh root) : this._root = root, super.internal(root);

	final TranslationsZh _root; // ignore: unused_field

	// Translations
	@override String get english => 'English';
	@override String get arabic => 'العربية';
	@override String get german => 'Deutsch';
	@override String get chinese => '中文';
}

// Path: ui.digital_id_card_back
class _TranslationsUiDigitalIdCardBackZh extends TranslationsUiDigitalIdCardBackEn {
	_TranslationsUiDigitalIdCardBackZh._(TranslationsZh root) : this._root = root, super.internal(root);

	final TranslationsZh _root; // ignore: unused_field

	// Translations
	@override String get encrypted_verification_system => '加密验证系统';
}

// Path: ui.schedule_builder
class _TranslationsUiScheduleBuilderZh extends TranslationsUiScheduleBuilderEn {
	_TranslationsUiScheduleBuilderZh._(TranslationsZh root) : this._root = root, super.internal(root);

	final TranslationsZh _root; // ignore: unused_field

	// Translations
	@override String get b1_b2_b3 => 'B1, B2, B3';
	@override String get schedule_builder_could_not_be_loaded => '无法加载教学课表编辑器。';
	@override String get priority_policy_is_unavailable => '优先注册规则不可用。';
	@override String get choose_an_available_time_slot => '请选择可用时段。';
	@override String get unable_to_verify_this_time_slot => '无法验证此时段。';
	@override String get the_schedule_item_could_not_be_saved => '无法保存课表项目。';
	@override String get the_schedule_item_could_not_be_removed => '无法删除课表项目。';
	@override String get choose_a_valid_opening_and_closing_time => '请选择有效的开放和截止时间。';
	@override String get registration_window_has_started => '此选课时段已经开始，无法使用此操作修改。';
	@override String get registration_window_prerequisite => '保存选课时段前，请选择有效学期并发布优先级。';
	@override String get registration_window_saved => '注册时段已保存。';
	@override String get the_registration_window_could_not_be_saved => '无法保存注册时段。';
	@override String get gpa_priority_policy_saved => '绩点优先规则已保存。';
	@override String get priority_policy_was_not_saved_check_gpa_and_offsets => '优先规则未保存。请检查绩点和时间偏移。';
	@override String get registration_priority_snapshot_published => '注册优先级快照已发布。';
	@override String get the_priority_snapshot_could_not_be_published => '无法发布优先级快照。';
	@override String get the_main_group_could_not_be_created => '无法创建主组。';
	@override String get timetable => '课表';
	@override String get registration_access => '选课开放时段';
	@override String get course => '课程';
	@override String get main_group => '主组';
	@override String get section_sub_section => '分班 / 子分班';
	@override String get all_sections_main_group_meeting => '所有分班 / 主组课程';
	@override String get day => '日期';
	@override String get activity => '活动';
	@override String get lab => '实验';
	@override String get tutorial => '辅导课';
	@override String get none => '无';
	@override String get building_campus => '楼宇 / 校区';
	@override String get room_hall_lab => '房间 / 教室 / 实验室';
	@override String get this_time_slot_is_available => '此时段可用';
	@override String get saving => '正在保存…';
	@override String get add_timetable_activity => '添加课表活动';
	@override String get published_timetable => '已发布课表';
	@override String get registration_window => '选课开放时段';
	@override String get college_wide_window => '全学院注册时段';
	@override String get window_for_your_assigned_course => '所分配课程的注册时段';
	@override String get department_window => '系注册时段';
	@override String get window_scope_course => '注册范围课程';
	@override String get applicable_scope => '适用范围';
	@override String get choose_opening_time => '选择开放时间';
	@override String get choose_closing_time => '选择截止时间';
	@override String get save_registration_window => '保存选课时段';
	@override String get college_gpa_priority_bands => '学院绩点优先分段';
	@override String get minimum_gpa => '最低绩点';
	@override String get opens_after_min => '延迟开放（分钟）';
	@override String get save_gpa_policy => '保存绩点规则';
	@override String get publish_semester_gpa_snapshot => '发布学期绩点快照';
	@override String get publish_once_at_the_approved_cutoff_before_opening_registration => '请在注册开放前的批准截止时间发布一次。快照在该时段内保持不变。';
	@override String get create_main_group => '创建主组';
	@override String get group_name => '组名';
	@override String get group_capacity => '组容量';
	@override String get sections_comma_separated => '分班（用逗号分隔）';
	@override String get section_seats_are_distributed_evenly_any_remainder_is_spread => '名额在各分班间平均分配，余数按顺序分配。';
	@override String get create_group => '创建组';
	@override String get all_group => '全组';
	@override String get available_time_slot => '可用时间段';
}

// Path: ui.course_file_actions
class _TranslationsUiCourseFileActionsZh extends TranslationsUiCourseFileActionsEn {
	_TranslationsUiCourseFileActionsZh._(TranslationsZh root) : this._root = root, super.internal(root);

	final TranslationsZh _root; // ignore: unused_field

	// Translations
	@override String get file_launcher_unavailable => '文件打开功能不可用。';
}

// Path: ui.registration
class _TranslationsUiRegistrationZh extends TranslationsUiRegistrationEn {
	_TranslationsUiRegistrationZh._(TranslationsZh root) : this._root = root, super.internal(root);

	final TranslationsZh _root; // ignore: unused_field

	// Translations
	@override String get registration_could_not_be_loaded_try_again => '无法加载注册信息，请重试。';
	@override String get refreshing_registration_details => '正在更新选课登记信息';
	@override String get registration_details_could_not_be_refreshed => '无法刷新注册详情。';
	@override String get awaiting_tuition_payment => '选课登记正在等待缴纳学费。';
	@override String get paid_registration_pending => '已收到付款，最终选课登记尚待完成。';
	@override String get tuition_payment_under_review => '学费付款正在审核中。';
	@override String get registration_hold_expired => '您的选课保留名额已过期。';
	@override String get registration_confirmed_and_locked => '注册已确认并锁定。';
	@override String get registration_could_not_be_completed_refresh_and_review_your => '无法完成注册，请刷新并检查所选课程。';
	@override String get registration_schedule_is_not_configured => '尚未配置注册时间表。';
	@override String get registration_closed => '注册已关闭';
	@override String get registration_open => '注册已开放';
	@override String get your_registration_is_confirmed_and_locked_for_this_semester => '您本学期的注册已确认并锁定。';
	@override String get choose_courses => '选择课程';
	@override String get one_group_for_all_selected_courses => '所有所选课程使用同一组';
	@override String get live_timetable_preview => '实时课表预览';
	@override String get select_courses_to_preview_the_timetable => '选择课程以预览课表。';
	@override String get no_published_timetable_is_available_for_this_combination_yet => '此组合尚无已发布课表。';
	@override String get published_timetable_conflict_registration_is_blocked_contact_academic_affairs => '已发布课表存在冲突，注册已被阻止，请联系教务处。';
	@override String get review_registration => '检查注册';
	@override String get confirmation_is_locked_until_the_server_authorized_priority_window => '在服务器授权的优先时段开放前，确认功能处于锁定状态。';
	@override String get review_before_confirming => '确认前检查';
	@override String get weekly_timetable => '周课表';
	@override String get back_to_edit => '返回编辑';
	@override String get confirming => '正在确认…';
	@override String get submit_registration => '提交选课登记';
	@override String get resolve_the_credit_capacity_or_timetable_requirement_before_confirmation => '确认前请解决学分、容量或课表要求。';
	@override String get your_gpa => '您的绩点';
	@override String get pending_publication => '等待发布';
	@override String get priority_tier => '优先级';
	@override String get opens => '开放';
	@override String get closes => '截止';
	@override String get class_activity => '课堂';
}

// Path: ui.about
class _TranslationsUiAboutZh extends TranslationsUiAboutEn {
	_TranslationsUiAboutZh._(TranslationsZh root) : this._root = root, super.internal(root);

	final TranslationsZh _root; // ignore: unused_field

	// Translations
	@override String get developed_and_led_by_axe_under_gt => '由 GT 旗下 Axe 开发和领导';
	@override String get flutter_dart => 'Flutter / Dart';
	@override String get supabase => 'Supabase';
	@override String get copyright_2026_gt_all_rights_reserved => '© 2026 GT。保留所有权利。';
	@override String get v1_0_0 => 'v1.0.0';
}

// Path: ui.horus_app
class _TranslationsUiHorusAppZh extends TranslationsUiHorusAppEn {
	_TranslationsUiHorusAppZh._(TranslationsZh root) : this._root = root, super.internal(root);

	final TranslationsZh _root; // ignore: unused_field

	// Translations
	@override String get horus => 'Horus';
}

// Path: ui.digital_id_theme_repository
class _TranslationsUiDigitalIdThemeRepositoryZh extends TranslationsUiDigitalIdThemeRepositoryEn {
	_TranslationsUiDigitalIdThemeRepositoryZh._(TranslationsZh root) : this._root = root, super.internal(root);

	final TranslationsZh _root; // ignore: unused_field

	// Translations
	@override String get applied_health_sciences => '应用健康科学';
	@override String get business_admin => '工商管理';
	@override String get dentistry => '牙医学';
	@override String get engineering => '工程学';
	@override String get fine_arts => '美术';
	@override String get human_medicine => '临床医学';
	@override String get languages_translation => '语言与翻译';
	@override String get pharmacy => '药学';
	@override String get physical_therapy => '物理治疗';
	@override String get medical_laboratories => '医学检验';
	@override String get radiology_imaging => '放射与影像';
	@override String get respiratory_care => '呼吸治疗';
	@override String get dental_prosthetics => '口腔修复';
	@override String get health_admin => '卫生管理';
	@override String get management => '管理';
	@override String get accounting_en => '会计（英语）';
	@override String get business_en => '工商管理（英语）';
	@override String get basic_dental_sciences => '口腔基础医学';
	@override String get clinical_sciences => '临床科学';
	@override String get oral_surgery => '口腔外科';
	@override String get orthodontics => '正畸学';
	@override String get periodontology => '牙周病学';
	@override String get endodontics => '牙髓病学';
	@override String get architecture => '建筑学';
	@override String get mechanical_eng => '机械工程';
	@override String get electrical_eng => '电气工程';
	@override String get ai_engineering => '人工智能工程';
	@override String get interior_design => '室内设计';
	@override String get furniture_design => '家具设计';
	@override String get graphic_arts => '平面艺术';
	@override String get animation => '动画';
	@override String get histology => '组织学';
	@override String get anatomy => '解剖学';
	@override String get physiology => '生理学';
	@override String get microbiology => '微生物学';
	@override String get forensic_medicine => '法医学';
	@override String get public_health => '公共卫生';
	@override String get english_program => '英语专业';
	@override String get german_program => '德语专业';
	@override String get chinese_program => '汉语专业';
	@override String get french_dept => '法语系';
	@override String get translation => '翻译';
	@override String get pharma_chemistry => '药物化学';
	@override String get pharmacology => '药理学';
	@override String get pharma_micro => '药学微生物学';
	@override String get pharma_tech => '制药技术';
	@override String get internal_medicine => '内科学';
	@override String get women_health => '妇女健康';
	@override String get surgery_derma => '外科 / 皮肤科';
	@override String get orthopedics => '骨科学';
	@override String get neurology => '神经病学';
	@override String get pediatrics => '儿科学';
	@override String get biomedical_computing => '生物医学计算';
	@override String get data_science => '数据科学';
	@override String get robotics => '机器人学';
}

// Path: ui.formats
class _TranslationsUiFormatsZh extends TranslationsUiFormatsEn {
	_TranslationsUiFormatsZh._(TranslationsZh root) : this._root = root, super.internal(root);

	final TranslationsZh _root; // ignore: unused_field

	// Translations
	@override String section_seats({required Object value1, required Object value2}) => '${value1}（${value2} 个名额）';
	@override String duration_minutes({required Object value}) => '${value} 分钟';
	@override String selected_time({required Object value1, required Object value2}) => '已选：${value1}–${value2}';
	@override String opens_at({required Object value}) => '开放：${value}';
	@override String closes_at({required Object value}) => '截止：${value}';
	@override String priority_tier({required Object value}) => '第 ${value} 级';
	@override String unavailable_time({required Object value1, required Object value2}) => '不可用 · ${value1}–${value2}';
	@override String out_of({required Object value}) => '满分 ${value}';
	@override String student_count({required Object value}) => '${value} 名学生';
	@override String staff_action({required Object value}) => '操作：${value}';
	@override String invoice_amount({required Object value}) => '${value} 埃镑';
	@override String student_identifier({required Object value}) => '编号：${value}';
	@override String file_size_bytes({required Object value}) => '${value} 字节';
	@override String file_size_kibibytes({required Object value}) => '${value} KiB';
	@override String balance_amount({required Object value}) => '${value} 埃镑';
	@override String registration_window_date_time({required Object date, required Object time}) => '${date} ${time}';
	@override String registration_opens_in({required Object value}) => '注册将在 ${value} 后开放';
	@override String priority_opens_in({required Object value}) => '优先注册将在 ${value} 后开放';
	@override String remaining_seats({required Object value}) => '剩余 ${value} 个名额';
	@override String selected_credits({required Object value1, required Object value2, required Object minimum}) => '已选学分：${value1} / ${value2}（最低 ${minimum}）';
	@override String semester_label({required Object value}) => '学期：${value}';
	@override String selected_group_section({required Object value1, required Object value2}) => '主组：${value1}  •  分班：${value2}';
	@override String allowed_credits({required Object minimum, required Object maximum, required Object selected}) => '允许学分：${minimum}–${maximum}  •  已选：${selected}';
	@override String capacity_remaining({required Object value1, required Object value2, required Object value3}) => '容量：${value1}/${value2}  •  剩余 ${value3} 个名额';
	@override String course_registration_summary({required Object value1, required Object value2, required Object value3, required Object value4, required Object value5}) => '${value1} — ${value2}（${value3} 学分）· ${value4}/${value5}';
	@override String credit_hours({required Object value}) => '${value} 学分';
	@override String prerequisite_required({required Object value1, required Object value2}) => '🔒 先修要求：${value1} — ${value2}';
	@override String professor_name({required Object value}) => '教师：${value}';
	@override String teaching_assistant_name({required Object value}) => '助教：${value}';
	@override String system_alert({required Object value}) => '系统警报：${value}';
}

// Path: ui.horus_top_bar
class _TranslationsUiHorusTopBarZh extends TranslationsUiHorusTopBarEn {
	_TranslationsUiHorusTopBarZh._(TranslationsZh root) : this._root = root, super.internal(root);

	final TranslationsZh _root; // ignore: unused_field

	// Translations
	@override String get h => 'H';
}

// Path: ui.privacy
class _TranslationsUiPrivacyZh extends TranslationsUiPrivacyEn {
	_TranslationsUiPrivacyZh._(TranslationsZh root) : this._root = root, super.internal(root);

	final TranslationsZh _root; // ignore: unused_field

	// Translations
	@override late final _TranslationsUiPrivacyCollectionZh collection = _TranslationsUiPrivacyCollectionZh._(_root);
	@override late final _TranslationsUiPrivacyUsageZh usage = _TranslationsUiPrivacyUsageZh._(_root);
	@override late final _TranslationsUiPrivacySecurityZh security = _TranslationsUiPrivacySecurityZh._(_root);
	@override late final _TranslationsUiPrivacySharingZh sharing = _TranslationsUiPrivacySharingZh._(_root);
	@override late final _TranslationsUiPrivacyRightsZh rights = _TranslationsUiPrivacyRightsZh._(_root);
	@override late final _TranslationsUiPrivacyContactZh contact = _TranslationsUiPrivacyContactZh._(_root);
	@override String get copyright => '© 2026 Horus University';
}

// Path: ui.route_recovery
class _TranslationsUiRouteRecoveryZh extends TranslationsUiRouteRecoveryEn {
	_TranslationsUiRouteRecoveryZh._(TranslationsZh root) : this._root = root, super.internal(root);

	final TranslationsZh _root; // ignore: unused_field

	// Translations
	@override String get message => '此链接需要从 Horus 内打开。';
	@override String get return_to_horus => '返回 Horus';
}

// Path: reference_copy.colleges
class _TranslationsReferenceCopyCollegesZh extends TranslationsReferenceCopyCollegesEn {
	_TranslationsReferenceCopyCollegesZh._(TranslationsZh root) : this._root = root, super.internal(root);

	final TranslationsZh _root; // ignore: unused_field

	// Translations
	@override late final _TranslationsReferenceCopyCollegesDentistryZh dentistry = _TranslationsReferenceCopyCollegesDentistryZh._(_root);
	@override late final _TranslationsReferenceCopyCollegesPharmacyZh pharmacy = _TranslationsReferenceCopyCollegesPharmacyZh._(_root);
	@override late final _TranslationsReferenceCopyCollegesEngineeringZh engineering = _TranslationsReferenceCopyCollegesEngineeringZh._(_root);
	@override late final _TranslationsReferenceCopyCollegesPtZh pt = _TranslationsReferenceCopyCollegesPtZh._(_root);
	@override late final _TranslationsReferenceCopyCollegesBusinessZh business = _TranslationsReferenceCopyCollegesBusinessZh._(_root);
	@override late final _TranslationsReferenceCopyCollegesArtsZh arts = _TranslationsReferenceCopyCollegesArtsZh._(_root);
	@override late final _TranslationsReferenceCopyCollegesMedicineZh medicine = _TranslationsReferenceCopyCollegesMedicineZh._(_root);
	@override late final _TranslationsReferenceCopyCollegesHealthZh health = _TranslationsReferenceCopyCollegesHealthZh._(_root);
	@override late final _TranslationsReferenceCopyCollegesAiZh ai = _TranslationsReferenceCopyCollegesAiZh._(_root);
	@override late final _TranslationsReferenceCopyCollegesLinguisticsZh linguistics = _TranslationsReferenceCopyCollegesLinguisticsZh._(_root);
	@override late final _TranslationsReferenceCopyCollegesNursingZh nursing = _TranslationsReferenceCopyCollegesNursingZh._(_root);
}

// Path: reference_copy.identity
class _TranslationsReferenceCopyIdentityZh extends TranslationsReferenceCopyIdentityEn {
	_TranslationsReferenceCopyIdentityZh._(TranslationsZh root) : this._root = root, super.internal(root);

	final TranslationsZh _root; // ignore: unused_field

	// Translations
	@override late final _TranslationsReferenceCopyIdentityAppliedHealthZh applied_health = _TranslationsReferenceCopyIdentityAppliedHealthZh._(_root);
	@override late final _TranslationsReferenceCopyIdentityMedicalLaboratoriesTechnologyZh medical_laboratories_technology = _TranslationsReferenceCopyIdentityMedicalLaboratoriesTechnologyZh._(_root);
	@override late final _TranslationsReferenceCopyIdentityRadiologyAndImagingTechnologyZh radiology_and_imaging_technology = _TranslationsReferenceCopyIdentityRadiologyAndImagingTechnologyZh._(_root);
	@override late final _TranslationsReferenceCopyIdentityRespiratoryCareTechnologyZh respiratory_care_technology = _TranslationsReferenceCopyIdentityRespiratoryCareTechnologyZh._(_root);
	@override late final _TranslationsReferenceCopyIdentityDentalProstheticsTechnologyZh dental_prosthetics_technology = _TranslationsReferenceCopyIdentityDentalProstheticsTechnologyZh._(_root);
	@override late final _TranslationsReferenceCopyIdentityHealthAdministrationAndInformaticsTechnologyZh health_administration_and_informatics_technology = _TranslationsReferenceCopyIdentityHealthAdministrationAndInformaticsTechnologyZh._(_root);
	@override late final _TranslationsReferenceCopyIdentityBusinessZh business = _TranslationsReferenceCopyIdentityBusinessZh._(_root);
	@override late final _TranslationsReferenceCopyIdentityAccountingZh accounting = _TranslationsReferenceCopyIdentityAccountingZh._(_root);
	@override late final _TranslationsReferenceCopyIdentityBusinessManagementZh business_management = _TranslationsReferenceCopyIdentityBusinessManagementZh._(_root);
	@override late final _TranslationsReferenceCopyIdentityEconomicsZh economics = _TranslationsReferenceCopyIdentityEconomicsZh._(_root);
	@override late final _TranslationsReferenceCopyIdentityMarketingZh marketing = _TranslationsReferenceCopyIdentityMarketingZh._(_root);
	@override late final _TranslationsReferenceCopyIdentityAccountingEnglishZh accounting_english = _TranslationsReferenceCopyIdentityAccountingEnglishZh._(_root);
	@override late final _TranslationsReferenceCopyIdentityBusinessEnglishZh business_english = _TranslationsReferenceCopyIdentityBusinessEnglishZh._(_root);
	@override late final _TranslationsReferenceCopyIdentityDentistryZh dentistry = _TranslationsReferenceCopyIdentityDentistryZh._(_root);
	@override late final _TranslationsReferenceCopyIdentityBasicDentalSciencesZh basic_dental_sciences = _TranslationsReferenceCopyIdentityBasicDentalSciencesZh._(_root);
	@override late final _TranslationsReferenceCopyIdentityBasicMedicalClinicalSciencesZh basic_medical_clinical_sciences = _TranslationsReferenceCopyIdentityBasicMedicalClinicalSciencesZh._(_root);
	@override late final _TranslationsReferenceCopyIdentityOralMaxillofacialSurgeryZh oral_maxillofacial_surgery = _TranslationsReferenceCopyIdentityOralMaxillofacialSurgeryZh._(_root);
	@override late final _TranslationsReferenceCopyIdentityOrthodonticsPediatricDentistryZh orthodontics_pediatric_dentistry = _TranslationsReferenceCopyIdentityOrthodonticsPediatricDentistryZh._(_root);
	@override late final _TranslationsReferenceCopyIdentityPeriodontologyOralMedicineZh periodontology_oral_medicine = _TranslationsReferenceCopyIdentityPeriodontologyOralMedicineZh._(_root);
	@override late final _TranslationsReferenceCopyIdentityProsthodonticsZh prosthodontics = _TranslationsReferenceCopyIdentityProsthodonticsZh._(_root);
	@override late final _TranslationsReferenceCopyIdentityConservativeEndodonticsZh conservative_endodontics = _TranslationsReferenceCopyIdentityConservativeEndodonticsZh._(_root);
	@override late final _TranslationsReferenceCopyIdentityEngineeringZh engineering = _TranslationsReferenceCopyIdentityEngineeringZh._(_root);
	@override late final _TranslationsReferenceCopyIdentityArchitecturalEngineeringZh architectural_engineering = _TranslationsReferenceCopyIdentityArchitecturalEngineeringZh._(_root);
	@override late final _TranslationsReferenceCopyIdentityBasicSciencesEngZh basic_sciences_eng = _TranslationsReferenceCopyIdentityBasicSciencesEngZh._(_root);
	@override late final _TranslationsReferenceCopyIdentityCivilEngineeringZh civil_engineering = _TranslationsReferenceCopyIdentityCivilEngineeringZh._(_root);
	@override late final _TranslationsReferenceCopyIdentityMechanicalEngineeringZh mechanical_engineering = _TranslationsReferenceCopyIdentityMechanicalEngineeringZh._(_root);
	@override late final _TranslationsReferenceCopyIdentityElectricalEngineeringZh electrical_engineering = _TranslationsReferenceCopyIdentityElectricalEngineeringZh._(_root);
	@override late final _TranslationsReferenceCopyIdentityArtificialIntelligenceEngineeringZh artificial_intelligence_engineering = _TranslationsReferenceCopyIdentityArtificialIntelligenceEngineeringZh._(_root);
	@override late final _TranslationsReferenceCopyIdentityFineArtsZh fine_arts = _TranslationsReferenceCopyIdentityFineArtsZh._(_root);
	@override late final _TranslationsReferenceCopyIdentityInteriorDesignArchitectureZh interior_design_architecture = _TranslationsReferenceCopyIdentityInteriorDesignArchitectureZh._(_root);
	@override late final _TranslationsReferenceCopyIdentityFurnitureDesignProductionZh furniture_design_production = _TranslationsReferenceCopyIdentityFurnitureDesignProductionZh._(_root);
	@override late final _TranslationsReferenceCopyIdentityGraphicDigitalArtsZh graphic_digital_arts = _TranslationsReferenceCopyIdentityGraphicDigitalArtsZh._(_root);
	@override late final _TranslationsReferenceCopyIdentityAnimationMultimediaZh animation_multimedia = _TranslationsReferenceCopyIdentityAnimationMultimediaZh._(_root);
	@override late final _TranslationsReferenceCopyIdentityMedicineZh medicine = _TranslationsReferenceCopyIdentityMedicineZh._(_root);
	@override late final _TranslationsReferenceCopyIdentityMedicalEducationZh medical_education = _TranslationsReferenceCopyIdentityMedicalEducationZh._(_root);
	@override late final _TranslationsReferenceCopyIdentityHistologyCellBiologyZh histology_cell_biology = _TranslationsReferenceCopyIdentityHistologyCellBiologyZh._(_root);
	@override late final _TranslationsReferenceCopyIdentityHumanAnatomyEmbryologyZh human_anatomy_embryology = _TranslationsReferenceCopyIdentityHumanAnatomyEmbryologyZh._(_root);
	@override late final _TranslationsReferenceCopyIdentityMedicalPhysiologyZh medical_physiology = _TranslationsReferenceCopyIdentityMedicalPhysiologyZh._(_root);
	@override late final _TranslationsReferenceCopyIdentityMedicalMicrobiologyImmunologyZh medical_microbiology_immunology = _TranslationsReferenceCopyIdentityMedicalMicrobiologyImmunologyZh._(_root);
	@override late final _TranslationsReferenceCopyIdentityForensicMedicineToxicologyZh forensic_medicine_toxicology = _TranslationsReferenceCopyIdentityForensicMedicineToxicologyZh._(_root);
	@override late final _TranslationsReferenceCopyIdentityCommunityMedicinePublicHealthZh community_medicine_public_health = _TranslationsReferenceCopyIdentityCommunityMedicinePublicHealthZh._(_root);
	@override late final _TranslationsReferenceCopyIdentityBiochemistryZh biochemistry = _TranslationsReferenceCopyIdentityBiochemistryZh._(_root);
	@override late final _TranslationsReferenceCopyIdentityPathologyZh pathology = _TranslationsReferenceCopyIdentityPathologyZh._(_root);
	@override late final _TranslationsReferenceCopyIdentityLinguisticsZh linguistics = _TranslationsReferenceCopyIdentityLinguisticsZh._(_root);
	@override late final _TranslationsReferenceCopyIdentityEnglishProgramZh english_program = _TranslationsReferenceCopyIdentityEnglishProgramZh._(_root);
	@override late final _TranslationsReferenceCopyIdentityGermanProgramZh german_program = _TranslationsReferenceCopyIdentityGermanProgramZh._(_root);
	@override late final _TranslationsReferenceCopyIdentityChineseProgramZh chinese_program = _TranslationsReferenceCopyIdentityChineseProgramZh._(_root);
	@override late final _TranslationsReferenceCopyIdentityFrenchDepartmentZh french_department = _TranslationsReferenceCopyIdentityFrenchDepartmentZh._(_root);
	@override late final _TranslationsReferenceCopyIdentityTranslationDepartmentZh translation_department = _TranslationsReferenceCopyIdentityTranslationDepartmentZh._(_root);
	@override late final _TranslationsReferenceCopyIdentityPharmacyZh pharmacy = _TranslationsReferenceCopyIdentityPharmacyZh._(_root);
	@override late final _TranslationsReferenceCopyIdentityClinicalPharmacyZh clinical_pharmacy = _TranslationsReferenceCopyIdentityClinicalPharmacyZh._(_root);
	@override late final _TranslationsReferenceCopyIdentityPharmaceuticalChemistryZh pharmaceutical_chemistry = _TranslationsReferenceCopyIdentityPharmaceuticalChemistryZh._(_root);
	@override late final _TranslationsReferenceCopyIdentityPharmacologyBiochemistryZh pharmacology_biochemistry = _TranslationsReferenceCopyIdentityPharmacologyBiochemistryZh._(_root);
	@override late final _TranslationsReferenceCopyIdentityPharmacognosyZh pharmacognosy = _TranslationsReferenceCopyIdentityPharmacognosyZh._(_root);
	@override late final _TranslationsReferenceCopyIdentityPharmMicrobiologyImmunologyZh pharm_microbiology_immunology = _TranslationsReferenceCopyIdentityPharmMicrobiologyImmunologyZh._(_root);
	@override late final _TranslationsReferenceCopyIdentityPharmaceuticalTechnologyZh pharmaceutical_technology = _TranslationsReferenceCopyIdentityPharmaceuticalTechnologyZh._(_root);
	@override late final _TranslationsReferenceCopyIdentityPharmacyPracticeZh pharmacy_practice = _TranslationsReferenceCopyIdentityPharmacyPracticeZh._(_root);
	@override late final _TranslationsReferenceCopyIdentityPhysicalTherapyZh physical_therapy = _TranslationsReferenceCopyIdentityPhysicalTherapyZh._(_root);
	@override late final _TranslationsReferenceCopyIdentityPtBasicSciencesZh pt_basic_sciences = _TranslationsReferenceCopyIdentityPtBasicSciencesZh._(_root);
	@override late final _TranslationsReferenceCopyIdentityBiomechanicsZh biomechanics = _TranslationsReferenceCopyIdentityBiomechanicsZh._(_root);
	@override late final _TranslationsReferenceCopyIdentityPtInternalMedicineZh pt_internal_medicine = _TranslationsReferenceCopyIdentityPtInternalMedicineZh._(_root);
	@override late final _TranslationsReferenceCopyIdentityPtWomensHealthZh pt_womens_health = _TranslationsReferenceCopyIdentityPtWomensHealthZh._(_root);
	@override late final _TranslationsReferenceCopyIdentityPtSurgeryDermatologyZh pt_surgery_dermatology = _TranslationsReferenceCopyIdentityPtSurgeryDermatologyZh._(_root);
	@override late final _TranslationsReferenceCopyIdentityPtOrthopedicsZh pt_orthopedics = _TranslationsReferenceCopyIdentityPtOrthopedicsZh._(_root);
	@override late final _TranslationsReferenceCopyIdentityPtNeurologyZh pt_neurology = _TranslationsReferenceCopyIdentityPtNeurologyZh._(_root);
	@override late final _TranslationsReferenceCopyIdentityPtPediatricsZh pt_pediatrics = _TranslationsReferenceCopyIdentityPtPediatricsZh._(_root);
	@override late final _TranslationsReferenceCopyIdentityAiZh ai = _TranslationsReferenceCopyIdentityAiZh._(_root);
	@override late final _TranslationsReferenceCopyIdentityAiBiomedicalComputingZh ai_biomedical_computing = _TranslationsReferenceCopyIdentityAiBiomedicalComputingZh._(_root);
	@override late final _TranslationsReferenceCopyIdentityAiCybersecurityZh ai_cybersecurity = _TranslationsReferenceCopyIdentityAiCybersecurityZh._(_root);
	@override late final _TranslationsReferenceCopyIdentityAiDataScienceZh ai_data_science = _TranslationsReferenceCopyIdentityAiDataScienceZh._(_root);
	@override late final _TranslationsReferenceCopyIdentityAiRoboticsZh ai_robotics = _TranslationsReferenceCopyIdentityAiRoboticsZh._(_root);
	@override late final _TranslationsReferenceCopyIdentityAiSmartSystemsZh ai_smart_systems = _TranslationsReferenceCopyIdentityAiSmartSystemsZh._(_root);
}

// Path: academic_catalog.notes
class _TranslationsAcademicCatalogNotesZh extends TranslationsAcademicCatalogNotesEn {
	_TranslationsAcademicCatalogNotesZh._(TranslationsZh root) : this._root = root, super.internal(root);

	final TranslationsZh _root; // ignore: unused_field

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
class _TranslationsOnboardingStyleClassicZh extends TranslationsOnboardingStyleClassicEn {
	_TranslationsOnboardingStyleClassicZh._(TranslationsZh root) : this._root = root, super.internal(root);

	final TranslationsZh _root; // ignore: unused_field

	// Translations
	@override String get title => '经典';
	@override String get desc => '干净、简单且熟悉的 Material 设计';
}

// Path: onboarding.style.glass
class _TranslationsOnboardingStyleGlassZh extends TranslationsOnboardingStyleGlassEn {
	_TranslationsOnboardingStyleGlassZh._(TranslationsZh root) : this._root = root, super.internal(root);

	final TranslationsZh _root; // ignore: unused_field

	// Translations
	@override String get title => '玻璃';
	@override String get desc => '现代、半透明且充满活力的美学';
}

// Path: transcript.course.status
class _TranslationsTranscriptCourseStatusZh extends TranslationsTranscriptCourseStatusEn {
	_TranslationsTranscriptCourseStatusZh._(TranslationsZh root) : this._root = root, super.internal(root);

	final TranslationsZh _root; // ignore: unused_field

	// Translations
	@override String get completed => '已完成';
	@override String get transferred => '转学分';
}

// Path: ui.privacy.collection
class _TranslationsUiPrivacyCollectionZh extends TranslationsUiPrivacyCollectionEn {
	_TranslationsUiPrivacyCollectionZh._(TranslationsZh root) : this._root = root, super.internal(root);

	final TranslationsZh _root; // ignore: unused_field

	// Translations
	@override String get title => 'Information We Collect';
	@override String get content => 'We collect personal information including your name, email address, student/staff ID, phone number, and academic records. This data is necessary to provide university services through the Horus application.';
}

// Path: ui.privacy.usage
class _TranslationsUiPrivacyUsageZh extends TranslationsUiPrivacyUsageEn {
	_TranslationsUiPrivacyUsageZh._(TranslationsZh root) : this._root = root, super.internal(root);

	final TranslationsZh _root; // ignore: unused_field

	// Translations
	@override String get title => 'How We Use Your Data';
	@override String get content => 'Your information is used to: manage your academic records, facilitate course registration and enrollment, process financial transactions, send notifications about academic events, and provide access to university resources.';
}

// Path: ui.privacy.security
class _TranslationsUiPrivacySecurityZh extends TranslationsUiPrivacySecurityEn {
	_TranslationsUiPrivacySecurityZh._(TranslationsZh root) : this._root = root, super.internal(root);

	final TranslationsZh _root; // ignore: unused_field

	// Translations
	@override String get title => 'Data Security';
	@override String get content => 'We implement industry-standard security measures including encryption, secure authentication via Supabase, and row-level security on all database tables. Your data is stored securely and access is restricted based on your role.';
}

// Path: ui.privacy.sharing
class _TranslationsUiPrivacySharingZh extends TranslationsUiPrivacySharingEn {
	_TranslationsUiPrivacySharingZh._(TranslationsZh root) : this._root = root, super.internal(root);

	final TranslationsZh _root; // ignore: unused_field

	// Translations
	@override String get title => 'Data Sharing';
	@override String get content => 'We do not sell or share your personal information with third parties. Your data may be shared with authorized university personnel (faculty, administration) only as necessary to provide academic services.';
}

// Path: ui.privacy.rights
class _TranslationsUiPrivacyRightsZh extends TranslationsUiPrivacyRightsEn {
	_TranslationsUiPrivacyRightsZh._(TranslationsZh root) : this._root = root, super.internal(root);

	final TranslationsZh _root; // ignore: unused_field

	// Translations
	@override String get title => 'Your Rights';
	@override String get content => 'You have the right to: view your personal data, request corrections, export your data, and request deletion of your account. Contact the university administration for any data-related requests.';
}

// Path: ui.privacy.contact
class _TranslationsUiPrivacyContactZh extends TranslationsUiPrivacyContactEn {
	_TranslationsUiPrivacyContactZh._(TranslationsZh root) : this._root = root, super.internal(root);

	final TranslationsZh _root; // ignore: unused_field

	// Translations
	@override String get title => 'Contact Us';
	@override String get content => 'For privacy-related inquiries, contact us at: privacy@horus.edu.eg\nHorus University\nEl-Horreya, Cairo, Egypt';
}

// Path: reference_copy.colleges.dentistry
class _TranslationsReferenceCopyCollegesDentistryZh extends TranslationsReferenceCopyCollegesDentistryEn {
	_TranslationsReferenceCopyCollegesDentistryZh._(TranslationsZh root) : this._root = root, super.internal(root);

	final TranslationsZh _root; // ignore: unused_field

	// Translations
	@override String get name_en => 'Faculty of Oral and Dental Medicine';
	@override String get name_ar => 'كلية طب الفم والأسنان';
	@override late final _TranslationsReferenceCopyCollegesDentistryAboutZh about = _TranslationsReferenceCopyCollegesDentistryAboutZh._(_root);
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
class _TranslationsReferenceCopyCollegesPharmacyZh extends TranslationsReferenceCopyCollegesPharmacyEn {
	_TranslationsReferenceCopyCollegesPharmacyZh._(TranslationsZh root) : this._root = root, super.internal(root);

	final TranslationsZh _root; // ignore: unused_field

	// Translations
	@override String get name_en => 'Faculty of Pharmacy';
	@override String get name_ar => 'كلية الصيدلة';
	@override late final _TranslationsReferenceCopyCollegesPharmacyAboutZh about = _TranslationsReferenceCopyCollegesPharmacyAboutZh._(_root);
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
class _TranslationsReferenceCopyCollegesEngineeringZh extends TranslationsReferenceCopyCollegesEngineeringEn {
	_TranslationsReferenceCopyCollegesEngineeringZh._(TranslationsZh root) : this._root = root, super.internal(root);

	final TranslationsZh _root; // ignore: unused_field

	// Translations
	@override String get name_en => 'Faculty of Engineering';
	@override String get name_ar => 'كلية الهندسة';
	@override late final _TranslationsReferenceCopyCollegesEngineeringAboutZh about = _TranslationsReferenceCopyCollegesEngineeringAboutZh._(_root);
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
class _TranslationsReferenceCopyCollegesPtZh extends TranslationsReferenceCopyCollegesPtEn {
	_TranslationsReferenceCopyCollegesPtZh._(TranslationsZh root) : this._root = root, super.internal(root);

	final TranslationsZh _root; // ignore: unused_field

	// Translations
	@override String get name_en => 'Faculty of Physical Therapy';
	@override String get name_ar => 'كلية العلاج الطبيعي';
	@override late final _TranslationsReferenceCopyCollegesPtAboutZh about = _TranslationsReferenceCopyCollegesPtAboutZh._(_root);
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
class _TranslationsReferenceCopyCollegesBusinessZh extends TranslationsReferenceCopyCollegesBusinessEn {
	_TranslationsReferenceCopyCollegesBusinessZh._(TranslationsZh root) : this._root = root, super.internal(root);

	final TranslationsZh _root; // ignore: unused_field

	// Translations
	@override String get name_en => 'Faculty of Business Administration';
	@override String get name_ar => 'كلية إدارة الأعمال';
	@override late final _TranslationsReferenceCopyCollegesBusinessAboutZh about = _TranslationsReferenceCopyCollegesBusinessAboutZh._(_root);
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
class _TranslationsReferenceCopyCollegesArtsZh extends TranslationsReferenceCopyCollegesArtsEn {
	_TranslationsReferenceCopyCollegesArtsZh._(TranslationsZh root) : this._root = root, super.internal(root);

	final TranslationsZh _root; // ignore: unused_field

	// Translations
	@override String get name_en => 'Faculty of Fine Arts and Design';
	@override String get name_ar => 'كلية الفنون الجميلة والتصميم';
	@override late final _TranslationsReferenceCopyCollegesArtsAboutZh about = _TranslationsReferenceCopyCollegesArtsAboutZh._(_root);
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
class _TranslationsReferenceCopyCollegesMedicineZh extends TranslationsReferenceCopyCollegesMedicineEn {
	_TranslationsReferenceCopyCollegesMedicineZh._(TranslationsZh root) : this._root = root, super.internal(root);

	final TranslationsZh _root; // ignore: unused_field

	// Translations
	@override String get name_en => 'Faculty of Medicine';
	@override String get name_ar => 'كلية الطب البشري';
	@override late final _TranslationsReferenceCopyCollegesMedicineAboutZh about = _TranslationsReferenceCopyCollegesMedicineAboutZh._(_root);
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
class _TranslationsReferenceCopyCollegesHealthZh extends TranslationsReferenceCopyCollegesHealthEn {
	_TranslationsReferenceCopyCollegesHealthZh._(TranslationsZh root) : this._root = root, super.internal(root);

	final TranslationsZh _root; // ignore: unused_field

	// Translations
	@override String get name_en => 'Faculty of Applied Health Sciences Technology';
	@override String get name_ar => 'كلية تكنولوجيا العلوم الصحية التطبيقية';
	@override late final _TranslationsReferenceCopyCollegesHealthAboutZh about = _TranslationsReferenceCopyCollegesHealthAboutZh._(_root);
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
class _TranslationsReferenceCopyCollegesAiZh extends TranslationsReferenceCopyCollegesAiEn {
	_TranslationsReferenceCopyCollegesAiZh._(TranslationsZh root) : this._root = root, super.internal(root);

	final TranslationsZh _root; // ignore: unused_field

	// Translations
	@override String get name_en => 'Faculty of Artificial Intelligence and Informatics';
	@override String get name_ar => 'كلية الذكاء الاصطناعي والمعلوماتية';
	@override late final _TranslationsReferenceCopyCollegesAiAboutZh about = _TranslationsReferenceCopyCollegesAiAboutZh._(_root);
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
class _TranslationsReferenceCopyCollegesLinguisticsZh extends TranslationsReferenceCopyCollegesLinguisticsEn {
	_TranslationsReferenceCopyCollegesLinguisticsZh._(TranslationsZh root) : this._root = root, super.internal(root);

	final TranslationsZh _root; // ignore: unused_field

	// Translations
	@override String get name_en => 'Faculty of Al-Alsun and Translation';
	@override String get name_ar => 'كلية الألسن والترجمة';
	@override late final _TranslationsReferenceCopyCollegesLinguisticsAboutZh about = _TranslationsReferenceCopyCollegesLinguisticsAboutZh._(_root);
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
class _TranslationsReferenceCopyCollegesNursingZh extends TranslationsReferenceCopyCollegesNursingEn {
	_TranslationsReferenceCopyCollegesNursingZh._(TranslationsZh root) : this._root = root, super.internal(root);

	final TranslationsZh _root; // ignore: unused_field

	// Translations
	@override String get name_en => 'Faculty of Nursing';
	@override String get name_ar => 'كلية التمريض';
}

// Path: reference_copy.identity.applied_health
class _TranslationsReferenceCopyIdentityAppliedHealthZh extends TranslationsReferenceCopyIdentityAppliedHealthEn {
	_TranslationsReferenceCopyIdentityAppliedHealthZh._(TranslationsZh root) : this._root = root, super.internal(root);

	final TranslationsZh _root; // ignore: unused_field

	// Translations
	@override String get name_en => 'Applied Health';
	@override String get name_ar => 'العلوم الصحية التطبيقية';
}

// Path: reference_copy.identity.medical_laboratories_technology
class _TranslationsReferenceCopyIdentityMedicalLaboratoriesTechnologyZh extends TranslationsReferenceCopyIdentityMedicalLaboratoriesTechnologyEn {
	_TranslationsReferenceCopyIdentityMedicalLaboratoriesTechnologyZh._(TranslationsZh root) : this._root = root, super.internal(root);

	final TranslationsZh _root; // ignore: unused_field

	// Translations
	@override String get name_en => 'Medical Labs';
	@override String get name_ar => 'تكنولوجيا المختبرات الطبية';
}

// Path: reference_copy.identity.radiology_and_imaging_technology
class _TranslationsReferenceCopyIdentityRadiologyAndImagingTechnologyZh extends TranslationsReferenceCopyIdentityRadiologyAndImagingTechnologyEn {
	_TranslationsReferenceCopyIdentityRadiologyAndImagingTechnologyZh._(TranslationsZh root) : this._root = root, super.internal(root);

	final TranslationsZh _root; // ignore: unused_field

	// Translations
	@override String get name_en => 'Radiology';
	@override String get name_ar => 'تكنولوجيا الأشعة والتصوير الطبي';
}

// Path: reference_copy.identity.respiratory_care_technology
class _TranslationsReferenceCopyIdentityRespiratoryCareTechnologyZh extends TranslationsReferenceCopyIdentityRespiratoryCareTechnologyEn {
	_TranslationsReferenceCopyIdentityRespiratoryCareTechnologyZh._(TranslationsZh root) : this._root = root, super.internal(root);

	final TranslationsZh _root; // ignore: unused_field

	// Translations
	@override String get name_en => 'Respiratory Care';
	@override String get name_ar => 'تكنولوجيا الرعاية التنفسية';
}

// Path: reference_copy.identity.dental_prosthetics_technology
class _TranslationsReferenceCopyIdentityDentalProstheticsTechnologyZh extends TranslationsReferenceCopyIdentityDentalProstheticsTechnologyEn {
	_TranslationsReferenceCopyIdentityDentalProstheticsTechnologyZh._(TranslationsZh root) : this._root = root, super.internal(root);

	final TranslationsZh _root; // ignore: unused_field

	// Translations
	@override String get name_en => 'Dental Prosthetics';
	@override String get name_ar => 'تكنولوجيا الاستعاضة الصناعية للأسنان';
}

// Path: reference_copy.identity.health_administration_and_informatics_technology
class _TranslationsReferenceCopyIdentityHealthAdministrationAndInformaticsTechnologyZh extends TranslationsReferenceCopyIdentityHealthAdministrationAndInformaticsTechnologyEn {
	_TranslationsReferenceCopyIdentityHealthAdministrationAndInformaticsTechnologyZh._(TranslationsZh root) : this._root = root, super.internal(root);

	final TranslationsZh _root; // ignore: unused_field

	// Translations
	@override String get name_en => 'Health Admin';
	@override String get name_ar => 'تكنولوجيا الإدارة الصحية والمعلوماتية';
}

// Path: reference_copy.identity.business
class _TranslationsReferenceCopyIdentityBusinessZh extends TranslationsReferenceCopyIdentityBusinessEn {
	_TranslationsReferenceCopyIdentityBusinessZh._(TranslationsZh root) : this._root = root, super.internal(root);

	final TranslationsZh _root; // ignore: unused_field

	// Translations
	@override String get name_en => 'Business';
	@override String get name_ar => 'إدارة الأعمال';
}

// Path: reference_copy.identity.accounting
class _TranslationsReferenceCopyIdentityAccountingZh extends TranslationsReferenceCopyIdentityAccountingEn {
	_TranslationsReferenceCopyIdentityAccountingZh._(TranslationsZh root) : this._root = root, super.internal(root);

	final TranslationsZh _root; // ignore: unused_field

	// Translations
	@override String get name_en => 'Accounting';
	@override String get name_ar => 'المحاسبة';
}

// Path: reference_copy.identity.business_management
class _TranslationsReferenceCopyIdentityBusinessManagementZh extends TranslationsReferenceCopyIdentityBusinessManagementEn {
	_TranslationsReferenceCopyIdentityBusinessManagementZh._(TranslationsZh root) : this._root = root, super.internal(root);

	final TranslationsZh _root; // ignore: unused_field

	// Translations
	@override String get name_en => 'Management';
	@override String get name_ar => 'إدارة الأعمال';
}

// Path: reference_copy.identity.economics
class _TranslationsReferenceCopyIdentityEconomicsZh extends TranslationsReferenceCopyIdentityEconomicsEn {
	_TranslationsReferenceCopyIdentityEconomicsZh._(TranslationsZh root) : this._root = root, super.internal(root);

	final TranslationsZh _root; // ignore: unused_field

	// Translations
	@override String get name_en => 'Economics';
	@override String get name_ar => 'الاقتصاد';
}

// Path: reference_copy.identity.marketing
class _TranslationsReferenceCopyIdentityMarketingZh extends TranslationsReferenceCopyIdentityMarketingEn {
	_TranslationsReferenceCopyIdentityMarketingZh._(TranslationsZh root) : this._root = root, super.internal(root);

	final TranslationsZh _root; // ignore: unused_field

	// Translations
	@override String get name_en => 'Marketing';
	@override String get name_ar => 'التسويق';
}

// Path: reference_copy.identity.accounting_english
class _TranslationsReferenceCopyIdentityAccountingEnglishZh extends TranslationsReferenceCopyIdentityAccountingEnglishEn {
	_TranslationsReferenceCopyIdentityAccountingEnglishZh._(TranslationsZh root) : this._root = root, super.internal(root);

	final TranslationsZh _root; // ignore: unused_field

	// Translations
	@override String get name_en => 'Accounting (EN)';
	@override String get name_ar => 'برنامج المحاسبة (الإنجليزية)';
}

// Path: reference_copy.identity.business_english
class _TranslationsReferenceCopyIdentityBusinessEnglishZh extends TranslationsReferenceCopyIdentityBusinessEnglishEn {
	_TranslationsReferenceCopyIdentityBusinessEnglishZh._(TranslationsZh root) : this._root = root, super.internal(root);

	final TranslationsZh _root; // ignore: unused_field

	// Translations
	@override String get name_en => 'Business (EN)';
	@override String get name_ar => 'برنامج إدارة الأعمال (الإنجليزية)';
}

// Path: reference_copy.identity.dentistry
class _TranslationsReferenceCopyIdentityDentistryZh extends TranslationsReferenceCopyIdentityDentistryEn {
	_TranslationsReferenceCopyIdentityDentistryZh._(TranslationsZh root) : this._root = root, super.internal(root);

	final TranslationsZh _root; // ignore: unused_field

	// Translations
	@override String get name_en => 'Dentistry';
	@override String get name_ar => 'طب الأسنان';
}

// Path: reference_copy.identity.basic_dental_sciences
class _TranslationsReferenceCopyIdentityBasicDentalSciencesZh extends TranslationsReferenceCopyIdentityBasicDentalSciencesEn {
	_TranslationsReferenceCopyIdentityBasicDentalSciencesZh._(TranslationsZh root) : this._root = root, super.internal(root);

	final TranslationsZh _root; // ignore: unused_field

	// Translations
	@override String get name_en => 'Basic Dental';
	@override String get name_ar => 'العلوم الأساسية في طب الأسنان';
}

// Path: reference_copy.identity.basic_medical_clinical_sciences
class _TranslationsReferenceCopyIdentityBasicMedicalClinicalSciencesZh extends TranslationsReferenceCopyIdentityBasicMedicalClinicalSciencesEn {
	_TranslationsReferenceCopyIdentityBasicMedicalClinicalSciencesZh._(TranslationsZh root) : this._root = root, super.internal(root);

	final TranslationsZh _root; // ignore: unused_field

	// Translations
	@override String get name_en => 'Clinical Sciences';
	@override String get name_ar => 'العلوم الطبية والسريرية';
}

// Path: reference_copy.identity.oral_maxillofacial_surgery
class _TranslationsReferenceCopyIdentityOralMaxillofacialSurgeryZh extends TranslationsReferenceCopyIdentityOralMaxillofacialSurgeryEn {
	_TranslationsReferenceCopyIdentityOralMaxillofacialSurgeryZh._(TranslationsZh root) : this._root = root, super.internal(root);

	final TranslationsZh _root; // ignore: unused_field

	// Translations
	@override String get name_en => 'Oral Surgery';
	@override String get name_ar => 'جراحة الفم والوجه والفكين';
}

// Path: reference_copy.identity.orthodontics_pediatric_dentistry
class _TranslationsReferenceCopyIdentityOrthodonticsPediatricDentistryZh extends TranslationsReferenceCopyIdentityOrthodonticsPediatricDentistryEn {
	_TranslationsReferenceCopyIdentityOrthodonticsPediatricDentistryZh._(TranslationsZh root) : this._root = root, super.internal(root);

	final TranslationsZh _root; // ignore: unused_field

	// Translations
	@override String get name_en => 'Orthodontics';
	@override String get name_ar => 'تقويم الأسنان وطب الأطفال';
}

// Path: reference_copy.identity.periodontology_oral_medicine
class _TranslationsReferenceCopyIdentityPeriodontologyOralMedicineZh extends TranslationsReferenceCopyIdentityPeriodontologyOralMedicineEn {
	_TranslationsReferenceCopyIdentityPeriodontologyOralMedicineZh._(TranslationsZh root) : this._root = root, super.internal(root);

	final TranslationsZh _root; // ignore: unused_field

	// Translations
	@override String get name_en => 'Periodontology';
	@override String get name_ar => 'طب أمراض اللثة والفم';
}

// Path: reference_copy.identity.prosthodontics
class _TranslationsReferenceCopyIdentityProsthodonticsZh extends TranslationsReferenceCopyIdentityProsthodonticsEn {
	_TranslationsReferenceCopyIdentityProsthodonticsZh._(TranslationsZh root) : this._root = root, super.internal(root);

	final TranslationsZh _root; // ignore: unused_field

	// Translations
	@override String get name_en => 'Prosthodontics';
	@override String get name_ar => 'الاستعاضة الصناعية';
}

// Path: reference_copy.identity.conservative_endodontics
class _TranslationsReferenceCopyIdentityConservativeEndodonticsZh extends TranslationsReferenceCopyIdentityConservativeEndodonticsEn {
	_TranslationsReferenceCopyIdentityConservativeEndodonticsZh._(TranslationsZh root) : this._root = root, super.internal(root);

	final TranslationsZh _root; // ignore: unused_field

	// Translations
	@override String get name_en => 'Endodontics';
	@override String get name_ar => 'العلاج التحفظي وعلاج الجذور';
}

// Path: reference_copy.identity.engineering
class _TranslationsReferenceCopyIdentityEngineeringZh extends TranslationsReferenceCopyIdentityEngineeringEn {
	_TranslationsReferenceCopyIdentityEngineeringZh._(TranslationsZh root) : this._root = root, super.internal(root);

	final TranslationsZh _root; // ignore: unused_field

	// Translations
	@override String get name_en => 'Engineering';
	@override String get name_ar => 'الهندسة';
}

// Path: reference_copy.identity.architectural_engineering
class _TranslationsReferenceCopyIdentityArchitecturalEngineeringZh extends TranslationsReferenceCopyIdentityArchitecturalEngineeringEn {
	_TranslationsReferenceCopyIdentityArchitecturalEngineeringZh._(TranslationsZh root) : this._root = root, super.internal(root);

	final TranslationsZh _root; // ignore: unused_field

	// Translations
	@override String get name_en => 'Architecture';
	@override String get name_ar => 'الهندسة المعمارية';
}

// Path: reference_copy.identity.basic_sciences_eng
class _TranslationsReferenceCopyIdentityBasicSciencesEngZh extends TranslationsReferenceCopyIdentityBasicSciencesEngEn {
	_TranslationsReferenceCopyIdentityBasicSciencesEngZh._(TranslationsZh root) : this._root = root, super.internal(root);

	final TranslationsZh _root; // ignore: unused_field

	// Translations
	@override String get name_en => 'Basic Sciences';
	@override String get name_ar => 'العلوم الأساسية';
}

// Path: reference_copy.identity.civil_engineering
class _TranslationsReferenceCopyIdentityCivilEngineeringZh extends TranslationsReferenceCopyIdentityCivilEngineeringEn {
	_TranslationsReferenceCopyIdentityCivilEngineeringZh._(TranslationsZh root) : this._root = root, super.internal(root);

	final TranslationsZh _root; // ignore: unused_field

	// Translations
	@override String get name_en => 'Civil Eng';
	@override String get name_ar => 'الهندسة المدنية';
}

// Path: reference_copy.identity.mechanical_engineering
class _TranslationsReferenceCopyIdentityMechanicalEngineeringZh extends TranslationsReferenceCopyIdentityMechanicalEngineeringEn {
	_TranslationsReferenceCopyIdentityMechanicalEngineeringZh._(TranslationsZh root) : this._root = root, super.internal(root);

	final TranslationsZh _root; // ignore: unused_field

	// Translations
	@override String get name_en => 'Mechanical Eng';
	@override String get name_ar => 'الهندسة الميكانيكية';
}

// Path: reference_copy.identity.electrical_engineering
class _TranslationsReferenceCopyIdentityElectricalEngineeringZh extends TranslationsReferenceCopyIdentityElectricalEngineeringEn {
	_TranslationsReferenceCopyIdentityElectricalEngineeringZh._(TranslationsZh root) : this._root = root, super.internal(root);

	final TranslationsZh _root; // ignore: unused_field

	// Translations
	@override String get name_en => 'Electrical Eng';
	@override String get name_ar => 'الهندسة الكهربائية';
}

// Path: reference_copy.identity.artificial_intelligence_engineering
class _TranslationsReferenceCopyIdentityArtificialIntelligenceEngineeringZh extends TranslationsReferenceCopyIdentityArtificialIntelligenceEngineeringEn {
	_TranslationsReferenceCopyIdentityArtificialIntelligenceEngineeringZh._(TranslationsZh root) : this._root = root, super.internal(root);

	final TranslationsZh _root; // ignore: unused_field

	// Translations
	@override String get name_en => 'AI Eng';
	@override String get name_ar => 'هندسة الذكاء الاصطناعي';
}

// Path: reference_copy.identity.fine_arts
class _TranslationsReferenceCopyIdentityFineArtsZh extends TranslationsReferenceCopyIdentityFineArtsEn {
	_TranslationsReferenceCopyIdentityFineArtsZh._(TranslationsZh root) : this._root = root, super.internal(root);

	final TranslationsZh _root; // ignore: unused_field

	// Translations
	@override String get name_en => 'Fine Arts';
	@override String get name_ar => 'الفنون الجميلة';
}

// Path: reference_copy.identity.interior_design_architecture
class _TranslationsReferenceCopyIdentityInteriorDesignArchitectureZh extends TranslationsReferenceCopyIdentityInteriorDesignArchitectureEn {
	_TranslationsReferenceCopyIdentityInteriorDesignArchitectureZh._(TranslationsZh root) : this._root = root, super.internal(root);

	final TranslationsZh _root; // ignore: unused_field

	// Translations
	@override String get name_en => 'Interior Design';
	@override String get name_ar => 'التصميم الداخلي والعمارة';
}

// Path: reference_copy.identity.furniture_design_production
class _TranslationsReferenceCopyIdentityFurnitureDesignProductionZh extends TranslationsReferenceCopyIdentityFurnitureDesignProductionEn {
	_TranslationsReferenceCopyIdentityFurnitureDesignProductionZh._(TranslationsZh root) : this._root = root, super.internal(root);

	final TranslationsZh _root; // ignore: unused_field

	// Translations
	@override String get name_en => 'Furniture Design';
	@override String get name_ar => 'تكنولوجيا تصميم وإنتاج الأثاث';
}

// Path: reference_copy.identity.graphic_digital_arts
class _TranslationsReferenceCopyIdentityGraphicDigitalArtsZh extends TranslationsReferenceCopyIdentityGraphicDigitalArtsEn {
	_TranslationsReferenceCopyIdentityGraphicDigitalArtsZh._(TranslationsZh root) : this._root = root, super.internal(root);

	final TranslationsZh _root; // ignore: unused_field

	// Translations
	@override String get name_en => 'Graphic Arts';
	@override String get name_ar => 'الجرافيك والفنون الرقمية';
}

// Path: reference_copy.identity.animation_multimedia
class _TranslationsReferenceCopyIdentityAnimationMultimediaZh extends TranslationsReferenceCopyIdentityAnimationMultimediaEn {
	_TranslationsReferenceCopyIdentityAnimationMultimediaZh._(TranslationsZh root) : this._root = root, super.internal(root);

	final TranslationsZh _root; // ignore: unused_field

	// Translations
	@override String get name_en => 'Animation';
	@override String get name_ar => 'الرسوم المتحركة والوسائط المتعددة';
}

// Path: reference_copy.identity.medicine
class _TranslationsReferenceCopyIdentityMedicineZh extends TranslationsReferenceCopyIdentityMedicineEn {
	_TranslationsReferenceCopyIdentityMedicineZh._(TranslationsZh root) : this._root = root, super.internal(root);

	final TranslationsZh _root; // ignore: unused_field

	// Translations
	@override String get name_en => 'Medicine';
	@override String get name_ar => 'الطب البشري';
}

// Path: reference_copy.identity.medical_education
class _TranslationsReferenceCopyIdentityMedicalEducationZh extends TranslationsReferenceCopyIdentityMedicalEducationEn {
	_TranslationsReferenceCopyIdentityMedicalEducationZh._(TranslationsZh root) : this._root = root, super.internal(root);

	final TranslationsZh _root; // ignore: unused_field

	// Translations
	@override String get name_en => 'Med Education';
	@override String get name_ar => 'التعليم الطبي';
}

// Path: reference_copy.identity.histology_cell_biology
class _TranslationsReferenceCopyIdentityHistologyCellBiologyZh extends TranslationsReferenceCopyIdentityHistologyCellBiologyEn {
	_TranslationsReferenceCopyIdentityHistologyCellBiologyZh._(TranslationsZh root) : this._root = root, super.internal(root);

	final TranslationsZh _root; // ignore: unused_field

	// Translations
	@override String get name_en => 'Histology';
	@override String get name_ar => 'علم الأنسجة وبيولوجيا الخلية';
}

// Path: reference_copy.identity.human_anatomy_embryology
class _TranslationsReferenceCopyIdentityHumanAnatomyEmbryologyZh extends TranslationsReferenceCopyIdentityHumanAnatomyEmbryologyEn {
	_TranslationsReferenceCopyIdentityHumanAnatomyEmbryologyZh._(TranslationsZh root) : this._root = root, super.internal(root);

	final TranslationsZh _root; // ignore: unused_field

	// Translations
	@override String get name_en => 'Anatomy';
	@override String get name_ar => 'التشريح البشري وعلم الأجنة';
}

// Path: reference_copy.identity.medical_physiology
class _TranslationsReferenceCopyIdentityMedicalPhysiologyZh extends TranslationsReferenceCopyIdentityMedicalPhysiologyEn {
	_TranslationsReferenceCopyIdentityMedicalPhysiologyZh._(TranslationsZh root) : this._root = root, super.internal(root);

	final TranslationsZh _root; // ignore: unused_field

	// Translations
	@override String get name_en => 'Physiology';
	@override String get name_ar => 'الفسيولوجيا الطبية';
}

// Path: reference_copy.identity.medical_microbiology_immunology
class _TranslationsReferenceCopyIdentityMedicalMicrobiologyImmunologyZh extends TranslationsReferenceCopyIdentityMedicalMicrobiologyImmunologyEn {
	_TranslationsReferenceCopyIdentityMedicalMicrobiologyImmunologyZh._(TranslationsZh root) : this._root = root, super.internal(root);

	final TranslationsZh _root; // ignore: unused_field

	// Translations
	@override String get name_en => 'Microbiology';
	@override String get name_ar => 'الميكروبيولوجيا والمناعة';
}

// Path: reference_copy.identity.forensic_medicine_toxicology
class _TranslationsReferenceCopyIdentityForensicMedicineToxicologyZh extends TranslationsReferenceCopyIdentityForensicMedicineToxicologyEn {
	_TranslationsReferenceCopyIdentityForensicMedicineToxicologyZh._(TranslationsZh root) : this._root = root, super.internal(root);

	final TranslationsZh _root; // ignore: unused_field

	// Translations
	@override String get name_en => 'Forensic';
	@override String get name_ar => 'الطب الشرعي والسموم';
}

// Path: reference_copy.identity.community_medicine_public_health
class _TranslationsReferenceCopyIdentityCommunityMedicinePublicHealthZh extends TranslationsReferenceCopyIdentityCommunityMedicinePublicHealthEn {
	_TranslationsReferenceCopyIdentityCommunityMedicinePublicHealthZh._(TranslationsZh root) : this._root = root, super.internal(root);

	final TranslationsZh _root; // ignore: unused_field

	// Translations
	@override String get name_en => 'Public Health';
	@override String get name_ar => 'طب المجتمع والصحة العامة';
}

// Path: reference_copy.identity.biochemistry
class _TranslationsReferenceCopyIdentityBiochemistryZh extends TranslationsReferenceCopyIdentityBiochemistryEn {
	_TranslationsReferenceCopyIdentityBiochemistryZh._(TranslationsZh root) : this._root = root, super.internal(root);

	final TranslationsZh _root; // ignore: unused_field

	// Translations
	@override String get name_en => 'Biochemistry';
	@override String get name_ar => 'الكيمياء الحيوية';
}

// Path: reference_copy.identity.pathology
class _TranslationsReferenceCopyIdentityPathologyZh extends TranslationsReferenceCopyIdentityPathologyEn {
	_TranslationsReferenceCopyIdentityPathologyZh._(TranslationsZh root) : this._root = root, super.internal(root);

	final TranslationsZh _root; // ignore: unused_field

	// Translations
	@override String get name_en => 'Pathology';
	@override String get name_ar => 'الباثولوجيا (علم الأمراض)';
}

// Path: reference_copy.identity.linguistics
class _TranslationsReferenceCopyIdentityLinguisticsZh extends TranslationsReferenceCopyIdentityLinguisticsEn {
	_TranslationsReferenceCopyIdentityLinguisticsZh._(TranslationsZh root) : this._root = root, super.internal(root);

	final TranslationsZh _root; // ignore: unused_field

	// Translations
	@override String get name_en => 'Linguistics';
	@override String get name_ar => 'الألسن والترجمة';
}

// Path: reference_copy.identity.english_program
class _TranslationsReferenceCopyIdentityEnglishProgramZh extends TranslationsReferenceCopyIdentityEnglishProgramEn {
	_TranslationsReferenceCopyIdentityEnglishProgramZh._(TranslationsZh root) : this._root = root, super.internal(root);

	final TranslationsZh _root; // ignore: unused_field

	// Translations
	@override String get name_en => 'English';
	@override String get name_ar => 'برنامج اللغة الإنجليزية';
}

// Path: reference_copy.identity.german_program
class _TranslationsReferenceCopyIdentityGermanProgramZh extends TranslationsReferenceCopyIdentityGermanProgramEn {
	_TranslationsReferenceCopyIdentityGermanProgramZh._(TranslationsZh root) : this._root = root, super.internal(root);

	final TranslationsZh _root; // ignore: unused_field

	// Translations
	@override String get name_en => 'German';
	@override String get name_ar => 'برنامج اللغة الألمانية';
}

// Path: reference_copy.identity.chinese_program
class _TranslationsReferenceCopyIdentityChineseProgramZh extends TranslationsReferenceCopyIdentityChineseProgramEn {
	_TranslationsReferenceCopyIdentityChineseProgramZh._(TranslationsZh root) : this._root = root, super.internal(root);

	final TranslationsZh _root; // ignore: unused_field

	// Translations
	@override String get name_en => 'Chinese';
	@override String get name_ar => 'برنامج اللغة الصينية';
}

// Path: reference_copy.identity.french_department
class _TranslationsReferenceCopyIdentityFrenchDepartmentZh extends TranslationsReferenceCopyIdentityFrenchDepartmentEn {
	_TranslationsReferenceCopyIdentityFrenchDepartmentZh._(TranslationsZh root) : this._root = root, super.internal(root);

	final TranslationsZh _root; // ignore: unused_field

	// Translations
	@override String get name_en => 'French';
	@override String get name_ar => 'قسم اللغة الفرنسية';
}

// Path: reference_copy.identity.translation_department
class _TranslationsReferenceCopyIdentityTranslationDepartmentZh extends TranslationsReferenceCopyIdentityTranslationDepartmentEn {
	_TranslationsReferenceCopyIdentityTranslationDepartmentZh._(TranslationsZh root) : this._root = root, super.internal(root);

	final TranslationsZh _root; // ignore: unused_field

	// Translations
	@override String get name_en => 'Translation';
	@override String get name_ar => 'قسم الترجمة';
}

// Path: reference_copy.identity.pharmacy
class _TranslationsReferenceCopyIdentityPharmacyZh extends TranslationsReferenceCopyIdentityPharmacyEn {
	_TranslationsReferenceCopyIdentityPharmacyZh._(TranslationsZh root) : this._root = root, super.internal(root);

	final TranslationsZh _root; // ignore: unused_field

	// Translations
	@override String get name_en => 'Pharmacy';
	@override String get name_ar => 'الصيدلة';
}

// Path: reference_copy.identity.clinical_pharmacy
class _TranslationsReferenceCopyIdentityClinicalPharmacyZh extends TranslationsReferenceCopyIdentityClinicalPharmacyEn {
	_TranslationsReferenceCopyIdentityClinicalPharmacyZh._(TranslationsZh root) : this._root = root, super.internal(root);

	final TranslationsZh _root; // ignore: unused_field

	// Translations
	@override String get name_en => 'Clinical Pharmacy';
	@override String get name_ar => 'الصيدلة الإكلينيكية';
}

// Path: reference_copy.identity.pharmaceutical_chemistry
class _TranslationsReferenceCopyIdentityPharmaceuticalChemistryZh extends TranslationsReferenceCopyIdentityPharmaceuticalChemistryEn {
	_TranslationsReferenceCopyIdentityPharmaceuticalChemistryZh._(TranslationsZh root) : this._root = root, super.internal(root);

	final TranslationsZh _root; // ignore: unused_field

	// Translations
	@override String get name_en => 'Pharma Chem';
	@override String get name_ar => 'الكيمياء الصيدلية';
}

// Path: reference_copy.identity.pharmacology_biochemistry
class _TranslationsReferenceCopyIdentityPharmacologyBiochemistryZh extends TranslationsReferenceCopyIdentityPharmacologyBiochemistryEn {
	_TranslationsReferenceCopyIdentityPharmacologyBiochemistryZh._(TranslationsZh root) : this._root = root, super.internal(root);

	final TranslationsZh _root; // ignore: unused_field

	// Translations
	@override String get name_en => 'Pharmacology';
	@override String get name_ar => 'علم الأدوية والكيمياء الحيوية';
}

// Path: reference_copy.identity.pharmacognosy
class _TranslationsReferenceCopyIdentityPharmacognosyZh extends TranslationsReferenceCopyIdentityPharmacognosyEn {
	_TranslationsReferenceCopyIdentityPharmacognosyZh._(TranslationsZh root) : this._root = root, super.internal(root);

	final TranslationsZh _root; // ignore: unused_field

	// Translations
	@override String get name_en => 'Pharmacognosy';
	@override String get name_ar => 'العقاقير';
}

// Path: reference_copy.identity.pharm_microbiology_immunology
class _TranslationsReferenceCopyIdentityPharmMicrobiologyImmunologyZh extends TranslationsReferenceCopyIdentityPharmMicrobiologyImmunologyEn {
	_TranslationsReferenceCopyIdentityPharmMicrobiologyImmunologyZh._(TranslationsZh root) : this._root = root, super.internal(root);

	final TranslationsZh _root; // ignore: unused_field

	// Translations
	@override String get name_en => 'Microbiology';
	@override String get name_ar => 'الميكروبيولوجيا والمناعة';
}

// Path: reference_copy.identity.pharmaceutical_technology
class _TranslationsReferenceCopyIdentityPharmaceuticalTechnologyZh extends TranslationsReferenceCopyIdentityPharmaceuticalTechnologyEn {
	_TranslationsReferenceCopyIdentityPharmaceuticalTechnologyZh._(TranslationsZh root) : this._root = root, super.internal(root);

	final TranslationsZh _root; // ignore: unused_field

	// Translations
	@override String get name_en => 'Pharma Tech';
	@override String get name_ar => 'التكنولوجيا الصيدلية';
}

// Path: reference_copy.identity.pharmacy_practice
class _TranslationsReferenceCopyIdentityPharmacyPracticeZh extends TranslationsReferenceCopyIdentityPharmacyPracticeEn {
	_TranslationsReferenceCopyIdentityPharmacyPracticeZh._(TranslationsZh root) : this._root = root, super.internal(root);

	final TranslationsZh _root; // ignore: unused_field

	// Translations
	@override String get name_en => 'Pharmacy Practice';
	@override String get name_ar => 'الممارسة الصيدلية';
}

// Path: reference_copy.identity.physical_therapy
class _TranslationsReferenceCopyIdentityPhysicalTherapyZh extends TranslationsReferenceCopyIdentityPhysicalTherapyEn {
	_TranslationsReferenceCopyIdentityPhysicalTherapyZh._(TranslationsZh root) : this._root = root, super.internal(root);

	final TranslationsZh _root; // ignore: unused_field

	// Translations
	@override String get name_en => 'Physical Therapy';
	@override String get name_ar => 'العلاج الطبيعي';
}

// Path: reference_copy.identity.pt_basic_sciences
class _TranslationsReferenceCopyIdentityPtBasicSciencesZh extends TranslationsReferenceCopyIdentityPtBasicSciencesEn {
	_TranslationsReferenceCopyIdentityPtBasicSciencesZh._(TranslationsZh root) : this._root = root, super.internal(root);

	final TranslationsZh _root; // ignore: unused_field

	// Translations
	@override String get name_en => 'Basic Sciences';
	@override String get name_ar => 'العلوم الأساسية للعلاج الطبيعي';
}

// Path: reference_copy.identity.biomechanics
class _TranslationsReferenceCopyIdentityBiomechanicsZh extends TranslationsReferenceCopyIdentityBiomechanicsEn {
	_TranslationsReferenceCopyIdentityBiomechanicsZh._(TranslationsZh root) : this._root = root, super.internal(root);

	final TranslationsZh _root; // ignore: unused_field

	// Translations
	@override String get name_en => 'Biomechanics';
	@override String get name_ar => 'الميكانيكا الحيوية';
}

// Path: reference_copy.identity.pt_internal_medicine
class _TranslationsReferenceCopyIdentityPtInternalMedicineZh extends TranslationsReferenceCopyIdentityPtInternalMedicineEn {
	_TranslationsReferenceCopyIdentityPtInternalMedicineZh._(TranslationsZh root) : this._root = root, super.internal(root);

	final TranslationsZh _root; // ignore: unused_field

	// Translations
	@override String get name_en => 'Internal Med';
	@override String get name_ar => 'العلاج الطبيعي للباطنة والمسنين';
}

// Path: reference_copy.identity.pt_womens_health
class _TranslationsReferenceCopyIdentityPtWomensHealthZh extends TranslationsReferenceCopyIdentityPtWomensHealthEn {
	_TranslationsReferenceCopyIdentityPtWomensHealthZh._(TranslationsZh root) : this._root = root, super.internal(root);

	final TranslationsZh _root; // ignore: unused_field

	// Translations
	@override String get name_en => 'Womens Health';
	@override String get name_ar => 'العلاج الطبيعي لصحة المرأة';
}

// Path: reference_copy.identity.pt_surgery_dermatology
class _TranslationsReferenceCopyIdentityPtSurgeryDermatologyZh extends TranslationsReferenceCopyIdentityPtSurgeryDermatologyEn {
	_TranslationsReferenceCopyIdentityPtSurgeryDermatologyZh._(TranslationsZh root) : this._root = root, super.internal(root);

	final TranslationsZh _root; // ignore: unused_field

	// Translations
	@override String get name_en => 'Surgery/Derma';
	@override String get name_ar => 'العلاج الطبيعي للجراحة والجلدية';
}

// Path: reference_copy.identity.pt_orthopedics
class _TranslationsReferenceCopyIdentityPtOrthopedicsZh extends TranslationsReferenceCopyIdentityPtOrthopedicsEn {
	_TranslationsReferenceCopyIdentityPtOrthopedicsZh._(TranslationsZh root) : this._root = root, super.internal(root);

	final TranslationsZh _root; // ignore: unused_field

	// Translations
	@override String get name_en => 'Orthopedics';
	@override String get name_ar => 'العلاج الطبيعي للعظام';
}

// Path: reference_copy.identity.pt_neurology
class _TranslationsReferenceCopyIdentityPtNeurologyZh extends TranslationsReferenceCopyIdentityPtNeurologyEn {
	_TranslationsReferenceCopyIdentityPtNeurologyZh._(TranslationsZh root) : this._root = root, super.internal(root);

	final TranslationsZh _root; // ignore: unused_field

	// Translations
	@override String get name_en => 'Neurology';
	@override String get name_ar => 'العلاج الطبيعي للجهاز العصبي';
}

// Path: reference_copy.identity.pt_pediatrics
class _TranslationsReferenceCopyIdentityPtPediatricsZh extends TranslationsReferenceCopyIdentityPtPediatricsEn {
	_TranslationsReferenceCopyIdentityPtPediatricsZh._(TranslationsZh root) : this._root = root, super.internal(root);

	final TranslationsZh _root; // ignore: unused_field

	// Translations
	@override String get name_en => 'Pediatrics';
	@override String get name_ar => 'العلاج الطبيعي للأطفال';
}

// Path: reference_copy.identity.ai
class _TranslationsReferenceCopyIdentityAiZh extends TranslationsReferenceCopyIdentityAiEn {
	_TranslationsReferenceCopyIdentityAiZh._(TranslationsZh root) : this._root = root, super.internal(root);

	final TranslationsZh _root; // ignore: unused_field

	// Translations
	@override String get name_en => 'Artificial Intelligence';
	@override String get name_ar => 'الذكاء الاصطناعي';
}

// Path: reference_copy.identity.ai_biomedical_computing
class _TranslationsReferenceCopyIdentityAiBiomedicalComputingZh extends TranslationsReferenceCopyIdentityAiBiomedicalComputingEn {
	_TranslationsReferenceCopyIdentityAiBiomedicalComputingZh._(TranslationsZh root) : this._root = root, super.internal(root);

	final TranslationsZh _root; // ignore: unused_field

	// Translations
	@override String get name_en => 'Biomedical AI';
	@override String get name_ar => 'الحوسبة الحيوية الطبية';
}

// Path: reference_copy.identity.ai_cybersecurity
class _TranslationsReferenceCopyIdentityAiCybersecurityZh extends TranslationsReferenceCopyIdentityAiCybersecurityEn {
	_TranslationsReferenceCopyIdentityAiCybersecurityZh._(TranslationsZh root) : this._root = root, super.internal(root);

	final TranslationsZh _root; // ignore: unused_field

	// Translations
	@override String get name_en => 'Cyber Security';
	@override String get name_ar => 'الأمن السيبراني الذكي';
}

// Path: reference_copy.identity.ai_data_science
class _TranslationsReferenceCopyIdentityAiDataScienceZh extends TranslationsReferenceCopyIdentityAiDataScienceEn {
	_TranslationsReferenceCopyIdentityAiDataScienceZh._(TranslationsZh root) : this._root = root, super.internal(root);

	final TranslationsZh _root; // ignore: unused_field

	// Translations
	@override String get name_en => 'Data Science';
	@override String get name_ar => 'الذكاء الاصطناعي وعلوم البيانات';
}

// Path: reference_copy.identity.ai_robotics
class _TranslationsReferenceCopyIdentityAiRoboticsZh extends TranslationsReferenceCopyIdentityAiRoboticsEn {
	_TranslationsReferenceCopyIdentityAiRoboticsZh._(TranslationsZh root) : this._root = root, super.internal(root);

	final TranslationsZh _root; // ignore: unused_field

	// Translations
	@override String get name_en => 'Robotics';
	@override String get name_ar => 'الذكاء الاصطناعي للروبوتات';
}

// Path: reference_copy.identity.ai_smart_systems
class _TranslationsReferenceCopyIdentityAiSmartSystemsZh extends TranslationsReferenceCopyIdentityAiSmartSystemsEn {
	_TranslationsReferenceCopyIdentityAiSmartSystemsZh._(TranslationsZh root) : this._root = root, super.internal(root);

	final TranslationsZh _root; // ignore: unused_field

	// Translations
	@override String get name_en => 'Smart Systems';
	@override String get name_ar => 'الأنظمة الذكية';
}

// Path: reference_copy.colleges.dentistry.about
class _TranslationsReferenceCopyCollegesDentistryAboutZh extends TranslationsReferenceCopyCollegesDentistryAboutEn {
	_TranslationsReferenceCopyCollegesDentistryAboutZh._(TranslationsZh root) : this._root = root, super.internal(root);

	final TranslationsZh _root; // ignore: unused_field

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
class _TranslationsReferenceCopyCollegesPharmacyAboutZh extends TranslationsReferenceCopyCollegesPharmacyAboutEn {
	_TranslationsReferenceCopyCollegesPharmacyAboutZh._(TranslationsZh root) : this._root = root, super.internal(root);

	final TranslationsZh _root; // ignore: unused_field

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
class _TranslationsReferenceCopyCollegesEngineeringAboutZh extends TranslationsReferenceCopyCollegesEngineeringAboutEn {
	_TranslationsReferenceCopyCollegesEngineeringAboutZh._(TranslationsZh root) : this._root = root, super.internal(root);

	final TranslationsZh _root; // ignore: unused_field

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
class _TranslationsReferenceCopyCollegesPtAboutZh extends TranslationsReferenceCopyCollegesPtAboutEn {
	_TranslationsReferenceCopyCollegesPtAboutZh._(TranslationsZh root) : this._root = root, super.internal(root);

	final TranslationsZh _root; // ignore: unused_field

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
class _TranslationsReferenceCopyCollegesBusinessAboutZh extends TranslationsReferenceCopyCollegesBusinessAboutEn {
	_TranslationsReferenceCopyCollegesBusinessAboutZh._(TranslationsZh root) : this._root = root, super.internal(root);

	final TranslationsZh _root; // ignore: unused_field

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
class _TranslationsReferenceCopyCollegesArtsAboutZh extends TranslationsReferenceCopyCollegesArtsAboutEn {
	_TranslationsReferenceCopyCollegesArtsAboutZh._(TranslationsZh root) : this._root = root, super.internal(root);

	final TranslationsZh _root; // ignore: unused_field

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
class _TranslationsReferenceCopyCollegesMedicineAboutZh extends TranslationsReferenceCopyCollegesMedicineAboutEn {
	_TranslationsReferenceCopyCollegesMedicineAboutZh._(TranslationsZh root) : this._root = root, super.internal(root);

	final TranslationsZh _root; // ignore: unused_field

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
class _TranslationsReferenceCopyCollegesHealthAboutZh extends TranslationsReferenceCopyCollegesHealthAboutEn {
	_TranslationsReferenceCopyCollegesHealthAboutZh._(TranslationsZh root) : this._root = root, super.internal(root);

	final TranslationsZh _root; // ignore: unused_field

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
class _TranslationsReferenceCopyCollegesAiAboutZh extends TranslationsReferenceCopyCollegesAiAboutEn {
	_TranslationsReferenceCopyCollegesAiAboutZh._(TranslationsZh root) : this._root = root, super.internal(root);

	final TranslationsZh _root; // ignore: unused_field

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
class _TranslationsReferenceCopyCollegesLinguisticsAboutZh extends TranslationsReferenceCopyCollegesLinguisticsAboutEn {
	_TranslationsReferenceCopyCollegesLinguisticsAboutZh._(TranslationsZh root) : this._root = root, super.internal(root);

	final TranslationsZh _root; // ignore: unused_field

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

/// The flat map containing all translations for locale <zh>.
/// Only for edge cases! For simple maps, use the map function of this library.
///
/// The Dart AOT compiler has issues with very large switch statements,
/// so the map is split into smaller functions (512 entries each).
extension on TranslationsZh {
	dynamic _flatMapFunction(String path) {
		return switch (path) {
			'registration_group_editor.edit_allocations' => '编辑名额分配',
			'registration_group_editor.confirm_allocations' => '保存此名额分配吗？',
			'registration_group_editor.allocations_saved' => '名额分配已保存。',
			'registration_group_editor.capacity_below_occupancy' => '容量小于已占用或已预留的名额。',
			'registration_group_editor.allocations_unavailable' => '无法保存名额分配。',
			'registration_group_editor.edit_seats_help' => '设置每个小节的容量。保留各组和小节的独立性。',
			'registration_group_editor.section' => ({required Object number}) => '分组 ${number}',
			'registration_group_editor.remove_section' => ({required Object number}) => '移除分组 ${number}',
			'registration_group_editor.section_name' => '分组名称',
			'registration_group_editor.section_capacity' => '分组容量',
			'registration_group_editor.sections' => '分组',
			'registration_group_editor.section_help' => '添加主组下的分组并分配所有可用名额。',
			'registration_group_editor.add_section' => '添加分组',
			'registration_group_editor.split_evenly' => '尽量均分',
			'registration_group_editor.allocation' => ({required Object allocated, required Object total}) => '已分配名额：${allocated} / ${total}',
			'registration_group_editor.confirm' => '要按所显示的分组和容量创建此主组吗？',
			'registration_group_editor.created' => '已创建主组。',
			'registration_group_editor.issue_groupName' => '请输入 1 至 100 个字符的主组名称。',
			'registration_group_editor.issue_groupCapacity' => '请输入正整数作为主组容量。',
			'registration_group_editor.issue_sectionCount' => '请添加 1 至 20 个分组。',
			'registration_group_editor.issue_sectionName' => '请为每个分组输入 1 至 100 个字符的名称。',
			'registration_group_editor.issue_duplicateSection' => '各分组的名称不得重复。',
			'registration_group_editor.issue_sectionCapacity' => '请为每个分组输入正整数作为容量。',
			'registration_group_editor.issue_capacityTotal' => '各分组容量之和必须等于主组容量。',
			'common.close' => '关闭',
			'common.cancel' => '取消',
			'common.confirm' => '确认',
			'common.save' => '保存',
			'common.back' => '返回',
			'navigation.more' => '更多',
			'navigation.university' => '大学',
			'navigation.feed' => '动态',
			'navigation.messages' => '消息',
			'navigation.courses' => '课程',
			'navigation.university_academic' => '学术事务',
			'navigation.university_services' => '服务',
			'navigation.university_operations' => '机构运营',
			'navigation.profile_identity' => '身份',
			'navigation.profile_settings' => '设置',
			'navigation.profile_security' => '安全',
			'navigation.profile_help' => '帮助',
			'navigation.view_profile' => '个人资料',
			'navigation.digital_id' => '数字证件',
			'navigation.active_sessions' => '活动会话',
			'navigation.about' => '关于',
			'navigation.app_navigation' => '主导航',
			'navigation.destination_unavailable' => '当前权限无法访问此区域。',
			'navigation.advisor_assignments' => '学业导师分配',
			'navigation.university_academic_records' => '学业记录',
			'navigation.university_finance' => '财务',
			'navigation.university_directory' => '学院与院系',
			'navigation.university_scheduling' => _root.academic.schedule_builder,
			'navigation.workspace' => '我的工作区',
			'navigation.workspaceIntro' => '围绕您的角色组织大学服务。',
			'navigation.workspaceHint' => '选择工作区。服务根据您的实际权限显示。',
			'navigation.studentSpace' => '学生工作区',
			'navigation.teachingSpace' => '教学工作区',
			'navigation.advisingSpace' => '学业指导',
			'navigation.administrationSpace' => '教务管理',
			'navigation.registrationSpace' => '课程注册',
			'navigation.account' => '账户',
			'navigation.expand' => '展开导航',
			'navigation.collapse' => '收起导航',
			'navigation.quickSearch' => '跳转页面',
			'navigation.searchHint' => '查找页面或服务…',
			'navigation.communicationIntro' => '更清晰地沟通。',
			'navigation.communicationHint' => '探索您有权访问的讨论与论坛。',
			'navigation.forums' => '大学论坛',
			'navigation.openForums' => '浏览论坛',
			'navigation.overview' => '概览',
			'navigation.yourServices' => '可用服务',
			'navigation.navigation' => '主导航',
			'navigation.homeIntro' => '新的一天，新的可能。',
			'navigation.homeHint' => '关注大学社区的重要动态。',
			'navigation.noServices' => '此账户暂无可用服务。',
			'navigation.backToSection' => '返回分区',
			'navigation.appearance' => '外观和语言',
			'navigation.dean' => '学院院长',
			'navigation.departmentHeads' => '系主任',
			'navigation.expandDashboard' => '展开仪表板',
			'navigation.collapseDashboard' => '收起仪表板',
			'welcome.title' => '欢迎来到 Horus',
			'welcome.subtitle' => '用有意义的联系点亮你的世界。',
			'welcome.get_started' => '开始使用',
			'welcome.have_account' => '我已经有账号了',
			'welcome.welcome_to_the_smart_universit' => '欢迎来到智慧大学',
			'welcome.i_already_have_an_account' => '我已经有一个帐户',
			'welcome.student_portal' => '学生门户',
			'onboarding.language.title' => '选择你的语言',
			'onboarding.language.subtitle' => '选择你喜欢的界面语言',
			'onboarding.language.english' => '英语',
			'onboarding.language.arabic' => '阿拉伯语',
			'onboarding.language.german' => '德语',
			'onboarding.language.chinese' => '中文',
			'onboarding.language.hint' => '你以后可以在设置中更改此设置',
			'onboarding.faculties_directory.title' => '我们的学院',
			'onboarding.faculties_directory.subtitle' => '探索我们多样化的学术部门',
			'onboarding.style.title' => '选择你的风格',
			'onboarding.style.subtitle' => '选择你喜欢的界面设计',
			'onboarding.style.classic.title' => '经典',
			'onboarding.style.classic.desc' => '干净、简单且熟悉的 Material 设计',
			'onboarding.style.glass.title' => '玻璃',
			'onboarding.style.glass.desc' => '现代、半透明且充满活力的美学',
			'onboarding.theme.title' => '选择一个主题',
			'onboarding.theme.subtitle' => '明亮或黑暗，由你选择',
			'onboarding.theme.light' => '明亮',
			'onboarding.theme.dark' => '黑暗',
			'onboarding.choose_app_theme' => '选择您的主题',
			'onboarding.you_can_change_this_later_in_s' => '您可以稍后在“设置”中更改此设置',
			'onboarding.choose_language' => '选择您的语言',
			'onboarding.high_performance_flat_solid_co' => '高性能平面纯色',
			'onboarding.you_can_switch_styles_later_in' => '您可以稍后在“设置”中切换样式',
			'onboarding.recommended' => '受到推崇的',
			'onboarding.select_the_lighting_that_suits' => '选择最适合您的照明',
			'onboarding.dark_mode' => '深色模式',
			'onboarding.classic_solid' => '经典的',
			'onboarding.title' => '入职',
			'onboarding.modern_glass' => '现代玻璃',
			'onboarding.choose_app_style' => '选择您的应用程序风格',
			'onboarding.premium_frosted_glass_blur_eff' => '优质磨砂玻璃模糊效果',
			'onboarding.almost_there_just_one_more_ste' => '快到了！只需多一步。',
			'onboarding.light_mode' => '灯光模式',
			'auth.splash.welcome_prefix' => '欢迎，',
			'auth.guest_registration.title' => '创建访客账户',
			'auth.guest_registration.subtitle' => '访客账户只能访问大学公开信息。',
			'auth.guest_registration.full_name' => '姓名',
			'auth.guest_registration.email' => '大学邮箱',
			'auth.guest_registration.password' => '密码',
			'auth.guest_registration.confirm_password' => '确认密码',
			'auth.guest_registration.submit' => '创建访客账户',
			'auth.guest_registration.validation' => '请填写所有字段并使用有效的 @horus.edu.eg 邮箱。',
			'auth.guest_registration.password_mismatch' => '两次输入的密码不一致。',
			'auth.guest_registration.request_failed' => '无法创建账户。请检查信息后重试。',
			'auth.guest_registration.already_have_account' => '已有账户？登录',
			'auth.guest_registration.confirmation_required' => '请先通过邮件确认账户，再登录。',
			'auth.access_pending.title' => '访问权限待审核',
			'auth.access_pending.body' => '此账户没有有效的大学角色。如认为有误，请联系大学支持。',
			'auth.access_pending.sign_out' => '退出登录',
			'auth.access_pending.profile_missing' => '此认证账户未关联 Horus 个人资料。请联系大学支持。',
			'auth.access_pending.profile_load_failed' => 'Horus 无法加载账户权限。请检查网络后重新登录。',
			'auth.login.welcome' => '欢迎回来',
			'auth.login.subtitle' => '登录以继续',
			'auth.login.email' => '电子邮件',
			'auth.login.email_hint' => '输入大学邮箱或用户名',
			'auth.login.password' => '密码',
			'auth.login.required_fields' => '请输入邮箱和密码。',
			'auth.login.invalid_email' => '请使用以 @horus.edu.eg 结尾的有效大学邮箱。',
			'auth.login.sign_in_failed' => '无法登录。请检查信息后重试。',
			'auth.login.forgot_password' => '忘记密码？',
			'auth.login.submit' => '登录',
			'auth.login.guest' => '作为访客浏览',
			'auth.login.email_not_confirmed' => '请先验证电子邮件地址，然后再登录。',
			'auth.login.network_error' => '无法连接 Horus。请检查网络连接后重试。',
			'auth.login.too_many_attempts' => '登录尝试次数过多。请稍候再试。',
			'auth.login.account_unavailable' => '此账户无法登录。请联系大学支持。',
			'auth.forgot_password.title' => '忘记密码',
			'auth.forgot_password.subtitle' => '选择恢复方法',
			'auth.forgot_password.method_online' => '在线申请',
			'auth.forgot_password.phone_label' => '电话号码',
			'auth.forgot_password.upload_id' => '上传证件照',
			'auth.forgot_password.upload_id_hint' => '点击上传清晰的大学身份证照片',
			'auth.forgot_password.submit' => '提交申请',
			'auth.forgot_password.back' => '返回登录',
			'auth.forgot_password.error_empty_phone' => '请输入你的电话号码',
			'auth.forgot_password.error_empty_email' => '请输入你的电子邮件',
			'auth.forgot_password.error_no_id' => '请上传你的证件照',
			'auth.forgot_password.success' => '申请提交成功',
			'auth.forgot_password.id_uploaded' => '证件已上传',
			'auth.forgot_password.choose_account_recovery_method' => '选择帐户恢复方法',
			'auth.forgot_password.back_to_login' => '返回登录',
			'auth.back' => '后退',
			'auth.choose_account_recovery_method' => '选择帐户恢复方法',
			'auth.password_policy.requirements' => '请使用至少12个字符，包含英文大写和小写字母、数字和符号（例如 ! 或 @）。',
			'auth.password_policy.rejected' => '服务器拒绝了此密码。请选择符合要求的更强密码。',
			'auth.password_policy.network_error' => '无法更新密码。请检查网络连接后重试。',
			'auth.password_policy.rate_limited' => '请求过多。请稍候再试。',
			'auth.password_policy.sign_in_again' => '更改密码前请重新登录。',
			'auth.password_policy.not_allowed' => '目前无法更改密码。请联系大学支持团队。',
			'auth.password_policy.update_failed' => '无法更新密码。请重试。',
			'auth.recovery.intro' => '恢复账户',
			'auth.recovery.identity' => '账户信息',
			'auth.recovery.student_id' => '大学学号',
			'auth.recovery.phone' => '已验证手机号（含国际区号）',
			'auth.recovery.email' => '完整的注册邮箱',
			'auth.recovery.kContinue' => '继续',
			'auth.recovery.image' => '大学学生证',
			'auth.recovery.image_hint' => '选择清晰的 JPEG、PNG 或 WebP 图片（不超过 5 MB）。继续前可更换。',
			'auth.recovery.choose_image' => '选择图片',
			'auth.recovery.replace_image' => '更换图片',
			'auth.recovery.send_code' => '继续短信验证',
			'auth.recovery.code' => '短信验证码',
			'auth.recovery.code_hint' => '如果信息与已验证手机号的有效账户匹配，验证码将发送至该号码。否则请联系大学 IT 部门。',
			'auth.recovery.verify' => '验证代码',
			'auth.recovery.resend' => '重新发送',
			'auth.recovery.password' => '新密码',
			'auth.recovery.confirm_password' => '确认新密码',
			'auth.recovery.set_password' => '设置新密码',
			'auth.recovery.success_title' => '密码已更改',
			'auth.recovery.success_body' => '密码已更改。请使用新密码登录。',
			'auth.recovery.login' => '返回登录',
			'auth.recovery.it_title' => '需要大学 IT 协助？',
			'auth.recovery.it_body' => '如果无法在之前验证的手机上接收验证码，请携带学生证前往大学 IT 部门。',
			'auth.recovery.invalid_identity' => '请输入完整邮箱、学号和国际格式的已验证手机号。',
			'auth.recovery.invalid_image' => '请选择不超过 5 MB 的有效图片。',
			'auth.recovery.missing_image' => '请先选择学生证图片。',
			'auth.recovery.invalid_code' => '请输入六位验证码。',
			'auth.recovery.password_mismatch' => '两次输入的密码不一致。',
			'auth.recovery.service_error' => '恢复服务不可用。请稍后重试或联系大学 IT。',
			'auth.recovery.code_error' => '验证码无效或已过期。请重试或获取新验证码。',
			'auth.recovery.reset_error' => '重置请求已过期或已使用。请重新开始。',
			'auth.recovery.rate_limited' => '尝试次数过多，请稍后重试。',
			'auth.recovery.pending' => '如果信息匹配，请查看之前验证的手机。',
			'auth.recovery.cancel' => '取消恢复',
			'auth.experience.hero_eyebrow' => '荷鲁斯大学',
			'auth.experience.hero_title' => '欢迎来到智慧大学',
			'auth.experience.hero_body' => '登录以继续',
			'auth.experience.welcome_title' => '学生门户',
			'auth.experience.welcome_body' => '欢迎来到智慧大学',
			'auth.experience.welcome_back_body' => '登录以继续',
			'auth.experience.sign_in_title' => '登录',
			'auth.experience.feature_learning' => '课程',
			'auth.experience.feature_community' => '消息',
			'auth.experience.enter_app' => '开始使用',
			'auth.experience.confirm_email_title' => '请查收邮件',
			'auth.experience.automatic_preferences' => '语言和外观默认跟随设备设置。',
			'auth.experience.greeting' => ({required Object name}) => '你好，${name}',
			'auth.experience.recovery_body' => '通过身份验证和验证码重设密码。',
			'auth.experience.recovery_progress' => ({required Object current, required Object total}) => '第 ${current} 步，共 ${total} 步',
			'auth.experience.email_domain' => '@horus.edu.eg',
			'home.tabs.home' => '首页',
			'home.tabs.search' => '搜索',
			'home.tabs.notifications' => '通知',
			'home.tabs.profile' => '个人资料',
			'home.tabs.colleges' => '学院',
			'home.tabs.student' => '学生',
			'home.prof' => '教授',
			'home.faculty_portal' => '教师门户',
			'home.student' => '学生',
			'home.home' => '家',
			'home.student_portal' => '学生门户',
			'home.colleges' => '学院',
			'home.post_text' => '文字',
			'home.post_image' => '图片',
			'home.post_announcement' => '公告',
			'settings.title' => '设置',
			'settings.sections.account' => '账户',
			'settings.sections.display' => '显示',
			'settings.sections.notifications' => '通知',
			'settings.sections.about' => '关于',
			'settings.tiles.edit_profile' => '编辑资料',
			'settings.tiles.change_password' => '修改密码',
			'settings.tiles.dark_mode' => '深色模式',
			'settings.tiles.language' => '语言',
			'settings.tiles.ui_style' => '界面风格',
			'settings.tiles.app_notifications' => '应用通知',
			'settings.tiles.test_notifications' => '测试通知',
			'settings.tiles.about_app' => '关于应用',
			'settings.tiles.privacy_policy' => '隐私政策',
			'settings.tiles.logout' => '退出登录',
			'settings.messages.switching_theme' => '正在切换主题...',
			'settings.messages.changing_language' => '正在更改语言...',
			'settings.messages.rebuilding_design' => '正在重建设计系统...',
			'settings.about_app' => '关于应用程序',
			'settings.user' => '用户',
			'settings.university' => '荷鲁斯大学',
			'settings.developer' => '开发商',
			'settings.backend' => '后端',
			'settings.passwords_do_not_match' => '密码不匹配',
			'settings.platform' => '平台',
			'settings.horus_app_description' => 'Horus 是提供学术服务与校园生活信息的官方大学应用。',
			'settings.enter_your_new_password' => '在下面输入您的新密码',
			'settings.password_changed_successfully' => '密码修改成功',
			'settings.new_password' => '新密码',
			'settings.horus_university' => '荷鲁斯大学 - 埃及',
			'settings.please_fill_all_fields' => '请填写所有字段',
			'settings.privacy_policy' => '隐私政策',
			'settings.confirm_password' => '确认密码',
			'settings.last_updated_february_2026' => '最后更新时间：2026 年 2 月',
			'settings.change_password' => '更改密码',
			'settings.edit_profile' => '编辑个人资料',
			'settings.save' => '节省',
			'settings.phone' => '电话',
			'settings.email' => '电子邮件',
			'settings.bio' => '简介',
			'settings.update_your_info_and_contact_d' => '更新您的信息和联系方式',
			'settings.full_name' => '姓名',
			'settings.send_a_test_notification' => '发送测试通知',
			'settings.toggle_between_dark_and_light_' => '在深色和浅色模式之间切换',
			'settings.change_password_and_security_l' => '更改密码和安全级别',
			'settings.current_glass_design' => '当前： 玻璃设计',
			'settings.switch_style' => '开关样式',
			'settings.control_the_types_of_incoming_' => '控制传入通知的类型',
			'settings.forgot_password' => '忘记密码',
			'settings.role' => '角色',
			'settings.test_notification_successful' => '测试通知发送成功！',
			'settings.send_password_recovery_link_to' => '将密码恢复链接发送到您的电子邮件',
			'settings.current_classic_design' => '当前： 经典设计',
			'settings.battery_saver_mode' => '省电模式',
			'settings.disable_complex_visual_effects' => '禁用复杂的视觉效果以获得更好的性能',
			'settings.help_support_center' => '帮助与支持中心',
			'settings.contact_us_to_resolve_any_issu' => '联系我们解决任何问题',
			'settings.version_details_and_developers' => '版本详细信息和开发者信息',
			'settings.select_app_language' => '选择应用程序语言',
			'settings.terms_and_rules_for_data_usage' => '数据使用条款和规则',
			'settings.deutsch' => '德语',
			'settings.dynamic_val' => '动态的',
			'settings.kSwitch' => '转变',
			'settings.switch_label' => '转变',
			'colleges.details.dean' => '院長',
			'colleges.details.staff' => '学术人员',
			'colleges.details.view_all' => '查看全部',
			'colleges.details.departments' => '系别',
			'colleges.details.explore_majors' => '探索可用专业',
			'colleges.details.majors' => '专业',
			'colleges.details.dean_title' => '院长',
			'colleges.details.staff_member' => '教职员工',
			'colleges.details.vice_dean' => '副院长',
			'colleges.details.head_of_dept' => '系主任',
			'colleges.details.assoc_prof' => '副教授',
			'colleges.details.academic_statistics' => '学术统计',
			'colleges.details.students' => '学生',
			'colleges.details.academic_staff' => '学术人员',
			'colleges.details.teaching_assistants' => '助教',
			'colleges.details.published_articles' => '已发表文章',
			'colleges.applied_health_sciences' => '应用健康科学学院',
			'colleges.business_administration' => '工商管理学院',
			'colleges.dentistry' => '口腔医学院',
			'colleges.engineering' => '工程学院',
			'colleges.fine_arts' => '美术学院',
			'colleges.human_medicine' => '医学院',
			'colleges.linguistics' => '语言与翻译学院',
			'colleges.pharmacy' => '药学院',
			'colleges.physical_therapy' => '物理治疗学院',
			'colleges.ai' => '人工智能学院',
			'colleges.departments.medical_laboratories_technology' => '医学检验技术',
			'colleges.departments.radiology_and_imaging_technology' => '放射与影像技术',
			'colleges.departments.respiratory_care_technology' => '呼吸治疗技术',
			'colleges.departments.dental_prosthetics_technology' => '口腔修复技术',
			'colleges.departments.health_administration_and_informatics_technology' => '健康管理与信息技术',
			'colleges.departments.accounting' => '会计学',
			'colleges.departments.business_management' => '工商管理',
			'colleges.departments.economics' => '经济学',
			'colleges.departments.marketing' => '市场营销',
			'colleges.departments.accounting_program_english' => '会计学项目（英语）',
			'colleges.departments.business_administration_program_english' => '工商管理项目（英语）',
			'colleges.departments.basic_sciences_in_dentistry' => '牙科基础科学',
			'colleges.departments.basic_medical_and_clinical_sciences' => '基础医学与临床科学',
			'colleges.departments.oral_and_maxillofacial_surgery' => '口腔颌面外科',
			'colleges.departments.orthodontics_and_pediatric_dentistry' => '正畸与儿童牙科',
			'colleges.departments.periodontics_and_oral_medicine' => '牙周病与口腔医学',
			'colleges.departments.prosthodontics' => '口腔修复学',
			'colleges.departments.conservative_dentistry_and_endodontics' => '牙科保守治疗与牙髓病学',
			'colleges.departments.architectural_engineering' => '建筑工程',
			'colleges.departments.basic_sciences' => '基础科学',
			'colleges.departments.civil_engineering' => '土木工程',
			'colleges.departments.mechanical_engineering' => '机械工程',
			'colleges.departments.electrical_engineering' => '电气工程',
			'colleges.departments.artificial_intelligence_engineering' => '人工智能工程',
			'colleges.departments.interior_design_and_architecture' => '室内设计与建筑',
			'colleges.departments.furniture_design_and_production_technology' => '家具设计与生产技术',
			'colleges.departments.graphics_and_digital_arts' => '平面与数字艺术',
			'colleges.departments.animation_and_multimedia' => '动画与多媒体',
			'colleges.departments.medical_education' => '医学教育',
			'colleges.departments.histology_and_cell_biology' => '组织学与细胞生物学',
			'colleges.departments.clinical_pharmacy' => '临床药学',
			'colleges.departments.human_anatomy_and_embryology' => '人体解剖学与胚胎学',
			'colleges.departments.medical_physiology' => '医学生理学',
			'colleges.departments.medical_microbiology_and_immunology' => '医学微生物学与免疫学',
			'colleges.departments.forensic_medicine_and_toxicology' => '法医学与毒理学',
			'colleges.departments.community_medicine_and_public_health' => '社区医学与公共卫生',
			'colleges.departments.biochemistry' => '生物化学',
			'colleges.departments.pathology' => '病理学',
			'colleges.departments.english_language_program' => '英语语言项目',
			'colleges.departments.german_language_program' => '德语语言项目',
			'colleges.departments.chinese_language_program' => '汉语语言项目',
			'colleges.departments.french_department' => '法语系',
			'colleges.departments.translation_department' => '翻译系',
			'colleges.departments.pharmaceutical_chemistry' => '药物化学',
			'colleges.departments.pharmacology_and_biochemistry' => '药理学与生物化学',
			'colleges.departments.pharmacognosy' => '生药学',
			'colleges.departments.microbiology_and_immunology' => '微生物学与免疫学',
			'colleges.departments.pharmaceutical_technology' => '制药技术',
			'colleges.departments.pharmacy_practice' => '药剂实践',
			'colleges.departments.basic_sciences_pt' => '物理治疗基础科学',
			'colleges.departments.biomechanics' => '生物力学',
			'colleges.departments.pt_internal_medicine_and_geriatrics' => '内科与老年物理治疗',
			'colleges.departments.pt_womens_health' => '女性健康物理治疗',
			'colleges.departments.pt_surgery_and_integumentary' => '外科物理治疗',
			'colleges.departments.pt_orthopedics' => '骨科物理治疗',
			'colleges.departments.pt_neurology' => '神经物理治疗',
			'colleges.departments.pt_pediatrics' => '儿科物理治疗',
			'colleges.departments.artificial_biomedical_computing' => '人工智能生物医学计算',
			'colleges.departments.artificial_cybersecurity' => '人工智能网络安全',
			'colleges.departments.ai_and_data_science' => '人工智能与数据科学',
			'colleges.departments.ai_for_robotics' => '机器人人工智能',
			'colleges.departments.smart_systems' => '智能系统',
			'transcript.title' => '学术成绩单',
			'transcript.overview.gpa' => '累计 GPA',
			'transcript.overview.credits' => '已修学分',
			'transcript.overview.standing' => '学术状态',
			'transcript.overview.active' => '状态良好',
			'transcript.semester.fall' => '秋季学期',
			'transcript.semester.spring' => '春季学期',
			'transcript.semester.summer' => '夏季学期',
			'transcript.course.grade' => '成绩',
			'transcript.course.credits' => '学分',
			'transcript.course.status.completed' => '已完成',
			'transcript.course.status.transferred' => '转学分',
			'academic_progress.title' => '学习进度',
			'academic_progress.completion' => '学位完成度',
			'academic_progress.total_credits' => '总学分',
			'academic_progress.categories.university' => '大学要求',
			'academic_progress.categories.faculty' => '学院要求',
			'academic_progress.categories.major' => '专业要求',
			'academic_progress.categories.electives' => '选修课',
			'academic_progress.categories.university_name' => '荷鲁斯大学',
			'academic_progress.status.completed' => '已完成',
			'academic_progress.status.in_progress' => '进行中',
			'academic_progress.status.remaining' => '剩余',
			'academic_progress.status.requirement_met' => '要求已满足',
			'grades.title' => '学期成绩',
			'grades.grade_point' => '绩点',
			'grades.letter_grade' => '等第',
			'grades.gpa' => '学期 GPA',
			'grades.cumulative_gpa' => '累积绩点',
			'grades.credits' => '学分',
			'grades.summary' => '成绩总结',
			'subject_results.title' => '科目结果',
			'subject_results.midterm' => '期中',
			'subject_results.kFinal' => '期末',
			'subject_results.practical' => '实践',
			'subject_results.activities' => '平时活动',
			'subject_results.total' => '总分',
			'action_plan.title' => '学位行动计划',
			'action_plan.roadmap' => '课程路线图',
			'action_plan.year_1' => '大一',
			'action_plan.year_2' => '大二',
			'action_plan.year_3' => '大三',
			'action_plan.year_4' => '大四',
			'action_plan.status.planned' => '已规划',
			'action_plan.status.enrolled' => '已选课',
			'action_plan.status.passed' => '已通过',
			'action_plan.status.failed' => '未通过',
			'action_plan.status.withdrawn' => '已退课',
			'action_plan.status.unknown' => '状态不可用',
			'courses.title' => '我的课程',
			'courses.no_courses_available' => '暂无可用课程。',
			'courses.enrolled' => '已修',
			'courses.available' => '可选',
			'courses.instructor' => '讲师',
			'courses.schedule' => '安排',
			'course_workspace.course_day' => '课程日',
			'course_workspace.scheduled_session' => '排定课次',
			'course_workspace.choose_session' => '选择排定课次',
			'course_workspace.message_session_professor' => '联系本次课程的教师',
			'course_workspace.no_sessions' => '你在这一天没有被分配课次。',
			'course_workspace.session_time_zone' => '时间以开罗当地时间显示。',
			'course_workspace.session_not_started' => '课次开始后可登记考勤。',
			'course_workspace.overview' => '概览',
			'course_workspace.posts' => '帖子与公告',
			'course_workspace.materials' => '课程资料',
			'course_workspace.assignments' => '作业',
			'course_workspace.attendance' => '出勤',
			'course_workspace.grades' => '成绩',
			'course_workspace.schedule' => '课程安排',
			'course_workspace.exams' => '课程考试',
			'course_workspace.people' => '人员',
			'course_workspace.groups' => '小组与班级',
			'course_workspace.not_available' => '此课程区域在当前版本中不可用。',
			'course_workspace.access_denied' => '课程不可用，或您没有访问权限。',
			'course_workspace.no_announcements' => '此课程暂无公告。',
			'course_workspace.no_materials' => '此课程暂无资料。',
			'course_workspace.no_schedule' => '本学期没有安排课程会议。',
			'course_workspace.no_exams' => '本学期没有安排课程考试。',
			'course_workspace.upload_material' => '上传资料',
			'course_workspace.draft_folders' => '草稿文件夹',
			'course_workspace.new_folder' => '新建文件夹',
			'course_workspace.material_audience' => '受众',
			'course_workspace.material_audience_course' => '所有已选课学生',
			'course_workspace.material_choose_section' => '选择分班',
			'course_workspace.material_choose_group' => '选择小组',
			'course_workspace.material_choose_student' => '选择学生',
			'course_workspace.material_recipient_search' => '搜索符合条件的接收者',
			'course_workspace.material_clear_recipient' => '清除已选接收者',
			'course_workspace.material_selected_recipients' => ({required Object count}) => '已选接收者（${count}）',
			'course_workspace.material_no_matching_recipients' => '未找到符合条件的接收者',
			'course_workspace.material_inherited_audience' => '此文件夹继承其父文件夹的受众。',
			'course_workspace.material_restore_file' => '恢复文件',
			'course_workspace.material_replace_file' => '替换文件',
			'course_workspace.material_version_history' => '版本历史',
			'course_workspace.material_file_details' => '文件详情',
			'course_workspace.material_file_available' => '可用时间',
			'course_workspace.material_file_modified' => '最后修改时间',
			'course_workspace.material_file_scope_section' => '课程分班',
			'course_workspace.material_file_scope_group' => '注册组',
			'course_workspace.material_file_scope_student' => '选定的学生',
			'course_workspace.material_file_scope_private' => '仅上传者可见',
			'course_workspace.material_no_previous_versions' => '此文件没有早期版本。',
			'course_workspace.material_replace_help' => '选择格式相同的文件。验证完成后，原版本将移至存档。',
			'course_workspace.material_replace_same_format' => '请选择格式相同的替换文件。',
			'course_workspace.material_replace_video_pending' => '请选择继续或放弃此文件夹中另一项视频传输，然后再选择替换文件。',
			'course_workspace.material_restore_folder' => '恢复文件夹',
			'course_workspace.material_delete_notice' => '从课程资料和存档中删除此文件吗？',
			'course_workspace.material_assign_audience' => '指定受众',
			'course_workspace.material_find_folders' => '查找资料文件夹',
			'course_workspace.material_show_folder_grid' => '以网格显示文件夹',
			'course_workspace.material_show_folder_list' => '以列表显示文件夹',
			'course_workspace.material_find_content' => '查找文件和文件夹',
			'course_workspace.material_sort' => '排序资料',
			'course_workspace.material_filter' => '按文件类型筛选',
			'course_workspace.material_filter_all' => '所有文件类型',
			'course_workspace.material_filter_image' => '图片',
			_ => null,
		} ?? switch (path) {
			'course_workspace.material_filter_video' => '视频',
			'course_workspace.material_filter_document' => '文档',
			'course_workspace.material_search_empty' => '没有匹配的资料',
			'course_workspace.material_legacy_audience_note' => '请选择可以读取此文件夹及其子文件夹中已验证文件的人员。在指定受众之前，此文件夹保持私有。',
			'course_workspace.folder_name' => '文件夹名称',
			'course_workspace.no_draft_folders' => '此处没有草稿文件夹。',
			'course_workspace.draft_files' => '草稿文件',
			'course_workspace.no_draft_files' => '此文件夹中没有文件。',
			'course_workspace.rename_draft' => '重命名',
			'course_workspace.draft_move' => '移动',
			'course_workspace.draft_move_destination' => '选择目标位置',
			'course_workspace.draft_move_here' => '移动到这里',
			'course_workspace.draft_copy' => '复制',
			'course_workspace.draft_copy_here' => '复制到这里',
			'course_workspace.draft_copy_folder' => '复制文件夹',
			'course_workspace.draft_archive' => '归档',
			'course_workspace.draft_select_items' => '选择项目',
			'course_workspace.draft_cancel_selection' => '取消选择',
			'course_workspace.draft_show_archive' => '显示归档',
			'course_workspace.draft_show_active' => '显示未归档项目',
			'course_workspace.draft_archive_selected' => '归档所选项目',
			'course_workspace.draft_restore_selected' => '恢复所选项目',
			'course_workspace.draft_archive_empty' => '此处没有归档项目。',
			'course_workspace.draft_folder_copy_into_source' => '请选择此文件夹之外的位置。',
			'course_workspace.draft_folder_copy_limit' => '每次最多复制 200 个文件夹和 1,000 个文件。请选择更小的文件夹。',
			'course_workspace.draft_move_cycle' => '文件夹不能移动到自身或其子文件夹中。',
			'course_workspace.upload_draft_video' => '上传视频草稿',
			'course_workspace.choose_draft_video' => '选择 MP4 视频',
			'course_workspace.draft_video_size_error' => '请选择不超过 50 MiB 的视频。',
			'course_workspace.draft_video_format_error' => '请选择使用 H.264 编码的有效 MP4 视频。',
			'course_workspace.draft_video_discard' => '丢弃上传',
			'course_workspace.draft_video_discard_confirm' => '要永久丢弃此待处理的视频上传吗？',
			'course_workspace.draft_video_pause' => '暂停上传',
			'course_workspace.draft_video_resume' => '继续上传',
			'course_workspace.draft_video_reselect' => '重新选择原始 MP4 文件',
			'course_workspace.draft_video_source_changed' => '此文件与原始视频不同。请选择原始文件以继续上传。',
			'course_workspace.draft_video_verifying' => '正在验证视频…',
			'course_workspace.draft_search_files' => '查找草稿文件',
			'course_workspace.draft_close_search' => '关闭搜索与排序',
			'course_workspace.draft_clear_search' => '清除搜索',
			'course_workspace.draft_sort_files' => '排序草稿项目',
			'course_workspace.draft_sort_recent' => '最近更新',
			'course_workspace.draft_sort_title' => '标题',
			'course_workspace.draft_search_empty' => '没有匹配的草稿文件',
			'course_workspace.draft_sort_type' => '文件类型',
			'course_workspace.draft_sort_size' => '文件大小',
			'course_workspace.draft_sort_modified' => '修改日期',
			'course_workspace.draft_sort_created' => '创建日期',
			'course_workspace.draft_folder_search_empty' => '没有匹配的草稿文件夹',
			'course_workspace.draft_search_folders' => '查找草稿文件夹',
			'course_workspace.upload_draft_pdf' => '上传 PDF 草稿',
			'course_workspace.upload_draft_text' => '上传文本文档',
			'course_workspace.choose_draft_text' => '选择 TXT、CSV 或 Markdown',
			'course_workspace.material_batch_upload' => '上传多个文件',
			'course_workspace.material_batch_choose' => '选择图片、PDF 和文本文档',
			'course_workspace.material_batch_unsupported' => '此文件类型不支持批量上传。',
			'course_workspace.material_batch_uploaded' => '已上传',
			'course_workspace.material_batch_queued' => '等待上传',
			'course_workspace.material_batch_stop' => '上传完当前文件后停止',
			'course_workspace.material_batch_continue' => '继续上传剩余文件',
			'course_workspace.draft_text_format_error' => '请选择采用 UTF-8 编码的有效 TXT、CSV 或 Markdown 文档。',
			'course_workspace.draft_text_size_error' => '文本文档不得超过 512 KB。',
			'course_workspace.preview_draft_text' => '预览文本文档',
			'course_workspace.draft_text_preview_truncated' => '此处显示文档开头。请下载文档查看其余内容。',
			'course_workspace.draft_text_preview_empty' => '此预览中没有可见文本。',
			'course_workspace.choose_draft_pdf' => '选择 PDF',
			'course_workspace.draft_pdf_size_error' => '请选择不超过 5 MB 的非空 PDF 文件。',
			'course_workspace.draft_pdf_format_error' => '请选择有效的 PDF 文档。',
			'course_workspace.upload_draft_image' => '上传草稿图片',
			'course_workspace.choose_draft_image' => '选择 PNG、JPEG 或静态 WebP',
			'course_workspace.draft_image_size_error' => '请选择不超过 5 MB 的非空图片。',
			'course_workspace.draft_image_format_error' => '请选择有效的 PNG、JPEG 或静态 WebP 图像。',
			'course_workspace.folder_save_failed' => '无法创建文件夹。请检查名称后重试。',
			'course_workspace.legacy_scope_notice' => '这些现有管理页面使用您的教学档案范围，尚未按此课程筛选记录。',
			'course_workspace.course_enrollment_count' => ({required Object count}) => '本课程已注册学生（${count}）',
			'course_workspace.registered_section' => '我已注册的小组和班级',
			'course_workspace.exam_midterm' => '期中考试',
			'course_workspace.exam_final' => '期末考试',
			'course_workspace.exam_quiz' => '测验',
			'course_workspace.exam_makeup' => '补考',
			'course_workspace.exam_unknown' => '考试',
			'course_workspace.no_courses' => '目前没有可用于您账户的课程。',
			'course_workspace.s2_grades.intro' => '教师在本课程和学期内录入成绩。学生成绩将在后续 S2 阶段开放前保持不可用。',
			'course_workspace.s2_grades.not_configured' => '当前学期尚未为此课程设置评分上下文。',
			'course_workspace.s2_grades.permission_denied' => '您无权访问此评分上下文。',
			'course_workspace.s2_grades.load_error' => '无法加载成绩，请重试。',
			'course_workspace.s2_grades.draft' => '草稿',
			'course_workspace.s2_grades.submitted' => '已提交 — 编辑已锁定',
			'course_workspace.s2_grades.returned' => '已退回 — 可编辑',
			'course_workspace.s2_grades.published' => '已发布 — 编辑已锁定',
			'course_workspace.s2_grades.structure' => '评分结构',
			'course_workspace.s2_grades.component' => '项目',
			'course_workspace.s2_grades.maximum' => '最高分',
			'course_workspace.s2_grades.kind' => '项目类型',
			'course_workspace.s2_grades.standard' => '普通',
			'course_workspace.s2_grades.final_exam' => '期末考试',
			'course_workspace.s2_grades.add_component' => '添加项目',
			'course_workspace.s2_grades.update_component' => '保存项目',
			'course_workspace.s2_grades.delete_component' => '删除项目',
			'course_workspace.s2_grades.component_en' => '项目名称（英文）',
			'course_workspace.s2_grades.component_ar' => '项目名称（阿拉伯文）',
			'course_workspace.s2_grades.component_key' => '项目键',
			'course_workspace.s2_grades.order' => '显示顺序',
			'course_workspace.s2_grades.total' => '结构总分',
			'course_workspace.s2_grades.student_marks' => '学生成绩',
			'course_workspace.s2_grades.not_entered' => '未录入',
			'course_workspace.s2_grades.absent' => '期末考试缺席',
			'course_workspace.s2_grades.clear_absence' => '清除缺席记录',
			'course_workspace.s2_grades.save_marks' => '保存成绩',
			'course_workspace.s2_grades.submit' => '提交学业审核',
			'course_workspace.s2_grades.resubmit' => '重新提交学业审核',
			'course_workspace.s2_grades.submit_confirm' => '要提交此课程在本学期的所有成绩吗？提交后，教师将无法编辑成绩。',
			'course_workspace.s2_grades.cancel' => '取消',
			'course_workspace.s2_grades.confirm' => '确认提交',
			'course_workspace.s2_grades.incomplete' => '未完成 — 必须录入每项成绩，或记录经授权的期末考试缺席。',
			'course_workspace.s2_grades.ready' => '完整',
			'course_workspace.s2_grades.invalid' => '无效',
			'course_workspace.s2_grades.no_students' => '此课程和学期没有已批准的学生修读记录。',
			'course_workspace.s2_grades.student' => '学生',
			'course_workspace.s2_grades.marks_saved' => '成绩已由服务器保存。',
			'course_workspace.s2_grades.structure_saved' => '评分结构已保存。',
			'course_workspace.s2_grades.submitted_ok' => '成绩已提交，教学编辑已锁定。',
			'course_workspace.s2_grades.invalid_precision' => '最多允许两位小数。',
			'course_workspace.s2_grades.invalid_number' => '请输入不小于零且不超过项目最高分的有效成绩。',
			'course_workspace.s2_grades.server_error' => '无法保存。请检查权限和值，然后重新加载。',
			'course_workspace.s2_grades.reload' => '重新加载',
			'course_workspace.s2_grades.preview' => '服务器预览',
			'course_workspace.s2_grades.status' => '验证状态',
			'course_workspace.s2_grades.gpa_preview_notice' => '这是教师草稿预览，不是已发布的学生成绩。',
			'course_workspace.s2_grades.locked' => '此评分上下文为只读。',
			'course_workspace.s2_grades.no_context' => '此课程和学期尚未配置成绩。',
			'course_workspace.s2_grades.select_student' => '选择学生',
			'course_workspace.s2_grades.student_total' => '数值总分',
			'course_workspace.s2_grades.abs_status' => '已记录期末考试缺席',
			'course_workspace.s2_grades.future_student' => '已发布的学生成绩将在后续 S2 阶段开放。',
			'course_workspace.s2_grades.manage_structure' => '编辑结构',
			'course_workspace.s2_grades.enter_marks' => '录入成绩',
			'course_workspace.s2_grades.save' => '保存',
			'course_workspace.s2_grades.edit' => '编辑',
			'course_workspace.s2_grades.remove' => '移除',
			'course_workspace.s2_grades.not_classified' => '此分数的等级判定需要后续 S2 决策。',
			'course_workspace.s2_grades.batch_too_large' => '每次最多保存 500 条已更改成绩。',
			'course_workspace.s2_grades.manage_ta_access' => '管理助教权限',
			'course_workspace.s2_grades.no_assigned_tas' => '此课程和学期没有已分配的助教。',
			'course_workspace.s2_grades.ta_access_saved' => '助教项目权限已更新。',
			'course_workspace.open_material' => '打开文件',
			'course_workspace.preview_image' => '预览图片',
			'course_workspace.preview_pdf' => '预览 PDF',
			'course_workspace.pdf_preview_error' => '无法打开此 PDF。',
			'course_workspace.pdf_go_to_page' => '前往页面',
			'course_workspace.pdf_search' => '在 PDF 中搜索',
			'course_workspace.pdf_page_count' => ({required Object current, required Object total}) => '第 ${current} 页，共 ${total} 页',
			'course_workspace.pdf_zoom_in' => '放大',
			'course_workspace.pdf_zoom_out' => '缩小',
			'course_workspace.pdf_fit_page' => '适应页面',
			'course_workspace.pdf_fit_width' => '适应宽度',
			'course_workspace.pdf_no_match' => '此 PDF 中未找到匹配内容。',
			'course_workspace.pdf_invalid_input' => '请输入有效的值。',
			'course_workspace.preview_video' => '预览视频',
			'course_workspace.video_volume' => '视频音量',
			'course_workspace.video_exit_fullscreen' => '退出全屏',
			'course_workspace.download_material' => '下载文件',
			'course_workspace.file_action_failed' => '无法打开或下载此文件。请重试。',
			'schedule.title' => '课程表',
			'schedule.time' => '时间',
			'schedule.room' => '教室',
			'schedule.monday' => '星期一',
			'schedule.tuesday' => '星期二',
			'schedule.wednesday' => '星期三',
			'schedule.thursday' => '星期四',
			'schedule.friday' => '星期五',
			'schedule.saturday' => '星期六',
			'schedule.sunday' => '星期日',
			'schedule.instructor' => '讲师',
			'schedule.doctor' => '博士',
			'schedule.supervision' => '指导',
			'schedule.type_lecture' => '讲座',
			'schedule.type_section' => '小班课',
			'schedule.status_active' => '待开始',
			'schedule.status_started' => '正在进行',
			'schedule.status_cancelled' => '已取消',
			'schedule.status_online' => '在线',
			'schedule.status_substitute' => '代课',
			'schedule.morning' => '上午',
			'schedule.afternoon' => '下午',
			'schedule.evening' => '晚上',
			'schedule.all_periods' => '全部时段',
			'schedule.floor' => '楼层',
			'schedule.direction' => '方位',
			'schedule.east' => '东方',
			'schedule.west' => '西方',
			'schedule.south' => '南方',
			'schedule.north' => '北方',
			'schedule.no_lectures' => '未找到课程',
			'schedule.full_week' => '整周',
			'schedule.day_cards' => '每日卡片',
			'schedule.empty_day' => '没有课程或实践课',
			'schedule.daily_title' => '每日日程',
			'schedule.service_unavailable' => '课程表暂时不可用，请稍后重试。',
			'schedule.upcoming_exam' => '下一场考试',
			'exam_schedule.title' => '考试安排',
			'exam_schedule.date' => '日期',
			'exam_schedule.duration' => '时长',
			'exam_schedule.seat' => '座位号',
			'attendance.title' => '出勤统计',
			'attendance.page_scope' => '本页统计',
			'attendance.present' => '出勤',
			'attendance.absent' => '缺勤',
			'attendance.late' => '迟到',
			'attendance.ratio' => '出勤率',
			'attendance.subjects.ai' => '人工智能',
			'attendance.subjects.machine_learning' => '机器学习',
			'attendance.subjects.calculus' => '高级微积分',
			'attendance.subjects.ethics' => 'IT 道德',
			'attendance.excused' => '已请假',
			'attendance.unknown' => '不可用',
			'registration.title' => '选课注册',
			'registration.submit' => '提交注册',
			'registration.enrolled_credits' => '已修学分',
			'registration.step1_title' => '第 1 步：选择主要组',
			'registration.step1_subtitle' => '选择您本学期想要注册的主要小组。',
			'registration.group_label' => ({required Object group}) => '${group}组',
			'registration.main_cohort' => '主要队列注册',
			'registration.section_label' => ({required Object section}) => '${section}节',
			'registration.step2_title' => '第 2 步：选择子部分',
			'registration.step3_title' => '第三步：确认注册',
			'registration.labs_sessions' => '实验室和实践课程',
			'registration.step2_subtitle' => ({required Object group}) => '所选组：${group}。现在选择您的实用子部分。',
			'registration.credits_count' => ({required Object credits}) => '${credits}CR',
			'registration.semester' => '学期',
			'registration.review' => '回顾选择',
			'registration.section' => '部分',
			'registration.already_registered_title' => '已经注册！',
			'registration.group' => '团体',
			'registration.confirm_final' => '确认最终注册',
			'registration.back_home' => '返回首页',
			'registration.success_message' => ({required Object group, required Object section}) => '您已成功注册本学期。\n组：${group}|部分：${section}',
			'registration.auto_registered' => '自动注册的课程：',
			'registration.error_loading' => ({required Object error}) => '错误：${error}点击重试',
			'registration.registration_success' => '注册成功！',
			'payment.title' => '学费缴纳',
			'payment.outstanding' => '待缴余额',
			'payment.pay_now' => '立即支付',
			'payment.methods' => '支付方式',
			'payment.credit_debit' => '信用卡/借记卡',
			'payment.university_guaranteed' => '大学保证方法',
			'payment.fawry' => '福里/电子支付',
			'payment.bank_transfer' => '银行转账',
			'payment.currency' => ({required Object amount}) => '${amount}EGP',
			'invoices.title' => '账单',
			'invoices.history' => '支付历史',
			'invoices.unpaid' => '未付',
			'invoices.paid' => '已付',
			'invoices.date' => '日期',
			'invoices.amount' => '数量',
			'invoices.id' => '发票编号',
			'invoices.status' => '地位',
			'notifications.title' => '通知',
			'notifications.empty' => '无新通知',
			'support.title' => '支持与帮助',
			'support.contact_us' => '联系我们',
			'security.title' => '安全',
			'security.biometrics' => '生物识别',
			'security.sessions' => '活动会话',
			'tutorials.title' => '教程与指南',
			'forums.title' => '论坛',
			'forums.no_forums' => '暂无可用论坛。',
			'feed.likes' => '喜欢',
			'feed.hours_ago' => '几小时前',
			'feed.caption_sample' => '这是帖子的示例标题',
			'feed.title' => '动态',
			'feed.latestUpdates' => '最新动态',
			'feed.searchUnavailable' => '暂不支持搜索动态',
			'feed.filterUnavailable' => '暂不支持筛选动态',
			'feed.createPost' => '发布动态',
			'feed.addImage' => '添加图片',
			'feed.addVideo' => '添加视频',
			'feed.emptyTitle' => '暂无动态',
			'feed.emptyMessage' => '与大学社区分享第一条动态。',
			'feed.officialAnnouncement' => '官方公告',
			'feed.userFallback' => '用户',
			'feed.collegeFallback' => '学院',
			'feed.showMore' => '展开',
			'feed.showLess' => '收起',
			'feed.like' => '点赞',
			'feed.comment' => '评论',
			'feed.comments' => '条评论',
			'feed.commentCount' => ({required Object count}) => '评论：${count} 条',
			'feed.shareUnavailable' => '暂不支持分享',
			'feed.nonAuthorOptionsUnavailable' => '此动态的更多选项暂不可用。',
			'feed.share' => '分享',
			'feed.mediaUnavailable' => '媒体不可用',
			'feed.openMedia' => '打开媒体',
			'feed.deletePostTitle' => '删除动态？',
			'feed.deletePostConfirmation' => '确定要删除这条动态吗？',
			'feed.commentsTitle' => '评论',
			'feed.noComments' => '暂无评论',
			'feed.firstComment' => '来发表第一条评论吧。',
			'feed.addComment' => '添加评论',
			'feed.submitComment' => '发送评论',
			'feed.shareThoughts' => '与大学社区分享动态…',
			'feed.roleRector' => '校长',
			'feed.roleDean' => '院长',
			'feed.roleProfessor' => '教授',
			'feed.roleTa' => '助教',
			'feed.roleStudent' => '学生',
			'feed.postingAsAnnouncement' => '作为官方公告发布',
			'feed.publicAudience' => '公开',
			'feed.asCollege' => '以学院身份发布',
			'feed.mention' => '提及',
			'feed.chooseCollege' => '选择学院',
			'feed.department' => '院系',
			'feed.manualLinkHint' => '粘贴链接',
			'feed.contentHint' => '与大学社区分享动态…',
			'feed.addToPost' => '添加到动态',
			'feed.discardPostTitle' => '放弃动态？',
			'feed.discardPostMessage' => '您的草稿将丢失。',
			'feed.discardPostAction' => '放弃',
			'feed.invalidPostLink' => '请输入有效的 HTTP 或 HTTPS 链接。',
			'feed.postUploadFailed' => '无法上传媒体。请重试。',
			'feed.filterPhotos' => '照片',
			'feed.filterVideos' => '视频',
			'feed.filterLinks' => '链接',
			'feed.postMediaTooLarge' => '每个附件不得超过 15 MB。',
			'staff_ratings.experience_prompt' => ({required Object name}) => '您对 ${name} 的体验如何？',
			'staff_ratings.general_performance' => '综合表现',
			'staff_ratings.general_performance_help' => '教学风格、沟通和可联系性。',
			'staff_ratings.curriculum_quality' => '课程质量',
			'staff_ratings.curriculum_quality_help' => '材料更新、相关性和结构。',
			'staff_ratings.optional_comments' => '可选评论',
			'staff_ratings.comment_hint' => '分享更多详情……',
			'staff_ratings.rating_value' => ({required Object rating}) => '${rating} / 5',
			'professor.active_tas_count' => ({required Object count}) => '${count}主动 TA',
			'professor.uploaded_files_count' => ({required Object count}) => '${count}上传的文件',
			'professor.total_students_count' => ({required Object count}) => '${count}学生总数',
			'professor.welcome_back_name' => ({required Object name}) => '欢迎回来，${name}',
			'professor.weekly_slots_count' => ({required Object count}) => '${count}每周时段',
			'professor.select_all' => '选择全部',
			'professor.announcement_to' => ({required Object count}) => '向${count}公告',
			'professor.no_groups' => '没有可用的组',
			'professor.preparing_announcement' => '正在准备公告...',
			'professor.selected_count' => ({required Object count}) => '${count}已选择',
			'professor.activating' => ({required Object target}) => '激活：${target}',
			'professor.action_clicked' => ({required Object action}) => '点击：${action}',
			'professor.add_new_ta' => '添加新助教',
			'professor.deselect_all' => '取消全选',
			'professor.no_available_tas' => '没有可用的 TA',
			'professor.no_active_tas' => '没有活跃的 TA',
			'professor.added' => ({required Object name}) => '添加：${name}',
			'professor.removed' => ({required Object name}) => '删除：${name}',
			'professor.urgent' => '紧迫的',
			'professor.add' => '添加',
			'professor.joined' => ({required Object name}) => '加入：${name}',
			'professor.message' => '信息',
			'professor.walk_in' => '步入式',
			'professor.upload' => '上传',
			'professor.stats.groups' => '团体',
			'professor.stats.students' => '学生总数',
			'professor.stats.tas' => '助教',
			'professor.stats.rating' => '等级',
			'professor.stats.shared_files' => '共享文件',
			'professor.stats.office_hours' => '办公时间',
			'professor.join' => '加入',
			'professor.downloading' => '正在下载...',
			'professor.quick_actions.urgent' => '紧迫的',
			'professor.quick_actions.upload' => '上传',
			'professor.quick_actions.message' => '信息',
			'professor.quick_actions.action_clicked' => '点击',
			'professor.profile.urgent_announcements' => '紧急公告',
			'professor.profile.teaching_assistants' => '助教',
			'professor.profile.shared_resources' => '共享资源',
			'professor.profile.office_hours' => '办公时间',
			'roles.categories.academic_leadership' => '学术领导力',
			'roles.categories.teaching_staff' => '师资队伍',
			'roles.categories.student_affairs' => '学生事务',
			'roles.categories.facilities_security' => '设施与安全',
			'roles.categories.student_roles' => '学生角色',
			'roles.categories.external_roles' => '外部角色',
			'roles.names.dean' => '院长',
			'roles.names.academic_coordinator' => '学术协调员',
			'roles.names.rector' => '校长/主席',
			'roles.names.department_head' => '系主任',
			'roles.names.professor' => '教授/讲师',
			'roles.names.lecturer' => '讲师',
			'roles.names.teaching_assistant' => '助教',
			'roles.names.registrar_officer' => '登记官',
			'roles.names.academic_advisor' => '学术顾问',
			'roles.names.freshman' => '新生',
			'roles.names.dorm_supervisor' => '宿舍主管',
			'roles.names.student' => '学生',
			'roles.names.librarian' => '图书管理员',
			'roles.names.class_representative' => '班代表',
			'roles.names.parent' => '家长/监护人',
			'roles.names.security_officer' => '保安员',
			'roles.names.guest' => '客人',
			'roles.names.alumni' => '校友',
			'roles.names.recruiter' => '招聘人员',
			'roles.names.regular_student' => '普通学生',
			'roles.names.assistant_hod' => '院系副主任',
			'roles.descriptions.rector' => '大学校长拥有全面的学术监督权',
			'roles.descriptions.dean' => '学院/学院院长',
			'roles.descriptions.department_head' => '学术部门负责人',
			'roles.descriptions.academic_coordinator' => '协调学术课程和日程安排',
			'roles.descriptions.professor' => '教授和管理课程的教员',
			'roles.descriptions.lecturer' => '在没有完全教授特权的情况下教授课程',
			'roles.descriptions.teaching_assistant' => '协助教授进行评分、实验室和教程',
			'roles.descriptions.registrar_officer' => '管理学生入学和注册',
			'roles.descriptions.librarian' => '管理图书馆资源和资料',
			'roles.descriptions.regular_student' => '拥有所有标准学术特权的正式学生',
			'roles.descriptions.alumni' => '访问权限有限的毕业生',
			'roles.descriptions.class_representative' => '代表班级的学生领袖',
			'roles.descriptions.student' => '一般学生角色',
			'roles.descriptions.academic_advisor' => '指导学生完成学业规划',
			'roles.descriptions.security_officer' => '校园安全和访问控制',
			'roles.descriptions.parent' => '可以查看链接的学生进度和成绩',
			'roles.descriptions.freshman' => '系统访问权限有限的一年级学生',
			'roles.descriptions.dorm_supervisor' => '管理学生宿舍运营',
			'roles.descriptions.guest' => '具有最小访问权限的临时访客',
			'roles.descriptions.recruiter' => '外部招聘机构',
			'roles.descriptions.assistant_hod' => '协助学术院系主任',
			'academic.academic_progress' => '学业进步',
			'academic.university_requirements' => '大学要求',
			'academic.faculty_requirements' => '师资要求',
			'academic.major_requirements' => '主要要求',
			'academic.completed' => '完全的',
			'academic.remaining' => '其余的',
			'academic.grades_title' => '成绩',
			'academic.courses_title' => '我的课程',
			'academic.electives' => '选修课',
			'academic.action_plan_title' => '学位行动计划',
			'academic.attendance_title' => '出席率',
			'academic.schedule_title' => '日程',
			'academic.schedule_builder' => '编辑教学课表',
			'academic.all_students' => '所有学生',
			'academic.exam_schedule_title' => '考试时间表',
			'academic.tas' => '助教',
			'academic.subject_results_title' => '科目结果',
			'academic.office_hours' => '办公时间',
			'academic.no_groups' => '没有团体',
			'academic.groups' => '团体',
			'academic.chat' => '聊天',
			'academic.assignments' => '作业',
			'academic.courses' => '课程',
			'academic.view_all' => '查看全部',
			'academic.feedback' => '反馈',
			'academic.active' => '积极的',
			'academic.add_ta' => '添加助教',
			'academic.remove_ta' => '删除TA',
			'academic.inactive' => '不活跃',
			'academic.all' => '全部',
			'academic.urgent_announcement' => '紧急公告',
			'academic.send_message' => '发送消息',
			'academic.section' => '部分',
			'academic.manage_groups' => '管理群组',
			'academic.group_label' => '团体',
			'academic.upload_file' => '上传文件',
			'academic.manage_tas' => '助教任务分配',
			'academic.profile' => '轮廓',
			'academic.semester_grades' => '学期成绩',
			'academic.grade_summary' => '成绩总结',
			'academic.gpa' => '平均绩点',
			'academic.credits' => '学分',
			'academic.kFinal' => '期末考试',
			'academic.practical' => '实际的',
			'academic.total' => '全部的',
			'academic.midterm' => '期中考试',
			'academic.year_2' => '第二年',
			'academic.year_1' => '第一年',
			'academic.year_3' => '第三年',
			'academic.available' => '可用的',
			'academic.instructor' => '讲师',
			'academic.schedule_info' => '日程',
			'academic.time' => '时间',
			'academic.room' => '房间',
			'academic.enrolled' => '已注册',
			'academic.year_4' => '第四年',
			'academic.seat' => '座位',
			'academic.exam_date' => '考试日期',
			'academic.duration' => '期间',
			'academic.present' => '展示',
			'academic.absent' => '缺席的',
			'academic.late' => '晚的',
			'academic.ratio' => '比率',
			'academic.back' => '后退',
			'academic.no_data' => '无可用数据',
			'academic.no_reviews_yet' => '暂无评价',
			'academic.error' => '错误',
			'academic.search' => '搜索',
			'academic.retry' => '重试',
			'academic.cancel' => '取消',
			'academic.save' => '节省',
			'academic.loading' => '加载中...',
			'academic.delete' => '删除',
			'academic.filter' => '筛选',
			'academic.edit' => '编辑',
			'academic.confirm' => '确认',
			'academic.add' => '添加',
			'academic.remove' => '消除',
			'academic.close' => '关闭',
			'academic.academic_journey' => '学术之旅',
			'academic.academic_results' => '学业成绩',
			'academic.send' => '发送',
			'academic.academic_standing_excellent' => '出色的',
			'academic.add_new_ta' => '添加新助教',
			'academic.across_all_groups' => '跨所有群体',
			'academic.add_to_calendar' => '添加到日历',
			'academic.action_plan' => '学位行动计划',
			'academic.advanced_learning' => '进阶学习',
			'academic.advanced_mathematics' => '高等数学',
			'academic.advisor_assignment' => '顾问分配',
			'academic.added_successfully' => '添加成功',
			'academic.algorithms' => '算法',
			_ => null,
		} ?? switch (path) {
			'academic.artificial_intelligence' => '人工智能',
			'academic.are_you_sure_you_want_to_remov' => '您确定要删除该 TA 吗？',
			'academic.calculus_i' => '微积分一',
			'academic.clicked' => '点击',
			'academic.code_review' => '代码审查',
			'academic.completed_1' => '完全的',
			'academic.completion_rate' => '完成率',
			'academic.confirm_removal' => '确认删除',
			'academic.comp_organization' => '计算机组织',
			'academic.computer_programming' => '计算机编程',
			'academic.course_management' => '课程管理',
			'academic.credits_1' => '学分',
			'academic.coursework' => '课程作业',
			'academic.cs402_artificial_intelligence' => 'CS402 人工智能',
			'academic.cs410_computer_vision' => 'CS410 计算机视觉',
			'academic.cs405_machine_learning' => 'CS405 机器学习',
			'academic.cumulative_gpa' => '累积绩点',
			'academic.database_systems' => '数据库系统',
			'academic.data_structures' => '数据结构',
			'academic.d_mmmm' => 'MMMM',
			'academic.deep_learning' => '深度学习',
			'academic.days' => '天',
			'academic.english_composition' => '英语作文',
			'academic.ethics_in_it' => 'IT 道德',
			'academic.fall_2023' => '2023 年秋季',
			'academic.exam_schedule' => '考试时间表',
			'academic.field_internship' => '实地实习',
			'academic.file_title' => '文件标题',
			'academic.file_will_be_uploaded_to_cloud' => '文件将上传到云存储',
			'academic.final_exam' => '期末考试',
			'academic.foundational_skills' => '基础技能',
			'academic.general_physics' => '普通物理',
			'academic.graduation_progress' => '毕业进度',
			'academic.graduation_mastery' => '毕业精通',
			'academic.frontend_ui' => '前端用户界面',
			'academic.graduation_project' => '毕业设计',
			'academic.hall_1' => '1号馆',
			'academic.intro_to_ai' => '人工智能简介',
			'academic.hum210_professional_ethics' => 'HUM210 职业道德',
			'academic.hall_4' => '4号馆',
			'academic.hours' => '时间',
			'academic.intro_to_programming' => '编程入门',
			'academic.joined' => '已加入',
			'academic.lab_12' => '实验室12',
			'academic.lab_final' => '实验室决赛',
			'academic.lecture' => '演讲',
			'academic.lecture_hall_2' => '报告厅2',
			'academic.linear_algebra' => '线性代数',
			'academic.live' => '居住',
			'academic.machine_learning' => '机器学习',
			'academic.live_now' => '现在直播',
			'academic.mat301_advanced_calculus' => 'MAT301 高级微积分',
			'academic.members' => '会员',
			'academic.messages' => '留言',
			'academic.next_exam_in' => '下次考试时间',
			'academic.network_security' => '网络安全',
			'academic.no_available_tas_currently' => '目前没有可用的助教',
			'academic.no_exams_scheduled' => '本学期没有安排考试。',
			'academic.midterm_exam' => '期中考试',
			'academic.mins' => '分钟',
			'academic.mathematics' => '数学',
			'academic.no_tas_assigned_yet' => '尚未分配 TA',
			'academic.overall_attendance' => '整体出席率',
			'academic.overall_progress' => '总体进展',
			'academic.logic_design' => '逻辑设计',
			'academic.points' => '积分',
			'academic.performance_distribution' => '业绩分布',
			'academic.programming_basics' => '编程基础知识',
			'academic.prof_john_doe' => '约翰·多伊教授',
			'academic.progress' => '进步',
			'academic.psychology' => '心理学',
			'academic.quick_actions' => '快速行动',
			'academic.practical_project' => '实际项目',
			'academic.rank' => '秩',
			'academic.results_analysis' => '结果分析',
			'academic.registration_requests' => '注册请求',
			'academic.rating' => '等级',
			'academic.score' => '分数',
			'academic.sessions_this_week' => '本周会议',
			'academic.removed_successfully' => '删除成功',
			'academic.quiz_2' => '测验2',
			'academic.select_a_ta_from_the_list_to_a' => '从列表中选择要添加的 TA',
			'academic.quiz_1' => '测验 1',
			'academic.shared_files' => '共享文件',
			'academic.specialization_projects' => '专业化项目',
			'academic.sophomore' => '大二',
			'academic.spring_2024' => '2024 年春季',
			'academic.summer_2024' => '2024 年夏季',
			'academic.track_project_i' => '跟踪项目 I',
			'academic.students' => '学生',
			'academic.start_by_adding_the_first_ta_f' => '首先为您的课程添加第一个助教',
			'academic.ta_team_chat' => '助教团队聊天',
			'academic.total_students' => '学生总数',
			'academic.upload_files' => '上传文件',
			'academic.upload_new_file' => '上传新文件',
			'academic.type_a_message' => '输入消息...',
			'academic.web_programming' => '网页编程',
			'academic.urgent_news' => '紧急消息',
			'academic.upload' => '上传',
			'academic.uploaded_successfully' => '上传成功',
			'academic.reviews_unavailable' => '评价暂不可用',
			'academic.reviews_unavailable_description' => '教职员工评价功能暂未启用，未提交任何评价。',
			'academic.select_file' => '选择文件',
			'academic.upload_file_size_error' => '请选择不超过50 MB的非空文件。',
			'academic.upload_file_type_error' => '不支持此文件类型。请选择其他文件。',
			'enrollment.registration_title' => '课程注册',
			'enrollment.invoices_title' => '财务发票',
			'enrollment.advisor_approval' => '顾问批准',
			'enrollment.advisor' => '学术顾问',
			'enrollment.approve' => '批准',
			'enrollment.reject' => '拒绝',
			'enrollment.dean_assignment' => '院长顾问分配',
			'enrollment.payment_title' => '缴纳学费',
			'enrollment.pending' => '待办的',
			'enrollment.approved' => '得到正式认可的',
			'enrollment.rejected' => '被拒绝',
			'enrollment.student_name' => '学生姓名',
			'enrollment.student_id' => '学生证',
			'enrollment.college' => '大学',
			'enrollment.department' => '部门',
			'enrollment.semester' => '学期',
			'enrollment.credits' => '学分',
			'enrollment.group' => '团体',
			'enrollment.section' => '部分',
			'enrollment.status' => '地位',
			'enrollment.no_requests' => '没有找到请求',
			'enrollment.filter_rejected' => '被拒绝',
			'enrollment.search_students' => '搜索学生...',
			'enrollment.filter_approved' => '得到正式认可的',
			'enrollment.registration_date' => '报名日期',
			'enrollment.approve_all' => '批准全部',
			'enrollment.assign' => '分配',
			'enrollment.advisor_name' => '顾问姓名',
			'enrollment.filter_all' => '全部',
			'enrollment.unassign' => '取消分配',
			'enrollment.view_details' => '查看详情',
			'enrollment.unassigned' => '未分配',
			'enrollment.filter_pending' => '待办的',
			'enrollment.cancel' => '取消',
			'enrollment.save' => '节省',
			'enrollment.success_reject' => '注册被拒绝',
			'enrollment.success_approve' => '注册审核成功',
			'enrollment.success_assign' => '顾问分配成功',
			'enrollment.error_loading' => '加载数据时出错',
			'enrollment.assigned' => '已分配',
			'enrollment.invoice_amount' => '数量',
			'enrollment.invoice_status' => '地位',
			'enrollment.invoice_date' => '日期',
			'enrollment.invoice_id' => '发票编号',
			'enrollment.invoice_paid' => '有薪酬的',
			'enrollment.invoice_overdue' => '逾期',
			'enrollment.pay_now' => '立即付款',
			'enrollment.payment_method' => '付款方式',
			'enrollment.invoice_unpaid' => '未付',
			'enrollment.fawry' => '福里',
			'enrollment.credit_card' => '信用卡',
			'enrollment.payment_success' => '付款成功',
			'enrollment.bank_transfer' => '银行转账',
			'enrollment.payment_error' => '付款失败',
			'enrollment.outstanding_balance' => '未结余额',
			'enrollment.total_paid' => '总付费',
			'enrollment.no_invoices' => '没有找到发票',
			'enrollment.tuition_fee' => '学费',
			'enrollment.registration_fee' => '注册费',
			'enrollment.late_fee' => '滞纳金',
			'enrollment.academic_year' => '学年',
			'enrollment.submit_request' => '提交请求',
			'enrollment.total' => '全部的',
			'enrollment.semester_label' => ({required Object semester}) => '学期${semester}',
			'enrollment.all' => '全部',
			'enrollment.academic_advisor' => '学术顾问',
			'enrollment.request_submitted' => '请求提交成功',
			'enrollment.approved_1' => '得到正式认可的',
			'enrollment.retry' => '重试',
			'enrollment.approved_courses_registered' => '批准 - 注册课程',
			'enrollment.advisor_assignment' => _root.navigation.advisor_assignments,
			'enrollment.confirm_submit' => '确认并提交',
			'enrollment.cr' => 'CR',
			'enrollment.advisor_requestadvisorfullname' => ({required Object name}) => '顾问：${name}',
			'enrollment.advisor_updated_successfully' => '顾问更新成功',
			'enrollment.dormitory_fee' => '宿舍费',
			'enrollment.download' => '下载',
			'enrollment.failed_to_load_invoices' => '加载发票失败',
			'enrollment.exam_fee' => '考试费',
			'enrollment.error_loading_summary' => '加载摘要时出错',
			'enrollment.invoice_due_date' => ({required Object date}) => '到期日：${date}',
			'enrollment.financial_portal' => '金融门户',
			'enrollment.awaiting_advisor_review' => '等待顾问审核',
			'enrollment.choose_schedules' => '选择时间表',
			'enrollment.financial_summary' => '财务摘要',
			'enrollment.help' => '帮助',
			'enrollment.history' => '历史',
			'enrollment.library_fee' => '图书馆费',
			'enrollment.invoices' => '发票',
			'enrollment.manage_your_tuition_and_paymen' => '管理您的学费和付款',
			'enrollment.mmm_dd_yyyy' => '嗯 日、年',
			'enrollment.my_invoices' => '我的发票',
			'enrollment.no_advisor' => '无顾问',
			'enrollment.no_invoices_found' => '未找到发票',
			'enrollment.next_pick_schedules' => '下一页： 选择时间表',
			'enrollment.no_requests_found' => '未找到请求',
			'enrollment.no_schedules_available_for_thi' => '该课程没有可用的时间表',
			'enrollment.notes_optional' => '注释（可选）',
			'enrollment.edit_plan_note' => '编辑学习计划备注',
			'enrollment.plan_note_visibility' => '学生可在自己的学习计划中看到这条备注。',
			'enrollment.assigned_students' => '已分配的学生',
			'enrollment.no_students_found' => '没有找到学生',
			'enrollment.overdue' => '逾期',
			'enrollment.refunded' => '已退款',
			'enrollment.unknown_status' => '状态不可用',
			'enrollment.paid' => '有薪酬的',
			'enrollment.partial' => '部分的',
			'enrollment.other' => '其他',
			'enrollment.loading' => '加载中...',
			'enrollment.pay' => '支付',
			'enrollment.preparing_pdf_statement' => '正在准备 PDF 声明...',
			'enrollment.pending_review' => '待审核',
			'enrollment.registration_requests' => '注册请求',
			'enrollment.request_rejected' => '请求被拒绝',
			'enrollment.request_reviewed_at' => ({required Object value}) => '审核时间：${value}',
			'enrollment.remaining' => '其余的',
			'enrollment.reregister' => '重新注册',
			'enrollment.requested_courses' => '要求的课程',
			'enrollment.review_registration' => '审核注册',
			'enrollment.room' => '房间',
			'enrollment.sec' => '秒',
			'enrollment.select_the_subjects_you_want_t' => '选择您要报名的科目',
			'enrollment.review_final_timetable' => '审查最终时间表',
			'enrollment.selected_schedule_summary' => '选定的时间表摘要',
			'enrollment.semester_requestsemester' => ({required Object semester}) => '学期：${semester}',
			'enrollment.summaryoverduecount_overdue' => ({required Object count}) => '${count} 逾期',
			'enrollment.select_your_courses' => '选择您的课程',
			'enrollment.total_invoices' => '发票总数',
			'enrollment.sub' => '子',
			'enrollment.unassigned_only' => '仅未分配',
			'enrollment.unpaid' => '未付',
			'enrollment.withdrawn' => '撤回',
			'enrollment.you_have_successfully_register' => '您已成功注册课程！',
			'enrollment.your_account_is_clearnno_invoi' => '你的账目清清楚楚。没有找到发票。',
			'enrollment.no_schedules_available' => 'No schedules available',
			'enrollment.registration_success_message' => 'Registration successful!',
			'enrollment.advisor_name_label' => ({required Object name}) => 'Advisor: ${name}',
			'enrollment.semester_label_with_value' => ({required Object semester}) => 'Semester: ${semester}',
			'shared.no_notifications_yet' => '还没有通知',
			'shared.notifications_empty' => '没有新通知',
			'shared.notifications' => '通知',
			'shared.security_title' => '安全设置',
			'shared.fingerprint' => '指纹',
			'shared.biometrics_title' => '生物识别技术',
			'shared.face_id' => '人脸识别',
			'shared.enable_biometrics' => '启用生物识别技术',
			'shared.sessions_title' => '活跃会话',
			'shared.end_session' => '结束会议',
			'shared.current_session' => '当前会话',
			'shared.device' => '设备',
			'shared.end_all_sessions' => '结束所有会话',
			'shared.location' => '地点',
			'shared.last_active' => '最后活跃',
			'shared.contact_us' => '联系我们',
			'shared.email_us' => '给我们发电子邮件',
			'shared.whatsapp' => 'WhatsApp',
			'shared.call_us' => '致电我们',
			'shared.support_title' => '支持与帮助',
			'shared.tutorials_title' => '教程和指南',
			'shared.faq' => '常问问题',
			'shared.forums_title' => '论坛',
			'shared.report_issue' => '报告问题',
			'shared.create_post' => '创建帖子',
			'shared.search_forums' => '搜索论坛...',
			'shared.no_posts' => '没有找到帖子',
			'shared.placeholder_subtitle' => '此部分正在开发中',
			'shared.back' => '后退',
			'shared.placeholder_title' => '即将推出',
			'shared.under_development' => '该功能正在开发中',
			'shared.coming_soon' => '即将推出',
			'shared.retry' => '重试',
			'shared.transition_title' => '加载中...',
			'shared.error' => '错误',
			'shared.close' => '关闭',
			'shared.cancel' => '取消',
			'shared.confirm' => '确认',
			'shared.loading' => '加载中...',
			'shared.active_sessions' => '活跃会话',
			'shared.authentication' => '验证',
			'shared.delete' => '删除',
			'shared.save' => '节省',
			'shared.call_hotline' => '拨打热线',
			'shared.biometric_login' => '生物识别登录',
			'shared.change_password' => '更改密码',
			'shared.email_support' => '电子邮件支持',
			'shared.edit' => '编辑',
			'shared.device_management' => '设备管理',
			'shared.forums' => '论坛',
			'shared.financial_aid' => '经济援助',
			'shared.manage_logged_in_devices' => '管理登录设备',
			'shared.members' => '会员',
			'shared.logout' => '退出',
			'shared.please_wait' => '请稍等...',
			'shared.library' => '图书馆',
			'shared.protect_account_with_2fa' => '使用 2FA 保护帐户',
			'shared.security' => '安全',
			'shared.threads' => '线程数',
			'shared.student_affairs' => '学生事务',
			'shared.support' => '支持',
			'shared.this_feature_is_under_developm' => '该功能正在开发中',
			'shared.tutorials' => '教程',
			'shared.twofactor_auth' => '双因素身份验证',
			'shared.use_fingerprint_or_face_id' => '使用指纹或面容 ID',
			'shared.update_your_login_credentials' => '更新您的登录凭据',
			'shared.biometrics' => '生物识别技术',
			'shared.view_active_sessions' => '查看活动会话',
			'shared.sessions' => '会议',
			'shared.security_section' => '安全',
			'shared.support_section' => '支持',
			'shared.tutorials_section' => '教程',
			'shared.contact_us_section' => '联系我们',
			'shared.forums_section' => '论坛',
			'shared.security_access' => '安全访问',
			'shared.no_new_notifications' => '没有新通知',
			'shared.tutorial_guides.intro' => '选择以下区域以阅读指南并打开它。可用区域取决于你的账户权限。',
			'shared.tutorial_guides.feed' => '在动态中阅读帖子。打开帖子以查看评论。可用的发布操作取决于你的权限。',
			'shared.tutorial_guides.messages' => '打开消息以查看对话。选择一个对话以阅读历史记录并发送文字消息。',
			'shared.tutorial_guides.courses' => '打开课程并选择一门课程以进入其工作区。通过可用部分查看资料、课表和获准的课程活动。',
			'shared.tutorial_guides.university' => '打开大学以查找学术、学籍、财务和目录服务。可用服务和操作取决于你的权限。',
			'shared.tutorial_guides.more' => '打开个人资料 / 更多以查找账户、偏好设置和帮助。在外观中选择系统、浅色或深色，在语言中更改应用语言。',
			'shared.notifications_load_more' => '加载更多通知',
			'shared.notifications_retry' => '重新加载通知',
			'shared.notifications_update_failed' => '无法更新通知。请重试。',
			'students.department' => '部门',
			'students.student_name' => '学生姓名',
			'students.college' => '大学',
			'students.gpa' => '平均绩点',
			'students.student_id' => '学生证',
			'students.digital_id_title' => '数字身份证',
			'students.level' => '等级',
			'students.credits' => '学分',
			'students.verified' => '已验证',
			'students.university' => '荷鲁斯大学',
			'students.download_id' => '下载ID',
			'students.share_id' => '分享ID',
			'students.qr_code' => '二维码',
			'students.scan_to_verify' => '扫描验证',
			'students.classic_theme' => '经典的',
			'students.id_theme' => '身份主题',
			'students.gradient_theme' => '坡度',
			'students.holographic_theme' => '全息',
			'students.dark_matter_theme' => '暗物质',
			'students.aurora_theme' => '极光',
			'students.neon_pulse_theme' => '霓虹灯脉冲',
			'students.academic_section' => '学术的',
			'students.enrollment_section' => '注册',
			'students.utilities_section' => '公用事业',
			'students.transcript' => '成绩单',
			'students.progress' => '学业进步',
			'students.subject_results' => '科目结果',
			'students.grades' => '成绩',
			'students.courses' => '课程',
			'students.schedule' => '日程',
			'students.action_plan' => '学位计划',
			'students.attendance' => '出席率',
			'students.exam_schedule' => '考试时间表',
			'students.invoices' => '发票',
			'students.registration' => '登记',
			'students.payment' => '支付',
			'students.security' => '安全',
			'students.tutorials' => '教程',
			'students.forums' => '论坛',
			'students.support' => '支持',
			'students.notifications' => '通知',
			'students.digital_id' => '数字身份证',
			'students.no_lectures_today' => '今天没有讲座',
			'students.view_full_schedule' => '查看完整时间表',
			'students.quick_stats' => '快速统计',
			'students.gpa_label' => '平均绩点',
			'students.credits_label' => '学分',
			'students.level_label' => '等级',
			'students.all' => '全部',
			'students.upcoming_exams' => '即将举行的考试',
			'students.error' => '错误',
			'students.back' => '后退',
			'students.retry' => '重试',
			'students.active' => '积极的',
			'students.recent_grades' => '最近的成绩',
			'students.artificial_intelligence' => '人工智能',
			'students.access_logs' => '访问日志',
			'students.daily_schedule' => '每日日程',
			'students.download' => '下载',
			'students.copy' => '复制',
			'students.enrollment_finance' => '招生与财务',
			'students.horus_university_1' => '荷鲁斯大学',
			'students.academic' => '学术的',
			'students.horus_university' => '荷鲁斯大学',
			'students.id_no' => '身份证号码',
			'students.nfc_pass' => 'NFC通行证',
			'students.identity_active_secure' => '身份主动且安全',
			'students.offline_copy' => '离线复制',
			'students.send' => '发送',
			'students.loading' => '加载中...',
			'students.share_identity' => '分享身份',
			'students.settings' => '设置',
			'students.smart_digital_id' => '智能数字身份证',
			'students.id_unavailable' => '此账户暂无电子身份信息。',
			'students.student' => '学生',
			'students.status' => '地位',
			'students.utilities' => '公用事业',
			'students.scan_for_secure_access' => '扫描安全访问',
			'extracted.full_name' => '姓名',
			'extracted.personal_info' => '个人信息',
			'extracted.about_me' => '关于我',
			'extracted.account_info' => '账户信息',
			'extracted.national_id' => '国民身份证',
			'extracted.take_photo' => '拍照',
			'extracted.required' => '必需的',
			'extracted.save' => '节省',
			'extracted.email' => '电子邮件',
			'extracted.account_status' => '账户状态',
			'extracted.role' => '角色',
			'extracted.choose_from_gallery' => '从图库中选择',
			'extracted.phone_number' => '电话号码',
			'extracted.user' => '用户',
			'extracted.account' => '帐户',
			'extracted.appearance' => '外貌',
			'extracted.edit_profile' => '编辑个人资料',
			'extracted.save_changes' => '保存更改',
			'extracted.notifications' => '通知',
			'extracted.dark_mode' => '深色模式',
			'extracted.toggle_between_dark_and_light_mode' => '在深色和浅色模式之间切换',
			'extracted.about' => '关于',
			'extracted.send_password_recovery_link_to_your_emai' => '将密码恢复链接发送到您的电子邮件',
			'extracted.current_classic_design' => '当前： 经典设计',
			'extracted.active' => '积极的',
			'extracted.current_glass_design' => '当前： 玻璃设计',
			'extracted.language_region' => '语言及地区',
			'extracted.write_something_about_yourself' => '写一些关于你自己的事情...',
			'extracted.password_recovery' => '密码恢复',
			'extracted.update_your_personal_info_and_photo' => '更新您的个人信息和照片',
			'extracted.battery_saver_mode' => '省电模式',
			'extracted.kSwitch' => '转变',
			'extracted.notification_center' => '通知中心',
			'extracted.send_a_test_notification' => '发送测试通知',
			'extracted.change_profile_photo' => '更改个人资料照片',
			'extracted.ui_style' => '用户界面风格',
			'extracted.notifications_are_off' => '通知已关闭',
			'extracted.remove_photo' => '删除照片',
			'extracted.support_feedback' => '支持与反馈',
			'extracted.app_notifications' => '应用程序通知',
			'extracted.notifications_are_active' => '通知已激活',
			'extracted.app_language' => '应用程序语言',
			'extracted.support_center' => '支持中心',
			'extracted.send_feedback' => '发送反馈',
			'extracted.thank_you_for_your_support' => '感谢您的支持！ 🎉',
			'extracted.privacy_policy' => '隐私政策',
			'extracted.terms_and_rules_for_data_usage' => '数据使用条款和规则',
			'extracted.version_details_and_developer_info' => '版本详细信息和开发者信息',
			'extracted.email_support' => '电子邮件支持',
			'extracted.log_out' => '退出',
			'extracted.about_app' => '关于应用程序',
			'extracted.how_can_we_help_you' => '我们能为您提供什么帮助？',
			'extracted.call_hotline' => '拨打热线',
			'extracted.write_your_feedback_here' => '在这里写下您的反馈...',
			'extracted.submit_feedback' => '提交反馈',
			'extracted.add_department' => '添加部门',
			'extracted.students' => '学生',
			'extracted.departments' => '部门',
			'extracted.est' => '预计。',
			'extracted.department_name_ar' => '部门名称（AR）',
			'extracted.chat_with_us_on_whatsapp' => '通过 WhatsApp 与我们聊天',
			'extracted.thank_you_feedback_submitted' => '✅ 谢谢！已提交反馈。',
			'extracted.add_new_department' => '添加新部门',
			'extracted.your_support_matters' => '⭐ 您的支持很重要',
			'extracted.rate_the_app' => '评价应用程序',
			'extracted.test_notification' => '测试通知',
			'extracted.test_notification_sent' => '测试通知已发送！',
			'extracted.staff' => '职员',
			'extracted.add' => '添加',
			'extracted.building' => '建筑',
			'extracted.cancel' => '取消',
			'extracted.description' => '描述',
			'extracted.get_help_and_resolve_any_issues' => '获得帮助并解决任何问题',
			'extracted.disable_complex_visual_effects' => '禁用复杂的视觉效果',
			'extracted.view_all_your_notifications' => '查看您的所有通知',
			'extracted.your_opinion_helps_us_improve' => '您的意见有助于我们改进',
			'extracted.remove' => '消除',
			'extracted.asst' => '助理。',
			'extracted.share_your_thoughts_to_help_improve_the_' => '分享您的想法以帮助改进应用程序',
			'extracted.confirm_removal' => '确认删除',
			'extracted.roles_management' => '角色管理',
			'extracted.head' => '头',
			'extracted.custom' => '风俗',
			'extracted.create_role' => '创建角色',
			'extracted.no_results' => '没有结果',
			'extracted.merge_roles' => '合并角色',
			'extracted.assistant_head' => '副主任',
			'extracted.add_faculty_member' => '添加教员',
			'extracted.search_roles' => '搜索角色...',
			'extracted.add_staff' => '添加员工',
			'extracted.create' => '创造',
			'extracted.department_name_en' => '部门名称（英文）',
			'extracted.no_assistant_assigned' => '没有分配助理',
			'extracted.department_code' => '部门代码',
			'extracted.add_faculty' => '添加教师',
			'extracted.merge' => '合并',
			'extracted.remove_staff_fullname_from_this_departme' => ({required Object staff_fullName}) => '将${staff_fullName}从该部门中删除？',
			'extracted.no_faculty_members_assigned' => '没有分配教职人员',
			'extracted.create_a_new_role_or_merge_two_roles' => '创建新角色或合并两个角色',
			'extracted.could_not_load_custom_roles' => '无法加载自定义角色',
			'extracted.please_assign_an_assistant_head_for_the_' => '请指派一名部门助理主任',
			'extracted.category' => '类别',
			'extracted.make_sure_roles_table_exists_in_supabase' => '确保 Supabase 中存在“角色”表',
			'extracted.permissions' => '权限',
			'extracted.name_english' => '姓名（英文）',
			'extracted.role_created' => '角色已创建',
			_ => null,
		} ?? switch (path) {
			'extracted.description_arabic' => '说明（阿拉伯语）',
			'extracted.description_english' => '说明（英文）',
			'extracted.no_roles' => '没有角色',
			'extracted.merge_two_roles' => '合并两个角色',
			'extracted.create_new_role' => '创建新角色',
			'extracted.first_role' => '第一个角色',
			'extracted.name_arabic' => '姓名（阿拉伯语）',
			'extracted.second_role' => '第二个角色',
			'extracted.no_custom_roles_yet' => '还没有自定义角色',
			'extracted.edit_role' => '编辑角色',
			'extracted.delete_role' => '删除角色',
			'extracted.facilities' => '设施',
			'extracted.student_affairs' => '学生事务',
			'extracted.teaching' => '教学',
			'extracted.leadership' => '领导',
			'extracted.external' => '外部的',
			'extracted.quick_actions' => '快速行动',
			'extracted.delete' => '删除',
			'extracted.merged' => '合并',
			'extracted.user_details' => '用户详细信息',
			'extracted.verification' => '确认',
			'extracted.tags' => '标签',
			'extracted.danger_zone' => '危险区',
			'extracted.warning_level' => '警告级别',
			'extracted.activate' => '激活',
			'extracted.verified' => '已验证',
			'extracted.banned' => '禁止',
			'extracted.verify' => '核实',
			'extracted.unban' => '解禁',
			'extracted.permissions_1' => '权限：',
			'extracted.deactivate' => '停用',
			'extracted.unverify' => '取消验证',
			'extracted.delete_role_nameen_this_cannot_be_undone' => ({required Object role_nameEn}) => '删除“${role_nameEn}”？此操作无法撤消。',
			'extracted.role_updated' => '角色更新',
			'extracted.ban_management' => '禁令管理',
			'extracted.ban' => '禁止',
			'extracted.not_verified' => '未验证',
			'extracted.created' => '已创建',
			'extracted.current_level' => '当前级别',
			'extracted.no_tags_assigned' => '没有分配标签',
			'extracted.nationality' => '国籍',
			'extracted.add_tag' => '添加标签',
			'extracted.last_login' => '上次登录',
			'extracted.merged_role_name_arabic' => '合并的角色名称（阿拉伯语）',
			'extracted.merged_role_name_english' => '合并后的角色名称（英文）',
			'extracted.merged_permissions_preview' => '合并权限预览',
			'extracted.roles_merged_successfully' => '角色合并成功',
			'extracted.select_two_roles_to_combine_their_permis' => '选择两个角色来组合他们的权限',
			'extracted.ban_user' => '禁止用户',
			'extracted.permanently_delete' => '永久删除',
			'extracted.verify_account' => '验证账户',
			'extracted.unban_user_fullname' => ({required Object user_fullName}) => '解禁${user_fullName}？',
			'extracted.user_has_normal_access' => '用户可以正常访问',
			'extracted.soft_delete_deactivate' => '软删除（停用）',
			'extracted.remove_verification' => '删除验证',
			'extracted.not_banned' => '未禁止',
			'extracted.verify_user_fullname' => ({required Object user_fullName}) => '验证${user_fullName}',
			'extracted.account_verified' => '账户已验证',
			'extracted.user_banned' => '用户被禁止',
			'extracted.tag_name' => '标签名称',
			'extracted.warning_level_set_to_level' => ({required Object level}) => '警告级别设置为${level}',
			'extracted.tag_removed' => '标签已删除',
			'extracted.unban_user' => '解封用户',
			'extracted.ban_user_fullname_they_will_lose_system_' => ({required Object user_fullName}) => '禁止${user_fullName}？他们将失去系统访问权限。',
			'extracted.identity_not_yet_verified' => '身份尚未验证',
			'extracted.user_identity_has_been_verified' => '用户身份已验证',
			'extracted.remove_verification_from_user_fullname' => ({required Object user_fullName}) => '从${user_fullName}中删除验证？',
			'extracted.institution' => '机构',
			'extracted.user_cannot_access_the_system' => '用户无法访问系统',
			'extracted.exceeding' => '超越',
			'extracted.top_5' => '前 5%',
			'extracted.total' => '全部的',
			'extracted.grade' => '年级',
			'extracted.college_is_required' => '需要大学学历',
			'extracted.out_of_max' => ({required Object max}) => '超出${max}',
			'extracted.deactivate_user_fullname' => ({required Object user_fullName}) => '停用${user_fullName}',
			'extracted.select_college' => '选择学院',
			'extracted.select_department' => '选择部门',
			'extracted.department_is_required' => '部门为必填项',
			'extracted.permanently_delete_user_fullname_this_ca' => ({required Object user_fullName}) => '永久删除${user_fullName}？这无法撤销！',
			'extracted.soft_delete' => '软删除',
			'extracted.permanent_delete' => '永久删除',
			'extracted.system_appearance' => '跟随系统',
			'extracted.mark_all_as_read' => '全部标为已读',
			'extracted.read' => '已读',
			'extracted.unread' => '未读',
			'extracted.profile_saved_successfully' => '个人资料已保存。',
			'extracted.profile_photo_updated' => '头像已更新。',
			'extracted.remove_stafffullname_from_this_department' => ({required Object staff_fullName}) => '将${staff_fullName}从该部门中删除？',
			'extracted.delete_role_rolenameen_this_cannot_be_undone' => ({required Object role_nameEn}) => '删除“${role_nameEn}”？此操作无法撤消。',
			'extracted.verify_userfullname' => ({required Object user_fullName}) => '验证${user_fullName}',
			'extracted.remove_verification_from_userfullname' => ({required Object user_fullName}) => '从${user_fullName}中删除验证？',
			'extracted.ban_userfullname_they_will_lose_system_access' => ({required Object user_fullName}) => '禁止${user_fullName}？他们将失去系统访问权限。',
			'extracted.unban_userfullname' => ({required Object user_fullName}) => '解禁${user_fullName}？',
			'extracted.permanently_delete_userfullname_this_cannot_be_undone' => ({required Object user_fullName}) => '永久删除${user_fullName}？这无法撤销！',
			'extracted.deactivate_userfullname' => ({required Object user_fullName}) => '停用${user_fullName}',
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
			'extracted.announcements' => '公告',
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
			'extracted.about_college' => '关于学院',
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
			'messaging.gifs' => '动图',
			'messaging.voice_call' => '语音通话',
			'messaging.video_call' => '视频通话',
			'messaging.title' => '聊天',
			'messaging.no_conversations' => '你的对话会显示在这里。',
			'messaging.unavailable' => '此对话不可用，或你已不再是成员。',
			'messaging.no_messages' => '暂无消息，开始聊天吧。',
			'messaging.message_hint' => '输入消息',
			'messaging.send_failed' => '消息发送失败。请检查网络后重试。',
			'messaging.load_older' => '加载更早的消息',
			'messaging.refresh' => '刷新消息',
			'messaging.load_more' => '加载更多对话',
			'messaging.unread' => '未读',
			'messaging.you' => '你',
			'messaging.info_unavailable' => '会话信息不可用。',
			'messaging.participant_count' => ({required Object count}) => '成员：${count}',
			'messaging.new_message' => '新消息',
			'messaging.people_search' => '搜索学院成员',
			'messaging.people_role' => '角色',
			'messaging.people_all_roles' => '所有角色',
			'messaging.people_empty' => '没有符合搜索条件的合格学院成员。',
			'messaging.start_failed' => '无法开始对话，请重试。',
			'messaging.team_conversation' => '教学团队会话',
			'messaging.sent' => '已发送',
			'messaging.delivered' => '已送达',
			'messaging.edited' => '已编辑',
			'messaging.deleted_message' => '此消息已删除。',
			'messaging.attachment' => '附件',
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
			'messaging.emoji' => '表情符号',
			'messaging.outbox_title' => '待发送消息',
			'messaging.outbox_count' => ({required Object count}) => '待发送消息：${count}',
			'messaging.outbox_sending' => '正在发送…',
			'messaging.outbox_review' => '需要处理',
			'messaging.outbox_waiting' => '等待发送',
			'messaging.outbox_unavailable' => '待发送消息暂不可用，请重试。',
			'messaging.outbox_remove' => '移除本地项目',
			'messaging.outbox_remove_notice' => '之前的尝试可能已到达服务器。再次发送前请检查会话。',
			'messaging.outbox_empty' => '没有待发送消息',
			'messaging.presence.online' => '在线',
			'messaging.presence.away' => '离开',
			'messaging.presence.offline' => '离线',
			'messaging.presence.dnd' => '勿扰',
			'messaging.presence.invisible' => '隐身',
			'messaging.presence.settings' => '在线状态与隐私',
			'messaging.presence.show_online' => '显示在线状态',
			'messaging.presence.show_last_seen' => '显示最后在线时间',
			'messaging.presence.invisible_help' => '其他用户无法查看你的活动和最后在线时间。',
			'messaging.presence.dnd_help' => '消息和未读数量保持可用。非必要聊天提醒将静音。',
			'messaging.presence.duration' => '时长',
			'messaging.presence.minutes' => ({required Object count}) => '${count} 分钟',
			'messaging.presence.schedule' => '每日勿扰计划',
			'messaging.presence.start' => '开始时间',
			'messaging.presence.end' => '结束时间',
			'messaging.presence.timezone' => '时区（IANA，例如 UTC）',
			'messaging.presence.last_seen' => ({required Object time}) => '最后在线：${time}',
			'messaging.presence.clear_schedule' => '清除计划',
			'messaging.media.text_on_image' => '图片文字',
			'messaging.media.draw_image' => '在图片上绘画',
			'messaging.media.crop_image' => '裁剪图片',
			'messaging.media.crop_horizontal' => '水平裁剪',
			'messaging.media.crop_vertical' => '垂直裁剪',
			'messaging.media.edit_image' => '编辑图片',
			'messaging.media.apply_edits' => '应用编辑',
			'messaging.media.undo_edit' => '撤销编辑',
			'messaging.media.redo_edit' => '重做编辑',
			'messaging.media.rotate_image' => '顺时针旋转',
			'messaging.media.mirror_image' => '镜像图片',
			'messaging.media.crop_square' => '裁剪为正方形',
			'messaging.media.photos_videos' => '照片和视频',
			'messaging.media.documents' => '文档',
			'messaging.media.audio' => '音频',
			'messaging.media.hold_to_record' => '按住录制语音消息',
			'messaging.media.recording' => '正在录音',
			'messaging.media.recording_locked' => '录音已锁定',
			'messaging.media.swipe_guidance' => '向上滑动锁定 · 向左滑动取消',
			'messaging.media.lock_recording' => '锁定录音',
			'messaging.media.attach' => '添加媒体',
			'messaging.media.images' => '图片',
			'messaging.media.videos' => '视频',
			'messaging.media.files' => '文件和音频',
			'messaging.media.record_voice' => '语音消息',
			'messaging.media.caption' => '说明（可选）',
			'messaging.media.preview' => '附件预览',
			'messaging.media.preparing' => '正在准备…',
			'messaging.media.limits' => '最多10个文件，每个25 MB。浏览器上传中断后可能需要重新选择原始文件。',
			'messaging.media.selection_error' => '无法准备文件。请检查格式及25 MB大小限制，然后重试。',
			'messaging.media.size_label' => ({required Object size}) => '${size} MB',
			'messaging.media.duration' => ({required Object time}) => '${time} 秒',
			'messaging.media.play' => '播放',
			'messaging.media.pause' => '暂停',
			'messaging.media.resume' => '继续',
			'messaging.media.stop' => '停止',
			'messaging.media.seek' => '播放位置',
			'messaging.media.discard' => '丢弃',
			'messaging.media.start_recording' => '开始录音',
			'messaging.media.microphone_error' => '无法使用麦克风或录音功能。请检查权限后重试。',
			'messaging.media.uploading' => ({required Object name}) => '正在上传 ${name}',
			'messaging.media.processing' => '正在验证媒体…',
			'messaging.media.cancel_upload' => '停止上传',
			'messaging.media.reselect' => '选择原始文件',
			'messaging.media.missing_source' => '请选择原始文件以继续，或移除此待处理项目。',
			'messaging.media.download' => '下载',
			'messaging.media.share' => '分享文件',
			'messaging.media.export_notice' => '这会将私人副本导出到HORUS之外，无法撤销对该副本的访问权限。',
			'messaging.media.not_scanned' => '已检查文件类型。尚未配置恶意软件扫描。',
			'messaging.media.export_failed' => '无法导出文件。请检查访问权限后重试。',
			'messaging.media.document' => '文档',
			'messaging.media.camera' => '相机',
			'messaging.media.contact' => '联系人',
			'messaging.media.poll' => '投票',
			'messaging.media.event' => '活动',
			'messaging.media.new_sticker' => '新贴纸',
			'messaging.media.buffering' => '正在缓冲视频…',
			'messaging.media.buffered' => '已缓冲的媒体',
			'messaging.media.mute' => '静音',
			'messaging.media.unmute' => '取消静音',
			'messaging.media.fullscreen' => '全屏',
			'messaging.media.playback_timeout' => '媒体未能就绪。请检查网络连接后重试。',
			'messaging.media.playback_unsupported' => '此设备没有适用于该媒体的兼容解码器。',
			'messaging.media.playback_error' => '无法解码或播放此媒体。请重试或选择受支持的视频格式。',
			'messaging.media.permission_denied' => '麦克风权限被拒绝。请允许 HORUS 使用麦克风后重试。',
			'messaging.media.device_unavailable' => '没有可用的麦克风。请连接输入设备后重试。',
			'messaging.media.no_signal' => '未采集到麦克风信号。请检查硬件静音和所选输入设备，然后重新录制。',
			'messaging.media.recording_failed' => '录制意外停止。请检查麦克风后重试。',
			'messaging.media.format_unsupported' => '当前运行环境无法录制所需的音频格式。',
			'messaging.media.requesting_permission' => '正在等待麦克风权限和录制就绪…',
			'messaging.media.cancel_recording' => '取消录制',
			'messaging.media.attachment_unavailable' => '此分享功能尚未连接。未发送任何内容。',
			'messaging.media.camera_unavailable' => '此处无法使用相机拍摄。请通过“照片和视频”选择现有媒体。',
			'messaging.workspace.favorites' => '收藏',
			'messaging.workspace.groups' => '群组',
			'messaging.workspace.communities' => '社区',
			'messaging.workspace.my_communities' => '我的社区',
			'messaging.workspace.calls' => '通话',
			'messaging.workspace.new_call' => '新通话',
			'messaging.workspace.group_call' => '新群组通话',
			'messaging.workspace.call_link' => '发送通话链接',
			'messaging.workspace.new_group' => '创建群组',
			'messaging.workspace.new_community' => '创建社区',
			'messaging.workspace.name' => '名称',
			'messaging.workspace.description' => '描述',
			'messaging.workspace.members' => '成员',
			'messaging.workspace.manage_members' => '管理成员',
			'messaging.workspace.manage_groups' => '管理群组',
			'messaging.workspace.preview' => '本地预览 · 未发布',
			'messaging.workspace.no_calls' => '暂无通话记录',
			'messaging.workspace.no_communities' => '暂无社区',
			'messaging.workspace.no_favorites' => '会话收藏即将推出',
			'messaging.workspace.create_poll' => '创建投票',
			'messaging.workspace.question' => '问题',
			'messaging.workspace.option' => '答案选项',
			'messaging.workspace.add_option' => '添加选项',
			'messaging.workspace.poll_validation' => '请输入问题和至少两个不同的选项。',
			'messaging.workspace.publish' => '发布',
			'messaging.workspace.vote' => '投票',
			'messaging.workspace.paused' => '录音已暂停',
			'messaging.workspace.resume' => '继续录音',
			'messaging.workspace.view_once' => '查看一次',
			'messaging.workspace.privacy_unavailable' => '受保护的单次访问和过期功能尚不可用。此预览不会启用这些功能。',
			'messaging.workspace.select_messages' => '选择消息',
			'messaging.workspace.mute' => '静音通知',
			'messaging.workspace.disappearing' => '阅后即焚消息',
			'messaging.workspace.clear_chat' => '清空聊天',
			'messaging.workspace.delete_chat' => '删除聊天',
			'messaging.workspace.confirm_unavailable' => '此操作尚不可用。消息和成员关系不会更改。',
			'messaging.workspace.stickers' => '贴纸',
			'messaging.workspace.gifs' => '动图',
			'messaging.workspace.selected' => '已选消息',
			'messaging.workspace.choose_people' => '选择参与者',
			'messaging.workspace.no_people' => '暂无有权限的参与者',
			'messaging.workspace.call_link_help' => '准备通话链接。通话服务接入后即可生成链接。',
			'messaging.workspace.calls_help' => '通话服务尚未接入。不会生成通话记录或链接。',
			'messaging.workspace.community_help' => '集中管理群组。可在本地预览社区；发布功能即将推出。',
			'messaging.workspace.name_required' => '请输入名称。',
			'messaging.workspace.group_admin' => '群管理员',
			'messaging.workspace.conversation_menu' => '会话菜单',
			'messaging.workspace.group_details' => '群组详情',
			'messaging.workspace.report_conversation' => '举报会话',
			'messaging.workspace.poll_open' => '进行中的投票',
			'messaging.workspace.poll_closed' => '投票已关闭',
			'messaging.workspace.poll_expired' => '投票已过期',
			'messaging.workspace.playback_speed' => '播放速度',
			'messaging.workspace.more_media' => ({required Object count}) => '更多附件：${count}',
			'messaging.workspace.selection_count' => ({required Object count}) => '已选附件：${count}',
			'messaging.workspace.call_incoming' => '来电',
			'messaging.workspace.call_outgoing' => '去电',
			'messaging.workspace.call_missed' => '未接来电',
			'messaging.workspace.off' => '关闭',
			'messaging.workspace.one_day' => '24 小时',
			'messaging.workspace.one_week' => '7 天',
			'messaging.workspace.one_month' => '30 天',
			'messaging.workspace.quarter' => '90 天',
			'glass_ui.courses_title' => '每门课程，都是成长的空间。',
			'glass_ui.courses_subtitle' => '讲座、资料、教学团队与学习小组，尽在课程空间。',
			'glass_ui.university_title' => '大学生活，触手可及。',
			'glass_ui.university_subtitle' => '探索学院，查看学业进展并使用校园服务。',
			'glass_ui.feed_title' => '你的社区，承载你的志向。',
			'glass_ui.feed_subtitle' => '关注校园动态、分享知识、保持联系。',
			'glass_ui.weekly' => '每周',
			'glass_ui.daily' => '每日',
			'glass_ui.today' => '今天',
			'glass_ui.previous_week' => '上一周',
			'glass_ui.next_week' => '下一周',
			'glass_ui.show_password' => '显示密码',
			'glass_ui.hide_password' => '隐藏密码',
			'glass_ui.selected_count' => ({required Object count}) => '已选择 ${count} 项',
			'glass_ui.my_workspace' => '我的工作区',
			'glass_ui.directory' => '大学目录',
			'glass_ui.administration' => '管理工作区',
			'glass_ui.workspace_subtitle' => '所有学业服务集中于此。',
			'glass_ui.course_search' => '按课程名称或代码搜索',
			'glass_ui.no_search_results' => '没有符合搜索条件的课程。',
			'glass_ui.courses_intro' => '课程与学习内容，清晰有序。',
			'ui.welcome.horus' => 'HORUS',
			'ui.welcome.horus_university_egypt' => '荷鲁斯大学 — 埃及',
			'ui.welcome.horus_university' => '荷鲁斯大学',
			'ui.style.applying_classic_style' => '正在应用经典样式…',
			'ui.style.applying_glass_style' => '正在应用玻璃样式…',
			'ui.language_switch.arabic' => 'جاري التحويل للعربية...',
			'ui.language_switch.german' => 'Wechsel zu Deutsch...',
			'ui.language_switch.chinese' => '正在切换到中文...',
			'ui.language_switch.english' => 'Switching to English...',
			'ui.languages.english' => 'English',
			'ui.languages.arabic' => 'العربية',
			'ui.languages.german' => 'Deutsch',
			'ui.languages.chinese' => '中文',
			'ui.digital_id_card_back.encrypted_verification_system' => '加密验证系统',
			'ui.schedule_builder.b1_b2_b3' => 'B1, B2, B3',
			'ui.schedule_builder.schedule_builder_could_not_be_loaded' => '无法加载教学课表编辑器。',
			'ui.schedule_builder.priority_policy_is_unavailable' => '优先注册规则不可用。',
			'ui.schedule_builder.choose_an_available_time_slot' => '请选择可用时段。',
			'ui.schedule_builder.unable_to_verify_this_time_slot' => '无法验证此时段。',
			'ui.schedule_builder.the_schedule_item_could_not_be_saved' => '无法保存课表项目。',
			'ui.schedule_builder.the_schedule_item_could_not_be_removed' => '无法删除课表项目。',
			'ui.schedule_builder.choose_a_valid_opening_and_closing_time' => '请选择有效的开放和截止时间。',
			'ui.schedule_builder.registration_window_has_started' => '此选课时段已经开始，无法使用此操作修改。',
			'ui.schedule_builder.registration_window_prerequisite' => '保存选课时段前，请选择有效学期并发布优先级。',
			'ui.schedule_builder.registration_window_saved' => '注册时段已保存。',
			'ui.schedule_builder.the_registration_window_could_not_be_saved' => '无法保存注册时段。',
			'ui.schedule_builder.gpa_priority_policy_saved' => '绩点优先规则已保存。',
			'ui.schedule_builder.priority_policy_was_not_saved_check_gpa_and_offsets' => '优先规则未保存。请检查绩点和时间偏移。',
			'ui.schedule_builder.registration_priority_snapshot_published' => '注册优先级快照已发布。',
			'ui.schedule_builder.the_priority_snapshot_could_not_be_published' => '无法发布优先级快照。',
			'ui.schedule_builder.the_main_group_could_not_be_created' => '无法创建主组。',
			'ui.schedule_builder.timetable' => '课表',
			'ui.schedule_builder.registration_access' => '选课开放时段',
			'ui.schedule_builder.course' => '课程',
			'ui.schedule_builder.main_group' => '主组',
			'ui.schedule_builder.section_sub_section' => '分班 / 子分班',
			'ui.schedule_builder.all_sections_main_group_meeting' => '所有分班 / 主组课程',
			'ui.schedule_builder.day' => '日期',
			'ui.schedule_builder.activity' => '活动',
			'ui.schedule_builder.lab' => '实验',
			'ui.schedule_builder.tutorial' => '辅导课',
			'ui.schedule_builder.none' => '无',
			'ui.schedule_builder.building_campus' => '楼宇 / 校区',
			'ui.schedule_builder.room_hall_lab' => '房间 / 教室 / 实验室',
			'ui.schedule_builder.this_time_slot_is_available' => '此时段可用',
			'ui.schedule_builder.saving' => '正在保存…',
			'ui.schedule_builder.add_timetable_activity' => '添加课表活动',
			'ui.schedule_builder.published_timetable' => '已发布课表',
			'ui.schedule_builder.registration_window' => '选课开放时段',
			'ui.schedule_builder.college_wide_window' => '全学院注册时段',
			'ui.schedule_builder.window_for_your_assigned_course' => '所分配课程的注册时段',
			'ui.schedule_builder.department_window' => '系注册时段',
			'ui.schedule_builder.window_scope_course' => '注册范围课程',
			'ui.schedule_builder.applicable_scope' => '适用范围',
			'ui.schedule_builder.choose_opening_time' => '选择开放时间',
			'ui.schedule_builder.choose_closing_time' => '选择截止时间',
			'ui.schedule_builder.save_registration_window' => '保存选课时段',
			'ui.schedule_builder.college_gpa_priority_bands' => '学院绩点优先分段',
			'ui.schedule_builder.minimum_gpa' => '最低绩点',
			'ui.schedule_builder.opens_after_min' => '延迟开放（分钟）',
			'ui.schedule_builder.save_gpa_policy' => '保存绩点规则',
			'ui.schedule_builder.publish_semester_gpa_snapshot' => '发布学期绩点快照',
			'ui.schedule_builder.publish_once_at_the_approved_cutoff_before_opening_registration' => '请在注册开放前的批准截止时间发布一次。快照在该时段内保持不变。',
			'ui.schedule_builder.create_main_group' => '创建主组',
			'ui.schedule_builder.group_name' => '组名',
			'ui.schedule_builder.group_capacity' => '组容量',
			'ui.schedule_builder.sections_comma_separated' => '分班（用逗号分隔）',
			'ui.schedule_builder.section_seats_are_distributed_evenly_any_remainder_is_spread' => '名额在各分班间平均分配，余数按顺序分配。',
			'ui.schedule_builder.create_group' => '创建组',
			'ui.schedule_builder.all_group' => '全组',
			'ui.schedule_builder.available_time_slot' => '可用时间段',
			'ui.course_file_actions.file_launcher_unavailable' => '文件打开功能不可用。',
			'ui.registration.registration_could_not_be_loaded_try_again' => '无法加载注册信息，请重试。',
			'ui.registration.refreshing_registration_details' => '正在更新选课登记信息',
			'ui.registration.registration_details_could_not_be_refreshed' => '无法刷新注册详情。',
			'ui.registration.awaiting_tuition_payment' => '选课登记正在等待缴纳学费。',
			'ui.registration.paid_registration_pending' => '已收到付款，最终选课登记尚待完成。',
			'ui.registration.tuition_payment_under_review' => '学费付款正在审核中。',
			'ui.registration.registration_hold_expired' => '您的选课保留名额已过期。',
			'ui.registration.registration_confirmed_and_locked' => '注册已确认并锁定。',
			'ui.registration.registration_could_not_be_completed_refresh_and_review_your' => '无法完成注册，请刷新并检查所选课程。',
			_ => null,
		} ?? switch (path) {
			'ui.registration.registration_schedule_is_not_configured' => '尚未配置注册时间表。',
			'ui.registration.registration_closed' => '注册已关闭',
			'ui.registration.registration_open' => '注册已开放',
			'ui.registration.your_registration_is_confirmed_and_locked_for_this_semester' => '您本学期的注册已确认并锁定。',
			'ui.registration.choose_courses' => '选择课程',
			'ui.registration.one_group_for_all_selected_courses' => '所有所选课程使用同一组',
			'ui.registration.live_timetable_preview' => '实时课表预览',
			'ui.registration.select_courses_to_preview_the_timetable' => '选择课程以预览课表。',
			'ui.registration.no_published_timetable_is_available_for_this_combination_yet' => '此组合尚无已发布课表。',
			'ui.registration.published_timetable_conflict_registration_is_blocked_contact_academic_affairs' => '已发布课表存在冲突，注册已被阻止，请联系教务处。',
			'ui.registration.review_registration' => '检查注册',
			'ui.registration.confirmation_is_locked_until_the_server_authorized_priority_window' => '在服务器授权的优先时段开放前，确认功能处于锁定状态。',
			'ui.registration.review_before_confirming' => '确认前检查',
			'ui.registration.weekly_timetable' => '周课表',
			'ui.registration.back_to_edit' => '返回编辑',
			'ui.registration.confirming' => '正在确认…',
			'ui.registration.submit_registration' => '提交选课登记',
			'ui.registration.resolve_the_credit_capacity_or_timetable_requirement_before_confirmation' => '确认前请解决学分、容量或课表要求。',
			'ui.registration.your_gpa' => '您的绩点',
			'ui.registration.pending_publication' => '等待发布',
			'ui.registration.priority_tier' => '优先级',
			'ui.registration.opens' => '开放',
			'ui.registration.closes' => '截止',
			'ui.registration.class_activity' => '课堂',
			'ui.about.developed_and_led_by_axe_under_gt' => '由 GT 旗下 Axe 开发和领导',
			'ui.about.flutter_dart' => 'Flutter / Dart',
			'ui.about.supabase' => 'Supabase',
			'ui.about.copyright_2026_gt_all_rights_reserved' => '© 2026 GT。保留所有权利。',
			'ui.about.v1_0_0' => 'v1.0.0',
			'ui.horus_app.horus' => 'Horus',
			'ui.digital_id_theme_repository.applied_health_sciences' => '应用健康科学',
			'ui.digital_id_theme_repository.business_admin' => '工商管理',
			'ui.digital_id_theme_repository.dentistry' => '牙医学',
			'ui.digital_id_theme_repository.engineering' => '工程学',
			'ui.digital_id_theme_repository.fine_arts' => '美术',
			'ui.digital_id_theme_repository.human_medicine' => '临床医学',
			'ui.digital_id_theme_repository.languages_translation' => '语言与翻译',
			'ui.digital_id_theme_repository.pharmacy' => '药学',
			'ui.digital_id_theme_repository.physical_therapy' => '物理治疗',
			'ui.digital_id_theme_repository.medical_laboratories' => '医学检验',
			'ui.digital_id_theme_repository.radiology_imaging' => '放射与影像',
			'ui.digital_id_theme_repository.respiratory_care' => '呼吸治疗',
			'ui.digital_id_theme_repository.dental_prosthetics' => '口腔修复',
			'ui.digital_id_theme_repository.health_admin' => '卫生管理',
			'ui.digital_id_theme_repository.management' => '管理',
			'ui.digital_id_theme_repository.accounting_en' => '会计（英语）',
			'ui.digital_id_theme_repository.business_en' => '工商管理（英语）',
			'ui.digital_id_theme_repository.basic_dental_sciences' => '口腔基础医学',
			'ui.digital_id_theme_repository.clinical_sciences' => '临床科学',
			'ui.digital_id_theme_repository.oral_surgery' => '口腔外科',
			'ui.digital_id_theme_repository.orthodontics' => '正畸学',
			'ui.digital_id_theme_repository.periodontology' => '牙周病学',
			'ui.digital_id_theme_repository.endodontics' => '牙髓病学',
			'ui.digital_id_theme_repository.architecture' => '建筑学',
			'ui.digital_id_theme_repository.mechanical_eng' => '机械工程',
			'ui.digital_id_theme_repository.electrical_eng' => '电气工程',
			'ui.digital_id_theme_repository.ai_engineering' => '人工智能工程',
			'ui.digital_id_theme_repository.interior_design' => '室内设计',
			'ui.digital_id_theme_repository.furniture_design' => '家具设计',
			'ui.digital_id_theme_repository.graphic_arts' => '平面艺术',
			'ui.digital_id_theme_repository.animation' => '动画',
			'ui.digital_id_theme_repository.histology' => '组织学',
			'ui.digital_id_theme_repository.anatomy' => '解剖学',
			'ui.digital_id_theme_repository.physiology' => '生理学',
			'ui.digital_id_theme_repository.microbiology' => '微生物学',
			'ui.digital_id_theme_repository.forensic_medicine' => '法医学',
			'ui.digital_id_theme_repository.public_health' => '公共卫生',
			'ui.digital_id_theme_repository.english_program' => '英语专业',
			'ui.digital_id_theme_repository.german_program' => '德语专业',
			'ui.digital_id_theme_repository.chinese_program' => '汉语专业',
			'ui.digital_id_theme_repository.french_dept' => '法语系',
			'ui.digital_id_theme_repository.translation' => '翻译',
			'ui.digital_id_theme_repository.pharma_chemistry' => '药物化学',
			'ui.digital_id_theme_repository.pharmacology' => '药理学',
			'ui.digital_id_theme_repository.pharma_micro' => '药学微生物学',
			'ui.digital_id_theme_repository.pharma_tech' => '制药技术',
			'ui.digital_id_theme_repository.internal_medicine' => '内科学',
			'ui.digital_id_theme_repository.women_health' => '妇女健康',
			'ui.digital_id_theme_repository.surgery_derma' => '外科 / 皮肤科',
			'ui.digital_id_theme_repository.orthopedics' => '骨科学',
			'ui.digital_id_theme_repository.neurology' => '神经病学',
			'ui.digital_id_theme_repository.pediatrics' => '儿科学',
			'ui.digital_id_theme_repository.biomedical_computing' => '生物医学计算',
			'ui.digital_id_theme_repository.data_science' => '数据科学',
			'ui.digital_id_theme_repository.robotics' => '机器人学',
			'ui.formats.section_seats' => ({required Object value1, required Object value2}) => '${value1}（${value2} 个名额）',
			'ui.formats.duration_minutes' => ({required Object value}) => '${value} 分钟',
			'ui.formats.selected_time' => ({required Object value1, required Object value2}) => '已选：${value1}–${value2}',
			'ui.formats.opens_at' => ({required Object value}) => '开放：${value}',
			'ui.formats.closes_at' => ({required Object value}) => '截止：${value}',
			'ui.formats.priority_tier' => ({required Object value}) => '第 ${value} 级',
			'ui.formats.unavailable_time' => ({required Object value1, required Object value2}) => '不可用 · ${value1}–${value2}',
			'ui.formats.out_of' => ({required Object value}) => '满分 ${value}',
			'ui.formats.student_count' => ({required Object value}) => '${value} 名学生',
			'ui.formats.staff_action' => ({required Object value}) => '操作：${value}',
			'ui.formats.invoice_amount' => ({required Object value}) => '${value} 埃镑',
			'ui.formats.student_identifier' => ({required Object value}) => '编号：${value}',
			'ui.formats.file_size_bytes' => ({required Object value}) => '${value} 字节',
			'ui.formats.file_size_kibibytes' => ({required Object value}) => '${value} KiB',
			'ui.formats.balance_amount' => ({required Object value}) => '${value} 埃镑',
			'ui.formats.registration_window_date_time' => ({required Object date, required Object time}) => '${date} ${time}',
			'ui.formats.registration_opens_in' => ({required Object value}) => '注册将在 ${value} 后开放',
			'ui.formats.priority_opens_in' => ({required Object value}) => '优先注册将在 ${value} 后开放',
			'ui.formats.remaining_seats' => ({required Object value}) => '剩余 ${value} 个名额',
			'ui.formats.selected_credits' => ({required Object value1, required Object value2, required Object minimum}) => '已选学分：${value1} / ${value2}（最低 ${minimum}）',
			'ui.formats.semester_label' => ({required Object value}) => '学期：${value}',
			'ui.formats.selected_group_section' => ({required Object value1, required Object value2}) => '主组：${value1}  •  分班：${value2}',
			'ui.formats.allowed_credits' => ({required Object minimum, required Object maximum, required Object selected}) => '允许学分：${minimum}–${maximum}  •  已选：${selected}',
			'ui.formats.capacity_remaining' => ({required Object value1, required Object value2, required Object value3}) => '容量：${value1}/${value2}  •  剩余 ${value3} 个名额',
			'ui.formats.course_registration_summary' => ({required Object value1, required Object value2, required Object value3, required Object value4, required Object value5}) => '${value1} — ${value2}（${value3} 学分）· ${value4}/${value5}',
			'ui.formats.credit_hours' => ({required Object value}) => '${value} 学分',
			'ui.formats.prerequisite_required' => ({required Object value1, required Object value2}) => '🔒 先修要求：${value1} — ${value2}',
			'ui.formats.professor_name' => ({required Object value}) => '教师：${value}',
			'ui.formats.teaching_assistant_name' => ({required Object value}) => '助教：${value}',
			'ui.formats.system_alert' => ({required Object value}) => '系统警报：${value}',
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
			'ui.route_recovery.message' => '此链接需要从 Horus 内打开。',
			'ui.route_recovery.return_to_horus' => '返回 Horus',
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
			'academic_catalog.knowledge_areas' => '知识领域',
			'academic_catalog.practical_skills' => '实践技能',
			'academic_catalog.learning_activities' => '学习活动示例',
			'academic_catalog.career_directions' => '职业方向',
			'academic_catalog.educational_note' => 'HORUS 教育概览。这些主题介绍该学科，并非官方培养方案或就业保证。',
			'resource_errors.unauthorized' => '无法验证您的登录。请重新登录。',
			'resource_errors.forbidden' => '您没有执行此操作的权限。',
			'resource_errors.notFound' => '找不到请求的信息。',
			'resource_errors.validation' => '部分信息无效。请检查后重试。',
			'resource_errors.conflict' => '此更改与当前记录冲突。请刷新后重试。',
			'resource_errors.network' => '发生网络错误。请检查连接后重试。',
			'resource_errors.rateLimited' => '请求过多。请稍候重试。',
			'resource_errors.server' => '服务暂时不可用。请稍后重试。',
			'resource_errors.unknown' => '出现错误。请重试。',
			'resource_errors.invalid_repository' => ({required Object label}) => '无效的存储库${label}。',
			'resource_errors.invalid_limit' => '结果数量限制无效。',
			'resource_errors.invalid_page' => '分页范围无效。',
			'resource_errors.record_missing' => '找不到请求的记录。',
			'resource_errors.invalid_link_duration' => '文件链接有效期无效。',
			'resource_errors.course_file_unavailable' => '此课程文件不可用。',
			'resource_errors.upload_failed' => '无法完成文件上传。',
			'resource_errors.unknown_name' => '未知',
			'resource_errors.identifier_table' => '表',
			'resource_errors.identifier_filter_column' => '筛选列',
			'resource_errors.identifier_order_column' => '排序列',
			'resource_errors.identifier_storage_bucket' => '存储桶',
			'registration_failures.registrationClosed' => '注册已关闭。',
			'registration_failures.priorityWindowNotOpen' => '优先注册尚未开始。',
			'registration_failures.prerequisiteMissing' => '未满足必需的先修条件。',
			'registration_failures.belowMinimumCredits' => '已选学分低于规定的最低学分。',
			'registration_failures.belowPolicyMinimum' => ({required Object credits}) => '请至少选择 ${credits} 个学分。',
			'registration_failures.abovePolicyMaximum' => ({required Object credits}) => '最多可选 ${credits} 个学分。',
			'registration_failures.aboveMaximumCredits' => '所选课程超过您的学分上限。',
			'registration_failures.sectionFull' => '该班次已无剩余名额。',
			'registration_failures.groupMismatch' => '所选主组已不可用。',
			'registration_failures.sectionMismatch' => '所选班次已不可用。',
			'registration_failures.scheduleConflict' => '已发布的课表存在冲突。请联系教务处。',
			'registration_failures.alreadyRegistered' => '您本学期的注册已锁定。',
			'registration_failures.courseUnavailable' => '一个或多个所选课程不可用。',
			'registration_failures.unauthorized' => '请重新登录以继续。',
			'registration_failures.forbidden' => '您没有完成注册的权限。',
			'registration_failures.conflict' => '注册信息已更改。请刷新并检查您的选择。',
			'registration_failures.network' => '请检查连接后重试。',
			'registration_failures.unknown' => '无法完成注册。请重试。',
			'access.permission_requests' => '权限申请',
			'access.permission_requests_empty' => '你没有权限申请。',
			'access.permission_request_draft' => '草稿',
			'access.permission_request_submitted' => '已提交',
			'access.permission_request_withdrawn' => '已撤回',
			'access.permission_request_expired' => '已过期',
			'access.role_parent_add_for' => ({required Object role}) => '将 ${role} 添加为父角色',
			'access.role_parent_remove_for' => ({required Object role}) => '移除父角色 ${role}',
			'access.role_hierarchy' => '角色继承',
			'access.role_parent_empty' => '此权限域中没有符合条件的父角色。',
			'access.role_parent_inherited' => '已继承',
			'access.role_parent_add' => '添加父角色',
			'access.role_parent_remove' => '移除父角色',
			'access.role_catalog' => '角色目录',
			'access.role_catalog_empty' => '此权限域中没有角色定义。',
			'access.role_catalog_next' => '下一页',
			'access.role_catalog_previous' => '上一页',
			'access.role_catalog_active' => '启用',
			'access.role_catalog_inactive' => '停用',
			'access.transfer_title' => '平台所有权转让',
			'access.transfer_request' => '请求转让',
			'access.transfer_accept' => '接受所有权',
			'access.transfer_cancel' => '取消转让',
			'access.transfer_request_description' => '请输入预定接收者已验证的账户标识符。接收者必须通过身份验证器验证后接受请求。',
			'access.transfer_accept_description' => '接受后，你将成为系统所有者，原所有者的平台权限将被撤销。',
			'access.transfer_cancel_description' => '接收者将无法再接受此请求。',
			'access.transfer_account_id' => '接收者账户标识符',
			'access.transfer_account_invalid' => '请输入另一个账户的有效标识符。',
			'access.transfer_incoming' => '收到的转让',
			'access.transfer_outgoing' => '发出的转让',
			'access.transfer_pending' => '等待接收者',
			'access.transfer_accepted' => '已接受',
			'access.transfer_cancelled' => '已取消',
			'access.transfer_expired' => '已过期',
			'access.transfer_deadline' => ({required Object date}) => '${date} 到期',
			'access.verify_authenticator' => '验证身份验证器',
			'access.authenticator' => '身份验证器',
			'access.authenticator_code' => '身份验证器验证码',
			'access.no_verified_authenticator' => '此账户没有可用的已验证身份验证器。',
			'access.authenticator_failed' => '验证失败。请尝试新的验证码。',
			'access.create_role' => '创建角色',
			'access.create_role_inactive_description' => '新角色处于停用状态，直到另行批准并分配。',
			'access.technical_authority' => '技术权限',
			'access.academic_authority' => '学术权限',
			'access.role_domain' => '权限域',
			'access.role_code' => '角色标识符',
			'access.role_code_invalid' => '请输入以字母开头的 2 至 63 个小写字母、数字或下划线。请勿使用 system_owner。',
			'access.role_created' => '已创建停用的角色。',
			'access.role_step_up_required' => '创建角色需要最近通过身份验证器验证的会话。',
			'access.platform_authority' => '平台权限',
			'access.system_owner' => '系统所有者',
			'access.reviewer_requests' => '审核员申请',
			'access.no_reviewer_requests' => '您没有审核员申请。',
			'access.reviewer_request_pending' => '已提交审核',
			'access.reviewer_request_withdrawn' => '已撤回',
			'access.withdraw_title' => '撤回申请',
			'access.withdraw_confirmation' => '要撤回此审核员申请吗？',
			'access.withdraw_failed' => '撤回失败，请重试。',
			'access.previous_requests' => '上一页申请',
			'access.next_requests' => '下一页申请',
			'access.title' => '我的访问权限',
			'access.subtitle' => '您当前的账户角色和权限标识。',
			'access.roles_title' => '账户角色',
			'access.permissions_title' => '当前权限标识',
			'access.scope_title' => '访问权限的运作方式',
			'access.scope_description' => '账户角色和权限标识并不保证您可以访问所有记录。服务器会检查每项操作及其适用范围。正式的学术授权需要经过独立核验的机构证明。',
			'access.no_permissions' => '未返回此账户的权限标识。',
			'access.unavailable_title' => '账户访问信息不可用',
			'access.unavailable_description' => '账户信息必须完成加载，并通过当前的访问检查。',
			'academic_projects.workspace' => '学术项目',
			'academic_projects.new_project' => '新建项目',
			'academic_projects.edit_project' => '编辑草稿',
			'academic_projects.available' => '可选项目',
			'academic_projects.myTeams' => '我的团队',
			'academic_projects.invitations' => '邀请',
			'academic_projects.manage' => '管理项目',
			'academic_projects.search' => '搜索项目或课程',
			'academic_projects.project_kind' => '项目类型',
			'academic_projects.all_types' => '全部类型',
			'academic_projects.kind_course' => '课程项目',
			'academic_projects.kind_specialization' => '专业项目',
			'academic_projects.kind_graduation' => '毕业项目',
			'academic_projects.kind_general' => '通用项目',
			'academic_projects.study_level' => '年级',
			'academic_projects.team_size' => '团队人数',
			'academic_projects.same_section' => '同组同小班',
			'academic_projects.same_group' => '同组',
			'academic_projects.same_specialization' => '同专业',
			'academic_projects.same_college' => '同学院',
			'academic_projects.team_scope' => '组队资格',
			'academic_projects.team_rules' => '组队规则',
			'academic_projects.min_members' => '最少人数',
			'academic_projects.max_members' => '最多人数',
			'academic_projects.team_deadline' => '组队截止时间',
			'academic_projects.submission_deadline' => '提交截止时间',
			'academic_projects.opens_at' => '开放时间',
			'academic_projects.deadlines' => '日期与截止时间',
			'academic_projects.no_term' => '未配置有效学期。',
			'academic_projects.no_projects' => '没有可用项目。',
			'academic_projects.no_teams' => '暂无团队。',
			'academic_projects.no_invitations' => '暂无邀请。',
			'academic_projects.refresh' => '刷新',
			'academic_projects.expires' => '到期',
			'academic_projects.accept' => '接受',
			'academic_projects.decline' => '拒绝',
			'academic_projects.title_en' => '英文标题',
			'academic_projects.title_ar' => '阿拉伯语标题',
			'academic_projects.description' => '描述',
			'academic_projects.academic_scope' => '学术范围',
			'academic_projects.course' => '课程',
			'academic_projects.department' => '系',
			'academic_projects.program' => '专业',
			'academic_projects.all_programs' => '所有符合资格的专业',
			'academic_projects.requirements' => '要求与说明',
			'academic_projects.deliverables' => '交付成果',
			'academic_projects.deliverable_title' => '交付成果名称',
			'academic_projects.deliverable_type' => '交付类型',
			'academic_projects.type_text' => '文本',
			'academic_projects.type_link' => 'HTTPS 链接',
			'academic_projects.type_file' => '文件',
			'academic_projects.required_field' => '必填',
			'academic_projects.optional' => '可选',
			'academic_projects.add_deliverable' => '添加交付成果',
			'academic_projects.remove' => '移除',
			'academic_projects.rubric' => '评分标准',
			'academic_projects.criterion' => '评分项',
			'academic_projects.points' => '最高分',
			'academic_projects.add_criterion' => '添加评分项',
			'academic_projects.invalid_configuration' => '请检查范围、人数、分数与截止时间。',
			'academic_projects.save_draft' => '保存草稿',
			'academic_projects.project_details' => '项目详情',
			'academic_projects.publish' => '发布项目',
			'academic_projects.close_project' => '关闭项目',
			'academic_projects.cancel_project' => '取消项目',
			'academic_projects.confirm_action' => '确认后继续。',
			'academic_projects.none' => '无',
			'academic_projects.create_team' => '创建团队',
			'academic_projects.create_team_help' => '创建团队后，通过学号邀请符合资格的学生。',
			'academic_projects.team_registration_closed' => '组队已关闭。',
			'academic_projects.team_name' => '团队名称',
			'academic_projects.minimum_met' => '已达到最少人数。',
			'academic_projects.minimum_not_met' => '需要更多已接受邀请的成员。',
			'academic_projects.leader' => '队长',
			'academic_projects.transfer_leader' => '转让队长',
			'academic_projects.remove_member' => '移除成员',
			'academic_projects.invite_help' => '输入准确学号，以逗号或换行分隔。邀请不预留名额。',
			'academic_projects.student_numbers' => '学号',
			'academic_projects.send_invites' => '发送邀请',
			'academic_projects.invalid_student_numbers' => '请输入 1 至 20 个学号。',
			'academic_projects.team_full' => '团队人数已满。',
			'academic_projects.lock' => '确认并锁定团队',
			'academic_projects.disband' => '解散团队',
			'academic_projects.leave' => '退出团队',
			'academic_projects.revoke_invite' => '撤回邀请',
			'academic_projects.teams' => '团队',
			'academic_projects.submissions' => '提交记录',
			'academic_projects.no_submissions' => '暂无提交。',
			'academic_projects.submit' => '提交项目',
			'academic_projects.submit_revision' => '提交新版本',
			'academic_projects.version' => '版本',
			'academic_projects.grade' => '成绩',
			'academic_projects.review' => '评审提交',
			'academic_projects.feedback' => '反馈',
			'academic_projects.invalid_score' => '请输入允许范围内的分数。',
			'academic_projects.https_required' => '请输入有效的 HTTPS 链接。',
			'academic_projects.file_not_available' => '必需文件上传尚未启用。请联系项目导师。',
			'academic_projects.status_draft' => '草稿',
			'academic_projects.status_published' => '已发布',
			'academic_projects.status_closed' => '已关闭',
			'academic_projects.status_cancelled' => '已取消',
			'academic_projects.status_forming' => '组队中',
			'academic_projects.status_locked' => '已锁定',
			'academic_projects.status_submitted' => '已提交',
			'academic_projects.status_disbanded' => '已解散',
			'academic_projects.status_pending' => '待处理',
			'academic_projects.status_accepted' => '已接受',
			'academic_projects.status_declined' => '已拒绝',
			'academic_projects.status_revoked' => '已撤回或不再符合资格',
			'academic_projects.status_expired' => '已过期',
			'academic_projects.status_unavailable' => '学生不可用或不符合资格',
			'academic_projects.status_rate_limited' => '已达邀请限制',
			'registration_receipt.request_submitted' => '选课申请已提交',
			'registration_receipt.checking_request' => '正在确认申请是否收到，请勿重复提交。',
			'registration_receipt.schedule_confirmed' => '课表已确认',
			'registration_receipt.schedule_waiting_payment' => '课表选择正在等待账单付款。',
			'registration_receipt.schedule_payment_review' => '课表在付款审核完成前保持锁定。',
			'registration_receipt.schedule_finalization' => '已收到付款，等待最终确认课表。',
			'registration_receipt.schedule_hold_expired' => '课表预留已过期，现有申请仍锁定。',
			'registration_receipt.course_selection' => '课程选择',
			'registration_receipt.selection_locked' => '本学期已提交的选择已锁定。',
			'registration_receipt.timetable_selection' => '课表选择',
			'registration_receipt.hold_help' => '请联系教务部门处理现有账单及选课申请。',
			'registration_receipt.view_invoice' => '查看账单',
			'registration_receipt.check_status' => '检查选课状态',
			'registration_receipt.request_details' => '已提交的选课详情',
			'registration_receipt.credit_price' => '每学分费用',
			'registration_receipt.submitted_at' => '提交时间',
			'registration_receipt.hold_expires' => '预留到期时间',
			'registration_receipt.submitted_courses' => '已提交课程',
			_ => null,
		};
	}
}
