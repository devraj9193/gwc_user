class EvalPage3Format{
  String vegNonVegVegan;
  String? vegNonVegVeganOther;
  String earlyMorning;
  String breakfast;
  String midDay;
  String lunch;
  String evening;
  String dinner;
  String postDinner;
  String? part;

  EvalPage3Format(
      {
        required this.vegNonVegVegan,
        this.vegNonVegVeganOther,
        required this.earlyMorning,
        required this.breakfast,
        required this.midDay,
        required this.lunch,
        required this.evening,
        required this.dinner,
        required this.postDinner,
        this.part,
      });

  Map<String, dynamic> toMap() {
    final Map<String, String> data = <String, String>{};
    data['veg_nonveg_vegan'] = vegNonVegVegan;
    if(vegNonVegVeganOther!.isNotEmpty) data['veg_nonveg_vegan_other'] = vegNonVegVeganOther!;
    data['early_morning'] = earlyMorning;
    data['breakfast'] = breakfast;
    data['mid_day'] = midDay;
    data['lunch'] = lunch;
    data['evening'] = evening;
    data['dinner'] = dinner;
    data['post_dinner'] = postDinner;
    data['part'] = part!;
    return data;
  }

  factory EvalPage3Format.fromMap(Map<String, dynamic> map) {
    return EvalPage3Format(
        vegNonVegVegan: map['vegNonVegVegan'] as String,
        vegNonVegVeganOther: map['veg_nonveg_vegan_other'] as String,
        earlyMorning: map['earlyMorning'] as String,
        breakfast: map['breakfast'] as String,
        midDay: map['midDay'] as String,
        lunch: map['lunch'] as String,
        evening: map['evening'] as String,
        dinner: map['dinner'] as String,
        postDinner: map['postDinner'] as String,
        part : map['part'] as String
    );
  }

}