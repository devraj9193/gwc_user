import 'package:flutter/material.dart';

import '../../utils/api_urls.dart';
import '../../utils/app_config.dart';
import '../../utils/network_service.dart';
import '../models/orientation_call_slots_model/orientation_call_appointment_details_model.dart';
import '../models/orientation_call_slots_model/orientation_call_slots_model.dart';

enum OrientationCallLoading { slots, appointmentDetails, book, reschedule }

class OrientationCallProvider extends ChangeNotifier {
  final pref = AppConfig().preferences;

  final Set<OrientationCallLoading> _loading = {};

  bool isLoading(OrientationCallLoading type) {
    return _loading.contains(type);
  }

  void _setLoading(OrientationCallLoading type, bool value) {
    if (value) {
      _loading.add(type);
    } else {
      _loading.remove(type);
    }

    notifyListeners();
  }

  String? errorMessage;

  void _handleError(BuildContext context, Object error) {
    AppConfig().showSnackbar(context, "Error: $error", isError: true);
  }

  // ============================================================
  // SLOTS
  // ============================================================

  SlotsData? slotsData;

  List<OrientationSlots> slots = [];

  Future<void> fetchSlots(BuildContext context, String selectedDate) async {
    _setLoading(OrientationCallLoading.slots, true);

    errorMessage = null;

    try {
      final response = await NetworkService.get(
          GwcApi.orientationCallSlotsApiUrl(selectedDate));

      if (response is! Map<String, dynamic>) {
        throw Exception('Invalid slots API response');
      }

      if (response['status'] == true) {
        final model = OrientationCallSlotsModel.fromJson(response);

        slotsData = model.data;
        slots = model.data?.slots ?? [];
      } else {
        slotsData = null;
        slots = [];
      }

      notifyListeners();
    } catch (e) {
      errorMessage = 'Unable to load orientation call slots.';

      slotsData = null;
      slots = [];

      _handleError(context, e);
    } finally {
      _setLoading(OrientationCallLoading.slots, false);
    }
  }

  // ============================================================
  // APPOINTMENT DETAILS
  // ============================================================

  OrientationCallAppointmentDetailsModel? detailsModel;

  Appointment? appointmentDetails;

  Future<void> fetchAppointmentDetails(BuildContext context) async {
    _setLoading(OrientationCallLoading.appointmentDetails, true);

    errorMessage = null;

    // Important:
    // Clear previous date's appointment immediately.
    appointmentDetails = null;

    try {
      final response =
          await NetworkService.get(GwcApi.orientationCallDetailsUrl());

      if (response is! Map<String, dynamic>) {
        throw Exception('Invalid appointment details API response');
      }

      if (response['status'] == true) {
        final model = OrientationCallAppointmentDetailsModel.fromJson(response);

        detailsModel = model;

        appointmentDetails = model.data?.appointment;
      } else {
        detailsModel = null;
        appointmentDetails = null;
      }

      notifyListeners();
    } catch (e) {
      detailsModel = null;
      appointmentDetails = null;

      errorMessage = 'Unable to load appointment details.';

      _handleError(context, e);
    } finally {
      _setLoading(OrientationCallLoading.appointmentDetails, false);
    }
  }

  // ============================================================
  // BOOK
  // ============================================================

  Future<bool> bookApi(
      {required BuildContext context,
      required Map<String, dynamic> bookDetails}) async {
    _setLoading(OrientationCallLoading.book, true);

    debugPrint("BOOK PAYLOAD : $bookDetails");

    try {
      final res = await NetworkService.post(
          GwcApi.orientationCallBookUrl(), bookDetails);

      if (res["status"] == true) {
        AppConfig().showSnackbar(
            context, res['message'] ?? 'Orientation call booked successfully');

        return true;
      }

      AppConfig().showSnackbar(
          context, res["message"] ?? 'Unable to book orientation call',
          isError: true);

      return false;
    } catch (e) {
      AppConfig().showSnackbar(context, "Error $e", isError: true);

      return false;
    } finally {
      _setLoading(OrientationCallLoading.book, false);
    }
  }

  // ============================================================
  // RESCHEDULE
  // ============================================================

  Future<bool> rescheduleApi(
      {required BuildContext context,
      required Map<String, dynamic> rescheduleDetails}) async {
    _setLoading(OrientationCallLoading.reschedule, true);

    debugPrint("RESCHEDULE PAYLOAD : $rescheduleDetails");

    try {
      final res = await NetworkService.post(
          GwcApi.orientationCallRescheduleUrl(), rescheduleDetails);

      if (res["status"] == true) {
        AppConfig().showSnackbar(
          context,
          res['message'] ?? 'Orientation call rescheduled successfully',
        );

        return true;
      }

      AppConfig().showSnackbar(
          context, res["message"] ?? 'Unable to reschedule orientation call',
          isError: true);

      return false;
    } catch (e) {
      AppConfig().showSnackbar(context, "Error $e", isError: true);

      return false;
    } finally {
      _setLoading(OrientationCallLoading.reschedule, false);
    }
  }
}
