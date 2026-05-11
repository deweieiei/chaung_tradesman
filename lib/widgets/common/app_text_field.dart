import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class AppTextField extends StatefulWidget {
  final String         label;
  final String?        hint;
  final TextEditingController? controller;
  final bool           obscureText;
  final TextInputType? keyboardType;
  final String?        errorText;
  final Widget?        prefixIcon;
  final Widget?        suffixIcon;
  final int?           maxLines;
  final int?           maxLength;
  final ValueChanged<String>? onChanged;
  final List<TextInputFormatter>? inputFormatters;
  final bool           enabled;
  final FocusNode?     focusNode;
  final TextInputAction? textInputAction;
  final VoidCallback?  onEditingComplete;
  final FormFieldValidator<String>? validator;

  const AppTextField({
    super.key,
    required this.label,
    this.hint,
    this.controller,
    this.obscureText       = false,
    this.keyboardType,
    this.errorText,
    this.prefixIcon,
    this.suffixIcon,
    this.maxLines          = 1,
    this.maxLength,
    this.onChanged,
    this.inputFormatters,
    this.enabled           = true,
    this.focusNode,
    this.textInputAction,
    this.onEditingComplete,
    this.validator,
  });

  @override
  State<AppTextField> createState() => _AppTextFieldState();
}

class _AppTextFieldState extends State<AppTextField> {
  bool _obscure = true;

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller:         widget.controller,
      obscureText:        widget.obscureText ? _obscure : false,
      keyboardType:       widget.keyboardType,
      maxLines:           widget.obscureText ? 1 : widget.maxLines,
      maxLength:          widget.maxLength,
      onChanged:          widget.onChanged,
      inputFormatters:    widget.inputFormatters,
      enabled:            widget.enabled,
      focusNode:          widget.focusNode,
      textInputAction:    widget.textInputAction,
      onEditingComplete:  widget.onEditingComplete,
      validator:          widget.validator,
      decoration: InputDecoration(
        labelText:  widget.label,
        hintText:   widget.hint,
        errorText:  widget.errorText,
        prefixIcon: widget.prefixIcon,
        suffixIcon: widget.obscureText
            ? IconButton(
                icon: Icon(_obscure
                    ? Icons.visibility_off_outlined
                    : Icons.visibility_outlined),
                onPressed: () => setState(() => _obscure = !_obscure),
              )
            : widget.suffixIcon,
      ),
    );
  }
}
