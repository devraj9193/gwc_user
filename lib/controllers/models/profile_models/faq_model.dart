class FaqModel {
  int? status;
  int? errorCode;
  String? key;
  List<FaqList>? faqList;

  FaqModel({this.status, this.errorCode, this.key, this.faqList});

  FaqModel.fromJson(Map<String, dynamic> json) {
    status = json['status'];
    errorCode = json['errorCode'];
    key = json['key'].toString();
    if (json['faq_list'] != null) {
      faqList = <FaqList>[];
      json['faq_list'].forEach((v) {
        faqList!.add(FaqList.fromJson(v));
      });
    }
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['status'] = status;
    data['errorCode'] = errorCode;
    data['key'] = key;
    if (faqList != null) {
      data['faq_list'] = faqList!.map((v) => v.toJson()).toList();
    }
    return data;
  }
}

class FaqList {
  int? id;
  String? question;
  String? faqType;
  String? type;
  String? answer;
  String? isArchived;
  String? createdAt;
  String? updatedAt;

  FaqList({
    this.id,
    this.question,
    this.faqType,
    this.type,
    this.answer,
    this.isArchived,
    this.createdAt,
    this.updatedAt,
  });

  FaqList.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    question = json['question'].toString();
    faqType = json['faq_type'].toString();
    type = json['type'].toString();
    answer = json['answer'].toString();
    isArchived = json['is_archieved'].toString();
    createdAt = json['created_at'].toString();
    updatedAt = json['updated_at'].toString();
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['id'] = id;
    data['question'] = question;
    data['faq_type'] = faqType;
    data['type'] = type;
    data['answer'] = answer;
    data['is_archieved'] = isArchived;
    data['created_at'] = createdAt;
    data['updated_at'] = updatedAt;
    return data;
  }
}
