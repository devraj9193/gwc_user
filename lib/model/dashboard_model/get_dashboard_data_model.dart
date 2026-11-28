import 'package:gwc_customer_web/model/dashboard_model/shipping_approved/ship_approved_model.dart';

import 'get_appointment/get_appointment_after_appointed.dart';
import 'get_program_model.dart';
import 'gut_model/gut_data_model.dart';

class GetDashboardDataModel {
  String? status;
  String? errorCode;
  String? key;
  String? evaluationVideo;
  String? consultationVideo;
  String? notification;
  String? prepVideo;
  String? programVideo;
  String? gmgVideo;
  String? grrJourneyPdf;
  String? isMrRead;
  String? isOrientationBooked;
  // these 2 for consultation
  GetAppointmentDetailsModel? app_consulation;
  GutDataModel? normal_consultation;

  GutDataModel? prepratory_normal_program;
  // these 2 for shipping
  ShippingApprovedModel? approved_shipping;
  GutDataModel? normal_shipping;
  // these 2 for Programs
  GetProgramModel? data_program;
  GetPrePostMealModel? trans_program, prepratory_program;
  GutDataModel? normal_program;

  GutDataModel? transition_meal_program;

  // these parameters for post programs
  GutDataModel? normal_postprogram;
  GetAppointmentDetailsModel? postprogram_consultation;
  GetTeamPatient? getTeamPatient;
  GetPPCPluckCards? getPPCPluckCards;

  GetDashboardDataModel({
    this.status,
    this.errorCode,
    this.key,
    this.app_consulation,
    this.prepratory_normal_program,
    this.prepratory_program,
    this.approved_shipping,
    this.normal_program,
    this.data_program,
    this.trans_program,
    this.transition_meal_program,
    this.normal_postprogram,
    this.evaluationVideo,
    this.consultationVideo,
    this.prepVideo,
    this.programVideo,
    this.gmgVideo,this.grrJourneyPdf,
    this.notification,
    this.isMrRead,
    this.isOrientationBooked,
    this.getTeamPatient,
    this.getPPCPluckCards,
    // this.postprogram
  });

  GetDashboardDataModel.fromJson(Map<String, dynamic> json) {
    status = json['status'].toString();
    errorCode = json['errorCode'].toString();
    key = json['key'];

    evaluationVideo = json['evaluation_video'].toString();
    consultationVideo = json['consultation_video'].toString();
    prepVideo = json['prep_video'].toString();
    programVideo = json['program_video'].toString();
    gmgVideo = json['gmg_video'].toString();
    grrJourneyPdf = json['grr_journey_pdf'].toString();
    isMrRead = json['is_mr_report_read'].toString();
    isOrientationBooked = json['is_orientation_booked'].toString();
    notification = json['notification'].toString();
    getTeamPatient = json['getTeamPatient'] != null
        ? GetTeamPatient.fromJson(json['getTeamPatient'])
        : null;
    getPPCPluckCards = json['getPPCPluckCards'] != null
        ? GetPPCPluckCards.fromJson(json['getPPCPluckCards'])
        : null;

    print(json['Consulation']['value'].runtimeType);
    print(json['Shipping']['value'].runtimeType);
    print(json['PostProgram']['value']);

    if (json['Consulation'] != null) {
      if (json['Consulation']['value'].runtimeType == String ||
          json['Consulation']['data'] == 'consultation_done' ||
          json['Consulation']['data'] == 'consultation_accepted' ||
          json['Consulation']['data'] == 'consultation_rejected' ||
          json['Consulation']['data'] == 'consultation_waiting' ||
          json['Consulation']['data'] == 'check_user_reports' ||
          json['Consulation']['data'] == 'report_upload') {
        normal_consultation = GutDataModel.fromJson(json['Consulation']);
      } else {
        app_consulation =
            GetAppointmentDetailsModel.fromJson(json['Consulation']);
      }
    }
    if (json['PrepProgram'] != null) {
      if (json['PrepProgram']['value'].runtimeType == String) {
        prepratory_normal_program = GutDataModel.fromJson(json['PrepProgram']);
      } else {
        prepratory_program = GetPrePostMealModel.fromJson(json['PrepProgram']);
      }
    }

    if (json['Shipping'] != null) {
      if (json['Shipping']['value'].runtimeType == String) {
        normal_shipping = GutDataModel.fromJson(json['Shipping']);
      } else {
        approved_shipping = ShippingApprovedModel.fromJson(json['Shipping']);
      }
    }
    if (json['Program'] != null) {
      if (json['Program']['value'].runtimeType == String) {
        normal_program = GutDataModel.fromJson(json['Program']);
        print("normal_program: ${normal_program!.toJson()}");
      } else {
        data_program = GetProgramModel.fromJson(json['Program']);
        print("data_program: ${data_program!.toJson()}");
      }
    }
    if (json['TransProgram'] != null) {
      print("json['TransProgram']: ${json['TransProgram']}");
      if (json['TransProgram']['value'].runtimeType == String) {
        transition_meal_program = GutDataModel.fromJson(json['TransProgram']);
      } else {
        trans_program = GetPrePostMealModel.fromJson(json['TransProgram']);
      }
    }

    print('json postProgram: ${json['PostProgram']['value'].runtimeType}');

    if (json['PostProgram'] != null && json['PostProgram']['data'] != null) {
      if (json['PostProgram']['value'].runtimeType == String ||
          json['PostProgram']['value'] == null) {
        normal_postprogram = GutDataModel.fromJson(json['PostProgram']);
        print('json PostProgram: ${normal_postprogram!.toJson()}');
      } else {
        postprogram_consultation =
            GetAppointmentDetailsModel.fromJson(json['PostProgram']);
        // if((json['PostProgram']['value'] as Map).containsKey('zoom_join_url')){
        //   postprogram_consultation = GetAppointmentDetailsModel.fromJson(json['PostProgram']);
        //   print("postProgram:${postprogram_consultation!.toJson()}");
        // }
      }
    }
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['status'] = status;
    data['errorCode'] = errorCode;
    data['key'] = key;

    data['evaluation_video'] = evaluationVideo;
    data['consultation_video'] = consultationVideo;
    data['prep_video'] = prepVideo;
    data['program_video'] = programVideo;
    data['gmg_video'] = gmgVideo;
    data['grr_journey_pdf'] = grrJourneyPdf;
    data['is_mr_report_read '] = isMrRead;
    data['is_orientation_booked'] = isOrientationBooked;

    if (app_consulation != null) {
      data['Consulation'] = app_consulation!.toJson();
    }
    if (prepratory_normal_program != null) {
      data['PrepProgram'] = prepratory_normal_program!.toJson();
    }
    if (approved_shipping != null) {
      data['Shipping'] = approved_shipping!.toJson();
    }
    if (data_program != null) {
      data['Program'] = data_program!.toJson();
    }
    if (normal_postprogram != null) {
      data['PostProgram'] = normal_postprogram!.toJson();
    }
    data['notification'] = notification;
    data['getTeamPatient'] = getTeamPatient;
    data['getPPCPluckCards'] = getPPCPluckCards;
    return data;
  }
}

