class EvalPage2Format {
  String weight;
  String height;
  String looking_to_heal;
  String checkList1;
  String? checkList1Other;
  String checkList2;
  String tongueCoating;
  String? tongueCoating_other;
  String urinationIssue;
  String urinColor;
  String? urinColor_other;
  String urinSmell;
  String? urinSmell_other;
  String urinLooksLike;
  String? urinLooksLike_other;
  String stoolDetails;
  String medical_interventions;
  String? medical_interventions_other;
  String medication;
  String holistic;
  String? allReportsUploaded;
  String? part;

  EvalPage2Format({
    required this.weight,
    required this.height,
    required this.looking_to_heal,
    required this.checkList1,
    this.checkList1Other,
    required this.checkList2,
    required this.tongueCoating,
    this.tongueCoating_other,
    required this.urinationIssue,
    required this.urinColor,
    this.urinColor_other,
    required this.urinSmell,
    this.urinSmell_other,
    required this.urinLooksLike,
    this.urinLooksLike_other,
    required this.stoolDetails,
    required this.medical_interventions,
    this.medical_interventions_other,
    required this.medication,
    required this.holistic,
    this.allReportsUploaded,
    this.part,
  });

  Map<String, dynamic> toMap() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['weight'] = weight;
    data['height'] = height;
    data['health_problem'] = looking_to_heal;
    data['list_problems[]'] = checkList1;
    if (checkList1Other!.isNotEmpty)
      data['list_problems_other'] = checkList1Other;
    data['list_body_issues[]'] = checkList2;
    data['tongue_coating'] = tongueCoating;
    if (tongueCoating_other!.isNotEmpty)
      data['tongue_coating_other'] = tongueCoating_other;
    data['any_urination_issue[]'] = urinationIssue;
    data['urine_color[]'] = urinColor;
    if (urinColor_other!.isNotEmpty)
      data['urine_color_other'] = urinColor_other;
    data['urine_smell[]'] = urinSmell;
    if (urinSmell_other!.isNotEmpty)
      data['urine_smell_other'] = urinSmell_other;
    data['urine_look_like'] = urinLooksLike;
    if (urinLooksLike_other!.isNotEmpty)
      data['urine_look_like_other'] = urinLooksLike_other;
    data['closest_stool_type'] = stoolDetails;
    data['any_medical_intervation_done_before[]'] = medical_interventions;
    if (medical_interventions_other!.isNotEmpty)
      data['any_medical_intervation_done_before_other'] =
          medical_interventions_other;
    data['any_medication_consume_at_moment'] = medication;
    data['any_therapies_have_done_before'] = holistic;
    if (allReportsUploaded != null)
      data['all_report_uploaded'] = allReportsUploaded;
    data['part'] = part;
    return data;
  }

  factory EvalPage2Format.fromMap(Map<String, dynamic> map) {
    return EvalPage2Format(
      weight: map['weight'] as String,
      height: map['height'] as String,
      looking_to_heal: map['looking_to_heal'] as String,
      checkList1: map['checkList1'] as String,
      checkList1Other: map['checkList1Other'] as String,
      checkList2: map['checkList2'] as String,
      tongueCoating: map['tongueCoating'] as String,
      tongueCoating_other: map['tongueCoating_other'] as String,
      urinationIssue: map['urinationIssue'] as String,
      urinColor: map['urinColor'] as String,
      urinColor_other: map['urinColor_other'] as String,
      urinSmell: map['urinSmell'] as String,
      urinSmell_other: map['urinSmell_other'] as String,
      urinLooksLike: map['urinLooksLike'] as String,
      urinLooksLike_other: map['urinLooksLike_other'] as String,
      stoolDetails: map['stoolDetails'] as String,
      medical_interventions: map['medical_interventions'] as String,
      medical_interventions_other: map['medical_interventions_other'] as String,
      medication: map['medication'] as String,
      holistic: map['holistic'] as String,
      allReportsUploaded: map['allReportsUploaded'] as String,
      part: map['part'] as String,
    );
  }
}
