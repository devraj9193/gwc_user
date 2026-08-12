import 'package:flutter/material.dart';
import 'package:flutter_sizer/flutter_sizer.dart';
import 'package:provider/provider.dart';

import '../../../model/evaluation_from_models/eval_page5_format.dart';
import '../../../providers/evaluation_provider.dart';
import '../../../utils/app_config.dart';
import '../../../widgets/button_widget.dart';
import '../../../widgets/constants.dart';
import '../../../widgets/text_fields/custom_date_text_field.dart';
import '../../../widgets/widgets.dart';
import '../../evalution_form/check_box_settings.dart';
import '../widgets/label_text_field.dart';
import '../widgets/page_heading.dart';

class Form5Page extends StatefulWidget {
  final PageController controller;

  const Form5Page({
    Key? key, required this.controller,
  }) : super(key: key);

  @override
  State<Form5Page> createState() => _Form5PageState();
}

class _Form5PageState extends State<Form5Page> {
  final scrollController = ScrollController();
  final formKey1 = GlobalKey<FormState>();
  final pref = AppConfig().preferences;

  final mealPreferenceList = [
    "To eat something sweet within 2 hrs of having food.",
    "To have something bitter or astringent within an hour of having food",
    "Other:"
  ];

  final hungerPatternList = [
    "Intense, however, tend to eat small or large portions which differ. Also tend to eat frequently, like every 2hrs than eat large meals.",
    "Intense and prefer to eat large meals when i eat. The gaps between meals may be long or short",
    "Not so intense. Tend to eat small portions when hungry. I am fine with long, unpredictable gaps between my meals.",
    "Other:"
  ];

  final bowelPatternList = [
    "I sometimes have soft stools and/or sometimes constipated dry stools",
    "I have soft well formed and/or watery stools",
    "I am usually constipated with either well formed stools or hard stools",
    "Other:"
  ];

  // Scroll to a field’s position
  void scrollToField(GlobalKey key) {
    final context = key.currentContext;
    if (context != null) {
      Scrollable.ensureVisible(
        context,
        duration: const Duration(milliseconds: 400),
        curve: Curves.easeInOut,
      );
    }
  }

