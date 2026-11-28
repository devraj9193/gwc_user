import 'package:flutter/material.dart';
import 'package:flutter_sizer/flutter_sizer.dart';
import 'package:gwc_customer_web/screens/new_profile_screens/gut_reset_reflection_screens/widgets/grr_program_tab.dart';

import '../../../model/dashboard_model/get_dashboard_data_model.dart';
import '../../../utils/navigation_helper.dart';
import '../../../utils/responsive_helper.dart';
import '../../../widgets/app_bar_widgets/common_app_bar_widget.dart';
import '../../../widgets/constants.dart';
import '../../../widgets/pdf_view.dart';

class GutResetReflection extends StatefulWidget {
  final GetPPCPluckCards? getPPCPluckCards;
  final String? mealProtocolPdf;
  final String? grrJourneyPdf;
  const GutResetReflection(
      {Key? key,
      this.getPPCPluckCards,
      this.mealProtocolPdf,
      this.grrJourneyPdf})
      : super(key: key);

  @override
  State<GutResetReflection> createState() => _GutResetReflectionState();
}

class _GutResetReflectionState extends State<GutResetReflection> {
  @override
  Widget build(BuildContext context) {
    final isSmall = ScreenSizeHelper(context).isSmall;

    return Scaffold(
      backgroundColor: gBgColor,
      appBar: CommonAppBarWidget(
        showBack: true,
        onBackTap: () {
          NavigationHelper.pop(context);
        },
        showTitleText: true,
        title: "The Gut Reset Reflection",
      ),
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            buildTabs(isSmall),
            Expanded(
              child: getSelectedTabView(),
            ),
          ],
        ),
      ),
    );
  }

  int selectedTabIndex = 0;

  Widget getSelectedTabView() {
    switch (selectedTabIndex) {
      case 0:
        return ReportsPdfViewScreen(
          key: const ValueKey('grr_journey'),
          pdfUrl: widget.grrJourneyPdf ?? '',
          title: "GRR Journey",
          videoType: "grr_journey_pdf",
          isWeb: true,
        );

      case 1:
        return GrrProgramTab(getPPCPluckCards: widget.getPPCPluckCards);

      case 2:
        return ReportsPdfViewScreen(
          key: const ValueKey('meal_protocol'),
          pdfUrl: widget.mealProtocolPdf ?? '',
          title: "Meal Protocol",
          videoType: "meal_protocol_pdf",
          isWeb: true,
        );

      default:
        return const SizedBox();
    }
  }

  Widget buildTabs(bool isSmall) {
    final tabs = [
      "GRR Journey",
      "GRR Program",
      "Meal Protocol",
    ];

    return Container(
      height: isSmall ? 5.h : 7.h,
      padding: EdgeInsets.all(0.6.w),
      margin: EdgeInsets.only(
          top: 1.5.h, left: isSmall ? 3.w : 1.w, right: isSmall ? 3.w : 1.w),
      decoration: BoxDecoration(
        color: gGreyColor.withOpacity(0.1),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        children: List.generate(tabs.length, (index) {
          final isSelected = selectedTabIndex == index;

          return Expanded(
            child: GestureDetector(
              onTap: () {
                setState(() {
                  selectedTabIndex = index;
                });
              },
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 250),
                curve: Curves.easeInOut,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: isSelected ? gWhiteColor : Colors.transparent,
                  borderRadius: BorderRadius.circular(8),
                  boxShadow: isSelected
                      ? [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.08),
                            blurRadius: 8,
                            offset: const Offset(0, 3),
                          )
                        ]
                      : [],
                ),
                child: Text(
                  tabs[index],
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontFamily: isSelected ? kFontMedium : kFontBook,
                    color: isSelected ? gsecondaryColor : gHintTextColor,
                    fontSize: 11.dp,
                  ),
                ),
              ),
            ),
          );
        }),
      ),
    );
  }
}
