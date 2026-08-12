import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:http/http.dart' as http;
import 'package:flutter/foundation.dart';

import '../../model/chief_qa_model/get_chief_qa_list_model.dart';
import '../../model/chief_qa_model/send_qa_model.dart';
import '../../model/combined_meal_model/combined_meal_model.dart';
import '../../model/combined_meal_model/meal_plan_tracker_modl/send_meal_plan_tracker_model.dart';
import '../../model/combined_meal_model/new_detox_model.dart';
import '../../model/combined_meal_model/new_healing_model.dart';
import '../../model/combined_meal_model/new_nourish_model.dart';
import '../../model/combined_meal_model/new_prep_model.dart';
import '../../model/error_model.dart';
import '../../model/program_model/proceed_model/get_proceed_model.dart';
import '../../screens/evalution_form/check_box_settings.dart';
import '../../utils/api_urls.dart';
import '../../utils/app_config.dart';
import '../../utils/network_service.dart';

enum MealLoading {
  getMeal,
  getQA,
  submitQA,
  submitTracker,
}

class MealPlanProvider extends ChangeNotifier {
  /// LOADING HANDLER
  final Set<MealLoading> _loading = {};

  bool isLoading(MealLoading type) => _loading.contains(type);

  void _setLoading(MealLoading type, bool value) {
    value ? _loading.add(type) : _loading.remove(type);

    if (type != MealLoading.getQA) {
      notifyListeners();
    }
  }

  ///ERROR HANDLER
  void _handleError(BuildContext context, Object error) {
    AppConfig().showSnackbar(
      context,
      "Error: $error",
      isError: true,
    );
  }

  /// Get Meal plan
  ErrorModel? errorModel;

  NewPrepModel? prep;
  NewDetoxModel? detox;
  NewHealingModel? healing;
  NewNourishModel? nourish;
  String trackVideoUrl = "";

  Future<void> fetchMealPlan(BuildContext context) async {
    _setLoading(MealLoading.getMeal, true);

    try {
      final res = await NetworkService.get(getCombinedMealUrl);
      if (res['status'].toString() == '200') {
        final model = CombinedMealModel.fromJson(res);
        trackVideoUrl = model.tracker_video_url ?? '';
        prep = model.prep;
        detox = model.detox;
        healing = model.healing;
        nourish = model.nourish;
        errorModel = null;
      } else {
        _handleError(context, res['errorMsg']);
      }
    } catch (e) {
      _handleError(context, e);
    } finally {
      _setLoading(MealLoading.getMeal, false);
    }
  }

  /// tracker func

  /// chief question get and post api func
  bool trackerInitialized = false;
  List<String> chiefQAList = [];

  Future<void> getQAList() async {
    if (chiefQAList.isNotEmpty) return;

    if (trackerInitialized) return;

    trackerInitialized = true;

    // _setLoading(MealLoading.getQA, true);

    try {
      final res = await NetworkService.get(getChiefQuestionListUrl);

      if (res['status'].toString() == '200') {
        final model = GetChiefQaListModel.fromJson(res);

        chiefQAList = (model.data ?? [])
            .map((e) => e.trim())
            .where((e) => e.isNotEmpty)
            .toList();
      }
    } catch (e) {
      debugPrint("ChiefQA Error : $e");
    } finally {
      // trackerInitialized = false;
      // _setLoading(MealLoading.getQA, false);
    }
  }

  Future<dynamic> submitChiefQA(Map<String, dynamic> data) async {
    _setLoading(MealLoading.submitQA, true);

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
      _setLoading(MealLoading.submitQA, false);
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
    }
  }

  void removeNourishSign(String title) {
    selectedNourishSigns.remove(title);
  }

  void clearNourishSigns() {
    selectedNourishSigns.clear();
    for (var e in nourishSignsCheckBox) {
      e.value = false;
    }
  }

// Symptoms Part 2
  void addSymptomsPart2(String title) {
    if (!selectedSymptomsPart2.contains(title)) {
      selectedSymptomsPart2.add(title);
    }
  }

  void removeSymptomsPart2(String title) {
    selectedSymptomsPart2.remove(title);
  }

  void clearSymptomsPart2() {
    selectedSymptomsPart2.clear();
    for (var e in symptomsPart2CheckBox) {
      e.value = false;
    }
  }

