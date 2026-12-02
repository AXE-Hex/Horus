import 'package:horus/core/theme/app_spacing.dart';
import 'package:horus/features/academic/academic.dart';
import 'package:horus/core/theme/horus_theme_extensions.dart';
import 'package:horus/core/theme/app_colors.dart';
import 'package:horus/core/router/back_navigation.dart';
import 'package:horus/features/colleges/presentation/legacy_college_data.dart';
import 'package:horus/core/auth/auth_provider.dart';
import 'package:horus/core/router/route_guard.dart';
import 'dart:math' as math;

import 'package:horus/core/i18n/strings.g.dart';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:horus/features/shared/presentation/widgets/glass_container.dart';
import 'package:horus/features/shared/presentation/widgets/glass_scaffold.dart';
import 'package:horus/features/students/presentation/themes/digital_id_theme_catalog.dart';
import 'package:horus/features/students/presentation/themes/digital_id_theme.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import 'package:flutter_riverpod/flutter_riverpod.dart';

part 'digital_id_screen_sections.dart';
part 'digital_id_card_interaction.dart';
part 'digital_id_card_front.dart';
part 'digital_id_card_patterns.dart';
part 'digital_id_card_back.dart';

class DigitalIDScreen extends ConsumerStatefulWidget {
  final Map<String, dynamic> studentData;

  const DigitalIDScreen({super.key, this.studentData = const {}});

  @override
  ConsumerState<DigitalIDScreen> createState() => _DigitalIDScreenState();
}

class _DigitalIDScreenState extends ConsumerState<DigitalIDScreen> {
  Map<String, dynamic> get _identityData {
    final auth = ref.watch(authControllerProvider);
    final profile = auth.profile;
    final summary = ref.watch(academicSummaryProvider).value;
    final college = ref
        .watch(legacyCollegeProvider(profile?.collegeId ?? ''))
        .value;
    final departments =
        ref
            .watch(legacyCollegeDepartmentsProvider(profile?.collegeId ?? ''))
            .value ??
        [];
    final department = departments
        .where((item) => item.id == profile?.departmentId)
        .firstOrNull;
    final isArabic = t.$meta.locale.languageCode == 'ar';
    return {
      'collegeName': isArabic ? college?.nameAr ?? '—' : college?.nameEn ?? '—',
      'specializationName': isArabic
          ? department?.nameAr ?? '—'
          : department?.nameEn ?? '—',
      'name': t.$meta.locale.languageCode == 'ar'
          ? (profile?.fullNameAr ?? profile?.fullName ?? '—')
          : (profile?.fullName ?? '—'),
      'id': profile?.studentId ?? '—',
      'college': profile?.collegeId ?? '',
      'specialization': profile?.departmentId,
      'gpa': summary?.gpa?.toStringAsFixed(2) ?? '—',
      'level': '—',
    };
  }

  String? _overrideCollegeId;
  String? _overrideSpecId;

