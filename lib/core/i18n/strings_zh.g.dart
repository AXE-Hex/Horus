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
	@override String get advisor_assignments => '导师分配';
	@override String get university_academic_records => '学业记录';
	@override String get university_finance => '财务';
	@override String get university_directory => '学院与院系';
	@override String get university_scheduling => '排课';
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
	@override String get credits => '制作人员';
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
	@override String get overview => '概览';
	@override String get posts => '帖子与公告';
	@override String get materials => '资料与文件';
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
	@override String get legacy_scope_notice => '这些现有管理页面使用您的教学档案范围，尚未按此课程筛选记录。';
	@override String get registered_section => '我已注册的小组和班级';
	@override String get exam_midterm => '期中考试';
	@override String get exam_final => '期末考试';
	@override String get exam_quiz => '测验';
	@override String get exam_makeup => '补考';
	@override String get exam_unknown => '考试';
	@override String get no_courses => '目前没有可用于您账户的课程。';
	@override late final _TranslationsCourseWorkspaceS2GradesZh s2_grades = _TranslationsCourseWorkspaceS2GradesZh._(_root);
	@override String get open_material => '打开文件';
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
	@override String get daily_title => '每日日程';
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
	@override String get transcript_title => '学术成绩单';
	@override String get grades_title => '成绩';
	@override String get courses_title => '我的课程';
	@override String get electives => '选修课';
	@override String get action_plan_title => '学位行动计划';
	@override String get attendance_title => '出席率';
	@override String get schedule_title => '日程';
	@override String get schedule_builder => '课表构建器';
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
	@override String get manage_tas => '管理助教';
	@override String get profile => '轮廓';
	@override String get semester_grades => '学期成绩';
	@override String get grade_summary => '成绩总结';
	@override String get gpa => '平均绩点';
	@override String get credits => '制作人员';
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
	@override String get credits_1 => '制作人员';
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
	@override String get no_exams_on_this_day => '这一天没有考试';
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
	@override String get credits => '制作人员';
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
	@override String get advisor_assignment => '顾问分配';
	@override String get confirm_submit => '确认并提交';
	@override String get cr => 'CR';
	@override String advisor_requestadvisorfullname({required Object name}) => '顾问：${name}';
	@override String get advisor_updated_successfully => '顾问更新成功';
	@override String get dormitory_fee => '宿舍费';
	@override String get download => '下载';
	@override String get failed_to_load_invoices => '加载发票失败';
	@override String get exam_fee => '考试费';
	@override String get error_loading_summary => '加载摘要时出错';
	@override String get due => '到期的';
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
	@override String get credits => '制作人员';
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
	@override String get credits_label => '制作人员';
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
	@override String remove_staff_fullname_from_this_departme({required Object staffFullName}) => '将${staffFullName}从该部门中删除？';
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
	@override String delete_role_nameen_this_cannot_be_undone({required Object roleNameEn}) => '删除“${roleNameEn}”？此操作无法撤消。';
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
	@override String unban_user_fullname({required Object userFullName}) => '解禁${userFullName}？';
	@override String get user_has_normal_access => '用户可以正常访问';
	@override String get soft_delete_deactivate => '软删除（停用）';
	@override String get remove_verification => '删除验证';
	@override String get not_banned => '未禁止';
	@override String verify_user_fullname({required Object userFullName}) => '验证${userFullName}';
	@override String get account_verified => '账户已验证';
	@override String get user_banned => '用户被禁止';
	@override String get tag_name => '标签名称';
	@override String warning_level_set_to_level({required Object level}) => '警告级别设置为${level}';
	@override String get tag_removed => '标签已删除';
	@override String get unban_user => '解封用户';
	@override String ban_user_fullname_they_will_lose_system_({required Object userFullName}) => '禁止${userFullName}？他们将失去系统访问权限。';
	@override String get identity_not_yet_verified => '身份尚未验证';
	@override String get user_identity_has_been_verified => '用户身份已验证';
	@override String remove_verification_from_user_fullname({required Object userFullName}) => '从${userFullName}中删除验证？';
	@override String get institution => '机构';
	@override String get user_cannot_access_the_system => '用户无法访问系统';
	@override String get exceeding => '超越';
	@override String get top_5 => '前 5%';
	@override String get total => '全部的';
	@override String get grade => '年级';
	@override String get college_is_required => '需要大学学历';
	@override String out_of_max({required Object max}) => '超出${max}';
	@override String deactivate_user_fullname({required Object userFullName}) => '停用${userFullName}';
	@override String get select_college => '选择学院';
	@override String get select_department => '选择部门';
	@override String get department_is_required => '部门为必填项';
	@override String permanently_delete_user_fullname_this_ca({required Object userFullName}) => '永久删除${userFullName}？这无法撤销！';
	@override String get soft_delete => '软删除';
	@override String get permanent_delete => '永久删除';
	@override String get system_appearance => '跟随系统';
	@override String get mark_all_as_read => '全部标为已读';
	@override String get read => '已读';
	@override String get unread => '未读';
	@override String get profile_saved_successfully => '个人资料已保存。';
	@override String get profile_photo_updated => '头像已更新。';
}