  // Validate all fields and scroll to first error
  bool validateAndScroll() {
    final currentState = formKey1.currentState;
    if (currentState == null) return false;

    if (currentState.validate()) return true;

    final allKeys = [];

    for (var key in allKeys) {
      final fieldContext = key.currentContext;
      if (fieldContext != null) {
        final formField = Form.of(fieldContext);
        if (!formField.validate()) {
          scrollToField(key);
          break;
        }
      }
    }
    return false;
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<EvaluationProvider>(builder: (context, provider, _) {
      return SingleChildScrollView(
        controller: scrollController,
        child: Form(
          key: formKey1,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const PageHeading(heading: "Life Style"),
              const LabelTextField(
                  name:
                  'Habits Or Addiction"',
                  isStart: true),
              ListView(
                shrinkWrap: true,
                physics: const BouncingScrollPhysics(),
                children: [
                  ...provider.habitCheckBox
                      .map((e) => buildHealthCheckBox(e, 'habit', provider))
                      .toList(),
                  Visibility(
                    visible: provider.selectedHabitCheckBoxList.any(
                            (element) => element.toLowerCase().contains("other")),
                    child: CustomTextField(
                      controller: provider.habitOtherController,
                      hintText: "Your answer",
                      borderType: TextFieldBorderType.underline,
                      keyboardType: TextInputType.text,
                      textInputAction: TextInputAction.next,
                      validator: (value) {
                        if (value!.isEmpty &&
                            provider.selectedHabitCheckBoxList.any((element) =>
                                element.toLowerCase().contains("other"))) {
                          AppConfig().showSnackbar(context,
                              "Please Mention Other Details with minimum 2 characters",
                              bottomPadding: 100, isError: true);
                          return 'Please Mention Other Details with minimum 2 characters';
                        }
                        return null;
                      },
                    ),
                  ),
                ],
              ),
              SizedBox(height: 2.h),
              const PageHeading(heading: "Bowel Type"),
              const LabelTextField(
                  name:
                  'What is your after meal preference?',
                  isStart: true),
              ListView(
                shrinkWrap: true,
                physics: const BouncingScrollPhysics(),
                children: [
                  GestureDetector(
                    onTap: () {
                      setState(() {
                        provider.mealPreferenceSelected = mealPreferenceList[0];
                      });
                    },
                    child: Row(
                      children: [
                        Radio(
                          value: mealPreferenceList[0],
                          activeColor: kPrimaryColor,
                          groupValue: provider.mealPreferenceSelected,
                          onChanged: (value) {
                            setState(() {
                              provider.mealPreferenceSelected = value as String;
                            });
                          },
                        ),
                        Expanded(
                          child: Text(
                            mealPreferenceList[0],
                            style: buildTextStyle(
                                color:
                                provider.mealPreferenceSelected == mealPreferenceList[0]
                                    ? kTextColor
                                    : gHintTextColor,
                                fontFamily:
                                provider.mealPreferenceSelected == mealPreferenceList[0]
                                    ? kFontMedium
                                    : kFontBook),
                          ),
                        ),
                      ],
                    ),
                  ),
                  GestureDetector(
                    onTap: () {
                      setState(() {
                        provider.mealPreferenceSelected = mealPreferenceList[1];
                      });
                    },
                    child: Row(
                      children: [
                        Radio(
                          value: mealPreferenceList[1],
                          activeColor: kPrimaryColor,
                          groupValue: provider.mealPreferenceSelected,
                          onChanged: (value) {
                            setState(() {
                              provider.mealPreferenceSelected = value as String;
                            });
                          },
                        ),
                        Expanded(
                          child: Text(
                            mealPreferenceList[1],
                            style: buildTextStyle(
                                color:
                                provider.mealPreferenceSelected == mealPreferenceList[1]
                                    ? kTextColor
                                    : gHintTextColor,
                                fontFamily:
                                provider.mealPreferenceSelected == mealPreferenceList[1]
                                    ? kFontMedium
                                    : kFontBook),
                          ),
                        ),
                      ],
                    ),
                  ),
                  GestureDetector(
                    onTap: () {
                      setState(() {
                        provider.mealPreferenceSelected = mealPreferenceList[2];
                      });
                    },
                    child: Row(
                      children: [
                        Radio(
                          value: mealPreferenceList[2],
                          activeColor: kPrimaryColor,
                          groupValue: provider.mealPreferenceSelected,
                          onChanged: (value) {
                            setState(() {
                              provider.mealPreferenceSelected = value as String;
                            });
                          },
                        ),
                        Text(
                          mealPreferenceList[2],
                          style: buildTextStyle(
                              color: provider.mealPreferenceSelected == mealPreferenceList[2]
                                  ? kTextColor
                                  : gHintTextColor,
                              fontFamily:
                              provider.mealPreferenceSelected == mealPreferenceList[2]
                                  ? kFontMedium
                                  : kFontBook),
                        ),
                      ],
                    ),
                  ),
                  Visibility(
                    visible: provider.mealPreferenceSelected == mealPreferenceList[2],
                    child: TextFormField(
                      textCapitalization: TextCapitalization.sentences,
                      controller: provider.mealPreferenceController,
                      cursorColor: kPrimaryColor,
                      validator: (value) {
                        if (value!.isEmpty &&
                            provider.mealPreferenceSelected
                                .contains(mealPreferenceList[2])) {
                          return 'Please Provide Details';
                        } else {
                          return null;
                        }
                      },
                      decoration: CommonDecoration.buildTextInputDecoration(
                          "Enter Your answer", provider.mealPreferenceController),
                      textInputAction: TextInputAction.next,
                      textAlign: TextAlign.start,
                      keyboardType: TextInputType.text,
                    ),
                  ),
                ],
              ),
              const LabelTextField(
                  name:
                  'Hunger Pattern',
                  isStart: true),
              ListView(
                shrinkWrap: true,
                physics: const BouncingScrollPhysics(),
                children: [
                  GestureDetector(
                    onTap: () {
                      setState(() {
                        provider.hungerPatternSelected = hungerPatternList[0];
                      });
                    },
                    child: Row(
                      children: [
                        Radio(
                          value: hungerPatternList[0],
                          activeColor: kPrimaryColor,
                          groupValue: provider.hungerPatternSelected,
                          onChanged: (value) {
                            setState(() {
                              provider.hungerPatternSelected = value as String;
                            });
                          },
                        ),
                        Expanded(
                          child: Text(
                            hungerPatternList[0],
                            style: buildTextStyle(
                                color: provider.hungerPatternSelected == hungerPatternList[0]
                                    ? kTextColor
                                    : gHintTextColor,
                                fontFamily:
                                provider.hungerPatternSelected == hungerPatternList[0]
                                    ? kFontMedium
                                    : kFontBook),
                          ),
                        ),
                      ],
                    ),
                  ),
                  GestureDetector(
                    onTap: () {
                      setState(() {
                        provider.hungerPatternSelected = hungerPatternList[1];
                      });
                    },
                    child: Row(
                      children: [
                        Radio(
                          value: hungerPatternList[1],
                          activeColor: kPrimaryColor,
                          groupValue: provider.hungerPatternSelected,
                          onChanged: (value) {
                            setState(() {
                              provider.hungerPatternSelected = value as String;
                            });
                          },
                        ),
                        Expanded(
                          child: Text(
                            hungerPatternList[1],
                            style: buildTextStyle(
                                color: provider.hungerPatternSelected == hungerPatternList[1]
                                    ? kTextColor
                                    : gHintTextColor,
                                fontFamily:
                                provider.hungerPatternSelected == hungerPatternList[1]
                                    ? kFontMedium
                                    : kFontBook),
                          ),
                        ),
                      ],
                    ),
                  ),
                  GestureDetector(
                    onTap: () {
                      setState(() {
                        provider.hungerPatternSelected = hungerPatternList[2];
                      });
                    },
                    child: Row(
                      children: [
                        Radio(
                          value: hungerPatternList[2],
                          activeColor: kPrimaryColor,
                          groupValue: provider.hungerPatternSelected,
                          onChanged: (value) {
                            setState(() {
                              provider.hungerPatternSelected = value as String;
                            });
                          },
                        ),
                        Expanded(
                          child: Text(
                            hungerPatternList[2],
                            style: buildTextStyle(
                                color: provider.hungerPatternSelected == hungerPatternList[2]
                                    ? kTextColor
                                    : gHintTextColor,
                                fontFamily:
                                provider.hungerPatternSelected == hungerPatternList[2]
                                    ? kFontMedium
                                    : kFontBook),
                          ),
                        ),
                      ],
                    ),
                  ),
                  GestureDetector(
                    onTap: () {
                      setState(() {
                        provider.hungerPatternSelected = hungerPatternList[3];
                      });
                    },
                    child: Row(
                      children: [
                        Radio(
                          value: hungerPatternList[3],
                          activeColor: kPrimaryColor,
                          groupValue: provider.hungerPatternSelected,
                          onChanged: (value) {
                            setState(() {
                              provider.hungerPatternSelected = value as String;
                            });
                          },
                        ),
                        Expanded(
                          child: Text(
                            hungerPatternList[3],
                            style: buildTextStyle(
                                color: provider.hungerPatternSelected == hungerPatternList[3]
                                    ? kTextColor
                                    : gHintTextColor,
                                fontFamily:
                                provider.hungerPatternSelected == hungerPatternList[3]
                                    ? kFontMedium
                                    : kFontBook),
                          ),
                        ),
                      ],
                    ),
                  ),
                  Visibility(
                    visible: provider.hungerPatternSelected == hungerPatternList[3],
                    child: TextFormField(
                      textCapitalization: TextCapitalization.sentences,
                      controller: provider.hungerPatternController,
                      cursorColor: kPrimaryColor,
                      validator: (value) {
                        if (value!.isEmpty &&
                            provider.hungerPatternSelected.contains(hungerPatternList[3])) {
                          return 'Please enter Hunger Pattern';
                        } else {
                          return null;
                        }
                      },
                      decoration: CommonDecoration.buildTextInputDecoration(
                          "Enter Your answer", provider.hungerPatternController),
                      textInputAction: TextInputAction.next,
                      textAlign: TextAlign.start,
                      keyboardType: TextInputType.text,
                    ),
                  ),
                ],
              ),
              const LabelTextField(
                  name:
                  'Bowel Pattern',
                  isStart: true),
              ListView(
                shrinkWrap: true,
                physics: const BouncingScrollPhysics(),
                children: [
                  GestureDetector(
                    onTap: () {
                      setState(() {
                        provider.bowelPatternSelected = bowelPatternList[0];
                      });
                    },
                    child: Row(
                      children: [
                        Radio(
                          value: bowelPatternList[0],
                          activeColor: kPrimaryColor,
                          groupValue: provider.bowelPatternSelected,
                          onChanged: (value) {
                            setState(() {
                              provider.bowelPatternSelected = value as String;
                            });
                          },
                        ),
                        Expanded(
                          child: Text(
                            bowelPatternList[0],
                            style: buildTextStyle(
                                color: provider.bowelPatternSelected == bowelPatternList[0]
                                    ? kTextColor
                                    : gHintTextColor,
                                fontFamily:
                                provider.bowelPatternSelected == bowelPatternList[0]
                                    ? kFontMedium
                                    : kFontBook),
                          ),
                        ),
                      ],
                    ),
                  ),
                  GestureDetector(
                    onTap: () {
                      setState(() {
                        provider.bowelPatternSelected = bowelPatternList[1];
                      });
                    },
                    child: Row(
                      children: [
                        Radio(
                          value: bowelPatternList[1],
                          activeColor: kPrimaryColor,
                          groupValue: provider.bowelPatternSelected,
                          onChanged: (value) {
                            setState(() {
                              provider.bowelPatternSelected = value as String;
                            });
                          },
                        ),
                        Expanded(
                          child: Text(
                            bowelPatternList[1],
                            style: buildTextStyle(
                                color: provider.bowelPatternSelected == bowelPatternList[1]
                                    ? kTextColor
                                    : gHintTextColor,
                                fontFamily:
                                provider.bowelPatternSelected == bowelPatternList[1]
                                    ? kFontMedium
                                    : kFontBook),
                          ),
                        ),
                      ],
                    ),
                  ),
                  GestureDetector(
                    onTap: () {
                      setState(() {
                        provider.bowelPatternSelected = bowelPatternList[2];
                      });
                    },
                    child: Row(
                      children: [
                        Radio(
                          value: bowelPatternList[2],
                          activeColor: kPrimaryColor,
                          groupValue: provider.bowelPatternSelected,
                          onChanged: (value) {
                            setState(() {
                              provider.bowelPatternSelected = value as String;
                            });
                          },
                        ),
                        Expanded(
                          child: Text(
                            bowelPatternList[2],
                            style: buildTextStyle(
                                color: provider.bowelPatternSelected == bowelPatternList[2]
                                    ? kTextColor
                                    : gHintTextColor,
                                fontFamily:
                                provider.bowelPatternSelected == bowelPatternList[2]
                                    ? kFontMedium
                                    : kFontBook),
                          ),
                        ),
                      ],
                    ),
                  ),
                  GestureDetector(
                    onTap: () {
                      setState(() {
                        provider.bowelPatternSelected = bowelPatternList[3];
                      });
                    },
                    child: Row(
                      children: [
                        Radio(
                          value: bowelPatternList[3],
                          activeColor: kPrimaryColor,
                          groupValue: provider.bowelPatternSelected,
                          onChanged: (value) {
                            setState(() {
                              provider.bowelPatternSelected = value as String;
                            });
                          },
                        ),
                        Expanded(
                          child: Text(
                            bowelPatternList[3],
                            style: buildTextStyle(
                                color: provider.bowelPatternSelected == bowelPatternList[3]
                                    ? kTextColor
                                    : gHintTextColor,
                                fontFamily:
                                provider.bowelPatternSelected == bowelPatternList[3]
                                    ? kFontMedium
                                    : kFontBook),
                          ),
                        ),
                      ],
                    ),
                  ),
                  Visibility(
                    visible: provider.bowelPatternSelected == bowelPatternList[3],
                    child: TextFormField(
                      textCapitalization: TextCapitalization.sentences,
                      controller: provider.bowelPatternController,
                      cursorColor: kPrimaryColor,
                      validator: (value) {
                        if (value!.isEmpty &&
                            provider.bowelPatternSelected.contains(bowelPatternList[3])) {
                          return 'Please enter bowel pattern';
                        } else {
                          return null;
                        }
                      },
                      decoration: CommonDecoration.buildTextInputDecoration(
                          "Enter Your answer", provider.bowelPatternController),
                      textInputAction: TextInputAction.done,
                      textAlign: TextAlign.start,
                      keyboardType: TextInputType.text,
                    ),
                  ),
                ],
              ),
              SizedBox(height: 5.h),
              Center(
                child: ButtonWidget(
                  onPressed: () async {
                    if (validateAndScroll()) {
                      EvalPage5Format eval1 = EvalPage5Format(
                        habits: provider.selectedHabitCheckBoxList.join(','),
                        habits_other: provider.habitOtherSelected ? provider.habitOtherController.text : '',
                        mealPreference: provider.mealPreferenceSelected,
                        mealPreferenceOther: provider.mealPreferenceController.text,
                        hunger: provider.hungerPatternSelected,
                        hungerOther: provider.hungerPatternController.text,
                        bowelPattern: provider.bowelPatternSelected,
                        bowelPatterOther: provider.bowelPatternController.text,
                        part: "2",
                      );

                      final Map<String, dynamic> finalMap = {...eval1.toMap()};

                      // Submit the form with optional medicalReports (pass null if none)
                      await provider.submitEvaluationForm(context, finalMap, null,widget.controller);
                    }
                  },
                  text: 'Submit',
                  isLoading: provider.isSubmitEval,
                  // buttonWidth: 18.w,
                ),
              ),
            ],
          ),
        ),
      );
    });
  }

  Widget buildHealthCheckBox(
      CheckBoxSettings healthCheckBox,
      String from,
      EvaluationProvider provider,
      ) {
    return IntrinsicWidth(
      child: CheckboxListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 5),
        controlAffinity: ListTileControlAffinity.leading,
        title: Transform.translate(
          offset: const Offset(-10, 0),
          child: Text(
            healthCheckBox.title ?? '',
            style: buildTextStyle(
              color: healthCheckBox.value == true ? kTextColor : gHintTextColor,
              fontFamily:
              healthCheckBox.value == true ? kFontMedium : kFontBook,
            ),
          ),
        ),
        dense: true,
        activeColor: kPrimaryColor,
        value: healthCheckBox.value ?? false,
        onChanged: (v) {
          provider.handleCheckBoxChange(from, healthCheckBox, v ?? false);
        },
      ),
    );
  }
}
