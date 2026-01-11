import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:runway/style/app_colors.dart';
import 'package:runway/style/app_theme.dart';

class MoneyFormField extends StatefulWidget {
  final TextEditingController? controller;
  final String label;

  final Function(String)? onChanged;
  final FormFieldValidator<String>? validator;

  const MoneyFormField({
    super.key,
    required this.label,
    this.controller,
    this.onChanged,
    this.validator,
  });

  @override
  State<MoneyFormField> createState() => _MoneyFormFieldState();
}

class _MoneyFormFieldState extends State<MoneyFormField> {
  late TextEditingController _controller;

  @override
  initState() {
    super.initState();
    _controller = widget.controller ?? TextEditingController(text: '0.00');
    _controller.addListener(_onSelectionChanged);
  }

  @override
  void dispose() {
    _controller.removeListener(_onSelectionChanged);
    if (widget.controller == null) {
      _controller.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: _controller,
      decoration: AppTheme.buildInputDecoration(
        context,
        labelText: widget.label,
        prefixIcon: Icon(
          Icons.attach_money,
          color: AppColors.of(context).textSecondary,
        ),
      ),
      keyboardType: const TextInputType.numberWithOptions(),
      inputFormatters: [_MoneyInputFormatter()],
      onChanged: widget.onChanged,
      validator: widget.validator,
    );
  }

  void _onSelectionChanged() {
    final text = _controller.text;
    if (_controller.selection.baseOffset != text.length) {
      _controller.selection = TextSelection.collapsed(offset: text.length);
    }
  }
}

class _MoneyInputFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    final digits = newValue.text.replaceAll(RegExp(r'[^\d]'), '');
    if (digits.isEmpty) {
      return _build(0);
    } else {
      return _build(int.parse(digits));
    }
  }

  TextEditingValue _build(int value) {
    final text = (value / 100).toStringAsFixed(2);
    return TextEditingValue(
      text: text,
      selection: TextSelection.collapsed(offset: text.length),
    );
  }
}
