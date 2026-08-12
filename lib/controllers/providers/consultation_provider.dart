import 'dart:convert';
import 'package:flutter/material.dart';

import '../../model/consultation_model/appointment_booking/appointment_book_model.dart';
import '../../model/consultation_model/ppc_slots_model.dart';
import '../../model/shift_slots_model/unique_slots_model.dart';
import '../../screens/dashboard_screen.dart';
import '../../utils/api_urls.dart';
import '../../utils/app_config.dart';
import '../../utils/navigation_helper.dart';
import '../../utils/network_service.dart';
import '../models/error_model.dart';
import '../models/eval_models/eval_answers_model.dart';

enum ConsultationType { consultationSlots, ppcSlots, book }

class ConsultationProvider extends ChangeNotifier {
  final pref = AppConfig().preferences;
  final String otherText = "Other";

  final Set<ConsultationType> _loadingTypes = {};

  // -------------------- LOADING --------------------

  bool isLoading(ConsultationType type) => _loadingTypes.contains(type);

  void _setLoading(ConsultationType type, bool value) {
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

  /// ==============================
  /// 🔹 COMMON ERROR HANDLER
  /// ==============================

  void _handleError(BuildContext context, Object error) {
    AppConfig().showSnackbar(
      context,
      "Error: $error",
      isError: true,
    );
  }

  // ======== Evaluation Data ========
  List<UniqueSlot> newConsultationSlotList = [];
  String selectedLanguage = "English";
  final lang = <String>{};
  List<String> availableLanguages = [];

  void changeLanguage(String value) {
    selectedLanguage = value;
    notifyListeners();
  }

  Future<void> fetchConsultationSlots(
      BuildContext context, String selectedDate) async {
    _setLoading(ConsultationType.consultationSlots, true);

    try {
      newConsultationSlotList.clear();
      availableLanguages.clear();
      lang.clear();

      final response = await NetworkService.get(
        GwcApi.getConsultationSlotsUrl(selectedDate),
      );

      if (response['status'].toString() == '200') {
        final model = UniqueSlotsModel.fromJson(response);

        for (var e in model.uniqueSlots) {
          if (e.isShow != 0) {
            newConsultationSlotList.add(e);

            final slotLang = e.languages.toString().split(",");

            lang.addAll(slotLang.map((e) => e.trim()));
          }
        }

        availableLanguages = lang.toList();

        if (availableLanguages.isNotEmpty) {
          if (!availableLanguages.contains(selectedLanguage)) {
            selectedLanguage = availableLanguages.first;
          }
        }
      }
    } catch (e, s) {
      debugPrint("ERROR $e $s");
    } finally {
      _setLoading(ConsultationType.consultationSlots, false);
    }
  }

  // ======== Country Details ========
  List<MatchedPpcSlot>? ppcNewSlotList = [];

  Future<void> fetchPpcSlots(
      BuildContext context, String selectedDate, String doctorId) async {
    _setLoading(ConsultationType.ppcSlots, true);
    ppcNewSlotList?.clear();
    try {
      final res = await NetworkService.get(
          GwcApi.getPpcAppointmentSlotUrl(selectedDate, doctorId));

      if (res['response']['Status'].toString().toLowerCase() == "success") {
        final model = PpcSlotsModel.fromJson(res);
        ppcNewSlotList = model.matchedPpcSlots;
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
    _setLoading(ConsultationType.ppcSlots, false);
  }

  // ======== SUBMIT BOOK ========
  Future<void> bookSlot(BuildContext context,
      {required Map<String, dynamic> payload}) async {
    _setLoading(ConsultationType.book, true);

    debugPrint("BOOK SLOT PAYLOAD : $payload");

    try {
      final response = await NetworkService.post(
        GwcApi.bookExplanationCallApiUrl(),
        payload,
      );

      if (response['status'] == true) {
        final model = AppointmentBookingModel.fromJson(response);
        pref?.setString(AppConfig.appointmentId, model.appointmentId ?? '');

        AppConfig().showSnackbar(context, model.data ?? "Booked successfully");
        NavigationHelper.pushAndRemoveUntil(
            context, const DashboardScreen(index: 0));
      } else {
        _handleError(
            context, response['errors']?.toString() ?? "Something went wrong");
      }
    } catch (e) {
      _handleError(context, e);
    } finally {
      _setLoading(ConsultationType.book, false);
    }
  }
}
