class PatientReportsModel {
  bool? success;
  String? type;
  List<PatientReports>? data;

  PatientReportsModel({this.success, this.type, this.data});

  PatientReportsModel.fromJson(Map<String, dynamic> json) {
    success = json['success'];
    type = json['type'].toString();
    if (json['data'] != null) {
      data = <PatientReports>[];
      json['data'].forEach((v) {
        data!.add(PatientReports.fromJson(v));
      });
    }
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['success'] = success;
    data['type'] = type;
    if (this.data != null) {
      data['data'] = this.data!.map((v) => v.toJson()).toList();
    }
    return data;
  }
}

class PatientReports {
  int? reportId;
  String? reportType;
  String? reportUrl;
  String? createdAt;

  PatientReports({this.reportId, this.reportType, this.reportUrl, this.createdAt});

  PatientReports.fromJson(Map<String, dynamic> json) {
    reportId = json['report_id'];
    reportType = json['report_type'].toString();
    reportUrl = json['report_url'].toString();
    createdAt = json['created_at'].toString();
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['report_id'] = reportId;
    data['report_type'] = reportType;
    data['report_url'] = reportUrl;
    data['created_at'] = createdAt;
    return data;
  }
}
