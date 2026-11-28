import 'dart:convert';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

import '../../model/chief_qa_model/get_chief_qa_list_model.dart';
import '../../model/dashboard_model/get_dashboard_data_model.dart';
import '../../model/error_model.dart';
import '../../model/login_model/login_otp_model.dart';
import '../../model/new_user_model/register/register_model.dart';
import '../../screens/evalution_form/check_box_settings.dart';
import '../../utils/api_urls.dart';
import '../../utils/app_config.dart';
import '../../utils/network_service.dart';
import '../models/mpg_forms_models/unique_meal_items_model.dart';

/// 🔹 Loading Types
enum MpgLoading {
  dash,
  medical,
  getMedical,
  program,
  gutDiagnosis,
  uniqueMealItems,
  submitUniqueMealItems,
}

class MpgFormProvider extends ChangeNotifier {
  final pref = AppConfig().preferences;

  /// ==============================
  /// 🔹 LOADING HANDLER
  /// ==============================

  final Set<MpgLoading> _loading = {};

  bool isLoading(MpgLoading type) => _loading.contains(type);

  void _setLoading(MpgLoading type, bool value) {
    if (value) {
      _loading.add(type);
    } else {
      _loading.remove(type);
    }
    notifyListeners();
  }

  void _handleError(BuildContext context, Object error) {
    AppConfig().showSnackbar(
      context,
      "Error: $error",
      isError: true,
    );
  }

  /// ==============================
  /// 🔹 STATE VARIABLES
  /// ==============================
  // MEDICAL FORM
  List<String> chiefQAList = [];

  TextEditingController resolvedController = TextEditingController();
  TextEditingController otherMealPreferenceController = TextEditingController();
  TextEditingController otherHungerPatternController = TextEditingController();
  TextEditingController otherBowelPatternController = TextEditingController();
  TextEditingController unResolvedController = TextEditingController();

  final List<String> mealOptions = [
    "To eat something sweet with in 2 hrs of having food.",
    "To have something bitter or astringent with in an hour of having food",
    "To have some hot drink with an hour of having food.",
    "Other:"
  ];
  String mealPreferences = "";

  final List<String> hungerOptions = [
    "Intense, however tend to eat small or large portions which differs. Also tend to eat frequently like every 2hrs than eat large meals.",
    "Intense and prefer to eat large meals when i eat. The gaps between meals may be long or short",
    "Not so intense. Tend to eat small portions when hungry. I am fine with long, unpredictable gaps between my meals.",
    "Other:"
  ];
  String hungerPattern = "";

  final List<String> bowelOptions = [
    "I either have lax with watery stools or am constipated with dry stools",
    "I have lax with well formed or watery stools",
    "I am usually constipated with either well formed stools or hard stools",
    "Other:"
  ];
  String bowelPattern = "";

  final List<String> lifeStyleOptions = ["Yes", "No"];
  String lifestyleHabits = "";

  //PROGRAM FORM
  final afterTheProgram = [
    CheckBoxSettings(
        title:
            "My energy levels are fairly high and stable as compared to earlier"),
    CheckBoxSettings(title: "I experience adequate sleep"),
    CheckBoxSettings(
        title: "My hunger and appetite is better as compared to earlier"),
    CheckBoxSettings(title: "My body feels light and relaxed"),
    CheckBoxSettings(
        title: "My evacuation has been fairly better as compared to earlier"),
    CheckBoxSettings(title: "I feel calm & at peace"),
    CheckBoxSettings(title: "Other:"),
  ];

  List<String> selectedAfterTheProgram = [];
  TextEditingController afterTheProgramController = TextEditingController();

  List<String> gutIssuesList = [
    "Below 50%",
    "50% - 60%",
    "60% - 70%",
    "70% - 80%",
    "80% - 90%",
    "90% - 100%",
  ];

  String selectedGutIssues = "";

  List<String> breathingList = [
    "0%",
    "20%",
    "40%",
    "60%",
    "80%",
    "100%",
  ];

  String selectedBreathing = "";

