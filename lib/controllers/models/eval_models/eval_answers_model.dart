class EvalAnswersModel {
  int? status;
  int? errorCode;
  String? key;
  EvaluationAnswers? data;

  EvalAnswersModel({this.status, this.errorCode, this.key, this.data});

  EvalAnswersModel.fromJson(Map<String, dynamic> json) {
    status = json['status'];
    errorCode = json['errorCode'];
    key = json['key'].toString();
    data = json['data'] != null ? EvaluationAnswers.fromJson(json['data']) : null;
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['status'] = status;
    data['errorCode'] = errorCode;
    data['key'] = key;
    if (this.data != null) {
      data['data'] = this.data!.toJson();
    }
    return data;
  }
}

class EvaluationAnswers {
  int? id;
  int? patientId;
  String? weight;
  String? height;
  String? dateOfBirth;
  String? timeOfBirth;
  String? healthProblem;
  String? listProblems;
  String? listProblemsOther;
  String? listBodyIssues;
  String? tongueCoating;
  String? tongueCoatingOther;
  String? anyUrinationIssue;
  String? urineColor;
  String? urineColorOther;
  String? urineSmell;
  String? urineSmellOther;
  String? urineLookLike;
  String? urineLookLikeOther;
  String? closestStoolType;
  String? anyMedicalIntervationDoneBefore;
  String? anyMedicalIntervationDoneBeforeOther;
  String? anyMedicationConsumeAtMoment;
  String? anyTherapiesHaveDoneBefore;
  String? medicalReport;
  String? vegNonvegVegan;
  String? vegNonvegVeganOther;
  String? earlyMorning;
  String? breakfast;
  String? midDay;
  String? lunch;
  String? evening;
  String? dinner;
  String? postDinner;
  String? mentionIfAnyFoodAffectsYourDigesion;
  String? anySpecialDiet;
  String? anyFoodAllergy;
  String? anyIntolerance;
  String? anySevereFoodCravings;
  String? anyDislikeFood;
  String? noGalssesDay;
  String? anyHabbitOrAddiction;
  String? anyHabbitOrAddictionOther;
  String? afterMealPreference;
  String? afterMealPreferenceOther;
  String? hungerPattern;
  String? hungerPatternOther;
  String? bowelPattern;
  String? bowelPatternOther;
  String? sexuallyActive;
  String? sexualDrive;
  String? libidoErectionQuality;
  String? ejaculationIssue;
  String? painBurningPostCoitus;
  String? lowLibidoSymptoms;
  String? abdominalPelvicHeaviness;
  String? coitusPainBloatingGas;
  String? coitusPain;
  String? coitusBurningSensation;
  String? coitusLethargyDullness;
  String? coitusFrequentInfections;
  String? lmp;
  String? cycleLength;
  String? cycleDuration;
  String? anyClotsPresent;
  String? crampsDuringPeriods;
  String? vaginalDischarge;
  String? dischargeColour;
  String? regularity;
  String? obstetricHistory;
  String? allReportUploaded;
  String? createdAt;
  String? updatedAt;
  Patient? patient;

