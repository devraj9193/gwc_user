import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_sizer/flutter_sizer.dart';
import 'package:gwc_customer_web/utils/common_utils.dart';
import 'package:gwc_customer_web/utils/responsive_helper.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';

import '../../../controllers/providers/eval_provider.dart';
import '../../../model/evaluation_from_models/evaluation_model_format1.dart';
import '../../../utils/app_config.dart';
import '../../../widgets/button_widget.dart';
import '../../../widgets/dart_extensions.dart';
import '../../../widgets/constants.dart';
import '../../../widgets/text_field_widgets/common_drop_down.dart';
import '../../../widgets/text_field_widgets/custom_date_text_field.dart';
import '../../../widgets/text_field_widgets/text_field_title.dart';
import '../widgets/common_selection_widget.dart';
import '../widgets/responsive_row.dart';
import '../widgets/section_card.dart';

class EvalForm1 extends StatefulWidget {
  final VoidCallback? onSuccess;
  const EvalForm1({Key? key, this.onSuccess}) : super(key: key);

  @override
  State<EvalForm1> createState() => _EvalForm1State();
}

class _EvalForm1State extends State<EvalForm1> {
  final scrollController = ScrollController();

  final formKey1 = GlobalKey<FormState>();
  final formKey2 = GlobalKey<FormState>();
  final formKey3 = GlobalKey<FormState>();

  // PERSONAL QUESTIONS KEY
  final fNameKey = GlobalKey();
  final lNameKey = GlobalKey();
  final phoneKey = GlobalKey();
  final emailKey = GlobalKey();
  final ageKey = GlobalKey();
  final genderKey = GlobalKey();
  final maritalStatusKey = GlobalKey();
  final dateOfBirthKey = GlobalKey();
  final timeOfBirthKey = GlobalKey();
  final houseNoKey = GlobalKey();
  final addressKey = GlobalKey();
  final professionKey = GlobalKey();
  final pinCodeKey = GlobalKey();
  final cityKey = GlobalKey();
  final stateKey = GlobalKey();
  final countryKey = GlobalKey();

  // HEALTH QUESTIONS KEY
  final weightKey = GlobalKey();
  final heightKey = GlobalKey();
  final healKey = GlobalKey();
  final health1Key = GlobalKey();
  final health2Key = GlobalKey();
  final tongueCoatingKey = GlobalKey();
  final urinationKey = GlobalKey();
  final urineColorKey = GlobalKey();
  final urineSmellKey = GlobalKey();
  final urineLookKey = GlobalKey();
  final stoolKey = GlobalKey();
  final interventionKey = GlobalKey();
  final medicationKey = GlobalKey();
  final holisticKey = GlobalKey();

  // MENSTRUAL QUESTIONS KEY
  final lmpKey = GlobalKey();
  final cycleLengthKey = GlobalKey();
  final cycleDurationKey = GlobalKey();
  final clotsKey = GlobalKey();
  final crampsKey = GlobalKey();
  final regularityKey = GlobalKey();
  final obstetricKey = GlobalKey();
  final vaginalKey = GlobalKey();
  final vaginalColorKey = GlobalKey();

  final List<String> timeOfBirthOptions = [
    '10am - 2pm',
    '10pm - 2am',
    '6am - 10am',
    '6pm - 10pm',
    '2pm - 6pm',
    '2am - 6am',
  ];

  List<String> lst = List.generate(8, (index) => '${index + 1}').toList();
  List<String> lst1 = List.generate(12, (index) => '${index}').toList();
  int ft = -1;
  int inches = -1;

