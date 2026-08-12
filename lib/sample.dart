import 'package:flutter/material.dart';
import 'package:gwc_customer_web/screens/new_profile_screens/gut_reset_reflection_screens/gut_reset_reflection_screen.dart';
import 'package:gwc_customer_web/widgets/button_widget.dart';

import 'new_screens/consultation_screens/consultation.dart';
import 'new_screens/eval_screens/eval_screen.dart';
import 'new_screens/mpg_forms/mpg_form.dart';
import 'screens/appointment_screens/consultation_screens/upload_files.dart';
import 'screens/appointment_screens/new_screens/new_appointment_screen.dart';
import 'screens/combined_meal_plan/combined_meal_screen.dart';
import 'screens/combined_meal_plan/day_tracker.dart';
import 'screens/combined_meal_plan/program_start_screens/program_start_screen.dart';
import 'screens/combined_meal_plan/tracker_widgets/new_tracker_screen.dart';
import 'screens/cook_kit_shipping_screens/all_shopping_list_items.dart';
import 'screens/cook_kit_shipping_screens/cook_kit_tracking.dart';
import 'screens/cook_kit_shipping_screens/new_shipment_approved_screen.dart';
import 'screens/cook_kit_shipping_screens/new_shopping_list_screen.dart';
import 'screens/evalution_form/evaluation_form_screen.dart';
import 'screens/medical_program_feedback_screen/medical_feedback_form.dart';
import 'screens/medical_program_feedback_screen/web_feedback_forms_screen.dart';
import 'screens/program_plans/program_start_screen.dart';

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
                    ? const Consultation()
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
