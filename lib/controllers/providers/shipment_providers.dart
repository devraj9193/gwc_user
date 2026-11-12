import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../model/evaluation_from_models/get_country_details_model.dart';
import '../../model/ship_track_model/get_office_holidays_model.dart';
import '../../model/ship_track_model/service_ability_model.dart';
import '../../model/ship_track_model/shopping_model/child_get_shopping_model.dart';
import '../../model/ship_track_model/shopping_model/get_shopping_model.dart';
import '../../model/ship_track_model/sipping_approve_model.dart';
import '../../model/ship_track_model/user_address_model/get_user_address_model.dart';
import '../../model/ship_track_model/user_address_model/send_user_address_model.dart';
import '../../utils/api_urls.dart';
import '../../utils/app_config.dart';
import '../../utils/network_service.dart';
import '../../widgets/loading_indicator.dart';

enum ShipmentLoading {
  getOfficeHolidays,
  address,
  submit,
  updateAddress,
  pinCode,
  getShipmentItems,
}

class ShipmentProviders extends ChangeNotifier {
  /// LOADING HANDLER
  final Set<ShipmentLoading> _loading = {};

  bool isLoading(ShipmentLoading type) => _loading.contains(type);

  bool _disposed = false;

  void _safeNotify() {
    if (!_disposed) {
      notifyListeners();
    }
  }

  void _setLoading(ShipmentLoading type, bool value) {
    value ? _loading.add(type) : _loading.remove(type);

    _safeNotify();
  }

  /// CONTROLLERS
  final phoneController = TextEditingController();
  final address1Controller = TextEditingController();
  final address2Controller = TextEditingController();
  final cityController = TextEditingController();
  final stateController = TextEditingController();
  final countryController = TextEditingController();
  final pinCodeController = TextEditingController();

  /// ---------------------------
  /// GET OFFICE HOLIDAYS
  /// ---------------------------
  List<OfficeHolidays>? officeHolidays = [];

  Future<void> getOfficeHolidaysData(BuildContext context) async {
    _setLoading(ShipmentLoading.getOfficeHolidays, true);

    try {
      final result = await NetworkService.get(
        GwcApi.getOfficeHolidaysApiUrl(),
      );

      debugPrint('OFFICE HOLIDAYS RESPONSE: $result');
      debugPrint('OFFICE HOLIDAYS DATA TYPE: ${result['data'].runtimeType}');

      if (result['status'] == 200) {
        final model = GetOfficeHolidaysModel.fromJson(result);
        officeHolidays = model.data;
        _safeNotify();
      }
    } catch (e, stackTrace) {
      debugPrint('Office holidays error: $e');
      debugPrintStack(stackTrace: stackTrace);
    } finally {
      _setLoading(ShipmentLoading.getOfficeHolidays, false);
    }
  }

  bool isOfficeHoliday(DateTime date) {
    final DateTime normalizedDate = DateUtils.dateOnly(date);

    return (officeHolidays ?? []).any((holiday) {
      final String? holidayDateString = holiday.date;

      if (holidayDateString == null ||
          holidayDateString.isEmpty ||
          holidayDateString == 'null') {
        return false;
      }

      final DateTime? holidayDate = DateTime.tryParse(holidayDateString);

      return holidayDate != null &&
          DateUtils.isSameDay(
            DateUtils.dateOnly(holidayDate),
            normalizedDate,
          );
    });
  }

  /// DATA
  GetUserAddressModel? getUserAddress;

  String fullAddress = "";
  int etd = 0;
  DateTime selectedDate = DateTime.now();

  /// ---------------------------
  /// GET USER ADDRESS
  /// ---------------------------
  Future<void> getUserAddressData(BuildContext context) async {
    _setLoading(ShipmentLoading.address, true);
    try {
      final result = await NetworkService.get(GwcApi.getUserAddressApiUrl());

      if (result['status'] == 200) {
        final model = GetUserAddressModel.fromJson(result);
        getUserAddress = model;

        String? pho;

        if (getUserAddress?.data?.user?.phone2 ==
            getUserAddress?.data?.user?.phone) {
          pho = getUserAddress?.data?.user?.phone;
        } else if (getUserAddress?.data?.user?.phone2 == "null" ||
            (getUserAddress?.data?.user?.phone2 ?? '').isEmpty) {
          pho = getUserAddress?.data?.user?.phone;
        } else {
          pho = getUserAddress?.data?.user?.phone2;
        }

        fullAddress = "${getUserAddress?.data?.user?.address}, "
            "${getUserAddress?.data?.address2}, "
            "${getUserAddress?.data?.city}, "
            "${getUserAddress?.data?.state}, "
            "${getUserAddress?.data?.country} - "
            "${getUserAddress?.data?.user?.pincode}.\nMob : $pho";

        phoneController.text = pho ?? "";
        address1Controller.text = getUserAddress?.data?.user?.address ?? "";
        address2Controller.text = getUserAddress?.data?.address2 ?? "";
        pinCodeController.text = getUserAddress?.data?.user?.pincode ?? "";
        cityController.text = getUserAddress?.data?.city ?? "";
        stateController.text = getUserAddress?.data?.state ?? "";
        countryController.text = getUserAddress?.data?.country ?? "";

        await chkServiceAbility(
            context, getUserAddress?.data?.user?.pincode ?? '');
      }
    } catch (e) {
      AppConfig().showSnackbar(context, "Error $e", isError: true);
    } finally {
      _setLoading(ShipmentLoading.address, false);
    }
  }

