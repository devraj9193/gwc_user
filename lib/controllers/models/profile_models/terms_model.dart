class TermsModel {
  int? status;
  int? errorCode;
  String? key;
  String? data;

  TermsModel({this.status, this.errorCode, this.key, this.data});

  TermsModel.fromJson(Map<String, dynamic> json) {
    status = json['status'];
    errorCode = json['errorCode'];
    key = json['key'].toString();
    data = json['data'].toString();
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['status'] = status;
    data['errorCode'] = errorCode;
    data['key'] = key;
    data['data'] = this.data;
    return data;
  }
}
