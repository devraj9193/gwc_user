import 'package:flutter/material.dart';

import '../../utils/api_urls.dart';
import '../../utils/app_config.dart';
import '../../utils/network_service.dart';

enum MedicalReportLoading { mrReportRead }

class MedicalReportProvider extends ChangeNotifier {
  final pref = AppConfig().preferences;

  final Set<MedicalReportLoading> _loading = {};

  bool isLoading(MedicalReportLoading type) {
    return _loading.contains(type);
  }

  void _setLoading(MedicalReportLoading type, bool value) {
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

  Future<void> fetchSlots(BuildContext context, String selectedDate) async {
    _setLoading(MedicalReportLoading.mrReportRead, true);

    errorMessage = null;

    try {
      final response = await NetworkService.get(GwcApi.mrReportReadUrl);

      if (response is! Map<String, dynamic>) {
        throw Exception('Invalid slots API response');
      }

      if (response['status'] == true) {
      } else {}

      notifyListeners();
    } catch (e) {
      errorMessage = 'Unable to load orientation call slots.';
      _handleError(context, e);
    } finally {
      _setLoading(MedicalReportLoading.mrReportRead, false);
    }
  }
}
