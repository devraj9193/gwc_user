import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_sizer/flutter_sizer.dart';
import 'package:gwc_customer_web/widgets/button_widget.dart';
import 'package:gwc_customer_web/widgets/constants.dart';
import 'package:gwc_customer_web/widgets/text_field_widgets/text_field_title.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import 'package:reviews_slider/reviews_slider.dart';

import '../../controllers/providers/mpg_form_provider.dart';
import '../../utils/responsive_helper.dart';
import '../../widgets/text_field_widgets/custom_date_text_field.dart';
import '../eval_screens/widgets/common_selection_widget.dart';

class ProgramFeedback extends StatefulWidget {
  final VoidCallback? onSuccess;

  const ProgramFeedback({
    Key? key,
    this.onSuccess,
  }) : super(key: key);

  @override
  State<ProgramFeedback> createState() => _ProgramFeedbackState();
}

class _ProgramFeedbackState extends State<ProgramFeedback> {
  final PageController _pageController = PageController(
    viewportFraction: 0.88,
  );

  int currentIndex = 0;

  final List<Color> cardColors = [
    const Color(0xffE8F7EF),
    const Color(0xffFFF6E8),
    const Color(0xffEEF4FF),
    const Color(0xffFDECEC),
    const Color(0xffF2EEFF),
  ];

  List<Map<String, dynamic>> slides = [];

  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      final provider = context.read<MpgFormProvider>();

