import 'package:flutter/material.dart';

import '../theme/app_colors.dart';

class ShadDivider extends StatelessWidget {
  const ShadDivider({
    this.vertical = false,
    this.thickness = 1.0,
    this.indent = 0.0,
    this.endIndent = 0.0,
    super.key,
  });

  final bool vertical;
  final double thickness;
  final double indent;
  final double endIndent;

  @override
  Widget build(BuildContext context) {
    final c = context.shad;
    if (vertical) {
      return VerticalDivider(
        width: thickness,
        thickness: thickness,
        indent: indent,
        endIndent: endIndent,
        color: c.border,
      );
    }
    return Divider(
      height: thickness,
      thickness: thickness,
      indent: indent,
      endIndent: endIndent,
      color: c.border,
    );
  }
}
