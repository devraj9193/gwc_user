import 'dart:convert';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

import '../../model/dashboard_model/report_upload_model/child_report_list_model.dart';
import '../../model/dashboard_model/report_upload_model/report_list_model.dart';
import '../../model/profile_model/program_history_model/patient_evaluation_model.dart';
import '../../model/profile_model/program_history_model/patient_reports_model.dart';
import '../../model/profile_model/program_history_model/repeat_program_model.dart';
import '../../model/profile_model/user_profile/child_user_model.dart';
import '../../model/profile_model/user_profile/update_user_model.dart';
import '../../model/profile_model/user_profile/user_profile_model.dart';
import '../../model/tracking_model/get_tracking_model.dart';
import '../../utils/api_urls.dart';
import '../../utils/app_config.dart';
import '../../utils/network_service.dart';

/// 🔹 Loading Types
enum ProfileLoading {
  myProfile,
  updateProfile,
  myOrders,
  myReports,
  repeatPatient,

  evaluation,
  medicalReport,
  mealProtocol,
}

enum PatientDataType {
  evaluation,
  medicalReport,
  mealProtocol,
}

class ProfileProvider extends ChangeNotifier {
  final pref = AppConfig().preferences;

  /// ==============================
  /// 🔹 LOADING HANDLER
  /// ==============================

  final Set<ProfileLoading> _loading = {};

  bool isLoading(ProfileLoading type) => _loading.contains(type);

  void _setLoading(ProfileLoading type, bool value) {
    if (value) {
      _loading.add(type);
    } else {
      _loading.remove(type);
    }
    notifyListeners();
  }

  /// ==============================
  /// 🔹 ERROR HANDLER
  /// ==============================
  ///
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
  // MY PROFILE
  ChildUserModel? subData;

  String profile = '';
  final firstNameController = TextEditingController();
  final lastNameController = TextEditingController();
  final ageController = TextEditingController();
  final genderController = TextEditingController();
  final emailController = TextEditingController();
  final phoneController = TextEditingController();
  final professionController = TextEditingController();

  //MY ORDERS
  List<GetTracking> ordersLists = [];

  //MY REPORTS
  List<ChildReportListModel> userReport = [];
  List<ChildReportListModel> prescriptionReport = [];
  List<ChildReportListModel> mrReport = [];
  List<ChildReportListModel> gmgReport = [];
  List<ChildReportListModel> endReport = [];
  List<ChildReportListModel> supportDocs = [];

  List<Map<String, String>> myTabs = [];

  /// ==============================
  /// 🔹 FETCH MY PROFILE
  /// ==============================
  Future<void> fetchMyProfile(BuildContext context) async {
    _setLoading(ProfileLoading.myProfile, true);
    ordersLists.clear();

    try {
      final response = await NetworkService.get(GwcApi.getUserProfileUrl());

      if (response['status'] == 200) {
        final model = UserProfileModel.fromJson(response);

        subData = model.data;

        firstNameController.text = subData?.fname ?? '';
        lastNameController.text = subData?.lname ?? '';
        ageController.text = subData?.age ?? '';
        genderController.text = subData?.gender ?? '';
        emailController.text = subData?.email ?? '';
        phoneController.text = subData?.phone ?? '';
        professionController.text = subData?.profession ?? '';

        notifyListeners();
      }
    } catch (e) {
      _handleError(context, e);
    } finally {
      _setLoading(ProfileLoading.myProfile, false);
    }
  }

  /// ==============================
  /// 🔹 UPDATE PROFILE
  /// ==============================
  Future<void> addFiles({
    required http.MultipartRequest request,
    required String fieldName,
    List<PlatformFile>? files,
  }) async {
    debugPrint("FILES RECEIVED: ${files?.length}");

    if (files == null || files.isEmpty) return;

    for (var file in files) {
      debugPrint("FILE NAME: ${file.name}");
      debugPrint("BYTES: ${file.bytes != null}");

      if (kIsWeb) {
        if (file.bytes != null) {
          request.files.add(
            http.MultipartFile.fromBytes(
              fieldName,
              file.bytes!,
              filename: file.name,
            ),
          );
          debugPrint("✅ FILE ADDED (WEB)");
        } else {
          debugPrint("❌ BYTES NULL (WEB ERROR)");
        }
      } else {
        if (file.path != null) {
          request.files.add(
            await http.MultipartFile.fromPath(
              fieldName,
              file.path!,
              filename: file.name,
            ),
          );
        }
      }
    }
  }

