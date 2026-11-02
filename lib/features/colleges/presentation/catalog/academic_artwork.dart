import 'package:flutter/material.dart';
import 'package:horus/core/i18n/strings.g.dart';
import 'package:horus/core/theme/app_colors.dart';

/// Replace individual local asset paths here when approved faculty images exist.
/// Empty mappings deliberately render illustrations rather than building photos.
const academicImageAssets = <String, String>{
  'medicine': 'assets/images/faculty-medicine-university-horus.png',
  'dentistry': 'assets/images/faculty-medicine-dentistry-university-horus.png',
  'pharmacy': 'assets/images/faculty-pharmacy-university-horus.png',
  'pt': 'assets/images/faculty-therapy-physical-university-horus.png',
  'engineering': 'assets/images/faculty-engineering-university-horus.png',
  'business': 'assets/images/faculty-management-business-university-horus.png',
  'ai': 'assets/images/faculty-dhka-astnaay-university-horus.png',
  'health':
      'assets/images/faculty-technology-sciences-health-applied-university-horus.png',
  'arts': 'assets/images/faculty-arts-fine-waltsmym-university-horus.png',
  'linguistics': 'assets/images/faculty-languages-university-horus.png',
  'ai-robotics':
      'assets/images/programs/AI/artificial_intelligence_for_robotics .png',
  'ai-systems': 'assets/images/programs/AI/Intelligent_Systems.png',
  'ai-biomedical':
      'assets/images/programs/AI/Intelligent_biomedical_computation .png',
  'ai-data-program': 'assets/images/programs/AI/Intelligent_data_science .png',
  'ai-security': 'assets/images/programs/AI/intelligent_cyber_security.png',
  'ai-intelligence':
      'assets/images/programs/AI/Departments/01_Department_of_Artificial_Intelligence.png',
  'ai-computer':
      'assets/images/programs/AI/Departments/02_Department_of_Computer_Science.png',
  'ai-data':
      'assets/images/programs/AI/Departments/03_Department_of_Data_Science.png',
  'ai-basic':
      'assets/images/programs/AI/Departments/04_Department_of_Basic_Sciences.png',
  'arts-interior':
      'assets/images/programs/FAD/Departments/01_Department_of_Decoration_Interior_Architecture_and_Design.png',
  'arts-furniture':
      'assets/images/programs/FAD/Departments/02_Department_of_Furniture_Design_and_Production_Technology.png',
  'arts-graphics':
      'assets/images/programs/FAD/Departments/03_Department_of_Graphics_and_Media_Arts.png',
  'arts-animation':
      'assets/images/programs/FAD/Departments/04_Department_of_Animation_Design_and_Multimedia.png',
  'arts-interior-program':
      'assets/images/programs/FAD/Programs/05_Interior_Architecture_and_Design_Program.png',
  'arts-furniture-program':
      'assets/images/programs/FAD/Programs/06_Furniture_Design_and_Production_Technology_Program.png',
  'arts-animation-program':
      'assets/images/programs/FAD/Programs/08_Animation_and_Multimedia_Program.png',
  'linguistics-english':
      'assets/images/programs/ALS/Departments/01_Department_of_English_Language.png',
  'linguistics-german':
      'assets/images/programs/ALS/Departments/02_Department_of_German_Language.png',
  'linguistics-chinese':
      'assets/images/programs/ALS/Departments/03_Department_of_Chinese_Language.png',
  'linguistics-english-program':
      'assets/images/programs/ALS/Programs/04_English_Language_and_Translation_Program.png',
  'linguistics-german-program':
      'assets/images/programs/ALS/Programs/05_German_Language_and_Translation_Program.png',
  'linguistics-chinese-program':
      'assets/images/programs/ALS/Programs/06_Chinese_Language_and_Translation_Program.png',
  'business-management':
      'assets/images/programs/BUS/Departments/01_Department_of_Business_Administration.png',
  'business-accounting':
      'assets/images/programs/BUS/Departments/02_Department_of_Accounting.png',
  'business-economics':
      'assets/images/programs/BUS/Departments/03_Department_of_Economics.png',
  'business-quantitative':
      'assets/images/programs/BUS/Departments/04_Department_of_Quantitative_Methods.png',
  'business-management-track':
      'assets/images/programs/BUS/Specializations/05_Business_Administration.png',
  'business-accounting-track':
      'assets/images/programs/BUS/Specializations/06_Accounting.png',
  'business-economics-track':
      'assets/images/programs/BUS/Specializations/07_Economics.png',
  'business-finance':
      'assets/images/programs/BUS/Specializations/08_Finance_and_Investment.png',
  'business-marketing':
      'assets/images/programs/BUS/Specializations/09_Marketing.png',
  'business-hr':
      'assets/images/programs/BUS/Specializations/10_Human_Resources_Management.png',
  'engineering-civil': 'assets/images/programs/ENG/01_Civil_Engineering.png',
  'engineering-architecture':
      'assets/images/programs/ENG/02_Architecture_Engineering.png',
  'engineering-computer':
      'assets/images/programs/ENG/05_Computer_and_Control_Systems_Engineering.png',
  'engineering-ai-engineering':
      'assets/images/programs/ENG/06_Artificial_Intelligence_Engineering.png',
  'engineering-biomedical':
      'assets/images/programs/ENG/07_Biomedical_Engineering.png',
  'engineering-sustainable':
      'assets/images/programs/ENG/08_Sustainable_Architecture.png',
  'engineering-civil-program':
      'assets/images/programs/ENG/01_Civil_Engineering.png',
  'engineering-architecture-program':
      'assets/images/programs/ENG/02_Architecture_Engineering.png',
  'engineering-mechatronics-program':
      'assets/images/programs/ENG/03_Mechanical_Engineering_Mechatronics.png',
  'engineering-communications-program':
      'assets/images/programs/ENG/04_Electronics_and_Communications_Engineering.png',
  'engineering-computer-program':
      'assets/images/programs/ENG/05_Computer_and_Control_Systems_Engineering.png',
  'engineering-ai-program':
      'assets/images/programs/ENG/06_Artificial_Intelligence_Engineering.png',
  'engineering-biomedical-program':
      'assets/images/programs/ENG/07_Biomedical_Engineering.png',
  'engineering-sustainable-program':
      'assets/images/programs/ENG/08_Sustainable_Architecture.png',
  'engineering-basic':
      'assets/images/programs/ENG/09_Engineering_Sciences_and_Basic_Sciences.png',
  'engineering-structural':
      'assets/images/programs/ENG/11_Structural_Engineering.png',
  'engineering-hydraulics':
      'assets/images/programs/ENG/12_Irrigation_and_Hydraulics_Engineering.png',
  'engineering-public-works':
      'assets/images/programs/ENG/13_Public_Works_Engineering.png',
  'engineering-mechanical-power':
      'assets/images/programs/ENG/14_Mechanical_Power_Engineering.png',
  'engineering-manufacturing':
      'assets/images/programs/ENG/15_Design_and_Manufacturing_Engineering.png',
  'engineering-electrical':
      'assets/images/programs/ENG/16_Electrical_Engineering.png',
};

