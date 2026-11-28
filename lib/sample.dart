import 'package:flutter/material.dart';
import 'package:gwc_customer_web/widgets/button_widget.dart';

import 'new_screens/consultation_screens/consultation.dart';
import 'new_screens/meal_plan/meal_plan.dart';
import 'new_screens/mpg_forms/mpg_form.dart';
import 'screens/medical_program_feedback_screen/experience_product_feedback.dart';

class PdfViewScreen extends StatefulWidget {
  final bool isScreen;
  const PdfViewScreen({Key? key, this.isScreen = false}) : super(key: key);

  @override
  State<PdfViewScreen> createState() => _PdfViewScreenState();
}

class _PdfViewScreenState extends State<PdfViewScreen> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: ButtonWidget(
          text: 'Next',
          onPressed: () {
            Navigator.of(context).push(
              MaterialPageRoute(
                builder: (context) => widget.isScreen
                    ? MealPlan()
                    : const MpgForm(currentForm: 2),
              ),
            );
          },
          isLoading: false,
        ),
      ),
    );
  }
}
