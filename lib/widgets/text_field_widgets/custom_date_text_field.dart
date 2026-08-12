import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_sizer/flutter_sizer.dart';
import 'package:flutter/foundation.dart';

import '../constants.dart';

enum TextFieldBorderType { underline, full }

class CustomTextField extends StatelessWidget {
  final TextEditingController controller;
  final String? hintText;
  final bool readOnly;
  final VoidCallback? onTap;
  final Color? fillColor;
  final ValueChanged<String>? onChanged;
  final IconData? prefixIcon;
  final IconData? suffixIcon;
  final Widget? suffixWidget;
  final int maxLength;
  final TextFieldBorderType borderType;
  final FormFieldValidator<String>? validator;
  final TextInputType? keyboardType;
  final TextInputAction? textInputAction;
  final bool? autofocus;
  final double? height;
  final Color? borderClr;
  final Color? focusedBorderColor;
  final Color? errorBorderColor;
  final double? borderWidth;
  final FocusNode? focusNode;
  final ValueChanged<String>? onFieldSubmitted;
  final bool obscureText;
  final TextAlign align;
  final double contentPadding;
  final double contentPaddingHeight;
  final bool enable;
  final List<TextInputFormatter>? inputFormatters;
  final double? radius;

  const CustomTextField({
    Key? key,
    required this.controller,
    this.hintText,
    this.readOnly = false,
    this.onTap,
    this.onChanged,
    this.maxLength = 1,
    this.fillColor,
    this.prefixIcon,
    this.suffixIcon,
    this.suffixWidget,
    this.borderType = TextFieldBorderType.underline,
    this.validator,
    this.keyboardType,
    this.textInputAction,
    this.autofocus = false,
    this.height,
    this.borderClr,
    this.focusedBorderColor,
    this.errorBorderColor,
    this.borderWidth,
    this.obscureText = false,
    this.focusNode,
    this.onFieldSubmitted,
    this.align = TextAlign.start,
    this.contentPadding = 12,
    this.contentPaddingHeight = 1.6,
    this.enable = true,
    this.inputFormatters,
    this.radius,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    // ✅ Use TextFormField with spell check enabled on web
    if (kIsWeb && !obscureText) {
      return _WebSpellTextField(
        controller: controller,
        hintText: hintText,
        readOnly: readOnly,
        onTap: onTap,
        fillColor: fillColor,
        onChanged: onChanged,
        prefixIcon: prefixIcon,
        suffixIcon: suffixIcon,
        suffixWidget: suffixWidget,
        maxLength: maxLength,
        borderType: borderType,
        validator: validator,
        keyboardType: keyboardType,
        textInputAction: textInputAction,
        autofocus: autofocus ?? false,
        height: height,
        borderClr: borderClr,
        focusedBorderColor: focusedBorderColor,
        errorBorderColor: errorBorderColor,
        borderWidth: borderWidth,
        focusNode: focusNode,
        onFieldSubmitted: onFieldSubmitted,
        align: align,
        contentPadding: contentPadding,
        contentPaddingHeight: contentPaddingHeight,
        enable: enable,
        inputFormatters: inputFormatters,
        radius: radius,
      );
    }

    // ✅ Use regular TextFormField on mobile/desktop or for password fields
    return _MobileTextField(
      controller: controller,
      hintText: hintText,
      readOnly: readOnly,
      onTap: onTap,
      fillColor: fillColor,
      onChanged: onChanged,
      prefixIcon: prefixIcon,
      suffixIcon: suffixIcon,
      suffixWidget: suffixWidget,
      maxLength: maxLength,
      borderType: borderType,
      validator: validator,
      keyboardType: keyboardType,
      textInputAction: textInputAction,
      autofocus: autofocus ?? false,
      height: height,
      borderClr: borderClr,
      focusedBorderColor: focusedBorderColor,
      errorBorderColor: errorBorderColor,
      borderWidth: borderWidth,
      focusNode: focusNode,
      onFieldSubmitted: onFieldSubmitted,
      obscureText: obscureText,
      align: align,
      contentPadding: contentPadding,
      contentPaddingHeight: contentPaddingHeight,
      enable: enable,
      inputFormatters: inputFormatters,
      radius: radius,
    );
  }
}

// ✅ Web-specific implementation with spell check
class _WebSpellTextField extends StatefulWidget {
  final TextEditingController controller;
  final String? hintText;
  final bool readOnly;
  final VoidCallback? onTap;
  final Color? fillColor;
  final ValueChanged<String>? onChanged;
  final IconData? prefixIcon;
  final IconData? suffixIcon;
  final Widget? suffixWidget;
  final int maxLength;
  final TextFieldBorderType borderType;
  final FormFieldValidator<String>? validator;
  final TextInputType? keyboardType;
  final TextInputAction? textInputAction;
  final bool autofocus;
  final double? height;
  final Color? borderClr;
  final Color? focusedBorderColor;
  final Color? errorBorderColor;
  final double? borderWidth;
  final FocusNode? focusNode;
  final ValueChanged<String>? onFieldSubmitted;
  final TextAlign align;
  final double contentPadding;
  final double contentPaddingHeight;
  final bool enable;
  final List<TextInputFormatter>? inputFormatters;
  final double? radius;