  List<String> yesNo = ["Yes", "No", "Maybe Later"];

  String mealFollow = "";
  String yogaFollow = "";

  TextEditingController mealOrYogaController = TextEditingController();
  TextEditingController improvedHealthController = TextEditingController();
  TextEditingController positiveController = TextEditingController();
  TextEditingController negativeController = TextEditingController();

  final feedbackOnKitItems = [
    "Quantity was sufficient",
    "I liked the taste",
    "Easy to prepare",
    "I want to use this regularly",
    "Quickly reduced my symptoms",
  ];

  List<String> selectedInfusions = [];
  List<String> selectedSoups = [];
  List<String> selectedPorridge = [];
  List<String> selectedPodi = [];
  List<String> selectedKheer = [];

  TextEditingController kitItemsController = TextEditingController();
  TextEditingController suggestionsController = TextEditingController();
  TextEditingController testimonialController = TextEditingController();
  TextEditingController referenceController = TextEditingController();

  String supportPlans = "";

  List<PlatformFile> feedbackFile = [];

  String rating1 = "";
  String rating2 = "";
  String rating3 = "";

  //GUT DIAGNOSIS FORM
  final List<String> gutHungerPattern = [
    "Inconsistent(Non-predictable)",
    "Mild hunger (Tolerable hunger)",
    "Intense hunger/Cant tolerate hunger",
    "On time(3 hours after previous meal)",
    "Don’t feel hungry but eat at a given time",
  ];

  String selectedHungerPattern = '';

  final List<String> stoolConsistency = [
    "Separate hard lumps, like nuts(Difficult to pass)",
    "Sausage-shaped, but lumpy.",
    "Like a sausage with cracks on the surface.",
    "Like a smooth, soft sausage or snake.",
    "Soft blobs with clear-cut edges (easy to pass).",
    "Fluffy pieces with ragged edges, a mushy stool.",
    "Watery, entirely liquid",
  ];

  String selectedStoolConsistency = '';

  final List<String> evacuationTime = [
    "Longer evacuation time",
    "Normal/ easy evacuation within minimal time",
    "Very quick evacuation with urgency",
  ];

  String selectedEvacuationTime = '';

  final List<String> effort = [
    "Requires straining to evacuate like holding breath to initiate",
    "Moderate effort like deep breathing",
    "Minimal strain",
    "Effortless and immediate",
  ];

  String selectedEffort = '';

  final List<String> satisfactionAfterEvacuation = [
    "Feeling of Incomplete evacuation",
    "Always Satisfactory",
    "Mostly satisfactory",
    "Wanting to go again after passing motion",
  ];

  String selectedSatisfactionAfterEvacuation = '';

  final List<String> frequency = [
    "Not passing everyday/Unspecific time/Irregular (Within 24 - 48 hours)",
    "Once in 24hrs",
    "Two times in 24hrs",
    "Multiple times",
  ];

  String selectedFrequency = '';

  final List<String> stimulation = [
    "Need stimulant like warm water, tea, smoke etc",
    "No need for stimulants",
    "Loose stools/Urge to evacuate with spicy or after meals/milk inducing easy stools",
    "Easy urge in the morning without any external aid",
  ];

  String selectedStimulation = '';

  final List<String> symptomsAfterMeal = [
    "Bloating/Bulged stomach/Gassiness",
    "Fullness of stomach",
    "Urge to defecate after any meal",
    "Absence of any symptoms",
    "Other",
  ];

  String selectedSymptomsAfterMeal = '';
  TextEditingController selectedSymptomsAfterMealController =
      TextEditingController();

  final List<String> symptomsAfterStomachUpset = [
    "Constipation/Bloating",
    "Heaviness of abdomen/Loss of appetite",
    "Loose stools/Burning",
    "Other",
  ];

  String selectedSymptomsAfterStomachUpset = '';
  TextEditingController selectedSymptomsAfterStomachUpsetController =
      TextEditingController();

  /// ==============================
  /// 🔹 FETCH DASHBOARD API FOR MPG FORMS STATUS
  /// ==============================
  GetPrePostMealModel? formsStatus;

