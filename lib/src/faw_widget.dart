import 'dart:async';

import 'package:firebase_auth_well/src/faw_service.dart';
import 'package:firebase_auth_well/src/u_i_copy.dart';
import 'package:firebase_auth_well/src/widgets/reauthenticate_dialog.dart';
import 'package:firebase_auth_well/src/widgets/scaffold.dart';
import 'package:material_ui/material_ui.dart';
import 'package:utils_well/utils_well.dart';

import 'screens/login_screen.dart';
import 'screens/reset_password_screen.dart';
import 'screens/sign_up_screen.dart';
import 'screens/verify_email_screen.dart';

export 'package:firebase_auth_well/src/u_i_copy.dart';
export 'package:firebase_auth_well/src/widgets/scaffold.dart'
    show ButtonProperties, ButtonType;

class const FAWWidget({
  required final FutureOr<String> Function() routeLoginSuccess,
  final FutureOr<String?> Function()? routeAutoLoginSuccess,
  final FutureOr<String> Function()? routeSignUpSuccess,
  required final FAWWidgetSettings settings,
  final FAWWidgetStyle? style,
  super.key,
}) extends StatelessWidget {
  //
  /// Shows a dialog asking the logged user to sign in again, so the app can
  /// confirm a sensitive action (delete account, change email or password,
  /// ...) or recover from a Firebase `requires-recent-login` error.
  ///
  /// The dialog offers only the methods linked to the current account:
  /// password (email shown, only the password is asked), Google and Apple.
  ///
  /// Returns `true` when the user was reauthenticated and `false` when the
  /// dialog was dismissed or no reauthentication method is available.
  ///
  /// Throws [FAWServiceExceptionUserNotLogged] if there is no logged user.
  static Future<bool> showReauthenticateDialog(
    BuildContext context, {
    String? title,
    String? message,
    bool barrierDismissible = true,
  }) => showReauthenticateDialogInternal(
    context,
    title: title,
    message: message,
    barrierDismissible: barrierDismissible,
  );

  @override
  Widget build(BuildContext context) {
    FAWServiceInternal.settings = settings;
    FAWServiceInternal.style = style;
    return Navigator(
      onGenerateRoute: (settings) {
        Route b(WidgetBuilder builder) =>
            MaterialPageRoute(settings: settings, builder: builder);
        return switch (settings.name) {
          '/login' => b((_) => LoginScreen()),
          '/sign-up' => b((_) => SignUpScreen()),
          '/verify-email' => b((_) => VerifyEmailScreen()),
          '/reset-password' => b((_) => ResetPasswordScreen()),
          _ => b((_) => LoginScreen()),
        };
      },
    );
  }
}

class const FAWResetPasswordScreen({super.email, super.key})
    extends ResetPasswordScreen {}

class const FAWWidgetSettings({
  final bool mustHaveEmailVerified = false,
  final int minPasswordLength = 8,
  final WhenLogoutCallback? whenLogout,
  final LoadAfterAuthenticateCallback? loadAfterAuthenticate,
  final ConvertUnknownErrorCallback? convertUnknownError,
  final Widget? Function(BuildContext context)? whenLoadingAutoLogin,
  final UICopy uiCopy = const UICopy(),

  /// Text shown at the bottom of the login screen (e.g. `'v1.2.3'`).
  final String? appVersion,

  /// Button shown on the right side of the screens' app bar.
  final FAWAppBarAction? Function(FAWScreen screen)? appBarAction,
});

/// Identifies which FAW screen an app bar belongs to.
enum FAWScreen { login, signUp, verifyEmail, resetPassword }

/// Button shown on the right side of the app bar of the FAW screens.
///
/// [onPressed] receives the [FAWScreen] the app bar belongs to.
/// [showOn] limits the screens where the button appears (all by default).
class const FAWAppBarAction({
  required final Widget icon,
  required final void Function() onTap,
  final String? tooltip,
}) {}

class const FAWWidgetStyle({
  final Brightness? brightness,
  final FAWAppBarStyle? appBar,
  final FAWLogo? logo,
  final MaterialColor? primaryColor,
  final MaterialColor? secondaryColor,
  final Color? backgroundColor,
  final TextTheme? textTheme,
  final FAWButtonStyle? buttonStyle,
  final FAWDialogsStyle? dialogs,
});

class FAWAppBarStyle {
  const FAWAppBarStyle({this.height});

  final double? height;
}

class const FAWLogo({
  final Widget? Function(BuildContext context, double animation)? logotype,
  final Widget? Function(BuildContext context, double animation)? slogan,
  final Widget? Function(BuildContext context, double animation)? brandMark,
  final BoxConstraints? brandMarkConstraints,
}) {}

