import 'package:cupertino_ui/cupertino_ui.dart' show CupertinoIcons;
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';

import '../core/app_theme.dart';
import '../data/watch.dart';

/// خانة كتابة بخط تحتها، نفس الشكل في كل النماذج.
class LineField extends StatefulWidget {
  final String label;
  final TextEditingController controller;
  final String? autofill;
  final TextInputType keyboard;
  final TextCapitalization capitalize;
  final List<TextInputFormatter>? formatters;
  final FormFieldValidator<String>? validator;
  final ValueChanged<String>? onSubmitted;
  final bool last;

  /// كلمة سر: مخفية ومعاها زر العين.
  final bool secret;

  const LineField({
    super.key,
    required this.label,
    required this.controller,
    this.autofill,
    this.keyboard = TextInputType.text,
    this.capitalize = TextCapitalization.none,
    this.formatters,
    this.validator,
    this.onSubmitted,
    this.last = false,
    this.secret = false,
  });

  @override
  State<LineField> createState() => _LineFieldState();
}

class _LineFieldState extends State<LineField> {
  late bool _hidden = widget.secret;

  @override
  Widget build(BuildContext context) {
    const label = TextStyle(fontSize: 17, color: AppColors.deepGold);

    return Padding(
      padding: const EdgeInsets.only(top: 12),
      child: TextFormField(
        controller: widget.controller,
        autofillHints: widget.autofill == null ? null : [widget.autofill!],
        keyboardType: widget.keyboard,
        textCapitalization: widget.capitalize,
        inputFormatters: widget.formatters,
        obscureText: _hidden,
        autocorrect: !widget.secret,
        enableSuggestions: !widget.secret,
        textInputAction:
            widget.last ? TextInputAction.done : TextInputAction.next,
        onFieldSubmitted: widget.onSubmitted,
        autovalidateMode: AutovalidateMode.onUserInteractionIfError,
        validator: widget.validator,
        cursorColor: AppColors.deepGold,
        cursorWidth: 1.5,
        style: const TextStyle(fontSize: 17, color: AppColors.ink),
        decoration: InputDecoration(
          labelText: widget.label,
          labelStyle: label,
          floatingLabelStyle: label,
          errorMaxLines: 2,
          contentPadding: const EdgeInsets.symmetric(vertical: 10),
          enabledBorder: const UnderlineInputBorder(
            borderSide: BorderSide(color: AppColors.border),
          ),
          focusedBorder: const UnderlineInputBorder(
            borderSide: BorderSide(color: AppColors.gold, width: 2),
          ),
          suffixIcon: widget.secret
              ? IconButton(
                  tooltip: _hidden ? 'Show password' : 'Hide password',
                  onPressed: () => setState(() => _hidden = !_hidden),
                  icon: Icon(
                    _hidden
                        ? CupertinoIcons.eye
                        : CupertinoIcons.eye_slash,
                    size: 22,
                    color: AppColors.deepGold,
                  ),
                )
              : null,
        ),
      ),
    );
  }
}

/// فحص الخانات المشتركة بين النماذج.
abstract final class FieldCheck {
  static final RegExp _email = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');

  static final List<TextInputFormatter> phoneInput = [
    FilteringTextInputFormatter.allow(RegExp(r'[0-9+() -]')),
  ];

  static final List<TextInputFormatter> priceInput = [
    FilteringTextInputFormatter.allow(RegExp(r'[0-9.,]')),
  ];

  static String? price(String? value) =>
      parsePrice(value) == null ? 'Enter a price like 2,450' : null;

  static FormFieldValidator<String> filled(String message) =>
      (value) => (value ?? '').trim().isEmpty ? message : null;

  static String? phone(String? value) {
    final digits = (value ?? '').replaceAll(RegExp(r'[^0-9]'), '');
    return digits.length < 7 ? 'Enter a phone number we can call' : null;
  }

  static String? email(String? value) =>
      _email.hasMatch((value ?? '').trim())
          ? null
          : 'Enter an email like name@example.com';

  static String? newPassword(String? value) => (value ?? '').length < 8
      ? 'Use at least 8 characters'
      : null;
}
