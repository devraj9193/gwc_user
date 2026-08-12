import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_sizer/flutter_sizer.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import 'package:gwc_customer_web/widgets/dart_extensions.dart';

import '../../../model/evaluation_from_models/eval_page1_format.dart';
import '../../../providers/evaluation_provider.dart';
import '../../../utils/app_config.dart';
import '../../../widgets/button_widget.dart';
import '../../../widgets/constants.dart';
import '../../../widgets/text_fields/common_drop_down.dart';
import '../../../widgets/text_fields/custom_date_text_field.dart';
import '../../../widgets/widgets.dart';
import '../widgets/label_text_field.dart';
import '../widgets/page_heading.dart';

class Form1Page extends StatefulWidget {
  final PageController controller;

  const Form1Page({Key? key, required this.controller}) : super(key: key);

  @override
  State<Form1Page> createState() => _Form1PageState();
}

class _Form1PageState extends State<Form1Page> {
  final scrollController = ScrollController();
  final formKey1 = GlobalKey<FormState>();
  final pref = AppConfig().preferences;

  // Field keys for scrolling
  final fNameKey = GlobalKey();
  final lNameKey = GlobalKey();
  final maritalKey = GlobalKey();
  final phoneKey = GlobalKey();
  final emailKey = GlobalKey();
  final ageKey = GlobalKey();
  final genderKey = GlobalKey();
  final professionKey = GlobalKey();
  final dateOfBirthKey = GlobalKey();
  final dateOfTimeKey = GlobalKey();
  final flatKey = GlobalKey();
  final addressKey = GlobalKey();
  final pinCodeKey = GlobalKey();
  final cityKey = GlobalKey();
  final stateKey = GlobalKey();
  final countryKey = GlobalKey();

  final List<String> timeOfBirthOptions = [
    '10am - 2pm',
    '10pm -2am',
    '6am - 10am',
    '6pm - 10pm',
    '2pm -6pm',
    '2am - 6am',
  ];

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