class FAWButtonStyle({
  final ButtonProperties<BorderRadius>? borderRadius,
  final ButtonProperties<EdgeInsets>? padding,
  final ButtonProperties<TextStyle>? textStyle,
  final ButtonProperties<ShapeBorder>? shapeBorder,
  final ButtonProperties<Color>? foregroundColor,
  final ButtonProperties<Color>? backgroundColor,
}) {}

class const FAWDialogsStyle({
  final BorderRadiusGeometry? borderRadius,
  final Color? backgroundColor,
});

extension FAWWidgetInternal on BuildContext {
  ThemeData get theme => Theme.of(this);

  bool get isLight => fawStyle.brightness == Brightness.light;

  FAWWidgetSettings get fawSettings => FAWServiceInternal.settings;
  UICopy get uiCopy => fawSettings.uiCopy;

  FAWWidgetStyle get fawStyle {
    final style = FAWServiceInternal.style;
    return FAWWidgetStyle(
      brightness: style?.brightness ?? theme.brightness,
      primaryColor:
          style?.primaryColor ??
          theme.primaryColor.letType<MaterialColor>() ??
          MaterialColor(theme.primaryColor.toARGB32(), const {}),
      secondaryColor: style?.secondaryColor,
      backgroundColor: style?.backgroundColor ?? theme.scaffoldBackgroundColor,
      textTheme: style?.textTheme ?? theme.textTheme,
      logo: style?.logo,
      appBar: style?.appBar,
      buttonStyle: style?.buttonStyle,
      dialogs: style?.dialogs,
    );
  }

  TextTheme get textTheme => fawStyle.textTheme!;

  Color get backgroundColor =>
      fawStyle.backgroundColor ?? theme.scaffoldBackgroundColor;

  String? validateEmail(String email) =>
      email.isEmpty ? uiCopy.emailEmpty : null;

  String? validatePassword(String password) {
    if (password.isEmpty) return uiCopy.passwordEmpty;
    final min = fawSettings.minPasswordLength;
    if (password.length < min) return uiCopy.passwordTooShort(min);
    return null;
  }

  void showFawMessage(String message, {bool error = true}) {
    showSnackBar(
      context: this,
      message: message,
      backgroundColor:
          fawStyle.secondaryColor ??
          theme.snackBarTheme.backgroundColor ??
          theme.colorScheme.onError,
      borderRadius: fawStyle.buttonStyle?.borderRadius?.resolve(.elevated),
      textStyle: theme.textTheme.bodyMedium?.copyWith(
        color: textTheme.bodyMedium?.color,
      ),
    );
  }

  void showFawUnknownError(FAWServiceUnknownError error, [String? message]) {
    showFawMessage(
      uiCopy.handleUnknownError?.call(error) ?? message ?? uiCopy.unknownError,
    );
  }

  Future<void> navigateAuthSuccess([AuthUser? user]) async {
    final faw = findAncestorWidgetOfExactType<FAWWidget>()!;
    final nav = Navigator.of(this);
    if (FAWServiceInternal.settings.mustHaveEmailVerified &&
        user?.emailVerified == false) {
      await nav.pushNamed('/verify-email', arguments: user);
      return;
    }
    final signUpRoute = user?.isNewUser == true
        ? await faw.routeSignUpSuccess?.call()
        : null;
    _rootReplacer()(signUpRoute ?? await faw.routeLoginSuccess());
  }

  Future<void> navigateAutoLoginSuccess() async {
    final faw = findAncestorWidgetOfExactType<FAWWidget>()!;
    var route = await faw.routeLoginSuccess();
    if (faw.routeAutoLoginSuccess != null) {
      final r = await faw.routeAutoLoginSuccess!();
      if (r == null) return;
      route = r;
    }
    _rootReplacer(false)(route);
  }

  void Function(String route) _rootReplacer([bool withAnimation = true]) {
    final navigator = Navigator.of(this, rootNavigator: true);
    return (routeName) {
      final routeSettings = RouteSettings(name: routeName);
      final route = navigator.widget.onGenerateRoute?.call(routeSettings);

      if (route != null && withAnimation) {
        navigator.pushReplacement(route);
        return;
      }

      if (route is ModalRoute) {
        navigator.pushReplacement(
          PageRouteBuilder(
            settings: RouteSettings(name: routeName),
            transitionDuration: Duration.zero,
            reverseTransitionDuration: Duration.zero,
            pageBuilder: route.buildPage,
          ),
        );
        return;
      }

      navigator.pushReplacementNamed(routeName);
    };
  }
}
