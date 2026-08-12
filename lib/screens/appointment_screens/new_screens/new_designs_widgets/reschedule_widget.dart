import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_sizer/flutter_sizer.dart';

import '../../../../model/consultation_model/appointment_booking/child_doctor_model.dart';
import '../../../../utils/responsive_helper.dart';
import '../../../../widgets/constants.dart';

class RescheduleWidget extends StatefulWidget {
  final String? prevBookingDate;
  final String? prevBookingTime;

  final String? doctorPic;
  final ChildDoctorModel? doctorDetails;
  final String? doctorName;

  const RescheduleWidget({
    Key? key,
    this.prevBookingDate,
    this.prevBookingTime,
    this.doctorPic,
    this.doctorDetails,
    this.doctorName,
  }) : super(key: key);

  @override
  State<RescheduleWidget> createState() => _RescheduleWidgetState();
}

class _RescheduleWidgetState extends State<RescheduleWidget> {
  @override
  Widget build(BuildContext context) {
    final responsive = ResponsiveHelper(context);

    final imageWidth = responsive.isDesktop
        ? 16.w
        : responsive.isTablet
            ? 24.w
            : 35.w;

    final cardWidth = responsive.isDesktop
        ? 28.w
        : responsive.isTablet
            ? 40.w
            : 55.w;

    return Padding(
      padding: EdgeInsets.symmetric(vertical: 2.h),
      child: Column(
        children: [
          Hero(
            tag: widget.doctorPic ?? "doctor",
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 500),
              curve: Curves.easeOutCubic,
              width: imageWidth,
              padding: EdgeInsets.only(top: 2.h, left: 2.w, right: 2.w),
              decoration: BoxDecoration(
                borderRadius: const BorderRadius.only(
                    topLeft: Radius.circular(24),
                    topRight: Radius.circular(24)),
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [gWhiteColor, gsecondaryColor.withOpacity(.40)],
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(.08),
                    blurRadius: 15,
                    offset: const Offset(0, 5),
                  ),
                ],
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(14),
                child: Image.network(
                  widget.doctorPic ?? "",
                  height: 22.h,
                  fit: BoxFit.contain,
                  errorBuilder: (_, __, ___) {
                    return Icon(
                      Icons.person,
                      size: 18.h,
                      color: gsecondaryColor,
                    );
                  },
                ),
              ),
            ).animate().fade().slideY(begin: -.1).scale(),
          ),
          AnimatedContainer(
            duration: const Duration(milliseconds: 600),
            curve: Curves.easeOutBack,
            width: cardWidth,
            padding: EdgeInsets.symmetric(horizontal: 3.w, vertical: 2.h),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(18),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(.08),
                  blurRadius: 18,
                  offset: const Offset(0, 6),
                ),
              ],
            ),
            child: Column(
              children: [
                Text(
                  widget.doctorName ?? "",
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontFamily: kFontBold,
                    color: gBlackColor,
                    fontSize: 15.dp,
                  ),
                ).animate().fade().slideX(),
                SizedBox(height: 1.h),
                Text(
                  widget.doctorDetails?.specialization?.name ?? "",
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontFamily: kFontMedium,
                    color: Colors.grey[700],
                    fontSize: 12.dp,
                  ),
                ).animate(delay: 150.ms).fade().slideX(),
              ],
            ),
          )
              .animate()
              .fade()
              .slideY(
                begin: .15,
              )
              .scale(),
        ],
      ),
    );
  }

  String getTime() {
    if (widget.prevBookingTime == null) {
      return "";
    }

    final split = widget.prevBookingTime!.split(":");

    return "${split[0]}:${split[1]}";
  }
}
