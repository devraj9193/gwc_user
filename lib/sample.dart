import 'package:flutter/material.dart';
import 'package:gwc_customer_web/screens/new_profile_screens/gut_reset_reflection_screens/gut_reset_reflection_screen.dart';
import 'package:gwc_customer_web/widgets/button_widget.dart';
import 'package:syncfusion_flutter_pdfviewer/pdfviewer.dart';

import 'screens/medical_program_feedback_screen/medical_feedback_form.dart';

class PdfViewScreen extends StatefulWidget {
  const PdfViewScreen({Key? key}) : super(key: key);

  @override
  State<PdfViewScreen> createState() => _PdfViewScreenState();
}

class _PdfViewScreenState extends State<PdfViewScreen> {

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: ButtonWidget(
        text: 'Next',
        onPressed: () {
          Navigator.of(context).push(
            MaterialPageRoute(
              builder: (context) => const MedicalFeedbackForm(),
            ),
          );
        },
        isLoading: false,
      ),
    );
  }
}
