import 'package:flutter/material.dart';
import 'package:flutter_sizer/flutter_sizer.dart';
import 'package:gwc_customer_web/new_screens/mpg_forms/gut_type_diagnosis.dart';
import 'package:gwc_customer_web/screens/dashboard_screen.dart';
import 'package:provider/provider.dart';

import '../../controllers/providers/mpg_form_provider.dart';
import '../../utils/navigation_helper.dart';
import '../../utils/responsive_helper.dart';
import '../../widgets/app_bar_widgets/common_app_bar_widget.dart';
import '../../widgets/constants.dart';
import '../../widgets/loading_indicator.dart';
import 'medical_feedback.dart';
import 'program_feedback.dart';

class MpgModels {
  final int id;
  final String title;
  final String? image;
  final IconData? icons;
  final bool isIcon;

  MpgModels({
    required this.id,
    required this.title,
    this.image,
    this.icons,
    this.isIcon = false,
  });
}

class MpgForm extends StatefulWidget {
  final int? currentForm;

  const MpgForm({Key? key, this.currentForm}) : super(key: key);

  @override
  State<MpgForm> createState() => _MpgFormState();
}

class _MpgFormState extends State<MpgForm> with TickerProviderStateMixin {
  late int selectedDetails;

  late AnimationController _pageAnimationController;

  final List<MpgModels> details = [
    MpgModels(
      id: 1,
      icons: Icons.favorite_border,
      title: "Medical Feedback",
    ),
    MpgModels(
      id: 2,
      icons: Icons.chat_bubble_outline,
      title: "Program Feedback",
    ),
    MpgModels(
      id: 3,
      icons: Icons.monitor_heart_outlined,
      title: "Gut Type Diagnosis",
    ),
  ];