  Future<void> fetchDash(BuildContext context) async {
    _setLoading(MpgLoading.dash, true);

    try {
      final response = await NetworkService.get(
        GwcApi.getDashUrl(),
      );

      if (response['status'] == 200) {
        final model = GetDashboardDataModel.fromJson(response);

        /// OLD CODE LOGIC
        if (model.transition_meal_program != null) {
          /// STRING MODEL
          print("transition_meal_program found");
        } else if (model.trans_program != null) {
          /// OBJECT MODEL
          formsStatus = model.trans_program;

          print("formsStatus => "
              "${formsStatus?.toJson()}");

          print("Medical => "
              "${formsStatus?.value?.isMedicalFeedbackSubmitted}");

          print("Program => "
              "${formsStatus?.value?.isProgramFeedbackSubmitted}");

          print("Gut => "
              "${formsStatus?.value?.isGutDiagnosisSubmitted}");
        }

        notifyListeners();
      }
    } catch (e) {
      _handleError(context, e);
    } finally {
      _setLoading(MpgLoading.dash, false);
    }
  }

  /// ==============================
  /// 🔹 FETCH QA LIST FOR resolvedController
  /// ==============================
  Future<void> fetchQA(BuildContext context) async {
    _setLoading(MpgLoading.getMedical, true);

    try {
      final response =
          await NetworkService.get(GwcApi.getChiefQuestionListUrl());

      if (response['status'] == 200) {
        final model = GetChiefQaListModel.fromJson(response);
        chiefQAList = model.data ?? [];
        resolvedController =
            TextEditingController(text: chiefQAList.join('\n'));
        notifyListeners();
      }
    } catch (e) {
      _handleError(context, e);
    } finally {
      _setLoading(MpgLoading.getMedical, false);
    }
  }

  /// ==============================
  /// 🔹 SUBMIT MEDICAL FORM
  /// ==============================
  Future<bool> submitMedicalFormApi({
    required BuildContext context,
    required Map<String, dynamic> logisticsDetails,
  }) async {
    _setLoading(MpgLoading.medical, true);

    final payload = logisticsDetails;

    debugPrint("PAYLOAD : $payload");

    try {
      final res = await NetworkService.post(
          GwcApi.submitMedicalFeedbackFormUrl(), payload);

      if (res["status"] == 200) {
        AppConfig()
            .showSnackbar(context, res['message'] ?? 'Submitted successfully');
        return true;
      } else {
        AppConfig().showSnackbar(context, res["message"], isError: true);
        return false;
      }
    } catch (e) {
      AppConfig().showSnackbar(context, "Error $e", isError: true);
      return false;
    } finally {
      _setLoading(MpgLoading.medical, false);
    }
  }

