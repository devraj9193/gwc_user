import 'package:flutter/material.dart';

/// ===============================
/// 🔹 Common Selection Widgets
/// ===============================
class CommonSelectionWidgets {
  /// 🔹 Checkbox / Radio Layout
  static Widget selectionLayout({
    required bool wrap,
    required List<Widget> children,
    double spacing = 16,
    double runSpacing = 8,
  }) {
    return wrap
        ? Wrap(
      spacing: spacing,
      runSpacing: runSpacing,
      children: children,
    )
        : Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: children,
    );
  }

  /// 🔹 Common Checkbox Widget
  static Widget buildCheckBox({
    required bool value,
    required String title,
    required ValueChanged<bool> onChanged,
    double width = double.maxFinite,

    /// 🔹 Optional Styles
    Color activeColor = Colors.blue,
    Color selectedTextColor = Colors.black,
    Color unSelectedTextColor = Colors.grey,
    String? selectedFontFamily,
    String? unSelectedFontFamily,
    double selectedFontSize = 12,
    double unSelectedFontSize = 10,
    double scale = 0.75,
  }) {
    return InkWell(
      onTap: () => onChanged(!value),
      child: SizedBox(
        width: width,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Transform.scale(
              scale: scale,
              child: Checkbox(
                value: value,
                activeColor: activeColor,
                onChanged: (v) => onChanged(v ?? false),
              ),
            ),
            Expanded(
              child: Text(
                title,
                softWrap: true,
                style: TextStyle(
                  color:
                  value ? selectedTextColor : unSelectedTextColor,
                  fontFamily:
                  value ? selectedFontFamily : unSelectedFontFamily,
                  fontSize:
                  value ? selectedFontSize : unSelectedFontSize,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// 🔹 Common Radio Button Widget
  static Widget buildRadioOption({
    required String title,
    required String value,
    required String groupValue,
    required ValueChanged<String?> onChanged,

    /// 🔹 Optional Styles
    Color activeColor = Colors.blue,
    Color selectedTextColor = Colors.black,
    Color unSelectedTextColor = Colors.grey,
    String? selectedFontFamily,
    String? unSelectedFontFamily,
    double selectedFontSize = 12,
    double unSelectedFontSize = 10,
    double scale = 0.75,
  }) {
    final bool isSelected = groupValue == value;

    return InkWell(
      onTap: () => onChanged(value),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Transform.scale(
            scale: scale,
            child: Radio<String>(
              value: value,
              groupValue: groupValue,
              activeColor: activeColor,
              materialTapTargetSize:
              MaterialTapTargetSize.shrinkWrap,
              onChanged: onChanged,
            ),
          ),
          Flexible(
            child: Text(
              title,
              softWrap: true,
              style: TextStyle(
                fontFamily:
                isSelected ? selectedFontFamily : unSelectedFontFamily,
                color:
                isSelected ? selectedTextColor : unSelectedTextColor,
                fontSize:
                isSelected ? selectedFontSize : unSelectedFontSize,
              ),
            ),
          ),
        ],
      ),
    );
  }
}