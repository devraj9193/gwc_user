import 'detox_nourish_model/child_detox_model.dart';

class NewHealingModel {
  String? data;
  int? totalDays;
  String? mealNote;
  ChildDetoxModel? value;
  /// isHealingStarted this is for showing clap sheet in detox screen
  // bool? isHealingStarted;
  /// isNourishStarted this is for showing clap sheet in healing screen
  bool? isNourishStarted;

  NewHealingModel({this.data, this.mealNote, this.totalDays, this.value});

  NewHealingModel.fromJson(Map<String, dynamic> json) {
    data = json['data'];
    totalDays = json['total_days'];
    mealNote = json['meal_note'].toString();
    value = json['value'] != null ? ChildDetoxModel.fromJson(json['value']) : null;
    // isHealingStarted = json['is_healing_started'] != null  ? json['is_healing_started'].toString() == "1" ? true : false : false;
    isNourishStarted = json['is_nourish_started'] != null  ? json['is_nourish_started'].toString() == "1" ? true : false : false;

  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['data'] = this.data;
    data['meal_note'] - mealNote;
    data['total_days'] = totalDays;
    // data['is_healing_started'] = this.isHealingStarted;
    data['is_nourish_started'] = isNourishStarted;

    if (value != null) {
      data['value'] = value!.toJson();
    }
    return data;
  }
}