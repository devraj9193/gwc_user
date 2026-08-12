import 'package:flutter/material.dart';
import 'package:flutter_sizer/flutter_sizer.dart';
import 'package:provider/provider.dart';

import '../../controllers/providers/mpg_form_provider.dart';
import '../../utils/responsive_helper.dart';
import '../../widgets/button_widget.dart';
import '../../widgets/constants.dart';
import '../../widgets/text_field_widgets/custom_date_text_field.dart';
import '../eval_screens/widgets/common_selection_widget.dart';
import 'widgets/question_card_widget.dart';

class GutTypeDiagnosis extends StatefulWidget {
  final VoidCallback? onSuccess;

  const GutTypeDiagnosis({Key? key, this.onSuccess}) : super(key: key);

  @override
  State<GutTypeDiagnosis> createState() => _GutTypeDiagnosisState();
}

class _GutTypeDiagnosisState extends State<GutTypeDiagnosis> {
  final formKey = GlobalKey<FormState>();
  final scrollController = ScrollController();

  final hungerKey = GlobalKey();
  final stoolKey = GlobalKey();
  final evacuationKey = GlobalKey();
  final effortKey = GlobalKey();
  final frequencyKey = GlobalKey();
  final stimulationKey = GlobalKey();
  final satisfactionKey = GlobalKey();
  final mealKey = GlobalKey();
  final stomachKey = GlobalKey();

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
              key: hungerKey,
              title: 'Hunger pattern (When do you feel the true hunger?)',
              notes:
                  'True hunger is the urge felt after previous food is completely digested. NOT a craving or stress based need to eat.',
              child: CommonSelectionWidgets.selectionLayout(
                wrap: false,
                spacing: 4.w,
                runSpacing: 1.h,
                children: provider.gutHungerPattern
                    .map(
                      (item) => CommonSelectionWidgets.buildRadioOption(
                        title: item,
                        value: item,
                        groupValue: provider.selectedHungerPattern,
                        activeColor: kPrimaryColor,
                        selectedTextColor: kTextColor,
                        unSelectedTextColor: gHintTextColor,
                        selectedFontFamily: kFontMedium,
                        unSelectedFontFamily: kFontBook,
                        selectedFontSize: fontSize12,
                        unSelectedFontSize: fontSize10,
                        onChanged: (v) {
                          provider.selectedHungerPattern = v!;
                          provider.notifyListeners();
                        },
                      ),
                    )
                    .toList(),
              ),
            ),
            SizedBox(height: 2.h),
            QuestionCardWidget(
              key: stoolKey,
              title: 'Stool consistency',
              notes: 'Refer below given Bristol Stool chart',
              child: CommonSelectionWidgets.selectionLayout(
                wrap: false,
                spacing: 4.w,
                runSpacing: 1.h,
                children: provider.stoolConsistency
                    .map(
                      (item) => CommonSelectionWidgets.buildRadioOption(
                        title: item,
                        value: item,
                        groupValue: provider.selectedStoolConsistency,
                        activeColor: kPrimaryColor,
                        selectedTextColor: kTextColor,
                        unSelectedTextColor: gHintTextColor,
                        selectedFontFamily: kFontMedium,
                        unSelectedFontFamily: kFontBook,
                        selectedFontSize: fontSize12,
                        unSelectedFontSize: fontSize10,
                        onChanged: (v) {
                          provider.selectedStoolConsistency = v!;
                          provider.notifyListeners();
                        },
                      ),
                    )
                    .toList(),
              ),
            ),
            SizedBox(height: 2.h),
            QuestionCardWidget(
              key: evacuationKey,
              title: 'Evacuation time',
              notes: 'Time taken from the time you sit on the pot to wash',
              child: CommonSelectionWidgets.selectionLayout(
                wrap: false,
                spacing: 4.w,
                runSpacing: 1.h,
                children: provider.evacuationTime
                    .map(
                      (item) => CommonSelectionWidgets.buildRadioOption(
                        title: item,
                        value: item,
                        groupValue: provider.selectedEvacuationTime,
                        activeColor: kPrimaryColor,
                        selectedTextColor: kTextColor,
                        unSelectedTextColor: gHintTextColor,
                        selectedFontFamily: kFontMedium,
                        unSelectedFontFamily: kFontBook,
                        selectedFontSize: fontSize12,
                        unSelectedFontSize: fontSize10,
                        onChanged: (v) {
                          provider.selectedEvacuationTime = v!;
                          provider.notifyListeners();
                        },
                      ),
                    )
                    .toList(),
              ),
            ),
            SizedBox(height: 2.h),
            QuestionCardWidget(
              key: effortKey,
              title: 'Effort',
              notes: 'The push or strain to pass motion.',
              child: CommonSelectionWidgets.selectionLayout(
                wrap: false,
                spacing: 4.w,
                runSpacing: 1.h,
                children: provider.effort
                    .map(
                      (item) => CommonSelectionWidgets.buildRadioOption(
                        title: item,
                        value: item,
                        groupValue: provider.selectedEffort,
                        activeColor: kPrimaryColor,
                        selectedTextColor: kTextColor,
                        unSelectedTextColor: gHintTextColor,
                        selectedFontFamily: kFontMedium,
                        unSelectedFontFamily: kFontBook,
                        selectedFontSize: fontSize12,
                        unSelectedFontSize: fontSize10,
                        onChanged: (v) {
                          provider.selectedEffort = v!;
                          provider.notifyListeners();
                        },
                      ),
                    )
                    .toList(),
              ),
            ),
            SizedBox(height: 2.h),
            QuestionCardWidget(
              key: frequencyKey,
              title: 'Frequency',
              notes: 'The push or strain to pass motion.',
              child: CommonSelectionWidgets.selectionLayout(
                wrap: false,
                spacing: 4.w,
                runSpacing: 1.h,
                children: provider.frequency
                    .map(
                      (item) => CommonSelectionWidgets.buildRadioOption(
                        title: item,
                        value: item,
                        groupValue: provider.selectedFrequency,
                        activeColor: kPrimaryColor,
                        selectedTextColor: kTextColor,
                        unSelectedTextColor: gHintTextColor,
                        selectedFontFamily: kFontMedium,
                        unSelectedFontFamily: kFontBook,
                        selectedFontSize: fontSize12,
                        unSelectedFontSize: fontSize10,
                        onChanged: (v) {
                          provider.selectedFrequency = v!;
                          provider.notifyListeners();
                        },
                      ),
                    )
                    .toList(),
              ),
            ),
            SizedBox(height: 2.h),
            QuestionCardWidget(
              key: stimulationKey,
              title: 'Stimulation',
              notes:
                  'Do you need any aid or is there a trigger that help you  pass motion',
              child: CommonSelectionWidgets.selectionLayout(
                wrap: false,
                spacing: 4.w,
                runSpacing: 1.h,
                children: provider.stimulation
                    .map(
                      (item) => CommonSelectionWidgets.buildRadioOption(
                        title: item,
                        value: item,
                        groupValue: provider.selectedStimulation,
                        activeColor: kPrimaryColor,
                        selectedTextColor: kTextColor,
                        unSelectedTextColor: gHintTextColor,
                        selectedFontFamily: kFontMedium,
                        unSelectedFontFamily: kFontBook,
                        selectedFontSize: fontSize12,
                        unSelectedFontSize: fontSize10,
                        onChanged: (v) {
                          provider.selectedStimulation = v!;
                          provider.notifyListeners();
                        },
                      ),
                    )
                    .toList(),
              ),
            ),
            SizedBox(height: 2.h),
            QuestionCardWidget(
              key: satisfactionKey,
              title: 'Satisfaction after evacuation',
              notes:
                  'The feeling of excreting completely & feeling complete relief',
              child: CommonSelectionWidgets.selectionLayout(
                wrap: false,
                spacing: 4.w,
                runSpacing: 1.h,
                children: provider.satisfactionAfterEvacuation
                    .map(
                      (item) => CommonSelectionWidgets.buildRadioOption(
                        title: item,
                        value: item,
                        groupValue:
                            provider.selectedSatisfactionAfterEvacuation,
                        activeColor: kPrimaryColor,
                        selectedTextColor: kTextColor,
                        unSelectedTextColor: gHintTextColor,
                        selectedFontFamily: kFontMedium,
                        unSelectedFontFamily: kFontBook,
                        selectedFontSize: fontSize12,
                        unSelectedFontSize: fontSize10,
                        onChanged: (v) {
                          provider.selectedSatisfactionAfterEvacuation = v!;
                          provider.notifyListeners();
                        },
                      ),
                    )
                    .toList(),
              ),
            ),
            SizedBox(height: 2.h),
            QuestionCardWidget(
              key: mealKey,
              title:
                  'What are the usual or common symptoms you experience even after the normal meal?',
              notes:
                  'This is not regular but a tendency which occurs occasionally when you have either over eaten or had certain types of food',
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  CommonSelectionWidgets.selectionLayout(
                    wrap: false,
                    spacing: 4.w,
                    runSpacing: 1.h,
                    children: provider.symptomsAfterMeal
                        .map(
                          (item) => CommonSelectionWidgets.buildRadioOption(
                            title: item,
                            value: item,
                            groupValue: provider.selectedSymptomsAfterMeal,
                            activeColor: kPrimaryColor,
                            selectedTextColor: kTextColor,
                            unSelectedTextColor: gHintTextColor,
                            selectedFontFamily: kFontMedium,
                            unSelectedFontFamily: kFontBook,
                            selectedFontSize: fontSize12,
                            unSelectedFontSize: fontSize10,
                            onChanged: (v) {
                              provider.selectedSymptomsAfterMeal = v!;
                              provider.notifyListeners();
                            },
                          ),
                        )
                        .toList(),
                  ),
                  if (provider.selectedSymptomsAfterMeal
                      .toLowerCase()
                      .contains("other")) ...[
                    SizedBox(height: 1.h),
                    CustomTextField(
                      controller: provider.selectedSymptomsAfterMealController,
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
              key: stomachKey,
              title:
                  'What are the usual symptoms whenever you have a stomach upset?',
              notes:
                  'We are trying to assess the tendency of your gut when you have a stomach upset',
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  CommonSelectionWidgets.selectionLayout(
                    wrap: false,
                    spacing: 4.w,
                    runSpacing: 1.h,
                    children: provider.symptomsAfterStomachUpset
                        .map(
                          (item) => CommonSelectionWidgets.buildRadioOption(
                            title: item,
                            value: item,
                            groupValue:
                                provider.selectedSymptomsAfterStomachUpset,
                            activeColor: kPrimaryColor,
                            selectedTextColor: kTextColor,
                            unSelectedTextColor: gHintTextColor,
                            selectedFontFamily: kFontMedium,
                            unSelectedFontFamily: kFontBook,
                            selectedFontSize: fontSize12,
                            unSelectedFontSize: fontSize10,
                            onChanged: (v) {
                              provider.selectedSymptomsAfterStomachUpset = v!;
                              provider.notifyListeners();
                            },
                          ),
                        )
                        .toList(),
                  ),
                  if (provider.selectedSymptomsAfterStomachUpset
                      .toLowerCase()
                      .contains("other")) ...[
                    SizedBox(height: 1.h),
                    CustomTextField(
                      controller:
                          provider.selectedSymptomsAfterStomachUpsetController,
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
            SizedBox(height: 5.h),
            Center(
              child: ButtonWidget(
                text: 'Submit',
                onPressed: provider.isLoading(MpgLoading.gutDiagnosis)
                    ? null
                    : () async {
                        /// FORM VALIDATION
                        if (!formKey.currentState!.validate()) {
                          return;
                        }

                        /// HUNGER
                        if (provider.selectedHungerPattern.isEmpty) {
                          Scrollable.ensureVisible(
                            hungerKey.currentContext!,
                            duration: const Duration(milliseconds: 400),
                            curve: Curves.easeInOut,
                          );

                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text("Please select hunger pattern"),
                            ),
                          );

                          return;
                        }

                        /// STOOL
                        if (provider.selectedStoolConsistency.isEmpty) {
                          Scrollable.ensureVisible(
                            stoolKey.currentContext!,
                            duration: const Duration(milliseconds: 400),
                            curve: Curves.easeInOut,
                          );

                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text("Please select stool consistency"),
                            ),
                          );

                          return;
                        }

                        /// EVACUATION
                        if (provider.selectedEvacuationTime.isEmpty) {
                          Scrollable.ensureVisible(
                            evacuationKey.currentContext!,
                            duration: const Duration(milliseconds: 400),
                            curve: Curves.easeInOut,
                          );

                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text("Please select evacuation time"),
                            ),
                          );

                          return;
                        }

                        /// EFFORT
                        if (provider.selectedEffort.isEmpty) {
                          Scrollable.ensureVisible(
                            effortKey.currentContext!,
                            duration: const Duration(milliseconds: 400),
                            curve: Curves.easeInOut,
                          );

                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text("Please select effort"),
                            ),
                          );

                          return;
                        }

                        /// FREQUENCY
                        if (provider.selectedFrequency.isEmpty) {
                          Scrollable.ensureVisible(
                            frequencyKey.currentContext!,
                            duration: const Duration(milliseconds: 400),
                            curve: Curves.easeInOut,
                          );

                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text("Please select frequency"),
                            ),
                          );

                          return;
                        }

                        /// STIMULATION
                        if (provider.selectedStimulation.isEmpty) {
                          Scrollable.ensureVisible(
                            stimulationKey.currentContext!,
                            duration: const Duration(milliseconds: 400),
                            curve: Curves.easeInOut,
                          );

                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text("Please select stimulation"),
                            ),
                          );

                          return;
                        }

                        /// SATISFACTION
                        if (provider
                            .selectedSatisfactionAfterEvacuation.isEmpty) {
                          Scrollable.ensureVisible(
                            satisfactionKey.currentContext!,
                            duration: const Duration(milliseconds: 400),
                            curve: Curves.easeInOut,
                          );

                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text("Please select satisfaction"),
                            ),
                          );

                          return;
                        }

                        /// MEAL SYMPTOMS
                        if (provider.selectedSymptomsAfterMeal.isEmpty) {
                          Scrollable.ensureVisible(
                            mealKey.currentContext!,
                            duration: const Duration(milliseconds: 400),
                            curve: Curves.easeInOut,
                          );

                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text("Please select meal symptoms"),
                            ),
                          );

                          return;
                        }

                        /// OTHER MEAL
                        if (provider.selectedSymptomsAfterMeal.toLowerCase() ==
                            "other") {
                          if (provider.selectedSymptomsAfterMealController.text
                              .trim()
                              .isEmpty) {
                            Scrollable.ensureVisible(
                              mealKey.currentContext!,
                              duration: const Duration(milliseconds: 400),
                              curve: Curves.easeInOut,
                            );

                            return;
                          }
                        }

                        /// STOMACH UPSET
                        if (provider
                            .selectedSymptomsAfterStomachUpset.isEmpty) {
                          Scrollable.ensureVisible(
                            stomachKey.currentContext!,
                            duration: const Duration(milliseconds: 400),
                            curve: Curves.easeInOut,
                          );

                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text("Please select stomach upset"),
                            ),
                          );

                          return;
                        }

                        /// OTHER STOMACH
                        if (provider.selectedSymptomsAfterStomachUpset
                                .toLowerCase() ==
                            "other") {
                          if (provider
                              .selectedSymptomsAfterStomachUpsetController.text
                              .trim()
                              .isEmpty) {
                            Scrollable.ensureVisible(
                              stomachKey.currentContext!,
                              duration: const Duration(milliseconds: 400),
                              curve: Curves.easeInOut,
                            );

                            return;
                          }
                        }

                        /// BODY PARAM
                        Map<String, dynamic> bodyParam = {
                          "hunger_pattern": provider.selectedHungerPattern,
                          "stool_consistency":
                              provider.selectedStoolConsistency,
                          "evacuation_time": provider.selectedEvacuationTime,
                          "effort": provider.selectedEffort,
                          "frequency": provider.selectedFrequency,
                          "stimulation": provider.selectedStimulation,
                          "satisfaction_after_evacuation":
                              provider.selectedSatisfactionAfterEvacuation,
                          "symptoms_after_meal": provider
                                      .selectedSymptomsAfterMeal
                                      .toLowerCase() ==
                                  "other"
                              ? "Other : ${provider.selectedSymptomsAfterMealController.text.trim()}"
                              : provider.selectedSymptomsAfterMeal,
                          "symptoms_after_stomach_upset": provider
                                      .selectedSymptomsAfterStomachUpset
                                      .toLowerCase() ==
                                  "other"
                              ? "Other : ${provider.selectedSymptomsAfterStomachUpsetController.text.trim()}"
                              : provider.selectedSymptomsAfterStomachUpset,
                        };

                        /// API CALL
                        bool success = await provider.submitGutDiagnosisFormApi(
                          context: context,
                          logisticsDetails: bodyParam,
                        );

                        if (success) {
                          widget.onSuccess?.call();
                        }
                      },
                isLoading: provider.isLoading(MpgLoading.gutDiagnosis),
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
