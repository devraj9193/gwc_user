class SuccessMessageModel {
  int? status;
  int? errorCode;
  String? errorMsg;

  SuccessMessageModel({this.status, this.errorCode, this.errorMsg});

  SuccessMessageModel.fromJson(Map<String, dynamic> json) {
    status = json['status'];
    errorCode = json['errorCode'];
    errorMsg = json['errorMsg'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['status'] = status;
    data['errorCode'] = errorCode;
    data['errorMsg'] = errorMsg;
    return data;
  }
}