  void scrollToWidget(GlobalKey key) {
    final context = key.currentContext;

    if (context != null) {
      Scrollable.ensureVisible(
        context,
        duration: const Duration(
          milliseconds: 500,
        ),
        curve: Curves.easeInOut,
        alignment: 0.1,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final responsive = ResponsiveHelper(context);

    return Consumer<EvalProvider>(
      builder: (_, provider, __) {
        return SingleChildScrollView(
          controller: scrollController,
          physics: const BouncingScrollPhysics(),
          child: Column(
            children: [
              SizedBox(height: 2.h),
              buildPersonalDetails(context, provider),
              buildHealthDetails(context, provider, responsive),
              if (!provider.isMale) ...[
                buildMenstrualDetails(context, provider),
              ],
              SizedBox(height: 4.h),
              ButtonWidget(
                text: 'Submit',
                isLoading: provider.isLoading(LoadingType.submitEval),
                radius: 8,
                onPressed: provider.isLoading(LoadingType.submitEval)
                    ? null
                    : () async {
                        FocusScope.of(context).unfocus();

                        if (!validateAllQuestions(provider)) {
                          return;
                        }

                        EvaluationModelFormat1 eval1 = createFormMap(provider);

                        Map finalMap = {};

                        finalMap.addAll(
                          eval1.toMap().cast(),
                        );

                        final success = await provider.submitEvaluationForm(
                            context, finalMap, null);

                        if (success) {
                          widget.onSuccess?.call();
                        }
                      },
              ),
              SizedBox(height: 2.h),
            ],
          ),
        );
      },
    );
  }

  Widget buildPersonalDetails(BuildContext context, EvalProvider provider) {
    return Form(
      key: formKey1,
      child: AnimatedSectionCard(
        icon: Icons.person_outline,
        title: "PERSONAL",
        delay: 200,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            /// -------- NAME --------
            ResponsiveRow(
              children: [
                LabelWidget(
                  key: fNameKey,
                  text: "First Name:",
                  isRequired: true,
                  child: CustomTextField(
                    controller: provider.fNameController,
                    readOnly: true,
                    contentPaddingHeight: 2.5,
                    radius: 12,
                    borderType: TextFieldBorderType.full,
                    fillColor: gBgColor,
                    borderClr: gBgColor,
                    prefixIcon: Icons.person_outline,
                    validator: ValidationUtils().nameValidator,
                  ),
                ),
                LabelWidget(
                  key: lNameKey,
                  text: "Last Name:",
                  isRequired: true,
                  child: CustomTextField(
                    controller: provider.lNameController,
                    readOnly: true,
                    contentPaddingHeight: 2.5,
                    radius: 12,
                    borderType: TextFieldBorderType.full,
                    fillColor: gBgColor,
                    borderClr: gBgColor,
                    prefixIcon: Icons.person_outline,
                    validator: ValidationUtils().nameValidator,
                  ),
                ),
              ],
            ),
            SizedBox(height: 2.h),

            /// -------- PHONE / EMAIL --------
            ResponsiveRow(
              children: [
                LabelWidget(
                  key: phoneKey,
                  text: "Phone Number:",
                  isRequired: true,
                  child: CustomTextField(
                    controller: provider.mobileController,
                    readOnly: true,
                    contentPaddingHeight: 2.5,
                    radius: 12,
                    borderType: TextFieldBorderType.full,
                    fillColor: gBgColor,
                    borderClr: gBgColor,
                    prefixIcon: Icons.phone_outlined,
                    validator: ValidationUtils().phoneValidator,
                  ),
                ),
                LabelWidget(
                  key: emailKey,
                  text: "Email ID:",
                  isRequired: true,
                  child: CustomTextField(
                    controller: provider.emailController,
                    readOnly: true,
                    contentPaddingHeight: 2.5,
                    radius: 12,
                    borderType: TextFieldBorderType.full,
                    fillColor: gBgColor,
                    borderClr: gBgColor,
                    prefixIcon: Icons.email_outlined,
                    validator: ValidationUtils().emailValidator,
                  ),
                ),
              ],
            ),
            SizedBox(height: 2.h),

            /// -------- AGE / GENDER --------
            ResponsiveRow(
              children: [
                LabelWidget(
                  key: ageKey,
                  text: "Age:",
                  isRequired: true,
                  child: CustomTextField(
                    controller: provider.ageController,
                    readOnly: true,
                    contentPaddingHeight: 2.5,
                    radius: 12,
                    borderType: TextFieldBorderType.full,
                    fillColor: gBgColor,
                    borderClr: gBgColor,
                    keyboardType: TextInputType.number,
                    prefixIcon: Icons.cake_outlined,
                    validator: ValidationUtils().ageValidator,
                  ),
                ),
                LabelWidget(
                  key: genderKey,
                  text: "Gender:",
                  isRequired: true,
                  child: CommonSelectionWidgets.selectionLayout(
                    wrap: true,
                    spacing: 4.w,
                    runSpacing: 1.h,
                    children: ['Male', 'Female', 'Other']
                        .map(
                          (item) => CommonSelectionWidgets.buildRadioOption(
                            title: item,
                            value: item,
                            groupValue: provider.gender,
                            activeColor: kPrimaryColor,
                            selectedTextColor: kTextColor,
                            unSelectedTextColor: gHintTextColor,
                            selectedFontFamily: kFontMedium,
                            unSelectedFontFamily: kFontBook,
                            selectedFontSize: fontSize12,
                            unSelectedFontSize: fontSize10,
                            onChanged: (v) {
                              provider.gender = v!;
                              provider.notifyListeners();
                            },
                          ),
                        )
                        .toList(),
                  ),
                ),
              ],
            ),
            SizedBox(height: 2.h),

            /// -------- MARITAL STATUS --------
            LabelWidget(
              key: maritalStatusKey,
              text: "Marital Status:",
              isRequired: true,
              child: CommonSelectionWidgets.selectionLayout(
                wrap: true,
                spacing: 20,
                runSpacing: 8,
                children: ['Single', 'Married', 'Separated']
                    .map(
                      (item) => CommonSelectionWidgets.buildRadioOption(
                        title: item,
                        value: item,
                        groupValue: provider.maritalStatus,
                        activeColor: kPrimaryColor,
                        selectedTextColor: kTextColor,
                        unSelectedTextColor: gHintTextColor,
                        selectedFontFamily: kFontMedium,
                        unSelectedFontFamily: kFontBook,
                        selectedFontSize: fontSize12,
                        unSelectedFontSize: fontSize10,
                        onChanged: (v) {
                          provider.maritalStatus = v!;
                          provider.notifyListeners();
                        },
                      ),
                    )
                    .toList(),
              ),
            ),
            SizedBox(height: 2.h),

            /// -------- DOB / TIME --------
            ResponsiveRow(
              children: [
                LabelWidget(
                  key: dateOfBirthKey,
                  text: "Date Of Birth:",
                  isRequired: true,
                  child: CustomTextField(
                    controller: provider.dobController,
                    readOnly: true,
                    hintText: 'dd/mm/yyyy',
                    contentPaddingHeight: 2.5,
                    radius: 12,
                    borderType: TextFieldBorderType.full,
                    fillColor: gBgColor,
                    borderClr: gBgColor,
                    prefixIcon: Icons.calendar_today,
                    validator: ValidationUtils().dobValidator,
                    onTap: () async {
                      final now = DateTime.now();
                      final lastDate =
                          DateTime(now.year - 10, now.month, now.day);
                      final firstDate =
                          DateTime(lastDate.year - 100, now.month, now.day);

                      final picked = await showDatePicker(
                        context: context,
                        initialDate: lastDate,
                        firstDate: firstDate,
                        lastDate: lastDate,
                      );

                      if (picked != null) {
                        provider.dobController.text =
                            DateFormat('dd/MM/yyyy').format(picked);
                      }
                    },
                  ),
                ),
                LabelWidget(
                  key: timeOfBirthKey,
                  text: "Time Of Birth:",
                  isRequired: true,
                  child: CommonDropdown(
                    label: 'Select Time Of Birth',
                    value: provider.dateOfTime,
                    showCheckIcon: false,
                    isFullBorder: true,
                    contentPaddingHeight: 1.9,
                    radius: 12,
                    fillColor: gBgColor,
                    borderClr: gBgColor,
                    fullWidth: double.maxFinite,
                    priority: timeOfBirthOptions,
                    onChanged: (v) {
                      provider.dateOfTime = v;
                    },
                    validator: ValidationUtils().timeOfBirthValidator,
                  ),
                ),
              ],
            ),
            SizedBox(height: 2.h),

            /// -------- ADDRESS --------
            ResponsiveRow(
              children: [
                LabelWidget(
                  key: houseNoKey,
                  text: "Flat / House No:",
                  isRequired: true,
                  child: CustomTextField(
                    controller: provider.address1Controller,
                    prefixIcon: Icons.home_outlined,
                    contentPaddingHeight: 2.5,
                    radius: 12,
                    borderType: TextFieldBorderType.full,
                    fillColor: gBgColor,
                    borderClr: gBgColor,
                    validator: ValidationUtils().houseValidator,
                  ),
                ),
                LabelWidget(
                  key: addressKey,
                  text: "Full Postal Address:",
                  isRequired: true,
                  child: CustomTextField(
                    controller: provider.address2Controller,
                    prefixIcon: Icons.location_on_outlined,
                    contentPaddingHeight: 2.5,
                    radius: 12,
                    borderType: TextFieldBorderType.full,
                    fillColor: gBgColor,
                    borderClr: gBgColor,
                    validator: ValidationUtils().addressValidator,
                  ),
                ),
              ],
            ),
            SizedBox(height: 2.h),

            /// -------- PROFESSION / PINCODE --------
            ResponsiveRow(
              children: [
                LabelWidget(
                  key: professionKey,
                  text: "Profession:",
                  isRequired: true,
                  child: CustomTextField(
                    controller: provider.professionController,
                    prefixIcon: Icons.work_outline,
                    contentPaddingHeight: 2.5,
                    radius: 12,
                    borderType: TextFieldBorderType.full,
                    fillColor: gBgColor,
                    borderClr: gBgColor,
                    validator: ValidationUtils().professionValidator,
                  ),
                ),
                LabelWidget(
                  key: pinCodeKey,
                  text: "Pin Code:",
                  isRequired: true,
                  child: FocusScope(
                    onFocusChange: (value) {
                      if (!value &&
                          provider.pinCodeController.text.length == 6 &&
                          provider.cityController.text.isEmpty) {
                        provider.fetchCountryDetails(
                          context,
                          pinCode: provider.pinCodeController.text,
                        );
                      }
                    },
                    child: CustomTextField(
                      controller: provider.pinCodeController,
                      keyboardType: TextInputType.number,
                      inputFormatters: [
                        FilteringTextInputFormatter.digitsOnly,
                        LengthLimitingTextInputFormatter(6),
                      ],
                      contentPaddingHeight: 2.5,
                      radius: 12,
                      borderType: TextFieldBorderType.full,
                      fillColor: gBgColor,
                      borderClr: gBgColor,
                      prefixIcon: Icons.pin_drop_outlined,
                      validator: ValidationUtils().pinCodeValidator,
                      onFieldSubmitted: (v) {
                        if (v.length == 6 &&
                            provider.cityController.text.isEmpty) {
                          provider.fetchCountryDetails(context, pinCode: v);
                        }
                      },
                    ),
                  ),
                ),
              ],
            ),
            SizedBox(height: 2.h),

            /// -------- CITY / STATE / COUNTRY --------
            ResponsiveRow(
              children: [
                LabelWidget(
                  key: cityKey,
                  text: "City:",
                  isRequired: true,
                  child: CustomTextField(
                    controller: provider.cityController,
                    prefixIcon: Icons.location_city,
                    contentPaddingHeight: 2.5,
                    radius: 12,
                    borderType: TextFieldBorderType.full,
                    fillColor: gBgColor,
                    borderClr: gBgColor,
                    validator: ValidationUtils().cityValidator,
                  ),
                ),
                LabelWidget(
                  key: stateKey,
                  text: "State:",
                  isRequired: true,
                  child: CustomTextField(
                    controller: provider.stateController,
                    prefixIcon: Icons.map_outlined,
                    contentPaddingHeight: 2.5,
                    radius: 12,
                    borderType: TextFieldBorderType.full,
                    fillColor: gBgColor,
                    borderClr: gBgColor,
                    validator: ValidationUtils().stateValidator,
                  ),
                ),
                LabelWidget(
                  key: countryKey,
                  text: "Country:",
                  isRequired: true,
                  child: CustomTextField(
                    controller: provider.countryController,
                    prefixIcon: Icons.public,
                    contentPaddingHeight: 2.5,
                    radius: 12,
                    borderType: TextFieldBorderType.full,
                    fillColor: gBgColor,
                    borderClr: gBgColor,
                    validator: ValidationUtils().countryValidator,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget buildHealthDetails(BuildContext context, EvalProvider provider,
      ResponsiveHelper responsive) {
    return Form(
      key: formKey2,
      child: AnimatedSectionCard(
        icon: Icons.monitor_heart_outlined,
        title: "HEALTH",
        delay: 200,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            /// ---------- WEIGHT / HEIGHT ----------
            ResponsiveRow(
              children: [
                LabelWidget(
                  key: weightKey,
                  text: "Weight In Kgs",
                  isRequired: true,
                  child: CustomTextField(
                    controller: provider.weightController,
                    hintText: "Your answer",
                    keyboardType: TextInputType.number,
                    contentPaddingHeight: 2.5,
                    radius: 12,
                    borderType: TextFieldBorderType.full,
                    fillColor: gBgColor,
                    borderClr: gBgColor,
                    inputFormatters: [LengthLimitingTextInputFormatter(3)],
                    prefixIcon: Icons.monitor_weight_outlined,
                    validator: (v) {
                      if (v == null || v.isEmpty) return 'Please enter Weight';
                      final w = int.tryParse(v);
                      if (w == null || w < 20 || w > 120) {
                        return 'Please enter valid Weight';
                      }
                      return null;
                    },
                  ),
                ),
                LabelWidget(
                  key: heightKey,
                  text: "Height In Feet & Inches",
                  isRequired: true,
                  child: Row(
                    children: [
                      Expanded(
                        child: Consumer<EvalProvider>(
                          builder: (_, p, __) => CommonDropdown(
                            label: 'Feet',
                            value: p.ft == -1 ? null : p.ft.toString(),
                            priority: lst,
                            isFullBorder: true,
                            contentPaddingHeight: 1.9,
                            radius: 12,
                            fillColor: gBgColor,
                            borderClr: gBgColor,
                            showCheckIcon: false,
                            onChanged: (v) {
                              p.ft = int.tryParse(v!) ?? -1;
                              p.notifyListeners();
                            },
                            validator: (v) {
                              return ValidationUtils().heightValidator(
                                v,
                                p.inches == -1 ? null : p.inches.toString(),
                              );
                            },
                          ),
                        ),
                      ),
                      SizedBox(width: 1.w),
                      Expanded(
                        child: Consumer<EvalProvider>(
                          builder: (_, p, __) => CommonDropdown(
                            label: 'Inches',
                            value: p.inches == -1 ? null : p.inches.toString(),
                            priority: lst1,
                            isFullBorder: true,
                            contentPaddingHeight: 1.9,
                            radius: 12,
                            fillColor: gBgColor,
                            borderClr: gBgColor,
                            showCheckIcon: false,
                            onChanged: (v) {
                              p.inches = int.tryParse(v!) ?? -1;
                              p.notifyListeners();
                            },
                            validator: (v) {
                              return ValidationUtils().heightValidator(
                                p.ft == -1 ? null : p.ft.toString(),
                                v,
                              );
                            },
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            SizedBox(height: 2.h),

            /// ---------- HEAL ----------
            LabelWidget(
              key: healKey,
              text:
                  "Brief Paragraph About Your Current Complaints & What You Are Looking To Heal Here",
              isRequired: true,
              child: CustomTextField(
                controller: provider.healController,
                hintText: "Your answer",
                prefixIcon: Icons.healing,
                contentPaddingHeight: 2.5,
                radius: 12,
                borderType: TextFieldBorderType.full,
                fillColor: gBgColor,
                borderClr: gBgColor,
                validator: (v) {
                  if (v == null || v.isEmpty) return 'Please enter Heal';
                  if (v.length < 2) return 'Please provide more details';
                  return null;
                },
              ),
            ),
            SizedBox(height: 2.h),

            /// ---------- HEALTH CHECKBOX 1 ----------
            LabelWidget(
              key: health1Key,
              text: "Please check all that apply to you.",
              isRequired: true,
              child: Consumer<EvalProvider>(
                builder: (_, p, __) => Column(
                  children: [
                    ...p.healthCheckBox1.map(
                      (e) => CommonSelectionWidgets.buildCheckBox(
                        value: e.value ?? false,
                        title: e.title ?? '',
                        activeColor: kPrimaryColor,
                        selectedTextColor: kTextColor,
                        unSelectedTextColor: gHintTextColor,
                        selectedFontFamily: kFontMedium,
                        unSelectedFontFamily: kFontBook,
                        selectedFontSize: fontSize12,
                        unSelectedFontSize: fontSize10,
                        onChanged: (v) {
                          p.handleCheckBoxChange('health1', e, v);
                        },
                      ),
                    ),
                    if (p.selectedHealthCheckBox1
                        .any((e) => e.toLowerCase().contains("other"))) ...[
                      SizedBox(height: 1.h),
                      CustomTextField(
                        controller: p.checkbox1OtherController,
                        hintText: "Your answer",
                        prefixIcon: Icons.record_voice_over_outlined,
                        validator: (v) => v == null || v.trim().length < 2
                            ? 'Please mention Other details'
                            : null,
                      ),
                    ],
                  ],
                ),
              ),
            ),

            SizedBox(height: 2.h),

            /// ---------- HEALTH CHECKBOX 2 ----------
            LabelWidget(
              key: health2Key,
              text: "Please check all of the boxes that apply to you.",
              isRequired: true,
              child: Consumer<EvalProvider>(
                builder: (_, p, __) => Column(
                  children: p.healthCheckBox2
                      .map(
                        (e) => CommonSelectionWidgets.buildCheckBox(
                          value: e.value ?? false,
                          title: e.title ?? '',
                          activeColor: kPrimaryColor,
                          selectedTextColor: kTextColor,
                          unSelectedTextColor: gHintTextColor,
                          selectedFontFamily: kFontMedium,
                          unSelectedFontFamily: kFontBook,
                          selectedFontSize: fontSize12,
                          unSelectedFontSize: fontSize10,
                          onChanged: (v) {
                            p.handleCheckBoxChange('health2', e, v);
                          },
                        ),
                      )
                      .toList(),
                ),
              ),
            ),

            SizedBox(height: 2.h),

            /// ---------- TONGUE COATING ----------
            LabelWidget(
              key: tongueCoatingKey,
              text: "Tongue Coating",
              isRequired: true,
              child: Consumer<EvalProvider>(
                builder: (_, p, __) => Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    CommonSelectionWidgets.selectionLayout(
                      wrap: true,
                      spacing: 20,
                      runSpacing: 8,
                      children: p.tongueCoating
                          .map(
                            (item) => CommonSelectionWidgets.buildRadioOption(
                              title: item,
                              value: item,
                              groupValue: p.tongueCoatingRadio,
                              activeColor: kPrimaryColor,
                              selectedTextColor: kTextColor,
                              unSelectedTextColor: gHintTextColor,
                              selectedFontFamily: kFontMedium,
                              unSelectedFontFamily: kFontBook,
                              selectedFontSize: fontSize12,
                              unSelectedFontSize: fontSize10,
                              onChanged: (v) {
                                p.tongueCoatingRadio = v!;
                                p.notifyListeners();
                              },
                            ),
                          )
                          .toList(),
                    ),
                    if (p.tongueCoatingRadio == "Other") ...[
                      SizedBox(height: 1.h),
                      CustomTextField(
                        controller: p.tongueCoatingController,
                        hintText: "Your answer",
                        prefixIcon: Icons.record_voice_over_outlined,
                        validator: (v) => v == null || v.isEmpty
                            ? 'Please enter tongue coating details'
                            : null,
                      ),
                    ],
                  ],
                ),
              ),
            ),

            SizedBox(height: 2.h),

            /// ---------- URINATION ----------
            LabelWidget(
              key: urinationKey,
              text:
                  "Has Frequency Of Urination Increased Or Decreased In The Recent Past?",
              isRequired: true,
              child: CommonSelectionWidgets.selectionLayout(
                wrap: true,
                spacing: 20,
                runSpacing: 8,
                children: provider.urination
                    .map(
                      (item) => CommonSelectionWidgets.buildRadioOption(
                        title: item,
                        value: item,
                        groupValue: provider.urinationValue,
                        activeColor: kPrimaryColor,
                        selectedTextColor: kTextColor,
                        unSelectedTextColor: gHintTextColor,
                        selectedFontFamily: kFontMedium,
                        unSelectedFontFamily: kFontBook,
                        selectedFontSize: fontSize12,
                        unSelectedFontSize: fontSize10,
                        onChanged: (v) {
                          provider.urinationValue = v!;
                          provider.notifyListeners();
                        },
                      ),
                    )
                    .toList(),
              ),
            ),
            SizedBox(height: 2.h),

            /// ---------- URINE COLOR ----------
            LabelWidget(
              key: urineColorKey,
              text: "Urine Color",
              isRequired: true,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  CommonSelectionWidgets.selectionLayout(
                    wrap: true,
                    spacing: 20,
                    runSpacing: 8,
                    children: provider.urineColor
                        .map(
                          (item) => CommonSelectionWidgets.buildRadioOption(
                            title: item,
                            value: item,
                            groupValue: provider.urineColorValue,
                            activeColor: kPrimaryColor,
                            selectedTextColor: kTextColor,
                            unSelectedTextColor: gHintTextColor,
                            selectedFontFamily: kFontMedium,
                            unSelectedFontFamily: kFontBook,
                            selectedFontSize: fontSize12,
                            unSelectedFontSize: fontSize10,
                            onChanged: (v) {
                              provider.urineColorValue = v!;
                              provider.notifyListeners();
                            },
                          ),
                        )
                        .toList(),
                  ),
                  if (provider.urineColorValue == "Other") ...[
                    SizedBox(height: 1.h),
                    CustomTextField(
                      controller: provider.urinColorController,
                      hintText: "Your answer",
                      prefixIcon: Icons.opacity_outlined,
                      validator: (v) => v == null || v.isEmpty
                          ? 'Please enter Urine Color'
                          : null,
                    ),
                  ],
                ],
              ),
            ),
            SizedBox(height: 2.h),

            /// ---------- URINE SMELL ----------
            LabelWidget(
              key: urineSmellKey,
              text: "Urine Smell",
              isRequired: true,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  CommonSelectionWidgets.selectionLayout(
                    wrap: true,
                    spacing: 16,
                    runSpacing: 8,
                    children: provider.urinSmellList
                        .map(
                          (e) => CommonSelectionWidgets.buildCheckBox(
                            value: e.value ?? false,
                            title: e.title ?? '',
                            width: responsive.isDesktop ? 15.w : 30.w,
                            activeColor: kPrimaryColor,
                            selectedTextColor: kTextColor,
                            unSelectedTextColor: gHintTextColor,
                            selectedFontFamily: kFontMedium,
                            unSelectedFontFamily: kFontBook,
                            selectedFontSize: fontSize12,
                            unSelectedFontSize: fontSize10,
                            onChanged: (v) {
                              provider.handleCheckBoxChange('smell', e, v);
                            },
                          ),
                        )
                        .toList(),
                  ),
                  if (provider.selectedUrinSmellList
                      .any((e) => (e ?? '').toString().contains("Other:"))) ...[
                    SizedBox(height: 1.h),
                    CustomTextField(
                      controller: provider.urinSmellController,
                      hintText: "Your answer",
                      prefixIcon: Icons.air_outlined,
                      validator: (v) => v == null || v.isEmpty
                          ? 'Please enter urine smell details'
                          : null,
                    ),
                  ],
                ],
              ),
            ),
            SizedBox(height: 2.h),

            /// ---------- URINE LOOK ----------
            LabelWidget(
              key: urineLookKey,
              text: "What Does Your Urine Look Like?",
              isRequired: true,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  CommonSelectionWidgets.selectionLayout(
                    wrap: true,
                    spacing: 20,
                    runSpacing: 8,
                    children: provider.urineLookLike
                        .map(
                          (item) => CommonSelectionWidgets.buildRadioOption(
                            title: item,
                            value: item,
                            groupValue: provider.urineLookLikeValue,
                            activeColor: kPrimaryColor,
                            selectedTextColor: kTextColor,
                            unSelectedTextColor: gHintTextColor,
                            selectedFontFamily: kFontMedium,
                            unSelectedFontFamily: kFontBook,
                            selectedFontSize: fontSize12,
                            unSelectedFontSize: fontSize10,
                            onChanged: (v) {
                              provider.urineLookLikeValue = v!;
                              provider.notifyListeners();
                            },
                          ),
                        )
                        .toList(),
                  ),
                  if (provider.urineLookLikeValue == "Other") ...[
                    SizedBox(height: 1.h),
                    CustomTextField(
                      controller: provider.urinLooksLikeController,
                      hintText: "Your answer",
                      prefixIcon: Icons.remove_red_eye_outlined,
                      validator: (v) => v == null || v.isEmpty
                          ? 'Please enter urine appearance'
                          : null,
                    ),
                  ],
                ],
              ),
            ),
            SizedBox(height: 2.h),

            /// ---------- STOOL ----------
            LabelWidget(
              key: stoolKey,
              text: "Which one is the closest match to your stool?",
              isRequired: true,
              child: CommonSelectionWidgets.selectionLayout(
                wrap: true,
                spacing: 20,
                runSpacing: 8,
                children: [
                  "Seperate hard lumps",
                  "Lumpy & sausage like",
                  "Sausage shape with cracks on the surface",
                  "Smooth, soft sausage or snake",
                  "Soft blobs with clear cut edges",
                  "Mushy consistency not Mostly",
                  "Liquid consistency with no solid pieces",
                ]
                    .map(
                      (item) => CommonSelectionWidgets.buildRadioOption(
                        title: item,
                        value: item,
                        groupValue: provider.selectedStoolMatch,
                        activeColor: kPrimaryColor,
                        selectedTextColor: kTextColor,
                        unSelectedTextColor: gHintTextColor,
                        selectedFontFamily: kFontMedium,
                        unSelectedFontFamily: kFontBook,
                        selectedFontSize: fontSize12,
                        unSelectedFontSize: fontSize10,
                        onChanged: (v) {
                          provider.selectedStoolMatch = v!;
                          provider.notifyListeners();
                        },
                      ),
                    )
                    .toList(),
              ),
            ),

            SizedBox(height: 2.h),

            /// ---------- MEDICAL INTERVENTIONS ----------
            LabelWidget(
              key: interventionKey,
              text: "Medical Interventions Done Before",
              isRequired: true,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  CommonSelectionWidgets.selectionLayout(
                    wrap: true,
                    spacing: 20,
                    runSpacing: 8,
                    children: provider.medicalInterventionsDoneBeforeList
                        .map(
                          (e) => CommonSelectionWidgets.buildCheckBox(
                            value: e.value ?? false,
                            title: e.title ?? '',
                            width: 15.w,
                            activeColor: kPrimaryColor,
                            selectedTextColor: kTextColor,
                            unSelectedTextColor: gHintTextColor,
                            selectedFontFamily: kFontMedium,
                            unSelectedFontFamily: kFontBook,
                            selectedFontSize: fontSize12,
                            unSelectedFontSize: fontSize10,
                            onChanged: (v) {
                              provider.handleCheckBoxChange(
                                'interventions',
                                e,
                                v,
                              );
                            },
                          ),
                        )
                        .toList(),
                  ),
                  if (provider.selectedmedicalInterventionsDoneBeforeList
                      .any((e) => (e ?? '').toString().contains("Other:"))) ...[
                    SizedBox(height: 1.h),
                    CustomTextField(
                      controller: provider.medicalInterventionsDoneController,
                      hintText: "Your answer",
                      prefixIcon: Icons.medical_information_outlined,
                      validator: (v) => v == null || v.isEmpty
                          ? 'Please enter Medical Interventions'
                          : null,
                    ),
                  ],
                ],
              ),
            ),
            SizedBox(height: 2.h),

            /// ---------- MEDICATIONS ----------
            LabelWidget(
              key: medicationKey,
              text:
                  "Any Medications/Supplements/Inhalers/Contraceptives You Consume At The Moment",
              isRequired: true,
              child: CustomTextField(
                controller: provider.medicationsController,
                prefixIcon: Icons.medical_services_outlined,
                contentPaddingHeight: 2.5,
                radius: 12,
                borderType: TextFieldBorderType.full,
                fillColor: gBgColor,
                borderClr: gBgColor,
                hintText: "Your answer",
                validator: (v) => v == null || v.isEmpty
                    ? 'Please mention medications'
                    : null,
              ),
            ),
            SizedBox(height: 2.h),

            /// ---------- HOLISTIC ----------
            LabelWidget(
              key: holisticKey,
              text:
                  "Holistic/Alternative Therapies You Have Been Through & When",
              isRequired: true,
              child: CustomTextField(
                controller: provider.holisticController,
                prefixIcon: Icons.self_improvement,
                contentPaddingHeight: 2.5,
                radius: 12,
                borderType: TextFieldBorderType.full,
                fillColor: gBgColor,
                borderClr: gBgColor,
                hintText: "Your answer",
                validator: (v) => v == null || v.isEmpty
                    ? 'Please mention therapy details'
                    : null,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget buildMenstrualDetails(BuildContext context, EvalProvider provider) {
    Widget radioWrap({
      required List<String> list,
      required String groupValue,
      required ValueChanged<String?> onChanged,
      double spacing = 4,
      double runSpacing = 1,
    }) {
      return SizedBox(
        width: double.infinity,
        child: Align(
          alignment: Alignment.centerLeft,
          child: CommonSelectionWidgets.selectionLayout(
            wrap: true,
            spacing: spacing.w,
            runSpacing: runSpacing.h,
            children: list
                .map(
                  (item) => CommonSelectionWidgets.buildRadioOption(
                    title: item,
                    value: item,
                    groupValue: groupValue,
                    activeColor: kPrimaryColor,
                    selectedTextColor: kTextColor,
                    unSelectedTextColor: gHintTextColor,
                    selectedFontFamily: kFontMedium,
                    unSelectedFontFamily: kFontBook,
                    selectedFontSize: fontSize12,
                    unSelectedFontSize: fontSize10,
                    onChanged: onChanged,
                  ),
                )
                .toList(),
          ),
        ),
      );
    }

    Widget requiredTextField({
      required TextEditingController controller,
      required IconData icon,
      String hint = "Your answer",
    }) {
      return CustomTextField(
        controller: controller,
        prefixIcon: icon,
        contentPaddingHeight: 2.5,
        radius: 12,
        borderType: TextFieldBorderType.full,
        fillColor: gBgColor,
        borderClr: gBgColor,
        hintText: hint,
        validator: (v) =>
            v == null || v.isEmpty ? 'This field is required' : null,
      );
    }

    return Form(
      key: formKey3,
      child: AnimatedSectionCard(
        icon: Icons.calendar_month_rounded,
        title: "Menstrual and sexual history Questions",
        delay: 200,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ResponsiveRow(
              children: [
                LabelWidget(
                  key: lmpKey,
                  text: "LMP (Last date of menstrual period)",
                  isRequired: true,
                  child: requiredTextField(
                    controller: provider.lmpController,
                    icon: Icons.calendar_today_outlined,
                  ),
                ),
                LabelWidget(
                  key: cycleLengthKey,
                  text: "Cycle length",
                  isRequired: true,
                  child: requiredTextField(
                    controller: provider.cycleLengthController,
                    icon: Icons.loop_outlined,
                  ),
                ),
                LabelWidget(
                  key: cycleDurationKey,
                  text: "Cycle duration",
                  isRequired: true,
                  child: requiredTextField(
                    controller: provider.cycleDurationController,
                    icon: Icons.timelapse_outlined,
                  ),
                ),
              ],
            ),
            SizedBox(height: 2.h),
            ResponsiveRow(
              children: [
                LabelWidget(
                  key: clotsKey,
                  text: "Any clots present",
                  isRequired: true,
                  child: Consumer<EvalProvider>(
                    builder: (_, p, __) => radioWrap(
                      list: p.menstrualList,
                      groupValue: p.selectedClots,
                      onChanged: (v) {
                        p.selectedClots = v!;
                        p.notifyListeners();
                      },
                    ),
                  ),
                ),
                LabelWidget(
                  key: crampsKey,
                  text: "Cramps during periods",
                  isRequired: true,
                  child: Consumer<EvalProvider>(
                    builder: (_, p, __) => radioWrap(
                      list: p.menstrualList,
                      groupValue: p.selectedCramps,
                      onChanged: (v) {
                        p.selectedCramps = v!;
                        p.notifyListeners();
                      },
                    ),
                  ),
                ),
                LabelWidget(
                  key: regularityKey,
                  text: "Regularity",
                  isRequired: true,
                  child: Consumer<EvalProvider>(
                    builder: (_, p, __) => radioWrap(
                      list: p.regularityList,
                      groupValue: p.selectedRegularity,
                      onChanged: (v) {
                        p.selectedRegularity = v!;
                        p.notifyListeners();
                      },
                    ),
                  ),
                ),
              ],
            ),
            SizedBox(height: 2.h),
            ResponsiveRow(
              children: [
                LabelWidget(
                  key: obstetricKey,
                  text: "Obstetric history",
                  isRequired: true,
                  child: requiredTextField(
                    controller: provider.obstetricController,
                    icon: Icons.pregnant_woman_outlined,
                  ),
                ),
                LabelWidget(
                  key: vaginalKey,
                  text: "Vaginal discharge",
                  isRequired: true,
                  child: Consumer<EvalProvider>(
                    builder: (_, p, __) => Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        radioWrap(
                          list: p.menstrualList,
                          groupValue: p.selectedVaginal,
                          onChanged: (v) {
                            p.selectedVaginal = v!;
                            p.notifyListeners();
                          },
                        ),
                        if (p.selectedVaginal == "Yes") ...[
                          SizedBox(height: 1.h),
                          LabelWidget(
                            key: vaginalColorKey,
                            text: "What is the colour",
                            isRequired: true,
                            child: requiredTextField(
                              controller: provider.colorController,
                              icon: Icons.opacity_outlined,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  bool validateAllQuestions(
    EvalProvider provider,
  ) {
    /// =========================
    /// PERSONAL
    /// =========================

    if (provider.fNameController.text.trim().isEmpty) {
      scrollToWidget(fNameKey);
      AppConfig().showSnackbar(
        context,
        "Please enter First Name",
        isError: true,
      );
      return false;
    }

    if (provider.lNameController.text.trim().isEmpty) {
      scrollToWidget(lNameKey);
      AppConfig().showSnackbar(
        context,
        "Please enter Last Name",
        isError: true,
      );
      return false;
    }

    if (provider.mobileController.text.trim().isEmpty) {
      scrollToWidget(phoneKey);
      AppConfig().showSnackbar(
        context,
        "Please enter Phone Number",
        isError: true,
      );
      return false;
    }

    if (provider.emailController.text.trim().isEmpty) {
      scrollToWidget(emailKey);
      AppConfig().showSnackbar(
        context,
        "Please enter Email",
        isError: true,
      );
      return false;
    }

    if (provider.ageController.text.trim().isEmpty) {
      scrollToWidget(ageKey);
      AppConfig().showSnackbar(
        context,
        "Please enter Age",
        isError: true,
      );
      return false;
    }

    if (provider.gender.trim().isEmpty) {
      scrollToWidget(genderKey);
      AppConfig().showSnackbar(
        context,
        "Please select Gender",
        isError: true,
      );
      return false;
    }

    if (provider.maritalStatus.trim().isEmpty) {
      scrollToWidget(maritalStatusKey);
      AppConfig().showSnackbar(
        context,
        "Please select Marital Status",
        isError: true,
      );
      return false;
    }

    if (provider.dobController.text.trim().isEmpty) {
      scrollToWidget(dateOfBirthKey);
      AppConfig().showSnackbar(
        context,
        "Please select Date Of Birth",
        isError: true,
      );
      return false;
    }

    if ((provider.dateOfTime ?? '').trim().isEmpty) {
      scrollToWidget(timeOfBirthKey);
      AppConfig().showSnackbar(
        context,
        "Please select Time Of Birth",
        isError: true,
      );
      return false;
    }

    if (provider.address1Controller.text.trim().isEmpty) {
      scrollToWidget(houseNoKey);
      AppConfig().showSnackbar(
        context,
        "Please enter House Number",
        isError: true,
      );
      return false;
    }

    if (provider.address2Controller.text.trim().isEmpty) {
      scrollToWidget(addressKey);
      AppConfig().showSnackbar(
        context,
        "Please enter Address",
        isError: true,
      );
      return false;
    }

    if (provider.professionController.text.trim().isEmpty) {
      scrollToWidget(professionKey);
      AppConfig().showSnackbar(
        context,
        "Please enter Profession",
        isError: true,
      );
      return false;
    }

    if (provider.pinCodeController.text.trim().isEmpty) {
      scrollToWidget(pinCodeKey);
      AppConfig().showSnackbar(
        context,
        "Please enter Pincode",
        isError: true,
      );
      return false;
    }

    if (provider.cityController.text.trim().isEmpty) {
      scrollToWidget(cityKey);
      AppConfig().showSnackbar(
        context,
        "Please enter City",
        isError: true,
      );
      return false;
    }

    if (provider.stateController.text.trim().isEmpty) {
      scrollToWidget(stateKey);
      AppConfig().showSnackbar(
        context,
        "Please enter State",
        isError: true,
      );
      return false;
    }

    if (provider.countryController.text.trim().isEmpty) {
      scrollToWidget(countryKey);
      AppConfig().showSnackbar(
        context,
        "Please enter Country",
        isError: true,
      );
      return false;
    }

    /// =========================
    /// HEALTH
    /// =========================

    if (provider.weightController.text.trim().isEmpty) {
      scrollToWidget(weightKey);
      AppConfig().showSnackbar(
        context,
        "Please enter Weight",
        isError: true,
      );
      return false;
    }

    if (provider.ft == -1 || provider.inches == -1) {
      scrollToWidget(heightKey);
      AppConfig().showSnackbar(
        context,
        "Please select Height",
        isError: true,
      );
      return false;
    }

    if (provider.healController.text.trim().isEmpty) {
      scrollToWidget(healKey);
      AppConfig().showSnackbar(
        context,
        "Please enter Heal details",
        isError: true,
      );
      return false;
    }

    if (provider.selectedHealthCheckBox1.isEmpty) {
      scrollToWidget(health1Key);
      AppConfig().showSnackbar(
        context,
        "Please select Health options",
        isError: true,
      );
      return false;
    }

    if (provider.selectedHealthCheckBox2.isEmpty) {
      scrollToWidget(health2Key);
      AppConfig().showSnackbar(
        context,
        "Please select applicable boxes",
        isError: true,
      );
      return false;
    }

    if (provider.tongueCoatingRadio.trim().isEmpty) {
      scrollToWidget(tongueCoatingKey);
      AppConfig().showSnackbar(
        context,
        "Please select Tongue Coating",
        isError: true,
      );
      return false;
    }

    if (provider.urinationValue.trim().isEmpty) {
      scrollToWidget(urinationKey);
      AppConfig().showSnackbar(
        context,
        "Please select Urination option",
        isError: true,
      );
      return false;
    }

    if (provider.urineColorValue.trim().isEmpty) {
      scrollToWidget(urineColorKey);
      AppConfig().showSnackbar(
        context,
        "Please select Urine Color",
        isError: true,
      );
      return false;
    }

    if (provider.selectedUrinSmellList.isEmpty) {
      scrollToWidget(urineSmellKey);
      AppConfig().showSnackbar(
        context,
        "Please select Urine Smell",
        isError: true,
      );
      return false;
    }

    if (provider.urineLookLikeValue.trim().isEmpty) {
      scrollToWidget(urineLookKey);
      AppConfig().showSnackbar(
        context,
        "Please select Urine Look",
        isError: true,
      );
      return false;
    }

    if (provider.selectedStoolMatch.trim().isEmpty) {
      scrollToWidget(stoolKey);
      AppConfig().showSnackbar(
        context,
        "Please select Stool Match",
        isError: true,
      );
      return false;
    }

    if (provider.selectedmedicalInterventionsDoneBeforeList.isEmpty) {
      scrollToWidget(interventionKey);
      AppConfig().showSnackbar(
        context,
        "Please select Medical Interventions",
        isError: true,
      );
      return false;
    }

    if (provider.medicationsController.text.trim().isEmpty) {
      scrollToWidget(medicationKey);
      AppConfig().showSnackbar(
        context,
        "Please enter Medication details",
        isError: true,
      );
      return false;
    }

    if (provider.holisticController.text.trim().isEmpty) {
      scrollToWidget(holisticKey);
      AppConfig().showSnackbar(
        context,
        "Please enter Holistic details",
        isError: true,
      );
      return false;
    }

    /// =========================
    /// MENSTRUAL
    /// =========================

    if (!provider.isMale) {
      if (provider.lmpController.text.trim().isEmpty) {
        scrollToWidget(lmpKey);
        AppConfig().showSnackbar(
          context,
          "Please enter LMP",
          isError: true,
        );
        return false;
      }

      if (provider.cycleLengthController.text.trim().isEmpty) {
        scrollToWidget(cycleLengthKey);
        AppConfig().showSnackbar(
          context,
          "Please enter Cycle Length",
          isError: true,
        );
        return false;
      }

      if (provider.cycleDurationController.text.trim().isEmpty) {
        scrollToWidget(cycleDurationKey);
        AppConfig().showSnackbar(
          context,
          "Please enter Cycle Duration",
          isError: true,
        );
        return false;
      }

      if (provider.selectedClots.trim().isEmpty) {
        scrollToWidget(clotsKey);
        AppConfig().showSnackbar(
          context,
          "Please select Clots option",
          isError: true,
        );
        return false;
      }

      if (provider.selectedCramps.trim().isEmpty) {
        scrollToWidget(crampsKey);
        AppConfig().showSnackbar(
          context,
          "Please select Cramps option",
          isError: true,
        );
        return false;
      }

      if (provider.selectedRegularity.trim().isEmpty) {
        scrollToWidget(regularityKey);
        AppConfig().showSnackbar(
          context,
          "Please select Regularity",
          isError: true,
        );
        return false;
      }

      if (provider.obstetricController.text.trim().isEmpty) {
        scrollToWidget(obstetricKey);
        AppConfig().showSnackbar(
          context,
          "Please enter Obstetric History",
          isError: true,
        );
        return false;
      }

      if (provider.selectedVaginal.trim().isEmpty) {
        scrollToWidget(vaginalKey);
        AppConfig().showSnackbar(
          context,
          "Please select Vaginal Discharge",
          isError: true,
        );
        return false;
      }

      if (provider.selectedVaginal == "Yes" &&
          provider.colorController.text.trim().isEmpty) {
        scrollToWidget(vaginalColorKey);

        AppConfig().showSnackbar(
          context,
          "Please enter Discharge Colour",
          isError: true,
        );

        return false;
      }
    }

    return true;
  }

  createFormMap(EvalProvider provider) {
    return EvaluationModelFormat1(
      fname: provider.fNameController.text.capitalize(),
      lname: provider.lNameController.text.capitalize(),
      maritalStatus: provider.maritalStatus,
      phone: provider.mobileController.text,
      email: provider.emailController.text,
      age: provider.ageController.text,
      gender: provider.gender,
      dateOfBirth: provider.dobController.text.toString(),
      birthOfTime: provider.dateOfTime.toString(),
      profession: provider.professionController.text.capitalize(),
      address1: "No. " + provider.address1Controller.text,
      address2: provider.address2Controller.text,
      city: provider.cityController.text,
      state: provider.stateController.text,
      country: provider.countryController.text,
      pincode: provider.pinCodeController.text,
      weight: provider.weightController.text,
      height: provider.heightText,
      looking_to_heal: provider.healController.text,
      checkList1: provider.selectedHealthCheckBox1.join(','),
      checkList1Other: provider.checkbox1OtherController.text,
      checkList2: provider.selectedHealthCheckBox2.join(','),
      tongueCoating: provider.tongueCoatingRadio,
      tongueCoating_other:
          (provider.tongueCoatingRadio.toLowerCase().contains("other"))
              ? provider.tongueCoatingController.text
              : '',
      urinationIssue: provider.urinationValue,
      urinColor: provider.urineColorValue,
      urinColor_other: provider.urineColorValue.toLowerCase().contains("other")
          ? provider.urinColorController.text
          : '',
      urinSmell: provider.selectedUrinSmellList.join(','),
      urinSmell_other: provider.urinSmellOtherSelected
          ? provider.urinSmellController.text
          : '',
      urinLooksLike: provider.urineLookLikeValue,
      urinLooksLike_other:
          provider.urineLookLikeValue.toLowerCase().contains("other")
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
      lmp: provider.lmpController.text,
      cycleLength: provider.cycleLengthController.text,
      cycleDuration: provider.cycleDurationController.text,
      clots: provider.selectedClots,
      cramps: provider.selectedCramps,
      vaginal: provider.selectedVaginal,
      regularity: provider.selectedRegularity,
      dischargeColour: provider.colorController.text,
      obstetric: provider.obstetricController.text,
      part: "1",
    );
  }
}