  /// ---------------------------
  /// CHECK SERVICE ABILITY
  /// ---------------------------
  // Future<void> chkServiceAbility(BuildContext context, String pinCode) async {
  //   try {
  //     debugPrint("📌 Function called with pincode: $pinCode");
  //
  //     final result = await NetworkService.post(
  //       GwcApi.availablePartnerApiUrl(pinCode),
  //       {},
  //     );
  //
  //     debugPrint("📦 API Status: ${result["status"]}");
  //
  //     if (result["status"] == 200) {
  //       final data = result["data"];
  //
  //       debugPrint("📦 Data Status: ${data?["status"]}");
  //
  //       /// 🚨 Invalid Pincode
  //       if (data != null && data["status"].toString() == "404") {
  //         etd = 5;
  //         debugPrint("❌ Invalid Pincode → ETD = 5");
  //       } else {
  //         final model = AvailableCouriersModel.fromJson(result);
  //
  //         final couriers =
  //             model.data?.data?.availableCourierCompanies ?? [];
  //
  //         debugPrint("🚚 Courier Count: ${couriers.length}");
  //
  //         if (couriers.isNotEmpty) {
  //           /// 🔍 Print each courier days
  //           for (var e in couriers) {
  //             debugPrint("➡️ Courier Days: ${e.estimatedDeliveryDays}");
  //           }
  //
  //           final daysList = couriers
  //               .map((e) =>
  //           int.tryParse(e.estimatedDeliveryDays ?? "0") ?? 0)
  //               .where((d) => d > 0)
  //               .toList();
  //
  //           debugPrint("📊 Valid Days List: $daysList");
  //
  //           if (daysList.isNotEmpty) {
  //             final maxDays =
  //             daysList.reduce((a, b) => a > b ? a : b);
  //
  //             etd = maxDays + 1;
  //
  //             debugPrint("✅ Max Days: $maxDays");
  //             debugPrint("✅ Final ETD (max + 1): $etd");
  //           } else {
  //             etd = 5;
  //             debugPrint("⚠️ No valid days → ETD = 5");
  //           }
  //         } else {
  //           etd = 5;
  //           debugPrint("⚠️ No couriers → ETD = 5");
  //         }
  //       }
  //     } else {
  //       etd = 5;
  //       debugPrint("❌ API failed → ETD = 5");
  //     }
  //
  //     notifyListeners();
  //   } catch (e) {
  //     etd = 5;
  //     debugPrint("🔥 Error: $e");
  //   }
  // }
  Future<void> chkServiceAbility(BuildContext context, String pinCode) async {
    try {
      final result =
          await NetworkService.post(GwcApi.availablePartnerApiUrl(pinCode), {});

      if (result["status"] == 200) {
        final data = result["data"];

        /// 🚨 Handle Invalid PinCode
        if (data["status"] == 404) {
          etd = 5;
        } else {
          final model = AvailableCouriersModel.fromJson(result);

          int? days = model.data?.data?.availableCourierCompanies
              ?.map((e) => int.tryParse(e.estimatedDeliveryDays ?? "0") ?? 0)
              .where((d) => d >= 0)
              .fold<int>(0, (prev, curr) => curr > prev ? curr : prev);

          etd = (days ?? 0) + 1;
        }
      } else {
        etd = 5;
      }

      _safeNotify();
    } catch (e) {
      etd = 5;
      debugPrint("Error:$e");
      // AppConfig().showSnackbar(context, "Error $e", isError: true);
    }
  }

  /// ---------------------------
  /// FETCH PIN CODE
  /// ---------------------------

