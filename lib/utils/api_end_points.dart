class ApiEndpoints {
  // static const String baseUrl = "https://gutandhealth.com/api";
  static const String baseUrl = "https://gutandhealth.in/api";

  /// POST APIS
  // LOGIN(2)
  static String otpApiUrl() => "$baseUrl/sendOTP";

  static String loginApiUrl() => "$baseUrl/otp_login";

  //UPDATE PROFILE(1)
  static String updateProfileApiUrl() => "$baseUrl/submitForm/update_user_profile_v2";

  //EVAL(2)
  static String editUSerAddressApiUrl() => "$baseUrl/submitForm/postEditUserAddress_v2";

  static String submitEvalApiUrl() => "$baseUrl/submitForm/evaluation_form_v2";

  // EVAL AND VIDEOS TIME DURATION(1)
  static String videoLogsApiUrl() => "$baseUrl/submitForm/postUserVideoLogs_v2";

  // CONSULTATION AND REPORTS(4)
  static String bookAppointmentApiUrl() => "$baseUrl/getData/bookOnlineAppointment_v2";

  static String userReportApiUrl() => "$baseUrl/submitForm/user_report_v2";

  static String requestUserReportApiUrl() => "$baseUrl/submitForm/requested_user_report_v2";

  static String reportUploadApiUrl() => "$baseUrl/submitForm/report_upload_v2";

  // SHIPPING APPROVAL(1)
  static String shippingApprovalApiUrl() => "$baseUrl/submitForm/update_shipping_approval_v2";

  // MEAL PLAN(3)
  static String startProgramApiUrl() => "$baseUrl/submitForm/start_program_v2";

  static String submitChiefComplaintsApiUrl() => "$baseUrl/submitForm/postChiefComplaintsQA_v2";

  static String submitTrackerApiUrl() => "$baseUrl/submitData/online_patient_meal_tracking_v2";

  // FEEDBACKS FORM(3)
  static String programFeedbackApiUrl() => "$baseUrl/submitForm/program_feedback_v2";

  static String medicalFeedbackApiUrl() => "$baseUrl/submitForm/medical_feedback_v2";

  static String gutDiagnosisApiUrl() => "$baseUrl/submitForm/post_gut_type_diagnosis_v2";

  /// GET APIS
  //PROFILE SCREENS API(3)
  static String getUserApiUrl() => "$baseUrl/user";

  static String getTermsApiUrl() => "$baseUrl/list/terms_and_conditions_v2";

  static String getFaqApiUrl() => "$baseUrl/getDataList/faq_list";

  // FEED, TESTIMONIAL AND EVAL VIDEO(1)
  static String getProgramApiUrl() => "$baseUrl/list/welcome_screen_v2";

  //EVAL(3)
  static String getEvalApiUrl() => "$baseUrl/getData/get_evaluation_data_v2";

  static String getUserAddressApiUrl() => "$baseUrl/getData/getUserAddress_v2";

  static String getPinCodeApiUrl(String pin) => "$baseUrl/getData/pincode/$pin";

  //DASHBOARD(3)
  static String getDashApiUrl() => "$baseUrl/getData/get_dashboard_data"; // pending //

  static String getNotificationApiUrl() => "$baseUrl/getData/notification_list_v2";

  static String getHomeRemediesApiUrl() => "$baseUrl/list/home_remedies";

  //CONSULTATION AND REPORTS(4)
  static String getConsultationSlotsApiUrl() => "$baseUrl/getDataValue/get_unique_slots"; // pending //

  static String getPpcSlotsApiUrl() => "$baseUrl/postCETData/getPPCDoctorSlots"; // pending //

  static String getUploadReportsApiUrl() => "$baseUrl/getData/requested_reports_list_v2/doctor_requested_reports";

  static String getUserReportsApiUrl() => "$baseUrl/getData/user_reports_list_v2";

  //SHOPPING AND TRACKING(2)
  static String getShoppingApiUrl() => "$baseUrl/getData/get_shopping_list_v2";

  static String getTrackingApiUrl() => "$baseUrl/getData/shiprocket_tracking_v2";

  //MEAL PLAN(3)
  static String getMealPlanApiUrl() => "$baseUrl/getData/getMasterMealPlans"; // pending //

  static String getYogaListApiUrl() => "$baseUrl/getData/getYogaList_v2";

  static String getTrackerChiefComplaintsApiUrl() => "$baseUrl/getData/getChiefComplaintsQuestions_v2";

  //FEEDBACK(2)
  static String getMedicalFeedbackApiUrl() => "$baseUrl/getData/medical_feedback_v2";

  static String getGutDiagnosisApiUrl() => "$baseUrl/getData/get_gut_type_diagnosis_v2";
}