class GetPrePostMealModel {
  String? data;
  GetPrePostMealvalue? value;

  GetPrePostMealModel({this.data, this.value});

  GetPrePostMealModel.fromJson(Map<String, dynamic> json) {
    data = json['data'];
    value = (json['value'] != null
        ? GetPrePostMealvalue.fromJson(json['value'])
        : null);
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['days'] = this.data;
    data['value'] = value;
    return data;
  }
}

class GetPrePostMealvalue {
  String? prep_days;
  String? trans_days;
  bool? isPrepratoryStarted;
  String? startVideo;
  bool? isPrepCompleted;
  bool? isPrepTrackerCompleted;
  bool? isProgramFeedbackSubmitted;
  bool? isMedicalFeedbackSubmitted;
  bool? isGutDiagnosisSubmitted;
  bool? isTransMealStarted;
  bool? isTransMealCompleted;
  String? currentDay;
  String? mealProtocol;

  GetPrePostMealvalue({
    this.prep_days,
    this.trans_days,
    this.isPrepratoryStarted,
    this.isTransMealCompleted,
    this.isPrepCompleted,
    this.isPrepTrackerCompleted,
    this.isProgramFeedbackSubmitted,
    this.isMedicalFeedbackSubmitted,
    this.isGutDiagnosisSubmitted,
    this.isTransMealStarted,
    this.currentDay,
    this.startVideo,
    this.mealProtocol,
  });