  Future<void> fetchCountry(BuildContext context) async {
    /// SHOW LOADING POPUP
    Navigator.of(context).push(
      PageRouteBuilder(
        opaque: false,
        pageBuilder: (_, __, ___) => const LoadingIndicator(),
      ),
    );

    try {
      final res = await NetworkService.get(
        GwcApi.getPinCodeFormApiUrl(pinCodeController.text),
      );

      if (res["status"] == 200) {
        final model = GetCountryDetailsModel.fromJson(res);

        if (model.response != null &&
            model.response!.postOffice != null &&
            model.response!.postOffice!.isNotEmpty) {
          stateController.text = model.response!.postOffice!.first.state ?? '';

          cityController.text =
              model.response!.postOffice!.first.district ?? '';

          countryController.text =
              model.response!.postOffice!.first.country ?? '';

          _safeNotify();
        } else {
          AppConfig().showSnackbar(
            context,
            "Please Enter Valid Pincode",
            isError: true,
            bottomPadding: 100,
          );
        }
      } else {
        AppConfig().showSnackbar(
          context,
          "Please Enter Valid Pincode",
          isError: true,
          bottomPadding: 100,
        );
      }
    } catch (e) {
      AppConfig().showSnackbar(
        context,
        "Error $e",
        isError: true,
        bottomPadding: 100,
      );
    }

    /// CLOSE LOADING
    Navigator.pop(context);
  }

  /// ---------------------------
  /// UPDATE ADDRESS
  /// ---------------------------

  Future<void> updateAddress(BuildContext context) async {
    _setLoading(ShipmentLoading.updateAddress, true);

    Map<String, dynamic> body = {
      'phone2': phoneController.text,
      "flat_no": address1Controller.text,
      "address": address2Controller.text,
      "pincode": pinCodeController.text,
      "city": cityController.text,
      "state": stateController.text,
      "country": countryController.text,
    };
    try {
      final result =
          await NetworkService.post(GwcApi.sendUserAddressApiUrl(), body);

      if (result["status"] == 200) {
        final model = SendUserAddressModel.fromJson(result);
        await getUserAddressData(context);
        AppConfig().showSnackbar(context, model.errorMsg ?? "");
      } else {
        AppConfig().showSnackbar(context, result["message"], isError: true);
      }
    } catch (e) {
      AppConfig().showSnackbar(context, "Error $e", isError: true);
    } finally {
      _setLoading(ShipmentLoading.updateAddress, false);
    }
  }

  /// ---------------------------
  /// SUBMIT APPROVAL
  /// ---------------------------

  void updateSelectedDate(DateTime date) {
    selectedDate = date;
    _safeNotify();
  }

  Future<void> sendApproveStatus(BuildContext context) async {
    _setLoading(ShipmentLoading.submit, true);

    Map<String, dynamic> bodyParam = {
      'status': 'yes',
      'date': DateFormat("dd/MM/yyyy").format(selectedDate),
      "estimated_delivery_days": etd.toString()
    };

    try {
      final result =
          await NetworkService.post(GwcApi.shoppingApproveApiUrl(), bodyParam);

      if (result["status"] == 200) {
        final model = ShippingApproveModel.fromJson(result);
        debugPrint('success: ${model.message}');
        Navigator.pop(context);
      } else {
        AppConfig().showSnackbar(context, result["message"], isError: true);
      }
    } catch (e) {
      AppConfig().showSnackbar(context, "Error $e", isError: true);
    } finally {
      _setLoading(ShipmentLoading.submit, false);
    }
  }

  /// ---------------------------
  /// GET SHIPMENT ITEMS
  /// ---------------------------
  Map<String, List<ChildGetShoppingModel>> shoppingList = {};
  List<ChildGetShoppingModel> lst = [];
  int shoppingTapLength = 0;
  String? selectedCategory;

  Future<void> getShipmentItems(BuildContext context) async {
    _setLoading(ShipmentLoading.getShipmentItems, true);

    try {
      final result = await NetworkService.get(
        GwcApi.getShipmentItemsApiUrl(),
      );

      if (result['status'] == 200) {
        /// CLEAR OLD DATA
        lst.clear();
        shoppingList.clear();

        final model = GetShoppingListModel.fromJson(result);

        shoppingList = model.ingredients ?? {};

        shoppingTapLength = shoppingList.entries.length;

        if (shoppingList.isNotEmpty) {
          selectedCategory = shoppingList.keys.first;

          Set<int> seenIds = {};

          shoppingList.forEach((key, value) {
            for (var item in value) {
              final id = item.id ?? 0;

              if (!seenIds.contains(id)) {
                seenIds.add(id);
                lst.add(item);
              }
            }
          });
        }

        _safeNotify();
      }
    } catch (e) {
      AppConfig().showSnackbar(
        context,
        "Error $e",
        isError: true,
      );
    } finally {
      if (!_disposed) {
        _setLoading(
          ShipmentLoading.getShipmentItems,
          false,
        );
      }
    }
  }

  @override
  void dispose() {
    _disposed = true;

    phoneController.dispose();
    address1Controller.dispose();
    address2Controller.dispose();
    cityController.dispose();
    stateController.dispose();
    countryController.dispose();
    pinCodeController.dispose();

    super.dispose();
  }
}
