import 'package:flutter/material.dart';
import 'package:flutter_sizer/flutter_sizer.dart';
import 'package:provider/provider.dart';

import '../../../controllers/providers/eval_provider.dart';
import '../../../model/evaluation_from_models/evaluation_model_format2.dart';
import '../../../utils/app_config.dart';
import '../../../utils/common_utils.dart';
import '../../../utils/responsive_helper.dart';
import '../../../widgets/button_widget.dart';
import '../../../widgets/constants.dart';
import '../../../widgets/text_field_widgets/custom_date_text_field.dart';
import '../../../widgets/text_field_widgets/text_field_title.dart';
import '../widgets/common_selection_widget.dart';
import '../widgets/responsive_row.dart';
import '../widgets/section_card.dart';

class EvalForm2 extends StatefulWidget {
  final VoidCallback? onSuccess;

  const EvalForm2({Key? key, this.onSuccess}) : super(key: key);

  @override
  State<EvalForm2> createState() => _EvalForm2State();
}

class _EvalForm2State extends State<EvalForm2> {
  final scrollController = ScrollController();

  final formKey1 = GlobalKey<FormState>();
  final formKey2 = GlobalKey<FormState>();
  final formKey3 = GlobalKey<FormState>();
  final formKey4 = GlobalKey<FormState>();
  final formKey5 = GlobalKey<FormState>();
  final formKey5Extra = GlobalKey<FormState>();
  final formKey6 = GlobalKey<FormState>();
  final formKey6Extra = GlobalKey<FormState>();

  // DIET QUESTIONS KEY
  final customizeMealPlanKey = GlobalKey();
  final morningKey = GlobalKey();
  final breakfastKey = GlobalKey();
  final snackKey = GlobalKey();
  final lunchKey = GlobalKey();
  final eveningKey = GlobalKey();
  final dinnerKey = GlobalKey();
  final postDinnerKey = GlobalKey();

  // FOOD HABITS
  final digestionKey = GlobalKey();
  final specialDietKey = GlobalKey();
  final allergyKey = GlobalKey();
  final intoleranceKey = GlobalKey();
  final foodCravingsKey = GlobalKey();
  final disLikeKey = GlobalKey();
  final glassesOfWaterKey = GlobalKey();

  // HABITS
  final habitsKey = GlobalKey();

  // BOWEL TYPE
  final mealPreferenceKey = GlobalKey();
  final hungerPatternKey = GlobalKey();
  final bowelPatternKey = GlobalKey();

  // FEMALE SEXUAL HISTORY
  final femaleSexuallyActiveKey = GlobalKey();
  final femaleSexualDriveKey = GlobalKey();
  final painKey = GlobalKey();
  final burningKey = GlobalKey();
  final abdominalKey = GlobalKey();
  final lethargyKey = GlobalKey();
  final postCoitusKey = GlobalKey();

