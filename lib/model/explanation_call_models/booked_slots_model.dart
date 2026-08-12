class BookedExplanationCallSlotsModel {
  bool? status;
  List<BookedExplanationCall>? data;

  BookedExplanationCallSlotsModel({this.status, this.data});

  BookedExplanationCallSlotsModel.fromJson(Map<String, dynamic> json) {
    status = json['status'];
    if (json['data'] != null) {
      data = <BookedExplanationCall>[];
      json['data'].forEach((v) {
        data!.add(BookedExplanationCall.fromJson(v));
      });
    }
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['status'] = status;
    if (this.data != null) {
      data['data'] = this.data!.map((v) => v.toJson()).toList();
    }
    return data;
  }
}

class BookedExplanationCall {
  int? id;
  int? teamPatientId;
  int? successUserId;
  String? date;
  String? fromTime;
  String? toTime;
  String? callType;
  String? eventId;
  String? gmeetLink;
  String? status;
  String? bookedBy;
  String? createdAt;
  SuccessUser? successUser;

  BookedExplanationCall(
      {this.id,
        this.teamPatientId,
        this.successUserId,
        this.date,
        this.fromTime,
        this.toTime,
        this.callType,
        this.eventId,
        this.gmeetLink,
        this.status,
        this.bookedBy,
        this.createdAt,
        this.successUser});

  BookedExplanationCall.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    teamPatientId = json['team_patient_id'];
    successUserId = json['success_user_id'];
    date = json['date'].toString();
    fromTime = json['from_time'].toString();
    toTime = json['to_time'].toString();
    callType = json['call_type'].toString();
    eventId = json['event_id'].toString();
    gmeetLink = json['gmeet_link'].toString();
    status = json['status'].toString();
    bookedBy = json['booked_by'].toString();
    createdAt = json['created_at'].toString();
    successUser = json['success_user'] != null
        ? SuccessUser.fromJson(json['success_user'])
        : null;
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['id'] = id;
    data['team_patient_id'] = teamPatientId;
    data['success_user_id'] = successUserId;
    data['date'] = date;
    data['from_time'] = fromTime;
    data['to_time'] = toTime;
    data['call_type'] = callType;
    data['event_id'] = eventId;
    data['gmeet_link'] = gmeetLink;
    data['status'] = status;
    data['booked_by'] = bookedBy;
    data['created_at'] = createdAt;
    if (successUser != null) {
      data['success_user'] = successUser!.toJson();
    }
    return data;
  }
}

class SuccessUser {
  int? id;
  String? name;
  int? roleId;
  String? phone;
  String? email;
  String? signupDate;

  SuccessUser(
      {this.id,
        this.name,
        this.roleId,
        this.phone,
        this.email,
        this.signupDate});

  SuccessUser.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    name = json['name'].toString();
    roleId = json['role_id'];
    phone = json['phone'].toString();
    email = json['email'].toString();
    signupDate = json['signup_date'].toString();
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['id'] = id;
    data['name'] = name;
    data['role_id'] = roleId;
    data['phone'] = phone;
    data['email'] = email;
    data['signup_date'] = signupDate;
    return data;
  }
}
