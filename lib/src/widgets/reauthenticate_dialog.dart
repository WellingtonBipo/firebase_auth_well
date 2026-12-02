import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:utils_well/utils_well.dart';

import 'package:firebase_auth_well/src/faw_service.dart';
import 'package:firebase_auth_well/src/faw_widget.dart';
import 'package:firebase_auth_well/src/widgets/scaffold.dart';
import 'package:firebase_auth_well/src/widgets/provider_button.dart';
import 'package:firebase_auth_well/src/widgets/text_field_suffix.dart';

/// Implementation of [FAWWidget.showReauthenticateDialog].
Future<bool> showReauthenticateDialogInternal(
  BuildContext context, {
  String? title,
  String? message,
  bool barrierDismissible = true,
}) async {
  final methods = FAWServiceInternal.reauthenticateMethods();
  if (!methods.password && !methods.google && !methods.apple) return false;
  final result = await showDialog<bool>(
    context: context,
    barrierDismissible: barrierDismissible,
    builder: (context) => Theme(
      data: FAWScaffold.themeData(context),
      child: _ReauthenticateDialog(
        title: title,
        message: message,
        email: FAWService.user.email,
        methods: methods,
      ),
    ),
  );
  return result ?? false;
}

class _ReauthenticateDialog extends StatefulWidget {
  const _ReauthenticateDialog({
    required this.title,
    required this.message,
    required this.email,
    required this.methods,
  });

  final String? title;
  final String? message;
  final String? email;
  final ({bool password, bool google, bool apple}) methods;

  @override
  State<_ReauthenticateDialog> createState() => _ReauthenticateDialogState();
}

class _ReauthenticateDialogState extends State<_ReauthenticateDialog> {
  final _passwordController = TextEditingController();
  final _passwordFocusNode = FocusNode();

  var _obscureText = true;
  var _loading = false;
  String? _error;

  bool get _showApple =>
      widget.methods.apple &&
      !kIsWeb &&
      defaultTargetPlatform == TargetPlatform.iOS;

  @override
  void dispose() {
    _passwordController.dispose();
    _passwordFocusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final copy = context.uiCopy;
    final hasProviders = widget.methods.google || _showApple;
    return PopScope(
      canPop: !_loading,
      child: AlertDialog(
        backgroundColor: context.backgroundColor,
        title: Text(widget.title ?? copy.reauthenticateTitle),
        content: ConstrainedBox(
          constraints: BoxConstraints(maxWidth: 400),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: .min,
              crossAxisAlignment: .stretch,
              children: [
                Text(widget.message ?? copy.reauthenticateMessage),
                if (widget.methods.password) ...[
                  SizedBox(height: 20),
                  ?widget.email?.let(
                    (e) => Padding(
                      padding: .only(bottom: 12),
                      child: Text(e, style: context.textTheme.labelLarge),
                    ),
                  ),
                  _passwordField(),
                  SizedBox(height: 15),
                  ElevatedButton(
                    onPressed: _loading ? null : _confirmPassword,
                    child: _loading
                        ? SizedBox.square(
                            dimension: 18,
                            child: CircularProgressIndicator(strokeWidth: 2.5),
                          )
                        : Text(copy.reauthenticateButton),
                  ),
                ],
                if (hasProviders) ...[
                  SizedBox(height: 20),
                  if (widget.methods.password)
                    Padding(
                      padding: .only(bottom: 15),
                      child: Align(
                        child: Text(
                          copy.orContinueWith,
                          style: context.textTheme.labelMedium,
                        ),
                      ),
                    ),
                  Row(
                    spacing: 10,
                    children: [
                      if (widget.methods.google)
                        ProviderButton(
                          provider: .google,
                          onTap: _loading
                              ? null
                              : () => _confirmProvider(.google),
                        ),
                      if (_showApple)
                        ProviderButton(
                          provider: .apple,
                          onTap: _loading
                              ? null
                              : () => _confirmProvider(.apple),
                        ),
                    ],
                  ),
                ],
                ?_error?.let(
                  (e) => Padding(
                    padding: .only(top: 15),
                    child: Text(
                      e,
                      textAlign: .center,
                      style: context.textTheme.bodySmall?.copyWith(
                        color: Theme.of(context).colorScheme.error,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: _loading ? null : () => Navigator.of(context).pop(false),
            child: Text(copy.reauthenticateCancel),
          ),
        ],
      ),
    );
  }

  Widget _passwordField() {
    return TextField(
      focusNode: _passwordFocusNode,
      controller: _passwordController,
      obscureText: _obscureText,
      enabled: !_loading,
      autofocus: !widget.methods.google && !_showApple,
      autofillHints: [AutofillHints.password],
      onSubmitted: (_) => _confirmPassword(),
      decoration: InputDecoration(
        labelText: context.uiCopy.passwordLabel,
        hintText: context.uiCopy.passwordHint,
        suffixIcon: TextFieldSuffix(
          obscureText: () => _obscureText,
          onTapObscure: () => setState(() => _obscureText = !_obscureText),
        ),
      ),
    );
  }

  Future<void> _confirmPassword() async {
    if (_loading) return;
    final password = _passwordController.text.trim();
    if (password.isEmpty) {
      setState(() => _error = context.uiCopy.passwordEmpty);
      return;
    }
    _passwordFocusNode.unfocus();
    TextInput.finishAutofillContext();
    await _run(() => FAWServiceInternal.reauthenticateEmail(password));
  }

  Future<void> _confirmProvider(LoginProviderType type) =>
      _run(() => FAWServiceInternal.reauthenticateProvider(type));

  Future<void> _run(
    Future<Result<void, FAWServiceReauthenticateException>> Function() action,
  ) async {
    setState(() {
      _loading = true;
      _error = null;
    });
    final result = await action();
    if (!mounted) return;
    if (result.isSuccess) {
      Navigator.of(context).pop(true);
      return;
    }
    final copy = context.uiCopy;
    final error = switch (result.getFailure()!) {
      FAWServiceReauthenticateExceptionWrongPassword() =>
        copy.reauthenticatePasswordWrong,
      FAWServiceReauthenticateExceptionUserMismatch() =>
        copy.reauthenticateUserMismatch,
      FAWServiceReauthenticateExceptionTooManyRequests() =>
        copy.tooManyRequests,
      FAWServiceReauthenticateExceptionCancel() => null,
      final FAWServiceUnknownError e =>
        copy.handleUnknownError?.call(e) ?? copy.unknownError,
    };
    setState(() {
      _loading = false;
      _error = error;
    });
  }
}