  const _WebSpellTextField({
    required this.controller,
    this.hintText,
    this.readOnly = false,
    this.onTap,
    this.fillColor,
    this.onChanged,
    this.prefixIcon,
    this.suffixIcon,
    this.suffixWidget,
    this.maxLength = 1,
    this.borderType = TextFieldBorderType.underline,
    this.validator,
    this.keyboardType,
    this.textInputAction,
    this.autofocus = false,
    this.height,
    this.borderClr,
    this.focusedBorderColor,
    this.errorBorderColor,
    this.borderWidth,
    this.focusNode,
    this.onFieldSubmitted,
    this.align = TextAlign.start,
    this.contentPadding = 12,
    this.contentPaddingHeight = 1.6,
    this.enable = true,
    this.inputFormatters,
    this.radius,
  });

  @override
  State<_WebSpellTextField> createState() => _WebSpellTextFieldState();
}

class _WebSpellTextFieldState extends State<_WebSpellTextField> {
  late FocusNode _focusNode;

  @override
  void initState() {
    super.initState();
    _focusNode = widget.focusNode ?? FocusNode();
  }

  @override
  void dispose() {
    if (widget.focusNode == null) {
      _focusNode.dispose();
    }
    super.dispose();
  }

  InputBorder _getBorder({
    required BuildContext context,
    required bool enabled,
    required Color color,
    required double width,
  }) {
    if (!enabled) {
      return widget.borderType == TextFieldBorderType.full
          ? OutlineInputBorder(
              borderRadius: BorderRadius.circular(widget.radius ?? 6),
              borderSide: BorderSide.none,
            )
          : const UnderlineInputBorder(
              borderSide: BorderSide.none,
            );
    }

    switch (widget.borderType) {
      case TextFieldBorderType.full:
        return OutlineInputBorder(
          borderRadius: BorderRadius.circular(widget.radius ?? 6),
          borderSide: BorderSide(color: color, width: width),
        );
      case TextFieldBorderType.underline:
        return UnderlineInputBorder(
          borderSide: BorderSide(color: color, width: width),
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    final Color effectiveBorderColor =
        widget.enable ? (widget.borderClr ?? borderColor) : Colors.transparent;

    final Color effectiveFocusColor = widget.focusedBorderColor ?? borderColor;

    final Color effectiveErrorColor = widget.errorBorderColor ?? borderColor;

    final double effectiveBorderWidth = widget.borderWidth ?? 1.2;

    final Color effectiveFillColor =
        widget.fillColor ?? (widget.enable ? gWhiteColor : gTapColor);

    final Color textColor = widget.enable ? gBlackColor : gGreyColor;

    final Color iconColor = widget.enable ? gHintTextColor : gGreyColor;

    return SizedBox(
      height: widget.height,
      child: Row(
        children: [
          // Prefix icon
          if (widget.prefixIcon != null)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8),
              child: Icon(
                widget.prefixIcon,
                size: 2.5.h,
                color: iconColor,
              ),
            ),

          // TextFormField with spell check
          Expanded(
            child: TextFormField(
              controller: widget.controller,
              enabled: widget.enable,
              readOnly: widget.readOnly,
              onTap: widget.onTap,
              onChanged: widget.onChanged,
              validator: widget.validator,
              maxLines: widget.maxLength,
              textAlign: widget.align,
              keyboardType: widget.keyboardType ?? TextInputType.text,
              textInputAction: widget.textInputAction ?? TextInputAction.done,
              autofocus: widget.autofocus,
              obscureText: false, focusNode: _focusNode,
              onFieldSubmitted: widget.onFieldSubmitted,
              inputFormatters: widget.inputFormatters,

              // ✅ CRITICAL: Enable spell check on web
              enableSuggestions: true,
              enableInteractiveSelection: true,
              autofillHints: const [],

              style: TextStyle(
                fontFamily: fontMedium,
                fontSize: fontSize12,
                color: textColor,
              ),
              decoration: InputDecoration(
                hintText: widget.hintText,
                hintStyle: TextStyle(
                  fontFamily: fontBook,
                  color: newLightGreyColor,
                  fontSize: fontSize10,
                ),
                filled: true,
                fillColor: effectiveFillColor,
                border: _getBorder(
                  context: context,
                  enabled: widget.enable,
                  color: effectiveBorderColor,
                  width: effectiveBorderWidth,
                ),
                enabledBorder: _getBorder(
                  context: context,
                  enabled: widget.enable,
                  color: effectiveBorderColor,
                  width: effectiveBorderWidth,
                ),
                focusedBorder: widget.enable
                    ? _getBorder(
                        context: context,
                        enabled: true,
                        color: effectiveFocusColor,
                        width: effectiveBorderWidth + 0.3,
                      )
                    : _getBorder(
                        context: context,
                        enabled: false,
                        color: Colors.transparent,
                        width: effectiveBorderWidth,
                      ),
                errorBorder: _getBorder(
                  context: context,
                  color: effectiveErrorColor,
                  width: effectiveBorderWidth,
                  enabled: widget.enable,
                ),
                focusedErrorBorder: _getBorder(
                  context: context,
                  color: effectiveErrorColor,
                  width: effectiveBorderWidth + 0.3,
                  enabled: widget.enable,
                ),
                isDense: true,
                contentPadding: EdgeInsets.symmetric(
                  horizontal: widget.contentPadding,
                  vertical: widget.contentPaddingHeight.h,
                ),
              ),
            ),
          ),

          // Suffix icon/widget
          if (widget.suffixWidget != null)
            widget.suffixWidget!
          else if (widget.suffixIcon != null)
            Padding(
              padding: const EdgeInsets.only(right: 8),
              child: Icon(
                widget.suffixIcon,
                size: 2.2.h,
                color: iconColor,
              ),
            ),
        ],
      ),
    );
  }
}

// ✅ Mobile/Desktop implementation (your original code)
class _MobileTextField extends StatelessWidget {
  const _MobileTextField({
    required this.controller,
    this.hintText,
    this.readOnly = false,
    this.onTap,
    this.fillColor,
    this.onChanged,
    this.prefixIcon,
    this.suffixIcon,
    this.suffixWidget,
    this.maxLength = 1,
    this.borderType = TextFieldBorderType.underline,
    this.validator,
    this.keyboardType,
    this.textInputAction,
    this.autofocus = false,
    this.height,
    this.borderClr,
    this.focusedBorderColor,
    this.errorBorderColor,
    this.borderWidth,
    this.focusNode,
    this.onFieldSubmitted,
    this.obscureText = false,
    this.align = TextAlign.start,
    this.contentPadding = 12,
    this.contentPaddingHeight = 1.6,
    this.enable = true,
    this.inputFormatters,
    this.radius,
  });

