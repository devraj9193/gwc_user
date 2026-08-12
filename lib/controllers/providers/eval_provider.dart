import 'dart:convert';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:gwc_customer_web/utils/api_urls.dart';
import 'package:http/http.dart' as http;
import 'package:image_picker/image_picker.dart';

import '../../model/evaluation_from_models/get_evaluation_model/child_get_evaluation_data_model.dart';
import '../../model/evaluation_from_models/get_evaluation_model/get_evaluationdata_model.dart';
import '../../model/success_message_model.dart';
import '../../new_screens/eval_screens/widgets/check_box_settings.dart';
import '../../screens/dashboard_screen.dart';
import '../../utils/app_config.dart';
import '../../utils/common_utils.dart';
import '../../utils/navigation_helper.dart';
import '../../utils/network_service.dart';
import '../../utils/opacity_to_alpha.dart';
import '../../widgets/constants.dart';
import '../../widgets/widgets.dart';
import '../models/error_model.dart';
import '../models/eval_models/eval_answers_model.dart';
import '../models/eval_models/pincode_model.dart';
import 'package:gwc_customer_web/widgets/dart_extensions.dart';

enum LoadingType { evalAnswers, pinCode, submitEval }

class EvalProvider extends ChangeNotifier {
  final pref = AppConfig().preferences;
  final String otherText = "Other";

  final Set<LoadingType> _loadingTypes = {};

  // -------------------- LOADING --------------------

  bool isLoading(LoadingType type) => _loadingTypes.contains(type);

  void _setLoading(LoadingType type, bool value) {
    value ? _loadingTypes.add(type) : _loadingTypes.remove(type);
    notifyListeners();
  }

  User? userDetails;

  Future<void> loadUser() async {
    final userString = pref?.getString(AppConfig().userDetails);

    if (userString != null) {
      final userMap = jsonDecode(userString);

      userDetails = User.fromJson(userMap);

      debugPrint("GENDER : ${userDetails?.gender}");
      debugPrint(
        "CHECK : ${(userDetails?.gender ?? "").trim().toLowerCase()}",
      );

      notifyListeners();
    }
  }

  bool get isMale => (userDetails?.gender ?? "").trim().toLowerCase() == "male";

  // ======== Evaluation Data ========
  ChildGetEvaluationDataModel? getEvalDetails;
  ErrorModel? errorModel;

  Future<void> fetchEvaluationData(BuildContext context) async {
    _setLoading(LoadingType.evalAnswers, true);
    try {
      final response = await NetworkService.get(GwcApi.getEvaluationDataUrl());

      if (response['status'].toString() == '200') {
        final model = GetEvaluationDataModel.fromJson(response);
        getEvalDetails = model.data;
        _populatePersonalInfo();
      } else {
        errorModel = ErrorModel.fromJson(response);
      }
    } catch (e, s) {
      debugPrint("❌ Error fetching evaluation data: $e\n$s");
      errorModel = ErrorModel(
        status: "0",
        message: "Something went wrong. Please try again.",
      );
    } finally {
      _setLoading(LoadingType.evalAnswers, false);
    }
  }