      slides = [
        /// 1
        {
          "color": cardColors[0],
          "questions": [
            {
              "type": "checkbox",
              "title": "Changes I see after the program (Pick all that apply)",
              "providerKey": "afterProgram",
              "options": provider.afterTheProgram.map((e) => e.title).toList(),
            }
          ]
        },

        /// 2
        {
          "color": cardColors[1],
          "questions": [
            {
              "type": "radio",
              "title": "To What Extent Did The Program Heal Your Gut Issues",
              "providerKey": "gutIssues",
              "options": provider.gutIssuesList,
            }
          ]
        },

        /// 3
        {
          "color": cardColors[2],
          "questions": [
            {
              "type": "radio",
              "title":
                  "How well did you stick to the plan given to you (meal plan / yoga plan / breathing exercises)?",
              "providerKey": "breathing",
              "options": provider.breathingList,
            }
          ]
        },

        /// 4
        {
          "color": cardColors[3],
          "questions": [
            {
              "type": "radio",
              "title": "Was The Meal Plan Easy To Follow",
              "providerKey": "mealFollow",
              "options": ["Yes", "No"],
            }
          ]
        },

        /// 5
        {
          "color": cardColors[4],
          "questions": [
            {
              "type": "radio",
              "title": "Was The Yoga Plan Easy To Follow",
              "providerKey": "yogaFollow",
              "options": ["Yes", "No"],
            }
          ]
        },

        /// 6
        {
          "color": cardColors[0],
          "questions": [
            {
              "type": "text",
              "title": "Comments On The Meal Or Yoga Plans",
              "controller": provider.mealOrYogaController,
            },
            {
              "type": "text",
              "title":
                  "Has The Program Improved Your Health In Another Way Apart From Your Gut Issues? Please Mention",
              "controller": provider.improvedHealthController,
            },
          ]
        },

        /// 7
        {
          "color": cardColors[1],
          "questions": [
            {
              "type": "text",
              "title": "What Were The Positive Highlights Of Your Program",
              "controller": provider.positiveController,
            },
            {
              "type": "text",
              "title": "What Were The Negative Highlights Of Your Program",
              "controller": provider.negativeController,
            },
          ]
        },

        /// 8
        {
          "color": cardColors[2],
          "questions": [
            {
              "type": "checkbox",
              "title": "Feedback on Infusions",
              "providerKey": "infusions",
              "options": provider.feedbackOnKitItems,
            }
          ]
        },

        /// 9
        {
          "color": cardColors[3],
          "questions": [
            {
              "type": "checkbox",
              "title": "Feedback on Soups",
              "providerKey": "soups",
              "options": provider.feedbackOnKitItems,
            }
          ]
        },

        /// 10
        {
          "color": cardColors[4],
          "questions": [
            {
              "type": "checkbox",
              "title": "Feedback on Porridges",
              "providerKey": "porridge",
              "options": provider.feedbackOnKitItems,
            }
          ]
        },

        /// 11
        {
          "color": cardColors[0],
          "questions": [
            {
              "type": "checkbox",
              "title": "Feedback on Podi",
              "providerKey": "podi",
              "options": provider.feedbackOnKitItems,
            }
          ]
        },

        /// 12
        {
          "color": cardColors[1],
          "questions": [
            {
              "type": "checkbox",
              "title": "Feedback on Kheer",
              "providerKey": "kheer",
              "options": provider.feedbackOnKitItems,
            }
          ]
        },

        /// 13
        {
          "color": cardColors[2],
          "questions": [
            {
              "type": "text",
              "title":
                  "Please let us know if there is anything about the kit items that you think we could improve",
              "controller": provider.kitItemsController,
            },
            {
              "type": "text",
              "title":
                  "If you feel that we could use some improvement, kindly offer your suggestions.",
              "controller": provider.suggestionsController,
            },
          ]
        },

        /// 14
        {
          "color": cardColors[3],
          "questions": [
            {
              "type": "text",
              "title": "Can We Get A Brief Testimonial (50-100 words)",
              "controller": provider.testimonialController,
            },
            {
              "type": "text",
              "title":
                  "Please Mention Names & Numbers Of People You Would Like To Refer",
              "controller": provider.referenceController,
            },
          ]
        },

        /// 15
        {
          "color": cardColors[4],
          "questions": [
            {
              "type": "radio",
              "title":
                  'Would You Like To Sign Up For Our Membership That Gives You Support Plans, Lifestyle Management & Discounts On Future Programs & Consultations',
              "providerKey": "supportPlans",
              "options": provider.yesNo,
            }
          ]
        },

        /// 16
        {
          "color": cardColors[0],
          "questions": [
            {
              "type": "file",
              "title":
                  "Can We Get A Picture Of You To Put A Face To This Feedback?",
            }
          ]
        },

        /// 17
        {
          "color": cardColors[1],
          "questions": [
            {
              "type": "rating",
              "title": "Support from Doctors during the program",
              "providerKey": "rating1",
            },
            {
              "type": "rating",
              "title": "Chat Support",
              "providerKey": "rating2",
            },
            {
              "type": "rating",
              "title": "Home remedies during the program",
              "providerKey": "rating3",
            },
          ]
        },
      ];