  Future<void> updateProfile({
    required BuildContext context,
    required Map<String, String> userDetails,
    List<PlatformFile>? thumbnail,
  }) async {
    _setLoading(ProfileLoading.updateProfile, true);

    try {
      var request = http.MultipartRequest(
          'POST', Uri.parse(GwcApi.updateUserProfileUrl()));

      final token = NetworkService.getHeaderToken();
      if (token != null) {
        request.headers['Authorization'] = token;
      }
      request.headers['Accept'] = 'application/json';

      request.fields.addAll(userDetails);

      /// 🔥 PHOTOS (MULTIPLE)
      await addFiles(
        request: request,
        fieldName: 'photo',
        files: thumbnail,
      );

      /// 🔍 DEBUG PRINT
      debugPrint("------------ GRN REQUEST FIELDS ------------");
      request.fields.forEach((key, value) {
        debugPrint("$key : $value");
      });

      debugPrint("------------ GRN REQUEST FILES ------------");
      for (var file in request.files) {
        debugPrint("File Field: ${file.field}");
        debugPrint("File Name : ${file.filename}");
        debugPrint("File Length: ${file.length}");
      }

      final response = await http.Response.fromStream(await request.send())
          .timeout(const Duration(seconds: 60));

      debugPrint("STATUS CODE: ${response.statusCode}");
      debugPrint("BODY: ${response.body}");

      final res = jsonDecode(response.body);

      if (res["status"] == 200) {
        final model = UpdateUserModel.fromJson(jsonDecode(response.body));
        AppConfig()
            .showSnackbar(context, model.message ?? "Updated Successfully");
        await fetchMyProfile(context);
        return;
      } else {
        AppConfig().showSnackbar(context, res["message"], isError: true);
      }
    } catch (e) {
      AppConfig().showSnackbar(
        context,
        "Upload failed: $e",
        isError: true,
      );
    } finally {
      _setLoading(ProfileLoading.updateProfile, false);
    }
  }

  /// ==============================
  /// 🔹 FETCH MY ORDERS
  /// ==============================
  Future<void> fetchMyOrders(BuildContext context) async {
    _setLoading(ProfileLoading.myOrders, true);
    ordersLists.clear();

    try {
      final phone = kDebugMode
          ? "9899357402"
          : pref?.getString(AppConfig.User_Number) ?? "";

      final response = await NetworkService.post(GwcApi.myOrderUrl(phone), {});

      if (response['status'] == 200) {
        final model = GetTrackingModel.fromJson(response);

        ordersLists = model.data ?? [];

        notifyListeners();
      }
    } catch (e) {
      _handleError(context, e);
    } finally {
      _setLoading(ProfileLoading.myOrders, false);
    }
  }

  /// ==============================
  /// 🔹 FETCH MY REPORTS
  /// ==============================
  Future<void> fetchMyReports(BuildContext context) async {
    _setLoading(ProfileLoading.myReports, true);

    userReport.clear();
    prescriptionReport.clear();
    mrReport.clear();
    gmgReport.clear();
    endReport.clear();
    supportDocs.clear();

    try {
      final response = await NetworkService.get(GwcApi.getUserReportListUrl());
      if (response['status'] == 200) {
        final model = GetReportListModel.fromJson(response);

        final reports = model.data;

        print("🔍 Total reports received: ${reports?.length}");

        for (var e in reports!) {
          print("📄 Report Type: ${e.reportType}, Report URL: ${e.report}");

          switch (e.reportType) {
            case "mr_report":
              mrReport.add(e);
              break;
            case "prescription":
              prescriptionReport.add(e);
              break;
            case "gut_guide":
              gmgReport.add(e);
              break;
            case "program_end_report_user":
              endReport.add(e);
              break;
            case "support_docs":
              supportDocs.add(e);
              break;
            default:
              userReport.add(e);
          }
        }

        print("📊 Category Counts:");
        print("User Reports: ${userReport.length}");
        print("Prescription: ${prescriptionReport.length}");
        print("MR Report: ${mrReport.length}");
        print("GMG: ${gmgReport.length}");
        print("End Report: ${endReport.length}");
        print("Support Docs: ${supportDocs.length}");

        // ✅ Rebuild tabs freshly
        myTabs.clear();

        if (userReport.isNotEmpty) {
          myTabs.add({
            "text": 'User Uploaded',
            "images": "assets/images/user_reports_images.png",
          });
        }
        if (prescriptionReport.isNotEmpty) {
          myTabs.add({
            "text": 'Prescription',
            "images": "assets/images/prescription_images.png",
          });
        }
        if (mrReport.isNotEmpty) {
          myTabs.add({
            "text": 'Medical Report',
            "images": "assets/images/MR_images.jpeg",
          });
        }
        if (gmgReport.isNotEmpty) {
          myTabs.add({
            "text": 'GMG',
            "images": "assets/images/gmg_images.png",
          });
        }
        if (endReport.isNotEmpty) {
          myTabs.add({
            "text": 'End Report',
            "images": "assets/images/end_report_images.png",
          });
        }

        if (supportDocs.isNotEmpty) {
          myTabs.add({
            "text": 'Support Documents',
            "images": "assets/images/end_report_images.png",
          });
        }

        print("🧾 Final Tabs:");
        for (var tab in myTabs) {
          print("- ${tab['text']}");
        }
      }
    } catch (e) {
      _handleError(context, e);
    } finally {
      _setLoading(ProfileLoading.myReports, false);
    }
  }

