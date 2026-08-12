import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_sizer/flutter_sizer.dart';
import 'package:gwc_customer_web/utils/opacity_to_alpha.dart';
import 'package:gwc_customer_web/widgets/button_widget.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';


import '../../controllers/providers/profile_provider.dart';
import '../../utils/common_utils.dart';
import '../../utils/responsive_helper.dart';
import '../../widgets/app_bar_widgets/common_app_bar_widget.dart';
import '../../widgets/constants.dart';
import '../../widgets/loading_indicator.dart';
import '../../widgets/logout_widget.dart';
import '../../widgets/text_field_widgets/custom_date_text_field.dart';
import '../../widgets/text_field_widgets/text_field_title.dart';

class MyProfile extends StatefulWidget {
  final bool isWeb;

  const MyProfile({Key? key, this.isWeb = false}) : super(key: key);

  @override
  State<MyProfile> createState() => _MyProfileState();
}

class _MyProfileState extends State<MyProfile> with TickerProviderStateMixin {
  final formKey = GlobalKey<FormState>();

  final ValidationUtils validationUtils = ValidationUtils();

  bool isEditing = false;

  PlatformFile? selectedProfileImage;

  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      final provider = context.read<ProfileProvider>();
      provider.fetchMyProfile(context);
    });
  }

  @override
  Widget build(BuildContext context) {
    final responsive = ResponsiveHelper(context);
    final provider = context.watch<ProfileProvider>();
    return widget.isWeb
        ? mainView(responsive, provider)
        : Scaffold(
            backgroundColor: gBgColor,
            appBar: CommonAppBarWidget(
              customTitle: appBarTitle(),
              customAction: appBarAction(responsive),
              onBackTap: () => Navigator.pop(context),
            ),
            body: mainView(responsive, provider));
  }

  appBarTitle() {
    return Row(
      children: [
        if (!widget.isWeb) ...[
          SizedBox(width: 1.w),
          InkWell(
            onTap: () => Navigator.pop(context),
            borderRadius: BorderRadius.circular(8),
            child: Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: Colors.transparent,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(
                Icons.arrow_back_ios_sharp,
                color: gBlackColor,
                size: 3.h,
              ),
            ),
          ),
        ],
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              "My Profile",
              textAlign: TextAlign.center,
              style: TextStyle(
                fontFamily: kFontBold,
                color: gBlackColor,
                fontSize: 16.dp,
              ),
            ),
            Padding(
              padding: EdgeInsets.only(right: 3.w),
              child: RichText(
                textAlign: TextAlign.center,
                text: TextSpan(
                  children: <TextSpan>[
                    TextSpan(
                      text: 'V.',
                      style: TextStyle(
                          fontFamily: kFontMedium,
                          color: gBlackColor,
                          fontSize: 6.dp),
                    ),
                    TextSpan(
                      text: "2.6.3",
                      style: TextStyle(
                        fontFamily: kFontBook,
                        color: gBlackColor,
                        fontSize: 6.dp,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  appBarAction(ResponsiveHelper responsive) {
    return Row(
      children: [
        AnimatedContainer(
          duration: 400.ms,
          curve: Curves.easeInOut,
          padding: EdgeInsets.symmetric(
              horizontal: responsive.isDesktop ? 1.w : 2.w, vertical: 1.h),
          decoration: BoxDecoration(
            color: isEditing ? Colors.grey.shade200 : const Color(0xff09142d),
            borderRadius: BorderRadius.circular(8),
          ),
          child: InkWell(
            onTap: () {
              final provider = context.read<ProfileProvider>();

              setState(() {
                /// CANCEL EDIT
                if (isEditing) {
                  /// REMOVE TEMP IMAGE
                  selectedProfileImage = null;

                  /// RESTORE ORIGINAL API VALUES
                  provider.firstNameController.text =
                      provider.subData?.fname ?? '';

                  provider.lastNameController.text =
                      provider.subData?.lname ?? '';

                  provider.ageController.text =
                      provider.subData?.age?.toString() ?? '';

                  provider.genderController.text =
                      provider.subData?.gender ?? '';

                  provider.emailController.text = provider.subData?.email ?? '';

                  provider.phoneController.text = provider.subData?.phone ?? '';

                  provider.professionController.text =
                      provider.subData?.profession ?? '';
                }

                /// TOGGLE EDIT
                isEditing = !isEditing;
              });
            },
            child: Row(
              children: [
                Icon(
                  Icons.edit_outlined,
                  color: isEditing ? gGreyColor : gWhiteColor,
                  size: 2.h,
                ),
                SizedBox(width: .5.w),
                Text(
                  isEditing ? "CANCEL" : "EDIT",
                  style: TextStyle(
                    color: isEditing ? gGreyColor : gWhiteColor,
                    fontFamily: fontMedium,
                    fontSize: fontSize10,
                  ),
                ),
              ],
            ),
          ),
        ),
        SizedBox(width: 1.w),
        const LogoutWidget(),
        // GestureDetector(
        //   onTap: () {
        //     AppConfig().showSheet(
        //       context,
        //       const LogoutWidget(),
        //       bottomSheetHeight: 45.h,
        //       isDismissible: true,
        //     );
        //   },
        //   child: Container(
        //     padding: const EdgeInsets.all(5),
        //     decoration: BoxDecoration(
        //         color: gWhiteColor,
        //         border: Border.all(color: borderColor),
        //         shape: BoxShape.circle),
        //     child: Icon(
        //       Icons.logout,
        //       size: 2.h,
        //       color: Colors.grey,
        //     ),
        //   ),
        // ),
      ],
    );
  }

  mainView(ResponsiveHelper responsive, ProfileProvider provider) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (widget.isWeb) ...[
          SizedBox(height: 2.h),
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 2.w),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                appBarTitle(),
                appBarAction(responsive),
              ],
            ).animate().fade().slideY(begin: -.2),
          ),
        ],
        SizedBox(height: 2.h),

        /// PROFILE CARD
        (provider.isLoading(ProfileLoading.myProfile))
            ? const Expanded(child: Center(child: LoadingIndicator()))
            : Expanded(
                child: SingleChildScrollView(
                  padding: EdgeInsets.symmetric(horizontal: 2.w),
                  child: Column(
                    children: [
                      AnimatedContainer(
                        duration: 500.ms,
                        curve: Curves.easeInOut,
                        width: double.infinity,
                        padding:
                            EdgeInsets.all(responsive.isDesktop ? 1.w : 2.w),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(25),
                          border: Border.all(
                            color: Colors.grey.shade200,
                          ),
                          boxShadow: [
                            BoxShadow(
                              blurRadius: 10,
                              color: Colors.black.withOpacity(.03),
                            )
                          ],
                        ),
                        child: Row(
                          children: [
                            /// IMAGE
                            Stack(
                              clipBehavior: Clip.none,
                              children: [
                                Container(
                                  width: responsive.isDesktop ? 5.w : 20.w,
                                  height: responsive.isDesktop ? 5.w : 20.w,
                                  decoration: BoxDecoration(
                                    border: Border.all(
                                        color: gsecondaryColor, width: 2),
                                    borderRadius: BorderRadius.circular(20),
                                  ),
                                  child: ClipRRect(
                                    borderRadius: BorderRadius.circular(16),
                                    child: selectedProfileImage != null

                                        /// WEB IMAGE
                                        ? kIsWeb
                                            ? Image.memory(
                                                selectedProfileImage!.bytes!,
                                                fit: BoxFit.cover,
                                              )

                                            /// MOBILE IMAGE
                                            : Image.network(
                                                selectedProfileImage!.path!,
                                                fit: BoxFit.cover,
                                              )

                                        /// API IMAGE
                                        : Image.network(
                                            provider.subData?.profile ?? '',
                                            fit: BoxFit.cover,
                                            errorBuilder: (_, __, ___) {
                                              return const Icon(Icons.person);
                                            },
                                          ),
                                  ),
                                ),

                                /// CAMERA BUTTON
                                if (isEditing)
                                  Positioned(
                                    bottom: -5,
                                    right: -5,
                                    child: InkWell(
                                      onTap: () {
                                        showImagePickerBottomSheet(context);
                                      },
                                      child: Container(
                                        padding: const EdgeInsets.all(5),
                                        decoration: BoxDecoration(
                                          color: Colors.white,
                                          shape: BoxShape.circle,
                                          border: Border.all(
                                              color: gsecondaryColor,
                                              width: 1.5),
                                        ),
                                        child: Icon(
                                          Icons.camera_alt_outlined,
                                          size: 2.h,
                                          color: gGreyColor,
                                        ),
                                      ),
                                    ),
                                  ),
                              ],
                            ),

                            SizedBox(width: 1.w),

                            /// NAME
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    provider.subData?.name ?? '',
                                    style: TextStyle(
                                      fontSize: fontSize13,
                                      fontFamily: fontBold,
                                      color: gBlackColor,
                                    ),
                                  ),
                                  SizedBox(height: 0.5.h),
                                  Row(
                                    children: [
                                      Container(
                                        padding: EdgeInsets.symmetric(
                                            horizontal: 1.w, vertical: 3),
                                        decoration: BoxDecoration(
                                          color: gsecondaryColor.withAlpha(
                                              AlphaHelper.fromOpacity(0.1)),
                                          borderRadius:
                                              BorderRadius.circular(16),
                                        ),
                                        child: Text(
                                          provider.subData?.profession ?? '',
                                          style: TextStyle(
                                            fontSize: fontSize08,
                                            color: gsecondaryColor,
                                            fontFamily: fontMedium,
                                          ),
                                        ),
                                      ),
                                      SizedBox(width: 1.w),
                                      Text(
                                        "${provider.subData?.age ?? 0} Years",
                                        style: TextStyle(
                                          fontSize: fontSize08,
                                          color: gGreyColor,
                                          fontFamily: fontMedium,
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                      SizedBox(height: 2.h),

                      /// DETAILS CARD
                      AnimatedContainer(
                        duration: 500.ms,
                        curve: Curves.easeInOut,
                        width: double.infinity,
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(25),
                          border: Border.all(
                            color: Colors.grey.shade200,
                          ),
                          boxShadow: [
                            BoxShadow(
                              blurRadius: 10,
                              color: Colors.black.withOpacity(.03),
                            )
                          ],
                        ),
                        child: Column(
                          children: [
                            Padding(
                              padding: EdgeInsets.all(
                                  responsive.isDesktop ? 1.5.w : 4.w),
                              child: Form(
                                key: formKey,
                                child: Column(
                                  children: [
                                    /// ROW 1
                                    buildRow(
                                      title1: "FIRST NAME",
                                      title2: "LAST NAME",
                                      controller1: provider.firstNameController,
                                      controller2: provider.lastNameController,
                                    ),

                                    SizedBox(height: 2.h),

                                    /// ROW 2
                                    buildRow(
                                      title1: "AGE",
                                      title2: "GENDER",
                                      controller1: provider.ageController,
                                      controller2: provider.genderController,
                                    ),

                                    SizedBox(height: 2.h),

                                    /// ROW 3
                                    buildRow(
                                      title1: "EMAIL ADDRESS",
                                      title2: "PHONE NUMBER",
                                      controller1: provider.emailController,
                                      controller2: provider.phoneController,
                                    ),

                                    SizedBox(height: 2.h),

                                    /// LAST
                                    Row(
                                      children: [
                                        Expanded(
                                          child: buildField(
                                            title: "PROFESSION",
                                            controller:
                                                provider.professionController,
                                          ),
                                        ),
                                        Expanded(child: Container()),
                                      ],
                                    )
                                  ],
                                ),
                              ),
                            ),

                            /// BUTTONS
                            AnimatedContainer(
                              duration: 500.ms,
                              padding: EdgeInsets.symmetric(
                                horizontal: 2.w,
                                vertical: 2.h,
                              ),
                              decoration: BoxDecoration(
                                color: isEditing
                                    ? Colors.grey.shade50
                                    : Colors.white,
                                borderRadius: const BorderRadius.vertical(
                                  bottom: Radius.circular(25),
                                ),
                              ),
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.end,
                                children: [
                                  AnimatedScale(
                                    duration: 400.ms,
                                    scale: isEditing ? 1 : 0,
                                    child: AnimatedOpacity(
                                        duration: 400.ms,
                                        opacity: isEditing ? 1 : 0,
                                        child: ButtonWidget(
                                          text: "Save",
                                          onPressed: provider.isLoading(
                                                  ProfileLoading.updateProfile)
                                              ? null
                                              : () async {
                                                  /// 🔥 VALIDATE
                                                  if (!formKey.currentState!
                                                      .validate()) {
                                                    return;
                                                  }

                                                  final provider = context
                                                      .read<ProfileProvider>();

                                                  Map<String, String> body = {
                                                    "fname": provider
                                                        .firstNameController
                                                        .text,
                                                    "lname": provider
                                                        .lastNameController
                                                        .text,
                                                    "age": provider
                                                        .ageController.text,
                                                    "gender": provider
                                                        .genderController.text,
                                                    "email": provider
                                                        .emailController.text,
                                                    "phone": provider
                                                        .phoneController.text,
                                                    "profession": provider
                                                        .professionController
                                                        .text,
                                                  };

                                                  await provider.updateProfile(
                                                    context: context,
                                                    userDetails: body,
                                                    thumbnail:
                                                        selectedProfileImage !=
                                                                null
                                                            ? [
                                                                selectedProfileImage!
                                                              ]
                                                            : [],
                                                  );

                                                  setState(() {
                                                    isEditing = false;
                                                  });
                                                },
                                          isLoading: provider.isLoading(
                                              ProfileLoading.updateProfile),
                                          radius: 8,
                                        )),
                                  )
                                ],
                              ),
                            )
                          ],
                        ),
                      ).animate().fade().slideY(begin: .1),
                    ],
                  ),
                ),
              ),
      ],
    );
  }

  Widget buildRow({
    required String title1,
    required String title2,
    required TextEditingController controller1,
    required TextEditingController controller2,
  }) {
    return Row(
      children: [
        Expanded(
          child: buildField(
            title: title1,
            controller: controller1,
          ),
        ),
        SizedBox(width: 1.5.w),
        Expanded(
          child: buildField(
            title: title2,
            controller: controller2,
          ),
        ),
      ],
    );
  }

  Widget buildField({
    required String title,
    required TextEditingController controller,
  }) {
    bool isNonEditable = title == "EMAIL ADDRESS" || title == "PHONE NUMBER";

    return LabelWidget(
      text: title,
      clr: gGreyColor,
      size: fontSize09,
      isRequired: isEditing && !isNonEditable,
      font: fontBook,
      child: AnimatedSwitcher(
        duration: 500.ms,
        transitionBuilder: (child, animation) {
          return FadeTransition(
            opacity: animation,
            child: SizeTransition(
              sizeFactor: animation,
              axisAlignment: -1,
              child: child,
            ),
          );
        },
        child: isEditing
            ? CustomTextField(
                key: ValueKey("edit$title"),
                controller: controller,
                hintText: isNonEditable ? "Not Editable" : "Enter $title",
                readOnly: isNonEditable,

                /// 🔥 VALIDATION
                validator: (value) {
                  switch (title) {
                    case "FIRST NAME":
                      return validationUtils.nameValidator(value);

                    case "LAST NAME":
                      return validationUtils.nameValidator(value);

                    case "AGE":
                      return validationUtils.ageValidator(value);

                    case "EMAIL ADDRESS":
                      return validationUtils.emailValidator(value);

                    case "PHONE NUMBER":
                      return validationUtils.phoneValidator(value);

                    case "PROFESSION":
                      return validationUtils.requiredValidator(
                          value, "Profession");

                    case "GENDER":
                      return validationUtils.requiredValidator(value, "Gender");

                    default:
                      return null;
                  }
                },

                borderType: TextFieldBorderType.full,
                fillColor: isNonEditable
                    ? Colors.grey.shade200
                    : const Color(0xfff7f8fc),
              ).animate().fade().slideX(begin: .1)
            : CustomTextField(
                key: ValueKey("view$title"),
                controller: controller,
                contentPadding: 0,
                hintText: "",
                readOnly: true,
                borderType: TextFieldBorderType.underline,
                borderClr: borderColor.withAlpha(70),
              ).animate().fade().slideX(begin: .1),
      ),
    );
  }

  final ImagePicker picker = ImagePicker();

  void showImagePickerBottomSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      builder: (_) {
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                leading: const Icon(Icons.image),
                title: const Text("Choose Image"),
                onTap: () async {
                  Navigator.pop(context);
                  await pickImage();
                },
              ),
            ],
          ),
        );
      },
    );
  }

  Future<void> pickImage() async {
    FilePickerResult? result = await FilePicker.platform.pickFiles(
      type: FileType.image,
      withData: true,
    );

    if (result != null) {
      setState(() {
        selectedProfileImage = result.files.first;
      });
    }
  }
}
