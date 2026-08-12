import 'package:flutter/material.dart';
import 'package:flutter_sizer/flutter_sizer.dart';
import 'package:provider/provider.dart';

import '../../../model/evaluation_from_models/eval_page3_format.dart';
import '../../../providers/evaluation_provider.dart';
import '../../../utils/app_config.dart';
import '../../../widgets/button_widget.dart';
import '../../../widgets/constants.dart';
import '../../../widgets/text_fields/custom_date_text_field.dart';
import '../../../widgets/widgets.dart';
import '../widgets/label_text_field.dart';
import '../widgets/page_heading.dart';

class Form3Page extends StatefulWidget {
  final PageController controller;

  const Form3Page({
    Key? key, required this.controller,
  }) : super(key: key);

  @override
  State<Form3Page> createState() => _Form3PageState();
}

class _Form3PageState extends State<Form3Page> {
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
      Widget buildRadioOption(String label) => GestureDetector(
        onTap: () => setState(() => provider.customizedMealPlanSelected = label),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Radio(
              value: label,
              activeColor: kPrimaryColor,
              groupValue: provider.customizedMealPlanSelected,
              onChanged: (value) {
                if (value != null) {
                  setState(() => provider.customizedMealPlanSelected = value as String);
                }
              },

            ),
            Text(
              label,
              style: buildTextStyle(
                color: provider.customizedMealPlanSelected == label
                    ? kTextColor
                    : gHintTextColor,
                fontFamily: provider.customizedMealPlanSelected == label
                    ? kFontMedium
                    : kFontBook,
              ),
            ),
          ],
        ),
      );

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

      return SingleChildScrollView(
        controller: scrollController,
        child: Form(
          key: formKey1,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const PageHeading(heading: "Diet"),
              const LabelTextField(
                name:
                'To Customize Your Meal Plans & Make It As Simple & Easy For You To Follow As Possible',
                isStart: true,
              ),

              /// Meal Plan Options
              Wrap(
                children: customizedMealCheckBox.map(buildRadioOption).toList(),
              ),

              /// Show "Other" text field conditionally
              if (provider.customizedMealPlanSelected ==
                  customizedMealCheckBox.last)
                CustomTextField(
                  controller: provider.customizedMealPlanOther,
                  hintText: "Your answer",
                  borderType: TextFieldBorderType.underline,
                  prefixIcon: Icons.edit_note,
                  validator: (value) {
                    if (value!.isEmpty) {
                      return 'Please enter your customized meal plan';
                    }
                    return null;
                  },
                ),

              /// Input Fields
              buildField(
                label: 'What Do You Usually Have As Your Morning Beverage/Snack',
                controller: provider.morningBeverageController,
                icon: Icons.local_cafe_outlined,
              ),
              buildField(
                label: 'What Do You Usually Have For Breakfast',
                controller: provider.breakfastController,
                icon: Icons.breakfast_dining_outlined,
              ),
              buildField(
                label: 'What Do You Usually Have For Mid-Day Snack/Beverage',
                controller: provider.midDayBeverageController,
                icon: Icons.fastfood_outlined,
              ),
              buildField(
                label: 'What Do You Usually Have For Lunch',
                controller: provider.lunchController,
                icon: Icons.lunch_dining_outlined,
              ),
              buildField(
                label: 'What Do You Usually Have For Evening Snack/Beverage',
                controller: provider.eveningBeverageController,
                icon: Icons.cookie_outlined,
              ),
              buildField(
                label: 'What Do You Usually Have For Dinner',
                controller: provider.dinnerController,
                icon: Icons.dinner_dining_outlined,
              ),
              buildField(
                label: 'What Do You Usually Have Post Dinner/Beverage',
                controller: provider.postDinnerController,
                icon: Icons.nightlife_outlined,
              ),

              SizedBox(height: 5.h),
              Center(
                child: ButtonWidget(
                  onPressed: () async {
                    if (validateAndScroll()) {
                      EvalPage3Format eval1 = EvalPage3Format(
                        vegNonVegVegan: provider.customizedMealPlanSelected,
                        vegNonVegVeganOther: provider.customizedMealPlanOther.text,
                        earlyMorning: provider.morningBeverageController.text,
                        breakfast: provider.breakfastController.text,
                        midDay: provider.midDayBeverageController.text,
                        lunch: provider.lunchController.text,
                        evening: provider.eveningBeverageController.text,
                        dinner: provider.dinnerController.text,
                        postDinner: provider.postDinnerController.text,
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
