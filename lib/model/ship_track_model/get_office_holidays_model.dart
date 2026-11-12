class GetOfficeHolidaysModel {
  int? status;
  int? errorCode;
  String? key;
  int? count;
  List<OfficeHolidays>? data;

  GetOfficeHolidaysModel(
      {this.status, this.errorCode, this.key, this.count, this.data});

  GetOfficeHolidaysModel.fromJson(Map<String, dynamic> json) {
    status = json['status'];
    errorCode = json['errorCode'];
    key = json['key'].toString();
    count = json['count'];
    if (json['data'] != null) {
      data = <OfficeHolidays>[];
      json['data'].forEach((v) {
        data!.add(OfficeHolidays.fromJson(v));
      });
    }
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['status'] = status;
    data['errorCode'] = errorCode;
    data['key'] = key;
    data['count'] = count;
    if (this.data != null) {
      data['data'] = this.data!.map((v) => v.toJson()).toList();
    }
    return data;
  }
}

class OfficeHolidays {
  int? id;
  String? name;
  String? date;
  String? dateDisplay;
  List<String>? assignedMemberIds;
  String? assignedMembers;
  String? assignedMembersDisplay;

  OfficeHolidays(
      {this.id,
        this.name,
        this.date,
        this.dateDisplay,
        this.assignedMemberIds,
        this.assignedMembers,
        this.assignedMembersDisplay});

  OfficeHolidays.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    name = json['name'].toString();
    date = json['date'].toString();
    dateDisplay = json['date_display'].toString();
    assignedMemberIds = json['assigned_member_ids'].cast<String>();
    assignedMembers = json['assigned_members'].toString();
    assignedMembersDisplay = json['assigned_members_display'].toString();
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['id'] = id;
    data['name'] = name;
    data['date'] = date;
    data['date_display'] = dateDisplay;
    data['assigned_member_ids'] = assignedMemberIds;
    data['assigned_members'] = assignedMembers;
    data['assigned_members_display'] = assignedMembersDisplay;
    return data;
  }
}
