import 'feedback_list_model.dart';
import 'feeds_model/feedsListModel.dart';
import 'testimonial_model.dart';

class ChildAboutProgramModel {
  ChildAboutProgramDetailsModel? aboutProgram;
  Testimonial? testimonial;
  List<FeedbackList>? feedbackList;
  List<FeedsListModel>? feedsList;
  List<String>? reviewsList;


  ChildAboutProgramModel({this.aboutProgram, this.testimonial, this.feedbackList, this.reviewsList});

  ChildAboutProgramModel.fromJson(Map<String, dynamic> json) {
    aboutProgram = ChildAboutProgramDetailsModel.fromJson(json['about_program']);
    testimonial = json['testimonial'] != null
        ? Testimonial.fromJson(json['testimonial'])
        : null;
    if (json['feedback_list'] != null) {
      feedbackList = <FeedbackList>[];
      json['feedback_list'].forEach((v) {
        feedbackList!.add(FeedbackList.fromJson(v));
      });
    }
    if (json['feed_list'] != null) {
      feedsList = <FeedsListModel>[];
      json['feed_list'].forEach((v) {
        feedsList!.add(FeedsListModel.fromJson(v));
      });
    }
    print("review: ${json['reviews']}");
    if (json['reviews'] != null) {
      reviewsList = <String>[];
      json['reviews'].forEach((v) {
        reviewsList!.add(v);
      });
    }
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = Map<String, dynamic>();
    data['about_program'] = aboutProgram;
    if (testimonial != null) {
      data['testimonial'] = testimonial!.toJson();
    }
    if (feedbackList != null) {
      data['feedback_list'] =
          feedbackList!.map((v) => v.toJson()).toList();
    }
    if (feedsList != null) {
      data['feed_list'] = feedsList!.map((v) => v.toJson()).toList();
    }
    if (reviewsList != null) {
      data['reviews'] = reviewsList!.map((v) => v).toList();
    }
    return data;
  }
}

class ChildAboutProgramDetailsModel{
  String? aboutPdf;
  String? aboutProgramVideo;
  ChildAboutProgramDetailsModel({this.aboutPdf, this.aboutProgramVideo});

  ChildAboutProgramDetailsModel.fromJson(Map json){
    aboutPdf = json['pdf_link'] ?? '';
    aboutProgramVideo = json['aboutprogram_video'] ?? '';
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = Map<String, dynamic>();
    data['pdf_link'] = aboutPdf;
    data['aboutprogram_video']= aboutProgramVideo;
    return data;
  }
}
