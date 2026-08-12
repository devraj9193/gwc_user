import 'package:dropdown_button2/dropdown_button2.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_sizer/flutter_sizer.dart';
import 'package:provider/provider.dart';

import '../../../model/evaluation_from_models/eval_page2_format.dart';
import '../../../providers/evaluation_provider.dart';
import '../../../utils/app_config.dart';
import '../../../widgets/button_widget.dart';
import '../../../widgets/constants.dart';
import '../../../widgets/text_fields/custom_date_text_field.dart';
import '../../../widgets/widgets.dart';
import '../../evalution_form/check_box_settings.dart';
import '../widgets/label_text_field.dart';
import '../widgets/page_heading.dart';

class Form2Page extends StatefulWidget {
  final PageController controller;

  const Form2Page({Key? key, required this.controller}) : super(key: key);

  @override
  State<Form2Page> createState() => _Form2PageState();
}

class _Form2PageState extends State<Form2Page> {
  final scrollController = ScrollController();
  final formKey2 = GlobalKey<FormState>();
  final pref = AppConfig().preferences;

  String emptyStringMsg = AppConfig().emptyStringMsg;

  final weightKey = GlobalKey<FormState>();
  final heightKey = GlobalKey<FormState>();
  final afterHeightKey = GlobalKey<FormState>();
  final health1Key = GlobalKey<FormState>();
  final health2Key = GlobalKey<FormState>();
  final tongueKey = GlobalKey<FormState>();
  final urinIncreasedKey = GlobalKey<FormState>();
  final urineColorKey = GlobalKey<FormState>();
  final urineSmellkey = GlobalKey<FormState>();
  final urineLooksKey = GlobalKey<FormState>();
  final stoolTypeKey = GlobalKey<FormState>();
  final medicalIntervenKey = GlobalKey<FormState>();
  final medicationKey = GlobalKey<FormState>();
  final holisticKey = GlobalKey<FormState>();
  final _healthkey1 = GlobalKey<FormState>();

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