  bool validateAndScroll() {
    final provider = context.read<EvaluationProvider>();
    final currentState = formKey1.currentState;
    if (currentState == null) return false;

    bool isValid = currentState.validate();

    // Marital Status validation
    if (provider.maritalStatus.trim().isEmpty) {
      scrollToField(maritalKey);
      AppConfig().showSnackbar(context, 'Please select Marital Status',
          bottomPadding: 100);
      return false;
    }

    // Gender validation
    if (provider.gender.trim().isEmpty) {
      scrollToField(genderKey);
      AppConfig()
          .showSnackbar(context, 'Please select Gender', bottomPadding: 100);
      return false;
    }

    // Profession validation
    if (provider.professionController.text.trim().isEmpty) {
      scrollToField(professionKey);
      // validation text field already present
      return false;
    }

    // Time Of Birth validation (dropdown)
    if (provider.dateOfTime == null || provider.dateOfTime!.trim().isEmpty) {
      scrollToField(dateOfTimeKey);
      AppConfig().showSnackbar(context, 'Please Select a Time Of Birth',
          bottomPadding: 100);
      return false;
    }

    if (isValid) return true;

    // Scroll to first invalid field (text fields)
    final allKeys = [
      fNameKey,
      lNameKey,
      maritalKey,
      phoneKey,
      emailKey,
      ageKey,
      genderKey,
      professionKey,
      dateOfBirthKey,
      dateOfTimeKey,
      flatKey,
      addressKey,
      pinCodeKey,
      cityKey,
      stateKey,
      countryKey,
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
          key: formKey1,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const PageHeading(heading: "Personal Details"),
              LabelTextField(name: 'First Name:', key: fNameKey, isStart: true),
              CustomTextField(
                controller: provider.fNameController,
                hintText: "Your answer",
                borderType: TextFieldBorderType.underline,
                keyboardType: TextInputType.name,
                textInputAction: TextInputAction.next,
                prefixIcon: Icons.person,
                validator: (value) =>
                    provider.validateName(value, 'First Name'),
              ),
              LabelTextField(name: 'Last Name:', key: lNameKey),
              CustomTextField(
                controller: provider.lNameController,
                hintText: "Your answer",
                borderType: TextFieldBorderType.underline,
                keyboardType: TextInputType.name,
                prefixIcon: Icons.person,
                textInputAction: TextInputAction.next,
                validator: (value) => provider.validateName(value, 'Last Name'),
              ),
              LabelTextField(name: 'Marital Status:', key: maritalKey),
              SizedBox(height: 1.h),
              Row(
                children: ['Single', 'Married', 'Separated'].map((status) {
                  return Padding(
                    padding: EdgeInsets.only(right: 3.w),
                    child: GestureDetector(
                      onTap: () =>
                          setState(() => provider.maritalStatus = status),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Radio<String>(
                            value: status,
                            activeColor: kPrimaryColor,
                            groupValue: provider.maritalStatus,
                            onChanged: (value) {
                              setState(() =>
                                  provider.maritalStatus = value as String);
                            },
                          ),
                          Text(
                            status,
                            style: buildTextStyle(
                              color: provider.maritalStatus == status
                                  ? kTextColor
                                  : gHintTextColor,
                              fontFamily: provider.maritalStatus == status
                                  ? kFontMedium
                                  : kFontBook,
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                }).toList(),
              ),
              LabelTextField(name: 'Phone Number:', key: phoneKey),
              CustomTextField(
                controller: provider.mobileController,
                hintText: "Your answer",
                borderType: TextFieldBorderType.underline,
                keyboardType: TextInputType.number,
                prefixIcon: Icons.phone_iphone,
                textInputAction: TextInputAction.next,
                validator: (value) => provider.validatePhone(value),
              ),
              LabelTextField(name: 'Email ID:', key: emailKey),
              CustomTextField(
                controller: provider.emailController,
                hintText: "Your answer",
                borderType: TextFieldBorderType.underline,
                keyboardType: TextInputType.emailAddress,
                prefixIcon: Icons.email_outlined,
                textInputAction: TextInputAction.next,
                validator: (value) => provider.validateEmail(value),
              ),
              LabelTextField(name: 'Age:', key: ageKey),
              CustomTextField(
                controller: provider.ageController,
                hintText: "Your answer",
                borderType: TextFieldBorderType.underline,
                keyboardType: TextInputType.number,
                prefixIcon: Icons.calendar_today,
                textInputAction: TextInputAction.next,
                inputFormatters: [LengthLimitingTextInputFormatter(2)],
                validator: (value) => provider.validateAge(value),
              ),
              LabelTextField(name: 'Gender:', key: genderKey),
              SizedBox(height: 1.h),
              Row(
                children: ['Male', 'Female', 'Other'].map((gender) {
                  return Padding(
                    padding: EdgeInsets.only(right: 3.w),
                    child: GestureDetector(
                      onTap: () => setState(() => provider.gender = gender),
                      child: Row(
                        children: [
                          Radio<String>(
                            value: gender,
                            activeColor: kPrimaryColor,
                            groupValue: provider.gender,
                            onChanged: (value) {
                              setState(() => provider.gender = value as String);
                            },
                          ),
                          Text(
                            gender,
                            style: buildTextStyle(
                              color: provider.gender == gender
                                  ? kTextColor
                                  : gHintTextColor,
                              fontFamily: provider.gender == gender
                                  ? kFontMedium
                                  : kFontBook,
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                }).toList(),
              ),
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        LabelTextField(
                            name: 'Date Of Birth:', key: dateOfBirthKey),
                        SizedBox(height: 1.h),
                        CustomTextField(
                          controller: TextEditingController(
                            text: provider.dateOfBirth != null
                                ? DateFormat('dd/MM/yyyy').format(provider.dateOfBirth!)
                                : '',
                          ),
                          hintText: 'dd/mm/yyyy',
                          height: 7.h,
                          readOnly: true,
                          validator: (val) {
                            if (val == null || val.trim().isEmpty) {
                              return 'Please Select a Date Of Birth';
                            }
                            return null;
                          },
                          onTap: () async {
                            final DateTime now = DateTime.now();
                            final DateTime lastDate =
                                DateTime(now.year - 10, now.month, now.day);
                            final DateTime firstDate = DateTime(
                                lastDate.year - 100, now.month, now.day);

                            final DateTime? picked = await showDatePicker(
                              context: context,
                              initialDate: provider.dateOfBirth ?? lastDate,
                              firstDate: firstDate,
                              lastDate: lastDate,
                            );
                            if (picked != null) {
                              setState(() {
                                provider.dateOfBirth = picked;
                              });
                            }
                          },
                          suffixIcon: Icons.calendar_today,
                          borderType: TextFieldBorderType.full,
                        ),
                      ],
                    ),
                  ),
                  SizedBox(width: 2.w),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        LabelTextField(
                            name: 'Time Of Birth:', key: dateOfTimeKey),
                        SizedBox(height: 1.h),
                        CommonDropdown(
                          label: 'Select Time Of Birth',
                          value: provider.dateOfTime,
                          height: 6.h,
                          priority: timeOfBirthOptions,
                          isFullBorder: true,
                          onChanged: (val) =>
                              setState(() => provider.dateOfTime = val),
                          validator: (val) {
                            if (val == null || val.trim().isEmpty) {
                              return 'Please Select a Time Of Birth';
                            }
                            return null;
                          },
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              LabelTextField(name: 'Profession:', key: professionKey),
              CustomTextField(
                controller: provider.professionController,
                hintText: "Your answer",
                borderType: TextFieldBorderType.underline,
                keyboardType: TextInputType.text,
                prefixIcon: Icons.work_outline,
                textInputAction: TextInputAction.next,
                validator: (value) =>
                    provider.validateRequired(value, 'Profession'),
              ),
              LabelTextField(name: 'Flat/House Number:', key: flatKey),
              CustomTextField(
                controller: provider.address1Controller,
                hintText: "Your answer",
                borderType: TextFieldBorderType.underline,
                keyboardType: TextInputType.streetAddress,
                prefixIcon: Icons.location_on_outlined,
                textInputAction: TextInputAction.next,
                inputFormatters: [
                  FilteringTextInputFormatter.allow(RegExp(r"[a-zA-Z0-9/-]")),
                ],
                validator: (value) =>
                    provider.validateRequired(value, 'Flat/House Number'),
              ),
              LabelTextField(name: 'Full Postal Address:', key: addressKey),
              CustomTextField(
                controller: provider.address2Controller,
                hintText: "Your answer",
                borderType: TextFieldBorderType.underline,
                keyboardType: TextInputType.streetAddress,
                prefixIcon: Icons.location_on_outlined,
                textInputAction: TextInputAction.next,
                validator: (value) =>
                    provider.validateRequired(value, 'Address', minLength: 10),
              ),
              LabelTextField(name: 'Pin Code:', key: pinCodeKey),
              FocusScope(
                onFocusChange: (value) {
                  if (provider.cityController.text.isEmpty && !value) {
                    if (provider.pinCodeController.text.length < 6) {
                      AppConfig().showSnackbar(
                          context, 'Pin code should be 6 digits',
                          bottomPadding: 100);
                    } else {
                      provider.fetchCountryDetails(
                        context,
                        pinCode: provider.pinCodeController.text,
                        countryCode: 'IN',
                      );
                    }
                  }
                },
                child: CustomTextField(
                  controller: provider.pinCodeController,
                  hintText: "Your answer",
                  borderType: TextFieldBorderType.underline,
                  textInputAction: TextInputAction.next,
                  prefixIcon: Icons.pin_sharp,
                  inputFormatters: [
                    FilteringTextInputFormatter.digitsOnly,
                    LengthLimitingTextInputFormatter(6),
                  ],
                  keyboardType: const TextInputType.numberWithOptions(),
                  validator: (value) => provider.validatePinCode(value),
                  onFieldSubmitted: (value) {
                    if (provider.cityController.text.isEmpty) {
                      provider.fetchCountryDetails(context,
                          pinCode: value, countryCode: 'IN');
                      FocusManager.instance.primaryFocus?.unfocus();
                    }
                  },
                  suffixWidget: (provider.pinCodeController.text.length != 6)
                      ? null
                      : GestureDetector(
                          onTap: () {
                            provider.fetchCountryDetails(
                              context,
                              pinCode: provider.pinCodeController.text,
                              countryCode: 'IN',
                            );
                            FocusManager.instance.primaryFocus?.unfocus();
                          },
                          child: const Icon(
                            Icons.keyboard_arrow_right,
                            color: gMainColor,
                            size: 22,
                          ),
                        ),
                ),
              ),
              LabelTextField(name: 'City:', key: cityKey),
              CustomTextField(
                controller: provider.cityController,
                hintText: "Your answer",
                borderType: TextFieldBorderType.underline,
                keyboardType: TextInputType.streetAddress,
                textInputAction: TextInputAction.next,
                prefixIcon: Icons.location_city_outlined,
                validator: (value) =>
                    provider.validateCityStateCountry(value, 'City'),
              ),
              LabelTextField(name: 'State:', key: stateKey),
              CustomTextField(
                controller: provider.stateController,
                hintText: "Your answer",
                borderType: TextFieldBorderType.underline,
                keyboardType: TextInputType.streetAddress,
                prefixIcon: Icons.location_on,
                textInputAction: TextInputAction.next,
                validator: (value) =>
                    provider.validateCityStateCountry(value, 'State'),
              ),
              LabelTextField(name: 'Country:', key: countryKey),
              CustomTextField(
                controller: provider.countryController,
                hintText: "Your answer",
                borderType: TextFieldBorderType.underline,
                keyboardType: TextInputType.streetAddress,
                textInputAction: TextInputAction.next,
                prefixIcon: Icons.public,
                validator: (value) =>
                    provider.validateCityStateCountry(value, 'Country'),
              ),
              SizedBox(height: 5.h),
              Center(
                child: ButtonWidget(
                  onPressed: () async {
                    if (validateAndScroll()) {
                      EvalPage1Format eval1 = EvalPage1Format(
                        fname: provider.fNameController.text.capitalize(),
                        lname: provider.lNameController.text.capitalize(),
                        maritalStatus: provider.maritalStatus,
                        phone: provider.mobileController.text,
                        email: provider.emailController.text,
                        age: provider.ageController.text,
                        gender: provider.gender,
                        dateOfBirth: provider.dateOfBirth.toString(),
                        birthOfTime: provider.dateOfTime.toString(),
                        profession: provider.professionController.text.capitalize(),
                        address1: "No. ${provider.address1Controller.text}",
                        address2: provider.address2Controller.text,
                        city: provider.cityController.text,
                        state: provider.stateController.text,
                        country: provider.countryController.text,
                        pinCode: provider.pinCodeController.text,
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
}