      setState(() {});
    });
  }

  final Map<String, dynamic> answers = {};

  bool validateSlide(List questions) {
    final provider = context.read<MpgFormProvider>();

    for (var question in questions) {
      /// RADIO
      if (question["type"] == "radio") {
        if ((answers[question["providerKey"]] ?? "").toString().isEmpty) {
          return false;
        }
      }

      /// CHECKBOX
      if (question["type"] == "checkbox") {
        final list = answers[question["providerKey"]] ?? [];

        if (list.isEmpty) {
          return false;
        }
      }

      /// TEXT
      if (question["type"] == "text") {
        final TextEditingController controller = question["controller"];

        if (controller.text.trim().isEmpty) {
          return false;
        }
      }

      /// FILE
      if (question["type"] == "file") {
        if (provider.feedbackFile.isEmpty) {
          return false;
        }
      }

      /// RATING
      /// RATING
      if (question["type"] == "rating") {
        String ratingValue = "";

        if (question["providerKey"] == "rating1") {
          ratingValue =
              provider.rating1.isEmpty ? "Very Good" : provider.rating1;
        } else if (question["providerKey"] == "rating2") {
          ratingValue =
              provider.rating2.isEmpty ? "Very Good" : provider.rating2;
        } else if (question["providerKey"] == "rating3") {
          ratingValue =
              provider.rating3.isEmpty ? "Very Good" : provider.rating3;
        }

        if (ratingValue.isEmpty) {
          return false;
        }
      }
    }

    return true;
  }

  void nextPage() {
    if (currentIndex < 16) {
      _pageController.nextPage(
        duration: const Duration(milliseconds: 850),
        curve: Curves.easeOutCubic,
      );
    }
  }

  void previousPage() {
    if (currentIndex > 0) {
      _pageController.previousPage(
        duration: const Duration(milliseconds: 850),
        curve: Curves.easeOutCubic,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final responsive = ResponsiveHelper(context);

    final provider = context.watch<MpgFormProvider>();

    return PageView.builder(
      controller: _pageController,
      physics: const BouncingScrollPhysics(),
      itemCount: slides.length,
      onPageChanged: (value) async {
        /// FORWARD ONLY VALIDATE

        if (value > currentIndex) {
          final isValid = validateSlide(slides[currentIndex]["questions"]);

          /// INVALID → RETURN BACK
          if (!isValid) {
            Future.delayed(
              const Duration(milliseconds: 120),
              () {
                _pageController.animateToPage(
                  currentIndex,
                  duration: const Duration(milliseconds: 350),
                  curve: Curves.easeOut,
                );
              },
            );

            return;
          }
        }

        /// VALID / BACKWARD
        setState(() {
          currentIndex = value;
        });
      },
      itemBuilder: (context, index) {
        final slide = slides[index];

        return AnimatedBuilder(
          animation: _pageController,
          builder: (context, child) {
            double page = 0;

            if (_pageController.hasClients &&
                _pageController.position.haveDimensions) {
              page = _pageController.page ?? currentIndex.toDouble();
            } else {
              page = currentIndex.toDouble();
            }

            final diff = page - index;

            /// ROTATION
            final rotate = diff * 0.06;

            /// SCALE
            final scale = (1 - (diff.abs() * 0.10)).clamp(0.90, 1.0);

            /// TRANSLATE
            final translate = diff * -40;

            return Transform.translate(
              offset: Offset(translate, 0),
              child: Transform.rotate(
                angle: rotate,
                alignment: Alignment.center,
                child: Transform.scale(
                  scale: scale,
                  child: Container(
                    margin: EdgeInsets.only(
                      left: responsive.isDesktop ? 10.w : 0.w,
                      top: 2.h,
                      bottom: 12.h,
                      right: responsive.isDesktop ? 10.w : 0.w,
                    ),
                    padding:
                        EdgeInsets.symmetric(horizontal: 2.w, vertical: 2.h),
                    decoration: BoxDecoration(
                        color: slide["color"],
                        border: Border.all(color: borderColor),
                        borderRadius: BorderRadius.circular(28),
                        boxShadow: const [
                          BoxShadow(
                            color: borderColor,
                            blurRadius: 10,
                            offset: Offset(3, 5),
                          ),
                        ]),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        /// =========================
                        /// PROGRESS
                        /// =========================

                        ClipRRect(
                          borderRadius: BorderRadius.circular(50),
                          child: LinearProgressIndicator(
                            minHeight: 0.7.h,
                            value: (currentIndex + 1) / slides.length,
                            backgroundColor: const Color(0xffDDE5E1),
                            valueColor: AlwaysStoppedAnimation<Color>(
                              HSLColor.fromColor(slide["color"])
                                  .withLightness(
                                    (HSLColor.fromColor(slide["color"])
                                                .lightness -
                                            0.28)
                                        .clamp(0.0, 1.0),
                                  )
                                  .toColor(),
                            ),
                          ),
                        ),

                        SizedBox(height: 3.h),

                        /// =========================
                        /// QUESTION
                        /// =========================

                        Expanded(
                          child: Center(
                            child: ListView.builder(
                              shrinkWrap: true,
                              physics: const BouncingScrollPhysics(),
                              itemCount: slide["questions"].length,
                              itemBuilder: (context, qIndex) {
                                final question = slide["questions"][qIndex];
                                return Padding(
                                  padding: EdgeInsets.only(bottom: 3.h),
                                  child: LabelWidget(
                                    text: question["title"],
                                    clr: gBlackColor,
                                    isAlignCenter: true,
                                    isRequired: true,
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.center,
                                      mainAxisAlignment:
                                          MainAxisAlignment.center,
                                      children: [
                                        SizedBox(height: 2.h),

                                        /// =========================
                                        /// RADIO
                                        /// =========================
                                        if (question["type"] == "radio")
                                          radioSections(provider, question),

                                        /// =========================
                                        /// CHECKBOX
                                        /// =========================
                                        if (question["type"] == "checkbox")
                                          checkBoxSections(
                                              responsive, provider, question),

                                        /// =========================
                                        /// TEXT FIELD
                                        /// =========================

                                        if (question["type"] == "text")
                                          Center(
                                            child: SizedBox(
                                              width: responsive.isDesktop
                                                  ? 40.w
                                                  : double.infinity,
                                              child: CustomTextField(
                                                controller:
                                                    question["controller"],
                                                onChanged: (v) {
                                                  setState(() {});
                                                },
                                                contentPaddingHeight: 2.5,
                                                radius: 12,
                                                borderType:
                                                    TextFieldBorderType.full,
                                                borderClr: borderColor,
                                                hintText: "Your answer",
                                                maxLength: 4,
                                                validator: (v) => v == null ||
                                                        v.isEmpty
                                                    ? 'Please enter your answer'
                                                    : null,
                                              ),
                                            ),
                                          ),

                                        /// =========================
                                        /// FILE
                                        /// =========================

                                        if (question["type"] == "file")
                                          InkWell(
                                            borderRadius:
                                                BorderRadius.circular(16),
                                            onTap: () {
                                              showPickerOptions(provider);
                                            },
                                            child: Container(
                                              width: double.infinity,
                                              padding: EdgeInsets.symmetric(
                                                vertical: 2.h,
                                                horizontal: 4.w,
                                              ),
                                              decoration: BoxDecoration(
                                                color: Colors.white,
                                                borderRadius:
                                                    BorderRadius.circular(16),
                                              ),
                                              child: Column(
                                                children: [
                                                  Icon(
                                                    Icons.upload_file_rounded,
                                                    size: 5.h,
                                                  ),
                                                  SizedBox(height: 1.h),
                                                  Text(
                                                    provider.feedbackFile
                                                            .isEmpty
                                                        ? "Upload File"
                                                        : "${provider.feedbackFile.length} Files Selected",
                                                  ),
                                                ],
                                              ),
                                            ),
                                          ),

                                        /// =========================
                                        /// RATING
                                        /// =========================

                                        if (question["type"] == "rating")
                                          Padding(
                                            padding: EdgeInsets.only(
                                                left: 3.w, right: 3.w),
                                            child: ReviewSlider(
                                              initialValue: 4,
                                              circleDiameter: 32,
                                              onChange: (int value) {
                                                setState(() {
                                                  String ratingText = "";

                                                  if (value == 4) {
                                                    ratingText = "Very Good";
                                                  } else if (value == 3) {
                                                    ratingText = "Good";
                                                  } else if (value == 2) {
                                                    ratingText = "Average";
                                                  } else if (value == 1) {
                                                    ratingText =
                                                        "Below Average";
                                                  } else {
                                                    ratingText = "Poor";
                                                  }

                                                  /// RATING 1
                                                  if (question["providerKey"] ==
                                                      "rating1") {
                                                    provider.rating1 =
                                                        ratingText;
                                                  }

                                                  /// RATING 2
                                                  else if (question[
                                                          "providerKey"] ==
                                                      "rating2") {
                                                    provider.rating2 =
                                                        ratingText;
                                                  }

                                                  /// RATING 3
                                                  else if (question[
                                                          "providerKey"] ==
                                                      "rating3") {
                                                    provider.rating3 =
                                                        ratingText;
                                                  }

                                                  provider.notifyListeners();
                                                });
                                              },
                                            ),
                                          ),
                                      ],
                                    ),
                                  ),
                                );
                              },
                            ),
                          ),
                        ),

                        Divider(
                          color: Colors.grey.withOpacity(0.18),
                        ),

                        SizedBox(height: 1.h),

                        /// =========================
                        /// BOTTOM
                        /// =========================

                        Row(
                          children: [
                            RichText(
                              text: TextSpan(
                                text: "${currentIndex + 1}",
                                style: TextStyle(
                                  color: gBlackColor,
                                  fontSize: fontSize11,
                                  fontFamily: fontBold,
                                ),
                                children: [
                                  TextSpan(
                                    text: "  of 17",
                                    style: TextStyle(
                                      color: kLineColor,
                                      fontFamily: fontBook,
                                      fontSize: fontSize11,
                                    ),
                                  ),
                                ],
                              ),
                            ),

                            const Spacer(),

                            /// BACK

                            InkWell(
                              borderRadius: BorderRadius.circular(100),
                              onTap: currentIndex == 0 ? null : previousPage,
                              child: AnimatedContainer(
                                duration: const Duration(milliseconds: 250),
                                width: 4.5.h,
                                height: 4.5.h,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: currentIndex == 0
                                      ? Colors.grey.shade200
                                      : gWhiteColor,
                                  boxShadow: currentIndex == 0
                                      ? []
                                      : [
                                          BoxShadow(
                                            color:
                                                Colors.black.withOpacity(0.08),
                                            blurRadius: 8,
                                            offset: const Offset(0, 3),
                                          ),
                                        ],
                                ),
                                child: Icon(
                                  Icons.chevron_left_rounded,
                                  color: currentIndex == 0
                                      ? Colors.grey.shade500
                                      : gBlackColor,
                                  size: 3.h,
                                ),
                              ),
                            ),
                            SizedBox(width: 1.w),

                            /// NEXT
                            ButtonWidget(
                              text: currentIndex == slides.length - 1
                                  ? "Submit"
                                  : "Continue",
                              onPressed: provider.isLoading(MpgLoading.program)
                                  ? null
                                  : validateSlide(slide["questions"])
                                      ? () async {
                                          // if (currentIndex ==
                                          //     slides.length - 1) {
                                          //   final payload =
                                          //       buildFinalFeedbackPayload(
                                          //           provider);
                                          //
                                          //   bool success = await provider
                                          //       .submitProgramApi(
                                          //
                                          //   );
                                          //
                                          //   if (success) {
                                          //     widget.onSuccess?.call();
                                          //   }
                                          // } else {
                                          //   nextPage();
                                          // }
                                        }
                                      : null,
                              isLoading: provider.isLoading(MpgLoading.program),
                              color: validateSlide(slide["questions"])
                                  ? gsecondaryColor
                                  : Colors.white54,
                              textColor: validateSlide(slide["questions"])
                                  ? Colors.white
                                  : Colors.grey,
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }

  ///RADIO
  radioSections(MpgFormProvider provider, dynamic question) {
    return Center(
      child: Wrap(
        alignment: WrapAlignment.center,
        spacing: 1.5.w,
        runSpacing: 2.5.h,
        children: question["options"].map<Widget>(
          (item) {
            final isSelected = answers[question["providerKey"]] == item;

            /// DEFAULT
            Color selectedColor = gsecondaryColor;

            /// YES / NO
            if (item.toString().toLowerCase() == "yes") {
              selectedColor = const Color(0xff22C55E);
            } else if (item.toString().toLowerCase() == "no") {
              selectedColor = const Color(0xffEF4444);
            }

            /// PERCENTAGE COLORS
            else if (item.toString().contains("Below")) {
              selectedColor = const Color(0xffFF3B30);
            } else if (item.toString().contains("50%")) {
              selectedColor = const Color(0xffFF6B57);
            } else if (item.toString().contains("60%")) {
              selectedColor = const Color(0xffFF9F0A);
            } else if (item.toString().contains("70%")) {
              selectedColor = const Color(0xffFFB800);
            } else if (item.toString().contains("80%")) {
              selectedColor = const Color(0xff34C759);
            } else if (item.toString().contains("90%")) {
              selectedColor = const Color(0xff16A34A);
            }

            return InkWell(
              borderRadius: BorderRadius.circular(50),
              onTap: () {
                setState(() {
                  answers[question["providerKey"]] = item;

                  /// SLIDE 2
                  if (question["providerKey"] == "gutIssues") {
                    provider.selectedGutIssues = item;
                  }

                  /// SLIDE 3
                  else if (question["providerKey"] == "breathing") {
                    provider.selectedBreathing = item;
                  }

                  /// SLIDE 4
                  else if (question["providerKey"] == "mealFollow") {
                    provider.mealFollow = item;
                  }

                  /// SLIDE 5
                  else if (question["providerKey"] == "yogaFollow") {
                    provider.yogaFollow = item;
                  }

                  /// SLIDE 15
                  else if (question["providerKey"] == "supportPlans") {
                    provider.supportPlans = item;
                  }

                  provider.notifyListeners();
                });
              },
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 220),
                padding: EdgeInsets.symmetric(
                  horizontal: 1.8.w,
                  vertical: 1.3.h,
                ),
                decoration: BoxDecoration(
                  color: isSelected ? selectedColor : Colors.white,
                  borderRadius: BorderRadius.circular(50),
                  border: Border.all(
                    color: isSelected ? selectedColor : Colors.grey.shade300,
                  ),
                  boxShadow: isSelected
                      ? [
                          BoxShadow(
                            color: selectedColor.withOpacity(0.25),
                            blurRadius: 10,
                            offset: const Offset(0, 4),
                          ),
                        ]
                      : [],
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      width: 2.2.h,
                      height: 2.2.h,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: isSelected ? Colors.white : Colors.grey,
                          width: 1.5,
                        ),
                        color: isSelected ? Colors.white : Colors.transparent,
                      ),
                      child: isSelected
                          ? Center(
                              child: Container(
                                width: 0.9.h,
                                height: 0.9.h,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: selectedColor,
                                ),
                              ),
                            )
                          : null,
                    ),
                    SizedBox(width: 1.w),
                    Text(
                      item,
                      style: TextStyle(
                        fontSize: 11.sp,
                        fontWeight: FontWeight.w600,
                        color:
                            isSelected ? Colors.white : const Color(0xff2D3748),
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        ).toList(),
      ),
    );
  }

  ///CHECK BOX
  checkBoxSections(
      ResponsiveHelper responsive, MpgFormProvider provider, dynamic question) {
    return Column(
      children: question["options"].map<Widget>(
        (option) {
          final List selectedList = answers[question["providerKey"]] ?? [];

          final isSelected = selectedList.contains(option);

          Color selectedColor = gsecondaryColor;

          /// FEEDBACK COLORS
          if (option.toString().toLowerCase().contains("excellent")) {
            selectedColor = const Color(0xff16A34A);
          } else if (option.toString().toLowerCase().contains("good")) {
            selectedColor = const Color(0xff34C759);
          } else if (option.toString().toLowerCase().contains("average")) {
            selectedColor = const Color(0xffFFB800);
          } else if (option.toString().toLowerCase().contains("poor")) {
            selectedColor = const Color(0xffFF3B30);
          }

          return Padding(
            padding: EdgeInsets.only(bottom: 1.h),
            child: InkWell(
              borderRadius: BorderRadius.circular(50),
              onTap: () {
                setState(() {
                  List list = answers[question["providerKey"]] ?? [];

                  if (list.contains(option)) {
                    list.remove(option);
                  } else {
                    list.add(option);
                  }

                  answers[question["providerKey"]] = list;

                  /// SLIDE 1
                  if (question["providerKey"] == "afterProgram") {
                    provider.selectedAfterTheProgram = List<String>.from(list);
                  }

                  /// SLIDE 8
                  else if (question["providerKey"] == "infusions") {
                    provider.selectedInfusions = List<String>.from(list);
                  }

                  /// SLIDE 9
                  else if (question["providerKey"] == "soups") {
                    provider.selectedSoups = List<String>.from(list);
                  }

                  /// SLIDE 10
                  else if (question["providerKey"] == "porridge") {
                    provider.selectedPorridge = List<String>.from(list);
                  }

                  /// SLIDE 11
                  else if (question["providerKey"] == "podi") {
                    provider.selectedPodi = List<String>.from(list);
                  }

                  /// SLIDE 12
                  else if (question["providerKey"] == "kheer") {
                    provider.selectedKheer = List<String>.from(list);
                  }

                  provider.notifyListeners();
                });
              },
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 220),
                width: responsive.isDesktop ? 38.w : double.infinity,
                padding: EdgeInsets.symmetric(
                  horizontal: 1.5.w,
                  vertical: 1.5.h,
                ),
                decoration: BoxDecoration(
                  color: isSelected ? selectedColor : Colors.white,
                  borderRadius: BorderRadius.circular(50),
                  border: Border.all(
                    color: isSelected ? selectedColor : Colors.grey.shade300,
                  ),
                  boxShadow: isSelected
                      ? [
                          BoxShadow(
                            color: selectedColor.withOpacity(0.22),
                            blurRadius: 10,
                            offset: const Offset(0, 4),
                          ),
                        ]
                      : [],
                ),
                child: Row(
                  children: [
                    AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      width: 2.4.h,
                      height: 2.4.h,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(6),
                        border: Border.all(
                          color: isSelected ? Colors.white : Colors.grey,
                          width: 1.5,
                        ),
                        color: isSelected ? Colors.white : Colors.transparent,
                      ),
                      child: isSelected
                          ? Center(
                              child: Icon(
                                Icons.check_rounded,
                                size: 1.5.h,
                                color: selectedColor,
                              ),
                            )
                          : null,
                    ),
                    SizedBox(width: 1.w),
                    Expanded(
                      child: Text(
                        option,
                        textAlign: TextAlign.left,
                        style: TextStyle(
                          fontSize: 11.sp,
                          fontWeight: FontWeight.w600,
                          color: isSelected
                              ? Colors.white
                              : const Color(0xff2D3748),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ).toList(),
    );
  }

  final ImagePicker picker = ImagePicker();

  /// ============================
  /// PICK MULTIPLE FILES
  /// ============================
  Future<void> pickFiles(MpgFormProvider provider) async {
    final result = await FilePicker.platform.pickFiles(
      allowMultiple: true,
      withData: true,
      type: FileType.custom,
      allowedExtensions: ['pdf', 'jpg', 'jpeg', 'png', 'doc', 'docx'],
    );

    if (result != null && result.files.isNotEmpty) {
      setState(() {
        provider.feedbackFile.addAll(result.files);
      });
    }
  }

  /// ============================
  /// CAMERA
  /// ============================
  Future<void> pickFromCamera(MpgFormProvider provider) async {
    final image = await picker.pickImage(
      source: ImageSource.camera,
      imageQuality: 80,
    );

    if (image != null) {
      final bytes = await image.readAsBytes();

      setState(() {
        provider.feedbackFile.add(
          PlatformFile(
            name: image.name,
            size: bytes.length,
            bytes: bytes,
            path: image.path,
          ),
        );
      });
    }
  }

  /// ============================
  /// PICKER OPTIONS
  /// ============================
  void showPickerOptions(MpgFormProvider provider) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(28),
        ),
      ),
      builder: (_) {
        return Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              pickerTile(
                title: "Browse Files",
                icon: Icons.folder_open,
                onTap: () {
                  Navigator.pop(context);
                  pickFiles(provider);
                },
              ),
              pickerTile(
                title: "Camera",
                icon: Icons.camera_alt_outlined,
                onTap: () {
                  Navigator.pop(context);
                  pickFromCamera(provider);
                },
              ),
            ],
          ),
        );
      },
    );
  }

  Widget pickerTile({
    required String title,
    required IconData icon,
    required VoidCallback onTap,
  }) {
    return ListTile(
      onTap: onTap,
      contentPadding: EdgeInsets.zero,
      leading: Container(
        height: 48,
        width: 48,
        decoration: BoxDecoration(
          color: Colors.red.withOpacity(0.08),
          borderRadius: BorderRadius.circular(14),
        ),
        child: Icon(
          icon,
          color: Colors.red,
        ),
      ),
      title: Text(
        title,
        style: TextStyle(
          fontSize: 13.sp,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }

  /// ============================
  /// FILE SIZE
  /// ============================
  String formatBytes(int bytes) {
    double kb = bytes / 1024;
    double mb = kb / 1024;

    if (mb >= 1) {
      return "${mb.toStringAsFixed(1)} MB";
    }

    return "${kb.toStringAsFixed(1)} KB";
  }

  Map<String, dynamic> buildFinalFeedbackPayload(MpgFormProvider provider) {
    return {
      'program_status': "1",

      /// SLIDE 1
      'changes_after_program': provider.selectedAfterTheProgram.toString(),

      'other_changes_after_program':
          provider.afterTheProgramController.text.trim(),

      /// SLIDE 2
      'did_program_heal': provider.selectedGutIssues.toString(),

      /// SLIDE 3
      'stick_to_plan': provider.selectedBreathing.toString(),

      /// SLIDE 4
      'meal_plan_easy_to_follow': provider.mealFollow.toString(),

      /// SLIDE 5
      'yoga_plan_easy_to_follow': provider.yogaFollow.toString(),

      /// SLIDE 6
      'comments_on_meal_yoga_plans': provider.mealOrYogaController.text.trim(),

      'program_improve_health_anotherway':
          provider.improvedHealthController.text.trim(),

      /// SLIDE 7
      'program_positive_heighlights': provider.positiveController.text.trim(),

      'program_negative_heighlights': provider.negativeController.text.trim(),

      /// SLIDE 8
      'infusions': provider.selectedInfusions.toString(),

      /// SLIDE 9
      'soups': provider.selectedSoups.toString(),

      /// SLIDE 10
      'porridges': provider.selectedPorridge.toString(),

      /// SLIDE 11
      'podi': provider.selectedPodi.toString(),

      /// SLIDE 12
      'kheer': provider.selectedKheer.toString(),

      /// SLIDE 13
      'kit_items_improve_suggestions': provider.kitItemsController.text.trim(),

      'improvement_and_suggestions': provider.suggestionsController.text.trim(),

      /// SLIDE 14
      'brief_testimonial': provider.testimonialController.text.trim(),

      'refer_program': provider.referenceController.text.trim(),

      /// SLIDE 15
      'membership': provider.supportPlans.toString(),

      /// SLIDE 17
      'support_from_doctors': provider.rating1.toString(),

      'support_in_whatsapp_group': provider.rating2.toString(),

      'home_remedies_during_program': provider.rating3.toString(),

      /// STATIC
      'reason_of_program_discontinue': "0",
    };
  }
}
