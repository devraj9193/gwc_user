import 'package:flutter/material.dart';
import 'package:flutter_sizer/flutter_sizer.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../../../controllers/providers/profile_provider.dart';
import '../../../model/profile_model/program_history_model/repeat_program_model.dart';
import '../../../utils/responsive_helper.dart';
import '../../../widgets/constants.dart';
import 'tabs/patient_eval.dart';
import 'tabs/patient_reports.dart';
import 'tabs/patient_meal_protocol.dart';

class ProgramDetails extends StatefulWidget {
  final RepeatPatient? repeatPatient;

  const ProgramDetails({Key? key, this.repeatPatient}) : super(key: key);

  @override
  State<ProgramDetails> createState() => _ProgramDetailsState();
}

class _ProgramDetailsState extends State<ProgramDetails>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  int selectedTab = 0;

  final List<_ProgramTab> _tabs = const [
    _ProgramTab(
      title: "Evaluation",
      icon: Icons.fact_check_outlined,
      type: PatientDataType.evaluation,
    ),
    _ProgramTab(
      title: "Reports",
      icon: Icons.description_outlined,
      type: PatientDataType.medicalReport,
    ),
    _ProgramTab(
      title: "Meal Protocol",
      icon: Icons.restaurant_menu_rounded,
      type: PatientDataType.mealProtocol,
    ),
  ];

  @override
  void initState() {
    super.initState();

    _tabController = TabController(length: 3, vsync: this);

    _tabController.addListener(() {
      if (_tabController.indexIsChanging) return;

      setState(() {
        selectedTab = _tabController.index;
      });
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final responsive = ScreenSizeHelper(context);

    return Scaffold(
      backgroundColor: gTapColor,
      body: Consumer<ProfileProvider>(
        builder: (context, provider, _) {
          return Padding(
            padding: EdgeInsets.symmetric(
              horizontal:
                  responsive.isMobile || responsive.isTablet ? 3.w : 1.5.w,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (!responsive.isMobile && !responsive.isTablet)
                  SizedBox(height: 2.h),
                _buildBackButton(),
                SizedBox(height: .5.h),
                _buildHeader(),
                SizedBox(height: 1.5.h),
                _buildTabs(),
                SizedBox(height: 1.5.h),
                Expanded(
                  child: AnimatedSwitcher(
                    duration: const Duration(milliseconds: 400),
                    switchInCurve: Curves.easeOutCubic,
                    switchOutCurve: Curves.easeInCubic,
                    transitionBuilder: (
                      Widget child,
                      Animation<double> animation,
                    ) {
                      return FadeTransition(
                        opacity: animation,
                        child: SlideTransition(
                          position: Tween<Offset>(
                            begin: const Offset(.04, 0),
                            end: Offset.zero,
                          ).animate(
                            CurvedAnimation(
                              parent: animation,
                              curve: Curves.easeOutCubic,
                            ),
                          ),
                          child: child,
                        ),
                      );
                    },
                    child: _buildTabContent(provider, selectedTab),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildBackButton() {
    return InkWell(
      borderRadius: BorderRadius.circular(6),
      onTap: () => Navigator.pop(context),
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: 3,
          vertical: 5,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.arrow_back_ios_new_rounded,
              size: 10,
              color: Color(0xFF2878D7),
            ),
            const SizedBox(width: 4),
            Text(
              "Back to History",
              style: TextStyle(
                fontFamily: fontMedium,
                fontSize: 7.5.dp,
                color: const Color(0xFF2878D7),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader() {
    final formattedDate = _formatDate(widget.repeatPatient?.signupDate);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          "Program Details",
          style: TextStyle(
            fontFamily: kFontBold,
            fontSize: 18.dp,
            color: const Color(0xFF101828),
          ),
        ),
        const SizedBox(height: 4),
        Row(
          children: [
            Text(
              formattedDate,
              style: TextStyle(
                fontFamily: fontMedium,
                fontSize: 8.dp,
                color: const Color(0xFF667085),
              ),
            ),
            Container(
              width: 3,
              height: 3,
              margin: const EdgeInsets.symmetric(
                horizontal: 7,
              ),
              decoration: const BoxDecoration(
                color: Color(0xFF98A2B3),
                shape: BoxShape.circle,
              ),
            ),
            Text(
              "Patient ID: ${widget.repeatPatient?.repeatPatientId ?? "--"}",
              style: TextStyle(
                fontFamily: fontMedium,
                fontSize: 8.dp,
                color: const Color(0xFF667085),
              ),
            ),
          ],
        ),
      ],
    );
  }

  String _formatDate(String? value) {
    if (value == null || value.trim().isEmpty) {
      return "--";
    }

    try {
      final date = DateTime.parse(value);

      return DateFormat(
        "dd MMM yyyy",
      ).format(date);
    } catch (_) {
      return value;
    }
  }

  Widget _buildTabs() {
    return Container(
      height: 44,
      decoration: const BoxDecoration(
        border: Border(
          bottom: BorderSide(
            color: Color(0xFFE4E7EC),
          ),
        ),
      ),
      child: Row(
        children: List.generate(
          _tabs.length,
          (index) {
            final tab = _tabs[index];
            final selected = selectedTab == index;

            return Padding(
              padding: const EdgeInsets.only(right: 8),
              child: InkWell(
                borderRadius: BorderRadius.circular(8),
                onTap: () {
                  _tabController.animateTo(
                    index,
                    duration: const Duration(
                      milliseconds: 300,
                    ),
                    curve: Curves.easeOutCubic,
                  );
                },
                child: AnimatedContainer(
                  duration: const Duration(
                    milliseconds: 300,
                  ),
                  curve: Curves.easeOutCubic,
                  padding:
                      const EdgeInsets.symmetric(horizontal: 13, vertical: 5),
                  decoration: BoxDecoration(
                    color:
                        selected ? const Color(0xFFEAF2FF) : Colors.transparent,
                    borderRadius: const BorderRadius.only(
                      topLeft: Radius.circular(8),
                      topRight: Radius.circular(8),
                    ),
                    border: Border(
                      bottom: BorderSide(
                        color: selected
                            ? const Color(0xFF1769D2)
                            : Colors.transparent,
                        width: 2,
                      ),
                    ),
                  ),
                  child: Row(
                    children: [
                      AnimatedScale(
                        duration: const Duration(
                          milliseconds: 250,
                        ),
                        scale: selected ? 1.05 : .9,
                        child: Icon(
                          tab.icon,
                          size: 13,
                          color: selected
                              ? const Color(0xFF1769D2)
                              : const Color(0xFF667085),
                        ),
                      ),
                      const SizedBox(width: 6),
                      Text(
                        tab.title,
                        style: TextStyle(
                          fontFamily: selected ? kFontBold : fontMedium,
                          fontSize: 8.dp,
                          color: selected
                              ? const Color(0xFF1769D2)
                              : const Color(0xFF667085),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildTabContent(ProfileProvider provider, int index) {
    switch (index) {
      case 0:
        return const PatientEvalTab();

      case 1:
        return const PatientReportsTab();

      case 2:
        return const PatientMealProtocolTab();

      default:
        return const SizedBox.shrink();
    }
  }
}

class _ProgramTab {
  final String title;
  final IconData icon;
  final PatientDataType type;

  const _ProgramTab({
    required this.title,
    required this.icon,
    required this.type,
  });
}
