import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import '../../model/error_model.dart';
import '../../utils/network_service.dart';
import '../model/login_model/login_otp_model.dart';
import '../model/login_model/resend_otp_model.dart';
import '../model/new_user_model/about_program_model/about_program_model.dart';
import '../new_screens/eval_screens/eval_screen.dart';
import '../screens/dashboard_screen.dart';
import '../screens/evalution_form/evaluation_form_screen.dart';
import '../utils/api_urls.dart';
import '../utils/app_config.dart';

enum LoadingType { getOtp, login, logout, profile, aboutProgram }

class AuthProvider with ChangeNotifier {
  final _pref = AppConfig().preferences!;
  final Set<LoadingType> _loadingTypes = {};

  final TextEditingController phoneController = TextEditingController();
  final TextEditingController otpController = TextEditingController();

  bool isPhone(String input) =>
      RegExp(r'^(?:[+0]9)?[0-9]{10}$').hasMatch(input);

  bool isEmail(String input) =>
      RegExp(r'^[\w-]+(\.[\w-]+)*@([\w-]+\.)+[a-zA-Z]{2,7}$').hasMatch(input);

  String otpMessage = "Sending OTP";
  bool otpSent = false;
  bool enableResendOtp = false;
  int resendTimer = 0;
  String countryCode = '+91';
  Timer? _timer;
  Function? bottomSheetSetState;

  // Get loading state
  bool isLoading(LoadingType type) => _loadingTypes.contains(type);

  void _setLoading(LoadingType type, bool value) {
    value ? _loadingTypes.add(type) : _loadingTypes.remove(type);
    notifyListeners();
  }

  void startTimer() {
    resendTimer = 60;
    enableResendOtp = false;
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (resendTimer == 0) {
        enableResendOtp = true;
        timer.cancel();
      } else {
        resendTimer--;
      }

      try {
        bottomSheetSetState?.call(() {});
      } catch (e) {
        // Safely catch if the bottomSheet was disposed
        debugPrint("bottomSheetSetState call failed: $e");
      }

      notifyListeners();
    });
  }

  Future<bool> getOtp(BuildContext context, {bool isFromResend = false}) async {
    _setLoading(LoadingType.getOtp, true);
    otpSent = true;
    if (isFromResend) startTimer();

    try {

      final input = phoneController.text.trim();

      final body = isPhone(input)
          ? {"phone": input}
          : {"email": input};

      final res = await NetworkService.post(
        getOtpUrl,
        body,
        useToken: false,
      );

      if (res['status'] == 200) {
        final model = GetOtpResponse.fromJson(res);
        otpMessage = "OTP Sent";
        otpSent = false;
        enableResendOtp = false;

        if (!isFromResend) startTimer();
        if (!kReleaseMode) {
          if (model.otp != null && model.otp!.isNotEmpty) {
            otpController.text = model.otp!;
          }
        }
        return true; // ✅ success
      } else {
        final error = ErrorModel.fromJson(res);
        AppConfig().showSnackbar(context, error.message ?? 'Login failed',
            isError: true);
      }
    } catch (e) {
      AppConfig().showSnackbar(context, e.toString(), isError: true);
    } finally {
      _setLoading(LoadingType.getOtp, false);
    }

    return false; // ✅ failure
  }

  Future<void> login(BuildContext context) async {
    _setLoading(LoadingType.login, true);

    try {
      final input = phoneController.text.trim();

      final body = isPhone(input)
          ? {
        "phone": input,
        "otp": otpController.text,
        "web_device_token": _pref.getString(AppConfig.FCM_WEB_TOKEN) ?? "",
      }
          : {
        "email": input,
        "otp": otpController.text,
        "web_device_token": _pref.getString(AppConfig.FCM_WEB_TOKEN) ?? "",
      };

      final res = await NetworkService.post(
        loginWithOtpUrl,
       body,
        useToken: false,
      );

      if (res['status'] == 200) {
        final model = loginOtpFromJson(jsonEncode(res));
        _pref.setBool(AppConfig.isLogin, true);
        _pref.setString(AppConfig().BEARER_TOKEN, model.accessToken ?? '');
        _pref.setInt(AppConfig.userId, model.user?.id ?? 0);
        _pref.setString(AppConfig.User_Name, model.currentUser ?? '');
        _pref.setString(AppConfig.User_gender, model.user?.gender ?? '');

        _pref.setString(
            AppConfig.EVAL_STATUS, model.userEvaluationStatus ?? '');

        if (model.user != null) {
          _pref.setString(
              AppConfig().userDetails, jsonEncode(model.user!.toJson()));
        }

        final navTarget = (model.userEvaluationStatus == "no_evaluation" ||
                model.userEvaluationStatus == "pending")
            ?
        // const EvalScreen()
        const EvaluationFormScreen()
            : const DashboardScreen(index: 0);

        Navigator.of(context).pushAndRemoveUntil(
          MaterialPageRoute(builder: (_) => navTarget),
          (route) => false,
        );
      } else {
        final error = ErrorModel.fromJson(res);
        AppConfig().showSnackbar(context, error.message ?? 'Login failed',
            isError: true);
      }
    } catch (e) {
      AppConfig().showSnackbar(context, e.toString(), isError: true);
    } finally {
      _setLoading(LoadingType.login, false);
    }
  }

  void clearTimer() {
    _timer?.cancel();
    resendTimer = 0;
    enableResendOtp = false;
    notifyListeners();
  }

  @override
  void dispose() {
    _timer?.cancel();
    phoneController.dispose();
    otpController.dispose();
    super.dispose();
  }

  /// Fetch About Program Details (Feedback, Testimonial, and Eval Video)
  String evalVideoUrl = '';

  Future<void> fetchAboutProgramDetails(BuildContext context) async {
    _setLoading(LoadingType.aboutProgram, true);

    try {
      // Fetch data from API (assume it returns decoded JSON Map)
      final Map<String, dynamic> response = await NetworkService.get(getAboutProgramUrl);

      // ✅ Debug print the response Map
      print('🔹 Response: $response');

      // Check status from the API JSON
      if (response['status'].toString() == "200") {
        // Parse model
        final model = AboutProgramModel.fromJson(response);

        if (model.uploadReportVideo != null && model.uploadReportVideo!.isNotEmpty) {
          evalVideoUrl = model.uploadReportVideo!;
          print('🎥 Eval Video URL: $evalVideoUrl');
        } else {
          evalVideoUrl = '';
          print('⚠️ No Eval Video found.');
        }

      } else if (response['status'].toString() == "500") {
        // Server error
        AppConfig().showSnackbar(
          context,
          AppConfig.oopsMessage,
          isError: true,
        );
      } else {
        // API or unknown error
        final error = ErrorModel.fromJson(response);
        AppConfig().showSnackbar(
          context,
          error.message ?? 'Something went wrong',
          isError: true,
        );
      }
    } catch (e) {
      // Exception handling
      print('❌ Exception: $e');
      AppConfig().showSnackbar(
        context,
        e.toString(),
        isError: true,
      );
    } finally {
      _setLoading(LoadingType.aboutProgram, false);
    }
  }

}
