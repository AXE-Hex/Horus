import 'package:flutter/material.dart';
import 'package:horus/core/i18n/strings.g.dart';
import 'package:horus/core/theme/app_layout.dart';
import 'package:horus/core/theme/app_spacing.dart';
import 'package:horus/shared/layout/horus_page_scaffold.dart';
import 'package:horus/shared/widgets/app_card.dart';
import 'package:horus/shared/widgets/horus_app_bar.dart';

class PrivacyPolicyScreen extends StatelessWidget {
  const PrivacyPolicyScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final isArabic = t.$meta.locale.languageCode == 'ar';
    final sections = isArabic ? _arabicSections : _englishSections;
    return HorusPageScaffold(
      maxContentWidth: AppLayout.readingWidth,
      appBar: HorusAppBar(title: Text(t.settings.privacy_policy)),
      body: ListView(
        children: [
          Text(
            t.settings.last_updated_february_2026,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodySmall,
          ),
          const SizedBox(height: AppSpacing.lg),
          for (final section in sections) ...[
            HorusCard(
              margin: const EdgeInsets.only(bottom: AppSpacing.md),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    section['title']!,
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: AppSpacing.md),
                  Text(
                    section['content']!,
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                ],
              ),
            ),
          ],
          const SizedBox(height: AppSpacing.lg),
          Text(
            '© 2026 Horus University',
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodySmall,
          ),
        ],
      ),
    );
  }
}

const _englishSections = [
  {
    'title': 'Information We Collect',
    'content':
        'We collect personal information including your name, email address, student/staff ID, phone number, and academic records. This data is necessary to provide university services through the Horus Portal application.',
  },
  {
    'title': 'How We Use Your Data',
    'content':
        'Your information is used to: manage your academic records, facilitate course registration and enrollment, process financial transactions, send notifications about academic events, and provide access to university resources.',
  },
  {
    'title': 'Data Security',
    'content':
        'We implement industry-standard security measures including encryption, secure authentication via Supabase, and row-level security on all database tables. Your data is stored securely and access is restricted based on your role.',
  },
  {
    'title': 'Data Sharing',
    'content':
        'We do not sell or share your personal information with third parties. Your data may be shared with authorized university personnel (faculty, administration) only as necessary to provide academic services.',
  },
  {
    'title': 'Your Rights',
    'content':
        'You have the right to: view your personal data, request corrections, export your data, and request deletion of your account. Contact the university administration for any data-related requests.',
  },
  {
    'title': 'Contact Us',
    'content':
        'For privacy-related inquiries, contact us at: privacy@horus.edu.eg\nHorus University\nEl-Horreya, Cairo, Egypt',
  },
];

const _arabicSections = [
  {
    'title': 'المعلومات التي نجمعها',
    'content':
        'نجمع معلومات شخصية تشمل الاسم والبريد الإلكتروني ورقم الطالب/الموظف ورقم الهاتف والسجلات الأكاديمية. هذه البيانات ضرورية لتقديم خدمات الجامعة من خلال تطبيق بوابة حورس.',
  },
  {
    'title': 'كيف نستخدم بياناتك',
    'content':
        'تُستخدم معلوماتك لـ: إدارة سجلاتك الأكاديمية، تسهيل تسجيل المقررات والقبول، معالجة المعاملات المالية، إرسال إشعارات حول الأحداث الأكاديمية، وتوفير الوصول إلى موارد الجامعة.',
  },
  {
    'title': 'أمان البيانات',
    'content':
        'نطبق معايير أمان عالية تشمل التشفير والمصادقة الآمنة عبر Supabase وأمان مستوى الصفوف على جميع جداول قاعدة البيانات. يتم تخزين بياناتك بشكل آمن ويُقيّد الوصول بناءً على دورك.',
  },
  {
    'title': 'مشاركة البيانات',
    'content':
        'لا نبيع أو نشارك معلوماتك الشخصية مع أطراف خارجية. قد تتم مشاركة بياناتك مع موظفي الجامعة المخولين (الأساتذة، الإدارة) فقط حسب الضرورة لتقديم الخدمات الأكاديمية.',
  },
  {
    'title': 'حقوقك',
    'content':
        'لديك الحق في: عرض بياناتك الشخصية، طلب التصحيحات، تصدير بياناتك، وطلب حذف حسابك. تواصل مع إدارة الجامعة لأي طلبات متعلقة بالبيانات.',
  },
  {
    'title': 'تواصل معنا',
    'content':
        'للاستفسارات المتعلقة بالخصوصية، تواصل معنا على: privacy@horus.edu.eg\nجامعة حورس\nالحرية، القاهرة، مصر',
  },
];
