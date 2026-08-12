import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_sizer/flutter_sizer.dart';
import 'package:http/http.dart' as http;
import 'package:provider/provider.dart';

import '../../../controllers/providers/meal_plan_providers.dart';
import '../../../model/chief_qa_model/send_qa_model.dart';
import '../../../model/combined_meal_model/meal_plan_tracker_modl/send_meal_plan_tracker_model.dart';
import '../../../model/error_model.dart';
import '../../../repository/api_service.dart';
import '../../../repository/chief_question_repo/chief_question_repo.dart';
import '../../../utils/app_config.dart';
import '../../../widgets/button_widget.dart';
import '../../../widgets/constants.dart';
import '../../../widgets/loading_indicator.dart';

class ChiefQuestionPage extends StatefulWidget {
  final String? phases;
  final SubmitMealPlanTrackerModel? proceedProgramDayModel;
  final PageController controller;

  const ChiefQuestionPage({
    Key? key,
    this.phases,
    this.proceedProgramDayModel,
    required this.controller,
  }) : super(key: key);

  @override
  State<ChiefQuestionPage> createState() => _ChiefQuestionPageState();
}

class _ChiefQuestionPageState extends State<ChiefQuestionPage> {
  final Map<String, int> selectedIndexes = {};
  final Map<String, dynamic> data = {};
  int? selectedIndex;
  bool submitLoading = false;

  final List<String> options = [
    "😣",
    "😕",
    "🙂",
    "😊",
    "🤩",
  ];

  final Map<String, String> optionMap = {
    "😣": "Below 50%",
    "😕": "50%-60%",
    "🙂": "60%-70%",
    "😊": "70%-80%",
    "🤩": "Above 80%",
  };

  final ChiefQuestionRepo repository = ChiefQuestionRepo(
    apiClient: ApiClient(
      httpClient: http.Client(),
    ),
  );