class AcademicArtwork extends StatelessWidget {
  const AcademicArtwork({
    super.key,
    required this.entityId,
    required this.facultyId,
    this.aspectRatio = 16 / 9,
    this.caption = true,
    this.fallbackIcon,
  });
  final String entityId;
  final String facultyId;
  final double aspectRatio;
  final bool caption;
  final IconData? fallbackIcon;

  @override
  Widget build(BuildContext context) {
    final placeholder = Stack(
      fit: StackFit.expand,
      children: [
        const CustomPaint(painter: _CampusIllustration()),
        Align(
          alignment: const Alignment(.7, -.45),
          child: Icon(
            fallbackIcon ??
                (entityId == facultyId
                    ? Icons.school_outlined
                    : Icons.account_tree_outlined),
            color: AppColors.gold500,
            size: 32,
          ),
        ),
      ],
    );
    final asset = academicImageAssets[entityId];
    return Semantics(
      image: true,
      excludeSemantics: true,
      label: asset == null ? t.academic_catalog.placeholder : null,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(12),
        child: ColoredBox(
          color: AppColors.navy900,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              AspectRatio(
                aspectRatio: aspectRatio,
                child: asset == null
                    ? placeholder
                    : Image.asset(
                        asset,
                        fit: BoxFit.contain,
                        excludeFromSemantics: true,
                        frameBuilder: (_, child, frame, loaded) =>
                            loaded || frame != null ? child : placeholder,
                        errorBuilder: (_, _, _) => placeholder,
                      ),
              ),
              if (caption && asset == null)
                Align(
                  alignment: Alignment.bottomCenter,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 4,
                    ),
                    child: Text(
                      t.academic_catalog.placeholder,
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.labelSmall?.copyWith(
                        color: AppColors.neutral100,
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _CampusIllustration extends CustomPainter {
  const _CampusIllustration();
  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width, h = size.height;
    canvas.drawRect(Offset.zero & size, Paint()..color = AppColors.navy900);
    final outline = Paint()
      ..color = AppColors.navy700
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1;
    for (var i = 1; i < 8; i++) {
      canvas.drawLine(Offset(w * i / 8, 0), Offset(w * i / 8, h), outline);
    }
    final roof = Path()
      ..moveTo(w * .12, h * .44)
      ..lineTo(w * .4, h * .15)
      ..lineTo(w * .68, h * .44)
      ..close();
    canvas.drawPath(
      roof,
      Paint()..color = AppColors.gold500.withValues(alpha: .25),
    );
    canvas.drawPath(
      roof,
      Paint()
        ..color = AppColors.gold500
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2,
    );
    final pillar = Paint()..color = AppColors.gold500.withValues(alpha: .65);
    for (var i = 0; i < 5; i++) {
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(w * (.18 + i * .1), h * .48, w * .035, h * .23),
          const Radius.circular(2),
        ),
        pillar,
      );
    }
    for (var i = 0; i < 2; i++) {
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(
            w * (.1 - i * .025),
            h * (.74 + i * .045),
            w * (.6 + i * .05),
            h * .025,
          ),
          const Radius.circular(2),
        ),
        pillar,
      );
    }
    canvas.drawCircle(
      Offset(w * .82, h * .26),
      h * .15,
      Paint()..color = AppColors.navy700.withValues(alpha: .6),
    );
  }

  @override
  bool shouldRepaint(covariant _CampusIllustration oldDelegate) => false;
}
