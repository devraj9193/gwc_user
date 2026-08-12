import 'package:flutter/material.dart';

import '../../model/notification_model/NotificationModel.dart';
import '../../utils/api_urls.dart';
import '../../utils/app_config.dart';
import '../../utils/network_service.dart';

enum NotificationLoading { notification }

class NotificationProvider extends ChangeNotifier {

  final Set<NotificationLoading> _loading = {};
  bool isLoading(NotificationLoading type) => _loading.contains(type);

  void _setLoading(NotificationLoading type, bool value) {
    value ? _loading.add(type) : _loading.remove(type);
    notifyListeners();
  }

  /// LISTS
  List<ChildNotificationModel> allList = [];
  List<ChildNotificationModel> nourishList = [];
  List<ChildNotificationModel> healingList = [];
  List<ChildNotificationModel> detoxList = [];
  List<ChildNotificationModel> prepList = [];

  /// 🔥 PHASE CONFIG
  Map<String, dynamic> getConfig(String message) {
    final msg = (message).toLowerCase();

    if (msg.contains("nourish")) {
      return {
        "color": const Color(0xFFEAB308),
        "icon": Icons.favorite,
        "tag": "NOURISH"
      };
    } else if (msg.contains("healing")) {
      return {
        "color": const Color(0xFF3B82F6),
        "icon": Icons.health_and_safety,
        "tag": "HEALING"
      };
    } else if (msg.contains("detox")) {
      return {
        "color": const Color(0xFF8B5CF6),
        "icon": Icons.cleaning_services,
        "tag": "DETOX"
      };
    } else if (msg.contains("prep")) {
      return {
        "color": const Color(0xFFF97316),
        "icon": Icons.restaurant_menu,
        "tag": "PREP"
      };
    }

    return {
      "color": const Color(0xFF6B7280),
      "icon": Icons.notifications,
      "tag": "GENERAL"
    };
  }

  /// 🔥 API CALL
  Future<void> getNotificationData(BuildContext context) async {
    _setLoading(NotificationLoading.notification, true);

    try {
      final result = await NetworkService.get(GwcApi.getNotificationApiUrl());

      if (result['status'] == 200) {

        final model = NotificationModel.fromJson(result);

        final data = model.data ?? [];

        /// CLEAR
        allList.clear();
        nourishList.clear();
        healingList.clear();
        detoxList.clear();
        prepList.clear();

        for (var item in data) {

          /// 🔥 VERY IMPORTANT FIX (message null safe)
          final msg = item.userMsg ?? "";

          final config = getConfig(msg);

          item.color = config["color"];
          item.icon = config["icon"];
          item.tag = config["tag"];

          /// ADD TO ALL
          allList.add(item);

          /// SPLIT
          switch (item.tag) {
            case "NOURISH":
              nourishList.add(item);
              break;
            case "HEALING":
              healingList.add(item);
              break;
            case "DETOX":
              detoxList.add(item);
              break;
            case "PREP":
              prepList.add(item);
              break;
          }
        }

        print("TOTAL: ${allList.length}");

        notifyListeners();
      }
    } catch (e) {
      AppConfig().showSnackbar(context, "Error $e", isError: true);
    } finally {
      _setLoading(NotificationLoading.notification, false);
    }
  }

  /// TAB FILTER
  List<ChildNotificationModel> getListByTab(String tab) {
    switch (tab.toLowerCase()) {
      case "nourish":
        return nourishList;
      case "healing":
        return healingList;
      case "detox":
        return detoxList;
      case "prep":
        return prepList;
      default:
        return allList;
    }
  }

  /// READ BORDER
  Color getLeftBorderColor(ChildNotificationModel item) {
    if (item.isReadUser == "0") {
      return const Color(0xFF22C55E); // 🟢 read
    }
    return item.color ?? Colors.grey; // 🎨 phase color
  }
}