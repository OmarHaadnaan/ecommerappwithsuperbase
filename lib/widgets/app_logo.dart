import 'package:ecommerce/core/constants/app_constants.dart';
import 'package:flutter/material.dart';

/// App logo used on splash, login, and other branded screens.
class AppLogo extends StatelessWidget {
  const AppLogo({
    super.key,
    this.size = 88,
    this.showName = false,
    this.nameStyle,
  });

  final double size;
  final bool showName;
  final TextStyle? nameStyle;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(size * 0.22),
          child: Image.asset(
            AppConstants.logoAsset,
            width: size,
            height: size,
            fit: BoxFit.cover,
            errorBuilder: (_, __, ___) => Container(
              width: size,
              height: size,
              decoration: BoxDecoration(
                color: theme.colorScheme.primaryContainer,
                borderRadius: BorderRadius.circular(size * 0.22),
              ),
              child: Icon(Icons.shopping_cart_rounded,
                  size: size * 0.5, color: theme.colorScheme.primary),
            ),
          ),
        ),
        if (showName) ...[
          SizedBox(height: size * 0.22),
          Text(
            AppConstants.appName,
            style: nameStyle ??
                theme.textTheme.headlineSmall
                    ?.copyWith(fontWeight: FontWeight.w700),
          ),
        ],
      ],
    );
  }
}
