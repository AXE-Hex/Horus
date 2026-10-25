import 'package:horus/core/theme/app_colors.dart';
import 'package:horus/core/i18n/strings.g.dart';
import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../domain/models/digital_id_theme.dart';

class DigitalIDThemeRepository {
  static Map<String, DigitalIDTheme> get _colleges => {
    'applied_health': _createTheme(
      'health',
      t.ui.digital_id_theme_repository.applied_health_sciences,
      AppColors.navy700,
      LucideIcons.stethoscope,
      style: DigitalIDDesignStyle.organic,
    ),
    'business': _createTheme(
      'biz',
      t.ui.digital_id_theme_repository.business_admin,
      AppColors.navy700,
      LucideIcons.briefcase,
      style: DigitalIDDesignStyle.modern,
    ),
    'dentistry': _createTheme(
      'dent',
      t.ui.digital_id_theme_repository.dentistry,
      AppColors.navy700,
      LucideIcons.smile,
      style: DigitalIDDesignStyle.organic,
    ),
    'engineering': _createTheme(
      'eng',
      t.ui.digital_id_theme_repository.engineering,
      AppColors.danger,
      LucideIcons.wrench,
      style: DigitalIDDesignStyle.cyber,
    ),
    'fine_arts': _createTheme(
      'arts',
      t.ui.digital_id_theme_repository.fine_arts,
      AppColors.navy700,
      LucideIcons.palette,
      style: DigitalIDDesignStyle.elegant,
    ),
    'medicine': _createTheme(
      'med',
      t.ui.digital_id_theme_repository.human_medicine,
      AppColors.danger,
      LucideIcons.heartPulse,
      style: DigitalIDDesignStyle.organic,
    ),
    'linguistics': _createTheme(
      'lang',
      t.ui.digital_id_theme_repository.languages_translation,
      AppColors.gold500,
      LucideIcons.languages,
      style: DigitalIDDesignStyle.modern,
    ),
    'pharmacy': _createTheme(
      'pharm',
      t.ui.digital_id_theme_repository.pharmacy,
      AppColors.navy700,
      LucideIcons.pill,
      style: DigitalIDDesignStyle.organic,
    ),
    'physical_therapy': _createTheme(
      'pt',
      t.ui.digital_id_theme_repository.physical_therapy,
      AppColors.navy700,
      LucideIcons.activity,
      style: DigitalIDDesignStyle.organic,
    ),
    'ai': _createTheme(
      'ai',
      t.students.artificial_intelligence,
      AppColors.navy700,
      LucideIcons.bot,
      style: DigitalIDDesignStyle.cyber,
    ),
  };

