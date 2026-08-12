import 'dart:convert';

class OtpModel {
  int? status;
  int? errorCode;
  String? otp;
  SmsResponseModel? smsResponse;

  OtpModel({
    this.status,
    this.errorCode,
    this.otp,
    this.smsResponse,
  });

  factory OtpModel.fromJson(Map<String, dynamic> json) {
    return OtpModel(
      status: json['status'],
      errorCode: json['errorCode'],
      otp: json['otp'].toString(),
      smsResponse: json['sms_response'] != null
          ? SmsResponseModel.fromJson(
              jsonDecode(json['sms_response']),
            )
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'status': status,
      'errorCode': errorCode,
      'otp': otp,
      'sms_response': smsResponse,
    };
  }
}

class SmsResponseModel {
  String? status;
  String? message;
  List<SmsData>? data;

  SmsResponseModel({this.status, this.message, this.data});

  factory SmsResponseModel.fromJson(Map<String, dynamic> json) {
    return SmsResponseModel(
      status: json['status'].toString(),
      message: json['message'].toString(),
      data: json['data'] != null
          ? (json['data'] as List).map((e) => SmsData.fromJson(e)).toList()
          : [],
    );
  }
}

class SmsData {
  String? id;
  String? customId;
  String? customId1;
  String? customId2;
  String? mobile;
  String? status;

  SmsData({
    this.id,
    this.customId,
    this.customId1,
    this.customId2,
    this.mobile,
    this.status,
  });

  factory SmsData.fromJson(Map<String, dynamic> json) {
    return SmsData(
      id: json['id'].toString(),
      customId: json['customid'].toString(),
      customId1: json['customid1'].toString(),
      customId2: json['customid2'].toString(),
      mobile: json['mobile'].toString(),
      status: json['status'].toString(),
    );
  }
}
