import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:utils_well/utils_well.dart';

import 'package:firebase_auth_well/src/faw_widget.dart';

class const FAWScaffold({
  required final FAWScreen screen,
  final String? title,
  final Widget? body,
  final bool resizeToAvoidBottomInset = true,
  super.key,
}) extends StatelessWidget {
  //
  @override
  Widget build(BuildContext context) {
    final action = context.fawSettings.appBarAction
        ?.call(screen)
        ?.let(
          (e) => _ActionButton(e),
        );
    final hasAppBar = title != null || Navigator.canPop(context);
    Widget? content = GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () => FocusManager.instance.primaryFocus?.unfocus(),
      child: body,
    );
    if (!hasAppBar && action != null) {
      content = Stack(
        children: [
          Positioned.fill(child: content),
          Positioned(
            top: 0,
            right: 0,
            child: SafeArea(
              minimum: .only(top: 12, right: 4),
              child: action,
            ),
          ),
        ],
      );
    }
    return Theme(
      data: themeData(context),
      child: Scaffold(
        backgroundColor: context.backgroundColor,
        resizeToAvoidBottomInset: resizeToAvoidBottomInset,
        body: content,
        appBar: !hasAppBar
            ? null
            : AppBar(
                backgroundColor: context.backgroundColor,
                title: title?.let(Text.new),
                actions: [
                  ?action.let(
                    (e) => Padding(
                      padding: .only(right: 4),
                      child: e,
                    ),
                  ),
                ],
              ),
      ),
    );
  }

  /// Theme applied to the FAW screens and dialogs.
  static ThemeData themeData(BuildContext context) {
    return Theme.of(context).copyWith(
      brightness: context.fawStyle.brightness,
      textTheme: context.textTheme,
      visualDensity: .compact,
      colorScheme: ColorScheme.fromSeed(
        brightness: context.fawStyle.brightness!,
        seedColor: context.fawStyle.primaryColor!,
      ),
      outlinedButtonTheme: _outlinedButtonTheme(context),
      elevatedButtonTheme: _elevatedButtonTheme(context),
      textButtonTheme: _textButtonTheme(context),
      inputDecorationTheme: InputDecorationTheme(
        visualDensity: VisualDensity(horizontal: -4, vertical: -4),
        contentPadding: context._padding(.input)?.min(left: 12, right: 12),
        border:
            context.fawStyle.buttonStyle?.shapeBorder?[.input] as InputBorder?,
      ),
      dialogTheme: context.fawStyle.dialogs?.let(
        (e) => DialogThemeData(
          backgroundColor:
              e.backgroundColor ??
              Theme.of(context).dialogTheme.backgroundColor ??
              context.backgroundColor,
          shape: e.borderRadius == null
              ? null
              : RoundedRectangleBorder(borderRadius: e.borderRadius!),
        ),
      ),
    );
  }

  static OutlinedButtonThemeData _outlinedButtonTheme(BuildContext context) {
    return OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        padding: context._padding(.outlined),
        shape: context._shape(.outlined),
        textStyle: context._textStyle(.outlined),
        foregroundColor: context._foregroundColor(.outlined),
        backgroundColor: context._backgroundColor(.outlined),
      ),
    );
  }

  static ElevatedButtonThemeData _elevatedButtonTheme(BuildContext context) {
    return ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        padding: context._padding(.elevated),
        shape: context._shape(.elevated),
        textStyle: context._textStyle(.elevated),
        foregroundColor: context._foregroundColor(.elevated),
        backgroundColor: context._backgroundColor(.elevated),
      ),
    );
  }

  static TextButtonThemeData _textButtonTheme(BuildContext context) {
    return TextButtonThemeData(
      style: TextButton.styleFrom(
        padding: context._padding(.text),
        shape: context._shape(.text),
        textStyle: context._textStyle(.text),
        foregroundColor: context._foregroundColor(.text),
        backgroundColor: context._backgroundColor(.text),
      ),
    );
  }
}

class const _ActionButton(final FAWAppBarAction action)
    extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return IconButton(
      icon: action.icon,
      tooltip: action.tooltip,
      onPressed: action.onTap,
    );
  }
}

extension on EdgeInsets {
  EdgeInsets? min({
    double? left,
    double? top,
    double? right,
    double? bottom,
  }) {
    return EdgeInsets.only(
      left: left?.let((e) => math.max(e, this.left)) ?? this.left,
      top: top?.let((e) => math.max(e, this.top)) ?? this.top,
      right: right?.let((e) => math.max(e, this.right)) ?? this.right,
      bottom: bottom?.let((e) => math.max(e, this.bottom)) ?? this.bottom,
    );
  }
}

extension on BuildContext {
  Color? _foregroundColor(ButtonType t) {
    return fawStyle.buttonStyle?.foregroundColor?[t];
  }

  Color? _backgroundColor(ButtonType t) {
    return fawStyle.buttonStyle?.backgroundColor?[t];
  }

  ThemeData get _theme => Theme.of(this);

  EdgeInsets? _padding(ButtonType t) => fawStyle.buttonStyle?.padding?[t];

  OutlinedBorder? _shape(ButtonType t) {
    final shapeBoarder = fawStyle.buttonStyle?.shapeBorder?[t];
    if (shapeBoarder is OutlinedBorder) return shapeBoarder;
    final borderRadius = fawStyle.buttonStyle?.borderRadius?[t];
    if (borderRadius == null) return null;
    return RoundedRectangleBorder(borderRadius: borderRadius);
  }

  TextStyle? _textStyle(ButtonType t) {
    final style = fawStyle.buttonStyle?.textStyle?[t];
    if (style != null) return style;
    final theme = switch (t) {
      .text => _theme.textButtonTheme.style?.textStyle?.resolve({}),
      .outlined => _theme.outlinedButtonTheme.style?.textStyle?.resolve({}),
      .elevated => _theme.elevatedButtonTheme.style?.textStyle?.resolve({}),
      .input => _theme.inputDecorationTheme.labelStyle,
    };
    return theme?.copyWith(
      color: switch (t) {
        .text => fawStyle.primaryColor,
        .outlined => fawStyle.textTheme?.bodyMedium?.color,
        .elevated => fawStyle.textTheme?.bodyMedium?.color,
        .input => null,
      },
    );
  }
}

enum ButtonType { text, outlined, elevated, input }

class ButtonProperties<T>(
  final Map<ButtonType, T> _values,
) {
  static ButtonProperties<T> all<T>(T value) => _ButtonPropertiesAll(value);

  T? resolve(ButtonType type) => _values[type];

  T? operator [](ButtonType type) => resolve(type);

  ButtonProperties<T> copyWith(Map<ButtonType, T> values) {
    var newValues = Map<ButtonType, T>.from(_values);
    if (this is _ButtonPropertiesAll<T>) {
      newValues = ButtonType.values.toMap(
        (e) => MapEntry(e, (this as _ButtonPropertiesAll<T>).value),
      );
    }
    newValues.addAll(values);
    return ButtonProperties(newValues);
  }
}

class _ButtonPropertiesAll<T>(final T value) extends ButtonProperties<T> {
  this : super({});

  @override
  T resolve(ButtonType type) => value;
}
