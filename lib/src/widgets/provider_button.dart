import 'package:firebase_auth_well/src/faw_service.dart';
import 'package:material_ui/material_ui.dart';
import 'package:utils_well/utils_well.dart';

import 'package:firebase_auth_well/src/faw_widget.dart';

class const ProviderButton({
  required final LoginProviderType provider,
  required final Future<void> Function()? onTap,
  super.key,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final (fileName, label, color) = switch (provider) {
      .google => ('google_icon', 'Google', null),
      .apple => (
        'apple_icon',
        'Apple',
        context.isLight ? Colors.black : Colors.white,
      ),
    };
    final style =
        Theme.of(context).outlinedButtonTheme.style?.textStyle?.resolve({}) ??
        Theme.of(context).textTheme.bodyMedium!;
    final height = style.textWidgetSize(context).height;
    return Expanded(
      child: OutlinedButton.icon(
        label: Text(label),
        icon: Image.asset(
          package: 'firebase_auth_well',
          'assets/$fileName.png',
          height: height * 0.75,
          color: color,
        ),
        onPressed: onTap,
      ),
    );
  }
}