  final List<Map<String, dynamic>> _collegesData = [
    {
      'id': 'applied_health',
      'icon': LucideIcons.stethoscope,
      'nameEn': t.reference_copy.identity.applied_health.name_en,
      'nameAr': t.reference_copy.identity.applied_health.name_ar,
      'departments': [
        {
          'id': 'medical_laboratories_technology',
          'nameEn':
              t.reference_copy.identity.medical_laboratories_technology.name_en,
          'nameAr':
              t.reference_copy.identity.medical_laboratories_technology.name_ar,
        },
        {
          'id': 'radiology_and_imaging_technology',
          'nameEn': t
              .reference_copy
              .identity
              .radiology_and_imaging_technology
              .name_en,
          'nameAr': t
              .reference_copy
              .identity
              .radiology_and_imaging_technology
              .name_ar,
        },
        {
          'id': 'respiratory_care_technology',
          'nameEn':
              t.reference_copy.identity.respiratory_care_technology.name_en,
          'nameAr':
              t.reference_copy.identity.respiratory_care_technology.name_ar,
        },
        {
          'id': 'dental_prosthetics_technology',
          'nameEn':
              t.reference_copy.identity.dental_prosthetics_technology.name_en,
          'nameAr':
              t.reference_copy.identity.dental_prosthetics_technology.name_ar,
        },
        {
          'id': 'health_administration_and_informatics_technology',
          'nameEn': t
              .reference_copy
              .identity
              .health_administration_and_informatics_technology
              .name_en,
          'nameAr': t
              .reference_copy
              .identity
              .health_administration_and_informatics_technology
              .name_ar,
        },
      ],
    },
    {
      'id': 'business',
      'icon': LucideIcons.briefcase,
      'nameEn': t.reference_copy.identity.business.name_en,
      'nameAr': t.reference_copy.identity.business.name_ar,
      'departments': [
        {
          'id': 'accounting',
          'nameEn': t.reference_copy.identity.accounting.name_en,
          'nameAr': t.reference_copy.identity.accounting.name_ar,
        },
        {
          'id': 'business_management',
          'nameEn': t.reference_copy.identity.business_management.name_en,
          'nameAr': t.reference_copy.identity.business_management.name_ar,
        },
        {
          'id': 'economics',
          'nameEn': t.reference_copy.identity.economics.name_en,
          'nameAr': t.reference_copy.identity.economics.name_ar,
        },
        {
          'id': 'marketing',
          'nameEn': t.reference_copy.identity.marketing.name_en,
          'nameAr': t.reference_copy.identity.marketing.name_ar,
        },
        {
          'id': 'accounting_english',
          'nameEn': t.reference_copy.identity.accounting_english.name_en,
          'nameAr': t.reference_copy.identity.accounting_english.name_ar,
        },
        {
          'id': 'business_english',
          'nameEn': t.reference_copy.identity.business_english.name_en,
          'nameAr': t.reference_copy.identity.business_english.name_ar,
        },
      ],
    },
    {
      'id': 'dentistry',
      'icon': LucideIcons.smile,
      'nameEn': t.reference_copy.identity.dentistry.name_en,
      'nameAr': t.reference_copy.identity.dentistry.name_ar,
      'departments': [
        {
          'id': 'basic_dental_sciences',
          'nameEn': t.reference_copy.identity.basic_dental_sciences.name_en,
          'nameAr': t.reference_copy.identity.basic_dental_sciences.name_ar,
        },
        {
          'id': 'basic_medical_clinical_sciences',
          'nameEn':
              t.reference_copy.identity.basic_medical_clinical_sciences.name_en,
          'nameAr':
              t.reference_copy.identity.basic_medical_clinical_sciences.name_ar,
        },
        {
          'id': 'oral_maxillofacial_surgery',
          'nameEn':
              t.reference_copy.identity.oral_maxillofacial_surgery.name_en,
          'nameAr':
              t.reference_copy.identity.oral_maxillofacial_surgery.name_ar,
        },
        {
          'id': 'orthodontics_pediatric_dentistry',
          'nameEn': t
              .reference_copy
              .identity
              .orthodontics_pediatric_dentistry
              .name_en,
          'nameAr': t
              .reference_copy
              .identity
              .orthodontics_pediatric_dentistry
              .name_ar,
        },
        {
          'id': 'periodontology_oral_medicine',
          'nameEn':
              t.reference_copy.identity.periodontology_oral_medicine.name_en,
          'nameAr':
              t.reference_copy.identity.periodontology_oral_medicine.name_ar,
        },
        {
          'id': 'prosthodontics',
          'nameEn': t.reference_copy.identity.prosthodontics.name_en,
          'nameAr': t.reference_copy.identity.prosthodontics.name_ar,
        },
        {
          'id': 'conservative_endodontics',
          'nameEn': t.reference_copy.identity.conservative_endodontics.name_en,
          'nameAr': t.reference_copy.identity.conservative_endodontics.name_ar,
        },
      ],
    },
    {
      'id': 'engineering',
      'icon': LucideIcons.wrench,
      'nameEn': t.reference_copy.identity.engineering.name_en,
      'nameAr': t.reference_copy.identity.engineering.name_ar,
      'departments': [
        {
          'id': 'architectural_engineering',
          'nameEn': t.reference_copy.identity.architectural_engineering.name_en,
          'nameAr': t.reference_copy.identity.architectural_engineering.name_ar,
        },
        {
          'id': 'basic_sciences_eng',
          'nameEn': t.reference_copy.identity.basic_sciences_eng.name_en,
          'nameAr': t.reference_copy.identity.basic_sciences_eng.name_ar,
        },
        {
          'id': 'civil_engineering',
          'nameEn': t.reference_copy.identity.civil_engineering.name_en,
          'nameAr': t.reference_copy.identity.civil_engineering.name_ar,
        },
        {
          'id': 'mechanical_engineering',
          'nameEn': t.reference_copy.identity.mechanical_engineering.name_en,
          'nameAr': t.reference_copy.identity.mechanical_engineering.name_ar,
        },
        {
          'id': 'electrical_engineering',
          'nameEn': t.reference_copy.identity.electrical_engineering.name_en,
          'nameAr': t.reference_copy.identity.electrical_engineering.name_ar,
        },
        {
          'id': 'artificial_intelligence_engineering',
          'nameEn': t
              .reference_copy
              .identity
              .artificial_intelligence_engineering
              .name_en,
          'nameAr': t
              .reference_copy
              .identity
              .artificial_intelligence_engineering
              .name_ar,
        },
      ],
    },
    {
      'id': 'fine_arts',
      'icon': LucideIcons.palette,
      'nameEn': t.reference_copy.identity.fine_arts.name_en,
      'nameAr': t.reference_copy.identity.fine_arts.name_ar,
      'departments': [
        {
          'id': 'interior_design_architecture',
          'nameEn':
              t.reference_copy.identity.interior_design_architecture.name_en,
          'nameAr':
              t.reference_copy.identity.interior_design_architecture.name_ar,
        },
        {
          'id': 'furniture_design_production',
          'nameEn':
              t.reference_copy.identity.furniture_design_production.name_en,
          'nameAr':
              t.reference_copy.identity.furniture_design_production.name_ar,
        },
        {
          'id': 'graphic_digital_arts',
          'nameEn': t.reference_copy.identity.graphic_digital_arts.name_en,
          'nameAr': t.reference_copy.identity.graphic_digital_arts.name_ar,
        },
        {
          'id': 'animation_multimedia',
          'nameEn': t.reference_copy.identity.animation_multimedia.name_en,
          'nameAr': t.reference_copy.identity.animation_multimedia.name_ar,
        },
      ],
    },
    {
      'id': 'medicine',
      'icon': LucideIcons.heartPulse,
      'nameEn': t.reference_copy.identity.medicine.name_en,
      'nameAr': t.reference_copy.identity.medicine.name_ar,
      'departments': [
        {
          'id': 'medical_education',
          'nameEn': t.reference_copy.identity.medical_education.name_en,
          'nameAr': t.reference_copy.identity.medical_education.name_ar,
        },
        {
          'id': 'histology_cell_biology',
          'nameEn': t.reference_copy.identity.histology_cell_biology.name_en,
          'nameAr': t.reference_copy.identity.histology_cell_biology.name_ar,
        },
        {
          'id': 'human_anatomy_embryology',
          'nameEn': t.reference_copy.identity.human_anatomy_embryology.name_en,
          'nameAr': t.reference_copy.identity.human_anatomy_embryology.name_ar,
        },
        {
          'id': 'medical_physiology',
          'nameEn': t.reference_copy.identity.medical_physiology.name_en,
          'nameAr': t.reference_copy.identity.medical_physiology.name_ar,
        },
        {
          'id': 'medical_microbiology_immunology',
          'nameEn':
              t.reference_copy.identity.medical_microbiology_immunology.name_en,
          'nameAr':
              t.reference_copy.identity.medical_microbiology_immunology.name_ar,
        },
        {
          'id': 'forensic_medicine_toxicology',
          'nameEn':
              t.reference_copy.identity.forensic_medicine_toxicology.name_en,
          'nameAr':
              t.reference_copy.identity.forensic_medicine_toxicology.name_ar,
        },
        {
          'id': 'community_medicine_public_health',
          'nameEn': t
              .reference_copy
              .identity
              .community_medicine_public_health
              .name_en,
          'nameAr': t
              .reference_copy
              .identity
              .community_medicine_public_health
              .name_ar,
        },
        {
          'id': 'biochemistry',
          'nameEn': t.reference_copy.identity.biochemistry.name_en,
          'nameAr': t.reference_copy.identity.biochemistry.name_ar,
        },
        {
          'id': 'pathology',
          'nameEn': t.reference_copy.identity.pathology.name_en,
          'nameAr': t.reference_copy.identity.pathology.name_ar,
        },
      ],
    },
    {
      'id': 'linguistics',
      'icon': LucideIcons.languages,
      'nameEn': t.reference_copy.identity.linguistics.name_en,
      'nameAr': t.reference_copy.identity.linguistics.name_ar,
      'departments': [
        {
          'id': 'english_program',
          'nameEn': t.reference_copy.identity.english_program.name_en,
          'nameAr': t.reference_copy.identity.english_program.name_ar,
        },
        {
          'id': 'german_program',
          'nameEn': t.reference_copy.identity.german_program.name_en,
          'nameAr': t.reference_copy.identity.german_program.name_ar,
        },
        {
          'id': 'chinese_program',
          'nameEn': t.reference_copy.identity.chinese_program.name_en,
          'nameAr': t.reference_copy.identity.chinese_program.name_ar,
        },
        {
          'id': 'french_department',
          'nameEn': t.reference_copy.identity.french_department.name_en,
          'nameAr': t.reference_copy.identity.french_department.name_ar,
        },
        {
          'id': 'translation_department',
          'nameEn': t.reference_copy.identity.translation_department.name_en,
          'nameAr': t.reference_copy.identity.translation_department.name_ar,
        },
      ],
    },
    {
      'id': 'pharmacy',
      'icon': LucideIcons.pill,
      'nameEn': t.reference_copy.identity.pharmacy.name_en,
      'nameAr': t.reference_copy.identity.pharmacy.name_ar,
      'departments': [
        {
          'id': 'clinical_pharmacy',
          'nameEn': t.reference_copy.identity.clinical_pharmacy.name_en,
          'nameAr': t.reference_copy.identity.clinical_pharmacy.name_ar,
        },
        {
          'id': 'pharmaceutical_chemistry',
          'nameEn': t.reference_copy.identity.pharmaceutical_chemistry.name_en,
          'nameAr': t.reference_copy.identity.pharmaceutical_chemistry.name_ar,
        },
        {
          'id': 'pharmacology_biochemistry',
          'nameEn': t.reference_copy.identity.pharmacology_biochemistry.name_en,
          'nameAr': t.reference_copy.identity.pharmacology_biochemistry.name_ar,
        },
        {
          'id': 'pharmacognosy',
          'nameEn': t.reference_copy.identity.pharmacognosy.name_en,
          'nameAr': t.reference_copy.identity.pharmacognosy.name_ar,
        },
        {
          'id': 'pharm_microbiology_immunology',
          'nameEn':
              t.reference_copy.identity.pharm_microbiology_immunology.name_en,
          'nameAr':
              t.reference_copy.identity.pharm_microbiology_immunology.name_ar,
        },
        {
          'id': 'pharmaceutical_technology',
          'nameEn': t.reference_copy.identity.pharmaceutical_technology.name_en,
          'nameAr': t.reference_copy.identity.pharmaceutical_technology.name_ar,
        },
        {
          'id': 'pharmacy_practice',
          'nameEn': t.reference_copy.identity.pharmacy_practice.name_en,
          'nameAr': t.reference_copy.identity.pharmacy_practice.name_ar,
        },
      ],
    },
    {
      'id': 'physical_therapy',
      'icon': LucideIcons.activity,
      'nameEn': t.reference_copy.identity.physical_therapy.name_en,
      'nameAr': t.reference_copy.identity.physical_therapy.name_ar,
      'departments': [
        {
          'id': 'pt_basic_sciences',
          'nameEn': t.reference_copy.identity.pt_basic_sciences.name_en,
          'nameAr': t.reference_copy.identity.pt_basic_sciences.name_ar,
        },
        {
          'id': 'biomechanics',
          'nameEn': t.reference_copy.identity.biomechanics.name_en,
          'nameAr': t.reference_copy.identity.biomechanics.name_ar,
        },
        {
          'id': 'pt_internal_medicine',
          'nameEn': t.reference_copy.identity.pt_internal_medicine.name_en,
          'nameAr': t.reference_copy.identity.pt_internal_medicine.name_ar,
        },
        {
          'id': 'pt_womens_health',
          'nameEn': t.reference_copy.identity.pt_womens_health.name_en,
          'nameAr': t.reference_copy.identity.pt_womens_health.name_ar,
        },
        {
          'id': 'pt_surgery_dermatology',
          'nameEn': t.reference_copy.identity.pt_surgery_dermatology.name_en,
          'nameAr': t.reference_copy.identity.pt_surgery_dermatology.name_ar,
        },
        {
          'id': 'pt_orthopedics',
          'nameEn': t.reference_copy.identity.pt_orthopedics.name_en,
          'nameAr': t.reference_copy.identity.pt_orthopedics.name_ar,
        },
        {
          'id': 'pt_neurology',
          'nameEn': t.reference_copy.identity.pt_neurology.name_en,
          'nameAr': t.reference_copy.identity.pt_neurology.name_ar,
        },
        {
          'id': 'pt_pediatrics',
          'nameEn': t.reference_copy.identity.pt_pediatrics.name_en,
          'nameAr': t.reference_copy.identity.pt_pediatrics.name_ar,
        },
      ],
    },
    {
      'id': 'ai',
      'icon': LucideIcons.bot,
      'nameEn': t.reference_copy.identity.ai.name_en,
      'nameAr': t.reference_copy.identity.ai.name_ar,
      'departments': [
        {
          'id': 'ai_biomedical_computing',
          'nameEn': t.reference_copy.identity.ai_biomedical_computing.name_en,
          'nameAr': t.reference_copy.identity.ai_biomedical_computing.name_ar,
        },
        {
          'id': 'ai_cybersecurity',
          'nameEn': t.reference_copy.identity.ai_cybersecurity.name_en,
          'nameAr': t.reference_copy.identity.ai_cybersecurity.name_ar,
        },
        {
          'id': 'ai_data_science',
          'nameEn': t.reference_copy.identity.ai_data_science.name_en,
          'nameAr': t.reference_copy.identity.ai_data_science.name_ar,
        },
        {
          'id': 'ai_robotics',
          'nameEn': t.reference_copy.identity.ai_robotics.name_en,
          'nameAr': t.reference_copy.identity.ai_robotics.name_ar,
        },
        {
          'id': 'ai_smart_systems',
          'nameEn': t.reference_copy.identity.ai_smart_systems.name_en,
          'nameAr': t.reference_copy.identity.ai_smart_systems.name_ar,
        },
      ],
    },
  ];

