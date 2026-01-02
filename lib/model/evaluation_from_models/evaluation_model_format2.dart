class EvaluationModelFormat2 {
  String vegNonVegVegan;
  String? vegNonVegVeganOther;
  String earlyMorning;
  String breakfast;
  String midDay;
  String lunch;
  String evening;
  String dinner;
  String postDinner;
  String digesion;
  String diet;
  String foodAllergy;
  String intolerance;
  String cravings;
  String dislikeFood;
  String glasses_per_day;
  String habits;
  String? habits_other;
  String mealPreference;
  String? mealPreferenceOther;
  String hunger;
  String? hungerOther;
  String bowelPattern;
  String? bowelPatterOther;
  String sexuallyActive;
  String? sexualDrive;
  String? afterCoitus;
  String? beforeCoitus;
  String? postCoitus;
  String? lethargy;
  String? develop;
  String? libido;
  String? ejaculation;
  String? painCoitus;
  String? lowLibido;
  String? stress;
  String? part;

  EvaluationModelFormat2({
    required this.vegNonVegVegan,
    this.vegNonVegVeganOther,
    required this.earlyMorning,
    required this.breakfast,
    required this.midDay,
    required this.lunch,
    required this.evening,
    required this.dinner,
    required this.postDinner,
    required this.digesion,
    required this.diet,
    required this.foodAllergy,
    required this.intolerance,
    required this.cravings,
    required this.dislikeFood,
    required this.glasses_per_day,
    required this.habits,
    this.habits_other,
    required this.mealPreference,
    this.mealPreferenceOther,
    required this.hunger,
    this.hungerOther,
    required this.bowelPattern,
    this.bowelPatterOther,
    required this.sexuallyActive,
    this.sexualDrive,
    this.afterCoitus,
    this.postCoitus,
    this.beforeCoitus,
    this.lethargy,
    this.develop,
    this.libido,
    this.ejaculation,
    this.painCoitus,
    this.lowLibido,
    this.stress,
    this.part,
  });

  Map<String, dynamic> toMap() {
    final Map<String, String> data = <String, String>{};
    data['veg_nonveg_vegan'] = vegNonVegVegan;
    if (vegNonVegVeganOther!.isNotEmpty) {
      data['veg_nonveg_vegan_other'] = vegNonVegVeganOther!;
    }
    data['early_morning'] = earlyMorning;
    data['breakfast'] = breakfast;
    data['mid_day'] = midDay;
    data['lunch'] = lunch;
    data['evening'] = evening;
    data['dinner'] = dinner;
    data['post_dinner'] = postDinner;

    data['mention_if_any_food_affects_your_digesion'] = digesion;
    data['any_special_diet'] = diet;
    data['any_food_allergy'] = foodAllergy;
    data['any_intolerance'] = intolerance;
    data['any_severe_food_cravings'] = cravings;
    data['any_dislike_food'] = dislikeFood;
    data['no_galsses_day'] = glasses_per_day;
    data['any_habbit_or_addiction[]'] = habits;
    if (habits_other!.isNotEmpty) {
      data['any_habbit_or_addiction_other'] = habits_other!;
    }
    data['after_meal_preference'] = mealPreference;
    if (mealPreferenceOther!.isNotEmpty) {
      data['after_meal_preference_other'] = mealPreferenceOther!;
    }
    data['hunger_pattern'] = hunger;
    if (hungerOther!.isNotEmpty) {
      data['hunger_pattern_other'] = hungerOther!;
    }
    data['bowel_pattern'] = bowelPattern;
    if (bowelPatterOther!.isNotEmpty) {
      data['bowel_pattern_other'] = bowelPatterOther!;
    }
    data['sexually_active'] = sexuallyActive;
    if (sexualDrive!.isNotEmpty) {
      data['sexual_drive'] = sexualDrive!;
    }
    if (afterCoitus!.isNotEmpty) {
      data['coitus_pain'] = afterCoitus!;
    }
    if (beforeCoitus!.isNotEmpty) {
      data['pain_burning_post_coitus'] = beforeCoitus!;
    }
    if (postCoitus!.isNotEmpty) {
      data['coitus_burning_sensation'] = postCoitus!;
    }
    if (lethargy!.isNotEmpty) {
      data['coitus_lethargy_dullness'] = lethargy!;
    }
    if (develop!.isNotEmpty) {
      data['coitus_frequent_infections'] = develop!;
    }
    if (libido!.isNotEmpty) {
      data['libido_erection_quality'] = libido!;
    }
    if (ejaculation!.isNotEmpty) {
      data['ejaculation_issue'] = ejaculation!;
    }
    if (painCoitus!.isNotEmpty) {
      data['coitus_pain_bloating_gas'] = painCoitus!;
    }
    if (lowLibido!.isNotEmpty) {
      data['low_libido_symptoms'] = lowLibido!;
    }
    if (stress!.isNotEmpty) {
      data['abdominal_pelvic_heaviness'] = stress!;
    }

    data['part'] = part!;
    return data;
  }

  factory EvaluationModelFormat2.fromMap(Map<String, dynamic> map) {
    return EvaluationModelFormat2(
        vegNonVegVegan: map['vegNonVegVegan'] as String,
        vegNonVegVeganOther: map['veg_nonveg_vegan_other'] as String,
        earlyMorning: map['earlyMorning'] as String,
        breakfast: map['breakfast'] as String,
        midDay: map['midDay'] as String,
        lunch: map['lunch'] as String,
        evening: map['evening'] as String,
        dinner: map['dinner'] as String,
        postDinner: map['postDinner'] as String,
        digesion: map['digesion'] as String,
        diet: map['diet'] as String,
        foodAllergy: map['foodAllergy'] as String,
        intolerance: map['intolerance'] as String,
        cravings: map['cravings'] as String,
        dislikeFood: map['dislikeFood'] as String,
        glasses_per_day: map['glasses_per_day'] as String,
        habits: map['habits'] as String,
        habits_other: map['habits_other'] as String,
        mealPreference: map['mealPreference'] as String,
        mealPreferenceOther: map['mealPreferenceOther'] as String,
        hunger: map['hunger'] as String,
        hungerOther: map['hungerOther'] as String,
        bowelPattern: map['bowelPattern'] as String,
        bowelPatterOther: map['bowelPatterOther'] as String,
        sexuallyActive: map['sexually_active'] as String,
        sexualDrive: map['sexual_drive'] as String,
        afterCoitus: map['coitus_pain'] as String,
        beforeCoitus: map['pain_burning_post_coitus'] as String,
        postCoitus: map['coitus_burning_sensation'] as String,
        lethargy: map['coitus_lethargy_dullness'] as String,
        develop: map['coitus_frequent_infections'] as String,
        libido: map['libido_erection_quality'] as String,
        ejaculation: map['ejaculation_issue'] as String,
        painCoitus: map['coitus_pain_bloating_gas'] as String,
        lowLibido: map['low_libido_symptoms'] as String,
        stress: map['abdominal_pelvic_heaviness'] as String,
        part: map['part'] as String);
  }
}