  void _populatePersonalInfo() {
    final user = getEvalDetails?.patient?.user;
    final patient = getEvalDetails?.patient;
    final model = getEvalDetails;

    /// Personal Details
    fNameController.text = user?.fname ?? '';
    lNameController.text = user?.lname ?? '';
    mobileController.text = user?.phone ?? '';
    emailController.text = user?.email ?? '';
    ageController.text = user?.age ?? '';
    professionController.text = user?.profession ?? '';
    maritalStatus =
        SafeString().capitalizeFirst(patient?.maritalStatus.toString() ?? '');
    gender = SafeString().capitalizeFirst(user?.gender.toString() ?? '');
    address1Controller.text = user?.address ?? '';
    address2Controller.text = patient?.address2 ?? '';
    stateController.text = patient?.state ?? '';
    cityController.text = patient?.city ?? '';
    countryController.text = patient?.country ?? '';
    pinCodeController.text = user?.pincode ?? '';

    /// Health Details
    weightController.text = model?.weight ?? '';
    heightText = model?.height ?? '';
    if (model?.dateOfBirth != null &&
        model?.dateOfBirth != "null" &&
        model!.dateOfBirth!.isNotEmpty) {
      dobController.text = model.dateOfBirth ?? '';
    }
    if (model?.timeOfBirth != null &&
        model?.timeOfBirth != "null" &&
        model!.timeOfBirth!.isNotEmpty) {
      dateOfTime = model.timeOfBirth ?? '';
    }
    if (heightText.isNotEmpty) {
      ft = int.tryParse(heightText.split(".").first) ?? -1;
      inches = int.tryParse(heightText.split(".").last) ?? -1;
    }
    healController.text = model?.healthProblem ?? '';
    selectedHealthCheckBox1
        .addAll(List.from(jsonDecode(model?.listProblems ?? '')));
    selectedHealthCheckBox1 = List.from(
        (selectedHealthCheckBox1.first.split(',') as List)
            .map((e) => e)
            .toList());
    for (var element in healthCheckBox1) {
      if (selectedHealthCheckBox1
          .any((element1) => element1 == element.title)) {
        element.value = true;
      }
    }
    checkbox1OtherController.text = model?.listProblemsOther ?? '';
    selectedHealthCheckBox2
        .addAll(List.from(jsonDecode(model?.listBodyIssues ?? '')));
    selectedHealthCheckBox2 = List.from(
        (selectedHealthCheckBox2.first.split(',') as List)
            .map((e) => e)
            .toList());
    for (var element in healthCheckBox2) {
      if (selectedHealthCheckBox2
          .any((element1) => element1 == element.title)) {
        element.value = true;
      }
    }
    tongueCoatingRadio = model?.tongueCoating ?? '';
    tongueCoatingController.text = model?.tongueCoatingOther ?? '';
    List selectedUrinFrequencyList = [];
    selectedUrinFrequencyList
        .addAll(List.from(jsonDecode(model?.anyUrinationIssue ?? '')));
    selectedUrinFrequencyList = List.from(
        (selectedUrinFrequencyList[0].split(',') as List)
            .map((e) => e)
            .toList());
    urinationValue = selectedUrinFrequencyList.first;
    List selectedUrinColorList = [];
    selectedUrinColorList
        .addAll(List.from(jsonDecode(model?.urineColor ?? '')));
    selectedUrinColorList = List.from(
        (selectedUrinColorList[0].split(',') as List).map((e) => e).toList());
    urineColorValue = selectedUrinColorList.first;
    urinColorController.text = model?.urineColorOther ?? '';
    selectedUrinSmellList
        .addAll(List.from(jsonDecode(model?.urineSmell ?? '')));
    selectedUrinSmellList = List.from(
        (selectedUrinSmellList[0].split(',') as List).map((e) => e).toList());
    for (var element in urinSmellList) {
      if (selectedUrinSmellList.any((element1) => element1 == element.title)) {
        element.value = true;
      }
      if (selectedUrinSmellList.any((element) => element == otherText)) {
        urinSmellOtherSelected = true;
      }
    }
    urinSmellController.text = model?.urineSmellOther ?? '';
    urineLookLikeValue = model?.urineLookLike ?? '';
    urinLooksLikeController.text = model?.urineLookLikeOther ?? '';
    selectedStoolMatch = model?.closestStoolType ?? '';
    selectedmedicalInterventionsDoneBeforeList.addAll(
        List.from(jsonDecode(model?.anyMedicalIntervationDoneBefore ?? '')));
    selectedmedicalInterventionsDoneBeforeList = List.from(
        (selectedmedicalInterventionsDoneBeforeList[0].split(',') as List)
            .map((e) => e)
            .toList());
    for (var element in medicalInterventionsDoneBeforeList) {
      if (selectedmedicalInterventionsDoneBeforeList
          .any((element1) => element1 == element.title)) {
        element.value = true;
      }
      if (selectedmedicalInterventionsDoneBeforeList
          .any((element) => element == otherText)) {
        medicalInterventionsOtherSelected = true;
      }
    }
    medicalInterventionsDoneController.text =
        model?.anyMedicalIntervationDoneBeforeOther ?? '';
    medicationsController.text = model?.anyMedicationConsumeAtMoment ?? '';
    holisticController.text = model?.anyTherapiesHaveDoneBefore ?? '';

    /// Menstrual and sexual history Questions
    lmpController.text = model?.lmp ?? '';
    cycleLengthController.text = model?.cycleLength ?? '';
    cycleDurationController.text = model?.cycleDuration ?? '';
    colorController.text = model?.dischargeColour ?? '';
    obstetricController.text = model?.obstetricHistory ?? '';
    selectedClots = SafeString().capitalizeFirst(model?.anyClotsPresent ?? '');
    selectedCramps =
        SafeString().capitalizeFirst(model?.crampsDuringPeriods ?? '');
    selectedVaginal =
        SafeString().capitalizeFirst(model?.vaginalDischarge ?? '');
    selectedRegularity = model?.regularity ?? '';

    ///Diet Details
    customizedMealPlanSelected = model?.vegNonVegVegan ?? '';
    customizedMealPlanOther.text = model?.vegNonVegVeganOther ?? '';
    morningBeverageController.text = model?.earlyMorning ?? '';
    breakfastController.text = model?.breakfast ?? '';
    midDayBeverageController.text = model?.midDay ?? '';
    lunchController.text = model?.lunch ?? '';
    eveningBeverageController.text = model?.evening ?? '';
    dinnerController.text = model?.dinner ?? '';
    postDinnerController.text = model?.postDinner ?? '';

    ///Food habits
    digestionController.text = model?.mentionIfAnyFoodAffectsYourDigesion ?? '';
    specialDietController.text = model?.anySpecialDiet ?? '';
    foodAllergyController.text = model?.anyFoodAllergy ?? '';
    intoleranceController.text = model?.anyIntolerance ?? '';
    cravingsController.text = model?.anySevereFoodCravings ?? '';
    dislikeFoodController.text = model?.anyDislikeFood ?? '';
    glassesOfWater = model?.noGalssesDay ?? '';

    ///Life Style and Bowel Type Details
    selectedHabitCheckBoxList
        .addAll(List.from(jsonDecode(model?.anyHabbitOrAddiction ?? '')));
    selectedHabitCheckBoxList = List.from(
        (selectedHabitCheckBoxList[0].split(',') as List)
            .map((e) => e)
            .toList());
    for (var element in habitCheckBox) {
      if (selectedHabitCheckBoxList
          .any((element1) => element1 == element.title)) {
        element.value = true;
      }
      if (selectedHabitCheckBoxList.any(
          (element) => element.toString().toLowerCase().contains("other"))) {
        habitOtherSelected = true;
      }
    }
    habitOtherController.text = model?.anyHabbitOrAddictionOther ?? '';
    mealPreferenceController.text = model?.afterMealPreferenceOther ?? '';
    mealPreferenceSelected = model?.afterMealPreference ?? '';
    hungerPatternController.text = model?.hungerPatternOther ?? '';
    hungerPatternSelected = model?.hungerPattern ?? '';
    bowelPatternSelected = model?.bowelPattern ?? '';
    bowelPatternController.text = model?.bowelPatternOther ?? '';

    if (isMale) {
      selectedMaleActive = model?.sexuallyActive?.capitalize() ?? '';
    } else {
      selectedFemaleActive = model?.sexuallyActive?.capitalize() ?? '';
    }

    if (isMale) {
      selectedMaleDrive = model?.sexualDrive ?? '';
    } else {
      selectedFemaleDrive = model?.sexualDrive ?? '';
    }

    ///female questions answer
    coitusPainController.text = model?.coitusPainBloatingGas ?? '';
    painCoitusController.text = model?.coitusPain ?? '';
    coitusBurningSensation.text = model?.coitusBurningSensation ?? '';
    coitusLethargyDullness.text = model?.coitusLethargyDullness ?? "";
    coitusFrequentInfections.text = model?.coitusFrequentInfections ?? '';

    ///male questions answer
    selectedLibido = model?.libidoErectionQuality ?? '';
    selectedEjaculation = model?.ejaculationIssue ?? '';
    painBurningPostCoitus.text = model?.painBurningPostCoitus ?? '';
    libidoController.text = model?.lowLibidoSymptoms ?? '';
    stressController.text = model?.abdominalPelvicHeaviness ?? '';

    ///Report
    final jsonString = model?.medicalReport ?? '';

    if (jsonString.isNotEmpty) {
      try {
        List<dynamic> list = jsonDecode(jsonString);
        print("report list: $list ${list.length}");
        if (list.isNotEmpty) {
          list.forEach((element) {
            print(element);
            showMedicalReport.add(element.toString());
          });
        }
      } catch (e) {
        print("Error parsing medicalReport JSON: $e");
      }
    } else {
      print("No medicalReport data available");
    }
  }