  final TextEditingController controller;
  final String? hintText;
  final bool readOnly;
  final VoidCallback? onTap;
  final Color? fillColor;
  final ValueChanged<String>? onChanged;
  final IconData? prefixIcon;
  final IconData? suffixIcon;
  final Widget? suffixWidget;
  final int maxLength;
  final TextFieldBorderType borderType;
  final FormFieldValidator<String>? validator;
  final TextInputType? keyboardType;
  final TextInputAction? textInputAction;
  final bool autofocus;
  final double? height;
  final Color? borderClr;
  final Color? focusedBorderColor;
  final Color? errorBorderColor;
  final double? borderWidth;
  final FocusNode? focusNode;
  final ValueChanged<String>? onFieldSubmitted;
  final bool obscureText;
  final TextAlign align;
  final double contentPadding;
  final double contentPaddingHeight;
  final bool enable;
  final List<TextInputFormatter>? inputFormatters;
  final double? radius;

  InputBorder _getBorder({
    required BuildContext context,
    required bool enabled,
    required Color color,
    required double width,
  }) {
    if (!enabled) {
      return borderType == TextFieldBorderType.full
          ? OutlineInputBorder(
              borderRadius: BorderRadius.circular(radius ?? 6),
              borderSide: BorderSide.none,
            )
          : const UnderlineInputBorder(
              borderSide: BorderSide.none,
            );
    }

    switch (borderType) {
      case TextFieldBorderType.full:
        return OutlineInputBorder(
          borderRadius: BorderRadius.circular(radius ?? 6),
          borderSide: BorderSide(color: color, width: width),
        );
      case TextFieldBorderType.underline:
        return UnderlineInputBorder(
          borderSide: BorderSide(color: color, width: width),
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    final Color effectiveBorderColor =
        enable ? (borderClr ?? borderColor) : Colors.transparent;

    final Color effectiveFocusColor = focusedBorderColor ?? borderColor;

    final Color effectiveErrorColor = errorBorderColor ?? borderColor;

    final double effectiveBorderWidth = borderWidth ?? 1.2;

    final Color effectiveFillColor =
        fillColor ?? (enable ? gWhiteColor : gTapColor);

    final Color textColor = enable ? gBlackColor : gGreyColor;

    final Color iconColor = enable ? gHintTextColor : gGreyColor;

    return SizedBox(
      height: height,
      child: Row(
        children: [
          // Prefix icon
          if (prefixIcon != null)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8),
              child: Icon(
                prefixIcon,
                size: 2.5.h,
                color: iconColor,
              ),
            ),

          // TextFormField
          Expanded(
            child: TextFormField(
              controller: controller,
              enabled: enable,
              readOnly: readOnly,
              onTap: onTap,
              onChanged: onChanged,
              validator: validator,
              maxLines: maxLength,
              textAlign: align,
              keyboardType: keyboardType,
              textInputAction: textInputAction,
              autofocus: autofocus,
              obscureText: obscureText,
              focusNode: focusNode,
              onFieldSubmitted: onFieldSubmitted,
              inputFormatters: inputFormatters,
              enableSuggestions: true,
              enableInteractiveSelection: true,
              style: TextStyle(
                fontFamily: fontMedium,
                fontSize: fontSize12,
                color: textColor,
              ),
              decoration: InputDecoration(
                hintText: hintText,
                hintStyle: TextStyle(
                  fontFamily: fontBook,
                  color: newLightGreyColor,
                  fontSize: fontSize10,
                ),
                filled: true,
                fillColor: effectiveFillColor,
                border: _getBorder(
                  context: context,
                  enabled: enable,
                  color: effectiveBorderColor,
                  width: effectiveBorderWidth,
                ),
                enabledBorder: _getBorder(
                  context: context,
                  enabled: enable,
                  color: effectiveBorderColor,
                  width: effectiveBorderWidth,
                ),
                focusedBorder: enable
                    ? _getBorder(
                        context: context,
                        enabled: true,
                        color: effectiveFocusColor,
                        width: effectiveBorderWidth + 0.3,
                      )
                    : _getBorder(
                        context: context,
                        enabled: false,
                        color: Colors.transparent,
                        width: effectiveBorderWidth,
                      ),
                errorBorder: _getBorder(
                  context: context,
                  color: effectiveErrorColor,
                  width: effectiveBorderWidth,
                  enabled: enable,
                ),
                focusedErrorBorder: _getBorder(
                  context: context,
                  color: effectiveErrorColor,
                  width: effectiveBorderWidth + 0.3,
                  enabled: enable,
                ),
                isDense: true,
                contentPadding: EdgeInsets.symmetric(
                  horizontal: contentPadding,
                  vertical: contentPaddingHeight.h,
                ),
              ),
            ),
          ),

          // Suffix icon/widget
          if (suffixWidget != null)
            suffixWidget!
          else if (suffixIcon != null)
            Padding(
              padding: const EdgeInsets.only(right: 8),
              child: Icon(
                suffixIcon,
                size: 2.2.h,
                color: iconColor,
              ),
            ),
        ],
      ),
    );
  }
}
