import 'package:flutter/material.dart';
import 'package:flutter_sizer/flutter_sizer.dart';
import 'package:provider/provider.dart';

import '../../../model/evaluation_from_models/eval_page4_format.dart';
import '../../../providers/evaluation_provider.dart';
import '../../../utils/app_config.dart';
import '../../../widgets/button_widget.dart';
import '../../../widgets/constants.dart';
import '../../../widgets/text_fields/custom_date_text_field.dart';
import '../../../widgets/widgets.dart';
import '../widgets/label_text_field.dart';
import '../widgets/page_heading.dart';

class Form4Page extends StatefulWidget {
  final PageController controller;

  const Form4Page({
    Key? key, required this.controller,
  }) : super(key: key);

  @override
  State<Form4Page> createState() => _Form4PageState();
}

class _Form4PageState extends State<Form4Page> {
  final scrollController = ScrollController();
  final formKey1 = GlobalKey<FormState>();
  final pref = AppConfig().preferences;

  final customizedMealCheckBox = [
    "Veg",
    "Non-Veg",
    "Ovo-Vegetarian",
    "Vegan",
    "Others",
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
      Widget buildField({
        required String label,
        required TextEditingController controller,
        required IconData icon,
      }) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            LabelTextField(name: label),
            CustomTextField(
              controller: controller,
              hintText: "Your answer",
              borderType: TextFieldBorderType.underline,
              keyboardType: TextInputType.text,
              prefixIcon: icon,
              textInputAction: TextInputAction.next,
              validator: (value) {
                if (value!.isEmpty) return 'Please Provide Details';
                if (value.length < 2) return provider.emptyStringMsg;
                return null;
              },
            ),
          ],
        );
      }

      // 🔹 Radio button builder for reusability
      Widget buildWaterOption(String label) => GestureDetector(
        onTap: () => setState(() => provider.glassesOfWater = label),
        child: Row(
          children: [
            Radio<String>(
              value: label,
              groupValue: provider.glassesOfWater,
              activeColor: kPrimaryColor,
              onChanged: (value) {
                if (value != null) {
                  setState(() => provider.glassesOfWater = value);
                }
              },
            ),
            Text(
              label,
              style: buildTextStyle(
                color: provider.glassesOfWater == label
                    ? kTextColor
                    : gHintTextColor,
                fontFamily: provider.glassesOfWater == label
                    ? kFontMedium
                    : kFontBook,
              ),
            ),
          ],
        ),
      );

      return SingleChildScrollView(
        controller: scrollController,
        child: Form(
          key: formKey1,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const PageHeading(heading: "Food Habits"),

              const LabelTextField(
                name:
                'Do Certain Food Affect Your Digestion? If So, Please Provide Details.',
                isStart: true,
              ),
              CustomTextField(
                controller: provider.digestionController,
                hintText: "Your answer",
                borderType: TextFieldBorderType.underline,
                keyboardType: TextInputType.text,
                prefixIcon:Icons.health_and_safety_outlined,
                textInputAction: TextInputAction.next,
                validator: (v) =>
                v!.isEmpty ? 'Please Provide Details' : v.length < 2 ? provider.emptyStringMsg : null,
              ),

              buildField(
                label: 'Do You Follow Any Special Diet (Keto, etc)? If So, Please Provide Details',
                controller: provider.specialDietController,
                icon: Icons.restaurant_menu_outlined,
              ),
              buildField(
                label: 'Do You Have Any Known Food Allergy? If So, Please Provide Details.',
                controller: provider.foodAllergyController,
                icon: Icons.sick_outlined,
              ),
              buildField(
                label: 'Do You Have Any Known Intolerance? If So, Please Provide Details.',
                controller: provider.intoleranceController,
                icon: Icons.warning_amber_outlined,
              ),
              buildField(
                label: 'Do You Have Any Severe Food Cravings? If So, Please Provide Details.',
                controller: provider.cravingsController,
                icon: Icons.cookie_outlined,
              ),
              buildField(
                label: 'Do You Dislike Any Food? Please Mention All Of Them',
                controller: provider.dislikeFoodController,
                icon: Icons.block_outlined,
              ),

              const LabelTextField(
                name: 'How Many Glasses Of Water Do You Drink A Day?',
              ),

              Wrap(
                spacing: 10,
                children: [
                  buildWaterOption("1-2"),
                  buildWaterOption("3-4"),
                  buildWaterOption("6-8"),
                  buildWaterOption("9+"),
                ],
              ),

              SizedBox(height: 5.h),
              Center(
                child: ButtonWidget(
                  onPressed: () async {
                    if (validateAndScroll()) {
                      EvalPage4Format eval1 = EvalPage4Format(
                        digesion: provider.digestionController.text,
                        diet: provider.specialDietController.text,
                        foodAllergy: provider.foodAllergyController.text,
                        intolerance: provider.intoleranceController.text,
                        cravings: provider.cravingsController.text,
                        dislikeFood: provider.dislikeFoodController.text,
                        glasses_per_day: provider.glassesOfWater,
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

}
