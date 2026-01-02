import 'package:gwc_customer_web/model/home_model/new_home_models/feeds_model.dart';
import '../../user_slot_for_schedule_model/user_slot_days_schedule_model.dart';
import 'feedback_model.dart';

class NewHomeDetailsModel {
  int? status;
  int? errorCode;
  String? key;
  List<HomeDatum>? homeData;

  NewHomeDetailsModel({
    this.status,
    this.errorCode,
    this.key,
    this.homeData,
  });

  factory NewHomeDetailsModel.fromJson(Map<String, dynamic> json) =>
      NewHomeDetailsModel(
        status: json["status"],
        errorCode: json["errorCode"],
        key: json["key"],
        homeData: List<HomeDatum>.from(
            json["HomeData"].map((x) => HomeDatum.fromJson(x))),
      );

  Map<String, dynamic> toJson() => {
        "status": status,
        "errorCode": errorCode,
        "key": key,
        "HomeData": List<dynamic>.from(homeData!.map((x) => x.toJson())),
      };
}

class HomeDatum {
  String? stage;
  List<Feed>? feeds;
  List<Feedbacks>? feedback;
  List<ChildUserSlotDaysForScheduleModel>? followUp;

  HomeDatum({
    // this.stage,
    this.feeds,
    this.feedback,
    this.followUp,
  });
  HomeDatum.fromJson(Map<String, dynamic> json) {
    // if (json['Stage'] != null) {
    //   stage = <Stage>[];
    //   json['Stage'].forEach((v) {
    //     stage!.add(Stage.fromJson(v));
    //   });
    // }

    stage = json['Stage'].toString();
    if (json['Feedback'] != null) {
      feedback = <Feedbacks>[];
      json['Feedback'].forEach((v) {
        feedback!.add(Feedbacks.fromJson(v));
      });
    }
    if (json['Feeds'] != null) {
      feeds = <Feed>[];
      json['Feeds'].forEach((v) {
        feeds!.add(Feed.fromJson(v));
      });
    }
      if (json['FollowUp'] != null) {
        followUp = <ChildUserSlotDaysForScheduleModel>[];
        json['FollowUp'].forEach((v) {
          followUp!.add(ChildUserSlotDaysForScheduleModel.fromJson(v));
        });

    }
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};

    // if (stage != null) {
    //   data['Stage'] = stage!.map((v) => v.toJson()).toList();
    // }
    data['Stage'] = stage;
    if (feeds != null) {
      data['Feeds'] = feeds!.map((v) => v.toJson()).toList();
    }

    if (feedback != null) {
      data['Feedback'] = feedback!.map((v) => v.toJson()).toList();
    }

    if (followUp != null) {
      data['FollowUp'] = followUp!.map((v) => v.toJson()).toList();
    }

    return data;
  }
}