   import 'package:flutter/material.dart';

import '../model/chief_qa_model/get_chief_qa_list_model.dart';
import '../model/chief_qa_model/send_qa_model.dart';
import '../model/combined_meal_model/combined_meal_model.dart';
import '../model/combined_meal_model/new_detox_model.dart';
import '../model/combined_meal_model/new_healing_model.dart';
import '../model/combined_meal_model/new_nourish_model.dart';
import '../model/combined_meal_model/new_prep_model.dart';
import '../model/error_model.dart';
import '../screens/evalution_form/check_box_settings.dart';
import '../utils/api_urls.dart';
import '../utils/network_service.dart';

enum LoadingType {
  getMeal,
  getQA,
  submitQA,
}

class MealPlanProvider extends ChangeNotifier {
  /// Get Meal plan
  bool isMealLoading = false;
  ErrorModel? errorModel;

  NewPrepModel? prep;
  NewDetoxModel? detox;
  NewHealingModel? healing;
  NewNourishModel? nourish;

  Future<void> fetchMealPlan() async {
    setLoading(true, type: LoadingType.getMeal);

    try {
      final res = await NetworkService.get(getCombinedMealUrl);
      // debugPrint("fetchMealPlan response: $res");

      if (res['status'].toString() == '200') {
        final model = CombinedMealModel.fromJson(res);
        prep = model.prep;
        detox = model.detox;
        healing = model.healing;
        nourish = model.nourish;
        errorModel = null;
      } else {
        errorModel = ErrorModel.fromJson(res);
      }
    } catch (e) {
      debugPrint("fetchMealPlan error: $e");
      errorModel = ErrorModel(status: "0", message: e.toString());
    }

    setLoading(false, type: LoadingType.getMeal);
  }

  /// tracker func

  /// chief question get and post api func
  bool isGetChiefQALoading = false;
  bool isSubmitChiefQALoading = false;
  List<String> chiefQAList = [];

  Future<void> getQAList() async {
    setLoading(true, type: LoadingType.getQA);

    try {
      // Clear old data before fetching new
      chiefQAList.clear();

      final res = await NetworkService.get(getChiefQuestionListUrl);

      if (res['status'].toString() == '200') {
        final model = GetChiefQaListModel.fromJson(res);

        if (model.data != null) {
          // Remove spaces and duplicates
          chiefQAList = model.data!
              .map((e) => e.trim())
              .where((e) => e.isNotEmpty)
              .toSet()
              .toList();
        }

        errorModel = null;
      } else {
        errorModel = ErrorModel.fromJson(res);
      }
    } catch (e) {
      debugPrint("fetchMealPlan error: $e");
      errorModel = ErrorModel(status: "0", message: e.toString());
    }

    setLoading(false, type: LoadingType.getQA);
  }

  Future<dynamic> submitChiefQA(Map<String, dynamic> data) async {
    setLoading(true, type: LoadingType.submitQA);

    try {
      final res = await NetworkService.post(submitChiefQuestionAnswerUrl, data);
      if (res['status'].toString() == '200') {
        return SendChiefQaModel.fromJson(res);
      } else {
        return ErrorModel.fromJson(res);
      }
    } catch (e) {
      debugPrint("fetchMealPlan error: $e");
      errorModel = ErrorModel(status: "0", message: e.toString());
    } finally {
      setLoading(false, type: LoadingType.submitQA);
    }
  }

  ///

  int currentIndex = 0;
  bool showProgress = false;

  String followYourMealPlan = "";
  String yogaModules = "";
  String sleep = "";
  String selectedAnyMedicines = "";
  String stoolInfo = "";
  String symptomsStopping = "";
  String generalHealth = "";
  String compareToYesterday = "";
  String dizziness = "";
  String vomiting = "";
  String looseMotion = "";
  String noEvacuation = "";
  String headache = "";
  String anxiety = "";
  String nourishSigns = "";

  final missedAnythingMealPlanController = TextEditingController();
  final anyMedicinesController = TextEditingController();
  final additionalConcernsController = TextEditingController();
  final missedAnythingYogaPlanController = TextEditingController();

  // Dropdown lists
  List<String> mealPlanList = ["Yes I followed", "No I missed"];
  List<String> yogaList = ["Yes", "No"];
  List<String> sleepList = [
    "Sound sleep / uninterrupted sleep",
    "Disturbed sleep",
    "Difficulty to initiate the sleep",
    "Woke up with tiredness. Lethargy/headache",
    "Was awake the entire night,",
  ];
  List<String> stoolInfoList = [
    "Separate hard lumps, like nuts(Difficult to pass)",
    "Sausage-shaped, but lumpy",
    "Like a sausage with cracks on the surface",
    "Like a smooth, soft sausage or snake",
    "Soft blobs with clear-cut edges (easy to pass)",
    "Fluffy pieces with ragged edges, a mushy stool",
    "Watery, entirely liquid",
    "Did not have motions today",
    // "No Evacuation",
  ];
  List<String> generalHealthList = ["Very good", "Good", "Fair", "Poor"];
  List<String> compareToYesterdayList = [
    "Better",
    "The same",
    "Worse",
    "Much Worse"
  ];
  List<String> symptomsBelowList = ["None", "Low", "Moderate", "Severe"];
  List<String> vomitingLooseMotionList = [
    "None",
    "1-2 times",
    "3-4 Times",
    "More than 5 times"
  ];
  List<String> noEvacuationList = ["None", "Day 1", "Day 2", "Day 3"];

