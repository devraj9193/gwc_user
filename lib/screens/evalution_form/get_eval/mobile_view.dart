import 'package:flutter/material.dart';
import 'package:flutter_sizer/flutter_sizer.dart';
import 'package:intl/intl.dart';

import 'package:gwc_customer_web/screens/evalution_form/get_eval/widgets/detail_item.dart';
import 'package:gwc_customer_web/screens/evalution_form/get_eval/widgets/details_section.dart';

import '../../../model/evaluation_from_models/get_evaluation_model/child_get_evaluation_data_model.dart';
import '../../../utils/app_config.dart';
import '../../../widgets/constants.dart';
import 'get_eval_Screen.dart';

class MobileView extends StatefulWidget {
  final ChildGetEvaluationDataModel? model;
  const MobileView({
    Key? key,
    required this.model,
  }) : super(key: key);

  @override
  State<MobileView> createState() => _MobileViewState();
}

class _MobileViewState extends State<MobileView> {
  final _pref = AppConfig().preferences;
  String userGender = "";

  @override
  void initState() {
    super.initState();
    setState(() {
      userGender = _pref?.getString(AppConfig.User_gender) ?? "";
      debugPrint("User Gender : $userGender");
    });
  }

  @override
  Widget build(BuildContext context) {
    List<Tab> tabs = [
      const Tab(text: "Personal"),
      const Tab(text: "Health"),
      const Tab(text: "Diet"),
      const Tab(text: "Food Habits"),
      const Tab(text: "Lifestyle"),
      const Tab(text: "Bowel"),
      const Tab(text: 'Sexual History'),
    ];

    List<Widget> tabViews = [
      SingleChildScrollView(child: buildPersonalDetails(widget.model)),
      SingleChildScrollView(child: buildHealthDetails(widget.model)),
      SingleChildScrollView(child: buildDietDetails(widget.model)),
      SingleChildScrollView(child: buildFoodHabitsDetails(widget.model)),
      SingleChildScrollView(child: buildLifeStyleDetails(widget.model)),
      SingleChildScrollView(child: buildBowelDetails(widget.model)),
      SingleChildScrollView(child: buildSexualHistoryDetails(widget.model)),
    ];

    return DefaultTabController(
      length: tabs.length,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          TabBar(
            labelColor: eUser().userFieldLabelColor,
            unselectedLabelColor: eUser().userTextFieldColor,
            // padding:  EdgeInsets.symmetric(horizontal: 3.w),
            isScrollable: true,
            indicatorColor: gsecondaryColor,
            labelStyle: TextStyle(
                fontFamily: kFontMedium, color: gPrimaryColor, fontSize: 15.dp),
            unselectedLabelStyle: TextStyle(
                fontFamily: kFontBook, color: gHintTextColor, fontSize: 12.dp),
            tabAlignment: TabAlignment.start,
            tabs: tabs,
          ),
          Expanded(
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: 3.w, vertical: 2.h),
              child: TabBarView(children: tabViews),
            ),
          ),
          SizedBox(height: 1.h),
        ],
      ),
    );
  }

  buildPersonalDetails(ChildGetEvaluationDataModel? model) {
    return DetailSection(
      title: "👤 Personal & Core Health Info",
      color: gsecondaryColor,
      children: [
        DetailItem(
            label: "Profession:",
            value: model?.patient?.user?.profession ?? "-"),
        DetailItem(
            label: "Age:", value: "${model?.patient?.user?.age ?? "-"} y"),
        DetailItem(label: "Weight In Kgs:", value: model?.weight ?? "-"),
        DetailItem(
            label: "Height In Feet & Inches:", value: model?.height ?? "-"),
        DetailItem(
            label: "Date of Birth:",
            value: model?.dateOfBirth != null &&
                model!.dateOfBirth!.isNotEmpty &&
                model.dateOfBirth != "null"
                ? DateFormat("dd MMM yyyy").format(
              DateFormat("dd/MM/yyyy")
                  .parse(model.dateOfBirth!),
            )
                : "-",
        ),
        DetailItem(label: "Time of Birth:", value: model?.timeOfBirth ?? "-"),
      ],
    );
  }

  buildHealthDetails(ChildGetEvaluationDataModel? model) {
    return DetailSection(
      title: "📋 Current Complaints & Issues",
      color: gsecondaryColor,
      children: [
        DetailItem(
          label:
              "Brief Paragraph About Your Current Complaints & What You Are Looking To Heal Here",
          value: model?.healthProblem ?? "no",
          isColumn: true,
        ),
        DetailItem(
          label: "Please check all that apply to you.",
          value: StringCleaner.cleanProblemString(model?.listProblems ?? "no"),
          isColumn: true,
        ),
        DetailItem(
          label: "Please check all of the boxes that apply to you.",
          value:
              StringCleaner.cleanProblemString(model?.listBodyIssues ?? "no"),
          isColumn: true,
        ),
        const Divider(
          color: kLineColor,
        ),
        SizedBox(height: 1.h),
        DetailItem(
          label: "Tongue Coating 👅:",
          value: model?.tongueCoating ?? "no",
        ),
        SizedBox(height: 2.h),
        Text(
          "💧 Urinary Details",
          style: TextStyle(
            fontSize: fontSize15,
            fontFamily: fontMedium,
            color: gMainColor,
          ),
        ),
        const Divider(color: gHintTextColor),
        SizedBox(height: 1.h),
        DetailItem(
          label: "Urination Frequency Change:",
          value: StringCleaner.cleanProblemString(
              model?.anyUrinationIssue ?? "no"),
        ),
        DetailItem(
          label: "Urine Specs (Color / Smell / Appearance):",
          value:
              "${StringCleaner.cleanProblemString(model?.urineColor ?? "no")}/ ${StringCleaner.cleanProblemString(model?.urineSmell ?? "no")}/ ${model?.urineLookLike}",
        ),
        SizedBox(height: 2.h),
        Text(
          "💧 Medical Interventions & Therapies",
          style: TextStyle(
            fontSize: fontSize15,
            fontFamily: fontMedium,
            color: gMainColor,
          ),
        ),
        const Divider(color: gHintTextColor),
        SizedBox(height: 1.h),
        DetailItem(
          label: "Medical Interventions Done Before:",
          value: StringCleaner.cleanProblemString(
              model?.anyMedicalIntervationDoneBefore ?? "no"),
          isColumn: true,
        ),
        DetailItem(
          label: "Current Medications/Supplements 💊:",
          value: model?.anyMedicationConsumeAtMoment ?? "no",
          isColumn: true,
        ),
        DetailItem(
          label: "Holistic/Alternative Therapies History:",
          value: model?.anyTherapiesHaveDoneBefore ?? "no",
          isColumn: true,
        ),
      ],
    );
  }

  buildDietDetails(ChildGetEvaluationDataModel? model) {
    return DetailSection(
      title: "🍽️ Dietary Preferences & Habits",
      color: gsecondaryColor,
      children: [
        DetailItem(
            label: "Dietary Type (Veg/Nonveg/Vegan):",
            value: model?.vegNonVegVegan ?? "-"),
        DetailItem(
            label: "Water Intake (Glasses/Day) 💧:",
            value: model?.noGalssesDay ?? "-"),
        SizedBox(height: 2.h),
        Text(
          "🍽️ Typical Daily Intake",
          style: TextStyle(
            fontSize: fontSize15,
            fontFamily: fontMedium,
            color: gMainColor,
          ),
        ),
        const Divider(color: gHintTextColor),
        SizedBox(height: 1.h),
        DetailItem(
            label: "Morning Beverage/Snack ☕:",
            value: model?.earlyMorning ?? ''),
        DetailItem(label: "Breakfast:", value: model?.breakfast ?? ''),
        DetailItem(
            label: "Mid-Day Snack/Beverage:", value: model?.midDay ?? ''),
        DetailItem(label: "Lunch:", value: model?.lunch ?? ''),
        DetailItem(
            label: "Evening Snack/Beverage:", value: model?.evening ?? ''),
        DetailItem(label: "Dinner:", value: model?.dinner ?? ''),
        DetailItem(
            label: "Post Dinner/Beverage:", value: model?.postDinner ?? ''),
      ],
    );
  }

  buildFoodHabitsDetails(ChildGetEvaluationDataModel? model) {
    return DetailSection(
      title: "⚠️ Allergies & Sensitivities",
      color: gsecondaryColor,
      children: [
        DetailItem(
          label: "Food Affecting Digestion?:",
          value: model?.mentionIfAnyFoodAffectsYourDigesion ?? "no",
        ),
        DetailItem(
          label: "Special Diet Followed?:",
          value: model?.anySpecialDiet ?? "no",
        ),
        DetailItem(
          label: "Known Food Allergy? ⚠️:",
          value: model?.anyFoodAllergy ?? "no",
        ),
        DetailItem(
          label: "Known Intolerance?:",
          value: model?.anyIntolerance ?? "no",
        ),
        DetailItem(
            label: "Severe Food Cravings?:",
            value: model?.anySevereFoodCravings ?? ''),
        DetailItem(label: "Disliked Food:", value: model?.anyDislikeFood ?? ''),
        SizedBox(height: 2.h),
      ],
    );
  }

  buildLifeStyleDetails(ChildGetEvaluationDataModel? model) {
    return DetailSection(
      title: "🏃 Lifestyle & Habits",
      color: gsecondaryColor,
      children: [
        DetailItem(
          label: "Habits Or Addiction:",
          value: StringCleaner.cleanProblemString(
              model?.anyHabbitOrAddiction ?? "no"),
          isColumn: true,
        ),
        SizedBox(height: 2.h),
      ],
    );
  }

  buildBowelDetails(ChildGetEvaluationDataModel? model) {
    return DetailSection(
      title: "💩 Bowel & Digestion Pattern",
      color: gsecondaryColor,
      children: [
        DetailItem(
            label: "Closest Stool Match:",
            value: model?.closestStoolType ?? ''),
        DetailItem(
            label: "After Meal Preference:",
            value: model?.afterMealPreference ?? ''),
        DetailItem(label: "Hunger Pattern:", value: model?.hungerPattern ?? ''),
        DetailItem(label: "Bowel Pattern:", value: model?.bowelPattern ?? ''),
      ],
    );
  }

  buildSexualHistoryDetails(ChildGetEvaluationDataModel? model) {
    return DetailSection(
      title: "🚺 Menstrual & Sexual History (Female)",
      color: gsecondaryColor,
      children: [
        userGender == "female"
            ? Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    "🗓️ Menstrual Cycle Details",
                    style: TextStyle(
                      fontSize: fontSize13,
                      fontFamily: fontMedium,
                      color: gsecondaryColor,
                    ),
                  ),
                  SizedBox(height: 2.h),
                  DetailItem(
                    label: "LMP / Cycle Length / Duration:",
                    value: model?.lmp ?? "no",
                  ),
                  DetailItem(
                    label: "Regularity:",
                    value: model?.regularity ?? "no",
                  ),
                  DetailItem(
                    label: "Clots Present / Cramps During Periods:",
                    value:
                        "${model?.anyClotsPresent}/ ${model?.crampsDuringPeriods}",
                  ),
                  DetailItem(
                    label: "Vaginal Discharge / Colour:",
                    value:
                        "${model?.vaginalDischarge}/ ${model?.dischargeColour}",
                  ),
                  DetailItem(
                    label: "Obstetric History (G P A L C):",
                    value: model?.obstetricHistory ?? "no",
                  ),
                  SizedBox(height: 2.h),
                  Text(
                    "🔥 Female Sexual History",
                    style: TextStyle(
                      fontSize: fontSize13,
                      fontFamily: fontMedium,
                      color: gsecondaryColor,
                    ),
                  ),
                  SizedBox(height: 2.h),
                  DetailItem(
                    label: "Currently Sexually Active?:",
                    value: model?.sexuallyActive ?? "no",
                  ),
                  DetailItem(
                    label: "Sexual Drive:",
                    value: model?.sexualDrive ?? "no",
                  ),
                  DetailItem(
                    label: "Pain, Bloating, or Gas after Coitus?:",
                    value: model?.coitusPainBloatingGas ?? "no",
                  ),
                  DetailItem(
                    label: "Pain before, during, or after Coitus?:",
                    value: model?.coitusPain ?? 'no',
                  ),
                  DetailItem(
                    label: "Burning sensation post Coitus?:",
                    value: model?.coitusBurningSensation ?? "no",
                  ),
                  DetailItem(
                    label: "Lethargy or dullness after Coitus?:",
                    value: model?.coitusLethargyDullness ?? 'no',
                  ),
                  DetailItem(
                    label: "Frequent infections post Coitus?:",
                    value: model?.coitusFrequentInfections ?? "no",
                  ),
                ],
              )
            : Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    "🔥 Male Sexual History",
                    style: TextStyle(
                      fontSize: fontSize13,
                      fontFamily: fontMedium,
                      color: gsecondaryColor,
                    ),
                  ),
                  SizedBox(height: 2.h),
                  DetailItem(
                    label: "Currently Sexually Active?:",
                    value: model?.sexuallyActive ?? "no",
                  ),
                  DetailItem(
                    label: "Sexual Drive:",
                    value: model?.sexualDrive ?? "no",
                  ),
                  DetailItem(
                    label: "Libido erection Quality:",
                    value: model?.libidoErectionQuality ?? "no",
                  ),
                  DetailItem(
                    label: "Premature/Delayed ejaculation:",
                    value: model?.ejaculationIssue ?? 'no',
                  ),
                  DetailItem(
                    label: "Pain or Burning post Coitus(Intercourse)?",
                    value: model?.painBurningPostCoitus ?? "no",
                  ),
                  DetailItem(
                    label:
                        "Weight gain, sluggishness, or excessive sleep associated with low libido?",
                    value: model?.lowLibidoSymptoms ?? 'no',
                  ),
                  DetailItem(
                    label:
                        "Abdominal or pelvic heaviness after meals or stress?",
                    value: model?.abdominalPelvicHeaviness ?? "no",
                  ),
                ],
              ),
      ],
    );
  }
}
