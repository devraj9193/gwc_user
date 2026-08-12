class BookSlotsModel {
  bool? status;
  String? errorCode;
  String? message;
  Data? data;

  BookSlotsModel({this.status, this.errorCode, this.message, this.data});

  BookSlotsModel.fromJson(Map<String, dynamic> json) {
    status = json['status'];
    errorCode = json['errorCode'].toString();
    message = json['message'].toString();
    data = json['data'] != null ? Data.fromJson(json['data']) : null;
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

class Data {
  int? bookingId;
  String? date;
  String? fromTime;
  String? toTime;
  String? successUserId;
  String? callType;
  String? gmeetLink;
  String? eventId;

  Data(
      {this.bookingId,
        this.date,
        this.fromTime,
        this.toTime,
        this.successUserId,
        this.callType,
        this.gmeetLink,
        this.eventId});

  Data.fromJson(Map<String, dynamic> json) {
    bookingId = json['booking_id'];
    date = json['date'].toString();
    fromTime = json['from_time'].toString();
    toTime = json['to_time'].toString();
    successUserId = json['success_user_id'].toString();
    callType = json['call_type'].toString();
    gmeetLink = json['gmeet_link'].toString();
    eventId = json['event_id'].toString();
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['booking_id'] = bookingId;
    data['date'] = date;
    data['from_time'] = fromTime;
    data['to_time'] = toTime;
    data['success_user_id'] = successUserId;
    data['call_type'] = callType;
    data['gmeet_link'] = gmeetLink;
    data['event_id'] = eventId;
    return data;
  }
}
