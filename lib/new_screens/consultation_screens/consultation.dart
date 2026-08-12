import 'package:flutter/material.dart';
import 'package:flutter_sizer/flutter_sizer.dart';
import 'package:intl/intl.dart';

import '../../model/consultation_model/appointment_booking/child_doctor_model.dart';
import '../../screens/appointment_screens/new_screens/new_designs_widgets/reschedule_widget.dart';
import '../../screens/appointment_screens/new_screens/new_designs_widgets/slider_widget.dart';
import '../../screens/appointment_screens/new_screens/ppc_consultation_slots.dart';
import '../../utils/navigation_helper.dart';
import '../../utils/responsive_helper.dart';
import '../../widgets/app_bar_widgets/common_app_bar_widget.dart';
import '../../widgets/constants.dart';
import 'consultation_slots.dart';

class Consultation extends StatefulWidget {
  /// this is used when we r doing Reschedule consultation
  final bool isReschedule;

  /// need to pass prevBookingDate, prevBookingTime whenever we r doing reschedule
  final String? prevBookingDate;
  final String? prevBookingTime;

  /// doctor pic, doctor details, doctor name will be used to show those details in top of the screen
  final String? doctorPic;
  final ChildDoctorModel? doctorDetails;
  final String? doctorName;

  /// this is for post program
  /// when this all other parameters will null
  final bool isPostProgram;

  final String? nourishStartedDate;
  final String? nourishTotalDays;

  const Consultation({
    Key? key,
    this.isReschedule = false,
    this.prevBookingDate,
    this.prevBookingTime,
    this.doctorPic,
    this.doctorDetails,
    this.doctorName,
    this.isPostProgram = false,
    this.nourishStartedDate,
    this.nourishTotalDays,
  }) : super(key: key);

  @override
  State<Consultation> createState() => _ConsultationState();
}

class _ConsultationState extends State<Consultation>
    with TickerProviderStateMixin {
  late AnimationController pageController;

  late Animation<double> fadeAnimation;

  late Animation<Offset> slideAnimation;

  @override
  void initState() {
    super.initState();

    pageController = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 700));

    fadeAnimation =
        CurvedAnimation(parent: pageController, curve: Curves.easeOut);

    slideAnimation =
        Tween<Offset>(begin: const Offset(0, 0.08), end: Offset.zero).animate(
      CurvedAnimation(parent: pageController, curve: Curves.easeOutCubic),
    );
    pageController.forward();
  }

  @override
  void dispose() {
    pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final responsive = ResponsiveHelper(context);

    return PopScope(
      canPop: false,
      child: Scaffold(
        backgroundColor: gBgColor,
        appBar: CommonAppBarWidget(
          showBack: true,
          onBackTap: () {
            NavigationHelper.pop(context);
          },
          showLogo: true,
        ),
        body: FadeTransition(
          opacity: fadeAnimation,
          child: SlideTransition(
            position: slideAnimation,
            child: responsive.isDesktop
                ? buildWebView()
                : SingleChildScrollView(
                    child: Column(
                      children: [
                        if (widget.isReschedule) ...[
                          AnimatedContainer(
                            duration: const Duration(milliseconds: 500),
                            curve: Curves.easeOut,
                            child: RescheduleWidget(
                              prevBookingTime: widget.prevBookingTime,
                              prevBookingDate: widget.prevBookingDate,
                              doctorDetails: widget.doctorDetails,
                              doctorName: widget.doctorName,
                              doctorPic: widget.doctorPic,
                            ),
                          ),
                          SizedBox(height: 1.5.h),
                        ] else
                          const AnimatedScale(
                            duration: Duration(milliseconds: 450),
                            scale: 1,
                            child: SliderWidget(),
                          ),
                        Visibility(
                          visible: widget.isReschedule,
                          child: Center(
                            child: RichText(
                              textAlign: TextAlign.center,
                              text: TextSpan(
                                children: <TextSpan>[
                                  TextSpan(
                                    text:
                                        'Your Previous Appointment was Booked ',
                                    style: TextStyle(
                                      height: 1.5,
                                      fontSize: 15.dp,
                                      fontFamily: kFontBook,
                                      color: gBlackColor,
                                    ),
                                  ),
                                  TextSpan(
                                    text: (widget.prevBookingDate != null)
                                        ? '@ ${getTime()}  ${DateFormat('dd MMM yyyy').format(DateTime.parse((widget.prevBookingDate.toString()))).toString()}'
                                        : '',
                                    style: TextStyle(
                                      height: 1.5,
                                      fontSize: 13.dp,
                                      fontFamily: kFontMedium,
                                      color: gsecondaryColor,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                        widget.isPostProgram
                            ? PpcConsultationSlots(
                                isReschedule: widget.isReschedule,
                                nourishStartedDate: widget.nourishStartedDate,
                                nourishTotalDays: widget.nourishTotalDays,
                              )
                            : ConsultationSlots(
                                isReschedule: widget.isReschedule),
                      ],
                    ),
                  ),
          ),
        ),
      ),
    );
  }

  getTime() {
    print("isReschedule" + widget.isReschedule.toString());
    if (widget.prevBookingTime != null) {
      var split = widget.prevBookingTime?.split(':');
      print("split:$split");
      String hour = split![0];
      String minute = split[1];
      return '$hour:$minute';
    }
  }

  buildWebView() {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Expanded(flex: 3, child: SliderWidget(isWeb: true)),
        Container(width: 1, color: Colors.grey.withOpacity(0.2)),
        Expanded(
          flex: 4,
          child: SingleChildScrollView(
            child: Column(
              children: [
                SizedBox(height: 1.5.h),
                widget.isReschedule
                    ? RescheduleWidget(
                        prevBookingTime: widget.prevBookingTime,
                        prevBookingDate: widget.prevBookingDate,
                        doctorDetails: widget.doctorDetails,
                        doctorName: widget.doctorName,
                        doctorPic: widget.doctorPic,
                      )
                    : const SizedBox(),
                Visibility(
                  visible: widget.isReschedule,
                  child: Center(
                    child: RichText(
                      textAlign: TextAlign.center,
                      text: TextSpan(
                        children: <TextSpan>[
                          TextSpan(
                            text: 'Your Previous Appointment was Booked ',
                            style: TextStyle(
                              height: 1.5,
                              fontSize: 15.dp,
                              fontFamily: kFontBook,
                              color: gBlackColor,
                            ),
                          ),
                          TextSpan(
                            text: (widget.prevBookingDate != null)
                                ? '@ ${getTime()}  ${DateFormat('dd MMM yyyy').format(DateTime.parse((widget.prevBookingDate.toString()))).toString()}'
                                : '',
                            style: TextStyle(
                              height: 1.5,
                              fontSize: 13.dp,
                              fontFamily: kFontMedium,
                              color: gsecondaryColor,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                widget.isPostProgram
                    ? PpcConsultationSlots(
                        isReschedule: widget.isReschedule,
                        nourishStartedDate: widget.nourishStartedDate,
                        nourishTotalDays: widget.nourishTotalDays,
                      )
                    : ConsultationSlots(isReschedule: widget.isReschedule),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