  @override
  void initState() {
    super.initState();

    /// DEFAULT FIRST FORM
    selectedDetails = 3;

    Future.microtask(() async {
      final provider = context.read<MpgFormProvider>();

      await provider.fetchDash(context);
      await provider.fetchQA(context);

      final formsStatus = provider.formsStatus?.value;

      // /// ALL COMPLETED
      // if ((formsStatus?.isMedicalFeedbackSubmitted ?? false) &&
      //     (formsStatus?.isProgramFeedbackSubmitted ?? false) &&
      //     (formsStatus?.isGutDiagnosisSubmitted ?? false)) {
      //   if ((formsStatus?.isMedicalFeedbackSubmitted ?? false) &&
      //       (formsStatus?.isProgramFeedbackSubmitted ?? false) &&
      //       (formsStatus?.isGutDiagnosisSubmitted ?? false)) {
      //     print("✅ ALL FORMS COMPLETED");
      //
      //     selectedDetails = 1;
      //   }
      //
      //   selectedDetails = 1;
      // }
      //
      // /// MEDICAL COMPLETED
      // else if (formsStatus?.isMedicalFeedbackSubmitted ?? false) {
      //   selectedDetails = 2;
      // }

      // /// PROGRAM COMPLETED
      // else if (formsStatus?.isProgramFeedbackSubmitted ?? false) {
      //   selectedDetails = 3;
      // }

      /// DEFAULT
      // else {
      //   selectedDetails = 1;
      // }

      setState(() {});
    });

    _pageAnimationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 700),
    )..forward();
  }

  @override
  void dispose() {
    _pageAnimationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final responsive = ResponsiveHelper(context);
    final provider = context.watch<MpgFormProvider>();

    final formsStatus = provider.formsStatus?.value;

    return PopScope(
      canPop: false,
      child: Scaffold(
        backgroundColor: responsive.isDesktop ? gTapColor : gWhiteColor,
        appBar: CommonAppBarWidget(
          showBack: true,
          onBackTap: () {
            NavigationHelper.pop(context);
          },
          showLogo: true,
        ),
        body: provider.isLoading(MpgLoading.dash)
            ? const Center(child: LoadingIndicator())
            : SafeArea(
                child: FadeTransition(
                  opacity: _pageAnimationController,
                  child: Padding(
                    padding: EdgeInsets.symmetric(
                      horizontal: responsive.isDesktop ? 18.w : 3.w,
                      vertical: 1.h,
                    ),
                    child: SizedBox(
                      width: double.infinity,
                      height: double.infinity,
                      child: Stack(
                        clipBehavior: Clip.none,
                        alignment: Alignment.center,
                        children: [
                          /// ------------------------------------------------
                          /// MAIN FORM CARD
                          /// ------------------------------------------------
                          Positioned.fill(
                            child: Container(
                              key: ValueKey(selectedDetails),
                              child: selectedDetails == 1
                                  ? MedicalFeedback(
                                      onSuccess: () {
                                        setState(() {
                                          selectedDetails = 2;
                                        });
                                      },
                                    )
                                  : selectedDetails == 2
                                      ? ProgramFeedback(
                                          onSuccess: () {
                                            setState(() {
                                              selectedDetails = 3;
                                            });
                                          },
                                        )
                                      : GutTypeDiagnosis(
                                          onSuccess: () {
                                            NavigationHelper.push(
                                                context,
                                                const DashboardScreen(
                                                    index: 0));
                                          },
                                        ),
                            ),
                          ),

                          /// ------------------------------------------------
                          /// FLOATING BOTTOM TAB BAR
                          /// ------------------------------------------------
                          Positioned(
                            bottom: 2.h,
                            child: TweenAnimationBuilder(
                              duration: const Duration(milliseconds: 450),
                              tween: Tween<double>(
                                begin: 0.92,
                                end: 1,
                              ),
                              curve: Curves.easeOutBack,
                              builder: (context, double value, child) {
                                return Transform.scale(
                                  scale: value,
                                  child: child,
                                );
                              },
                              child: Container(
                                padding: EdgeInsets.symmetric(
                                    horizontal: 0.5.w, vertical: 1.h),
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.circular(20),
                                  boxShadow: [
                                    BoxShadow(
                                      color: Colors.black.withOpacity(0.08),
                                      blurRadius: 20,
                                      offset: const Offset(0, 6),
                                    ),
                                  ],
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: List.generate(
                                    details.length,
                                    (index) {
                                      final model = details[index];

                                      final bool isSelected =
                                          selectedDetails == model.id;

                                      /// COMPLETED FORM
                                      /// COMPLETED FORM
                                      bool isCompleted = false;

                                      if (model.id == 1) {
                                        isCompleted = formsStatus
                                                ?.isMedicalFeedbackSubmitted ??
                                            false;
                                      } else if (model.id == 2) {
                                        isCompleted = formsStatus
                                                ?.isProgramFeedbackSubmitted ??
                                            false;
                                      } else if (model.id == 3) {
                                        isCompleted = formsStatus
                                                ?.isGutDiagnosisSubmitted ??
                                            false;
                                      }

                                      return GestureDetector(
                                        onTap: isCompleted ||
                                                model.id == selectedDetails
                                            ? () {
                                                setState(() {
                                                  selectedDetails = model.id;
                                                });
                                              }
                                            : null,
                                        child: AnimatedOpacity(
                                          duration:
                                              const Duration(milliseconds: 250),
                                          opacity: isCompleted ||
                                                  model.id == selectedDetails
                                              ? 1
                                              : 0.45,
                                          child: AnimatedContainer(
                                            duration: const Duration(
                                              milliseconds: 350,
                                            ),
                                            curve: Curves.easeInOutCubic,
                                            margin: EdgeInsets.symmetric(
                                                horizontal: 0.5.w),
                                            padding: EdgeInsets.symmetric(
                                              horizontal: responsive.isDesktop
                                                  ? 1.6.w
                                                  : 4.w,
                                              vertical: 1.3.h,
                                            ),
                                            decoration: BoxDecoration(
                                              color: isSelected
                                                  ? const Color(0xffFFF5F5)
                                                  : isCompleted
                                                      ? const Color(0xffF1FFF5)
                                                      : Colors.transparent,
                                              borderRadius:
                                                  BorderRadius.circular(14),
                                              border: Border(
                                                bottom: BorderSide(
                                                  color: isSelected
                                                      ? Colors.red
                                                      : isCompleted
                                                          ? Colors.green
                                                          : Colors.transparent,
                                                  width: 2.5,
                                                ),
                                              ),
                                              boxShadow: isSelected
                                                  ? [
                                                      BoxShadow(
                                                        color: Colors.red
                                                            .withOpacity(0.12),
                                                        blurRadius: 12,
                                                        spreadRadius: 1,
                                                        offset:
                                                            const Offset(0, 4),
                                                      ),
                                                    ]
                                                  : isCompleted
                                                      ? [
                                                          BoxShadow(
                                                            color: Colors.green
                                                                .withOpacity(
                                                                    0.10),
                                                            blurRadius: 10,
                                                            offset:
                                                                const Offset(
                                                                    0, 4),
                                                          ),
                                                        ]
                                                      : [],
                                            ),
                                            child: AnimatedSwitcher(
                                              duration: const Duration(
                                                  milliseconds: 250),
                                              transitionBuilder:
                                                  (child, animation) {
                                                return FadeTransition(
                                                  opacity: animation,
                                                  child: SlideTransition(
                                                    position: Tween<Offset>(
                                                      begin:
                                                          const Offset(0, 0.2),
                                                      end: Offset.zero,
                                                    ).animate(animation),
                                                    child: child,
                                                  ),
                                                );
                                              },
                                              child: Row(
                                                key: ValueKey(isSelected),
                                                children: [
                                                  AnimatedScale(
                                                    duration: const Duration(
                                                      milliseconds: 300,
                                                    ),
                                                    scale: isSelected ? 1.1 : 1,
                                                    child: Icon(
                                                      model.icons,
                                                      size: responsive.isDesktop
                                                          ? 2.1.h
                                                          : 2.h,
                                                      color: isSelected
                                                          ? Colors.red
                                                          : isCompleted
                                                              ? Colors.green
                                                              : const Color(
                                                                  0xff6B7A99),
                                                    ),
                                                  ),
                                                  SizedBox(width: 0.5.w),
                                                  Text(
                                                    model.title,
                                                    style: TextStyle(
                                                      fontSize:
                                                          responsive.isDesktop
                                                              ? 10.sp
                                                              : 9.sp,
                                                      fontWeight:
                                                          FontWeight.w600,
                                                      fontFamily: kFontMedium,
                                                      color: isSelected
                                                          ? Colors.red
                                                          : isCompleted
                                                              ? Colors.green
                                                              : const Color(
                                                                  0xff6B7A99),
                                                    ),
                                                  ),
                                                ],
                                              ),
                                            ),
                                          ),
                                        ),
                                      );
                                    },
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
      ),
    );
  }
}