  /// ==============================
  /// 🔹 SUBMIT PROGRAM FORM
  /// ==============================
  Future<dynamic> submitProgramApi(Map model, Uint8List? files) async {
    _setLoading(MpgLoading.program, true);

    try {
      final url = GwcApi.submitProgramFeedbackFormUrl();

      final request = http.MultipartRequest('POST', Uri.parse(url));

      final token = NetworkService.getHeaderToken();

      request.headers.addAll({
        if (token != null) "Authorization": token,
        'Accept': 'application/json'
      });

      // Tongue image - optional
      if (files != null && files.isNotEmpty) {
        request.files.add(
          http.MultipartFile.fromBytes(
            'tongue_image',
            files,
            filename: 'tongue_picture.jpg',
          ),
        );
      }

      // Form fields
      request.fields.addAll(
        model.map(
            (key, value) => MapEntry(key.toString(), value?.toString() ?? '')),
      );

      debugPrint('========== PROGRAM FEEDBACK ==========');
      debugPrint('URL: $url');
      debugPrint('FIELDS: ${request.fields}');
      debugPrint(
        'FILE: ${request.files.isNotEmpty
            ? request.files.first.filename
            : "No image uploaded"}',
      );

      final response = await http.Response.fromStream(
          await request.send().timeout(const Duration(minutes: 2)));

      debugPrint('STATUS: ${response.statusCode}');
      debugPrint('BODY: ${response.body}');

      final json = jsonDecode(response.body);

      if (json['status'].toString() == '200') {
        return RegisterResponse.fromJson(json);
      }

      return ErrorModel.fromJson(json);
    } catch (e) {
      debugPrint('submitProgramApi ERROR: $e');

      return ErrorModel(status: "0", message: e.toString());
    } finally {
      // 🔥 Always stop loading
      _setLoading(MpgLoading.program, false);
    }
  }

  /// ==============================
  /// 🔹 SUBMIT GUT DIAGNOSIS FORM
  /// ==============================
  Future<bool> submitGutDiagnosisFormApi({
    required BuildContext context,
    required Map<String, dynamic> logisticsDetails,
  }) async {
    _setLoading(MpgLoading.gutDiagnosis, true);

    final payload = logisticsDetails;

    debugPrint("PAYLOAD : $payload");

    try {
      final res = await NetworkService.post(
          GwcApi.submitGutDiagnosisFormUrl(), payload);

      if (res["status"] == 200) {
        AppConfig()
            .showSnackbar(context, res['message'] ?? 'Submitted successfully');
        return true;
      } else {
        AppConfig().showSnackbar(context, res["message"], isError: true);
        return false;
      }
    } catch (e) {
      AppConfig().showSnackbar(context, "Error $e", isError: true);
      return false;
    } finally {
      _setLoading(MpgLoading.gutDiagnosis, false);
    }
  }

  // ==============================
// FETCH UNIQUE MEAL ITEMS
// ==============================
  User? userDetails;
  List<Categories> uniqueMealItems = [];

  Future<void> fetchUniqueMealItems(BuildContext context) async {
    _setLoading(MpgLoading.uniqueMealItems, true);

    try {
      final userString = pref?.getString(AppConfig().userDetails);

      if (userString == null || userString.isEmpty) {
        throw Exception('User details not found in preferences');
      }

      final userMap = jsonDecode(userString);
      userDetails = User.fromJson(userMap);

      final userId = userDetails?.id?.toString() ?? '';

      if (userId.isEmpty) {
        throw Exception('User ID not found');
      }

      final response =
          await NetworkService.get(GwcApi.getUniqueMealItemsUrl(userId));

      if (response['status'] == 200) {
        final model = UniqueMealItemsModel.fromJson(response);

        uniqueMealItems = model.data?.categories ?? [];

        notifyListeners();
      } else {
        uniqueMealItems = [];
        _handleError(
          context,
          Exception(response['message'] ?? 'Failed to fetch unique meal items'),
        );
      }
    } catch (e) {
      _handleError(context, e);
    } finally {
      _setLoading(MpgLoading.uniqueMealItems, false);
    }
  }

  bool showFeedbackValidation = false;

  void setShowFeedbackValidation(bool value) {
    showFeedbackValidation = value;
    notifyListeners();
  }

  Future<bool> submitUniqueMealItemsApi(
      {required BuildContext context,
      required Map<String, dynamic> requestBody}) async {
    _setLoading(MpgLoading.submitUniqueMealItems, true);

    debugPrint('========== UNIQUE MEAL ITEMS SUBMIT ==========');
    debugPrint('Request Body: ${jsonEncode(requestBody)}');

    try {
      final response = await NetworkService.post(
          GwcApi.submitUniqueMealItemsUrl(), requestBody);

      debugPrint('Response: $response');

      if (response['status'] == 200) {
        AppConfig().showSnackbar(
            context, response['message'] ?? 'Submitted successfully');
        return true;
      } else {
        AppConfig().showSnackbar(
            context, response['message'] ?? 'Submission failed',
            isError: true);
        return false;
      }
    } catch (e) {
      debugPrint('Submit Unique Meal Items Error: $e');

      AppConfig().showSnackbar(context, 'Error: $e', isError: true);
      return false;
    } finally {
      _setLoading(MpgLoading.submitUniqueMealItems, false);
    }
  }
}