  static Map<String, DigitalIDTheme> get _specializations => {
    'medical_laboratories_technology': _createSpec(
      'lab',
      t.ui.digital_id_theme_repository.medical_laboratories,
      AppColors.navy700,
      LucideIcons.microscope,
      style: DigitalIDDesignStyle.organic,
    ),
    'radiology_and_imaging_technology': _createSpec(
      'xray',
      t.ui.digital_id_theme_repository.radiology_imaging,
      AppColors.navy800,
      LucideIcons.scan,
      style: DigitalIDDesignStyle.cyber,
    ),
    'respiratory_care_technology': _createSpec(
      'resp',
      t.ui.digital_id_theme_repository.respiratory_care,
      AppColors.navy700,
      LucideIcons.activity,
      style: DigitalIDDesignStyle.organic,
    ),
    'dental_prosthetics_technology': _createSpec(
      'prosth',
      t.ui.digital_id_theme_repository.dental_prosthetics,
      AppColors.navy700,
      LucideIcons.smile,
      style: DigitalIDDesignStyle.organic,
    ),
    'health_administration_and_informatics_technology': _createSpec(
      'admin',
      t.ui.digital_id_theme_repository.health_admin,
      AppColors.navy700,
      LucideIcons.clipboard,
      style: DigitalIDDesignStyle.modern,
    ),

    'accounting': _createSpec(
      'acc',
      t.colleges.departments.accounting,
      AppColors.navy800,
      LucideIcons.calculator,
      style: DigitalIDDesignStyle.modern,
    ),
    'business_management': _createSpec(
      'mgmt',
      t.ui.digital_id_theme_repository.management,
      AppColors.navy700,
      LucideIcons.users,
      style: DigitalIDDesignStyle.modern,
    ),
    'economics': _createSpec(
      'econ',
      t.colleges.departments.economics,
      AppColors.navy700,
      LucideIcons.trendingUp,
      style: DigitalIDDesignStyle.modern,
    ),
    'marketing': _createSpec(
      'mkt',
      t.colleges.departments.marketing,
      AppColors.gold500,
      LucideIcons.megaphone,
      style: DigitalIDDesignStyle.elegant,
    ),
    'accounting_english': _createSpec(
      'acc_en',
      t.ui.digital_id_theme_repository.accounting_en,
      AppColors.navy800,
      LucideIcons.languages,
      style: DigitalIDDesignStyle.modern,
    ),
    'business_english': _createSpec(
      'biz_en',
      t.ui.digital_id_theme_repository.business_en,
      AppColors.gold500,
      LucideIcons.languages,
      style: DigitalIDDesignStyle.modern,
    ),

    'basic_dental_sciences': _createSpec(
      'bds',
      t.ui.digital_id_theme_repository.basic_dental_sciences,
      AppColors.navy700,
      LucideIcons.microscope,
      style: DigitalIDDesignStyle.organic,
    ),
    'basic_medical_clinical_sciences': _createSpec(
      'bmcs',
      t.ui.digital_id_theme_repository.clinical_sciences,
      AppColors.navy700,
      LucideIcons.stethoscope,
      style: DigitalIDDesignStyle.organic,
    ),
    'oral_maxillofacial_surgery': _createSpec(
      'oms',
      t.ui.digital_id_theme_repository.oral_surgery,
      AppColors.danger,
      LucideIcons.scissors,
      style: DigitalIDDesignStyle.organic,
    ),
    'orthodontics_pediatric_dentistry': _createSpec(
      'ortho',
      t.ui.digital_id_theme_repository.orthodontics,
      AppColors.navy700,
      LucideIcons.smile,
      style: DigitalIDDesignStyle.organic,
    ),
    'periodontology_oral_medicine': _createSpec(
      'perio',
      t.ui.digital_id_theme_repository.periodontology,
      AppColors.navy700,
      LucideIcons.activity,
      style: DigitalIDDesignStyle.organic,
    ),
    'prosthodontics': _createSpec(
      'prosth_dent',
      t.colleges.departments.prosthodontics,
      AppColors.navy700,
      LucideIcons.smile,
      style: DigitalIDDesignStyle.organic,
    ),
    'conservative_endodontics': _createSpec(
      'endo',
      t.ui.digital_id_theme_repository.endodontics,
      AppColors.navy700,
      LucideIcons.activity,
      style: DigitalIDDesignStyle.organic,
    ),

    'architectural_engineering': _createSpec(
      'arch',
      t.ui.digital_id_theme_repository.architecture,
      AppColors.gold500,
      LucideIcons.penTool,
      style: DigitalIDDesignStyle.elegant,
    ),
    'basic_sciences_eng': _createSpec(
      'base',
      t.colleges.departments.basic_sciences_pt,
      AppColors.navy700,
      LucideIcons.atom,
      style: DigitalIDDesignStyle.classic,
    ),
    'civil_engineering': _createSpec(
      'civil',
      t.colleges.departments.civil_engineering,
      AppColors.danger,
      LucideIcons.hardHat,
      style: DigitalIDDesignStyle.classic,
    ),
    'mechanical_engineering': _createSpec(
      'mech',
      t.ui.digital_id_theme_repository.mechanical_eng,
      AppColors.navy800,
      LucideIcons.settings,
      style: DigitalIDDesignStyle.cyber,
    ),
    'electrical_engineering': _createSpec(
      'elec',
      t.ui.digital_id_theme_repository.electrical_eng,
      AppColors.navy700,
      LucideIcons.zap,
      style: DigitalIDDesignStyle.cyber,
    ),
    'artificial_intelligence_engineering': _createSpec(
      'ai_eng',
      t.ui.digital_id_theme_repository.ai_engineering,
      AppColors.navy700,
      LucideIcons.bot,
      style: DigitalIDDesignStyle.cyber,
    ),

    'interior_design_architecture': _createSpec(
      'interior',
      t.ui.digital_id_theme_repository.interior_design,
      AppColors.navy700,
      LucideIcons.home,
      style: DigitalIDDesignStyle.elegant,
    ),
    'furniture_design_production': _createSpec(
      'furn',
      t.ui.digital_id_theme_repository.furniture_design,
      AppColors.navy700,
      LucideIcons.layout,
      style: DigitalIDDesignStyle.elegant,
    ),
    'graphic_digital_arts': _createSpec(
      'graphic',
      t.ui.digital_id_theme_repository.graphic_arts,
      AppColors.navy700,
      LucideIcons.image,
      style: DigitalIDDesignStyle.elegant,
    ),
    'animation_multimedia': _createSpec(
      'anim',
      t.ui.digital_id_theme_repository.animation,
      AppColors.navy700,
      LucideIcons.monitor,
      style: DigitalIDDesignStyle.elegant,
    ),

    'medical_education': _createSpec(
      'med_edu',
      t.colleges.departments.medical_education,
      AppColors.danger,
      LucideIcons.graduationCap,
      style: DigitalIDDesignStyle.organic,
    ),
    'histology_cell_biology': _createSpec(
      'hist',
      t.ui.digital_id_theme_repository.histology,
      AppColors.danger,
      LucideIcons.microscope,
      style: DigitalIDDesignStyle.organic,
    ),
    'human_anatomy_embryology': _createSpec(
      'anat',
      t.ui.digital_id_theme_repository.anatomy,
      AppColors.danger,
      LucideIcons.accessibility,
      style: DigitalIDDesignStyle.organic,
    ),
    'medical_physiology': _createSpec(
      'phys',
      t.ui.digital_id_theme_repository.physiology,
      AppColors.danger,
      LucideIcons.activity,
      style: DigitalIDDesignStyle.organic,
    ),
    'medical_microbiology_immunology': _createSpec(
      'micro',
      t.ui.digital_id_theme_repository.microbiology,
      AppColors.navy700,
      LucideIcons.bug,
      style: DigitalIDDesignStyle.organic,
    ),
    'forensic_medicine_toxicology': _createSpec(
      'foren',
      t.ui.digital_id_theme_repository.forensic_medicine,
      AppColors.navy800,
      LucideIcons.shield,
      style: DigitalIDDesignStyle.organic,
    ),
    'community_medicine_public_health': _createSpec(
      'pub',
      t.ui.digital_id_theme_repository.public_health,
      AppColors.navy700,
      LucideIcons.users,
      style: DigitalIDDesignStyle.organic,
    ),
    'biochemistry': _createSpec(
      'biochem',
      t.colleges.departments.biochemistry,
      AppColors.navy700,
      LucideIcons.flaskConical,
      style: DigitalIDDesignStyle.organic,
    ),
    'pathology': _createSpec(
      'path',
      t.colleges.departments.pathology,
      AppColors.danger,
      LucideIcons.search,
      style: DigitalIDDesignStyle.organic,
    ),

    'english_program': _createSpec(
      'en',
      t.ui.digital_id_theme_repository.english_program,
      AppColors.gold500,
      LucideIcons.languages,
      style: DigitalIDDesignStyle.modern,
    ),
    'german_program': _createSpec(
      'de',
      t.ui.digital_id_theme_repository.german_program,
      AppColors.gold500,
      LucideIcons.languages,
      style: DigitalIDDesignStyle.modern,
    ),
    'chinese_program': _createSpec(
      'zh',
      t.ui.digital_id_theme_repository.chinese_program,
      AppColors.gold500,
      LucideIcons.languages,
      style: DigitalIDDesignStyle.modern,
    ),
    'french_department': _createSpec(
      'fr',
      t.ui.digital_id_theme_repository.french_dept,
      AppColors.gold500,
      LucideIcons.languages,
      style: DigitalIDDesignStyle.modern,
    ),
    'translation_department': _createSpec(
      'trans',
      t.ui.digital_id_theme_repository.translation,
      AppColors.gold500,
      LucideIcons.fileText,
      style: DigitalIDDesignStyle.modern,
    ),

    'clinical_pharmacy': _createSpec(
      'clin',
      t.colleges.departments.clinical_pharmacy,
      AppColors.navy700,
      LucideIcons.clipboardList,
      style: DigitalIDDesignStyle.organic,
    ),
    'pharmaceutical_chemistry': _createSpec(
      'chem',
      t.ui.digital_id_theme_repository.pharma_chemistry,
      AppColors.navy700,
      LucideIcons.flaskConical,
      style: DigitalIDDesignStyle.organic,
    ),
    'pharmacology_biochemistry': _createSpec(
      'pharm_bio',
      t.ui.digital_id_theme_repository.pharmacology,
      AppColors.navy700,
      LucideIcons.activity,
      style: DigitalIDDesignStyle.organic,
    ),
    'pharmacognosy': _createSpec(
      'cogn',
      t.colleges.departments.pharmacognosy,
      AppColors.navy700,
      LucideIcons.leaf,
      style: DigitalIDDesignStyle.organic,
    ),
    'pharm_microbiology_immunology': _createSpec(
      'pharm_micro',
      t.ui.digital_id_theme_repository.pharma_micro,
      AppColors.navy700,
      LucideIcons.bug,
      style: DigitalIDDesignStyle.organic,
    ),
    'pharmaceutical_technology': _createSpec(
      'pharm_tech',
      t.ui.digital_id_theme_repository.pharma_tech,
      AppColors.navy700,
      LucideIcons.settings,
      style: DigitalIDDesignStyle.organic,
    ),
    'pharmacy_practice': _createSpec(
      'prac',
      t.colleges.departments.pharmacy_practice,
      AppColors.navy700,
      LucideIcons.clipboardCheck,
      style: DigitalIDDesignStyle.modern,
    ),

    'pt_basic_sciences': _createSpec(
      'pt_base',
      t.colleges.departments.basic_sciences_pt,
      AppColors.navy700,
      LucideIcons.bookOpen,
      style: DigitalIDDesignStyle.organic,
    ),
    'biomechanics': _createSpec(
      'biomech',
      t.colleges.departments.biomechanics,
      AppColors.navy700,
      LucideIcons.accessibility,
      style: DigitalIDDesignStyle.organic,
    ),
    'pt_internal_medicine': _createSpec(
      'pt_med',
      t.ui.digital_id_theme_repository.internal_medicine,
      AppColors.navy700,
      LucideIcons.activity,
      style: DigitalIDDesignStyle.organic,
    ),
    'pt_womens_health': _createSpec(
      'pt_women',
      t.ui.digital_id_theme_repository.women_health,
      AppColors.danger,
      LucideIcons.heart,
      style: DigitalIDDesignStyle.organic,
    ),
    'pt_surgery_dermatology': _createSpec(
      'pt_surg',
      t.ui.digital_id_theme_repository.surgery_derma,
      AppColors.navy800,
      LucideIcons.scissors,
      style: DigitalIDDesignStyle.organic,
    ),
    'pt_orthopedics': _createSpec(
      'pt_ortho',
      t.ui.digital_id_theme_repository.orthopedics,
      AppColors.navy700,
      LucideIcons.bone,
      style: DigitalIDDesignStyle.organic,
    ),
    'pt_neurology': _createSpec(
      'pt_neuro',
      t.ui.digital_id_theme_repository.neurology,
      AppColors.navy700,
      LucideIcons.brain,
      style: DigitalIDDesignStyle.organic,
    ),
    'pt_pediatrics': _createSpec(
      'pt_peds',
      t.ui.digital_id_theme_repository.pediatrics,
      AppColors.gold500,
      LucideIcons.baby,
      style: DigitalIDDesignStyle.organic,
    ),

    'ai_biomedical_computing': _createSpec(
      'biomp',
      t.ui.digital_id_theme_repository.biomedical_computing,
      AppColors.danger,
      LucideIcons.activity,
      style: DigitalIDDesignStyle.cyber,
    ),
    'ai_cybersecurity': _createSpec(
      'sec',
      t.colleges.departments.artificial_cybersecurity,
      AppColors.navy700,
      LucideIcons.shieldCheck,
      style: DigitalIDDesignStyle.cyber,
    ),
    'ai_data_science': _createSpec(
      'data',
      t.ui.digital_id_theme_repository.data_science,
      AppColors.navy700,
      LucideIcons.database,
      style: DigitalIDDesignStyle.cyber,
    ),
    'ai_robotics': _createSpec(
      'bot',
      t.ui.digital_id_theme_repository.robotics,
      AppColors.gold500,
      LucideIcons.bot,
      style: DigitalIDDesignStyle.cyber,
    ),
    'ai_smart_systems': _createSpec(
      'smart',
      t.colleges.departments.smart_systems,
      AppColors.navy700,
      LucideIcons.cpu,
      style: DigitalIDDesignStyle.cyber,
    ),
  };

