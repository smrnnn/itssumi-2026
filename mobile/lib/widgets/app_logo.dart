
import 'package:flutter/material.dart';

class AppLogo extends StatelessWidget {
  final double size;
  final bool iconOnly;

  const AppLogo({
    super.key,
    this.size = 100,
    this.iconOnly = false,
  });

  static const String fullLogo =
      'assets/logos/logo_itssumi.png';

  static const String iconLogo =
      'assets/logos/logo_icon_only.png';

  @override
  Widget build(BuildContext context) {
    return Image.asset(
      iconOnly ? iconLogo : fullLogo,
      width: size,
      height: size,
      fit: BoxFit.contain,
      semanticLabel: 'Logo ItsSumi',
    );
  }
}