  @override
  void initState() {
    super.initState();
    Future.microtask(() {
      final provider = Provider.of<MealPlanProvider>(context, listen: false);
      if (provider.chiefQAList.isEmpty) {
        provider.getQAList();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final mealProvider = Provider.of<MealPlanProvider>(context);

    return mealProvider.isLoading(MealLoading.getQA)
        ? const Center(child: LoadingIndicator())
        : SingleChildScrollView(
            child: Padding(
              padding: EdgeInsets.symmetric(vertical: 0.h, horizontal: 3.w),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Text(
                  //   'Below 50% → Same as before, 80–100% → Resolved',
                  //   textAlign: TextAlign.center,
                  //   style: TextStyle(
                  //     fontSize: 14.dp,
                  //     fontFamily: kFontBook,
                  //     color: gsecondaryColor,
                  //   ),
                  // ),
                  // SizedBox(height: 1.h),
                  Text(
                    'To what extent did the Gut Issues heal today?',
                    style: TextStyle(
                      fontSize: 15.dp,
                      fontFamily: kFontBold,
                      color: eUser().mainHeadingColor,
                    ),
                  ),
                  ListView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: mealProvider.chiefQAList.length,
                    itemBuilder: (_, index) {
                      final title = mealProvider.chiefQAList[index];
                      final selectedIndex = selectedIndexes[title];

                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          SizedBox(height: 1.h),
                          Text(
                            title,
                            style: TextStyle(
                              fontSize: 14.dp,
                              fontFamily: kFontMedium,
                              color: eUser().mainHeadingColor,
                            ),
                          ),
                          SizedBox(height: 1.h),
                          Padding(
                            padding: EdgeInsets.symmetric(vertical: 1.h),
                            child: LayoutBuilder(
                              builder: (context, constraints) {
                                final isDesktop = constraints.maxWidth > 700;

                                return SizedBox(
                                  width: isDesktop
                                      ? constraints.maxWidth * .5
                                      : double.infinity,
                                  child: EmojiSelector(
                                    selectedIndex: selectedIndex,
                                    onChanged: (newIndex) {
                                      setState(() {
                                        selectedIndexes[title] = newIndex;
                                        data["QA[$title]"] =
                                            optionMap[options[newIndex]];
                                      });
                                    },
                                  ),
                                );
                              },
                            ),
                          ),
                        ],
                      );
                    },
                  ),
                  Padding(
                    padding: EdgeInsets.symmetric(vertical: 5.h),
                    child: Center(
                      child: ButtonWidget(
                        text: 'Submit',
                        onPressed: submitLoading
                            ? () {}
                            : () {
                                sendDataToApi(mealProvider);
                              },
                        isLoading: submitLoading,
                        radius: 10,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          );
  }

  bool _validateSelections(MealPlanProvider provider) {
    for (final item in provider.chiefQAList) {
      if (selectedIndexes[item] == null) {
        return false;
      }
    }
    return true;
  }

  Future<void> sendDataToApi(MealPlanProvider provider) async {
    if (!_validateSelections(provider)) {
      AppConfig().showSnackbar(
        context,
        'Please select an option for all items',
        isError: true,
        duration: 4,
      );
      return;
    }

    setState(() {
      submitLoading = true;
    });

    data['day'] = widget.proceedProgramDayModel?.day ?? '2';
    data['phase'] = widget.phases;

    final res = await repository.submitChiefQuestionAnswerRepo(data);

    if (res.runtimeType == SendChiefQaModel) {
      widget.controller.nextPage(
        duration: const Duration(milliseconds: 300),
        curve: Curves.linear,
      );
    } else {
      final result = (res as ErrorModel).message ?? '';
      AppConfig().showSnackbar(context, result, isError: true, duration: 4);
    }

    if (mounted) {
      setState(() {
        submitLoading = false;
      });
    }
  }
}

class EmojiSelector extends StatefulWidget {
  final int? selectedIndex;
  final ValueChanged<int> onChanged;

  const EmojiSelector({
    Key? key,
    required this.selectedIndex,
    required this.onChanged,
  }) : super(key: key);

  static const emojis = [
    'assets/images/tracker/red.png',
    'assets/images/tracker/orange.png',
    'assets/images/tracker/yellow.png',
    'assets/images/tracker/light_green.png',
    'assets/images/tracker/green.png',
  ];

  @override
  State<EmojiSelector> createState() => _EmojiSelectorState();
}

class _EmojiSelectorState extends State<EmojiSelector> {
  int? currentIndex;
  double dragOffset = 0;

  final emojiColors = [
    Colors.red,
    Colors.orange,
    Colors.yellow,
    Colors.lightGreen,
    Colors.green,
  ];

  @override
  void initState() {
    super.initState();
    currentIndex = widget.selectedIndex;
  }

  @override
  void didUpdateWidget(covariant EmojiSelector oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.selectedIndex != widget.selectedIndex) {
      currentIndex = widget.selectedIndex;
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();

    for (final image in EmojiSelector.emojis) {
      precacheImage(AssetImage(image), context);
    }
  }

  void _changeIndex(int newIndex) {
    if (newIndex < 0 || newIndex >= EmojiSelector.emojis.length) return;

    setState(() {
      currentIndex = newIndex;
    });

    widget.onChanged(newIndex);
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 80,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onHorizontalDragUpdate: (details) {
          dragOffset += details.delta.dx;

          if (dragOffset > 35) {
            dragOffset = 0;
            _changeIndex((currentIndex ?? 0) - 1);
          } else if (dragOffset < -35) {
            dragOffset = 0;
            _changeIndex((currentIndex ?? 0) + 1);
          }
        },
        onHorizontalDragEnd: (details) {
          final velocity = details.primaryVelocity ?? 0;
          if (velocity > 150) {
            _changeIndex((currentIndex ?? 0) - 1);
          } else if (velocity < -150) {
            _changeIndex((currentIndex ?? 0) + 1);
          }
          dragOffset = 0;
        },
        onHorizontalDragCancel: () {
          dragOffset = 0;
        },
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: List.generate(
            EmojiSelector.emojis.length,
            (index) {
              final isSelected = index == currentIndex;

              return Expanded(
                child: GestureDetector(
                  onTap: () => _changeIndex(index),
                  child: AnimatedScale(
                    scale: isSelected ? 1.25 : 1,
                    duration: const Duration(milliseconds: 200),
                    curve: Curves.easeOutBack,
                    child: AnimatedOpacity(
                      duration: const Duration(milliseconds: 200),
                      opacity: isSelected ? 1.0 : 0.7,
                      child: Transform.translate(
                        offset: Offset(0, isSelected ? -8 : 0),
                        child: ColorFiltered(
                          colorFilter: isSelected
                              ? const ColorFilter.mode(
                                  Colors.transparent,
                                  BlendMode.dst,
                                )
                              : const ColorFilter.matrix(<double>[
                                  // Grayscale
                                  0.2126, 0.7152, 0.0722, 0, 0,
                                  0.2126, 0.7152, 0.0722, 0, 0,
                                  0.2126, 0.7152, 0.0722, 0, 0,
                                  0, 0, 0, 1, 0,
                                ]),
                          child: Image(
                            image: AssetImage(EmojiSelector.emojis[index]),
                            width: isSelected ? 38 : 30,
                            height: isSelected ? 38 : 30,
                            fit: BoxFit.contain,
                            filterQuality: FilterQuality.low,
                            gaplessPlayback: true,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                // GestureDetector(
                //   behavior: HitTestBehavior.opaque,
                //   onTap: () => _changeIndex(index),
                //   child: AnimatedScale(
                //     duration: const Duration(milliseconds: 220),
                //     curve: Curves.easeOutBack,
                //     scale: scale,
                //     child: AnimatedOpacity(
                //       duration: const Duration(milliseconds: 220),
                //       opacity: currentIndex == null ? 1.0 : opacity,
                //       child: Transform.translate(
                //         offset: Offset(0, isSelected ? -8 : 0),
                //         child: AnimatedOpacity(
                //           duration: const Duration(milliseconds: 200),
                //           opacity: currentIndex == null
                //               ? 1
                //               : (isSelected ? 1 : 0.45),
                //           child: Image(
                //             image: AssetImage(EmojiSelector.emojis[index]),
                //             width: isSelected ? 38 : 30,
                //             height: isSelected ? 38 : 30,
                //             fit: BoxFit.contain,
                //             filterQuality: FilterQuality.low,
                //             gaplessPlayback: true,
                //             isAntiAlias: false,
                //           ),
                //         ),
                //         // ColorFiltered(
                //         //   colorFilter: isSelected
                //         //       ? const ColorFilter.mode(
                //         //           Colors.transparent, BlendMode.dst)
                //         //       : const ColorFilter.matrix([
                //         //           0.2126,
                //         //           0.7152,
                //         //           0.0722,
                //         //           0,
                //         //           0,
                //         //           0.2126,
                //         //           0.7152,
                //         //           0.0722,
                //         //           0,
                //         //           0,
                //         //           0.2126,
                //         //           0.7152,
                //         //           0.0722,
                //         //           0,
                //         //           0,
                //         //           0,
                //         //           0,
                //         //           0,
                //         //           1,
                //         //           0
                //         //         ]),
                //         //   child: AnimatedDefaultTextStyle(
                //         //     duration: const Duration(milliseconds: 250),
                //         //     curve: Curves.easeOut,
                //         //     style: TextStyle(fontSize: isSelected ? 34 : 30),
                //         //     child: Image(
                //         //       image: AssetImage(EmojiSelector.emojis[index]),
                //         //       width: isSelected ? 38 : 30,
                //         //       height: isSelected ? 38 : 30,
                //         //       fit: BoxFit.contain,
                //         //     ),
                //         //   ),
                //         // ),
                //       ),
                //     ),
                //   ),
                // ),
              );
            },
          ),
        ),
      ),
    );
  }
}