  int getInitialFormPage() {
    // 0-based index: 0=personal, 1=health, 2=diet, 3=food habit, 4=lifestyle, 5=lastPage(new)
    if (professionController.text.isEmpty) {
      return 0;
    }
    if (weightController.text.isEmpty || healController.text.isEmpty) {
      return 1;
    }
    if (customizedMealPlanSelected.isEmpty ||
        breakfastController.text.isEmpty) {
      return 2;
    }
    if (digestionController.text.isEmpty ||
        specialDietController.text.isEmpty) {
      return 3;
    }
    if (mealPreferenceSelected.isEmpty || bowelPatternSelected.isEmpty) {
      return 4;
    }
    // If everything above is filled, show the last page
    return 0;
  }

  // ======== Country Details ========
  Future<void> fetchCountryDetails(BuildContext context,
      {required String pinCode}) async {
    _setLoading(LoadingType.pinCode, true);
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => Center(
        child: Container(
          width: 70,
          height: 70,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(10),
            color: gWhiteColor,
            boxShadow: [
              BoxShadow(
                  blurRadius: 2,
                  color: gGreyColor.withAlpha(AlphaHelper.fromOpacity(0.5)))
            ],
          ),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: buildCircularIndicator(),
          ),
        ),
      ),
    );

    try {
      final res = await NetworkService.get(
        GwcApi.getPinCodeFormApiUrl(pinCode),
      );

      if (res['response']['Status'].toString().toLowerCase() == "success") {
        final model = PinCodeModel.fromJson(res);
        final post = model.response?.postOffice?.first;
        stateController.text = post?.state ?? '';
        cityController.text = post?.district ?? '';
        countryController.text = post?.country ?? '';
      } else {
        AppConfig().showSnackbar(
          context,
          "No Data or Invalid Pincode",
          isError: true,
          bottomPadding: 100,
        );
      }
    } catch (e) {
      debugPrint("❌ Error fetching country details: $e");
      AppConfig().showSnackbar(
          context, "Something went wrong. Please try again.",
          isError: true);
    }

    Navigator.pop(context); // close loader
    _setLoading(LoadingType.pinCode, false);
  }

  // ======== Personal Info Controllers ========
  final fNameController = TextEditingController();
  final lNameController = TextEditingController();
  final ageController = TextEditingController();
  final address1Controller = TextEditingController();
  final address2Controller = TextEditingController();
  final emailController = TextEditingController();
  final professionController = TextEditingController();
  final mobileController = TextEditingController();
  final cityController = TextEditingController();
  final stateController = TextEditingController();
  final countryController = TextEditingController();
  final pinCodeController = TextEditingController();
  String maritalStatus = "";
  String gender = "";
  String? dateOfTime;
  final dobController = TextEditingController();

  // ======== Health Info Controllers ========
  final weightController = TextEditingController();
  int ft = -1;
  int inches = -1;
  String heightText = '';
  final healController = TextEditingController();
  final conditionController = TextEditingController();
  final checkbox1OtherController = TextEditingController();
  final goToBedController = TextEditingController();
  final wakeUpController = TextEditingController();
  final exerciseController = TextEditingController();
  final stoolsController = TextEditingController();
  final symptomsController = TextEditingController();
  final tongueCoatingController = TextEditingController();
  final urinColorController = TextEditingController();
  final urinSmellController = TextEditingController();
  final urinLooksLikeController = TextEditingController();
  final medicalInterventionsDoneController = TextEditingController();
  final medicationsController = TextEditingController();
  final holisticController = TextEditingController();

  String tongueCoatingRadio = "";
  String urinationValue = "";
  String urineColorValue = "";
  String urineLookLikeValue = "";
  String selectedStoolMatch = '';
  List selectedUrinSmellList = [];
  bool urinSmellOtherSelected = false;
  bool medicalInterventionsOtherSelected = false;
  List selectedmedicalInterventionsDoneBeforeList = [];

  // ======== Menstrual and sexual history Questions ========== //
  final lmpController = TextEditingController();
  final cycleLengthController = TextEditingController();
  final cycleDurationController = TextEditingController();
  final colorController = TextEditingController();
  final obstetricController = TextEditingController();
  String selectedClots = "";
  String selectedCramps = "";
  String selectedVaginal = "";
  String selectedRegularity = "";

  // ======== Diet Info Controllers ========
  String customizedMealPlanSelected = "";
  TextEditingController customizedMealPlanOther = TextEditingController();
  TextEditingController morningBeverageController = TextEditingController();
  TextEditingController breakfastController = TextEditingController();
  TextEditingController midDayBeverageController = TextEditingController();
  TextEditingController lunchController = TextEditingController();
  TextEditingController eveningBeverageController = TextEditingController();
  TextEditingController dinnerController = TextEditingController();
  TextEditingController postDinnerController = TextEditingController();

  // ======== Food Habits Info Controllers ========
  TextEditingController digestionController = TextEditingController();
  TextEditingController specialDietController = TextEditingController();
  TextEditingController foodAllergyController = TextEditingController();
  TextEditingController intoleranceController = TextEditingController();
  TextEditingController cravingsController = TextEditingController();
  TextEditingController dislikeFoodController = TextEditingController();
  String glassesOfWater = "";

  // ======== Bowel Type Info Controllers ========
  String mealPreferenceSelected = "";
  String hungerPatternSelected = "";
  String bowelPatternSelected = "";
  final mealPreferenceController = TextEditingController();
  final hungerPatternController = TextEditingController();
  final bowelPatternController = TextEditingController();

  // ======== Female sexual history questions ========
  String selectedFemaleActive = "";
  final coitusPainController = TextEditingController();
  final painCoitusController = TextEditingController();
  final coitusBurningSensation = TextEditingController();
  final coitusLethargyDullness = TextEditingController();
  final coitusFrequentInfections = TextEditingController();
  String selectedFemaleDrive = '';

  // ======== Male sexual history questions ========
  String selectedMaleActive = "";
  final painBurningPostCoitus = TextEditingController();
  final libidoController = TextEditingController();
  final stressController = TextEditingController();
  String selectedMaleDrive = '';
  String selectedLibido = '';
  String selectedEjaculation = '';

  // ======== Life Style Info Controllers ========
  bool habitOtherSelected = false;
  List selectedHabitCheckBoxList = [];
  final habitOtherController = TextEditingController();

  // ======== Report Controllers ==========
  List showMedicalReport = [];

  // ======== CheckBox Settings ========
  final healthCheckBox1 = <CheckBoxSettings>[
    CheckBoxSettings(title: "Autoimmune Diseases"),
    CheckBoxSettings(title: "Endocrine Diseases (Thyroid/Diabetes/PCOS)"),
    CheckBoxSettings(
        title:
            "Heart Diseases (Palpitations/Low Blood Pressure/High Blood Pressure)"),
    CheckBoxSettings(title: "Renal/Kidney Diseases (Kidney Stones)"),
    CheckBoxSettings(
        title: "Liver Diseases (Cirrhosis/Fatty Liver/Hepatitis/Jaundice)"),
    CheckBoxSettings(
        title:
            "Neurological Diseases (Seizures/Fits/Convulsions/Headache/Migraine/Vertigo)"),
    CheckBoxSettings(
        title:
            "Digestive Diseases (Hernia/Hemorrhoids/Piles/Indigestion/Gall Stone/Pancreatitis/Irritable Bowel Syndrome)"),
    CheckBoxSettings(
        title:
            "Skin Diseases (Psoriasis/Acne/Eczema/Herpes,/Skin Allergies/Dandruff/Rashes)"),
    CheckBoxSettings(
        title:
            "Respiratory Diseases (Asthama/Allergic bronchitis/Rhinitis/Sinusitis/Frequent Cold, Cough & Fever/Tonsillitis/Wheezing)"),
    CheckBoxSettings(
        title:
            "Reproductive Diseases (PCOD/Infertility/MenstrualDisorders/Heavy or Scanty Period Bleeding/Increased or Decreased Sexual Drive/Painful Periods /Irregular Cycles)"),
    CheckBoxSettings(
        title:
            "Skeletal Muscle Disorders (Muscular Dystrophy/Rheumatoid Arthritis/Arthritis/Spondylitis/Loss ofMuscle Mass)"),
    CheckBoxSettings(
        title:
            "Psychological/Psychiatric Issues (Depression,Anxiety, OCD, ADHD, Mood Disorders, Schizophrenia,Personality Disorders, Eating Disorders)"),
    CheckBoxSettings(title: "None Of The Above"),
    CheckBoxSettings(title: "Other:"),
  ];
  List<String> selectedHealthCheckBox1 = [];

  final healthCheckBox2 = <CheckBoxSettings>[
    CheckBoxSettings(title: "Body Odor"),
    CheckBoxSettings(title: "Dry Mouth"),
    CheckBoxSettings(title: "Severe Thirst"),
    CheckBoxSettings(title: "Severe Sweet Cravings In The Evening/Night"),
    CheckBoxSettings(title: "Astringent/Pungent/Sour Taste In The Mouth"),
    CheckBoxSettings(title: "Burning Sensation In Your Chest"),
    CheckBoxSettings(title: "Heavy Stomach"),
    CheckBoxSettings(title: "Acid Reflux/Belching/Acidic Regurgitation"),
    CheckBoxSettings(title: "Bad Breathe"),
    CheckBoxSettings(title: "Sweet/Salty/Sour Taste In Your Mouth"),
    CheckBoxSettings(title: "Severe Sweet Craving During the Day"),
    CheckBoxSettings(title: "Dryness In The Mouth Inspite Of Salivatio"),
    CheckBoxSettings(title: "Mood Swings"),
    CheckBoxSettings(title: "Chronic Fatigue or Low Energy Levels"),
    CheckBoxSettings(title: "Insomnia"),
    CheckBoxSettings(title: "Frequent Head/Body Aches"),
    CheckBoxSettings(title: "Gurgling Noise In Your Tummy"),
    CheckBoxSettings(title: "Hypersalivation While Feeling Nauseous"),
    CheckBoxSettings(
        title: "Cannot Start My Day Without A Hot Beverage Once I'm Up"),
    CheckBoxSettings(title: "Gas & Bloating"),
    CheckBoxSettings(title: "Constipation"),
    CheckBoxSettings(title: "Low Immunity/ Falling Ill Frequently"),
    CheckBoxSettings(title: "Inflamation"),
    CheckBoxSettings(title: "Muscle Cramps & Pain"),
    CheckBoxSettings(title: "Acne/Skin Breakouts/Boils"),
    CheckBoxSettings(title: "PMS(Women Only)"),
    CheckBoxSettings(title: "Heaviness"),
    CheckBoxSettings(title: "Lack Of Energy Or Lethargy"),
    CheckBoxSettings(title: "Loss Of Appetite"),
    CheckBoxSettings(title: "Increased Salivation"),
    CheckBoxSettings(title: "Profuse Sweating"),
    CheckBoxSettings(title: "Loss Of Taste"),
    CheckBoxSettings(title: "Nausea Or Vomiting"),
    CheckBoxSettings(title: "Metallic Or Bitter Taste"),
    CheckBoxSettings(title: "Weight Loss"),
    CheckBoxSettings(title: "Weight Gain"),
    CheckBoxSettings(title: "Burping"),
    CheckBoxSettings(
        title:
            "Sour Regurgitation/ Food Regurgitation (Food Coming back to your mouth)"),
    CheckBoxSettings(title: "Burning while passing urine"),
    CheckBoxSettings(title: "None Of The Above"),
  ];
  List<String> selectedHealthCheckBox2 = [];

  final tongueCoating = [
    "Clear",
    "Coated with white layer",
    "Coated with yellow layer",
    "Coated with black layer",
    "Other",
  ];

  final urination = [
    "Increased",
    "Decreased",
    "No Change",
  ];

  final urineColor = ['Yellow', 'Dark Yellow', 'Other'];

  final urineLookLike = ['Clear/Transparent', 'Foggy/cloudy', 'Other'];

  final urinSmellList = [
    CheckBoxSettings(title: "Normal urine odour"),
    CheckBoxSettings(title: "Fruity"),
    CheckBoxSettings(title: "Ammonia"),
    CheckBoxSettings(title: "Other:"),
  ];

  final medicalInterventionsDoneBeforeList = [
    CheckBoxSettings(title: "Surgery"),
    CheckBoxSettings(title: "Stents"),
    CheckBoxSettings(title: "Implants"),
    CheckBoxSettings(title: "None"),
    CheckBoxSettings(title: "Other:"),
  ];

  final menstrualList = [
    "Yes",
    "No",
  ];

  final libidoList = [
    "Stable",
    'Excessive',
    "Weak",
  ];

  final sexualDriveList = [
    "High",
    'Moderate',
    "Low",
    'Fluctuating',
  ];

  final regularityList = [
    "Regular",
    "Irregular",
  ];

  final customizedMeal = [
    "Veg",
    "Non-Veg",
    "Ovo-Vegetarian",
    "Vegan",
    "Others",
  ];

  final glassesOfWaterList = ["1-2", "3-4", "6-8", "9+"];

  final habitCheckBox = [
    CheckBoxSettings(title: "Alcohol"),
    CheckBoxSettings(title: "Smoking"),
    CheckBoxSettings(title: "Coffee"),
    CheckBoxSettings(title: "Tea"),
    CheckBoxSettings(title: "Soft Drinks/Carbonated Drinks"),
    CheckBoxSettings(title: "Drugs"),
    CheckBoxSettings(title: "None"),
  ];

  final mealPreferenceList = [
    "To eat something sweet within 2 hrs of having food.",
    "To have something bitter or astringent within an hour of having food",
    "Other"
  ];

  final hungerPatternList = [
    "Intense, however, tend to eat small or large portions which differ. Also tend to eat frequently, like every 2hrs than eat large meals.",
    "Intense and prefer to eat large meals when i eat. The gaps between meals may be long or short",
    "Not so intense. Tend to eat small portions when hungry. I am fine with long, unpredictable gaps between my meals.",
    "Other"
  ];

  final bowelPatternList = [
    "I sometimes have soft stools and/or sometimes constipated dry stools",
    "I have soft well formed and/or watery stools",
    "I am usually constipated with either well formed stools or hard stools",
    "Other"
  ];

  // ======== Checkbox Handlers ========
  void handleCheckBoxChange(String from, CheckBoxSettings item, bool value) {
    switch (from) {
      case 'health1':
        _updateHealth1(item, value);
        break;
      case 'health2':
        _updateHealth2(item, value);
        break;
      case 'smell':
        _updateSmell(item, value);
        break;
      case 'interventions':
        _updateInterventions(item, value);
        break;
      case 'habit':
        _updateHabits(item, value);
        break;
    }
    notifyListeners();
  }

  void _updateHealth1(CheckBoxSettings item, bool value) {
    final noneTitle = "None Of The Above";

    if (item.title == noneTitle) {
      if (value) {
        // select only None
        selectedHealthCheckBox1 = [noneTitle];
        for (var e in healthCheckBox1) {
          e.value = e.title == noneTitle;
        }
      } else {
        // unselect None
        selectedHealthCheckBox1.remove(noneTitle);
        item.value = false;
      }
      return;
    }

    // If None was selected earlier → remove it
    if (selectedHealthCheckBox1.contains(noneTitle)) {
      selectedHealthCheckBox1.remove(noneTitle);
      healthCheckBox1.firstWhere((e) => e.title == noneTitle).value = false;
    }

    // Toggle normal item
    item.value = value;
    value
        ? selectedHealthCheckBox1.add(item.title!)
        : selectedHealthCheckBox1.remove(item.title!);
  }

  void _updateHealth2(CheckBoxSettings item, bool value) {
    final noneTitle = "None Of The Above";

    if (item.title == noneTitle) {
      if (value) {
        selectedHealthCheckBox2 = [noneTitle];
        for (var e in healthCheckBox2) {
          e.value = e.title == noneTitle;
        }
      } else {
        selectedHealthCheckBox2.remove(noneTitle);
        item.value = false;
      }
      return;
    }

    if (selectedHealthCheckBox2.contains(noneTitle)) {
      selectedHealthCheckBox2.remove(noneTitle);
      healthCheckBox2.firstWhere((e) => e.title == noneTitle).value = false;
    }

    item.value = value;
    value
        ? selectedHealthCheckBox2.add(item.title!)
        : selectedHealthCheckBox2.remove(item.title!);
  }

  void _updateSmell(CheckBoxSettings item, bool value) {
    item.value = value;
    value
        ? selectedUrinSmellList.add(item.title!)
        : selectedUrinSmellList.remove(item.title!);
  }

  void _updateInterventions(CheckBoxSettings item, bool value) {
    final otherTitle = "Other:";

    if (item.title == otherTitle) {
      if (value) {
        selectedmedicalInterventionsDoneBeforeList = [otherTitle];
        medicalInterventionsOtherSelected = true;
        for (var e in medicalInterventionsDoneBeforeList) {
          e.value = e.title == otherTitle;
        }
      } else {
        selectedmedicalInterventionsDoneBeforeList.remove(otherTitle);
        medicalInterventionsOtherSelected = false;
        item.value = false;
      }
      return;
    }

    // remove Other if already selected
    if (selectedmedicalInterventionsDoneBeforeList.contains(otherTitle)) {
      selectedmedicalInterventionsDoneBeforeList.remove(otherTitle);
      medicalInterventionsDoneBeforeList
          .firstWhere((e) => e.title == otherTitle)
          .value = false;
      medicalInterventionsOtherSelected = false;
    }

    item.value = value;
    value
        ? selectedmedicalInterventionsDoneBeforeList.add(item.title!)
        : selectedmedicalInterventionsDoneBeforeList.remove(item.title!);
  }

  void _updateHabits(CheckBoxSettings item, bool value) {
    final noneTitle = "None";

    if (item.title == noneTitle) {
      if (value) {
        selectedHabitCheckBoxList = [noneTitle];
        for (var e in habitCheckBox) {
          e.value = e.title == noneTitle;
        }
      } else {
        selectedHabitCheckBoxList.remove(noneTitle);
        item.value = false;
      }
      return;
    }

    if (selectedHabitCheckBoxList.contains(noneTitle)) {
      selectedHabitCheckBoxList.remove(noneTitle);
      habitCheckBox.firstWhere((e) => e.title == noneTitle).value = false;
    }

    item.value = value;
    value
        ? selectedHabitCheckBoxList.add(item.title!)
        : selectedHabitCheckBoxList.remove(item.title!);
  }

  // ======== Submit Eval ========
  Future<bool> submitEvaluationForm(BuildContext context,
      Map<dynamic, dynamic> form, List<PlatformFile>? medicalReports) async {
    _setLoading(LoadingType.submitEval, true);

    final headers = {
      "Authorization": NetworkService.getHeaderToken().toString(),
      "Accept": "application/json",
    };

    try {
      final request = http.MultipartRequest(
        'POST',
        Uri.parse(GwcApi.submitEvaluationFormUrl()),
      );

      request.headers.addAll(headers);

      /// 🔹 Attach files (WEB + MOBILE SAFE)
      /// 🔹 Attach files (WEB + MOBILE SAFE)
      if (medicalReports != null && medicalReports.isNotEmpty) {
        for (final file in medicalReports) {
          /// WEB
          if (kIsWeb) {
            if (file.bytes != null) {
              request.files.add(
                http.MultipartFile.fromBytes(
                  'medical_report[]',
                  file.bytes!,
                  filename: file.name,
                ),
              );
            }
          }

          /// MOBILE
          else {
            if (file.path != null) {
              request.files.add(
                await http.MultipartFile.fromPath(
                  'medical_report[]',
                  file.path!,
                  filename: file.name,
                ),
              );
            }
          }
        }
      }

      /// 🔹 Attach form fields
      form.forEach((key, value) {
        if (value != null) {
          request.fields[key] = value.toString();
        }
      });

      /// 🔹 Send request
      final streamedResponse = await request.send().timeout(
            const Duration(seconds: 50),
          );

      final response = await http.Response.fromStream(streamedResponse);
      final res = jsonDecode(response.body);

      if (response.statusCode == 200 && res['status'].toString() == '200') {
        final result = SuccessMessageModel.fromJson(res);

        AppConfig().showSnackbar(
          context,
          result.errorMsg ?? 'Submitted successfully',
          isError: false,
        );
        return true;
      } else if (response.statusCode == 500) {
        AppConfig().showSnackbar(
          context,
          AppConfig.oopsMessage,
          isError: true,
        );
        return false;
      } else {
        AppConfig().showSnackbar(
          context,
          res['message'] ?? 'Something went wrong',
          isError: true,
        );
        return false;
      }
    } catch (e) {
      debugPrint('Submit Eval Error: $e');
      AppConfig().showSnackbar(
        context,
        'Submission failed. Please try again.',
        isError: true,
      );
      return false;
    } finally {
      _setLoading(LoadingType.submitEval, false);
    }
  }
}
