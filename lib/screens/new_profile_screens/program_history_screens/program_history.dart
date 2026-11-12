import 'package:flutter/material.dart';
import 'package:flutter_sizer/flutter_sizer.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';

import '../../../controllers/providers/profile_provider.dart';
import '../../../model/profile_model/program_history_model/repeat_program_model.dart';
import '../../../utils/navigation_helper.dart';
import '../../../utils/responsive_helper.dart';
import '../../../widgets/app_bar_widgets/common_app_bar_widget.dart';
import '../../../widgets/constants.dart';
import '../../../widgets/loading_indicator.dart';
import 'program_details.dart';

class ProgramHistory extends StatefulWidget {
  const ProgramHistory({Key? key}) : super(key: key);

  @override
  State<ProgramHistory> createState() => _ProgramHistoryState();
}

class _ProgramHistoryState extends State<ProgramHistory>
    with SingleTickerProviderStateMixin {
  late AnimationController _animationController;

  String selectedFilter = "All";

  @override
  void initState() {
    super.initState();

    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    );

    WidgetsBinding.instance.addPostFrameCallback((_) {
      final provider = context.read<ProfileProvider>();
      provider.fetchRepeatPatient(context);

      _animationController.forward();
    });
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final responsive = ScreenSizeHelper(context);
    final provider = context.watch<ProfileProvider>();

    final isMobile = responsive.isMobile;
    final isTablet = responsive.isTablet;

    return isMobile || isTablet
        ? Scaffold(
            backgroundColor: const Color(0xFFF7F8FC),
            appBar: CommonAppBarWidget(
              showLogo: true,
              onBackTap: () => Navigator.pop(context),
            ),
            body: mainView(responsive, provider),
          )
        : mainView(responsive, provider);
  }

  Widget _emptyHistory() {
    return Center(
      child: Container(
        width: 420,
        padding: const EdgeInsets.symmetric(
          horizontal: 35,
          vertical: 45,
        ),
        decoration: BoxDecoration(
          color: gWhiteColor,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: gHintTextColor.withAlpha(45),
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(.03),
              blurRadius: 15,
              offset: const Offset(0, 5),
            ),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 70,
              height: 70,
              decoration: BoxDecoration(
                color: const Color(0xFFF0F2FF),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.history_rounded,
                size: 34,
                color: Color(0xFF5B5FEF),
              ),
            ),
            const SizedBox(height: 20),
            Text(
              "No Program History",
              textAlign: TextAlign.center,
              style: TextStyle(
                fontFamily: kFontBold,
                fontSize: 14.dp,
                color: gBlackColor,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              "There are no previous programs available to display.",
              textAlign: TextAlign.center,
              style: TextStyle(
                fontFamily: fontMedium,
                fontSize: 9.dp,
                color: gHintTextColor,
                height: 1.5,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget mainView(
    ScreenSizeHelper responsive,
    ProfileProvider provider,
  ) {
    final List<RepeatPatient> allList = provider.repeatPatient ?? [];

    return Padding(
      padding: EdgeInsets.symmetric(
        horizontal: responsive.isMobile || responsive.isTablet ? 3.w : 1.5.w,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (!responsive.isMobile && !responsive.isTablet)
            SizedBox(height: 3.h),
          Text(
            "Program History",
            style: TextStyle(
              fontFamily: kFontBold,
              color: gBlackColor,
              fontSize: 16.dp,
            ),
          ),
          SizedBox(height: .5.h),
          Text(
            "Review your past protocol executions and outcomes.",
            style: TextStyle(
              fontFamily: fontMedium,
              color: gHintTextColor,
              fontSize: 9.dp,
            ),
          ),
          SizedBox(height: 2.h),
          if (provider.isLoading(ProfileLoading.repeatPatient))
            const Expanded(
              child: Center(
                child: LoadingIndicator(),
              ),
            )
          else if (allList.isEmpty)
            Expanded(
              child: _emptyHistory(),
            )
          else
            Expanded(child: buildHistoryList(responsive, allList)),
        ],
      ),
    );
  }

  Widget buildHistoryList(
      ScreenSizeHelper responsive, List<RepeatPatient> list) {
    return Column(
      children: [
        Expanded(
          child: ListView.separated(
            padding: EdgeInsets.only(
              top: .5.h,
              bottom: 1.h,
            ),
            itemCount: list.length,
            separatorBuilder: (_, __) => SizedBox(height: 1.2.h),
            itemBuilder: (context, index) {
              final item = list[index];

              return _programHistoryCard(
                context,
                item,
                responsive,
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _programHistoryCard(
    BuildContext context,
    RepeatPatient item,
    ScreenSizeHelper responsive,
  ) {
    final date = _parseDate(item.signupDate);

    final formattedDate =
        date != null ? DateFormat('dd MMM yyyy').format(date) : "--";

    final formattedTime =
        date != null ? DateFormat('hh:mm a').format(date) : "--";

    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;

        // Responsive breakpoints
        final isMobile = width < 600;
        final isTablet = width >= 600 && width < 1000;

        return TweenAnimationBuilder<double>(
          tween: Tween(begin: 0, end: 1),
          duration: const Duration(milliseconds: 350),
          curve: Curves.easeOutCubic,
          builder: (context, value, child) {
            return Opacity(
              opacity: value,
              child: Transform.translate(
                offset: Offset(0, 12 * (1 - value)),
                child: child,
              ),
            );
          },
          child: Container(
            width: double.infinity,
            padding: EdgeInsets.all(
              isMobile
                  ? 14
                  : isTablet
                      ? 16
                      : 18,
            ),
            decoration: BoxDecoration(
              color: gWhiteColor,
              borderRadius: BorderRadius.circular(
                isMobile ? 12 : 14,
              ),
              border: Border.all(
                color: const Color(0xFFE4E8F0),
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(.025),
                  blurRadius: 12,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: isMobile
                ? _mobileHistoryCard(
                    context,
                    item,
                    formattedDate,
                    formattedTime,
                  )
                : _desktopHistoryCard(
                    context,
                    item,
                    formattedDate,
                    formattedTime,
                    isTablet,
                  ),
          ),
        );
      },
    );
  }

  Widget _mobileHistoryCard(
    BuildContext context,
    RepeatPatient item,
    String formattedDate,
    String formattedTime,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // TOP ROW
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: _dateSection(
                formattedDate,
                formattedTime,
              ),
            ),
            const SizedBox(width: 8),
            _viewDetailsButton(context, item),
          ],
        ),

        const SizedBox(height: 14),

        Divider(
          height: 1,
          thickness: .8,
          color: const Color(0xFFE9ECF2),
        ),

        const SizedBox(height: 14),

        // PROGRAM
        _programSection(item),

        const SizedBox(height: 14),

        // DOCTOR + SUCCESS
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: _doctorSection(item),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _successSection(item),
            ),
          ],
        ),
      ],
    );
  }

  Widget _desktopHistoryCard(
    BuildContext context,
    RepeatPatient item,
    String formattedDate,
    String formattedTime,
    bool isTablet,
  ) {
    if (isTablet) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: _dateSection(
                  formattedDate,
                  formattedTime,
                ),
              ),
              _viewDetailsButton(context, item),
            ],
          ),
          const SizedBox(height: 16),
          Divider(
            height: 1,
            color: const Color(0xFFE9ECF2),
          ),
          const SizedBox(height: 16),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: _programSection(item),
              ),
              const SizedBox(width: 20),
              Expanded(
                child: _doctorSection(item),
              ),
              const SizedBox(width: 20),
              Expanded(
                child: _successSection(item),
              ),
            ],
          ),
        ],
      );
    }

    // DESKTOP
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        SizedBox(
          width: 145,
          child: _dateSection(
            formattedDate,
            formattedTime,
          ),
        ),
        const SizedBox(width: 20),
        _verticalDivider(),
        const SizedBox(width: 20),
        Expanded(
          flex: 2,
          child: _programSection(item),
        ),
        const SizedBox(width: 25),
        Expanded(
          flex: 2,
          child: _doctorSection(item),
        ),
        const SizedBox(width: 25),
        Expanded(
          flex: 2,
          child: _successSection(item),
        ),
        const SizedBox(width: 25),
        _viewDetailsButton(context, item),
      ],
    );
  }

  Widget _dateSection(String date, String time) {
    return Row(
      children: [
        Container(
          width: 38,
          height: 38,
          decoration: BoxDecoration(
            color: const Color(0xFFF0F4FF),
            borderRadius: BorderRadius.circular(9),
          ),
          child: const Icon(
            Icons.calendar_month_outlined,
            size: 18,
            color: Color(0xFF3478D4),
          ),
        ),
        const SizedBox(width: 9),
        Flexible(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                date,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontFamily: kFontBold,
                  fontSize: 8.5.dp,
                  color: gBlackColor,
                ),
              ),
              const SizedBox(height: 3),
              Text(
                time,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontFamily: fontMedium,
                  fontSize: 7.dp,
                  color: gHintTextColor,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _programSection(RepeatPatient item) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _smallLabel("PROGRAM"),
        const SizedBox(height: 5),
        Text(
          "Program #${item.repeatPatientId ?? '--'}",
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            fontFamily: kFontBold,
            fontSize: 8.5.dp,
            color: const Color(0xFF1D2939),
          ),
        ),
        const SizedBox(height: 4),
        Text(
          "Protocol execution",
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            fontFamily: fontMedium,
            fontSize: 7.dp,
            color: gHintTextColor,
          ),
        ),
      ],
    );
  }

  Widget _doctorSection(RepeatPatient item) {
    final doctor = item.getDoctor;

    if (doctor == null || doctor.name?.trim().isEmpty != false) {
      return _emptyInfo(
        "DOCTOR",
        "Not assigned",
        Icons.person_outline_rounded,
      );
    }

    final name = doctor.name!.trim();

    return Row(
      children: [
        Container(
          width: 34,
          height: 34,
          decoration: const BoxDecoration(
            color: Color(0xFFEAF1FF),
            shape: BoxShape.circle,
          ),
          child: Center(
            child: Text(
              _getInitials(name),
              style: TextStyle(
                fontFamily: kFontBold,
                fontSize: 7.dp,
                color: const Color(0xFF3478D4),
              ),
            ),
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _smallLabel("DOCTOR"),
              const SizedBox(height: 4),
              Text(
                "Dr. $name",
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontFamily: kFontMedium,
                  fontSize: 8.dp,
                  color: gBlackColor,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _successSection(RepeatPatient item) {
    final success = item.getSuccess;

    if (success == null || success.name?.trim().isEmpty != false) {
      return _emptyInfo(
        "SUCCESS",
        "No outcome",
        Icons.info_outline_rounded,
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _smallLabel("SUCCESS"),
        const SizedBox(height: 5),
        Container(
          constraints: const BoxConstraints(
            maxWidth: 180,
          ),
          padding: const EdgeInsets.symmetric(
            horizontal: 8,
            vertical: 5,
          ),
          decoration: BoxDecoration(
            color: const Color(0xFFE8F7EF),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: const Color(0xFFC8EBD8),
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 6,
                height: 6,
                decoration: const BoxDecoration(
                  color: Color(0xFF22A06B),
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(width: 6),
              Flexible(
                child: Text(
                  success.name!,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontFamily: kFontMedium,
                    fontSize: 7.dp,
                    color: const Color(0xFF16845B),
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _viewDetailsButton(BuildContext context, RepeatPatient item) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(7),
        onTap: () {
          NavigationHelper.push(
            context,
            ProgramDetails(
              repeatPatient: item,
            ),
          );
        },
        child: Container(
          padding: const EdgeInsets.symmetric(
            horizontal: 10,
            vertical: 8,
          ),
          decoration: BoxDecoration(
            color: const Color(0xFFF2F6FF),
            borderRadius: BorderRadius.circular(7),
            border: Border.all(
              color: const Color(0xFFD9E5FA),
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                "View",
                style: TextStyle(
                  fontFamily: kFontMedium,
                  fontSize: 7.dp,
                  color: const Color(0xFF2878D7),
                ),
              ),
              const SizedBox(width: 4),
              const Icon(
                Icons.arrow_forward_rounded,
                size: 13,
                color: Color(0xFF2878D7),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _smallLabel(String text) {
    return Text(
      text,
      style: TextStyle(
        fontFamily: kFontBold,
        fontSize: 6.dp,
        letterSpacing: .5,
        color: const Color(0xFF98A2B3),
      ),
    );
  }

  Widget _emptyInfo(
    String label,
    String value,
    IconData icon,
  ) {
    return Row(
      children: [
        Container(
          width: 32,
          height: 32,
          decoration: BoxDecoration(
            color: const Color(0xFFF5F6F8),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(
            icon,
            size: 16,
            color: const Color(0xFF98A2B3),
          ),
        ),
        const SizedBox(width: 8),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _smallLabel(label),
            const SizedBox(height: 4),
            Text(
              value,
              style: TextStyle(
                fontFamily: fontMedium,
                fontSize: 7.dp,
                color: gHintTextColor,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _verticalDivider() {
    return Container(
      width: 1,
      height: 42,
      color: const Color(0xFFE9ECF2),
    );
  }

  DateTime? _parseDate(String? value) {
    if (value == null || value.trim().isEmpty) {
      return null;
    }

    try {
      return DateTime.parse(value);
    } catch (_) {
      return null;
    }
  }

  String _getInitials(String? name) {
    if (name == null || name.trim().isEmpty) {
      return "--";
    }

    final parts =
        name.trim().split(RegExp(r'\s+')).where((e) => e.isNotEmpty).toList();

    if (parts.isEmpty) {
      return "--";
    }

    if (parts.length == 1) {
      final word = parts.first;

      return word
          .substring(
            0,
            word.length >= 2 ? 2 : 1,
          )
          .toUpperCase();
    }

    return "${parts.first[0]}${parts.last[0]}".toUpperCase();
  }
}
