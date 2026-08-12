import 'package:flutter/material.dart';

import '../../model/dashboard_model/report_upload_model/child_report_list_model.dart';
import '../../model/dashboard_model/report_upload_model/report_list_model.dart';
import '../../model/home_remedies_model/home_remedies_model.dart';
import '../../utils/api_urls.dart';
import '../../utils/app_config.dart';
import '../../utils/network_service.dart';

/// 🔹 Loading Types
enum HomeRemediesLoading { getHomeRemedies, getUserReports }

class HomeRemediesProvider extends ChangeNotifier {
  /// ==============================
  /// 🔹 LOADING HANDLER
  /// ==============================

  final Set<HomeRemediesLoading> _loading = {};

  bool isLoading(HomeRemediesLoading type) => _loading.contains(type);

  void _setLoading(HomeRemediesLoading type, bool value) {
    if (value) {
      _loading.add(type);
    } else {
      _loading.remove(type);
    }
    notifyListeners();
  }

  /// ==============================
  /// 🔹 STATE VARIABLES
  /// ==============================

  HomeRemedy? selectedRemedies;

  List<HomeRemedy> allList = [];
  List<HomeRemedy> generalList = [];
  List<HomeRemedy> phaseList = [];

  List<ChildReportListModel> userReport = [];
  List<ChildReportListModel> prescriptionReport = [];
  List<ChildReportListModel> mrReport = [];
  List<ChildReportListModel> gmgReport = [];
  List<ChildReportListModel> endReport = [];
  List<ChildReportListModel> supportDocs = [];

  List<Map<String, String>> myTabs = [];

  /// ==============================
  /// 🔹 FETCH HOME REMEDIES
  /// ==============================

  Future<void> fetchHomeRemedies(BuildContext context) async {
    _setLoading(HomeRemediesLoading.getHomeRemedies, true);

    try {
      /// 🔹 CLEAR OLD DATA (IMPORTANT)
      allList.clear();
      generalList.clear();
      phaseList.clear();

      final response = await NetworkService.get(
        GwcApi.getHomeRemediesApiUrl(),
      );

      if (response['status'] == 200) {
        final model = HomeRemediesModel.fromJson(response);

        allList = model.data.homeRemedies;

        /// 🔹 SPLIT DATA
        for (var e in allList) {
          if (e.isGeneral == "0") {
            generalList.add(e);
          } else {
            phaseList.add(e);
          }
        }

        /// 🔹 SET DEFAULT SELECTED
        if (generalList.isNotEmpty) {
          selectedRemedies = generalList.first;
        } else if (phaseList.isNotEmpty) {
          selectedRemedies = phaseList.first;
        } else {
          selectedRemedies = null;
        }
      } else {
        /// 🔹 HANDLE API FAILURE
        selectedRemedies = null;
      }
    } catch (e) {
      _handleError(context, e);
    } finally {
      _setLoading(HomeRemediesLoading.getHomeRemedies, false);
    }
  }

  /// ==============================
  /// 🔹 SELECT REMEDY
  /// ==============================

  void selectRemedy(HomeRemedy remedy) {
    selectedRemedies = remedy;
    notifyListeners();
  }

  /// ==============================
  /// 🔹 ERROR HANDLER
  /// ==============================

  void _handleError(BuildContext context, Object error) {
    AppConfig().showSnackbar(
      context,
      "Error: $error",
      isError: true,
    );
  }

  Future<void> fetchUserReports(BuildContext context) async {
    _setLoading(HomeRemediesLoading.getUserReports, true);

    try {
      /// 🔹 CLEAR OLD DATA
      userReport.clear();
      prescriptionReport.clear();
      mrReport.clear();
      gmgReport.clear();
      endReport.clear();
      supportDocs.clear();
      myTabs.clear();

      final response = await NetworkService.get(
        GwcApi.getUserReportListUrl(),
      );

      if (response['status'] == 200) {
        final model = GetReportListModel.fromJson(response);

        if (model.data != null) {
          for (var e in model.data!) {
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
        }

        /// 🔹 BUILD TABS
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

      } else {
        _handleError(context, "Failed to fetch reports");
      }

    } catch (e) {
      _handleError(context, e);
    } finally {
      _setLoading(HomeRemediesLoading.getUserReports, false);
    }
  }
  /// ==============================
  /// 🔹 RESET
  /// ==============================
  void reset() {
    _loading.clear();

    /// remedies
    allList.clear();
    generalList.clear();
    phaseList.clear();
    selectedRemedies = null;

    /// reports
    userReport.clear();
    prescriptionReport.clear();
    mrReport.clear();
    gmgReport.clear();
    endReport.clear();
    supportDocs.clear();
    myTabs.clear();

    notifyListeners();
  }
}
