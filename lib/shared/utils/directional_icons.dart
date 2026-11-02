import 'package:flutter/material.dart';

IconData directionalChevron(BuildContext context, {required bool forward}) {
  final rtl = Directionality.of(context) == TextDirection.rtl;
  if (forward) {
    return rtl ? Icons.chevron_left : Icons.chevron_right;
  }
  return rtl ? Icons.chevron_right : Icons.chevron_left;
}

IconData directionalArrow(BuildContext context, {required bool forward}) {
  final rtl = Directionality.of(context) == TextDirection.rtl;
  if (forward) {
    return rtl ? Icons.arrow_back_rounded : Icons.arrow_forward_rounded;
  }
  return rtl ? Icons.arrow_forward_rounded : Icons.arrow_back_rounded;
}