// Symptoms Part 3
  void addSymptomsPart3(String title) {
    if (!selectedSymptomsPart3.contains(title)) {
      selectedSymptomsPart3.add(title);
    }
  }

  void removeSymptomsPart3(String title) {
    selectedSymptomsPart3.remove(title);
  }

  void clearSymptomsPart3() {
    selectedSymptomsPart3.clear();
    for (var e in symptomsPart3CheckBox) {
      e.value = false;
    }
  }

  bool trackerSubmitted = false;

  Future<void> saveFormData() async {
    if (trackerSubmitted) return;

    final prefs = await SharedPreferences.getInstance();

    final data = {
      "currentIndex": currentIndex,
      "followYourMealPlan": followYourMealPlan,
      "yogaModules": yogaModules,
      "sleep": sleep,
      "stoolInfo": stoolInfo,
      "generalHealth": generalHealth,
      "compareToYesterday": compareToYesterday,
      "dizziness": dizziness,
      "vomiting": vomiting,
      "looseMotion": looseMotion,
      "headache": headache,
      "anxiety": anxiety,
      "selectedAnyMedicines": selectedAnyMedicines,
      "medicinesText": anyMedicinesController.text,
      "additionalConcerns": additionalConcernsController.text,
      "missedMeal": missedAnythingMealPlanController.text,
      "missedYoga": missedAnythingYogaPlanController.text,
      "nourishSigns": selectedNourishSigns,
      "symptomsPart2": selectedSymptomsPart2,
      "symptomsPart3": selectedSymptomsPart3,
      "symptomsStopping": symptomsStopping,
      "noEvacuation": noEvacuation,
    };

    await prefs.setString("meal_tracker_data", jsonEncode(data));
  }

  Future<void> loadFormData() async {
    final prefs = await SharedPreferences.getInstance();
    final jsonString = prefs.getString("meal_tracker_data");

    if (jsonString == null) return;

    final data = jsonDecode(jsonString);

    currentIndex = data["currentIndex"] ?? 0;

    followYourMealPlan = data["followYourMealPlan"] ?? "";
    yogaModules = data["yogaModules"] ?? "";
    sleep = data["sleep"] ?? "";
    stoolInfo = data["stoolInfo"] ?? "";
    generalHealth = data["generalHealth"] ?? "";
    compareToYesterday = data["compareToYesterday"] ?? "";
    dizziness = data["dizziness"] ?? "";
    vomiting = data["vomiting"] ?? "";
    looseMotion = data["looseMotion"] ?? "";
    headache = data["headache"] ?? "";
    anxiety = data["anxiety"] ?? "";
    selectedAnyMedicines = data["selectedAnyMedicines"] ?? "";

    anyMedicinesController.text = data["medicinesText"] ?? "";
    additionalConcernsController.text = data["additionalConcerns"] ?? "";
    missedAnythingMealPlanController.text = data["missedMeal"] ?? "";
    missedAnythingYogaPlanController.text = data["missedYoga"] ?? "";

    selectedNourishSigns = List<String>.from(data["nourishSigns"] ?? []);
    selectedSymptomsPart2 = List<String>.from(data["symptomsPart2"] ?? []);
    selectedSymptomsPart3 = List<String>.from(data["symptomsPart3"] ?? []);

    // Restore checkbox UI state
    for (final item in nourishSignsCheckBox) {
      item.value = selectedNourishSigns.contains(item.title);
    }

    for (final item in symptomsPart2CheckBox) {
      item.value = selectedSymptomsPart2.contains(item.title);
    }

    for (final item in symptomsPart3CheckBox) {
      item.value = selectedSymptomsPart3.contains(item.title);
    }

    symptomsStopping = data["symptomsStopping"] ?? "";
    noEvacuation = data["noEvacuation"] ?? "";
  }

  Future<void> clearFormData() async {
    final prefs = await SharedPreferences.getInstance();

    trackerSubmitted = false;
    currentIndex = 0;

    await prefs.remove("meal_tracker_data");

    followYourMealPlan = "";
    yogaModules = "";
    sleep = "";
    stoolInfo = "";
    generalHealth = "";
    compareToYesterday = "";
    dizziness = "";
    vomiting = "";
    looseMotion = "";
    headache = "";
    anxiety = "";
    selectedAnyMedicines = "";

    anyMedicinesController.clear();
    additionalConcernsController.clear();
    missedAnythingMealPlanController.clear();
    missedAnythingYogaPlanController.clear();

    selectedNourishSigns.clear();
    selectedSymptomsPart2.clear();
    selectedSymptomsPart3.clear();

    symptomsStopping = "";
    noEvacuation = "";

    for (var item in nourishSignsCheckBox) {
      item.value = false;
    }

    for (var item in symptomsPart2CheckBox) {
      item.value = false;
    }

    for (var item in symptomsPart3CheckBox) {
      item.value = false;
    }

    notifyListeners();
  }

  Future<dynamic> submitMealPlanTrackerApi(
      SubmitMealPlanTrackerModel model, Uint8List files) async {
    _setLoading(MealLoading.submitTracker, true);

    var url = submitMealPlanTrackerUrl;
    dynamic result;

    try {
      print("Send Data : ${Map.from(model.toJson())}");

      Map<String, String> m = Map.from(model.toJson());

      var request = http.MultipartRequest('POST', Uri.parse(url));

      final token = NetworkService.getHeaderToken();
      request.headers.addAll({
        if (token != null) "Authorization": token,
        'Accept': 'application/json',
      });

      request.files.add(
        http.MultipartFile.fromBytes(
          'tongue_image',
          files,
          filename: "tongue_picture.jpg",
        ),
      );

      request.fields.addAll(m);

      var response = await http.Response.fromStream(
          await request.send().timeout(const Duration(minutes: 2)));

      print('submitMealPlanTrackerApi status: ${response.statusCode}');
      print('submitMealPlanTrackerApi body: ${response.body}');

      final json = jsonDecode(response.body);

      if (json['status'].toString() == "200") {
        result = GetProceedModel.fromJson(json);

        trackerSubmitted = true;

        // ✅ CLEAR FORM AFTER SUCCESS
        await clearFormData();
      } else {
        result = ErrorModel.fromJson(json);
      }
    } catch (e) {
      if (kDebugMode) {
        print(e);
      }
      result = ErrorModel(status: "0", message: e.toString());
    } finally {
      _setLoading(MealLoading.submitTracker, false);
    }

    return result;
  }
}
