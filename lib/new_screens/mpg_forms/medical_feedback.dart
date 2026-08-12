import 'package:flutter/material.dart';
import 'package:flutter_sizer/flutter_sizer.dart';
import 'package:gwc_customer_web/widgets/loading_indicator.dart';
import 'package:provider/provider.dart';

import '../../controllers/providers/mpg_form_provider.dart';
import '../../utils/responsive_helper.dart';
import '../../widgets/button_widget.dart';
import '../../widgets/constants.dart';
import '../../widgets/text_field_widgets/custom_date_text_field.dart';
import '../../widgets/text_field_widgets/text_field_title.dart';
import '../eval_screens/widgets/common_selection_widget.dart';
import 'widgets/question_card_widget.dart';

class MedicalFeedback extends StatefulWidget {
  final VoidCallback? onSuccess;

  const MedicalFeedback({Key? key, this.onSuccess}) : super(key: key);

  @override
  State<MedicalFeedback> createState() => _MedicalFeedbackState();
}

class _MedicalFeedbackState extends State<MedicalFeedback> {
  final formKey = GlobalKey<FormState>();
  final scrollController = ScrollController();

  final resolvedKey = GlobalKey();
  final unResolvedKey = GlobalKey();
  final mealKey = GlobalKey();
  final hungerKey = GlobalKey();
  final bowelKey = GlobalKey();
  final lifeStyleKey = GlobalKey();