// Path: messaging
class _TranslationsMessagingZh extends TranslationsMessagingEn {
	_TranslationsMessagingZh._(TranslationsZh root) : this._root = root, super.internal(root);

	final TranslationsZh _root; // ignore: unused_field

	// Translations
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
	@override String get submit => '提交院长审核';
	@override String get resubmit => '重新提交院长审核';
	@override String get submit_confirm => '提交此课程和学期的全部成绩？提交后将锁定编辑，直到院长退回或发布。';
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

/// The flat map containing all translations for locale <zh>.
/// Only for edge cases! For simple maps, use the map function of this library.
///
/// The Dart AOT compiler has issues with very large switch statements,
/// so the map is split into smaller functions (512 entries each).
extension on TranslationsZh {
	dynamic _flatMapFunction(String path) {
		return switch (path) {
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
			'navigation.advisor_assignments' => '导师分配',
			'navigation.university_academic_records' => '学业记录',
			'navigation.university_finance' => '财务',
			'navigation.university_directory' => '学院与院系',
			'navigation.university_scheduling' => '排课',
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
			'grades.credits' => '制作人员',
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
			'courses.title' => '我的课程',
			'courses.no_courses_available' => '暂无可用课程。',
			'courses.enrolled' => '已修',
			'courses.available' => '可选',
			'courses.instructor' => '讲师',
			'courses.schedule' => '安排',
			'course_workspace.overview' => '概览',
			'course_workspace.posts' => '帖子与公告',
			'course_workspace.materials' => '资料与文件',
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
			'course_workspace.legacy_scope_notice' => '这些现有管理页面使用您的教学档案范围，尚未按此课程筛选记录。',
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
			'course_workspace.s2_grades.submit' => '提交院长审核',
			'course_workspace.s2_grades.resubmit' => '重新提交院长审核',
			'course_workspace.s2_grades.submit_confirm' => '提交此课程和学期的全部成绩？提交后将锁定编辑，直到院长退回或发布。',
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
			'schedule.daily_title' => '每日日程',
			'exam_schedule.title' => '考试安排',
			'exam_schedule.date' => '日期',
			'exam_schedule.duration' => '时长',
			'exam_schedule.seat' => '座位号',
			'attendance.title' => '出勤统计',
			'attendance.present' => '出勤',
			'attendance.absent' => '缺勤',
			'attendance.late' => '迟到',
			'attendance.ratio' => '出勤率',
			'attendance.subjects.ai' => '人工智能',
			'attendance.subjects.machine_learning' => '机器学习',
			'attendance.subjects.calculus' => '高级微积分',
			'attendance.subjects.ethics' => 'IT 道德',
			'attendance.excused' => '已请假',
			_ => null,
		} ?? switch (path) {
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
			'academic.academic_progress' => '学业进步',
			'academic.university_requirements' => '大学要求',
			'academic.faculty_requirements' => '师资要求',
			'academic.major_requirements' => '主要要求',
			'academic.completed' => '完全的',
			'academic.remaining' => '其余的',
			'academic.transcript_title' => '学术成绩单',
			'academic.grades_title' => '成绩',
			'academic.courses_title' => '我的课程',
			'academic.electives' => '选修课',
			'academic.action_plan_title' => '学位行动计划',
			'academic.attendance_title' => '出席率',
			'academic.schedule_title' => '日程',
			'academic.schedule_builder' => '课表构建器',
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
			'academic.manage_tas' => '管理助教',
			'academic.profile' => '轮廓',
			'academic.semester_grades' => '学期成绩',
			'academic.grade_summary' => '成绩总结',
			'academic.gpa' => '平均绩点',
			'academic.credits' => '制作人员',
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
			'academic.credits_1' => '制作人员',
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
			'academic.no_exams_on_this_day' => '这一天没有考试',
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
			'enrollment.credits' => '制作人员',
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
			'enrollment.advisor_assignment' => '顾问分配',
			'enrollment.confirm_submit' => '确认并提交',
			'enrollment.cr' => 'CR',
			'enrollment.advisor_requestadvisorfullname' => ({required Object name}) => '顾问：${name}',
			'enrollment.advisor_updated_successfully' => '顾问更新成功',
			'enrollment.dormitory_fee' => '宿舍费',
			'enrollment.download' => '下载',
			'enrollment.failed_to_load_invoices' => '加载发票失败',
			'enrollment.exam_fee' => '考试费',
			'enrollment.error_loading_summary' => '加载摘要时出错',
			'enrollment.due' => '到期的',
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
			_ => null,
		} ?? switch (path) {
			'enrollment.select_your_courses' => '选择您的课程',
			'enrollment.total_invoices' => '发票总数',
			'enrollment.sub' => '子',
			'enrollment.unassigned_only' => '仅未分配',
			'enrollment.unpaid' => '未付',
			'enrollment.withdrawn' => '撤回',
			'enrollment.you_have_successfully_register' => '您已成功注册课程！',
			'enrollment.your_account_is_clearnno_invoi' => '你的账目清清楚楚。没有找到发票。',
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
			'students.credits' => '制作人员',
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
			'students.credits_label' => '制作人员',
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
			'extracted.remove_staff_fullname_from_this_departme' => ({required Object staffFullName}) => '将${staffFullName}从该部门中删除？',
			'extracted.no_faculty_members_assigned' => '没有分配教职人员',
			'extracted.create_a_new_role_or_merge_two_roles' => '创建新角色或合并两个角色',
			'extracted.could_not_load_custom_roles' => '无法加载自定义角色',
			'extracted.please_assign_an_assistant_head_for_the_' => '请指派一名部门助理主任',
			'extracted.category' => '类别',
			'extracted.make_sure_roles_table_exists_in_supabase' => '确保 Supabase 中存在“角色”表',
			'extracted.permissions' => '权限',
			'extracted.name_english' => '姓名（英文）',
			'extracted.role_created' => '角色已创建',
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
			'extracted.delete_role_nameen_this_cannot_be_undone' => ({required Object roleNameEn}) => '删除“${roleNameEn}”？此操作无法撤消。',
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
			'extracted.unban_user_fullname' => ({required Object userFullName}) => '解禁${userFullName}？',
			'extracted.user_has_normal_access' => '用户可以正常访问',
			'extracted.soft_delete_deactivate' => '软删除（停用）',
			'extracted.remove_verification' => '删除验证',
			'extracted.not_banned' => '未禁止',
			'extracted.verify_user_fullname' => ({required Object userFullName}) => '验证${userFullName}',
			'extracted.account_verified' => '账户已验证',
			'extracted.user_banned' => '用户被禁止',
			'extracted.tag_name' => '标签名称',
			'extracted.warning_level_set_to_level' => ({required Object level}) => '警告级别设置为${level}',
			'extracted.tag_removed' => '标签已删除',
			'extracted.unban_user' => '解封用户',
			'extracted.ban_user_fullname_they_will_lose_system_' => ({required Object userFullName}) => '禁止${userFullName}？他们将失去系统访问权限。',
			'extracted.identity_not_yet_verified' => '身份尚未验证',
			'extracted.user_identity_has_been_verified' => '用户身份已验证',
			'extracted.remove_verification_from_user_fullname' => ({required Object userFullName}) => '从${userFullName}中删除验证？',
			'extracted.institution' => '机构',
			'extracted.user_cannot_access_the_system' => '用户无法访问系统',
			'extracted.exceeding' => '超越',
			'extracted.top_5' => '前 5%',
			'extracted.total' => '全部的',
			'extracted.grade' => '年级',
			'extracted.college_is_required' => '需要大学学历',
			'extracted.out_of_max' => ({required Object max}) => '超出${max}',
			'extracted.deactivate_user_fullname' => ({required Object userFullName}) => '停用${userFullName}',
			'extracted.select_college' => '选择学院',
			'extracted.select_department' => '选择部门',
			'extracted.department_is_required' => '部门为必填项',
			'extracted.permanently_delete_user_fullname_this_ca' => ({required Object userFullName}) => '永久删除${userFullName}？这无法撤销！',
			'extracted.soft_delete' => '软删除',
			'extracted.permanent_delete' => '永久删除',
			'extracted.system_appearance' => '跟随系统',
			'extracted.mark_all_as_read' => '全部标为已读',
			'extracted.read' => '已读',
			'extracted.unread' => '未读',
			'extracted.profile_saved_successfully' => '个人资料已保存。',
			'extracted.profile_photo_updated' => '头像已更新。',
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
			_ => null,
		};
	}
}
