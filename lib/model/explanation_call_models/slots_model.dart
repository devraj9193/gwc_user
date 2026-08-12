class ExplanationCallSlotsModel {
  bool? status;
  String? errorCode;
  String? message;
  ExplanationCall? data;

  ExplanationCallSlotsModel(
      {this.status, this.errorCode, this.message, this.data});

  ExplanationCallSlotsModel.fromJson(Map<String, dynamic> json) {
    status = json['status'];
    errorCode = json['errorCode'].toString();
    message = json['message'].toString();
    data = json['data'] != null ? ExplanationCall.fromJson(json['data']) : null;
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['status'] = status;
    data['errorCode'] = errorCode;
    data['message'] = message;
    if (this.data != null) {
      data['data'] = this.data!.toJson();
    }
    return data;
  }
}

class ExplanationCall {
  String? date;
  String? day;
  bool? isWeekend;
  String? successUserId;
  String? slotDurationMin;
  List<CallSlots>? slots;

  ExplanationCall(
      {this.date,
        this.day,
        this.isWeekend,
        this.successUserId,
        this.slotDurationMin,
        this.slots});

  ExplanationCall.fromJson(Map<String, dynamic> json) {
    date = json['date'].toString();
    day = json['day'].toString();
    isWeekend = json['is_weekend'];
    successUserId = json['success_user_id'].toString();
    slotDurationMin = json['slot_duration_min'].toString();
    if (json['slots'] != null) {
      slots = <CallSlots>[];
      json['slots'].forEach((v) {
        slots!.add(CallSlots.fromJson(v));
      });
    }
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['date'] = date;
    data['day'] = day;
    data['is_weekend'] = isWeekend;
    data['success_user_id'] = successUserId;
    data['slot_duration_min'] = slotDurationMin;
    if (slots != null) {
      data['slots'] = slots!.map((v) => v.toJson()).toList();
    }
    return data;
  }
}

class CallSlots {
  String? slotStart;
  String? slotEnd;
  String? label;

  CallSlots({this.slotStart, this.slotEnd, this.label});

  CallSlots.fromJson(Map<String, dynamic> json) {
    slotStart = json['slot_start'].toString();
    slotEnd = json['slot_end'].toString();
    label = json['label'].toString();
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['slot_start'] = slotStart;
    data['slot_end'] = slotEnd;
    data['label'] = label;
    return data;
  }
}
