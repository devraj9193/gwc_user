import 'dart:convert';

import 'package:flutter/material.dart';

import '../model/error_model.dart';
import '../model/success_message_model.dart';
import '../utils/api_urls.dart';
import '../utils/app_config.dart';
import '../utils/network_service.dart';

enum LoadingType {
  getDash,
  submitGRR,
}

class DashboardProvider extends ChangeNotifier {
  bool isGetDash = false;
  bool isSubmitGrr = false;
  ErrorModel? errorModel;

  Future<void> submitGrr(
      BuildContext context,
      String type,
      String duration,
  {bool isEval = false}
      ) async {
    setLoading(true, type: LoadingType.submitGRR);

    try {
      final res = await NetworkService.post(
        submitGrrVideoDurationUrl,
        {
          "video_type": type,
          "duration": duration,
        },
      );

      if (res['status'] == 200) {
        // ✅ Already a map, no need to decode again
        final model = SuccessMessageModel.fromJson(res);
        print("Video logs : ${model.errorMsg}");

        if(isEval){}else{
        // ✅ Now this will work
        Navigator.pop(context);}
      } else {
        final error = ErrorModel.fromJson(res);
        AppConfig().showSnackbar(
          context,
          error.message ?? 'Something went wrong',
          isError: true,
        );
      }
    } catch (e) {
      AppConfig().showSnackbar(context, e.toString(), isError: true);
    } finally {
      setLoading(false, type: LoadingType.submitGRR);
    }
  }

  void setLoading(bool value, {required LoadingType type}) {
    switch (type) {
      case LoadingType.getDash:
        isGetDash = value;
        break;
      case LoadingType.submitGRR:
        isSubmitGrr = value;
        break;
    }
    notifyListeners();
  }
}