  @override
  Widget build(BuildContext context) {
    final responsive = ResponsiveHelper(context);
    final provider = context.watch<MpgFormProvider>();

    return Form(
            key: formKey,
            child: SingleChildScrollView(
              controller: scrollController,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  QuestionCardWidget(
                    key: resolvedKey,
                    title:
                        'What were the RESOLVED digestive health issues after the program? Please list them below along with the % of improvement. ',
                    child: CustomTextField(
                      controller: provider.resolvedController,
                      hintText: "Your answer",
                      maxLength: 6,
                      contentPaddingHeight: 2.5,
                      radius: 12,
                      borderType: TextFieldBorderType.full,
                      textInputAction: TextInputAction.done,
                      fillColor: gBgColor,
                      validator: (v) {
                        if (v == null || v.isEmpty)
                          return 'Please Enter Answer';
                        if (v.length < 2) return 'Please provide more details';
                        return null;
                      },
                    ),
                  ),
                  SizedBox(height: 2.h),
                  QuestionCardWidget(
                    key: unResolvedKey,
                    title:
                        'What were the UNRESOLVED digestive health issues after the program? Please list them below ',
                    child: CustomTextField(
                      controller: provider.unResolvedController,
                      hintText: "Your answer",
                      contentPaddingHeight: 2.5,
                      radius: 12,
                      fillColor: gBgColor,
                      maxLength: 6,
                      borderType: TextFieldBorderType.full,
                      validator: (v) {
                        if (v == null || v.isEmpty)
                          return 'Please Enter Answer';
                        if (v.length < 2) return 'Please provide more details';
                        return null;
                      },
                    ),
                  ),
                  SizedBox(height: 2.h),
                  QuestionCardWidget(
                    key: mealKey,
                    title:
                        'Tell us (the current status) about your after meal preferences ',
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        CommonSelectionWidgets.selectionLayout(
                          wrap: false,
                          spacing: 4.w,
                          runSpacing: 1.h,
                          children: provider.mealOptions
                              .map(
                                (item) =>
                                    CommonSelectionWidgets.buildRadioOption(
                                  title: item,
                                  value: item,
                                  groupValue: provider.mealPreferences,
                                  activeColor: kPrimaryColor,
                                  selectedTextColor: kTextColor,
                                  unSelectedTextColor: gHintTextColor,
                                  selectedFontFamily: kFontMedium,
                                  unSelectedFontFamily: kFontBook,
                                  selectedFontSize: fontSize12,
                                  unSelectedFontSize: fontSize10,
                                  onChanged: (v) {
                                    provider.mealPreferences = v!;
                                    provider.notifyListeners();
                                  },
                                ),
                              )
                              .toList(),
                        ),
                        if (provider.mealPreferences
                            .toLowerCase()
                            .contains("other:")) ...[
                          SizedBox(height: 1.h),
                          CustomTextField(
                            controller: provider.otherMealPreferenceController,
                            hintText: "Your answer",
                            contentPaddingHeight: 2.5,
                            radius: 12,
                            borderType: TextFieldBorderType.full,
                            fillColor: gBgColor,
                            prefixIcon: Icons.record_voice_over_outlined,
                            validator: (v) => v == null || v.trim().length < 2
                                ? 'Please mention Other details'
                                : null,
                          ),
                        ],
                      ],
                    ),
                  ),
                  SizedBox(height: 2.h),
                  QuestionCardWidget(
                    key: hungerKey,
                    title:
                        'Tell us (the current status) about your hunger pattern ',
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        CommonSelectionWidgets.selectionLayout(
                          wrap: false,
                          spacing: 4.w,
                          runSpacing: 1.h,
                          children: provider.hungerOptions
                              .map(
                                (item) =>
                                    CommonSelectionWidgets.buildRadioOption(
                                  title: item,
                                  value: item,
                                  groupValue: provider.hungerPattern,
                                  activeColor: kPrimaryColor,
                                  selectedTextColor: kTextColor,
                                  unSelectedTextColor: gHintTextColor,
                                  selectedFontFamily: kFontMedium,
                                  unSelectedFontFamily: kFontBook,
                                  selectedFontSize: fontSize12,
                                  unSelectedFontSize: fontSize10,
                                  onChanged: (v) {
                                    provider.hungerPattern = v!;
                                    provider.notifyListeners();
                                  },
                                ),
                              )
                              .toList(),
                        ),
                        if (provider.hungerPattern
                            .toLowerCase()
                            .contains("other:")) ...[
                          SizedBox(height: 1.h),
                          CustomTextField(
                            controller: provider.otherHungerPatternController,
                            hintText: "Your answer",
                            contentPaddingHeight: 2.5,
                            radius: 12,
                            borderType: TextFieldBorderType.full,
                            fillColor: gBgColor,
                            prefixIcon: Icons.record_voice_over_outlined,
                            validator: (v) => v == null || v.trim().length < 2
                                ? 'Please mention Other details'
                                : null,
                          ),
                        ],
                      ],
                    ),
                  ),
                  SizedBox(height: 2.h),
                  QuestionCardWidget(
                    key: bowelKey,
                    title:
                        'Tell us (the current status) about your bowel pattern ',
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        CommonSelectionWidgets.selectionLayout(
                          wrap: false,
                          spacing: 4.w,
                          runSpacing: 1.h,
                          children: provider.bowelOptions
                              .map(
                                (item) =>
                                    CommonSelectionWidgets.buildRadioOption(
                                  title: item,
                                  value: item,
                                  groupValue: provider.bowelPattern,
                                  activeColor: kPrimaryColor,
                                  selectedTextColor: kTextColor,
                                  unSelectedTextColor: gHintTextColor,
                                  selectedFontFamily: kFontMedium,
                                  unSelectedFontFamily: kFontBook,
                                  selectedFontSize: fontSize12,
                                  unSelectedFontSize: fontSize10,
                                  onChanged: (v) {
                                    provider.bowelPattern = v!;
                                    provider.notifyListeners();
                                  },
                                ),
                              )
                              .toList(),
                        ),
                        if (provider.bowelPattern
                            .toLowerCase()
                            .contains("other:")) ...[
                          SizedBox(height: 1.h),
                          CustomTextField(
                            controller: provider.otherBowelPatternController,
                            hintText: "Your answer",
                            contentPaddingHeight: 2.5,
                            radius: 12,
                            borderType: TextFieldBorderType.full,
                            fillColor: gBgColor,
                            prefixIcon: Icons.record_voice_over_outlined,
                            validator: (v) => v == null || v.trim().length < 2
                                ? 'Please mention Other details'
                                : null,
                          ),
                        ],
                      ],
                    ),
                  ),
                  SizedBox(height: 2.h),
                  QuestionCardWidget(
                    key: lifeStyleKey,
                    title:
                        'Have your food cravings and lifestyle habits changed for the better? ',
                    child: CommonSelectionWidgets.selectionLayout(
                      wrap: true,
                      spacing: 4.w,
                      runSpacing: 1.h,
                      children: provider.lifeStyleOptions
                          .map(
                            (item) => CommonSelectionWidgets.buildRadioOption(
                              title: item,
                              value: item,
                              groupValue: provider.lifestyleHabits,
                              activeColor: kPrimaryColor,
                              selectedTextColor: kTextColor,
                              unSelectedTextColor: gHintTextColor,
                              selectedFontFamily: kFontMedium,
                              unSelectedFontFamily: kFontBook,
                              selectedFontSize: fontSize12,
                              unSelectedFontSize: fontSize10,
                              onChanged: (v) {
                                provider.lifestyleHabits = v!;
                                provider.notifyListeners();
                              },
                            ),
                          )
                          .toList(),
                    ),
                  ),
                  SizedBox(height: 5.h),
                  Center(
                    child: ButtonWidget(
                      text: 'Submit',
                      onPressed: provider.isLoading(MpgLoading.medical)
                          ? null
                          : () async {
                              /// -------------------------------
                              /// FORM VALIDATION
                              /// -------------------------------
                              if (!formKey.currentState!.validate()) {
                                return;
                              }

                              /// -------------------------------
                              /// RESOLVED
                              /// -------------------------------
                              if (provider.resolvedController.text
                                  .trim()
                                  .isEmpty) {
                                Scrollable.ensureVisible(
                                  resolvedKey.currentContext!,
                                  duration: const Duration(milliseconds: 400),
                                  curve: Curves.easeInOut,
                                );

                                return;
                              }

                              /// -------------------------------
                              /// UNRESOLVED
                              /// -------------------------------
                              if (provider.unResolvedController.text
                                  .trim()
                                  .isEmpty) {
                                Scrollable.ensureVisible(
                                  unResolvedKey.currentContext!,
                                  duration: const Duration(milliseconds: 400),
                                  curve: Curves.easeInOut,
                                );

                                return;
                              }

                              /// -------------------------------
                              /// MEAL
                              /// -------------------------------
                              if (provider.mealPreferences.isEmpty) {
                                Scrollable.ensureVisible(
                                  mealKey.currentContext!,
                                  duration: const Duration(milliseconds: 400),
                                  curve: Curves.easeInOut,
                                );

                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(
                                    content:
                                        Text("Please select meal preference"),
                                  ),
                                );

                                return;
                              }

                              /// -------------------------------
                              /// HUNGER
                              /// -------------------------------
                              if (provider.hungerPattern.isEmpty) {
                                Scrollable.ensureVisible(
                                  hungerKey.currentContext!,
                                  duration: const Duration(milliseconds: 400),
                                  curve: Curves.easeInOut,
                                );

                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(
                                    content:
                                        Text("Please select hunger pattern"),
                                  ),
                                );

                                return;
                              }

                              /// -------------------------------
                              /// BOWEL
                              /// -------------------------------
                              if (provider.bowelPattern.isEmpty) {
                                Scrollable.ensureVisible(
                                  bowelKey.currentContext!,
                                  duration: const Duration(milliseconds: 400),
                                  curve: Curves.easeInOut,
                                );

                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(
                                    content:
                                        Text("Please select bowel pattern"),
                                  ),
                                );

                                return;
                              }

                              /// -------------------------------
                              /// LIFESTYLE
                              /// -------------------------------
                              if (provider.lifestyleHabits.isEmpty) {
                                Scrollable.ensureVisible(
                                  lifeStyleKey.currentContext!,
                                  duration: const Duration(milliseconds: 400),
                                  curve: Curves.easeInOut,
                                );

                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(
                                    content: Text("Please select lifestyle"),
                                  ),
                                );

                                return;
                              }

                              /// -------------------------------
                              /// BODY PARAM
                              /// -------------------------------
                              Map<String, dynamic> bodyParam = {
                                'resolved_digestive_issue':
                                    provider.resolvedController.text.trim(),
                                'unresolved_digestive_issue':
                                    provider.unResolvedController.text.trim(),
                                'meal_preferences': provider.mealPreferences
                                        .toLowerCase()
                                        .contains("other:")
                                    ? "Other : ${provider.otherMealPreferenceController.text.trim()}"
                                    : provider.mealPreferences,
                                'hunger_pattern': provider.hungerPattern
                                        .toLowerCase()
                                        .contains("other:")
                                    ? "Other : ${provider.otherHungerPatternController.text.trim()}"
                                    : provider.hungerPattern,
                                'bowel_pattern': provider.bowelPattern
                                        .toLowerCase()
                                        .contains("other:")
                                    ? "Other : ${provider.otherBowelPatternController.text.trim()}"
                                    : provider.bowelPattern,
                                'lifestyle_habits': provider.lifestyleHabits,
                              };

                              /// -------------------------------
                              /// API CALL
                              /// -------------------------------
                              bool success =
                                  await provider.submitMedicalFormApi(
                                context: context,
                                logisticsDetails: bodyParam,
                              );

                              if (success) {
                                widget.onSuccess?.call();
                              }
                            },
                      isLoading: provider.isLoading(MpgLoading.medical),
                      radius: 8,
                    ),
                  ),
                  SizedBox(height: 10.h),
                ],
              ),
            ),
          );
  }
}
