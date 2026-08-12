import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_sizer/flutter_sizer.dart';

class ModernAuthScreen extends StatefulWidget {
  const ModernAuthScreen({Key? key}) : super(key: key);

  @override
  State<ModernAuthScreen> createState() => _ModernAuthScreenState();
}

class _ModernAuthScreenState extends State<ModernAuthScreen> {
  final TextEditingController phoneController = TextEditingController();

  final List<TextEditingController> otpControllers = List.generate(
    4,
    (_) => TextEditingController(),
  );

  bool showOtp = false;

  @override
  Widget build(BuildContext context) {
    final isDesktop = MediaQuery.of(context).size.width > 800;

    return Scaffold(
      backgroundColor: const Color(0xfffaf7f7),
      body: Center(
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          child: Container(
            width: isDesktop ? 31.w : 90.w,
            padding: EdgeInsets.symmetric(
              horizontal: isDesktop ? 2.4.w : 6.w,
              vertical: 4.h,
            ),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(50),
              boxShadow: [
                BoxShadow(
                  color: Colors.red.withOpacity(0.05),
                  blurRadius: 35,
                  offset: const Offset(0, 10),
                ),
              ],
            ),
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 450),
              child: !showOtp
                  ? buildPhoneView(isDesktop)
                  : buildOtpView(isDesktop),
            ),
          ).animate().fadeIn(duration: 700.ms).scale(
                begin: const Offset(0.92, 0.92),
                end: const Offset(1, 1),
                duration: 700.ms,
                curve: Curves.easeOutBack,
              ),
        ),
      ),
    );
  }

  /// =========================
  /// PHONE VIEW
  /// =========================
  Widget buildPhoneView(bool isDesktop) {
    return Column(
      key: const ValueKey("phone"),
      children: [
        /// LOGO
        buildLogo().animate(onPlay: (c) => c.repeat(reverse: true)).moveY(
              begin: -5,
              end: 5,
              duration: 2000.ms,
            ),

        SizedBox(height: 4.h),

        /// TITLE
        RichText(
          text: TextSpan(
            children: [
              TextSpan(
                text: "Gut",
                style: TextStyle(
                  color: const Color(0xff0f172a),
                  fontWeight: FontWeight.w800,
                  fontSize: isDesktop ? 26.sp : 24.sp,
                ),
              ),
              TextSpan(
                text: "Wellness",
                style: TextStyle(
                  color: Colors.red,
                  fontWeight: FontWeight.w800,
                  fontSize: isDesktop ? 26.sp : 24.sp,
                ),
              ),
            ],
          ),
        ),

        SizedBox(height: 1.h),

        Text(
          "Your personal journey to gut vitality.",
          style: TextStyle(
            color: const Color(0xff94a3b8),
            fontWeight: FontWeight.w500,
            fontSize: isDesktop ? 11.sp : 10.sp,
          ),
        ),

        SizedBox(height: 5.h),

        /// PHONE FIELD
        Container(
          height: 62,
          decoration: BoxDecoration(
            color: const Color(0xfff8fafc),
            borderRadius: BorderRadius.circular(22),
            border: Border.all(
              color: const Color(0xffe2e8f0),
            ),
          ),
          child: Row(
            children: [
              SizedBox(width: 18),
              Icon(
                Icons.phone_outlined,
                color: Colors.blueGrey.shade200,
              ),
              SizedBox(width: 14),
              Expanded(
                child: TextField(
                  controller: phoneController,
                  keyboardType: TextInputType.phone,
                  style: TextStyle(
                    fontWeight: FontWeight.w700,
                    fontSize: 13.sp,
                  ),
                  decoration: const InputDecoration(
                    border: InputBorder.none,
                    hintText: "Enter Mobile Number",
                  ),
                ),
              ),
            ],
          ),
        )
            .animate(delay: 150.ms)
            .fadeIn(duration: 500.ms)
            .slideY(begin: 0.2, end: 0),

        SizedBox(height: 4.h),

        /// BUTTON
        GestureDetector(
          onTap: () {
            setState(() {
              showOtp = true;
            });
          },
          child: Container(
            width: double.infinity,
            height: 62,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(24),
              gradient: const LinearGradient(
                colors: [
                  Color(0xffff1200),
                  Color(0xffff1f00),
                ],
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.red.withOpacity(0.25),
                  blurRadius: 25,
                  offset: const Offset(0, 10),
                ),
              ],
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  "GET STARTED",
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 1.5,
                    fontSize: 12.sp,
                  ),
                ),
                SizedBox(width: 12),
                const Icon(
                  Icons.arrow_forward,
                  color: Colors.white,
                ),
              ],
            ),
          ),
        ).animate(delay: 250.ms).fadeIn(duration: 500.ms).scale(
              begin: const Offset(0.95, 0.95),
              end: const Offset(1, 1),
            ),
      ],
    );
  }

  /// =========================
  /// OTP VIEW
  /// =========================
  Widget buildOtpView(bool isDesktop) {
    return Column(
      key: const ValueKey("otp"),
      children: [
        buildLogo().animate(onPlay: (c) => c.repeat(reverse: true)).moveY(
              begin: -5,
              end: 5,
              duration: 2000.ms,
            ),

        SizedBox(height: 4.h),

        RichText(
          text: TextSpan(
            children: [
              TextSpan(
                text: "Gut",
                style: TextStyle(
                  color: const Color(0xff0f172a),
                  fontWeight: FontWeight.w800,
                  fontSize: isDesktop ? 26.sp : 24.sp,
                ),
              ),
              TextSpan(
                text: "Wellness",
                style: TextStyle(
                  color: Colors.red,
                  fontWeight: FontWeight.w800,
                  fontSize: isDesktop ? 26.sp : 24.sp,
                ),
              ),
            ],
          ),
        ),

        SizedBox(height: 1.h),

        Text(
          "We've sent a code to your mobile.",
          style: TextStyle(
            color: const Color(0xff94a3b8),
            fontWeight: FontWeight.w500,
            fontSize: isDesktop ? 11.sp : 10.sp,
          ),
        ),

        SizedBox(height: 5.h),

        /// OTP BOXES
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: List.generate(
            4,
            (index) {
              return Container(
                width: isDesktop ? 4.5.w : 17.w,
                height: isDesktop ? 10.h : 8.h,
                decoration: BoxDecoration(
                  color: const Color(0xfff8fafc),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: const Color(0xffe2e8f0),
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.02),
                      blurRadius: 10,
                    ),
                  ],
                ),
                child: Center(
                  child: TextField(
                    controller: otpControllers[index],
                    textAlign: TextAlign.center,
                    keyboardType: TextInputType.number,
                    maxLength: 1,
                    style: TextStyle(
                      fontWeight: FontWeight.w800,
                      fontSize: 18.sp,
                    ),
                    decoration: const InputDecoration(
                      counterText: "",
                      border: InputBorder.none,
                    ),
                  ),
                ),
              )
                  .animate(delay: (index * 120).ms)
                  .fadeIn(duration: 500.ms)
                  .slideY(begin: 0.2, end: 0);
            },
          ),
        ),

        SizedBox(height: 4.h),

        /// RESEND
        Container(
          padding: const EdgeInsets.symmetric(
            horizontal: 20,
            vertical: 12,
          ),
          decoration: BoxDecoration(
            color: const Color(0xfff8fafc),
            borderRadius: BorderRadius.circular(30),
            border: Border.all(
              color: const Color(0xffeef2f7),
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                height: 8,
                width: 8,
                decoration: const BoxDecoration(
                  color: Colors.redAccent,
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(width: 10),
              Text(
                "RESEND IN 0:00",
                style: TextStyle(
                  color: const Color(0xff94a3b8),
                  fontWeight: FontWeight.w700,
                  letterSpacing: 1,
                  fontSize: 9.sp,
                ),
              ),
            ],
          ),
        ),

        SizedBox(height: 4.h),

        /// VERIFY BUTTON
        Container(
          width: double.infinity,
          height: 64,
          decoration: BoxDecoration(
            color: Colors.black,
            borderRadius: BorderRadius.circular(24),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.2),
                blurRadius: 25,
                offset: const Offset(0, 10),
              ),
            ],
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                "VERIFY",
                style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 3,
                  fontSize: 12.sp,
                ),
              ),
              SizedBox(width: 12),
              const Icon(
                Icons.arrow_forward,
                color: Colors.white,
              ),
            ],
          ),
        ).animate(delay: 300.ms).fadeIn(duration: 500.ms).scale(
              begin: const Offset(0.95, 0.95),
              end: const Offset(1, 1),
            ),

        SizedBox(height: 3.h),

        /// BACK
        GestureDetector(
          onTap: () {
            setState(() {
              showOtp = false;
            });
          },
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.arrow_back,
                size: 14,
                color: Colors.blueGrey.shade300,
              ),
              const SizedBox(width: 10),
              Text(
                "BACK TO MOBILE ENTRY",
                style: TextStyle(
                  color: Colors.blueGrey.shade300,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 1,
                  fontSize: 9.sp,
                ),
              ),
            ],
          ),
        ).animate(delay: 400.ms).fadeIn(),
      ],
    );
  }

  /// =========================
  /// LOGO
  /// =========================
  Widget buildLogo() {
    return Container(
      height: 95,
      width: 95,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(30),
        gradient: const LinearGradient(
          colors: [
            Color(0xffff5b52),
            Color(0xffff2a1f),
          ],
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.red.withOpacity(0.25),
            blurRadius: 25,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: const Icon(
        Icons.local_fire_department,
        color: Colors.white,
        size: 42,
      ),
    );
  }
}
