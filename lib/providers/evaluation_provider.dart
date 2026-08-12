import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:gwc_customer_web/utils/navigation_helper.dart';
import 'package:http/http.dart' as http;
import 'package:file_picker/file_picker.dart';
import 'package:intl/intl.dart';

import '../../model/error_model.dart';
import '../../utils/app_config.dart';
import '../model/dashboard_model/report_upload_model/report_upload_model.dart';
import '../model/evaluation_from_models/get_country_details_model.dart';
import '../model/evaluation_from_models/get_evaluation_model/child_get_evaluation_data_model.dart';
import '../model/evaluation_from_models/get_evaluation_model/get_evaluationdata_model.dart';
import '../screens/dashboard_screen.dart';
import '../screens/evalution_form/check_box_settings.dart';
import '../utils/api_urls.dart';
import '../utils/network_service.dart';
import '../widgets/widgets.dart';
import 'package:gwc_customer_web/widgets/dart_extensions.dart';

enum LoadingType { getEval, getCountry, submitEval }

class EvaluationProvider extends ChangeNotifier {
  final pref = AppConfig().preferences;
  String emptyStringMsg = AppConfig().emptyStringMsg;
  final String otherText = "Other";

  // ======== Loading states ========
  bool isGetEval = false;
  bool isGetCountry = false;
  bool isSubmitEval = false;

  void setLoading(bool value, {required LoadingType type}) {
    switch (type) {
      case LoadingType.getEval:
        isGetEval = value;
        break;
      case LoadingType.getCountry:
        isGetCountry = value;
        break;
      case LoadingType.submitEval:
        isSubmitEval = value;
        break;
    }
    WidgetsBinding.instance.addPostFrameCallback((_) {
      notifyListeners();
    });
  }

  // ======== Validators ========
  String? validateName(String? value, String field) {
    if (value == null || value.trim().isEmpty) return 'Please enter $field';
    if (!RegExp(r'^[a-zA-Z ]+$').hasMatch(value))
      return 'Please enter valid $field';
    return null;
  }

  String? validateEmail(String? value) {
    if (value == null || value.trim().isEmpty) return 'Please enter Email';
    if (!RegExp(r'^[\w-.]+@([\w-]+\.)+[\w-]{2,4}$').hasMatch(value))
      return 'Please enter valid Email';
    return null;
  }

  String? validatePhone(String? value) {
    if (value == null || value.trim().isEmpty) return 'Please enter Phone';
    if (!RegExp(r'^[6-9]\d{9}$').hasMatch(value))
      return 'Please enter valid Mobile';
    return null;
  }

  String? validateAge(String? value) {
    if (value == null || value.isEmpty) return 'Please enter Age';
    final age = int.tryParse(value);
    if (age == null || age < 10 || age >= 100)
      return 'Age should be between 10 and 99';
    return null;
  }

  String? validateRequired(String? value, String field, {int minLength = 1}) {
    if (value == null || value.trim().isEmpty) return 'Please enter $field';
    if (value.length < minLength) return 'Please enter valid $field';
    return null;
  }

  String? validateCityStateCountry(String? value, String field) {
    if (value == null || value.trim().isEmpty) return 'Please enter $field';
    if (!RegExp(r'^[a-zA-Z ]+$').hasMatch(value))
      return 'Please enter valid $field';
    return null;
  }

  String? validatePinCode(String? value) {
    if (value == null || value.isEmpty) return 'Please enter a pincode';
    if (!RegExp(r'^[0-9]{6}$').hasMatch(value))
      return 'Pincode must be exactly 6 digits';
    return null;
  }

  // ======== Evaluation Data ========
  ChildGetEvaluationDataModel? getEvalDetails;
  ErrorModel? errorModel;