  EvaluationAnswers({
    this.id,
    this.patientId,
    this.weight,
    this.height,
    this.dateOfBirth,
    this.timeOfBirth,
    this.healthProblem,
    this.listProblems,
    this.listProblemsOther,
    this.listBodyIssues,
    this.tongueCoating,
    this.tongueCoatingOther,
    this.anyUrinationIssue,
    this.urineColor,
    this.urineColorOther,
    this.urineSmell,
    this.urineSmellOther,
    this.urineLookLike,
    this.urineLookLikeOther,
    this.closestStoolType,
    this.anyMedicalIntervationDoneBefore,
    this.anyMedicalIntervationDoneBeforeOther,
    this.anyMedicationConsumeAtMoment,
    this.anyTherapiesHaveDoneBefore,
    this.medicalReport,
    this.vegNonvegVegan,
    this.vegNonvegVeganOther,
    this.earlyMorning,
    this.breakfast,
    this.midDay,
    this.lunch,
    this.evening,
    this.dinner,
    this.postDinner,
    this.mentionIfAnyFoodAffectsYourDigesion,
    this.anySpecialDiet,
    this.anyFoodAllergy,
    this.anyIntolerance,
    this.anySevereFoodCravings,
    this.anyDislikeFood,
    this.noGalssesDay,
    this.anyHabbitOrAddiction,
    this.anyHabbitOrAddictionOther,
    this.afterMealPreference,
    this.afterMealPreferenceOther,
    this.hungerPattern,
    this.hungerPatternOther,
    this.bowelPattern,
    this.bowelPatternOther,
    this.sexuallyActive,
    this.sexualDrive,
    this.libidoErectionQuality,
    this.ejaculationIssue,
    this.painBurningPostCoitus,
    this.lowLibidoSymptoms,
    this.abdominalPelvicHeaviness,
    this.coitusPainBloatingGas,
    this.coitusPain,
    this.coitusBurningSensation,
    this.coitusLethargyDullness,
    this.coitusFrequentInfections,
    this.lmp,
    this.cycleLength,
    this.cycleDuration,
    this.anyClotsPresent,
    this.crampsDuringPeriods,
    this.vaginalDischarge,
    this.dischargeColour,
    this.regularity,
    this.obstetricHistory,
    this.allReportUploaded,
    this.createdAt,
    this.updatedAt,
    this.patient,
  });

