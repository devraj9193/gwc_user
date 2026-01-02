class EvalPage5Format{
  String habits;
  String? habits_other;
  String mealPreference;
  String? mealPreferenceOther;
  String hunger;
  String? hungerOther;
  String bowelPattern;
  String? bowelPatterOther;
  String? part;

  EvalPage5Format(
      {
        required this.habits,
        this.habits_other,
        required this.mealPreference,
        this.mealPreferenceOther,
        required this.hunger,
        this.hungerOther,
        required this.bowelPattern,
        this.bowelPatterOther,
        this.part,
      });

  Map<String, dynamic> toMap() {
    final Map<String, String> data = new Map<String, String>();
    data['any_habbit_or_addiction[]'] = this.habits;
    if(habits_other!.isNotEmpty) data['any_habbit_or_addiction_other'] = this.habits_other!;
    data['after_meal_preference'] = this.mealPreference;
    if(mealPreferenceOther!.isNotEmpty) data['after_meal_preference_other'] = this.mealPreferenceOther!;
    data['hunger_pattern'] = this.hunger;
    if(hungerOther!.isNotEmpty) data['hunger_pattern_other'] = this.hungerOther!;
    data['bowel_pattern'] = this.bowelPattern;
    if(bowelPatterOther!.isNotEmpty) data['bowel_pattern_other'] = this.bowelPatterOther!;
    data['part'] = this.part!;
    return data;
  }

  factory EvalPage5Format.fromMap(Map<String, dynamic> map) {
    return EvalPage5Format(
        habits: map['habits'] as String,
        habits_other: map['habits_other'] as String,
        mealPreference: map['mealPreference'] as String,
        mealPreferenceOther: map['mealPreferenceOther'] as String,
        hunger: map['hunger'] as String,
        hungerOther: map['hungerOther'] as String,
        bowelPattern: map['bowelPattern'] as String,
        bowelPatterOther: map['bowelPatterOther'] as String,
        part : map['part'] as String
    );
  }

}