class ChildReportListModel {
  int? id;
  String? doctorId;
  String? patientId;
  String? appointmentId;
  String? report;
  String? reportType;
  String? reportId;
  String? type;
  String? isArchieved;
  DateTime? createdAt;
  DateTime? updatedAt;
  String? isUploaded;

  ChildReportListModel({
    this.id,
    this.doctorId,
    this.patientId,
    this.appointmentId,
    this.report,
    this.reportType,
    this.reportId,
    this.type,
    this.isArchieved,
    this.createdAt,
    this.updatedAt,
    this.isUploaded,
  });

  ChildReportListModel.fromJson(Map<String, dynamic> json) {
    id = json['id'];

    doctorId = json['doctor_id']?.toString();
    patientId = json['patient_id']?.toString();
    appointmentId = json['appointment_id']?.toString();

    report = json['report'];
    reportType = json['report_type'];

    reportId = json['report_id']?.toString();

    type = json['type'];

    isArchieved = json['is_archieved']?.toString();

    /// DATE PARSE
    createdAt = json['created_at'] != null
        ? DateTime.tryParse(json['created_at'].toString())
        : null;

    updatedAt = json['updated_at'] != null
        ? DateTime.tryParse(json['updated_at'].toString())
        : null;

    isUploaded = json['is_uploaded']?.toString();
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = {};

    data['id'] = id;
    data['doctor_id'] = doctorId;
    data['patient_id'] = patientId;
    data['appointment_id'] = appointmentId;
    data['report'] = report;
    data['report_type'] = reportType;
    data['report_id'] = reportId;
    data['type'] = type;
    data['is_archieved'] = isArchieved;

    /// DATE FORMAT
    data['created_at'] = createdAt?.toIso8601String();
    data['updated_at'] = updatedAt?.toIso8601String();

    data['is_uploaded'] = isUploaded;

    return data;
  }
}