  // MALE SEXUAL HISTORY HABITS
  final maleSexuallyActiveKey = GlobalKey();
  final maleSexualDriveKey = GlobalKey();
  final libidoKey = GlobalKey();
  final ejaculationKey = GlobalKey();
  final painOrBurningKey = GlobalKey();
  final weightGainKey = GlobalKey();
  final stressKey = GlobalKey();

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
              buildHealthDetails(context, provider, responsive),
              buildFoodHabitsDetails(context, provider, responsive),
              buildLifeStyleDetails(context, provider, responsive),
              buildBowelDetails(context, provider, responsive),
              if (provider.isMale) ...[
                buildMaleSexualHistory(context, provider, responsive),
              ] else ...[
                buildFemaleSexualHistory(context, provider, responsive),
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

                        EvaluationModelFormat2 eval1 = createFormMap(provider);

                        Map finalMap = {};
                        finalMap.addAll(eval1.toMap().cast());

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

  buildHealthDetails(BuildContext context, EvalProvider provider,
      ResponsiveHelper responsive) {
    return Form(
      key: formKey4,
      child: AnimatedSectionCard(
        icon: Icons.person_outline,
        title: "DIET",
        delay: 200,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            LabelWidget(
              key: customizeMealPlanKey,
              text:
                  "To Customize Your Meal Plans & Make It As Simple & Easy For You To Follow As Possible",
              isRequired: true,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  CommonSelectionWidgets.selectionLayout(
                    wrap: true,
                    spacing: 20,
                    runSpacing: 8,
                    children: provider.customizedMeal
                        .map(
                          (item) => CommonSelectionWidgets.buildRadioOption(
                            title: item,
                            value: item,
                            groupValue: provider.customizedMealPlanSelected,
                            activeColor: kPrimaryColor,
                            selectedTextColor: kTextColor,
                            unSelectedTextColor: gHintTextColor,
                            selectedFontFamily: kFontMedium,
                            unSelectedFontFamily: kFontBook,
                            selectedFontSize: fontSize12,
                            unSelectedFontSize: fontSize10,
                            onChanged: (v) {
                              provider.customizedMealPlanSelected = v!;
                              provider.notifyListeners();
                            },
                          ),
                        )
                        .toList(),
                  ),
                  if (provider.customizedMealPlanSelected
                      .contains("Others")) ...[
                    SizedBox(height: 1.h),
                    CustomTextField(
                      controller: provider.customizedMealPlanOther,
                      hintText: "Your answer",
                      prefixIcon: Icons.edit_note_outlined,
                      contentPaddingHeight: 2.5,
                      radius: 12,
                      borderType: TextFieldBorderType.full,
                      fillColor: gBgColor,
                      borderClr: gBgColor,
                      validator: (v) => v == null || v.trim().length < 2
                          ? 'Please mention Other details'
                          : null,
                    ),
                  ],
                ],
              ),
            ),
            SizedBox(height: 2.h),

            /// -------- ADDRESS --------
            ResponsiveRow(
              children: [
                LabelWidget(
                  key: morningKey,
                  text:
                      "What Do You Usually Have As Your Morning Beverage/Snack",
                  isRequired: true,
                  child: CustomTextField(
                    controller: provider.morningBeverageController,
                    prefixIcon: Icons.free_breakfast_outlined,
                    contentPaddingHeight: 2.5,
                    radius: 12,
                    borderType: TextFieldBorderType.full,
                    fillColor: gBgColor,
                    borderClr: gBgColor,
                    validator: ValidationUtils().houseValidator,
                  ),
                ),
                LabelWidget(
                  key: breakfastKey,
                  text: "What Do You Usually Have For Breakfast",
                  isRequired: true,
                  child: CustomTextField(
                    controller: provider.breakfastController,
                    prefixIcon: Icons.breakfast_dining_outlined,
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

            /// -------- ADDRESS --------
            ResponsiveRow(
              children: [
                LabelWidget(
                  key: snackKey,
                  text: "What Do You Usually Have For Mid-Day Snack/Beverage",
                  isRequired: true,
                  child: CustomTextField(
                    controller: provider.midDayBeverageController,
                    prefixIcon: Icons.local_cafe_outlined,
                    contentPaddingHeight: 2.5,
                    radius: 12,
                    borderType: TextFieldBorderType.full,
                    fillColor: gBgColor,
                    borderClr: gBgColor,
                    validator: ValidationUtils().houseValidator,
                  ),
                ),
                LabelWidget(
                  key: lunchKey,
                  text: "What Do You Usually Have For Lunch",
                  isRequired: true,
                  child: CustomTextField(
                    controller: provider.lunchController,
                    prefixIcon: Icons.lunch_dining_outlined,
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

            /// -------- ADDRESS --------
            ResponsiveRow(
              children: [
                LabelWidget(
                  key: eveningKey,
                  text: "What Do You Usually Have For Evening Snack/Beverage",
                  isRequired: true,
                  child: CustomTextField(
                    controller: provider.eveningBeverageController,
                    prefixIcon: Icons.emoji_food_beverage_outlined,
                    contentPaddingHeight: 2.5,
                    radius: 12,
                    borderType: TextFieldBorderType.full,
                    fillColor: gBgColor,
                    borderClr: gBgColor,
                    validator: ValidationUtils().houseValidator,
                  ),
                ),
                LabelWidget(
                  key: dinnerKey,
                  text: "What Do You Usually Have For Dinner",
                  isRequired: true,
                  child: CustomTextField(
                    controller: provider.dinnerController,
                    prefixIcon: Icons.dinner_dining_outlined,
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

            /// -------- ADDRESS --------
            LabelWidget(
              key: postDinnerKey,
              text: "What Do You Usually Have Post Dinner/Beverage",
              isRequired: true,
              child: CustomTextField(
                controller: provider.postDinnerController,
                prefixIcon: Icons.nightlife_outlined,
                contentPaddingHeight: 2.5,
                radius: 12,
                borderType: TextFieldBorderType.full,
                fillColor: gBgColor,
                borderClr: gBgColor,
                validator: ValidationUtils().houseValidator,
              ),
            ),
          ],
        ),
      ),
    );
  }

  buildFoodHabitsDetails(BuildContext context, EvalProvider provider,
      ResponsiveHelper responsive) {
    return Form(
      key: formKey1,
      child: AnimatedSectionCard(
        icon: Icons.person_outline,
        title: "Food Habits",
        delay: 200,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            /// -------- ADDRESS --------
            ResponsiveRow(
              children: [
                LabelWidget(
                  key: digestionKey,
                  text:
                      "Do Certain Food Affect Your Digestion? If So, Please Provide Details.",
                  isRequired: true,
                  child: CustomTextField(
                    controller: provider.digestionController,
                    prefixIcon: Icons.restaurant_menu_outlined,
                    contentPaddingHeight: 2.5,
                    radius: 12,
                    borderType: TextFieldBorderType.full,
                    fillColor: gBgColor,
                    borderClr: gBgColor,
                    validator: ValidationUtils().houseValidator,
                  ),
                ),
                LabelWidget(
                  key: specialDietKey,
                  text:
                      "Do You Follow Any Special Diet(Keto,Etc)? If So, Please Provide Details.",
                  isRequired: true,
                  child: CustomTextField(
                    controller: provider.specialDietController,
                    prefixIcon: Icons.monitor_weight_outlined,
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

            /// -------- ADDRESS --------
            ResponsiveRow(
              children: [
                LabelWidget(
                  key: allergyKey,
                  text:
                      "Do You Have Any Known Food Allergy? If So, Please Provide Details.",
                  isRequired: true,
                  child: CustomTextField(
                    controller: provider.foodAllergyController,
                    prefixIcon: Icons.no_food_outlined,
                    contentPaddingHeight: 2.5,
                    radius: 12,
                    borderType: TextFieldBorderType.full,
                    fillColor: gBgColor,
                    borderClr: gBgColor,
                    validator: ValidationUtils().houseValidator,
                  ),
                ),
                LabelWidget(
                  key: intoleranceKey,
                  text:
                      "Do You Have Any Known Intolerance? If So, Please Provide Details.",
                  isRequired: true,
                  child: CustomTextField(
                    controller: provider.intoleranceController,
                    prefixIcon: Icons.warning_amber_outlined,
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

            /// -------- ADDRESS --------
            ResponsiveRow(
              children: [
                LabelWidget(
                  key: foodCravingsKey,
                  text:
                      "Do You Have Any Severe Food Cravings? If So, Please Provide Details.",
                  isRequired: true,
                  child: CustomTextField(
                    controller: provider.cravingsController,
                    prefixIcon: Icons.fastfood_outlined,
                    contentPaddingHeight: 2.5,
                    radius: 12,
                    borderType: TextFieldBorderType.full,
                    fillColor: gBgColor,
                    borderClr: gBgColor,
                    validator: ValidationUtils().houseValidator,
                  ),
                ),
                LabelWidget(
                  key: disLikeKey,
                  text: "Do You Dislike Any Food? Please Mention All Of Them",
                  isRequired: true,
                  child: CustomTextField(
                    controller: provider.dislikeFoodController,
                    prefixIcon: Icons.thumb_down_alt_outlined,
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
            LabelWidget(
              key: glassesOfWaterKey,
              text: "How Many Glasses Of Water Do You Drink A Day?",
              isRequired: true,
              child: CommonSelectionWidgets.selectionLayout(
                wrap: true,
                spacing: 20,
                runSpacing: 8,
                children: provider.glassesOfWaterList
                    .map(
                      (item) => CommonSelectionWidgets.buildRadioOption(
                        title: item,
                        value: item,
                        groupValue: provider.glassesOfWater,
                        activeColor: kPrimaryColor,
                        selectedTextColor: kTextColor,
                        unSelectedTextColor: gHintTextColor,
                        selectedFontFamily: kFontMedium,
                        unSelectedFontFamily: kFontBook,
                        selectedFontSize: fontSize12,
                        unSelectedFontSize: fontSize10,
                        onChanged: (v) {
                          provider.glassesOfWater = v!;
                          provider.notifyListeners();
                        },
                      ),
                    )
                    .toList(),
              ),
            ),
          ],
        ),
      ),
    );
  }

  buildLifeStyleDetails(BuildContext context, EvalProvider provider,
      ResponsiveHelper responsive) {
    return Form(
      key: formKey2,
      child: AnimatedSectionCard(
        icon: Icons.person_outline,
        title: "Habits Or Addiction",
        delay: 200,
        child: LabelWidget(
          key: habitsKey,
          text: "Please check all that apply to you.",
          isRequired: true,
          child: Consumer<EvalProvider>(
            builder: (_, p, __) => Column(
              children: [
                ...p.habitCheckBox.map(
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
                      p.handleCheckBoxChange('habit', e, v);
                    },
                  ),
                ),
                if (p.selectedHabitCheckBoxList
                    .any((e) => e.toLowerCase().contains("other"))) ...[
                  SizedBox(height: 1.h),
                  CustomTextField(
                    controller: p.checkbox1OtherController,
                    hintText: "Your answer",
                    prefixIcon: Icons.edit_note_outlined,
                    validator: (v) => v == null || v.trim().length < 2
                        ? 'Please mention Other details'
                        : null,
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }

  buildBowelDetails(BuildContext context, EvalProvider provider,
      ResponsiveHelper responsive) {
    return Form(
      key: formKey3,
      child: AnimatedSectionCard(
        icon: Icons.person_outline,
        title: "Bowel Type",
        delay: 200,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            LabelWidget(
              key: mealPreferenceKey,
              text: "What is your after meal preference?",
              isRequired: true,
              child: Consumer<EvalProvider>(
                builder: (_, p, __) => Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    CommonSelectionWidgets.selectionLayout(
                      wrap: true,
                      spacing: 20,
                      runSpacing: 8,
                      children: p.mealPreferenceList
                          .map(
                            (item) => CommonSelectionWidgets.buildRadioOption(
                              title: item,
                              value: item,
                              groupValue: p.mealPreferenceSelected,
                              activeColor: kPrimaryColor,
                              selectedTextColor: kTextColor,
                              unSelectedTextColor: gHintTextColor,
                              selectedFontFamily: kFontMedium,
                              unSelectedFontFamily: kFontBook,
                              selectedFontSize: fontSize12,
                              unSelectedFontSize: fontSize10,
                              onChanged: (v) {
                                p.mealPreferenceSelected = v!;
                                p.notifyListeners();
                              },
                            ),
                          )
                          .toList(),
                    ),
                    if (p.mealPreferenceSelected == "Other") ...[
                      SizedBox(height: 1.h),
                      CustomTextField(
                        controller: p.mealPreferenceController,
                        hintText: "Your answer",
                        prefixIcon: Icons.restaurant_outlined,
                        contentPaddingHeight: 2.5,
                        radius: 12,
                        borderType: TextFieldBorderType.full,
                        fillColor: gBgColor,
                        borderClr: gBgColor,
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
            LabelWidget(
              key: hungerPatternKey,
              text: "Hunger Pattern",
              isRequired: true,
              child: Consumer<EvalProvider>(
                builder: (_, p, __) => Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    CommonSelectionWidgets.selectionLayout(
                      wrap: true,
                      spacing: 20,
                      runSpacing: 8,
                      children: p.hungerPatternList
                          .map(
                            (item) => CommonSelectionWidgets.buildRadioOption(
                              title: item,
                              value: item,
                              groupValue: p.hungerPatternSelected,
                              activeColor: kPrimaryColor,
                              selectedTextColor: kTextColor,
                              unSelectedTextColor: gHintTextColor,
                              selectedFontFamily: kFontMedium,
                              unSelectedFontFamily: kFontBook,
                              selectedFontSize: fontSize12,
                              unSelectedFontSize: fontSize10,
                              onChanged: (v) {
                                p.hungerPatternSelected = v!;
                                p.notifyListeners();
                              },
                            ),
                          )
                          .toList(),
                    ),
                    if (p.hungerPatternSelected == "Other") ...[
                      SizedBox(height: 1.h),
                      CustomTextField(
                        controller: p.hungerPatternController,
                        hintText: "Your answer",
                        prefixIcon: Icons.local_fire_department_outlined,
                        contentPaddingHeight: 2.5,
                        radius: 12,
                        borderType: TextFieldBorderType.full,
                        fillColor: gBgColor,
                        borderClr: gBgColor,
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
            LabelWidget(
              key: bowelPatternKey,
              text: "Bowel Pattern",
              isRequired: true,
              child: Consumer<EvalProvider>(
                builder: (_, p, __) => Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    CommonSelectionWidgets.selectionLayout(
                      wrap: true,
                      spacing: 20,
                      runSpacing: 8,
                      children: p.bowelPatternList
                          .map(
                            (item) => CommonSelectionWidgets.buildRadioOption(
                              title: item,
                              value: item,
                              groupValue: p.bowelPatternSelected,
                              activeColor: kPrimaryColor,
                              selectedTextColor: kTextColor,
                              unSelectedTextColor: gHintTextColor,
                              selectedFontFamily: kFontMedium,
                              unSelectedFontFamily: kFontBook,
                              selectedFontSize: fontSize12,
                              unSelectedFontSize: fontSize10,
                              onChanged: (v) {
                                p.bowelPatternSelected = v!;
                                p.notifyListeners();
                              },
                            ),
                          )
                          .toList(),
                    ),
                    if (p.bowelPatternSelected == "Other") ...[
                      SizedBox(height: 1.h),
                      CustomTextField(
                        controller: p.bowelPatternController,
                        hintText: "Your answer",
                        prefixIcon: Icons.health_and_safety_outlined,
                        contentPaddingHeight: 2.5,
                        radius: 12,
                        borderType: TextFieldBorderType.full,
                        fillColor: gBgColor,
                        borderClr: gBgColor,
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
          ],
        ),
      ),
    );
  }

  buildFemaleSexualHistory(BuildContext context, EvalProvider provider,
      ResponsiveHelper responsive) {
    return Form(
      key: formKey5,
      child: AnimatedSectionCard(
        icon: Icons.person_outline,
        title: "Female Sexual History",
        delay: 200,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            LabelWidget(
              key: femaleSexuallyActiveKey,
              text: "Are you currently sexually active?",
              isRequired: true,
              child: Consumer<EvalProvider>(
                builder: (_, p, __) => Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    CommonSelectionWidgets.selectionLayout(
                      wrap: true,
                      spacing: 20,
                      runSpacing: 8,
                      children: p.menstrualList
                          .map(
                            (item) => CommonSelectionWidgets.buildRadioOption(
                              title: item,
                              value: item,
                              groupValue: p.selectedFemaleActive,
                              activeColor: kPrimaryColor,
                              selectedTextColor: kTextColor,
                              unSelectedTextColor: gHintTextColor,
                              selectedFontFamily: kFontMedium,
                              unSelectedFontFamily: kFontBook,
                              selectedFontSize: fontSize12,
                              unSelectedFontSize: fontSize10,
                              onChanged: (v) {
                                p.selectedFemaleActive = v!;
                                p.notifyListeners();
                              },
                            ),
                          )
                          .toList(),
                    ),
                    if (p.selectedFemaleActive == "Yes") ...[
                      Form(
                        key: formKey5Extra,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            SizedBox(height: 2.h),
                            ResponsiveRow(
                              children: [
                                LabelWidget(
                                  key: femaleSexualDriveKey,
                                  text: "Sexual drive",
                                  isRequired: true,
                                  child: CommonSelectionWidgets.selectionLayout(
                                    wrap: true,
                                    spacing: 20,
                                    runSpacing: 8,
                                    children: provider.sexualDriveList
                                        .map(
                                          (item) => CommonSelectionWidgets
                                              .buildRadioOption(
                                            title: item,
                                            value: item,
                                            groupValue:
                                                provider.selectedFemaleDrive,
                                            activeColor: kPrimaryColor,
                                            selectedTextColor: kTextColor,
                                            unSelectedTextColor: gHintTextColor,
                                            selectedFontFamily: kFontMedium,
                                            unSelectedFontFamily: kFontBook,
                                            selectedFontSize: fontSize12,
                                            unSelectedFontSize: fontSize10,
                                            onChanged: (v) {
                                              provider.selectedFemaleDrive = v!;
                                              provider.notifyListeners();
                                            },
                                          ),
                                        )
                                        .toList(),
                                  ),
                                ),
                                LabelWidget(
                                  key: painKey,
                                  text:
                                      "Any pain before, during or after coitus(Intercourse)?",
                                  isRequired: true,
                                  child: CustomTextField(
                                    controller: provider.painCoitusController,
                                    prefixIcon: Icons.favorite_border_outlined,
                                    contentPaddingHeight: 2.5,
                                    radius: 12,
                                    borderType: TextFieldBorderType.full,
                                    fillColor: gBgColor,
                                    borderClr: gBgColor,
                                    validator:
                                        ValidationUtils().addressValidator,
                                  ),
                                ),
                              ],
                            ),
                            SizedBox(height: 2.h),
                            ResponsiveRow(
                              children: [
                                LabelWidget(
                                  key: burningKey,
                                  text:
                                      "Any burning sensation post coitus(Intercourse)?",
                                  isRequired: true,
                                  child: CustomTextField(
                                    controller: provider.coitusBurningSensation,
                                    prefixIcon: Icons.whatshot_outlined,
                                    contentPaddingHeight: 2.5,
                                    radius: 12,
                                    borderType: TextFieldBorderType.full,
                                    fillColor: gBgColor,
                                    borderClr: gBgColor,
                                    validator:
                                        ValidationUtils().addressValidator,
                                  ),
                                ),
                                LabelWidget(
                                  key: abdominalKey,
                                  text:
                                      "Abdominal pain, bloating or gas after coitus(Intercourse)?",
                                  isRequired: true,
                                  child: CustomTextField(
                                    controller: provider.coitusPainController,
                                    prefixIcon: Icons.air_outlined,
                                    contentPaddingHeight: 2.5,
                                    radius: 12,
                                    borderType: TextFieldBorderType.full,
                                    fillColor: gBgColor,
                                    borderClr: gBgColor,
                                    validator:
                                        ValidationUtils().addressValidator,
                                  ),
                                ),
                              ],
                            ),
                            SizedBox(height: 2.h),
                            ResponsiveRow(
                              children: [
                                LabelWidget(
                                  key: lethargyKey,
                                  text:
                                      "Lethargy or dullness after coitus(Intercourse)?",
                                  isRequired: true,
                                  child: CustomTextField(
                                    controller: provider.coitusLethargyDullness,
                                    prefixIcon: Icons.bedtime_outlined,
                                    contentPaddingHeight: 2.5,
                                    radius: 12,
                                    borderType: TextFieldBorderType.full,
                                    fillColor: gBgColor,
                                    borderClr: gBgColor,
                                    validator:
                                        ValidationUtils().addressValidator,
                                  ),
                                ),
                                LabelWidget(
                                  key: postCoitusKey,
                                  text:
                                      "Do you develop frequent infections post coitus(Intercourse)?",
                                  isRequired: true,
                                  child: CustomTextField(
                                    controller:
                                        provider.coitusFrequentInfections,
                                    prefixIcon: Icons.coronavirus_outlined,
                                    contentPaddingHeight: 2.5,
                                    radius: 12,
                                    borderType: TextFieldBorderType.full,
                                    fillColor: gBgColor,
                                    borderClr: gBgColor,
                                    validator:
                                        ValidationUtils().addressValidator,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  buildMaleSexualHistory(BuildContext context, EvalProvider provider,
      ResponsiveHelper responsive) {
    return Form(
      key: formKey6,
      child: AnimatedSectionCard(
        icon: Icons.person_outline,
        title: "Male Sexual History",
        delay: 200,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            LabelWidget(
              key: maleSexuallyActiveKey,
              text: "Are you currently sexually active?",
              isRequired: true,
              child: Consumer<EvalProvider>(
                builder: (_, p, __) => Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    CommonSelectionWidgets.selectionLayout(
                      wrap: true,
                      spacing: 20,
                      runSpacing: 8,
                      children: p.menstrualList
                          .map(
                            (item) => CommonSelectionWidgets.buildRadioOption(
                              title: item,
                              value: item,
                              groupValue: p.selectedMaleActive,
                              activeColor: kPrimaryColor,
                              selectedTextColor: kTextColor,
                              unSelectedTextColor: gHintTextColor,
                              selectedFontFamily: kFontMedium,
                              unSelectedFontFamily: kFontBook,
                              selectedFontSize: fontSize12,
                              unSelectedFontSize: fontSize10,
                              onChanged: (v) {
                                p.selectedMaleActive = v!;
                                p.notifyListeners();
                              },
                            ),
                          )
                          .toList(),
                    ),
                    if (p.selectedMaleActive == "Yes") ...[
                      Form(
                        key: formKey6Extra,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            SizedBox(height: 2.h),
                            ResponsiveRow(
                              children: [
                                LabelWidget(
                                  key: maleSexualDriveKey,
                                  text: "Sexual drive",
                                  isRequired: true,
                                  child: CommonSelectionWidgets.selectionLayout(
                                    wrap: true,
                                    spacing: 20,
                                    runSpacing: 8,
                                    children: provider.sexualDriveList
                                        .map(
                                          (item) => CommonSelectionWidgets
                                              .buildRadioOption(
                                            title: item,
                                            value: item,
                                            groupValue:
                                                provider.selectedMaleDrive,
                                            activeColor: kPrimaryColor,
                                            selectedTextColor: kTextColor,
                                            unSelectedTextColor: gHintTextColor,
                                            selectedFontFamily: kFontMedium,
                                            unSelectedFontFamily: kFontBook,
                                            selectedFontSize: fontSize12,
                                            unSelectedFontSize: fontSize10,
                                            onChanged: (v) {
                                              provider.selectedMaleDrive = v!;
                                              provider.notifyListeners();
                                            },
                                          ),
                                        )
                                        .toList(),
                                  ),
                                ),
                                LabelWidget(
                                  key: libidoKey,
                                  text: "Libido erection Quality",
                                  isRequired: true,
                                  child: CommonSelectionWidgets.selectionLayout(
                                    wrap: true,
                                    spacing: 20,
                                    runSpacing: 8,
                                    children: provider.libidoList
                                        .map(
                                          (item) => CommonSelectionWidgets
                                              .buildRadioOption(
                                            title: item,
                                            value: item,
                                            groupValue: provider.selectedLibido,
                                            activeColor: kPrimaryColor,
                                            selectedTextColor: kTextColor,
                                            unSelectedTextColor: gHintTextColor,
                                            selectedFontFamily: kFontMedium,
                                            unSelectedFontFamily: kFontBook,
                                            selectedFontSize: fontSize12,
                                            unSelectedFontSize: fontSize10,
                                            onChanged: (v) {
                                              provider.selectedLibido = v!;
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
                            ResponsiveRow(
                              children: [
                                LabelWidget(
                                  key: ejaculationKey,
                                  text: "Premature/Delayed ejaculation:",
                                  isRequired: true,
                                  child: CommonSelectionWidgets.selectionLayout(
                                    wrap: true,
                                    spacing: 20,
                                    runSpacing: 8,
                                    children: provider.menstrualList
                                        .map(
                                          (item) => CommonSelectionWidgets
                                              .buildRadioOption(
                                            title: item,
                                            value: item,
                                            groupValue:
                                                provider.selectedEjaculation,
                                            activeColor: kPrimaryColor,
                                            selectedTextColor: kTextColor,
                                            unSelectedTextColor: gHintTextColor,
                                            selectedFontFamily: kFontMedium,
                                            unSelectedFontFamily: kFontBook,
                                            selectedFontSize: fontSize12,
                                            unSelectedFontSize: fontSize10,
                                            onChanged: (v) {
                                              provider.selectedEjaculation = v!;
                                              provider.notifyListeners();
                                            },
                                          ),
                                        )
                                        .toList(),
                                  ),
                                ),
                                LabelWidget(
                                  key: painOrBurningKey,
                                  text:
                                      "Pain or Burning post Coitus(Intercourse)?",
                                  isRequired: true,
                                  child: CustomTextField(
                                    controller: provider.painBurningPostCoitus,
                                    prefixIcon:
                                        Icons.local_fire_department_outlined,
                                    contentPaddingHeight: 2.5,
                                    radius: 12,
                                    borderType: TextFieldBorderType.full,
                                    fillColor: gBgColor,
                                    borderClr: gBgColor,
                                    validator:
                                        ValidationUtils().addressValidator,
                                  ),
                                ),
                              ],
                            ),
                            SizedBox(height: 2.h),
                            ResponsiveRow(
                              children: [
                                LabelWidget(
                                  key: weightGainKey,
                                  text:
                                      "Weight gain, sluggishness, or excessive sleep associated with low libido?",
                                  isRequired: true,
                                  child: CustomTextField(
                                    controller: provider.libidoController,
                                    prefixIcon: Icons.monitor_weight_outlined,
                                    contentPaddingHeight: 2.5,
                                    radius: 12,
                                    borderType: TextFieldBorderType.full,
                                    fillColor: gBgColor,
                                    borderClr: gBgColor,
                                    validator:
                                        ValidationUtils().addressValidator,
                                  ),
                                ),
                                LabelWidget(
                                  key: stressKey,
                                  text:
                                      "Abdominal or pelvic heaviness after meals or stress?",
                                  isRequired: true,
                                  child: CustomTextField(
                                    controller: provider.stressController,
                                    prefixIcon: Icons.psychology_outlined,
                                    contentPaddingHeight: 2.5,
                                    radius: 12,
                                    borderType: TextFieldBorderType.full,
                                    fillColor: gBgColor,
                                    borderClr: gBgColor,
                                    validator:
                                        ValidationUtils().addressValidator,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  bool validateAllQuestions(EvalProvider provider) {
    /// =========================
    /// DIET
    /// =========================

    if (provider.customizedMealPlanSelected.trim().isEmpty) {
      scrollToWidget(
        customizeMealPlanKey,
      );

      AppConfig().showSnackbar(
        context,
        "Please select Meal Plan",
        isError: true,
      );

      return false;
    }

    if (provider.customizedMealPlanSelected.contains("Others") &&
        provider.customizedMealPlanOther.text.trim().isEmpty) {
      scrollToWidget(
        customizeMealPlanKey,
      );

      AppConfig().showSnackbar(
        context,
        "Please enter Other Meal Plan",
        isError: true,
      );

      return false;
    }

    if (provider.morningBeverageController.text.trim().isEmpty) {
      scrollToWidget(morningKey);

      AppConfig().showSnackbar(
        context,
        "Please enter Morning Beverage",
        isError: true,
      );

      return false;
    }

    if (provider.breakfastController.text.trim().isEmpty) {
      scrollToWidget(
        breakfastKey,
      );

      AppConfig().showSnackbar(
        context,
        "Please enter Breakfast",
        isError: true,
      );

      return false;
    }

    if (provider.midDayBeverageController.text.trim().isEmpty) {
      scrollToWidget(snackKey);

      AppConfig().showSnackbar(
        context,
        "Please enter Mid-Day Snack",
        isError: true,
      );

      return false;
    }

    if (provider.lunchController.text.trim().isEmpty) {
      scrollToWidget(lunchKey);

      AppConfig().showSnackbar(
        context,
        "Please enter Lunch",
        isError: true,
      );

      return false;
    }

    if (provider.eveningBeverageController.text.trim().isEmpty) {
      scrollToWidget(
        eveningKey,
      );

      AppConfig().showSnackbar(
        context,
        "Please enter Evening Beverage",
        isError: true,
      );

      return false;
    }

    if (provider.dinnerController.text.trim().isEmpty) {
      scrollToWidget(dinnerKey);

      AppConfig().showSnackbar(
        context,
        "Please enter Dinner",
        isError: true,
      );

      return false;
    }

    if (provider.postDinnerController.text.trim().isEmpty) {
      scrollToWidget(
        postDinnerKey,
      );

      AppConfig().showSnackbar(
        context,
        "Please enter Post Dinner",
        isError: true,
      );

      return false;
    }

    /// =========================
    /// FOOD HABITS
    /// =========================

    if (provider.digestionController.text.trim().isEmpty) {
      scrollToWidget(
        digestionKey,
      );

      AppConfig().showSnackbar(
        context,
        "Please enter Digestion details",
        isError: true,
      );

      return false;
    }

    if (provider.specialDietController.text.trim().isEmpty) {
      scrollToWidget(
        specialDietKey,
      );

      AppConfig().showSnackbar(
        context,
        "Please enter Special Diet",
        isError: true,
      );

      return false;
    }

    if (provider.foodAllergyController.text.trim().isEmpty) {
      scrollToWidget(
        allergyKey,
      );

      AppConfig().showSnackbar(
        context,
        "Please enter Food Allergy",
        isError: true,
      );

      return false;
    }

    if (provider.intoleranceController.text.trim().isEmpty) {
      scrollToWidget(
        intoleranceKey,
      );

      AppConfig().showSnackbar(
        context,
        "Please enter Intolerance",
        isError: true,
      );

      return false;
    }

    if (provider.cravingsController.text.trim().isEmpty) {
      scrollToWidget(
        foodCravingsKey,
      );

      AppConfig().showSnackbar(
        context,
        "Please enter Food Cravings",
        isError: true,
      );

      return false;
    }

    if (provider.dislikeFoodController.text.trim().isEmpty) {
      scrollToWidget(disLikeKey);

      AppConfig().showSnackbar(
        context,
        "Please enter Disliked Food",
        isError: true,
      );

      return false;
    }

    if (provider.glassesOfWater.trim().isEmpty) {
      scrollToWidget(
        glassesOfWaterKey,
      );

      AppConfig().showSnackbar(
        context,
        "Please select Water Intake",
        isError: true,
      );

      return false;
    }

    /// =========================
    /// HABITS
    /// =========================

    if (provider.selectedHabitCheckBoxList.isEmpty) {
      scrollToWidget(habitsKey);

      AppConfig().showSnackbar(
        context,
        "Please select Habits",
        isError: true,
      );

      return false;
    }

    if (provider.selectedHabitCheckBoxList
            .any((e) => e.toLowerCase().contains("other")) &&
        provider.checkbox1OtherController.text.trim().isEmpty) {
      scrollToWidget(habitsKey);

      AppConfig().showSnackbar(
        context,
        "Please enter Other Habit",
        isError: true,
      );

      return false;
    }

    /// =========================
    /// BOWEL TYPE
    /// =========================

    if (provider.mealPreferenceSelected.trim().isEmpty) {
      scrollToWidget(
        mealPreferenceKey,
      );

      AppConfig().showSnackbar(
        context,
        "Please select Meal Preference",
        isError: true,
      );

      return false;
    }

    if (provider.mealPreferenceSelected == "Other" &&
        provider.mealPreferenceController.text.trim().isEmpty) {
      scrollToWidget(
        mealPreferenceKey,
      );

      AppConfig().showSnackbar(
        context,
        "Please enter Meal Preference",
        isError: true,
      );

      return false;
    }

    if (provider.hungerPatternSelected.trim().isEmpty) {
      scrollToWidget(
        hungerPatternKey,
      );

      AppConfig().showSnackbar(
        context,
        "Please select Hunger Pattern",
        isError: true,
      );

      return false;
    }

    if (provider.hungerPatternSelected == "Other" &&
        provider.hungerPatternController.text.trim().isEmpty) {
      scrollToWidget(
        hungerPatternKey,
      );

      AppConfig().showSnackbar(
        context,
        "Please enter Hunger Pattern",
        isError: true,
      );

      return false;
    }

    if (provider.bowelPatternSelected.trim().isEmpty) {
      scrollToWidget(
        bowelPatternKey,
      );

      AppConfig().showSnackbar(
        context,
        "Please select Bowel Pattern",
        isError: true,
      );

      return false;
    }

    if (provider.bowelPatternSelected == "Other" &&
        provider.bowelPatternController.text.trim().isEmpty) {
      scrollToWidget(
        bowelPatternKey,
      );

      AppConfig().showSnackbar(
        context,
        "Please enter Bowel Pattern",
        isError: true,
      );

      return false;
    }

    /// =========================
    /// FEMALE
    /// =========================

    if (!provider.isMale) {
      if (provider.selectedFemaleActive.trim().isEmpty) {
        scrollToWidget(
          femaleSexuallyActiveKey,
        );

        AppConfig().showSnackbar(
          context,
          "Please select Sexual Activity",
          isError: true,
        );

        return false;
      }

      if (provider.selectedFemaleActive == "Yes") {
        if (provider.selectedFemaleDrive.trim().isEmpty) {
          scrollToWidget(
            femaleSexualDriveKey,
          );

          AppConfig().showSnackbar(
            context,
            "Please select Sexual Drive",
            isError: true,
          );

          return false;
        }

        if (provider.painCoitusController.text.trim().isEmpty) {
          scrollToWidget(painKey);

          AppConfig().showSnackbar(
            context,
            "Please enter Pain details",
            isError: true,
          );

          return false;
        }

        if (provider.coitusBurningSensation.text.trim().isEmpty) {
          scrollToWidget(
            burningKey,
          );

          AppConfig().showSnackbar(
            context,
            "Please enter Burning details",
            isError: true,
          );

          return false;
        }

        if (provider.coitusPainController.text.trim().isEmpty) {
          scrollToWidget(
            abdominalKey,
          );

          AppConfig().showSnackbar(
            context,
            "Please enter Abdominal Pain",
            isError: true,
          );

          return false;
        }

        if (provider.coitusLethargyDullness.text.trim().isEmpty) {
          scrollToWidget(
            lethargyKey,
          );

          AppConfig().showSnackbar(
            context,
            "Please enter Lethargy",
            isError: true,
          );

          return false;
        }

        if (provider.coitusFrequentInfections.text.trim().isEmpty) {
          scrollToWidget(
            postCoitusKey,
          );

          AppConfig().showSnackbar(
            context,
            "Please enter Infection details",
            isError: true,
          );

          return false;
        }
      }
    }

    /// =========================
    /// MALE
    /// =========================

    else {
      if (provider.selectedMaleActive.trim().isEmpty) {
        scrollToWidget(
          maleSexuallyActiveKey,
        );

        AppConfig().showSnackbar(
          context,
          "Please select Sexual Activity",
          isError: true,
        );

        return false;
      }

      if (provider.selectedMaleActive == "Yes") {
        if (provider.selectedMaleDrive.trim().isEmpty) {
          scrollToWidget(
            maleSexualDriveKey,
          );

          AppConfig().showSnackbar(
            context,
            "Please select Sexual Drive",
            isError: true,
          );

          return false;
        }

        if (provider.selectedLibido.trim().isEmpty) {
          scrollToWidget(libidoKey);

          AppConfig().showSnackbar(
            context,
            "Please select Libido",
            isError: true,
          );

          return false;
        }

        if (provider.selectedEjaculation.trim().isEmpty) {
          scrollToWidget(
            ejaculationKey,
          );

          AppConfig().showSnackbar(
            context,
            "Please select Ejaculation",
            isError: true,
          );

          return false;
        }

        if (provider.painBurningPostCoitus.text.trim().isEmpty) {
          scrollToWidget(
            painOrBurningKey,
          );

          AppConfig().showSnackbar(
            context,
            "Please enter Pain/Burning details",
            isError: true,
          );

          return false;
        }

        if (provider.libidoController.text.trim().isEmpty) {
          scrollToWidget(
            weightGainKey,
          );

          AppConfig().showSnackbar(
            context,
            "Please enter Weight Gain details",
            isError: true,
          );

          return false;
        }

        if (provider.stressController.text.trim().isEmpty) {
          scrollToWidget(stressKey);

          AppConfig().showSnackbar(
            context,
            "Please enter Stress details",
            isError: true,
          );

          return false;
        }
      }
    }

    return true;
  }

  createFormMap(EvalProvider provider) {
    return EvaluationModelFormat2(
      vegNonVegVegan: provider.customizedMealPlanSelected,
      vegNonVegVeganOther: provider.customizedMealPlanOther.text,
      earlyMorning: provider.morningBeverageController.text,
      breakfast: provider.breakfastController.text,
      midDay: provider.midDayBeverageController.text,
      lunch: provider.lunchController.text,
      evening: provider.eveningBeverageController.text,
      dinner: provider.dinnerController.text,
      postDinner: provider.postDinnerController.text,
      digesion: provider.digestionController.text,
      diet: provider.specialDietController.text,
      foodAllergy: provider.foodAllergyController.text,
      intolerance: provider.intoleranceController.text,
      cravings: provider.cravingsController.text,
      dislikeFood: provider.dislikeFoodController.text,
      glasses_per_day: provider.glassesOfWater,
      habits: provider.selectedHabitCheckBoxList.join(','),
      habits_other:
          provider.habitOtherSelected ? provider.habitOtherController.text : '',
      mealPreference: provider.mealPreferenceSelected,
      mealPreferenceOther: provider.mealPreferenceController.text,
      hunger: provider.hungerPatternSelected,
      hungerOther: provider.hungerPatternController.text,
      bowelPattern: provider.bowelPatternSelected,
      bowelPatterOther: provider.bowelPatternController.text,
      sexuallyActive: provider.isMale
          ? provider.selectedMaleActive.toString()
          : provider.selectedFemaleActive.toString(),
      sexualDrive: provider.isMale
          ? provider.selectedMaleDrive.toString()
          : provider.selectedFemaleDrive.toString(),
      afterCoitus: provider.painCoitusController.text.toString(),
      beforeCoitus: provider.coitusPainController.text.toString(),
      postCoitus: provider.coitusBurningSensation.text.toString(),
      lethargy: provider.coitusLethargyDullness.text.toString(),
      develop: provider.coitusFrequentInfections.text.toString(),
      libido: provider.selectedLibido.toString(),
      ejaculation: provider.selectedEjaculation.toString(),
      painCoitus: provider.painBurningPostCoitus.text.toString(),
      lowLibido: provider.libidoController.text.toString(),
      stress: provider.stressController.text.toString(),
      part: "2",
    );
  }
}