  // validate and scroll to first invalid
  bool validateAndScroll() {
    final currentState = formKey2.currentState;
    if (currentState == null) return false;
    if (currentState.validate()) return true;

    final allKeys = [
      weightKey,
      heightKey,
      afterHeightKey,
      health1Key,
      health2Key,
      tongueKey,
      urinIncreasedKey,
      urineColorKey,
      urineSmellkey,
      urineLooksKey,
      stoolTypeKey,
      medicalIntervenKey,
      medicationKey,
      holisticKey,
      _healthkey1,
    ];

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
          key: formKey2,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const PageHeading(heading: "Health"),

              // Weight
              LabelTextField(
                  name: 'Weight In Kgs', key: weightKey, isStart: true),
              CustomTextField(
                controller: provider.weightController,
                hintText: "Your answer",
                borderType: TextFieldBorderType.underline,
                keyboardType: TextInputType.number,
                textInputAction: TextInputAction.next,
                inputFormatters: [LengthLimitingTextInputFormatter(3)],
                prefixIcon: Icons.fitness_center,
                validator: (value) {
                  if (value!.isEmpty) return 'Please enter your Weight';
                  final v = int.tryParse(value);
                  if (v == null || v < 20 || v > 120)
                    return 'Please enter Valid Weight';
                  return null;
                },
              ),

              // Height dropdown (placeholder)
              LabelTextField(name: 'Height In Feet & Inches', key: heightKey),
              showDropdown(provider),

              // Short paragraph
              LabelTextField(
                  name:
                      'Brief Paragraph About Your Current Complaints & What You Are Looking To Heal Here',
                  key: afterHeightKey),
              CustomTextField(
                controller: provider.healController,
                hintText: "Your answer",
                borderType: TextFieldBorderType.underline,
                keyboardType: TextInputType.text,
                textInputAction: TextInputAction.next,
                prefixIcon: Icons.healing,
                validator: (value) {
                  if (value!.isEmpty) return 'Please enter Heal';
                  if (value.length < 2) return 'Please provide more details';
                  return null;
                },
              ),

              // Health checkboxes 1
              LabelTextField(
                  name: 'Please check all that apply to you.', key: health1Key),
              ListView(
                shrinkWrap: true,
                physics: const BouncingScrollPhysics(),
                children: [
                  ...provider.healthCheckBox1
                      .map((e) => buildHealthCheckBox(e, 'health1', provider))
                      .toList(),
                  Visibility(
                    visible: provider.selectedHealthCheckBox1.any(
                        (element) => element.toLowerCase().contains("other")),
                    child: CustomTextField(
                      controller: provider.checkbox1OtherController,
                      hintText: "Your answer",
                      borderType: TextFieldBorderType.underline,
                      keyboardType: TextInputType.text,
                      textInputAction: TextInputAction.next,
                      validator: (value) {
                        if (value!.isEmpty &&
                            provider.selectedHealthCheckBox1.any((element) =>
                                element.toLowerCase().contains("other"))) {
                          // scroll to the field
                          WidgetsBinding.instance.addPostFrameCallback((_) {
                            scrollToField(_healthkey1);
                          });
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

              // Health checkboxes 2
              LabelTextField(
                  name: 'Please check all of the boxes that apply to you.',
                  key: health2Key),
              ListView(
                shrinkWrap: true,
                physics: const BouncingScrollPhysics(),
                children: provider.healthCheckBox2
                    .map((e) => buildHealthCheckBox(e, 'health2', provider))
                    .toList(),
              ),

              // Tongue coating
              LabelTextField(name: 'Tongue Coating', key: tongueKey),
              Column(crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  buildRadioOption(
                    title: "Clear",
                    value: "clear",
                    groupValue: provider.tongueCoatingRadio,
                    onChanged: (val) {
                      setState(() {
                        provider.tongueCoatingRadio = val!;
                      });
                    },
                  ),
                  buildRadioOption(
                    title: "Coated with white layer",
                    value: "Coated with white layer",
                    groupValue: provider.tongueCoatingRadio,
                    onChanged: (val) {
                      setState(() {
                        provider.tongueCoatingRadio = val!;
                      });
                    },
                  ),
                  buildRadioOption(
                    title: "Coated with yellow layer",
                    value: "Coated with yellow layer",
                    groupValue: provider.tongueCoatingRadio,
                    onChanged: (val) {
                      setState(() {
                        provider.tongueCoatingRadio = val!;
                      });
                    },
                  ),
                  buildRadioOption(
                    title: "Coated with black layer",
                    value: "Coated with black layer",
                    groupValue: provider.tongueCoatingRadio,
                    onChanged: (val) {
                      setState(() {
                        provider.tongueCoatingRadio = val!;
                      });
                    },
                  ),
                  buildRadioOption(
                    title: "Other",
                    value: "other",
                    groupValue: provider.tongueCoatingRadio,
                    onChanged: (val) {
                      setState(() {
                        provider.tongueCoatingRadio = val!;
                      });
                    },
                  ),
                ],
              ),
              Visibility(
                visible: provider.tongueCoatingRadio == "other",
                child: CustomTextField(
                  controller: provider.tongueCoatingController,
                  hintText: "Your answer",
                  borderType: TextFieldBorderType.underline,
                  keyboardType: TextInputType.text,
                  textInputAction: TextInputAction.next,
                  prefixIcon: Icons.healing,
                  validator: (value) {
                    if (value!.isEmpty &&
                        provider.tongueCoatingRadio
                            .toLowerCase()
                            .contains("other")) {
                      AppConfig().showSnackbar(
                          context, "Please enter the tongue coating details",
                          isError: true, bottomPadding: 100);
                      return 'Please enter the tongue coating details';
                    }
                    return null;
                  },
                ),
              ),

              // Urination frequency
              LabelTextField(
                  name:
                      'Has Frequency Of Urination Increased Or Decreased In The Recent Past?',
                  key: urinIncreasedKey),
              Row(
                children: [
                  buildRadioOption(
                    title: 'Increased',
                    value: 'Increased',
                    groupValue: provider.urinationValue,
                    onChanged: (val) {
                      setState(() {
                        provider.urinationValue = val!;
                      });
                    },
                  ),
                  SizedBox(width: 3.w),
                  buildRadioOption(
                      title: 'Decreased',
                      value: 'Decreased',
                      groupValue: provider.urinationValue,
                    onChanged: (val) {
                      setState(() {
                        provider.urinationValue = val!;
                      });
                    },),
                  SizedBox(width: 3.w),
                  buildRadioOption(
                      title: 'No Change',
                      value: 'No Change',
                      groupValue: provider.urinationValue,
                    onChanged: (val) {
                      setState(() {
                        provider.urinationValue = val!;
                      });
                    },),
                ],
              ),

              // Urine color
              LabelTextField(name: 'Urine Color', key: urineColorKey),
              // example radio choices - replace with your function buildUrineColorRadioButton
              Column(crossAxisAlignment: CrossAxisAlignment.start,
                children: ['Yellow', 'Dark Yellow', 'Other'].map((c) {
                  return buildRadioOption(
                      title: c,
                      value: c,
                      groupValue: provider.urineColorValue,
                    onChanged: (val) {
                      setState(() {
                        provider.urineColorValue = val!;
                      });
                    },);
                }).toList(),
              ),
              Visibility(
                visible: provider.urineColorValue == "Other",
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                  child: CustomTextField(
                    controller: provider.urinColorController,
                    hintText: "Your answer",
                    borderType: TextFieldBorderType.underline,
                    keyboardType: TextInputType.text,
                    textInputAction: TextInputAction.next,
                    prefixIcon: Icons.healing,
                    validator: (value) {
                      if (value!.isEmpty &&
                          provider.urineColorValue
                              .toLowerCase()
                              .contains('other')) {
                        AppConfig().showSnackbar(context,
                            "Please enter the details about Urine Color",
                            isError: true, bottomPadding: 100);
                        return 'Please enter the details about Urine Color';
                      }
                      return null;
                    },
                  ),
                ),
              ),

              // Urine smell (checkboxes)
              LabelTextField(name: 'Urine Smell', key: urineSmellkey),
              SizedBox(height: 1.h),
              Wrap(
                spacing: 16,
                runSpacing: 8,
                children: provider.urinSmellList
                    .map((e) => buildHealthCheckBox(e, 'smell', provider))
                    .toList(),
              ),
              Visibility(
                visible: provider.selectedUrinSmellList.any(
                        (element) => element.contains("Other:")),
                child: CustomTextField(
                  controller: provider.urinSmellController,
                  hintText: "Your answer",
                  borderType: TextFieldBorderType.underline,
                  keyboardType: TextInputType.text,
                  textInputAction: TextInputAction.next,
                  prefixIcon: Icons.healing,
                  validator: (value) {
                    if (value!.isEmpty && provider.selectedUrinSmellList.any((element) =>
                        element.contains("Other:"))) {
                      AppConfig().showSnackbar(context,
                          "Please select the details about urine smell",
                          bottomPadding: 100, isError: true);
                      return 'Please select the details about urine smell';
                    }
                    return null;
                  },
                ),
              ),

              // Urine looks like
              LabelTextField(
                  name: 'What Does Your Urine Look Like?', key: urineLooksKey),
              Column(crossAxisAlignment: CrossAxisAlignment.start,
                children: ['Clear', 'Cloudy', 'Other'].map((c) {
                  return buildRadioOption(
                      title: c,
                      value: c,
                      groupValue: provider.urineLookLikeValue,
                    onChanged: (val) {
                      setState(() {
                        provider.urineLookLikeValue = val!;
                      });
                    },);
                }).toList(),
              ),
              Visibility(
                visible: provider.urineLookLikeValue == "Other",
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                  child: CustomTextField(
                    controller: provider.urinLooksLikeController,
                    hintText: "Your answer",
                    borderType: TextFieldBorderType.underline,
                    keyboardType: TextInputType.text,
                    textInputAction: TextInputAction.next,
                    prefixIcon: Icons.healing,
                    validator: (value) {
                      if (value!.isEmpty &&
                          provider.urineLookLikeValue
                              .toLowerCase()
                              .contains('other')) {
                        AppConfig().showSnackbar(
                            context, "Please enter how Urine Looks",
                            isError: true, bottomPadding: 100);
                        return 'Please enter how Urine Looks';
                      }
                      return null;
                    },
                  ),
                ),
              ),

              // Stool type (image + radios) - simplified here
              LabelTextField(
                  name: 'Which one is the closest match to your stool?',
                  key: stoolTypeKey),
              SizedBox(height: 2.h),
              Align(
                alignment: Alignment.topLeft,
                child: SizedBox(
                  height: 35.h,
                  child: const Image(
                      image: AssetImage("assets/images/stool_image.png"),
                      fit: BoxFit.contain),
                ),
              ),
              SizedBox(height: 1.h),
              Column(crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  ...[
                    "Seperate hard lumps",
                    "Lumpy & sausage like",
                    "Sausage shape with cracks on the surface",
                    "Smooth, soft sausage or snake",
                    "Soft blobs with clear cut edges",
                    "Mushy consistency not Mostly",
                    "Liquid consistency with no solid pieces"
                  ].map((label) {
                    return buildRadioOption(
                      title: label,
                      value: label,
                      groupValue: provider.selectedStoolMatch,
                      onChanged: (val) {
                        setState(() {
                          provider.selectedStoolMatch = val!;
                        });
                      },
                    );
                  }).toList(),
                ],
              ),

              // Medical Interventions
              LabelTextField(
                  name: 'Medical Interventions Done Before',
                  key: medicalIntervenKey),
              Wrap(
                spacing: 16, // optional: adds space between checkboxes
                runSpacing: 8, // optional: space between lines when wrapping
                children: provider.medicalInterventionsDoneBeforeList
                    .map((e) => buildHealthCheckBox(e, 'interventions', provider))
                    .toList(),
              ),

              Visibility(
                visible: provider.selectedmedicalInterventionsDoneBeforeList.any(
                      (element) => element.contains("Other:"),
                ),
                child: CustomTextField(
                  controller: provider.medicalInterventionsDoneController,
                  hintText: "Your answer",
                  borderType: TextFieldBorderType.underline,
                  keyboardType: TextInputType.text,
                  textInputAction: TextInputAction.next,
                  prefixIcon: Icons.healing,
                  validator: (value) {
                    if (provider.selectedmedicalInterventionsDoneBeforeList.any(
                          (element) => element.contains("Other:"),
                    ) &&
                        (value == null || value.trim().isEmpty)) {
                      return 'Please enter Medical Interventions';
                    }
                    return null;
                  },
                ),
              ),

              LabelTextField(
                  name:
                      'Any Medications/Supplements/Inhalers/Contraceptives You Consume At The Moment',
                  key: medicationKey),
              CustomTextField(
                  controller: provider.medicationsController,
                  hintText: "Your answer",
                  borderType: TextFieldBorderType.underline,
                  keyboardType: TextInputType.text,
                  prefixIcon: Icons.healing,
                  validator: (v) => v!.isEmpty
                      ? 'Please mention Any Medications Taken before'
                      : null),
              LabelTextField(
                  name:
                      'Holistic/Alternative Therapies You Have Been Through & When (Ayurveda, Homeopathy)',
                  key: holisticKey),
              CustomTextField(
                  controller: provider.holisticController,
                  hintText: "Your answer",
                  borderType: TextFieldBorderType.underline,
                  keyboardType: TextInputType.text,
                  prefixIcon: Icons.healing,
                  validator: (v) =>
                      v!.isEmpty ? 'Please mention the Therapy taken' : null),

              SizedBox(height: 5.h),

              Center(
                child: ButtonWidget(
                  onPressed: () async {
                    if (provider.ft != -1 && provider.inches != -1) {
                      provider.heightText = '${provider.ft}.${provider.inches}';
                      print(provider.heightText);
                    }
                    if (validateAndScroll()) {
                      EvalPage2Format eval1 = EvalPage2Format(
                        weight: provider.weightController.text,
                        height: provider.heightText,
                        looking_to_heal: provider.healController.text,
                        checkList1: provider.selectedHealthCheckBox1.join(','),
                        checkList1Other: provider.checkbox1OtherController.text,
                        checkList2: provider.selectedHealthCheckBox2.join(','),
                        tongueCoating: provider.tongueCoatingRadio,
                        tongueCoating_other: (provider.tongueCoatingRadio.toLowerCase().contains("other"))
                            ? provider.tongueCoatingController.text
                            : '',
                        urinationIssue: provider.urinationValue,
                        urinColor: provider.urineColorValue,
                        urinColor_other: provider.urineColorValue.toLowerCase().contains("other")
                            ? provider.urinColorController.text
                            : '',
                        urinSmell: provider.selectedUrinSmellList.join(','),
                        urinSmell_other: provider.urinSmellOtherSelected ? provider.urinSmellController.text : '',
                        urinLooksLike: provider.urineLookLikeValue,
                        urinLooksLike_other: provider.urineLookLikeValue.toLowerCase().contains("other")
                            ? provider.urinLooksLikeController.text
                            : '',
                        stoolDetails: provider.selectedStoolMatch,
                        medical_interventions:
                        provider.selectedmedicalInterventionsDoneBeforeList.join(','),
                        medical_interventions_other: provider.medicalInterventionsOtherSelected
                            ? provider.medicalInterventionsDoneController.text
                            : '',
                        medication: provider.medicationsController.text,
                        holistic: provider.holisticController.text,
                        part: "1",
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

  Widget buildRadioOption({
    required String title,
    required String value,
    required String groupValue,
    required ValueChanged<String?> onChanged,
  }) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Radio<String>(
          value: value,
          groupValue: groupValue,
          activeColor: kPrimaryColor,
          onChanged: (val) {
            onChanged(val);
          },
        ),
        Text(
          title,
          style: buildTextStyle(
            color: groupValue == value ? kTextColor : gHintTextColor,
            fontFamily: groupValue == value ? kFontMedium : kFontBook,
          ),
        ),
      ],
    );
  }

  List<String> lst = List.generate(8, (index) => '${index + 1}').toList();
  List<String> lst1 = List.generate(12, (index) => '${index}').toList();

  showDropdown(EvaluationProvider provider) {
    return Container(
      padding: const EdgeInsets.all(8.0),
      child: Row(
        // mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          Expanded(
            child: DropdownButtonHideUnderline(
              child: DropdownButton2<String>(
                isExpanded: true,
                hint: Text(
                  'Feet',
                  style: TextStyle(
                    fontSize: 14.dp,
                    fontFamily: kFontMedium,
                    color: gBlackColor,
                  ),
                ),
                items: lst
                    .map((String item) => DropdownMenuItem<String>(
                          value: item,
                          child: Text(
                            item,
                            style: const TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.bold,
                              color: gBlackColor,
                            ),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ))
                    .toList(),
                value: provider.ft == -1 ? null :  provider.ft.toString(),
                onChanged: (value) {
                  setState(() {
                    provider.ft = int.tryParse(value!) ?? -1;
                  });
                },
                buttonStyleData: ButtonStyleData(
                  height: 50,
                  width: 160,
                  padding: const EdgeInsets.only(left: 14, right: 14),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(
                      color: Colors.black26,
                    ),
                    color: gWhiteColor,
                  ),
                  elevation: 2,
                ),
                iconStyleData: IconStyleData(
                  icon: const Icon(
                    Icons.keyboard_arrow_down_outlined,
                  ),
                  iconSize: 14.dp,
                  iconEnabledColor: gBlackColor,
                  iconDisabledColor: Colors.grey,
                ),
                dropdownStyleData: DropdownStyleData(
                  maxHeight: 200,
                  width: 200,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(14),
                    color: gWhiteColor,
                  ),
                  offset: const Offset(-20, 0),
                  scrollbarTheme: ScrollbarThemeData(
                    radius: const Radius.circular(40),
                    thickness: MaterialStateProperty.all(6),
                    thumbVisibility: MaterialStateProperty.all(true),
                  ),
                ),
                menuItemStyleData: const MenuItemStyleData(
                  height: 40,
                  padding: EdgeInsets.only(left: 14, right: 14),
                ),
              ),
            ),
          ),
          SizedBox(width: 1.w),
          Expanded(
            child: DropdownButtonHideUnderline(
              child: DropdownButton2<String>(
                isExpanded: true,
                hint: Text(
                  'Inches',
                  style: TextStyle(
                    fontSize: 14.dp,
                    fontFamily: kFontMedium,
                    color: gBlackColor,
                  ),
                ),
                items: lst1
                    .map((String item) => DropdownMenuItem<String>(
                          value: item,
                          child: Text(
                            item,
                            style: const TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.bold,
                              color: gBlackColor,
                            ),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ))
                    .toList(),
                value: ( provider.inches == -1) ? null :  provider.inches.toString(),
                onChanged: (value) {
                  setState(() {
                    provider.inches = int.tryParse(value!) ?? -1;
                  });
                },
                buttonStyleData: ButtonStyleData(
                  height: 50,
                  width: 160,
                  padding: const EdgeInsets.only(left: 14, right: 14),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(
                      color: Colors.black26,
                    ),
                    color: gWhiteColor,
                  ),
                  elevation: 2,
                ),
                iconStyleData: IconStyleData(
                  icon: const Icon(
                    Icons.keyboard_arrow_down_outlined,
                  ),
                  iconSize: 14.dp,
                  iconEnabledColor: gBlackColor,
                  iconDisabledColor: Colors.grey,
                ),
                dropdownStyleData: DropdownStyleData(
                  maxHeight: 200,
                  width: 200,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(14),
                    color: gWhiteColor,
                  ),
                  offset: const Offset(-20, 0),
                  scrollbarTheme: ScrollbarThemeData(
                    radius: const Radius.circular(40),
                    thickness: MaterialStateProperty.all(6),
                    thumbVisibility: MaterialStateProperty.all(true),
                  ),
                ),
                menuItemStyleData: const MenuItemStyleData(
                  height: 40,
                  padding: EdgeInsets.only(left: 14, right: 14),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget buildHealthCheckBox(
      CheckBoxSettings healthCheckBox,
      String from,
      EvaluationProvider provider,
      ) {
    return ConstrainedBox(
      // ✅ Prevents word-breaking and gives each tile room to breathe
      constraints: const BoxConstraints(minWidth: 140, maxWidth: 200),
      child: CheckboxListTile(
        contentPadding: EdgeInsets.zero,
        controlAffinity: ListTileControlAffinity.leading,
        dense: true,
        activeColor: kPrimaryColor,
        visualDensity: const VisualDensity(horizontal: -4, vertical: -4),
        title: Text(
          healthCheckBox.title ?? '',
          softWrap: true,
          overflow: TextOverflow.visible,
          style: buildTextStyle(
            color: healthCheckBox.value == true ? kTextColor : gHintTextColor,
            fontFamily:
            healthCheckBox.value == true ? kFontMedium : kFontBook,
          ),
        ),
        value: healthCheckBox.value ?? false,
        onChanged: (v) {
          provider.handleCheckBoxChange(from, healthCheckBox, v ?? false);
        },
      ),
    );
  }
}
