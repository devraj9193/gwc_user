class EvalPage4Format{
  String digesion;
  String diet;
  String foodAllergy;
  String intolerance;
  String cravings;
  String dislikeFood;
  String glasses_per_day;
  String? part;

  EvalPage4Format(
      {
        required this.digesion,
        required this.diet,
        required this.foodAllergy,
        required this.intolerance,
        required this.cravings,
        required this.dislikeFood,
        required this.glasses_per_day,
        this.part,
      });

  Map<String, dynamic> toMap() {
    final Map<String, String> data = new Map<String, String>();
    data['mention_if_any_food_affects_your_digesion'] = this.digesion;
    data['any_special_diet'] = this.diet;
    data['any_food_allergy'] = this.foodAllergy;
    data['any_intolerance'] = this.intolerance;
    data['any_severe_food_cravings'] = this.cravings;
    data['any_dislike_food'] = this.dislikeFood;
    data['no_galsses_day'] = this.glasses_per_day;
    data['part'] = this.part!;
    return data;
  }

  factory EvalPage4Format.fromMap(Map<String, dynamic> map) {
    return EvalPage4Format(
        digesion: map['digesion'] as String,
        diet: map['diet'] as String,
        foodAllergy: map['foodAllergy'] as String,
        intolerance: map['intolerance'] as String,
        cravings: map['cravings'] as String,
        dislikeFood: map['dislikeFood'] as String,
        glasses_per_day: map['glasses_per_day'] as String,
        part : map['part'] as String
    );
  }

}