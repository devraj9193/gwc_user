import 'package:flutter/material.dart';

import '../../model/explanation_call_models/book_slots_model.dart';
import '../../model/explanation_call_models/booked_slots_model.dart';
import '../../model/explanation_call_models/slots_model.dart';
import '../../utils/api_urls.dart';
import '../../utils/app_config.dart';
import '../../utils/network_service.dart';

/// 🔹 Loading Types
enum ExplanationCallLoading { bookedSlots, slots, bookSlots }

class ExplanationCallProvider extends ChangeNotifier {
  /// ==============================
  /// 🔹 LOADING HANDLER
  /// ==============================

  final Set<ExplanationCallLoading> _loading = {};

  bool isLoading(ExplanationCallLoading type) => _loading.contains(type);

  void _setLoading(ExplanationCallLoading type, bool value) {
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

  List<BookedExplanationCall> bookedSlots = [];
  ExplanationCall? explanationCall;
  BookSlotsModel? bookSlotsResponse;

  /// ==============================
  /// 🔹 FETCH AVAILABLE SLOTS
  /// ==============================

  bool hasBookedSlotForDate(String date) {
    return bookedSlots.any((e) => e.date == date);
  }

  BookedExplanationCall? getBookedSlot(String date) {
    try {
      return bookedSlots.firstWhere((e) => e.date == date);
    } catch (e) {
      return null;
    }
  }

  Future<void> fetchCallSlots(BuildContext context, String date) async {
    _setLoading(ExplanationCallLoading.slots, true);

    try {
      final response = await NetworkService.get(
        GwcApi.getExplanationCallSlotsApiUrl(date),
      );

      if (response['status'] == true) {
        explanationCall = ExplanationCallSlotsModel.fromJson(response).data;
      } else {
        explanationCall = null;
      }
    } catch (e) {
      _handleError(context, e);
    } finally {
      _setLoading(ExplanationCallLoading.slots, false);
    }
  }

  /// ==============================
  /// 🔹 FETCH BOOKED SLOTS
  /// ==============================

  Future<void> fetchBookedCallSlots(BuildContext context) async {
    _setLoading(ExplanationCallLoading.bookedSlots, true);

    try {
      final response = await NetworkService.post(
        GwcApi.getBookedExplanationCallSlotsApiUrl(),
        {},
      );

      if (response['status'] == true) {
        bookedSlots =
            BookedExplanationCallSlotsModel.fromJson(response).data ?? [];
      } else {
        bookedSlots.clear();
      }
    } catch (e) {
      _handleError(context, e);
    } finally {
      _setLoading(ExplanationCallLoading.bookedSlots, false);
    }
  }

  /// ==============================
  /// 🔹 BOOK SLOT
  /// ==============================

  Future<void> bookCallSlot(BuildContext context,
      {required Map<String, dynamic> payload}) async {
    _setLoading(ExplanationCallLoading.bookSlots, true);

    debugPrint("BOOK SLOT PAYLOAD : $payload");

    try {
      final response = await NetworkService.post(
        GwcApi.bookExplanationCallApiUrl(),
        payload,
      );

      if (response['status'] == true) {
        bookSlotsResponse = BookSlotsModel.fromJson(response);

        AppConfig().showSnackbar(
          context,
          bookSlotsResponse?.message ?? "Booked successfully",
        );
        await fetchBookedCallSlots(context);
        // NavigationHelper.push(
        //   context,
        //   const DashboardScreen(index: 0),
        // );
      } else {
        AppConfig().showSnackbar(
          context,
          response['errors']?.toString() ?? "Something went wrong",
          isError: true,
        );
      }
    } catch (e) {
      _handleError(context, e);
    } finally {
      _setLoading(ExplanationCallLoading.bookSlots, false);
    }
  }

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

  /// ==============================
  /// 🔹 RESET (OPTIONAL)
  /// ==============================

  void reset() {
    bookedSlots.clear();
    explanationCall = null;
    bookSlotsResponse = null;
    _loading.clear();
    notifyListeners();
  }
}