  // Checkbox groups
  List<CheckBoxSettings> nourishSignsCheckBox = [
    CheckBoxSettings(
        title:
            "Satisfactory release of Solid waste matter / Gas from stomach and or Urine"),
    CheckBoxSettings(title: "Lightness in the Chest / Abdomen"),
    CheckBoxSettings(title: "Odour free burps"),
    CheckBoxSettings(title: "Freshness in the Mouth"),
    CheckBoxSettings(title: "Easily getting hungry, thirsty, or both"),
    CheckBoxSettings(title: "Clear tongue/Sense (absence of discharges...)"),
    CheckBoxSettings(title: "Odour free breath"),
    CheckBoxSettings(title: "No Body odour"),
    CheckBoxSettings(title: "Weight loss"),
    CheckBoxSettings(title: "Peaceful Sleep"),
    CheckBoxSettings(title: "Easy Digestion"),
    CheckBoxSettings(title: "Increased energy levels"),
    CheckBoxSettings(title: "Reduced / absence of cravings"),
    CheckBoxSettings(title: "Feeling of internal wellbeing and happiness"),
    CheckBoxSettings(
        title: "Reduced / Absence of Detox related Recovery symptoms"),
    CheckBoxSettings(title: "None of the above"),
  ];

  List<String> selectedNourishSigns = [];

  List<CheckBoxSettings> symptomsPart2CheckBox = [
    CheckBoxSettings(title: "Chronic burning sensation in the stomach"),
    CheckBoxSettings(
        title: "Sour Regurgitation/Food Coming back to your mouth"),
    CheckBoxSettings(title: "Fatigue"),
    CheckBoxSettings(title: "Frequent belching/burping"),
    CheckBoxSettings(title: "Frequent heartburn"),
    CheckBoxSettings(title: "Cramps in the abdomen"),
    CheckBoxSettings(title: "Something stuck in the throat"),
    CheckBoxSettings(title: "Consistent bloating and gas"),
    CheckBoxSettings(title: "Bitter, metallic taste in mouth in mornings"),
    CheckBoxSettings(title: "Blood in your stool"),
    CheckBoxSettings(title: "Chronic anger, frustration and/or irritability"),
    CheckBoxSettings(title: "Wake regularly between 1 and 3 a.m."),
    CheckBoxSettings(title: "Frequent bad dreams/nightmares"),
    CheckBoxSettings(title: "Constipation"),
    CheckBoxSettings(title: "Painful bowel movements"),
    CheckBoxSettings(title: "None"),
  ];

  List<String> selectedSymptomsPart2 = [];

  List<CheckBoxSettings> symptomsPart3CheckBox = [
    CheckBoxSettings(title: "Bad breath"),
    CheckBoxSettings(title: "Dry Mouth"),
    CheckBoxSettings(title: "Severe Thirst"),
    CheckBoxSettings(title: "Belching or burping after meals"),
    CheckBoxSettings(title: "Gas immediately following eating"),
    CheckBoxSettings(title: "Indigestion 1–3 hours after eating"),
    CheckBoxSettings(title: "Increased Salivation"),
    CheckBoxSettings(title: "Lower bowel gas several hours after eating"),
    CheckBoxSettings(title: "Fatigue"),
    CheckBoxSettings(title: "Mucus in your stool"),
    CheckBoxSettings(title: "Lower abdominal pain and tenderness"),
    CheckBoxSettings(title: "Excess gas and flatulence"),
    CheckBoxSettings(title: "Abdominal pain relieved by bowel movement or gas"),
    CheckBoxSettings(title: "Rectal itching, burning pain, or inflammation"),
    CheckBoxSettings(title: "None"),
  ];

  List<String> selectedSymptomsPart3 = [];

  void setCurrentIndex(int index) {
    currentIndex = index;
    notifyListeners();
  }

  @override
  void dispose() {
    missedAnythingMealPlanController.dispose();
    anyMedicinesController.dispose();
    additionalConcernsController.dispose();
    missedAnythingYogaPlanController.dispose();
    super.dispose();
  }

// Nourish
  void addNourishSign(String title) {
    if (!selectedNourishSigns.contains(title)) {
      selectedNourishSigns.add(title);
      notifyListeners();
    }
  }

  void removeNourishSign(String title) {
    selectedNourishSigns.remove(title);
    notifyListeners();
  }

  void clearNourishSigns() {
    selectedNourishSigns.clear();
    for (var e in nourishSignsCheckBox) {
      e.value = false;
    }
    notifyListeners();
  }

// Symptoms Part 2
  void addSymptomsPart2(String title) {
    if (!selectedSymptomsPart2.contains(title)) {
      selectedSymptomsPart2.add(title);
      notifyListeners();
    }
  }

  void removeSymptomsPart2(String title) {
    selectedSymptomsPart2.remove(title);
    notifyListeners();
  }

  void clearSymptomsPart2() {
    selectedSymptomsPart2.clear();
    for (var e in symptomsPart2CheckBox) {
      e.value = false;
    }
    notifyListeners();
  }

// Symptoms Part 3
  void addSymptomsPart3(String title) {
    if (!selectedSymptomsPart3.contains(title)) {
      selectedSymptomsPart3.add(title);
      notifyListeners();
    }
  }

  void removeSymptomsPart3(String title) {
    selectedSymptomsPart3.remove(title);
    notifyListeners();
  }

  void clearSymptomsPart3() {
    selectedSymptomsPart3.clear();
    for (var e in symptomsPart3CheckBox) {
      e.value = false;
    }
    notifyListeners();
  }

  ///

  void setLoading(bool value, {required LoadingType type}) {
    switch (type) {
      case LoadingType.getMeal:
        isMealLoading = value;
        break;
      case LoadingType.getQA:
        isGetChiefQALoading = value;
        break;
      case LoadingType.submitQA:
        isSubmitChiefQALoading = value;
        break;
    }
    notifyListeners();
  }
}
