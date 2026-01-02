import 'added_by_model.dart';
// file format is in encoded format so we need to decode when using
// "file": "[\"202211251215211669358721KOCFS0a4YbmOvg3e0nIn1.jpg\"]",
class FeedbackList {
  int? id;
  String? rating;
  String? feedback;
  List? file;
  AddedBy? addedBy;
  String? createdAt;
  String? updatedAt;

  FeedbackList(
      {this.id,
        this.rating,
        this.feedback,
        this.file,
        this.addedBy,
        this.createdAt,
        this.updatedAt});

  FeedbackList.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    rating = json['rating'];
    feedback = json['feedback'];
    file = json['file'];
    addedBy = json['added_by'] != null
        ? AddedBy.fromJson(json['added_by'])
        : null;
    createdAt = json['created_at'];
    updatedAt = json['updated_at'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['id'] = id;
    data['rating'] = rating;
    data['feedback'] = feedback;
    data['file'] = file;
    if (addedBy != null) {
      data['added_by'] = addedBy!.toJson();
    }
    data['created_at'] = createdAt;
    data['updated_at'] = updatedAt;
    return data;
  }
}