  GetPrePostMealvalue.fromJson(Map<String, dynamic> json) {
    print("json['days']===> ${json['days']}");
    print("json['days']===> ${json['trans_days']}");

    prep_days = json['days'].toString();
    trans_days = json['days'].toString();
    startVideo = json['video'];
    mealProtocol = json['meal_protocol'];

    isPrepratoryStarted = (json['is_prep_program_started'] != null)
        ? json['is_prep_program_started'].toString().contains("0")
            ? false
            : true
        : false;
    isPrepCompleted = (json['is_prep_program_completed'] != null)
        ? json['is_prep_program_completed'].toString().contains("0")
            ? false
            : true
        : false;
    isPrepTrackerCompleted = (json['is_prep_tracker_completed'] != null)
        ? json['is_prep_tracker_completed'].toString().contains("0")
            ? false
            : true
        : false;

    isTransMealStarted = (json['is_trans_program_started'] != null)
        ? json['is_trans_program_started'].toString().contains("1")
            ? true
            : false
        : false;
    isProgramFeedbackSubmitted = (json['is_program_feedback_submitted'] != null)
        ? json['is_program_feedback_submitted'].toString().contains("1")
            ? true
            : false
        : false;
    isMedicalFeedbackSubmitted = (json['is_medical_feedback_submitted'] != null)
        ? json['is_medical_feedback_submitted'].toString().contains("1")
            ? true
            : false
        : false;
    isGutDiagnosisSubmitted = (json['is_gut_diagnosis_submitted'] != null)
        ? json['is_gut_diagnosis_submitted'].toString().contains("1")
            ? true
            : false
        : false;
    isTransMealCompleted = (json['is_trans_completed'] != null)
        ? json['is_trans_completed'].toString().contains("1")
            ? true
            : false
        : false;

    currentDay = json['current_day'].toString();
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['days'] = prep_days;
    data['trans_days'] = trans_days;
    data['is_prep_program_started'] = isPrepratoryStarted;
    data['is_prep_program_completed'] = isPrepCompleted;
    data['is_prep_tracker_completed'] = isPrepTrackerCompleted;

    data['is_trans_program_started'] = isTransMealStarted;
    data['is_program_feedback_submitted'] = isProgramFeedbackSubmitted;
    data['is_medical_feedback_submitted'] = isMedicalFeedbackSubmitted;
    data['is_gut_diagnosis_submitted'] = isGutDiagnosisSubmitted;
    data['current_day'] = currentDay;
    data['video'] = startVideo;
    data['meal_protocol'] = mealProtocol;
    return data;
  }
}

class GetTeamPatient {
  String? isForeign;
  String? onHold;

  GetTeamPatient({
    this.isForeign,
    this.onHold,
  });

  GetTeamPatient.fromJson(Map<String, dynamic> json) {
    isForeign = json['is_foriegn'].toString();
    onHold = json['on_hold'].toString();
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['is_foriegn'] = isForeign;
    data['on_hold'] = onHold;
    return data;
  }
}

class GetPPCPluckCards {
  int? id;
  String? doshaType;
  String? pluckCardPdfUrl;
  String? pluckCardVideoUrl;
  List<Parts>? parts;
  int? addedBy;
  int? isArchived;
  String? createdAt;
  String? updatedAt;

  GetPPCPluckCards({
    this.id,
    this.doshaType,
    this.pluckCardPdfUrl,
    this.pluckCardVideoUrl,
    this.parts,
    this.addedBy,
    this.isArchived,
    this.createdAt,
    this.updatedAt,
  });

  GetPPCPluckCards.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    doshaType = json['dosha_type'].toString();
    pluckCardPdfUrl = json['pluck_card_pdf_url'].toString();
    pluckCardVideoUrl = json['pluck_card_video_url'].toString();
    if (json['parts'] != null) {
      parts = <Parts>[];
      json['parts'].forEach((v) {
        parts!.add(Parts.fromJson(v));
      });
    }
    addedBy = json['added_by'];
    isArchived = json['is_archived'];
    createdAt = json['created_at'].toString();
    updatedAt = json['updated_at'].toString();
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['id'] = id;
    data['dosha_type'] = doshaType;
    data['pluck_card_pdf_url'] = pluckCardPdfUrl;
    data['pluck_card_video_url'] = pluckCardVideoUrl;
    if (parts != null) {
      data['parts'] = parts!.map((v) => v.toJson()).toList();
    }
    data['added_by'] = addedBy;
    data['is_archived'] = isArchived;
    data['created_at'] = createdAt;
    data['updated_at'] = updatedAt;
    return data;
  }
}

class Parts {
  int? part;
  String? title;
  String? description;
  String? thumbnail;
  String? video;
  String? thumbnailUrl;
  String? videoUrl;

  Parts(
      {this.part,
        this.title,
        this.description,
        this.thumbnail,
        this.video,
        this.thumbnailUrl,
        this.videoUrl});

  Parts.fromJson(Map<String, dynamic> json) {
    part = json['part'];
    title = json['title'].toString();
    description = json['description'].toString();
    thumbnail = json['thumbnail'].toString();
    video = json['video'].toString();
    thumbnailUrl = json['thumbnail_url'].toString();
    videoUrl = json['video_url'].toString();
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['part'] = this.part;
    data['title'] = this.title;
    data['description'] = this.description;
    data['thumbnail'] = this.thumbnail;
    data['video'] = this.video;
    data['thumbnail_url'] = this.thumbnailUrl;
    data['video_url'] = this.videoUrl;
    return data;
  }
}