  Future<void> fetchEvaluationData(BuildContext context) async {
    setLoading(true, type: LoadingType.getEval);
    try {
      final response = await NetworkService.get(getEvaluationDataUrl);
      final Map<String, dynamic> json = response is Map<String, dynamic>
          ? response
          : jsonDecode(response.body);

      if (json['status'].toString() == '200') {
        final model = GetEvaluationDataModel.fromJson(json);
        getEvalDetails = model.data;
        _populatePersonalInfo();
      } else {
        errorModel = ErrorModel.fromJson(json);
      }
    } catch (e, s) {
      debugPrint("❌ Error fetching evaluation data: $e\n$s");
      errorModel = ErrorModel(
        status: "0",
        message: "Something went wrong. Please try again.",
      );
    } finally {
      setLoading(false, type: LoadingType.getEval);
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
    maritalStatus = patient?.maritalStatus.toString().capitalize() ?? '';
    gender = user?.gender.toString().capitalize() ?? '';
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
      dateOfBirth =
          DateFormat("dd/MM/yyyy").parse(model.dateOfBirth!);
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
  Future<void> fetchCountryDetails(
    BuildContext context, {
    required String pinCode,
    required String countryCode,
  }) async {
    setLoading(true, type: LoadingType.getCountry);
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => Center(
        child: Container(
          width: 70,
          height: 70,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(10),
            color: Colors.white,
            boxShadow: [
              BoxShadow(blurRadius: 2, color: Colors.grey.withOpacity(0.5))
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
      final response =
          await NetworkService.get("$getPinCodeFormApiUrl/$pinCode");
      final res = jsonDecode(response.body);

      if (response.statusCode == 200 &&
          res['response']['Status'].toString().toLowerCase() == "success") {
        final model = GetCountryDetailsModel.fromJson(res);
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
    setLoading(false, type: LoadingType.getCountry);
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
  DateTime? dateOfBirth;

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

  final habitCheckBox = [
    CheckBoxSettings(title: "Alcohol"),
    CheckBoxSettings(title: "Smoking"),
    CheckBoxSettings(title: "Coffee"),
    CheckBoxSettings(title: "Tea"),
    CheckBoxSettings(title: "Soft Drinks/Carbonated Drinks"),
    CheckBoxSettings(title: "Drugs"),
    CheckBoxSettings(title: "None"),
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
    final others = healthCheckBox1[12].title;
    if (item.title == others) {
      selectedHealthCheckBox1 = [item.title!];
      healthCheckBox1
          .forEach((e) => e.value = e.title == item.title ? value : false);
    } else {
      if (selectedHealthCheckBox1.contains(others)) {
        selectedHealthCheckBox1.remove(others);
        healthCheckBox1[12].value = false;
      }
      item.value = value;
      value
          ? selectedHealthCheckBox1.add(item.title!)
          : selectedHealthCheckBox1.remove(item.title!);
    }
  }

  void _updateHealth2(CheckBoxSettings item, bool value) {
    final lastTitle = healthCheckBox2.last.title;
    if (item.title == lastTitle) {
      selectedHealthCheckBox2 = [item.title!];
      healthCheckBox2
          .forEach((e) => e.value = e.title == item.title ? value : false);
    } else {
      if (selectedHealthCheckBox2.contains(lastTitle)) {
        selectedHealthCheckBox2.remove(lastTitle);
        healthCheckBox2.last.value = false;
      }
      item.value = value;
      value
          ? selectedHealthCheckBox2.add(item.title!)
          : selectedHealthCheckBox2.remove(item.title!);
    }
  }

  void _updateSmell(CheckBoxSettings item, bool value) {
    item.value = value;
    value
        ? selectedUrinSmellList.add(item.title!)
        : selectedUrinSmellList.remove(item.title!);
  }

  void _updateInterventions(CheckBoxSettings item, bool value) {
    final lastTitle = medicalInterventionsDoneBeforeList.last.title;
    if (item.title == lastTitle) {
      selectedmedicalInterventionsDoneBeforeList = [item.title!];
      medicalInterventionsOtherSelected = value;
      medicalInterventionsDoneBeforeList
          .forEach((e) => e.value = e.title == item.title ? value : false);
    } else {
      if (selectedmedicalInterventionsDoneBeforeList.contains(lastTitle)) {
        selectedmedicalInterventionsDoneBeforeList.remove(lastTitle);
        medicalInterventionsDoneBeforeList.last.value = false;
      }
      item.value = value;
      value
          ? selectedmedicalInterventionsDoneBeforeList.add(item.title!)
          : selectedmedicalInterventionsDoneBeforeList.remove(item.title!);
    }
  }

  void _updateHabits(CheckBoxSettings item, bool value) {
    final lastTitle = habitCheckBox.last.title;
    if (item.title == lastTitle) {
      selectedHabitCheckBoxList = [item.title!];
      habitOtherSelected = value;
      habitCheckBox
          .forEach((e) => e.value = e.title == item.title ? value : false);
    } else {
      if (selectedHabitCheckBoxList.contains(lastTitle)) {
        selectedHabitCheckBoxList.remove(lastTitle);
        habitCheckBox.last.value = false;
      }
      item.value = value;
      value
          ? selectedHabitCheckBoxList.add(item.title!)
          : selectedHabitCheckBoxList.remove(item.title!);
    }
  }

  // ======== Submit Eval ========
  Future<void> submitEvaluationForm(
      BuildContext context,
      Map<String, dynamic> form,
      List<PlatformFile>? medicalReports,
      PageController controller,
      {bool lastPage = false}) async {
    setLoading(true, type: LoadingType.submitEval);

    final headers = {
      "Authorization": "${NetworkService.getHeaderToken()}",
      'Accept': 'application/json',
    };

    try {
      var request = http.MultipartRequest(
        'POST',
        Uri.parse(submitEvaluationFormUrl),
      );
      request.headers.addAll(headers);

      if (medicalReports != null) {
        for (var file in medicalReports) {
          if (file.bytes != null) {
            request.files.add(
              http.MultipartFile.fromBytes(
                'medical_report[]',
                file.bytes!,
                filename: file.name,
              ),
            );
          } else if (file.path != null) {
            request.files.add(
              await http.MultipartFile.fromPath('medical_report[]', file.path!),
            );
          }
        }
      }

      form.forEach((key, value) {
        request.fields[key] = value.toString();
      });

      final streamedResponse = await request.send().timeout(const Duration(seconds: 50));
      final response = await http.Response.fromStream(streamedResponse);
      final res = jsonDecode(response.body);

      if (res['status'].toString() == '200') {
        ReportUploadModel uploadResult = ReportUploadModel.fromJson(res);
        AppConfig().showSnackbar(context, uploadResult.errorMsg ?? '', isError: false);

        // Navigate after successful submission
        if (lastPage) {
          NavigationHelper.push(context, const DashboardScreen(index: 0));
        } else {
          await controller.nextPage(
            duration: const Duration(milliseconds: 300),
            curve: Curves.linear,
          );
        }
      } else if (response.statusCode == 500) {
        AppConfig().showSnackbar(context, AppConfig.oopsMessage, isError: true);
      } else {
        AppConfig().showSnackbar(context, res['message'] ?? "Unknown error", isError: true);
      }
    } catch (e) {
      AppConfig().showSnackbar(context, e.toString(), isError: true);
    } finally {
      setLoading(false, type: LoadingType.submitEval);
    }
  }

}