  void _updateState(VoidCallback callback) => setState(callback);

  @override
  Widget build(BuildContext context) {
    final auth = ref.watch(authControllerProvider);
    if (!canAccessRouteForState('/digital-id', auth)) {
      return Scaffold(
        appBar: AppBar(title: Text(t.students.smart_digital_id)),
        body: Center(child: Text(t.students.id_unavailable)),
      );
    }
    final isArabic = t.$meta.locale.languageCode == 'ar';
    final effectiveCollegeId =
        _overrideCollegeId ?? _identityData['college']?.toString() ?? '';
    final effectiveSpecId =
        _overrideSpecId ?? _identityData['specialization']?.toString();

    final studentDataWithOverride = Map<String, dynamic>.from(_identityData);
    studentDataWithOverride['college'] = effectiveCollegeId;
    studentDataWithOverride['specialization'] = effectiveSpecId;

    return GlassScaffold(
      appBar: AppBar(
        backgroundColor: AppColors.transparent,
        elevation: 0,
        leading: IconButton(
          tooltip: t.common.back,
          icon: const BackButtonIcon(),
          onPressed: () => context.backToHorus(),
        ),
        title: Text(
          t.students.smart_digital_id,
          style: (isArabic ? GoogleFonts.tajawal() : GoogleFonts.outfit())
              .copyWith(
                color: Theme.of(context).colorScheme.onSurface,
                letterSpacing: 1.5,
                fontWeight: FontWeight.w900,
              ),
        ),
        centerTitle: true,
        actions: [
          IconButton(
            tooltip: t.students.share_identity,
            icon: Icon(
              LucideIcons.share2,
              color: Theme.of(context).colorScheme.onSurface,
            ),
            onPressed: () => _showShareDialog(context),
          ),
        ],
      ),
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: BoxDecoration(
          gradient: RadialGradient(
            center: Alignment.center,
            radius: 1.5,
            colors: [
              Theme.of(context).colorScheme.primary.withValues(alpha: 0.06),
              AppColors.transparent,
            ],
          ),
        ),
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
          child: Column(
            children: [
              _buildThemeSelector(isArabic),
              const SizedBox(height: AppSpacing.sectionSpacing),
              LayoutBuilder(
                builder: (context, constraints) => FittedBox(
                  fit: BoxFit.scaleDown,
                  child: SizedBox(
                    width: math.max(400, constraints.maxWidth),
                    height: 290,
                    // A digital card is fixed artwork, like a printed ID.
                    child: MediaQuery.withNoTextScaling(
                      child: _Interactive3DCard(
                        studentData: studentDataWithOverride,
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 40),
              _buildSecurityStatus(isArabic),
              const SizedBox(height: 30),
              _buildActionGrid(context, isArabic),
            ],
          ),
        ),
      ),
    );
  }
}