  /// ==============================
  /// 🔹 PROGRAM HISTORY
  /// ==============================
  List<RepeatPatient>? repeatPatient;
  Future<void> fetchRepeatPatient(BuildContext context) async {
    _setLoading(ProfileLoading.repeatPatient, true);

    repeatPatient?.clear();

    try {
      final response =
          await NetworkService.get(GwcApi.getRepeatPatientListUrl());
      if (response['success'] == true) {
        final model = RepeatPatientModel.fromJson(response);
        repeatPatient = model.data;
      }
    } catch (e) {
      _handleError(context, e);
    } finally {
      _setLoading(ProfileLoading.repeatPatient, false);
    }
  }

  PatientEvaluation? patientEval;

  List<PatientReports> patientReports = [];

  List<PatientReports> patientMealProtocol = [];

  String patientDataTypeValue(PatientDataType type) {
    switch (type) {
      case PatientDataType.evaluation:
        return "Evaluation";

      case PatientDataType.medicalReport:
        return "Reports";

      case PatientDataType.mealProtocol:
        return "Meal_Protocol";
    }
  }

  Future<void> fetchPatientData(
      BuildContext context, PatientDataType type) async {
    switch (type) {
      case PatientDataType.evaluation:
        await _fetchEvaluation(context);
        break;

      case PatientDataType.medicalReport:
        await _fetchMedicalReport(context);
        break;

      case PatientDataType.mealProtocol:
        await _fetchMealProtocol(context);
        break;
    }
  }

  Future<void> _fetchEvaluation(BuildContext context) async {
    _setLoading(ProfileLoading.evaluation, true);

    try {
      final response =
          await NetworkService.get(GwcApi.getPatientDataUrl("Evaluation"));

      debugPrint("Evaluation Response: $response");

      if (response['success'] == true) {
        final model = PatientEvaluationModel.fromJson(response);
        patientEval = model.data;
        notifyListeners();
      }
    } catch (e) {
      _handleError(context, e);
    } finally {
      _setLoading(ProfileLoading.evaluation, false);
    }
  }

  Future<void> _fetchMedicalReport(BuildContext context) async {
    _setLoading(ProfileLoading.medicalReport, true);

    patientReports.clear();

    try {
      final response =
          await NetworkService.get(GwcApi.getPatientDataUrl("Reports"));

      debugPrint("Medical Report Response: $response");

      if (response['success'] == true) {
        final model = PatientReportsModel.fromJson(response);

        patientReports = model.data ?? [];

        notifyListeners();
      }
    } catch (e) {
      _handleError(context, e);
    } finally {
      _setLoading(ProfileLoading.medicalReport, false);
    }
  }

  Future<void> _fetchMealProtocol(BuildContext context) async {
    _setLoading(ProfileLoading.mealProtocol, true);

    patientMealProtocol.clear();

    try {
      final response =
          await NetworkService.get(GwcApi.getPatientDataUrl("Meal_Protocol"));

      debugPrint("Meal Protocol Response: $response");

      if (response['success'] == true) {
        final model = PatientReportsModel.fromJson(response);

        patientMealProtocol = model.data ?? [];

        notifyListeners();
      }
    } catch (e) {
      _handleError(context, e);
    } finally {
      _setLoading(ProfileLoading.mealProtocol, false);
    }
  }
}
