import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../../providers/auth_provider.dart';
import '../../utils/opacity_to_alpha.dart';
import '../../utils/responsive_helper.dart';
import '../../widgets/button_widgets/button_widget.dart';
import '../../widgets/constants.dart';
import '../../widgets/text_field_widgets/custom_date_text_field.dart';
import '../../widgets/text_field_widgets/text_field_title.dart';

class AuthScreen extends StatefulWidget {
  const AuthScreen({Key? key, }) : super(key: key);

  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen>
    with SingleTickerProviderStateMixin {
  final formKey = GlobalKey<FormState>();
  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;
  late Animation<Offset> _slideAnimation;

  @override
  void initState() {
    super.initState();

    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 750),
    );

    _fadeAnimation = CurvedAnimation(
      parent: _animationController,
      curve: Curves.easeOut,
    );

    _slideAnimation =
        Tween<Offset>(begin: const Offset(0, 0.08), end: Offset.zero).animate(
          CurvedAnimation(
            parent: _animationController,
            curve: Curves.easeOutCubic,
          ),
        );

    _animationController.forward();
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final responsive = ScreenSizeHelper(context);
    final isDesktop = responsive.isDesktop;

    return PopScope(
      canPop: false,
      child: Scaffold(
        backgroundColor: gBgColor,
        body: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: EdgeInsets.symmetric(
                horizontal: isDesktop ? 24 : 20,
                vertical: 24,
              ),
              child: FadeTransition(
                opacity: _fadeAnimation,
                child: SlideTransition(
                  position: _slideAnimation,
                  child: ConstrainedBox(
                    constraints: BoxConstraints(
                      maxWidth: isDesktop ? 470 : 480,
                    ),
                    child: Container(
                      padding: EdgeInsets.symmetric(
                        horizontal: isDesktop ? 34 : 24,
                        vertical: isDesktop ? 38 : 30,
                      ),
                      decoration: BoxDecoration(
                        color: gWhiteColor,
                        borderRadius: BorderRadius.circular(24),
                        boxShadow: [
                          BoxShadow(
                            color: gBlackColor.withAlpha(
                              AlphaHelper.fromOpacity(0.07),
                            ),
                            blurRadius: 35,
                            offset: const Offset(0, 15),
                          ),
                        ],
                        border: Border.all(
                          color: kLineColor.withAlpha(
                            AlphaHelper.fromOpacity(0.35),
                          ),
                        ),
                      ),
                      child: _buildForm(),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildForm() {
    final authProvider = Provider.of<AuthProvider>(context);

    return Form(
      key: formKey,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Center(
            child: Image.asset(
              "assets/images/Gut welness logo.png",
              height: 105,
              fit: BoxFit.contain,
            ),
          ),

          const SizedBox(height: 30),

          Text(
            'Welcome back!',
            style: TextStyle(
              fontFamily: fontBold,
              fontSize: 25,
              color: gBlackColor,
              fontWeight: FontWeight.w700,
            ),
          ),

          const SizedBox(height: 7),

          Text(
            'Sign in to continue your wellness journey.',
            style: TextStyle(fontSize: 13, color: gHintTextColor, height: 1.5),
          ),

          const SizedBox(height: 30),

          Row(
            children: [
              Text(
                'Existing User',
                style: TextStyle(
                  fontFamily: fontBold,
                  fontSize: 14,
                  color: gBlackColor,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Container(
                  height: 1,
                  color: kLineColor.withAlpha(AlphaHelper.fromOpacity(0.65)),
                ),
              ),
            ],
          ),

          const SizedBox(height: 22),

          LabelWidget(
            text: "Mobile / Email",
            isRequired: true,
            child: CustomTextField(
              controller: authProvider.phoneController,
              hintText: "Enter your phone number or email",
              borderType: TextFieldBorderType.full,
              fillColor: gBgColor,
              keyboardType: TextInputType.emailAddress,
              textInputAction: TextInputAction.done,
              prefixIcon: Icons.person_outline_rounded,
              onFieldSubmitted: (_) => _getOtp(authProvider),
              suffixWidget: authProvider.phoneController.text.isNotEmpty
                  ? InkWell(
                onTap: () {
                  authProvider.phoneController.clear();
                  setState(() {});
                },
                child: const Icon(
                  Icons.close_rounded,
                  color: gHintTextColor,
                  size: 19,
                ),
              )
                  : const SizedBox(),
              validator: (value) {
                final input = value?.trim() ?? '';

                if (input.isEmpty) {
                  return 'Please enter your phone number or email';
                }

                if (!authProvider.isPhone(input) &&
                    !authProvider.isEmail(input)) {
                  return 'Please enter a valid phone number or email';
                }

                return null;
              },
            ),
          ),

          const SizedBox(height: 28),

          Center(
            child: ButtonWidget(
              text: 'GET OTP',
              isLoading: authProvider.isLoading(LoadingType.getOtp),
              onPressed: authProvider.isLoading(LoadingType.getOtp)
                  ? () {}
                  : () async {
                _getOtp(authProvider);
              },
            ),
          ),

          const SizedBox(height: 20),

          Center(
            child: Text(
              'Secure login • Your information is protected',
              textAlign: TextAlign.center,
              style: TextStyle(color: gHintTextColor, fontSize: 11),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _getOtp(AuthProvider authProvider) async {
    if (!(formKey.currentState?.validate() ?? false)) return;

    FocusScope.of(context).unfocus();

    final success = await authProvider.getOtp(context);

    if (!mounted || !success) return;

    await showGeneralDialog(
      context: context,
      barrierDismissible: true,
      barrierLabel: 'OTP Verification',
      barrierColor: Colors.black.withAlpha(145),
      transitionDuration: const Duration(milliseconds: 420),
      pageBuilder: (context, animation, secondaryAnimation) {
        return const OtpBottomSheet();
      },
      transitionBuilder:
          (context, animation, secondaryAnimation, child) {
        final curved = CurvedAnimation(
          parent: animation,
          curve: Curves.easeOutCubic,
          reverseCurve: Curves.easeInCubic,
        );

        return FadeTransition(
          opacity: curved,
          child: SlideTransition(
            position: Tween<Offset>(
              begin: const Offset(0, 0.06),
              end: Offset.zero,
            ).animate(curved),
            child: ScaleTransition(
              scale: Tween<double>(
                begin: 0.94,
                end: 1,
              ).animate(curved),
              child: child,
            ),
          ),
        );
      },
    );
  }
}

class OtpBottomSheet extends StatelessWidget {
  const OtpBottomSheet({Key? key, }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final screen = MediaQuery.of(context).size;
    final isMobile = screen.width < 600;

    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: EdgeInsets.symmetric(
        horizontal: isMobile ? 18 : 24,
        vertical: 24,
      ),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 430),
          child: Container(
            padding: EdgeInsets.all(isMobile ? 22 : 30),
            decoration: BoxDecoration(
              color: gWhiteColor,
              borderRadius: BorderRadius.circular(25),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withAlpha(25),
                  blurRadius: 35,
                  offset: const Offset(0, 15),
                ),
              ],
            ),
            child: Consumer<AuthProvider>(
              builder: (context, authProvider, _) {
                final isResendDisabled =
                    authProvider.resendTimer != 0 ||
                        !authProvider.enableResendOtp;

                return SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      // Close button
                      // Align(
                      //   alignment: Alignment.topRight,
                      //   child: InkWell(
                      //     borderRadius: BorderRadius.circular(30),
                      //     onTap: () => Navigator.pop(context),
                      //     child: Container(
                      //       padding: const EdgeInsets.all(7),
                      //       decoration: BoxDecoration(
                      //         color: gBgColor,
                      //         shape: BoxShape.circle,
                      //       ),
                      //       child: const Icon(
                      //         Icons.close_rounded,
                      //         size: 19,
                      //         color: gHintTextColor,
                      //       ),
                      //     ),
                      //   ),
                      // ),

                      // Icon
                      TweenAnimationBuilder<double>(
                        tween: Tween(begin: 0.75, end: 1),
                        duration: const Duration(milliseconds: 650),
                        curve: Curves.elasticOut,
                        builder: (context, value, child) {
                          return Transform.scale(scale: value, child: child);
                        },
                        child: Container(
                          height: 68,
                          width: 68,
                          decoration: BoxDecoration(
                            color: kBottomSheetHeadYellow,
                            shape: BoxShape.circle,
                            boxShadow: [
                              BoxShadow(
                                color: kBottomSheetHeadYellow.withAlpha(65),
                                blurRadius: 20,
                                spreadRadius: 2,
                              ),
                            ],
                          ),
                          child: Center(
                            child: Image.asset(
                              bsHeadBellIcon,
                              height: 36,
                              width: 36,
                            ),
                          ),
                        ),
                      ),

                      const SizedBox(height: 20),

                      Text(
                        'Verify your account',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontFamily: fontBold,
                          fontSize: 23,
                          fontWeight: FontWeight.w700,
                          color: gBlackColor,
                        ),
                      ),

                      const SizedBox(height: 9),

                      Text(
                        'We have sent a 6-digit verification code.\nPlease enter it below to continue.',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 12,
                          height: 1.6,
                          color: gHintTextColor,
                        ),
                      ),

                      const SizedBox(height: 27),

                      // OTP
                      NativeOtpInput(
                        controller: authProvider.otpController,
                        length: 6,
                      ),

                      const SizedBox(height: 24),

                      // Resend section
                      Wrap(
                        alignment: WrapAlignment.center,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          Text(
                            "Didn't receive the code? ",
                            style: TextStyle(
                              fontSize: 12,
                              color: gHintTextColor,
                            ),
                          ),
                          GestureDetector(
                            onTap: isResendDisabled
                                ? null
                                : () {
                              authProvider.getOtp(
                                context,
                                isFromResend: true,
                              );
                            },
                            child: AnimatedDefaultTextStyle(
                              duration: const Duration(milliseconds: 200),
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                                color: isResendDisabled
                                    ? gHintTextColor
                                    : gsecondaryColor,
                              ),
                              child: const Text('Resend OTP'),
                            ),
                          ),
                        ],
                      ),

                      if (authProvider.resendTimer > 0) ...[
                        const SizedBox(height: 10),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.timer_outlined,
                              size: 15,
                              color: gHintTextColor,
                            ),
                            const SizedBox(width: 5),
                            Text(
                              'Try again in ${authProvider.resendTimer}s',
                              style: TextStyle(
                                fontSize: 11,
                                color: gHintTextColor,
                              ),
                            ),
                          ],
                        ),
                      ],

                      const SizedBox(height: 26),

                      // Login button
                      SizedBox(
                        width: double.infinity,
                        child: ButtonWidget(
                          text: 'VERIFY & LOGIN',
                          radius: 12,
                          isLoading: authProvider.isLoading(
                            LoadingType.login,
                          ),
                          onPressed:
                          authProvider.isLoading(LoadingType.login)
                              ? () {}
                              : () async {
                            FocusScope.of(context).unfocus();
                            await authProvider.login(context);
                          },
                        ),
                      ),

                      const SizedBox(height: 12),

                      Text(
                        'Secure verification',
                        style: TextStyle(
                          fontSize: 10,
                          color: gHintTextColor,
                          letterSpacing: 0.3,
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}

class NativeOtpInput extends StatefulWidget {
  final TextEditingController controller;
  final int length;

  const NativeOtpInput({Key? key, required this.controller, this.length = 6}) : super(key: key);

  @override
  State<NativeOtpInput> createState() => _NativeOtpInputState();
}

class _NativeOtpInputState extends State<NativeOtpInput> {
  late List<FocusNode> _focusNodes;
  late List<TextEditingController> _controllers;

  bool _isUpdating = false;

  @override
  void initState() {
    super.initState();

    _focusNodes = List.generate(widget.length, (_) => FocusNode());
    _controllers = List.generate(widget.length, (_) => TextEditingController());

    for (final node in _focusNodes) {
      node.addListener(_onFocusChanged);
    }

    widget.controller.addListener(_syncFromMainController);
    _syncFromMainController();
  }

  void _onFocusChanged() {
    if (mounted) setState(() {});
  }

  void _syncFromMainController() {
    if (!mounted || _isUpdating) return;

    final value = widget.controller.text.replaceAll(RegExp(r'[^0-9]'), '');

    for (int i = 0; i < widget.length; i++) {
      final digit = i < value.length ? value[i] : '';

      if (_controllers[i].text != digit) {
        _controllers[i].value = TextEditingValue(
          text: digit,
          selection: TextSelection.collapsed(offset: digit.length),
        );
      }
    }

    setState(() {});
  }

  void _updateMainController() {
    final otp = _controllers.map((e) => e.text).join();

    _isUpdating = true;
    widget.controller.value = TextEditingValue(
      text: otp,
      selection: TextSelection.collapsed(offset: otp.length),
    );
    _isUpdating = false;
  }

  void _onChanged(String value, int index) {
    final digits = value.replaceAll(RegExp(r'[^0-9]'), '');

    // Paste / OTP autofill
    if (digits.length > 1) {
      for (int i = 0; i < widget.length; i++) {
        _controllers[i].text = i < digits.length ? digits[i] : '';
      }

      _updateMainController();

      if (digits.length >= widget.length) {
        FocusScope.of(context).unfocus();
      } else {
        FocusScope.of(
          context,
        ).requestFocus(_focusNodes[digits.length.clamp(0, widget.length - 1)]);
      }

      setState(() {});
      return;
    }

    _controllers[index].text = digits;
    _updateMainController();

    if (digits.isNotEmpty) {
      if (index < widget.length - 1) {
        FocusScope.of(context).requestFocus(_focusNodes[index + 1]);
      } else {
        FocusScope.of(context).unfocus();
      }
    }

    setState(() {});
  }

  KeyEventResult _handleKeyEvent(KeyEvent event, int index) {
    if (event is KeyDownEvent &&
        event.logicalKey == LogicalKeyboardKey.backspace &&
        _controllers[index].text.isEmpty &&
        index > 0) {
      _controllers[index - 1].clear();
      _updateMainController();

      FocusScope.of(context).requestFocus(_focusNodes[index - 1]);
      setState(() {});

      return KeyEventResult.handled;
    }

    return KeyEventResult.ignored;
  }

  @override
  void dispose() {
    widget.controller.removeListener(_syncFromMainController);

    for (final node in _focusNodes) {
      node.removeListener(_onFocusChanged);
      node.dispose();
    }

    for (final controller in _controllers) {
      controller.dispose();
    }

    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final spacing = screenWidth < 360 ? 6.0 : 9.0;

    final availableWidth = (screenWidth - 100).clamp(210.0, 330.0);
    final boxWidth =
    ((availableWidth - spacing * (widget.length - 1)) / widget.length)
        .clamp(32.0, 48.0);

    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: List.generate(widget.length, (index) {
        final isFocused = _focusNodes[index].hasFocus;
        final digit = _controllers[index].text;
        final isFilled = digit.isNotEmpty;

        return Padding(
          padding: EdgeInsets.only(
            right: index == widget.length - 1 ? 0 : spacing,
          ),
          child: SizedBox(
            width: boxWidth,
            height: 52,
            child: Focus(
              onKeyEvent: (_, event) => _handleKeyEvent(event, index),
              child: GestureDetector(
                onTap: () {
                  FocusScope.of(context).requestFocus(_focusNodes[index]);
                },
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 220),
                  curve: Curves.easeOutCubic,
                  decoration: BoxDecoration(
                    color: isFocused
                        ? gWhiteColor
                        : isFilled
                        ? gsecondaryColor.withAlpha(15)
                        : gBgColor,
                    borderRadius: BorderRadius.circular(11),
                    border: Border.all(
                      color: isFocused
                          ? gsecondaryColor
                          : isFilled
                          ? gsecondaryColor.withAlpha(100)
                          : kLineColor,
                      width: isFocused ? 1.7 : 1,
                    ),
                    boxShadow: isFocused
                        ? [
                      BoxShadow(
                        color: gsecondaryColor.withAlpha(25),
                        blurRadius: 9,
                        offset: const Offset(0, 3),
                      ),
                    ]
                        : [],
                  ),
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      // Hidden visual text, actual TextField handles input.
                      TextField(
                        controller: _controllers[index],
                        focusNode: _focusNodes[index],
                        keyboardType: TextInputType.number,
                        textAlign: TextAlign.center,
                        maxLength: widget.length,
                        autofillHints: index == 0
                            ? const [AutofillHints.oneTimeCode]
                            : null,
                        style: const TextStyle(
                          color: Colors.transparent,
                          fontSize: 20,
                        ),
                        cursorColor: Colors.transparent,
                        selectionControls: null,
                        inputFormatters: [
                          FilteringTextInputFormatter.digitsOnly,
                          LengthLimitingTextInputFormatter(widget.length),
                        ],
                        decoration: const InputDecoration(
                          counterText: '',
                          border: InputBorder.none,
                          contentPadding: EdgeInsets.zero,
                        ),
                        onChanged: (value) => _onChanged(value, index),
                      ),

                      // Animated digit
                      IgnorePointer(
                        child: AnimatedSwitcher(
                          duration: const Duration(milliseconds: 180),
                          switchInCurve: Curves.easeOutBack,
                          switchOutCurve: Curves.easeIn,
                          transitionBuilder: (child, animation) {
                            return FadeTransition(
                              opacity: animation,
                              child: ScaleTransition(
                                scale: animation,
                                child: child,
                              ),
                            );
                          },
                          child: Text(
                            digit,
                            key: ValueKey('$index-$digit'),
                            style: TextStyle(
                              fontSize: 19,
                              fontWeight: FontWeight.w700,
                              color: gBlackColor,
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
        );
      }),
    );
  }
}
