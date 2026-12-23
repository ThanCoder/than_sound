import 'package:material_ui/material_ui.dart';

import '../build_context_x.dart';

Future<String?> showPromptAlertDialog(
  BuildContext context, {
  required PromptAlertDialogProps props,
}) async {
  return await showDialog<String>(
    context: context,
    barrierDismissible: props.barrierDismissible,
    builder: (context) => PromptAlertDialog(props: props),
  );
}

class PromptAlertDialogProps {
  final String promptText;
  final String? confirmText;
  final String? closeText;
  final String? title;
  final int? maxLines;

  final Color? confirmColor;
  final Color? confirmForegroundColor;
  final Color? closeColor;
  final Color? closeForegroundColor;
  final String? Function(String text)? onErrorCheck;
  final void Function(TextEditingController controller, String text)? onChanged;
  final bool barrierDismissible;

  const new({
    required this.promptText,
    this.confirmText,
    this.closeText,
    this.title,
    this.maxLines,
    this.confirmColor,
    this.confirmForegroundColor,
    this.closeColor,
    this.closeForegroundColor,
    this.onErrorCheck,
    this.barrierDismissible = true,
    this.onChanged,
  });
}

class PromptAlertDialog extends StatefulWidget {
  const PromptAlertDialog({super.key, required this.props});
  final PromptAlertDialogProps props;

  @override
  State<PromptAlertDialog> createState() => _PromptAlertDialogState();
}

class _PromptAlertDialogState extends State<PromptAlertDialog> {
  final con = TextEditingController();
  final focusNode = FocusNode();
  late PromptAlertDialogProps _props;

  @override
  void initState() {
    _props = widget.props;
    con.text = _props.promptText;
    focusNode.requestFocus();
    super.initState();
    if (_props.onChanged != null) {
      _props.onChanged?.call(con, _props.promptText);
    }
    if (_props.onErrorCheck != null) {
      onChanged(con.text);
    }
  }

  @override
  void dispose() {
    con.dispose();
    focusNode.dispose();
    super.dispose();
  }

  void onChanged(String val) {
    _props.onChanged?.call(con, val);
    final res = _props.onErrorCheck?.call(val);
    if (res != null) {
      errorText = res;
      setState(() {});
      return;
    }
    if (errorText != null) {
      setState(() {
        errorText = null;
      });
    }
  }

  ColorScheme get col => Theme.of(context).colorScheme;
  String? errorText;

  @override
  Widget build(BuildContext context) {
    return AlertDialog.adaptive(
      title: Text(
        _props.title ?? 'Prompt',
        style: TextStyle(color: col.onSurface),
      ),
      scrollable: true,
      backgroundColor: col.surface,
      content: _formWidget,
      actions: [
        FilledButton(
          style: FilledButton.styleFrom(
            backgroundColor: _props.closeColor ?? col.surfaceContainer,
            foregroundColor: _props.closeForegroundColor ?? col.onSurface,
          ),
          onPressed: () {
            context.pop();
          },
          child: Text(_props.closeText ?? 'Close'),
        ),
        FilledButton(
          style: FilledButton.styleFrom(
            backgroundColor: _props.confirmColor ?? col.primaryContainer,
            foregroundColor:
                _props.confirmForegroundColor ?? col.onPrimaryContainer,
          ),
          onPressed: errorText != null
              ? null
              : () {
                  context.pop<String>(con.text);
                },
          child: Text(_props.confirmText ?? 'Confirm'),
        ),
      ],
    );
  }

  Widget get _formWidget {
    return TextField(
      controller: con,
      focusNode: focusNode,
      decoration: InputDecoration(
        border: OutlineInputBorder(),
        errorText: errorText,
      ),
      maxLines: _props.maxLines,
      onChanged: onChanged,
      onSubmitted: (value) {
        if (errorText != null) return;
        Navigator.pop<String>(context, con.text.trim());
      },
    );
  }
}