  EvaluationAnswers.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    patientId = json['patient_id'];
    weight = json['weight'].toString();
    height = json['height'].toString();
    dateOfBirth = json['date_of_birth'].toString();
    timeOfBirth = json['time_of_birth'].toString();
    healthProblem = json['health_problem'].toString();
    listProblems = json['list_problems'].toString();
    listProblemsOther = json['list_problems_other'].toString();
    listBodyIssues = json['list_body_issues'].toString();
    tongueCoating = json['tongue_coating'].toString();
    tongueCoatingOther = json['tongue_coating_other'].toString();
    anyUrinationIssue = json['any_urination_issue'].toString();
    urineColor = json['urine_color'].toString();
    urineColorOther = json['urine_color_other'].toString();
    urineSmell = json['urine_smell'].toString();
    urineSmellOther = json['urine_smell_other'].toString();
    urineLookLike = json['urine_look_like'].toString();
    urineLookLikeOther = json['urine_look_like_other'].toString();
    closestStoolType = json['closest_stool_type'].toString();
    anyMedicalIntervationDoneBefore =
        json['any_medical_intervation_done_before'].toString();
    anyMedicalIntervationDoneBeforeOther =
        json['any_medical_intervation_done_before_other'].toString();
    anyMedicationConsumeAtMoment =
        json['any_medication_consume_at_moment'].toString();
    anyTherapiesHaveDoneBefore =
        json['any_therapies_have_done_before'].toString();
    medicalReport = json['medical_report'].toString();
    vegNonvegVegan = json['veg_nonveg_vegan'].toString();
    vegNonvegVeganOther = json['veg_nonveg_vegan_other'].toString();
    earlyMorning = json['early_morning'].toString();
    breakfast = json['breakfast'].toString();
    midDay = json['mid_day'].toString();
    lunch = json['lunch'].toString();
    evening = json['evening'].toString();
    dinner = json['dinner'].toString();
    postDinner = json['post_dinner'].toString();
    mentionIfAnyFoodAffectsYourDigesion =
        json['mention_if_any_food_affects_your_digesion'].toString();
    anySpecialDiet = json['any_special_diet'].toString();
    anyFoodAllergy = json['any_food_allergy'].toString();
    anyIntolerance = json['any_intolerance'].toString();
    anySevereFoodCravings = json['any_severe_food_cravings'].toString();
    anyDislikeFood = json['any_dislike_food'].toString();
    noGalssesDay = json['no_galsses_day'].toString();
    anyHabbitOrAddiction = json['any_habbit_or_addiction'].toString();
    anyHabbitOrAddictionOther =
        json['any_habbit_or_addiction_other'].toString();
    afterMealPreference = json['after_meal_preference'].toString();
    afterMealPreferenceOther = json['after_meal_preference_other'].toString();
    hungerPattern = json['hunger_pattern'].toString();
    hungerPatternOther = json['hunger_pattern_other'].toString();
    bowelPattern = json['bowel_pattern'].toString();
    bowelPatternOther = json['bowel_pattern_other'].toString();
    sexuallyActive = json['sexually_active'].toString();
    sexualDrive = json['sexual_drive'].toString();
    libidoErectionQuality = json['libido_erection_quality'].toString();
    ejaculationIssue = json['ejaculation_issue'].toString();
    painBurningPostCoitus = json['pain_burning_post_coitus'].toString();
    lowLibidoSymptoms = json['low_libido_symptoms'].toString();
    abdominalPelvicHeaviness = json['abdominal_pelvic_heaviness'].toString();
    coitusPainBloatingGas = json['coitus_pain_bloating_gas'].toString();
    coitusPain = json['coitus_pain'].toString();
    coitusBurningSensation = json['coitus_burning_sensation'].toString();
    coitusLethargyDullness = json['coitus_lethargy_dullness'].toString();
    coitusFrequentInfections = json['coitus_frequent_infections'].toString();
    lmp = json['lmp'].toString();
    cycleLength = json['cycle_length'].toString();
    cycleDuration = json['cycle_duration'].toString();
    anyClotsPresent = json['any_clots_present'].toString();
    crampsDuringPeriods = json['cramps_during_periods'].toString();
    vaginalDischarge = json['vaginal_discharge'].toString();
    dischargeColour = json['discharge_colour'].toString();
    regularity = json['regularity'].toString();
    obstetricHistory = json['obstetric_history'].toString();
    allReportUploaded = json['all_report_uploaded'].toString();
    createdAt = json['created_at'].toString();
    updatedAt = json['updated_at'].toString();
    patient =
        json['patient'] != null ? Patient.fromJson(json['patient']) : null;
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['id'] = id;
    data['patient_id'] = patientId;
    data['weight'] = weight;
    data['height'] = height;
    data['date_of_birth'] = dateOfBirth;
    data['time_of_birth'] = timeOfBirth;
    data['health_problem'] = healthProblem;
    data['list_problems'] = listProblems;
    data['list_problems_other'] = listProblemsOther;
    data['list_body_issues'] = listBodyIssues;
    data['tongue_coating'] = tongueCoating;
    data['tongue_coating_other'] = tongueCoatingOther;
    data['any_urination_issue'] = anyUrinationIssue;
    data['urine_color'] = urineColor;
    data['urine_color_other'] = urineColorOther;
    data['urine_smell'] = urineSmell;
    data['urine_smell_other'] = urineSmellOther;
    data['urine_look_like'] = urineLookLike;
    data['urine_look_like_other'] = urineLookLikeOther;
    data['closest_stool_type'] = closestStoolType;
    data['any_medical_intervation_done_before'] =
        anyMedicalIntervationDoneBefore;
    data['any_medical_intervation_done_before_other'] =
        anyMedicalIntervationDoneBeforeOther;
    data['any_medication_consume_at_moment'] = anyMedicationConsumeAtMoment;
    data['any_therapies_have_done_before'] = anyTherapiesHaveDoneBefore;
    data['medical_report'] = medicalReport;
    data['veg_nonveg_vegan'] = vegNonvegVegan;
    data['veg_nonveg_vegan_other'] = vegNonvegVeganOther;
    data['early_morning'] = earlyMorning;
    data['breakfast'] = breakfast;
    data['mid_day'] = midDay;
    data['lunch'] = lunch;
    data['evening'] = evening;
    data['dinner'] = dinner;
    data['post_dinner'] = postDinner;
    data['mention_if_any_food_affects_your_digesion'] =
        mentionIfAnyFoodAffectsYourDigesion;
    data['any_special_diet'] = anySpecialDiet;
    data['any_food_allergy'] = anyFoodAllergy;
    data['any_intolerance'] = anyIntolerance;
    data['any_severe_food_cravings'] = anySevereFoodCravings;
    data['any_dislike_food'] = anyDislikeFood;
    data['no_galsses_day'] = noGalssesDay;
    data['any_habbit_or_addiction'] = anyHabbitOrAddiction;
    data['any_habbit_or_addiction_other'] = anyHabbitOrAddictionOther;
    data['after_meal_preference'] = afterMealPreference;
    data['after_meal_preference_other'] = afterMealPreferenceOther;
    data['hunger_pattern'] = hungerPattern;
    data['hunger_pattern_other'] = hungerPatternOther;
    data['bowel_pattern'] = bowelPattern;
    data['bowel_pattern_other'] = bowelPatternOther;
    data['sexually_active'] = sexuallyActive;
    data['sexual_drive'] = sexualDrive;
    data['libido_erection_quality'] = libidoErectionQuality;
    data['ejaculation_issue'] = ejaculationIssue;
    data['pain_burning_post_coitus'] = painBurningPostCoitus;
    data['low_libido_symptoms'] = lowLibidoSymptoms;
    data['abdominal_pelvic_heaviness'] = abdominalPelvicHeaviness;
    data['coitus_pain_bloating_gas'] = coitusPainBloatingGas;
    data['coitus_pain'] = coitusPain;
    data['coitus_burning_sensation'] = coitusBurningSensation;
    data['coitus_lethargy_dullness'] = coitusLethargyDullness;
    data['coitus_frequent_infections'] = coitusFrequentInfections;
    data['lmp'] = lmp;
    data['cycle_length'] = cycleLength;
    data['cycle_duration'] = cycleDuration;
    data['any_clots_present'] = anyClotsPresent;
    data['cramps_during_periods'] = crampsDuringPeriods;
    data['vaginal_discharge'] = vaginalDischarge;
    data['discharge_colour'] = dischargeColour;
    data['regularity'] = regularity;
    data['obstetric_history'] = obstetricHistory;
    data['all_report_uploaded'] = allReportUploaded;
    data['created_at'] = createdAt;
    data['updated_at'] = updatedAt;
    if (patient != null) {
      data['patient'] = patient!.toJson();
    }
    return data;
  }
}

