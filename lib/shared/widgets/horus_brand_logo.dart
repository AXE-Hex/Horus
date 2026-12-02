import 'package:flutter/material.dart';
import 'package:horus/core/i18n/strings.g.dart';

class HorusBrandLogo extends StatelessWidget {
  const HorusBrandLogo({super.key, this.width, this.height, this.brightness});

  final double? width;
  final double? height;
  final Brightness? brightness;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final dark = (brightness ?? theme.brightness) == Brightness.dark;
    final label = t.ui.welcome.horus_university_egypt;
    return Image.asset(
      dark ? 'assets/images/Logo_dark.png' : 'assets/images/Logo_light.png',
      width: width,
      height: height,
      fit: BoxFit.contain,
      semanticLabel: label,
      errorBuilder: (context, error, stackTrace) => SizedBox(
        width: width,
        height: height,
        child: Center(
          child: Semantics(
            image: true,
            label: label,
            child: ExcludeSemantics(
              child: Icon(
                Icons.account_balance_outlined,
                color: theme.colorScheme.primary,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
