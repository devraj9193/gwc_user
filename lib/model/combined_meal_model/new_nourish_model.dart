import 'detox_nourish_model/child_nourish_model.dart';

class NewNourishModel {
  String? data;
  int? totalDays;
  String? mealNote;
  ChildNourishModel? value;

  NewNourishModel({this.data, this.mealNote, this.totalDays, this.value});

  NewNourishModel.fromJson(Map<String, dynamic> json) {
    data = json['data'];
    totalDays = json['total_days'];
    mealNote = json['meal_note'];
    value = json['value'] != null ? ChildNourishModel.fromJson(json['value']) : null;
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['data'] = this.data;
    data['meal_note'] = mealNote;
    data['total_days'] = totalDays;
    if (value != null) {
      data['value'] = value!.toJson();
    }
    return data;
  }
}
