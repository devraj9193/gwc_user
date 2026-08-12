import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:gwc_customer_web/utils/navigation_helper.dart';
import 'package:gwc_customer_web/widgets/loading_indicator.dart';

import '../../../model/error_model.dart';
import '../../../model/program_model/start_program_on_swipe_model.dart';
import '../../../repository/api_service.dart';
import '../../../repository/program_repository/program_repository.dart';
import '../../../services/program_service/program_service.dart';
import '../../../utils/app_config.dart';
import '../../../widgets/constants.dart';
import '../combined_meal_screen.dart';
import 'program_start_screen.dart';
import 'package:http/http.dart' as http;

class StartDialogUI extends StatefulWidget {
  final String from;
  const StartDialogUI({Key? key, required this.from}) : super(key: key);

  @override
  State<StartDialogUI> createState() => _StartDialogUIState();
}

class _StartDialogUIState extends State<StartDialogUI> {
  bool isStarted = false;

  @override
  Widget build(BuildContext context) {
    String phaseName = widget.from;

    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(
          maxWidth: 450,
          maxHeight: 500,
        ),
        child: Material(
          color: Colors.transparent,
          child: Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(24),
            ),
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // ICON
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: Colors.red.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: const Icon(
                      Icons.play_circle_outline,
                      color: Colors.red,
                      size: 32,
                    ),
                  ),
                  const SizedBox(height: 20),
                  const Text(
                    "Ready to Start?",
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 10),

                  Text(
                    widget.from == ProgramPhaseType.preparatory.name
                        ? "Once you tap yes, tomorrow will be considered the 1st day of your $phaseName"
                        : "Once you tap yes, it will be considered as the 1st day of your $phaseName.",
                    style: TextStyle(
                      fontSize: fontSize14,
                      fontFamily: fontBook,
                      height: 1.5,
                      color: Colors.grey,
                    ),
                  ),
                  const SizedBox(height: 25),
                  Row(
                    children: [
                      Expanded(
                        child: GestureDetector(
                          onTap: () => Navigator.pop(context),
                          child: const Center(
                            child: Text(
                              "No, Wait",
                              style: TextStyle(color: Colors.grey),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: AbsorbPointer(
                          absorbing: isStarted,
                          child: GestureDetector(
                            onTap: () {
                              startProgram();
                            },
                            child: Container(
                              padding: const EdgeInsets.symmetric(vertical: 14),
                              decoration: BoxDecoration(
                                color: isStarted
                                    ? Colors.red.withOpacity(0.5)
                                    : Colors.red,
                                borderRadius: BorderRadius.circular(30),
                              ),
                              child: Center(
                                child: (isStarted)
                                    ? const Center(child: LoadingIndicator())
                                    : const Text(
                                        "Yes, Start!",
                                        style: TextStyle(color: Colors.white),
                                      ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  void startProgram() async {
    setState(() => isStarted = true);

    final phaseMap = {
      ProgramPhaseType.preparatory.name: {"start": "2", "stage": 0},
      ProgramPhaseType.detox.name: {"start": "1", "stage": 1},
      ProgramPhaseType.healing.name: {"start": "4", "stage": 2},
      ProgramPhaseType.transition.name: {"start": "3", "stage": 3},
    };

    final config = phaseMap[widget.from];

    if (config == null) {
      setState(() => isStarted = false);
      return;
    }

    final response = await ProgramService(repository: repository)
        .startProgramOnSwipeService(config["start"] as String);

    if (!mounted) return;

    if (response is StartProgramOnSwipeModel) {
      Navigator.pop(context);

      NavigationHelper.pushReplacement(
          context, CombinedPrepMealTransScreen(stage: config["stage"] as int));
    } else {
      final model = response as ErrorModel;

      Get.snackbar(
        "",
        model.message ?? AppConfig.oopsMessage,
        titleText: const SizedBox.shrink(),
        colorText: gWhiteColor,
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: gsecondaryColor.withOpacity(0.55),
      );

      AppConfig().showSnackbar(context, model.message ?? AppConfig.oopsMessage);
    }

    setState(() => isStarted = false);
  }

  final ProgramRepository repository = ProgramRepository(
    apiClient: ApiClient(
      httpClient: http.Client(),
    ),
  );
}