class Patient {
  int? id;
  int? userId;
  String? maritalStatus;
  String? address2;
  String? city;
  String? state;
  String? country;
  User? user;

  Patient({
    this.id,
    this.userId,
    this.maritalStatus,
    this.address2,
    this.city,
    this.state,
    this.country,
    this.user,
  });

  Patient.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    userId = json['user_id'];
    maritalStatus = json['marital_status'].toString();
    address2 = json['address2'].toString();
    city = json['city'].toString();
    state = json['state'].toString();
    country = json['country'].toString();
    user = json['user'] != null ? User.fromJson(json['user']) : null;
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['id'] = id;
    data['user_id'] = userId;
    data['marital_status'] = maritalStatus;
    data['address2'] = address2;
    data['city'] = city;
    data['state'] = state;
    data['country'] = country;
    if (user != null) {
      data['user'] = user!.toJson();
    }
    return data;
  }
}

class User {
  int? id;
  String? fname;
  String? lname;
  String? email;
  String? phone;
  String? gender;
  String? profession;
  String? address;
  String? age;
  String? pinCode;
  String? signupDate;

  User(
      {this.id,
      this.fname,
      this.lname,
      this.email,
      this.phone,
      this.gender,
      this.profession,
      this.address,
      this.age,
      this.pinCode,
      this.signupDate});

  User.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    fname = json['fname'].toString();
    lname = json['lname'].toString();
    email = json['email'].toString();
    phone = json['phone'].toString();
    gender = json['gender'].toString();
    profession = json['profession'].toString();
    address = json['address'].toString();
    age = json['age'].toString();
    pinCode = json['pincode'].toString();
    signupDate = json['signup_date'].toString();
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['id'] = id;
    data['fname'] = fname;
    data['lname'] = lname;
    data['email'] = email;
    data['phone'] = phone;
    data['gender'] = gender;
    data['profession'] = profession;
    data['address'] = address;
    data['age'] = age;
    data['pincode'] = pinCode;
    data['signup_date'] = signupDate;
    return data;
  }
}
