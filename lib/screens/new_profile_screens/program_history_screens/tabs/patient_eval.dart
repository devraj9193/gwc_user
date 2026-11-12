import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../../../../controllers/providers/profile_provider.dart';
import '../../../../model/profile_model/program_history_model/patient_evaluation_model.dart';
import '../../../../utils/app_config.dart';
import '../../../../utils/responsive_helper.dart';
import '../../../../widgets/constants.dart';
import '../../../../widgets/loading_indicator.dart';
import '../widgets/empty_widget.dart';

class PatientEvalTab extends StatefulWidget {
  const PatientEvalTab({
    Key? key,
  }) : super(key: key);

  @override
  State<PatientEvalTab> createState() => _PatientEvalTabState();
}

class _PatientEvalTabState extends State<PatientEvalTab> {
  final _pref = AppConfig().preferences;
  String userGender = "";

  @override
  void initState() {
    super.initState();

    userGender = _pref?.getString(AppConfig.User_gender) ?? "";
    debugPrint("User Gender : $userGender");

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;

      final provider = context.read<ProfileProvider>();

      if (provider.patientEval == null &&
          !provider.isLoading(ProfileLoading.evaluation)) {
        provider.fetchPatientData(
          context,
          PatientDataType.evaluation,
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final responsive = ScreenSizeHelper(context);

    return Consumer<ProfileProvider>(
      builder: (context, provider, _) {
        if (provider.isLoading(ProfileLoading.evaluation)) {
          return const Center(
            child: LoadingIndicator(),
          );
        }

        final evaluation = provider.patientEval;

        if (evaluation == null) {
          return const EmptyWidget(
            title: "No Evaluation Available",
            icon: Icons.fact_check_outlined,
          );
        }

        return LayoutBuilder(
          builder: (context, constraints) {
            return SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              padding: EdgeInsets.fromLTRB(
                _horizontalPadding(responsive),
                5,
                _horizontalPadding(responsive),
                25,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _animate(0, _buildHero(evaluation, responsive)),
                  const SizedBox(height: 8),
                  _animate(1, _buildBodyOverview(evaluation, responsive)),
                  const SizedBox(height: 8),
                  _animate(2, _buildHealthAssessment(evaluation, responsive)),
                  const SizedBox(height: 8),
                  _animate(
                      3, _buildDigestionAssessment(evaluation, responsive)),
                  const SizedBox(height: 8),
                  _animate(4, _buildDietSection(evaluation, responsive)),
                  const SizedBox(height: 8),
                  _animate(5, _buildMedicalHistory(evaluation, responsive)),
                  const SizedBox(height: 8),
                  _animate(6, _buildLifestyleSection(evaluation, responsive)),
                  const SizedBox(height: 8),
                  _animate(7, _buildSexualHealth(evaluation, responsive)),
                  const SizedBox(height: 8),
                  _animate(8, _buildGenderHealth(evaluation, responsive)),
                  // const SizedBox(height: 8),
                  // _animate(
                  //   9,
                  //   _buildRecordsSection(
                  //     evaluation,
                  //     responsive
                  //   ),
                  // ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  // ============================================================
  // RESPONSIVE HELPERS
  // ============================================================

  double _horizontalPadding(
    ScreenSizeHelper responsive,
  ) {
    if (responsive.isMobile) {
      return 10;
    }

    if (responsive.isTablet) {
      return 14;
    }

    if (responsive.isLaptop) {
      return 18;
    }

    if (responsive.isDesktop) {
      return 20;
    }

    return 24;
  }

  double _sectionTitleSize(
    ScreenSizeHelper responsive,
  ) {
    if (responsive.isMobile) {
      return 14;
    }

    if (responsive.isTablet) {
      return 13.5;
    }

    return 13.5;
  }

  double _subtitleSize(
    ScreenSizeHelper responsive,
  ) {
    if (responsive.isMobile) {
      return 10;
    }

    return 9.5;
  }

  double _labelSize(
    ScreenSizeHelper responsive,
  ) {
    if (responsive.isMobile) {
      return 9.5;
    }

    return 9;
  }

  double _valueSize(
    ScreenSizeHelper responsive,
  ) {
    if (responsive.isMobile) {
      return 13;
    }

    if (responsive.isTablet) {
      return 12.5;
    }

    return 12.5;
  }

  // ============================================================
  // HERO
  // ============================================================

  Widget _buildHero(PatientEvaluation e, ScreenSizeHelper responsive) {
    if (responsive.isMobile) {
      return _mobileHero(e, responsive);
    }

    return _desktopHero(e, responsive);
  }

  Widget _mobileHero(PatientEvaluation e, ScreenSizeHelper responsive) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(11),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFFF3F7FF), Color(0xFFFFFFFF)],
        ),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: const Color(0xFFDCE6F6)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _heroTitle(responsive),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: _heroInfo(
                  "Evaluation ID",
                  _value(e.id),
                  Icons.tag_rounded,
                  responsive,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _heroInfo(
                  "Patient ID",
                  _value(e.patientId),
                  Icons.person_outline,
                  responsive,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          _heroInfo(
            "Evaluation Date",
            _formatDateTime(e.createdAt),
            Icons.calendar_today_outlined,
            responsive,
          ),
        ],
      ),
    );
  }

  Widget _desktopHero(
    PatientEvaluation e,
    ScreenSizeHelper responsive,
  ) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(
        horizontal: 13,
        vertical: 10,
      ),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color(0xFFF3F7FF),
            Color(0xFFFFFFFF),
          ],
        ),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          color: const Color(0xFFDCE6F6),
        ),
      ),
      child: Row(
        children: [
          Expanded(
            flex: 3,
            child: _heroTitle(responsive),
          ),
          Container(
            width: 1,
            height: 40,
            margin: const EdgeInsets.symmetric(
              horizontal: 10,
            ),
            color: const Color(0xFFE1E7F0),
          ),
          Expanded(
            child: _heroInfo(
              "Evaluation ID",
              _value(e.id),
              Icons.tag_rounded,
              responsive,
            ),
          ),
          Expanded(
            child: _heroInfo(
              "Patient ID",
              _value(e.patientId),
              Icons.person_outline,
              responsive,
            ),
          ),
          Expanded(
            flex: 2,
            child: _heroInfo(
              "Evaluation Date",
              _formatDateTime(e.createdAt),
              Icons.calendar_today_outlined,
              responsive,
            ),
          ),
        ],
      ),
    );
  }

  Widget _heroTitle(
    ScreenSizeHelper responsive,
  ) {
    return Row(
      children: [
        Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: const Color(0xFF1769D2),
            borderRadius: BorderRadius.circular(9),
            boxShadow: [
              BoxShadow(
                color: const Color(0xFF1769D2).withOpacity(.16),
                blurRadius: 10,
                offset: const Offset(0, 3),
              ),
            ],
          ),
          child: const Icon(
            Icons.fact_check_outlined,
            color: Colors.white,
            size: 19,
          ),
        ),
        const SizedBox(width: 9),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                "Patient Evaluation",
                style: TextStyle(
                  fontFamily: kFontBold,
                  fontSize: _sectionTitleSize(
                    responsive,
                  ),
                  color: const Color(0xFF172033),
                ),
              ),
              const SizedBox(height: 2),
              Text(
                "Health & lifestyle assessment",
                style: TextStyle(
                  fontFamily: fontMedium,
                  fontSize: _subtitleSize(
                    responsive,
                  ),
                  color: const Color(0xFF667085),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _heroInfo(
    String title,
    String value,
    IconData icon,
    ScreenSizeHelper responsive,
  ) {
    return Row(
      children: [
        Container(
          width: 29,
          height: 29,
          decoration: BoxDecoration(
            color: const Color(0xFFEAF2FF),
            borderRadius: BorderRadius.circular(7),
          ),
          child: Icon(
            icon,
            size: 14,
            color: const Color(0xFF1769D2),
          ),
        ),
        const SizedBox(width: 7),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title.toUpperCase(),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontFamily: kFontBold,
                  fontSize: _labelSize(
                        responsive,
                      ) -
                      .5,
                  letterSpacing: .3,
                  color: const Color(0xFF98A2B3),
                ),
              ),
              const SizedBox(height: 2),
              Text(
                value,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontFamily: kFontMedium,
                  fontSize: _valueSize(
                    responsive,
                  ),
                  color: const Color(0xFF173B70),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  // ============================================================
  // BODY OVERVIEW
  // ============================================================

  Widget _buildBodyOverview(
    PatientEvaluation e,
    ScreenSizeHelper responsive,
  ) {
    return _sectionContainer(
      title: "Body Overview",
      subtitle: "Basic physical & birth information",
      icon: Icons.accessibility_new_rounded,
      color: const Color(0xFF1769D2),
      responsive: responsive,
      child: LayoutBuilder(
        builder: (context, constraints) {
          int columns;

          if (responsive.isMobile) {
            columns = 2;
          } else if (responsive.isTablet) {
            columns = 2;
          } else {
            columns = 4;
          }

          const gap = 7.0;

          final cardWidth =
              (constraints.maxWidth - ((columns - 1) * gap)) / columns;

          final cardHeight = responsive.isMobile
              ? 62.0
              : responsive.isTablet
                  ? 60.0
                  : 58.0;

          return Wrap(
            spacing: gap,
            runSpacing: gap,
            children: [
              SizedBox(
                width: cardWidth,
                height: cardHeight,
                child: _metricCard(
                  "Weight",
                  _value(e.weight),
                  Icons.monitor_weight_outlined,
                  responsive,
                ),
              ),
              SizedBox(
                width: cardWidth,
                height: cardHeight,
                child: _metricCard(
                  "Height",
                  _value(e.height),
                  Icons.height_rounded,
                  responsive,
                ),
              ),
              SizedBox(
                width: cardWidth,
                height: cardHeight,
                child: _metricCard(
                  "Date of Birth",
                  _formatDate(e.dateOfBirth),
                  Icons.cake_outlined,
                  responsive,
                ),
              ),
              SizedBox(
                width: cardWidth,
                height: cardHeight,
                child: _metricCard(
                  "Birth Time",
                  _value(e.timeOfBirth),
                  Icons.schedule_outlined,
                  responsive,
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _metricCard(
    String title,
    String value,
    IconData icon,
    ScreenSizeHelper responsive,
  ) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 9,
        vertical: 6,
      ),
      decoration: BoxDecoration(
        color: const Color(0xFFF6F8FC),
        borderRadius: BorderRadius.circular(7),
        border: Border.all(
          color: const Color(0xFFDDE5F0),
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 30,
            height: 30,
            decoration: BoxDecoration(
              color: const Color(0xFFE8F0FD),
              borderRadius: BorderRadius.circular(7),
            ),
            child: Icon(
              icon,
              size: 14,
              color: const Color(0xFF1769D2),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title.toUpperCase(),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontFamily: kFontBold,
                    fontSize: _labelSize(responsive),
                    letterSpacing: .3,
                    color: const Color(0xFF7D899B),
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  value,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontFamily: kFontBold,
                    fontSize: _valueSize(responsive),
                    color: const Color(0xFF173B70),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ============================================================
  // HEALTH ASSESSMENT
  // ============================================================

  Widget _buildHealthAssessment(
    PatientEvaluation e,
    ScreenSizeHelper responsive,
  ) {
    return _sectionContainer(
      title: "Health Assessment",
      subtitle: "Current health concerns & body observations",
      icon: Icons.health_and_safety_outlined,
      color: const Color(0xFF16845B),
      responsive: responsive,
      child: Column(
        children: [
          _wideAnswer(
            "Health Problem",
            e.healthProblem,
            Icons.favorite_border_rounded,
            const Color(0xFF16845B),
            responsive,
          ),
          const SizedBox(height: 7),
          _responsiveAnswers(
            responsive,
            [
              _answer(
                "Problems / Symptoms",
                _combine(
                  e.listProblems,
                  e.listProblemsOther,
                ),
                Icons.sick_outlined,
                const Color(0xFF16845B),
                responsive,
              ),
              _answer(
                "Body Issues",
                e.listBodyIssues,
                Icons.accessibility_new_outlined,
                const Color(0xFF16845B),
                responsive,
              ),
            ],
          ),
          const SizedBox(height: 7),
          _wideAnswer(
            "Tongue Coating",
            _combine(
              e.tongueCoating,
              e.tongueCoatingOther,
            ),
            Icons.visibility_outlined,
            const Color(0xFF16845B),
            responsive,
          ),
        ],
      ),
    );
  }

  // ============================================================
  // DIGESTION
  // ============================================================

  Widget _buildDigestionAssessment(
    PatientEvaluation e,
    ScreenSizeHelper responsive,
  ) {
    return _sectionContainer(
      title: "Digestion & Elimination",
      subtitle: "Urinary, stool, hunger & bowel patterns",
      icon: Icons.spa_outlined,
      color: const Color(0xFF7B61FF),
      responsive: responsive,
      child: Column(
        children: [
          _responsiveAnswers(
            responsive,
            [
              _answer(
                "Urination Issue",
                e.anyUrinationIssue,
                Icons.water_drop_outlined,
                const Color(0xFF7B61FF),
                responsive,
              ),
              _answer(
                "Stool Type",
                e.closestStoolType,
                Icons.water_outlined,
                const Color(0xFF7B61FF),
                responsive,
              ),
            ],
          ),
          const SizedBox(height: 7),
          _responsiveAnswers(
            responsive,
            [
              _answer(
                "Urine Color",
                _combine(
                  e.urineColor,
                  e.urineColorOther,
                ),
                Icons.color_lens_outlined,
                const Color(0xFF7B61FF),
                responsive,
              ),
              _answer(
                "Urine Smell",
                _combine(
                  e.urineSmell,
                  e.urineSmellOther,
                ),
                Icons.air_outlined,
                const Color(0xFF7B61FF),
                responsive,
              ),
            ],
          ),
          const SizedBox(height: 7),
          _wideAnswer(
            "Urine Appearance",
            _combine(
              e.urineLookLike,
              e.urineLookLikeOther,
            ),
            Icons.visibility_outlined,
            const Color(0xFF7B61FF),
            responsive,
          ),
          const SizedBox(height: 7),
          _responsiveAnswers(
            responsive,
            [
              _answer(
                "Hunger Pattern",
                _combine(
                  e.hungerPattern,
                  e.hungerPatternOther,
                ),
                Icons.restaurant_outlined,
                const Color(0xFF7B61FF),
                responsive,
              ),
              _answer(
                "Bowel Pattern",
                _combine(
                  e.bowelPattern,
                  e.bowelPatternOther,
                ),
                Icons.loop_rounded,
                const Color(0xFF7B61FF),
                responsive,
              ),
            ],
          ),
        ],
      ),
    );
  }

  // ============================================================
  // DIET
  // ============================================================

  Widget _buildDietSection(
    PatientEvaluation e,
    ScreenSizeHelper responsive,
  ) {
    return _sectionContainer(
      title: "Diet & Nutrition",
      subtitle: "Daily food routine and dietary observations",
      icon: Icons.restaurant_menu_rounded,
      color: const Color(0xFFE29A00),
      responsive: responsive,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _wideAnswer(
            "Food Preference",
            _combine(
              e.vegNonvegVegan,
              e.vegNonvegVeganOther,
            ),
            Icons.eco_outlined,
            const Color(0xFFE29A00),
            responsive,
          ),
          const SizedBox(height: 9),
          _sectionMiniTitle(
            "DAILY FOOD ROUTINE",
            responsive,
          ),
          const SizedBox(height: 6),
          _mealGrid(
            responsive,
            [
              _MealData(
                "Early Morning",
                e.earlyMorning,
                Icons.wb_sunny_outlined,
              ),
              _MealData(
                "Breakfast",
                e.breakfast,
                Icons.free_breakfast_outlined,
              ),
              _MealData(
                "Mid Day",
                e.midDay,
                Icons.light_mode_outlined,
              ),
              _MealData(
                "Lunch",
                e.lunch,
                Icons.lunch_dining_outlined,
              ),
              _MealData(
                "Evening",
                e.evening,
                Icons.wb_twilight_outlined,
              ),
              _MealData(
                "Dinner",
                e.dinner,
                Icons.dinner_dining_outlined,
              ),
              _MealData(
                "Post Dinner",
                e.postDinner,
                Icons.nightlight_outlined,
              ),
            ],
          ),
          const SizedBox(height: 9),
          _sectionMiniTitle(
            "FOOD OBSERVATIONS",
            responsive,
          ),
          const SizedBox(height: 6),
          _responsiveAnswers(
            responsive,
            [
              _answer(
                "Food Affecting Digestion",
                e.mentionIfAnyFoodAffectsYourDigesion,
                Icons.warning_amber_outlined,
                const Color(0xFFE29A00),
                responsive,
              ),
              _answer(
                "Special Diet",
                e.anySpecialDiet,
                Icons.restaurant_outlined,
                const Color(0xFFE29A00),
                responsive,
              ),
              _answer(
                "Food Allergy",
                e.anyFoodAllergy,
                Icons.no_food_outlined,
                const Color(0xFFE29A00),
                responsive,
              ),
              _answer(
                "Food Intolerance",
                e.anyIntolerance,
                Icons.block_outlined,
                const Color(0xFFE29A00),
                responsive,
              ),
              _answer(
                "Severe Food Cravings",
                e.anySevereFoodCravings,
                Icons.local_fire_department_outlined,
                const Color(0xFFE29A00),
                responsive,
              ),
              _answer(
                "Disliked Food",
                e.anyDislikeFood,
                Icons.thumb_down_alt_outlined,
                const Color(0xFFE29A00),
                responsive,
              ),
              _answer(
                "Glasses Per Day",
                e.noGalssesDay,
                Icons.local_drink_outlined,
                const Color(0xFFE29A00),
                responsive,
              ),
            ],
          ),
        ],
      ),
    );
  }

  // ============================================================
  // MEDICAL HISTORY
  // ============================================================

  Widget _buildMedicalHistory(
    PatientEvaluation e,
    ScreenSizeHelper responsive,
  ) {
    return _sectionContainer(
      title: "Medical History",
      subtitle: "Previous interventions, medication & therapies",
      icon: Icons.medical_services_outlined,
      color: const Color(0xFFD6453D),
      responsive: responsive,
      child: Column(
        children: [
          _wideAnswer(
            "Previous Medical Intervention",
            _combine(
              e.anyMedicalIntervationDoneBefore,
              e.anyMedicalIntervationDoneBeforeOther,
            ),
            Icons.local_hospital_outlined,
            const Color(0xFFD6453D),
            responsive,
          ),
          const SizedBox(height: 7),
          _responsiveAnswers(
            responsive,
            [
              _answer(
                "Current Medication",
                e.anyMedicationConsumeAtMoment,
                Icons.medication_outlined,
                const Color(0xFFD6453D),
                responsive,
              ),
              _answer(
                "Previous Therapies",
                e.anyTherapiesHaveDoneBefore,
                Icons.healing_outlined,
                const Color(0xFFD6453D),
                responsive,
              ),
            ],
          ),
        ],
      ),
    );
  }

  // ============================================================
  // LIFESTYLE
  // ============================================================

  Widget _buildLifestyleSection(
    PatientEvaluation e,
    ScreenSizeHelper responsive,
  ) {
    return _sectionContainer(
      title: "Lifestyle",
      subtitle: "Habits, addictions & after-meal preferences",
      icon: Icons.self_improvement_outlined,
      color: const Color(0xFF3478D4),
      responsive: responsive,
      child: _responsiveAnswers(
        responsive,
        [
          _answer(
            "Habit / Addiction",
            _combine(
              e.anyHabbitOrAddiction,
              e.anyHabbitOrAddictionOther,
            ),
            Icons.psychology_outlined,
            const Color(0xFF3478D4),
            responsive,
          ),
          _answer(
            "After Meal Preference",
            _combine(
              e.afterMealPreference,
              e.afterMealPreferenceOther,
            ),
            Icons.restaurant_outlined,
            const Color(0xFF3478D4),
            responsive,
          ),
        ],
      ),
    );
  }

  // ============================================================
  // SEXUAL HEALTH
  // ============================================================

  Widget _buildSexualHealth(PatientEvaluation e, ScreenSizeHelper responsive) {
    return _sectionContainer(
      title: "Sexual Health",
      subtitle: "Personal and reproductive wellness assessment",
      icon: Icons.favorite_border_rounded,
      color: const Color(0xFFD45A8A),
      responsive: responsive,
      child: Column(
        children: [
          _responsiveAnswers(
            responsive,
            [
              _answer(
                "Sexually Active",
                e.sexuallyActive,
                Icons.favorite_outline,
                const Color(0xFFD45A8A),
                responsive,
              ),
              _answer(
                "Sexual Drive",
                e.sexualDrive,
                Icons.monitor_heart_outlined,
                const Color(0xFFD45A8A),
                responsive,
              ),
            ],
          ),
          const SizedBox(height: 7),
          _responsiveAnswers(
            responsive,
            [
              _answer(
                "Libido / Erection Quality",
                e.libidoErectionQuality,
                Icons.favorite_border,
                const Color(0xFFD45A8A),
                responsive,
              ),
              _answer(
                "Ejaculation Issue",
                e.ejaculationIssue,
                Icons.health_and_safety_outlined,
                const Color(0xFFD45A8A),
                responsive,
              ),
              _answer(
                "Pain / Burning Post Coitus",
                e.painBurningPostCoitus,
                Icons.local_fire_department_outlined,
                const Color(0xFFD45A8A),
                responsive,
              ),
              _answer(
                "Low Libido Symptoms",
                e.lowLibidoSymptoms,
                Icons.trending_down_rounded,
                const Color(0xFFD45A8A),
                responsive,
              ),
              _answer(
                "Abdominal / Pelvic Heaviness",
                e.abdominalPelvicHeaviness,
                Icons.accessibility_new_outlined,
                const Color(0xFFD45A8A),
                responsive,
              ),
              _answer(
                "Pain / Bloating / Gas",
                e.coitusPainBloatingGas,
                Icons.air_outlined,
                const Color(0xFFD45A8A),
                responsive,
              ),
              _answer(
                "Coitus Pain",
                e.coitusPain,
                Icons.warning_amber_outlined,
                const Color(0xFFD45A8A),
                responsive,
              ),
              _answer(
                "Burning Sensation",
                e.coitusBurningSensation,
                Icons.local_fire_department_outlined,
                const Color(0xFFD45A8A),
                responsive,
              ),
              _answer(
                "Lethargy / Dullness",
                e.coitusLethargyDullness,
                Icons.battery_2_bar_outlined,
                const Color(0xFFD45A8A),
                responsive,
              ),
              _answer(
                "Frequent Infections",
                e.coitusFrequentInfections,
                Icons.health_and_safety_outlined,
                const Color(0xFFD45A8A),
                responsive,
              ),
            ],
          ),
        ],
      ),
    );
  }

  // ============================================================
  // WOMEN'S HEALTH
  // ============================================================

  Widget _buildGenderHealth(PatientEvaluation e, ScreenSizeHelper responsive) {
    final gender = _value(userGender).trim().toLowerCase();

    final isFemale = gender == "female" ||
        gender == "f" ||
        gender == "woman" ||
        gender == "women";

    final isMale =
        gender == "male" || gender == "m" || gender == "man" || gender == "men";

    if (isFemale) {
      return _buildWomenHealth(e, responsive);
    }

    if (isMale) {
      return _buildMenHealth(e, responsive);
    }

    return _buildGeneralHealth(e, responsive);
  }

  Widget _buildWomenHealth(PatientEvaluation e, ScreenSizeHelper responsive) {
    return _sectionContainer(
      title: "Women's Health",
      subtitle: "Menstrual cycle & obstetric history",
      icon: Icons.female_rounded,
      color: const Color(0xFF8F63C9),
      responsive: responsive,
      child: _responsiveAnswers(
        responsive,
        [
          _answer(
            "Last Menstrual Period",
            _formatDate(e.lmp),
            Icons.event_outlined,
            const Color(0xFF8F63C9),
            responsive,
          ),
          _answer(
            "Cycle Length",
            e.cycleLength,
            Icons.date_range_outlined,
            const Color(0xFF8F63C9),
            responsive,
          ),
          _answer(
            "Cycle Duration",
            e.cycleDuration,
            Icons.timelapse_outlined,
            const Color(0xFF8F63C9),
            responsive,
          ),
          _answer(
            "Clots Present",
            e.anyClotsPresent,
            Icons.water_drop_outlined,
            const Color(0xFF8F63C9),
            responsive,
          ),
          _answer(
            "Cramps During Periods",
            e.crampsDuringPeriods,
            Icons.warning_amber_outlined,
            const Color(0xFF8F63C9),
            responsive,
          ),
          _answer(
            "Vaginal Discharge",
            e.vaginalDischarge,
            Icons.water_drop_outlined,
            const Color(0xFF8F63C9),
            responsive,
          ),
          _answer(
            "Discharge Colour",
            e.dischargeColour,
            Icons.color_lens_outlined,
            const Color(0xFF8F63C9),
            responsive,
          ),
          _answer(
            "Cycle Regularity",
            e.regularity,
            Icons.repeat_rounded,
            const Color(0xFF8F63C9),
            responsive,
          ),
          _answer(
            "Obstetric History",
            e.obstetricHistory,
            Icons.child_friendly_outlined,
            const Color(0xFF8F63C9),
            responsive,
          ),
        ],
      ),
    );
  }

  Widget _buildMenHealth(PatientEvaluation e, ScreenSizeHelper responsive) {
    return _sectionContainer(
      title: "Men's Health",
      subtitle: "Reproductive & sexual health",
      icon: Icons.male_rounded,
      color: const Color(0xFF3478D4),
      responsive: responsive,
      child: _responsiveAnswers(
        responsive,
        [
          _answer(
            "Sexually Active",
            e.sexuallyActive,
            Icons.favorite_border_rounded,
            const Color(0xFF3478D4),
            responsive,
          ),
          _answer(
            "Sexual Drive",
            e.sexualDrive,
            Icons.monitor_heart_outlined,
            const Color(0xFF3478D4),
            responsive,
          ),
          _answer(
            "Libido / Erection Quality",
            e.libidoErectionQuality,
            Icons.favorite_outline,
            const Color(0xFF3478D4),
            responsive,
          ),
          _answer(
            "Ejaculation Issue",
            e.ejaculationIssue,
            Icons.health_and_safety_outlined,
            const Color(0xFF3478D4),
            responsive,
          ),
          _answer(
            "Pain / Burning Post Coitus",
            e.painBurningPostCoitus,
            Icons.local_fire_department_outlined,
            const Color(0xFF3478D4),
            responsive,
          ),
          _answer(
            "Low Libido Symptoms",
            e.lowLibidoSymptoms,
            Icons.trending_down_rounded,
            const Color(0xFF3478D4),
            responsive,
          ),
          _answer(
            "Abdominal / Pelvic Heaviness",
            e.abdominalPelvicHeaviness,
            Icons.accessibility_new_outlined,
            const Color(0xFF3478D4),
            responsive,
          ),
          _answer(
            "Pain / Bloating / Gas",
            e.coitusPainBloatingGas,
            Icons.air_outlined,
            const Color(0xFF3478D4),
            responsive,
          ),
          _answer(
            "Coitus Pain",
            e.coitusPain,
            Icons.warning_amber_outlined,
            const Color(0xFF3478D4),
            responsive,
          ),
          _answer(
            "Burning Sensation",
            e.coitusBurningSensation,
            Icons.local_fire_department_outlined,
            const Color(0xFF3478D4),
            responsive,
          ),
          _answer(
            "Lethargy / Dullness",
            e.coitusLethargyDullness,
            Icons.battery_2_bar_outlined,
            const Color(0xFF3478D4),
            responsive,
          ),
          _answer(
            "Frequent Infections",
            e.coitusFrequentInfections,
            Icons.health_and_safety_outlined,
            const Color(0xFF3478D4),
            responsive,
          ),
        ],
      ),
    );
  }

  Widget _buildGeneralHealth(PatientEvaluation e, ScreenSizeHelper responsive) {
    return _sectionContainer(
      title: "Health Details",
      subtitle: "Personal health information",
      icon: Icons.health_and_safety_outlined,
      color: const Color(0xFF16845B),
      responsive: responsive,
      child: _responsiveAnswers(
        responsive,
        [
          _answer(
            "Sexually Active",
            e.sexuallyActive,
            Icons.favorite_border_rounded,
            const Color(0xFF16845B),
            responsive,
          ),
          _answer(
            "Sexual Drive",
            e.sexualDrive,
            Icons.monitor_heart_outlined,
            const Color(0xFF16845B),
            responsive,
          ),
        ],
      ),
    );
  }
  // // ============================================================
  // // RECORDS
  // // ============================================================
  //
  // Widget _buildRecordsSection(
  //     PatientEvaluation e, ScreenSizeHelper responsive) {
  //   return _sectionContainer(
  //     title: "Evaluation Records",
  //     subtitle: "Reports and evaluation timeline",
  //     icon: Icons.folder_copy_outlined,
  //     color: const Color(0xFF1769D2),
  //     responsive: responsive,
  //     child: _responsiveAnswers(
  //       responsive,
  //       [
  //         _answer(
  //           "Medical Report",
  //           e.medicalReport,
  //           Icons.description_outlined,
  //           const Color(0xFF1769D2),
  //           responsive,
  //         ),
  //         _answer(
  //           "All Reports Uploaded",
  //           e.allReportUploaded,
  //           Icons.cloud_done_outlined,
  //           const Color(0xFF1769D2),
  //           responsive,
  //         ),
  //         _answer(
  //           "Created At",
  //           _formatDateTime(e.createdAt),
  //           Icons.calendar_today_outlined,
  //           const Color(0xFF1769D2),
  //           responsive,
  //         ),
  //         _answer(
  //           "Last Updated",
  //           _formatDateTime(e.updatedAt),
  //           Icons.update_outlined,
  //           const Color(0xFF1769D2),
  //           responsive,
  //         ),
  //       ],
  //     ),
  //   );
  // }

  // ============================================================
  // SECTION CONTAINER
  // ============================================================

  Widget _sectionContainer({
    required String title,
    required String subtitle,
    required IconData icon,
    required Color color,
    required ScreenSizeHelper responsive,
    required Widget child,
  }) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.fromLTRB(
        responsive.isMobile ? 9 : 11,
        responsive.isMobile ? 8 : 9,
        responsive.isMobile ? 9 : 11,
        responsive.isMobile ? 9 : 10,
      ),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(9),
        border: Border.all(
          color: const Color(0xFFE0E5EC),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: responsive.isMobile ? 30 : 32,
                height: responsive.isMobile ? 30 : 32,
                decoration: BoxDecoration(
                  color: color.withOpacity(.08),
                  borderRadius: BorderRadius.circular(7),
                ),
                child: Icon(
                  icon,
                  size: 16,
                  color: color,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontFamily: kFontBold,
                        fontSize: _sectionTitleSize(
                          responsive,
                        ),
                        color: const Color(0xFF1D2939),
                      ),
                    ),
                    const SizedBox(height: 1),
                    Text(
                      subtitle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontFamily: fontMedium,
                        fontSize: _subtitleSize(
                          responsive,
                        ),
                        color: const Color(0xFF8A94A6),
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                width: 4,
                height: 22,
                decoration: BoxDecoration(
                  color: color.withOpacity(.55),
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
            ],
          ),
          const SizedBox(height: 7),
          Container(
            height: 1,
            color: const Color(0xFFECEFF3),
          ),
          const SizedBox(height: 7),
          child,
        ],
      ),
    );
  }

  // ============================================================
  // NORMAL ANSWER
  // ============================================================

  Widget _answer(
    String title,
    String? rawValue,
    IconData icon,
    Color color,
    ScreenSizeHelper responsive,
  ) {
    final value = _value(rawValue);

    return Container(
      width: double.infinity,
      constraints: const BoxConstraints(
        minHeight: 54,
      ),
      padding: const EdgeInsets.symmetric(
        horizontal: 8,
        vertical: 6,
      ),
      decoration: BoxDecoration(
        color: const Color(0xFFFBFCFD),
        borderRadius: BorderRadius.circular(7),
        border: Border.all(
          color: const Color(0xFFE1E6ED),
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Container(
            width: 29,
            height: 29,
            decoration: BoxDecoration(
              color: color.withOpacity(.08),
              borderRadius: BorderRadius.circular(6),
            ),
            child: Icon(
              icon,
              size: 14,
              color: color,
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontFamily: kFontBold,
                    fontSize: _labelSize(responsive),
                    color: const Color(0xFF667085),
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  value,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontFamily: kFontMedium,
                    fontSize: _valueSize(responsive),
                    height: 1.2,
                    color: value == "--"
                        ? const Color(0xFF98A2B3)
                        : const Color(0xFF344054),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ============================================================
  // WIDE ANSWER
  // ============================================================

  Widget _wideAnswer(
    String title,
    String? value,
    IconData icon,
    Color color,
    ScreenSizeHelper responsive,
  ) {
    return Container(
      width: double.infinity,
      constraints: const BoxConstraints(
        minHeight: 54,
      ),
      padding: const EdgeInsets.symmetric(
        horizontal: 8,
        vertical: 6,
      ),
      decoration: BoxDecoration(
        color: color.withOpacity(.025),
        borderRadius: BorderRadius.circular(7),
        border: Border.all(
          color: color.withOpacity(.10),
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Container(
            width: 29,
            height: 29,
            decoration: BoxDecoration(
              color: color.withOpacity(.08),
              borderRadius: BorderRadius.circular(6),
            ),
            child: Icon(
              icon,
              size: 14,
              color: color,
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title.toUpperCase(),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontFamily: kFontBold,
                    fontSize: _labelSize(responsive) - .5,
                    letterSpacing: .35,
                    color: const Color(0xFF8994A6),
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  _value(value),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontFamily: kFontMedium,
                    fontSize: _valueSize(responsive),
                    height: 1.2,
                    color: const Color(0xFF344054),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ============================================================
  // RESPONSIVE ANSWERS
  // ============================================================

  Widget _responsiveAnswers(
    ScreenSizeHelper responsive,
    List<Widget> children,
  ) {
    if (responsive.isMobile) {
      return Column(
        children: List.generate(
          children.length,
          (index) {
            return Padding(
              padding: EdgeInsets.only(
                bottom: index == children.length - 1 ? 0 : 6,
              ),
              child: children[index],
            );
          },
        ),
      );
    }

    return LayoutBuilder(
      builder: (context, constraints) {
        final gap = responsive.isTablet ? 7.0 : 8.0;

        final itemWidth = (constraints.maxWidth - gap) / 2;

        return Wrap(
          spacing: gap,
          runSpacing: gap,
          children: children.map(
            (child) {
              return SizedBox(
                width: itemWidth,
                child: child,
              );
            },
          ).toList(),
        );
      },
    );
  }

  // ============================================================
  // MEAL GRID
  // ============================================================

  Widget _mealGrid(
    ScreenSizeHelper responsive,
    List<_MealData> meals,
  ) {
    return LayoutBuilder(
      builder: (context, constraints) {
        int columns;

        if (responsive.isMobile) {
          columns = 1;
        } else if (responsive.isTablet) {
          columns = 2;
        } else {
          columns = 3;
        }

        const gap = 7.0;

        final itemWidth =
            (constraints.maxWidth - ((columns - 1) * gap)) / columns;

        return Wrap(
          spacing: gap,
          runSpacing: gap,
          children: meals.map(
            (meal) {
              return SizedBox(
                width: itemWidth,
                child: _mealCard(
                  meal,
                  responsive,
                ),
              );
            },
          ).toList(),
        );
      },
    );
  }

  Widget _mealCard(
    _MealData meal,
    ScreenSizeHelper responsive,
  ) {
    return Container(
      constraints: const BoxConstraints(
        minHeight: 55,
      ),
      padding: const EdgeInsets.all(7),
      decoration: BoxDecoration(
        color: const Color(0xFFFFFBF2),
        borderRadius: BorderRadius.circular(7),
        border: Border.all(
          color: const Color(0xFFF1E4C5),
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Container(
            width: 28,
            height: 28,
            decoration: BoxDecoration(
              color: const Color(0xFFFFF0C7),
              borderRadius: BorderRadius.circular(6),
            ),
            child: Icon(
              meal.icon,
              size: 13,
              color: const Color(0xFFC78300),
            ),
          ),
          const SizedBox(width: 7),
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  meal.title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontFamily: kFontBold,
                    fontSize: _labelSize(responsive),
                    color: const Color(0xFF7A5600),
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  _value(meal.value),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontFamily: kFontMedium,
                    fontSize: _valueSize(responsive) - 1,
                    height: 1.2,
                    color: const Color(0xFF5F6368),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ============================================================
  // MINI TITLE
  // ============================================================

  Widget _sectionMiniTitle(
    String title,
    ScreenSizeHelper responsive,
  ) {
    return Row(
      children: [
        Container(
          width: 3,
          height: 12,
          decoration: BoxDecoration(
            color: const Color(0xFFE29A00),
            borderRadius: BorderRadius.circular(3),
          ),
        ),
        const SizedBox(width: 6),
        Text(
          title,
          style: TextStyle(
            fontFamily: kFontBold,
            fontSize: _labelSize(responsive),
            letterSpacing: .4,
            color: const Color(0xFF667085),
          ),
        ),
      ],
    );
  }

  // ============================================================
  // ANIMATION
  // ============================================================

  Widget _animate(
    int index,
    Widget child,
  ) {
    return TweenAnimationBuilder<double>(
      key: ValueKey(
        "evaluation_animation_$index",
      ),
      tween: Tween(
        begin: 0,
        end: 1,
      ),
      duration: Duration(
        milliseconds: 300 + (index * 35),
      ),
      curve: Curves.easeOutCubic,
      builder: (
        context,
        value,
        child,
      ) {
        return Opacity(
          opacity: value,
          child: Transform.translate(
            offset: Offset(
              0,
              8 * (1 - value),
            ),
            child: child,
          ),
        );
      },
      child: child,
    );
  }

  // ============================================================
  // VALUE HELPERS
  // ============================================================

  String _value(dynamic value) {
    if (value == null) {
      return "--";
    }

    String text = value.toString().trim();

    if (text.isEmpty ||
        text.toLowerCase() == "null" ||
        text.toLowerCase() == "n/a") {
      return "--";
    }

    // Convert:
    // ["Autoimmune Diseases"]
    // =>
    // Autoimmune Diseases

    if (text.startsWith("[") && text.endsWith("]")) {
      try {
        final decoded = jsonDecode(text);

        if (decoded is List) {
          final values = decoded
              .map(
                (item) => item.toString().trim(),
              )
              .where(
                (item) => item.isNotEmpty && item.toLowerCase() != "null",
              )
              .toList();

          return values.join(", ");
        }
      } catch (_) {}
    }

    text = text.replaceAll(
      RegExp(r"""^["']|["']$"""),
      '',
    );

    return text;
  }

  String _combine(
    String? first,
    String? second,
  ) {
    final a = _value(first);
    final b = _value(second);

    if (a == "--" && b == "--") {
      return "--";
    }

    if (a == "--") {
      return b;
    }

    if (b == "--") {
      return a;
    }

    if (a.toLowerCase() == b.toLowerCase()) {
      return a;
    }

    return "$a • $b";
  }

  String _formatDate(
    String? value,
  ) {
    final text = _value(value);

    if (text == "--") {
      return "--";
    }

    try {
      return DateFormat(
        "dd MMM yyyy",
      ).format(
        DateTime.parse(text),
      );
    } catch (_) {
      return text;
    }
  }

  String _formatDateTime(
    String? value,
  ) {
    final text = _value(value);

    if (text == "--") {
      return "--";
    }

    try {
      return DateFormat(
        "dd MMM yyyy, hh:mm a",
      ).format(
        DateTime.parse(text),
      );
    } catch (_) {
      return text;
    }
  }
}

// ============================================================
// MEAL MODEL
// ============================================================

class _MealData {
  final String title;
  final String? value;
  final IconData icon;

  const _MealData(
    this.title,
    this.value,
    this.icon,
  );
}