  static DigitalIDTheme getTheme({
    required String collegeId,
    String? specializationId,
  }) {
    final baseTheme = _colleges[collegeId.toLowerCase()] ?? _colleges['ai']!;

    if (specializationId != null) {
      final specTheme = _specializations[specializationId.toLowerCase()];
      if (specTheme != null) {
        return baseTheme.mergeWith(specTheme);
      }
    }

    return baseTheme;
  }

  static DigitalIDTheme _createTheme(
    String id,
    String name,
    Color color,
    IconData icon, {
    DigitalIDDesignStyle style = DigitalIDDesignStyle.modern,
  }) {
    return DigitalIDTheme(
      id: id,
      name: name,
      primaryColor: color,
      secondaryColor: color.withValues(alpha: 0.8),
      accentColor: AppColors.white,
      gradientColors: [
        color.withValues(alpha: 0.5),
        AppColors.navy950.withValues(alpha: 0.9),
      ],
      patternIcon: icon,
      designStyle: style,
    );
  }

  static DigitalIDTheme _createSpec(
    String id,
    String name,
    Color accent,
    IconData icon, {
    DigitalIDDesignStyle style = DigitalIDDesignStyle.modern,
  }) {
    return DigitalIDTheme(
      id: id,
      name: name,
      primaryColor: accent,
      secondaryColor: accent.withValues(alpha: 0.6),
      accentColor: accent,
      gradientColors: [
        accent.withValues(alpha: 0.4),
        AppColors.navy950.withValues(alpha: 0.9),
      ],
      patternIcon: icon,
      designStyle: style,
    );
  }
}
