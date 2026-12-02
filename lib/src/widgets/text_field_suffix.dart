import 'package:material_ui/material_ui.dart';
import 'package:utils_well/utils_well.dart';

class const TextFieldSuffix({
  final bool Function()? obscureText,
  final VoidCallback? onTapObscure,
  final bool showCleanButton = true,
  super.key,
}) extends StatefulWidget {
  @override
  State<TextFieldSuffix> createState() => _TextFieldSuffixState();
}

class _TextFieldSuffixState extends State<TextFieldSuffix> {
  TextEditingController? _controller;

  @override
  void initState() {
    super.initState();
    _subscribe();
  }

  @override
  void dispose() {
    _controller?.removeListener(_setState);
    super.dispose();
  }

  @override
  void didUpdateWidget(covariant TextFieldSuffix oldWidget) {
    super.didUpdateWidget(oldWidget);
    _subscribe();
  }

  void _setState() => setState(() {});

  void _subscribe() {
    final editableTextState = context
        .findAncestorStateOfType<State<TextField>>()
        ?.letType<TextSelectionGestureDetectorBuilderDelegate>()
        ?.editableTextKey
        .currentState;
    _controller?.removeListener(_setState);
    _controller = editableTextState?.widget.controller;
    _controller?.addListener(_setState);
  }

  @override
  Widget build(BuildContext context) {
    final obscureWidget = widget.obscureText?.let(
      (e) => IconButton(
        icon: Icon(e() ? Icons.visibility : Icons.visibility_off),
        style: IconButton.styleFrom(
          tapTargetSize: .shrinkWrap,
        ),
        onPressed: () {
          widget.onTapObscure?.call();
          _setState();
        },
      ),
    );

    final cleanWidget = _controller?.let(
      (c) => c.text.isEmpty
          ? null
          : IconButton(
              icon: Icon(Icons.clear),
              style: IconButton.styleFrom(
                tapTargetSize: .shrinkWrap,
              ),
              onPressed: () => _controller?.clear(),
            ),
    );

    return Row(
      mainAxisSize: .min,
      children: [
        ?cleanWidget,
        ?obscureWidget,
        if (cleanWidget != null || obscureWidget != null)
          SizedBox(width: MediaQuery.textScalerOf(context).scale(6)),
      ],
    );
  }
}
