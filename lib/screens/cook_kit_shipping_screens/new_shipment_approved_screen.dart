import 'package:flutter/material.dart';
import 'package:flutter_horizontal_date_picker/flutter_horizontal_date_picker.dart';
import 'package:flutter_svg/svg.dart';
import 'package:gwc_customer_web/utils/responsive_helper.dart';
import 'package:gwc_customer_web/widgets/constants.dart';
import 'package:flutter_sizer/flutter_sizer.dart';
import 'package:gwc_customer_web/widgets/loading_indicator.dart';
import 'package:intl/intl.dart';
import 'package:http/http.dart' as http;
import 'package:provider/provider.dart';
import '../../controllers/providers/shipment_providers.dart';

import '../../repository/api_service.dart';
import '../../repository/evaluation_form_repository/evanluation_form_repo.dart';
import '../../repository/shipping_repository/ship_track_repo.dart';
import '../../utils/app_config.dart';
import '../../widgets/button_widget.dart';
import '../../widgets/widgets.dart';

class NewShipmentApprovedScreen extends StatefulWidget {
  final String isForeign;
  const NewShipmentApprovedScreen({
    Key? key,
    required this.isForeign,
  }) : super(key: key);

  @override
  State<NewShipmentApprovedScreen> createState() =>
      _NewShipmentApprovedScreenState();
}

class _NewShipmentApprovedScreenState extends State<NewShipmentApprovedScreen> {
  bool hasShownPopup = false;

  final formKey = GlobalKey<FormState>();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;

      final provider = context.read<ShipmentProviders>();
      provider.getUserAddressData(context);
      provider.getOfficeHolidaysData(context);
    });
  }

  @override
  Widget build(BuildContext context) {
    final responsive = ResponsiveHelper(context);
    return Consumer<ShipmentProviders>(builder: (context, provider, _) {
      return responsive.isDesktop
          ? webViewScreen(provider)
          : Scaffold(
              backgroundColor: kNumberCirclePurple,
              body: SafeArea(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Padding(
                      padding:
                          EdgeInsets.only(left: 1.8.w, right: 1.w, top: 1.h),
                      child: buildAppBar(
                        () {
                          Navigator.pop(context);
                        },
                      ),
                    ),
                    Center(
                      child: Padding(
                        padding:
                            EdgeInsets.only(top: 3.h, left: 15.w, right: 15.w),
                        child: Text(
                          "Please Pick the date on which you'd like us to deliver the kit.",
                          maxLines: 2,
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 12.dp,
                            height: 1.5,
                            fontFamily: kFontMedium,
                            color: gWhiteColor,
                          ),
                        ),
                      ),
                    ),
                    Expanded(
                      child: Container(
                        width: double.maxFinite,
                        margin: EdgeInsets.only(top: 4.h),
                        decoration: const BoxDecoration(
                          color: gWhiteColor,
                          borderRadius: BorderRadius.only(
                              topLeft: Radius.circular(50),
                              topRight: Radius.circular(50)),
                          boxShadow: [
                            BoxShadow(
                              color: kLineColor,
                              offset: Offset(2, 3),
                              blurRadius: 5,
                            )
                          ],
                        ),
                        child: Center(
                          child: provider.isLoading(ShipmentLoading.address)
                              ? const LoadingIndicator()
                              : SingleChildScrollView(
                                  child: SizedBox(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        SizedBox(height: 3.h),
                                        Center(
                                          child: Image(
                                            image: const AssetImage(
                                                "assets/images/Group 76497.png"),
                                            height: 22.h,
                                          ),
                                        ),
                                        SizedBox(height: 1.h),
                                        Padding(
                                          padding: EdgeInsets.symmetric(
                                              horizontal: 5.w),
                                          child: Text(
                                            provider.getUserAddress?.data?.user
                                                    ?.name ??
                                                '',
                                            style: TextStyle(
                                              fontFamily: kFontBold,
                                              height: 1.5,
                                              color: eUser().mainHeadingColor,
                                              fontSize: 15.dp,
                                            ),
                                          ),
                                        ),
                                        Padding(
                                          padding: EdgeInsets.symmetric(
                                              horizontal: 5.w, vertical: 1.h),
                                          child: Row(
                                            children: [
                                              // Expanded ensures the Text takes up all available space
                                              Expanded(
                                                child: Text(
                                                  provider.fullAddress,
                                                  style: TextStyle(
                                                    fontFamily: kFontMedium,
                                                    height: 1.5,
                                                    color: eUser()
                                                        .mainHeadingColor,
                                                    fontSize: 14.dp,
                                                  ),
                                                ),
                                              ),
                                              SizedBox(width: 3.w),
                                              GestureDetector(
                                                onTap: () {
                                                  showPopupDialog(provider);
                                                },
                                                child: Row(
                                                  children: [
                                                    SvgPicture.asset(
                                                      "assets/images/Icon feather-edit.svg",
                                                      color: Colors.grey,
                                                      fit: BoxFit.contain,
                                                      height: 2.h,
                                                    ),
                                                    Text(
                                                      " Edit",
                                                      style: TextStyle(
                                                        color: gHintTextColor,
                                                        fontFamily: fontBook,
                                                        fontSize: fontSize09,
                                                      ),
                                                    ),
                                                  ],
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                        // Padding(
                                        //   padding: EdgeInsets.symmetric(
                                        //       horizontal: 5.w),
                                        //   child: Text(
                                        //     "Mob : ${getUserAddress?.data?.user?.phone ?? ''}",
                                        //     style: TextStyle(
                                        //       fontFamily: kFontBook,
                                        //       height: 1.5,
                                        //       color: eUser().mainHeadingColor,
                                        //       fontSize: 13.dp,
                                        //     ),
                                        //   ),
                                        // ),
                                        SizedBox(height: 1.h),
                                        Padding(
                                          padding: EdgeInsets.symmetric(
                                              horizontal: 5.w),
                                          child: Text(
                                            "Choose Day",
                                            style: TextStyle(
                                              fontFamily: kFontMedium,
                                              color: eUser().mainHeadingColor,
                                              fontSize: 13.dp,
                                            ),
                                          ),
                                        ),
                                        Padding(
                                          padding: EdgeInsets.symmetric(
                                              horizontal: 5.w, vertical: 0.h),
                                          child: buildChooseDay(provider),
                                        ),
                                        if (provider.etd != 0) ...[
                                          Padding(
                                            padding: EdgeInsets.symmetric(
                                                horizontal: 5.w, vertical: 1.h),
                                            child: Row(
                                              children: [
                                                Text(
                                                  "Estimated Delivery : ",
                                                  style: TextStyle(
                                                    fontFamily: fontBook,
                                                    color: gHintTextColor,
                                                    fontSize: fontSize12,
                                                  ),
                                                ),
                                                Text(
                                                  "${provider.etd.toString()} Days",
                                                  style: TextStyle(
                                                    fontFamily: kFontMedium,
                                                    color: gBlackColor,
                                                    fontSize: fontSize13,
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ),
                                        ],
                                        Padding(
                                          padding: EdgeInsets.symmetric(
                                              horizontal: 5.w, vertical: 1.h),
                                          child: Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: [
                                              Text(
                                                "Please note:",
                                                style: TextStyle(
                                                    fontFamily: kFontBold,
                                                    color: kNumberCircleRed,
                                                    fontSize: 12.dp),
                                              ),
                                              SizedBox(height: 1.h),
                                              Text(
                                                "These are estimates, please allow a 1-2 day margin of variance.",
                                                style: TextStyle(
                                                  height: 1.3,
                                                  fontFamily: kFontMedium,
                                                  color: eUser()
                                                      .userTextFieldColor,
                                                  fontSize: 12.dp,
                                                ),
                                              ),
                                              SizedBox(height: 1.h),
                                              Text(
                                                'Quick check! Is your address and mobile number still the same? Please confirm.',
                                                style: TextStyle(
                                                  height: 1.3,
                                                  fontFamily: kFontMedium,
                                                  color: eUser()
                                                      .userTextFieldColor,
                                                  fontSize: 12.dp,
                                                ),
                                              ),
                                              SizedBox(height: 1.h),
                                              widget.isForeign.isEmpty
                                                  ? const SizedBox()
                                                  : buildForeignText(),
                                              Center(
                                                child: Padding(
                                                  padding: EdgeInsets.symmetric(
                                                      vertical: 4.h),
                                                  child: ButtonWidget(
                                                    onPressed:
                                                        provider.isLoading(
                                                                ShipmentLoading
                                                                    .submit)
                                                            ? null
                                                            : () async {
                                                                debugPrint(
                                                                    "Foriegn : ${widget.isForeign}");
                                                                if (!isNotToday(
                                                                    provider
                                                                        .selectedDate)) {
                                                                  AppConfig().showSnackbar(
                                                                      context,
                                                                      "Please Select Date",
                                                                      isError:
                                                                          true);
                                                                } else {
                                                                  if (widget.isForeign ==
                                                                          '1' &&
                                                                      !hasShownPopup) {
                                                                    showPopupDialog(
                                                                        provider,
                                                                        isForeign:
                                                                            widget.isForeign ==
                                                                                '1');
                                                                    hasShownPopup =
                                                                        true;
                                                                  } else {
                                                                    print(
                                                                        "Call Api");
                                                                    provider.sendApproveStatus(
                                                                        context);
                                                                  }
                                                                  // if (widget
                                                                  //         .isForeign ==
                                                                  //     "1") {
                                                                  //   bool? confirm =
                                                                  //       await _showConfirmationDialog(
                                                                  //           context);
                                                                  //   if (confirm ==
                                                                  //       true) {
                                                                  //     // Perform the API call
                                                                  //     sendApproveStatus(
                                                                  //         "yes");
                                                                  //   }
                                                                  // } else {
                                                                  //   sendApproveStatus(
                                                                  //       "yes");
                                                                  // }
                                                                }
                                                              },
                                                    text: 'Submit',
                                                    isLoading:
                                                        provider.isLoading(
                                                            ShipmentLoading
                                                                .submit),
                                                    // buttonWidth: 20.w,
                                                    radius: 10,
                                                  ),
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            );
    });
  }

  buildForeignText() {
    return Text(
      'Please enter an Indian Mobile Number and Address to  ship your kit.',
      style: TextStyle(
        height: 1.3,
        fontFamily: kFontMedium,
        color: gsecondaryColor,
        fontSize: 12.dp,
      ),
    );
  }

  bool isNotToday(DateTime selectedDate) {
    final now = DateTime.now();
    return !(selectedDate.year == now.year &&
        selectedDate.month == now.month &&
        selectedDate.day == now.day);
  }

  Widget buildChooseDay(ShipmentProviders provider) {
    final DateTime startDate = DateUtils.dateOnly(
      DateTime.now().add(Duration(days: provider.etd)),
    );

    final List<DateTime> availableDates = List.generate(
      30,
      (index) => DateTime(
        startDate.year,
        startDate.month,
        startDate.day + index,
      ),
    ).where((date) => !provider.isOfficeHoliday(date)).toList();

    if (provider.isLoading(ShipmentLoading.getOfficeHolidays)) {
      return const LoadingIndicator();
    }

    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 3.5.w, vertical: 2.h),
      child: SizedBox(
        height: 65,
        child: ListView.separated(
          scrollDirection: Axis.horizontal,
          itemCount: availableDates.length,
          separatorBuilder: (_, __) => const SizedBox(width: 12),
          itemBuilder: (context, index) {
            final DateTime itemValue = availableDates[index];

            final bool isSelected = DateUtils.isSameDay(
              provider.selectedDate,
              itemValue,
            );

            return GestureDetector(
              onTap: () => provider.updateSelectedDate(itemValue),
              child: Container(
                width: 45,
                height: 65,
                decoration: BoxDecoration(
                  color: isSelected ? gsecondaryColor : gWhiteColor,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(
                    color: kNumberCircleRed.withOpacity(0.5),
                    width: 1,
                  ),
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      DateFormat('dd').format(itemValue),
                      style: TextStyle(
                        fontFamily: kFontMedium,
                        fontSize: 13.dp,
                        color:
                            isSelected ? gWhiteColor : eUser().mainHeadingColor,
                      ),
                    ),
                    Text(
                      DateFormat('EEE').format(itemValue),
                      style: TextStyle(
                        fontFamily: kFontMedium,
                        fontSize: 10.dp,
                        color:
                            isSelected ? gWhiteColor : eUser().mainHeadingColor,
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  // buildChooseDay(ShipmentProviders provider) {
  //   debugPrint("ETD : ${provider.etd}");
  //   return Padding(
  //     padding: EdgeInsets.symmetric(horizontal: 3.5.w, vertical: 2.h),
  //     child: HorizontalDatePicker(
  //       begin: (() {
  //         DateTime initialDate =
  //             DateTime.now().add(Duration(days: provider.etd));
  //         return initialDate.weekday == DateTime.sunday
  //             ? initialDate.add(const Duration(days: 1))
  //             : initialDate;
  //       })(),
  //       end: DateTime.now().add(const Duration(days: 30)),
  //       itemCount: 26,
  //       itemSpacing: 20,
  //       selected: provider.selectedDate,
  //       onSelected: (date) {
  //         provider.updateSelectedDate(date);
  //       },
  //       selectedColor: gBackgroundColor,
  //       itemHeight: 65,
  //       itemWidth: 45,
  //       itemBuilder: (DateTime itemValue, DateTime? selected) {
  //         print("this");
  //         print("itemValue: $itemValue");
  //         // print(DateFormat("dd/MM/yyyy").format(selectedDate) == DateFormat("dd/MM/yyyy").format(itemValue));
  //         if (DateFormat("dd/MM/yyyy").format(provider.selectedDate) ==
  //             DateFormat("dd/MM/yyyy").format(itemValue)) {
  //           return Container(
  //             height: 55,
  //             width: 40,
  //             decoration: BoxDecoration(
  //               color: gsecondaryColor,
  //               borderRadius: BorderRadius.circular(8),
  //               border: Border.all(
  //                   color: kNumberCircleRed.withOpacity(0.5), width: 1),
  //             ),
  //             child: Column(
  //               mainAxisAlignment: MainAxisAlignment.center,
  //               crossAxisAlignment: CrossAxisAlignment.center,
  //               children: [
  //                 Text(
  //                   itemValue.formatted(pattern: "dd"),
  //                   textAlign: TextAlign.center,
  //                   style: TextStyle(
  //                     height: 1.5,
  //                     fontFamily: kFontMedium,
  //                     fontSize: 13.dp,
  //                     color: gWhiteColor,
  //                   ),
  //                 ),
  //                 Text(
  //                   itemValue.formatted(pattern: "EEE"),
  //                   textAlign: TextAlign.center,
  //                   style: TextStyle(
  //                     height: 1.5,
  //                     fontFamily: kFontMedium,
  //                     fontSize: 11.dp,
  //                     color: gWhiteColor,
  //                   ),
  //                 ),
  //               ],
  //             ),
  //           );
  //         } else {
  //           return Container(
  //             height: 9.h,
  //             width: 10.w,
  //             decoration: BoxDecoration(
  //               border: Border.all(
  //                   color: kNumberCircleRed.withOpacity(0.5), width: 1),
  //               borderRadius: BorderRadius.circular(8),
  //             ),
  //             child: Column(
  //               mainAxisAlignment: MainAxisAlignment.center,
  //               crossAxisAlignment: CrossAxisAlignment.center,
  //               children: [
  //                 Text(
  //                   itemValue.formatted(pattern: "dd"),
  //                   textAlign: TextAlign.center,
  //                   style: TextStyle(
  //                     height: 1.5,
  //                     fontFamily: kFontMedium,
  //                     fontSize: 11.dp,
  //                     color: eUser().mainHeadingColor,
  //                   ),
  //                 ),
  //                 Text(
  //                   itemValue.formatted(pattern: "EEE"),
  //                   textAlign: TextAlign.center,
  //                   style: TextStyle(
  //                     height: 1.5,
  //                     fontFamily: kFontBook,
  //                     fontSize: 08.dp,
  //                     color: eUser().mainHeadingColor,
  //                   ),
  //                 ),
  //               ],
  //             ),
  //           );
  //         }
  //       },
  //     ),
  //   );
  // }

  Future<bool?> _showConfirmationDialog(BuildContext context) {
    return showDialog<bool>(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text(
            "Confirmation",
            style: TextStyle(
              color: gBlackColor,
              fontSize: 15.dp,
              fontFamily: kFontBold,
            ),
          ),
          content: Text(
            "Ensure that the address and mobile number provided for the shipment of the kit are verified.",
            style: TextStyle(
              color: gBlackColor,
              fontSize: 15.dp,
              fontFamily: kFontMedium,
            ),
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(context).pop(false); // Cancel
              },
              child: const Text("Cancel"),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.of(context).pop(true); // Confirm
              },
              child: const Text("Confirm"),
            ),
          ],
        );
      },
    );
  }

  bool isSubmitted = false;

  // sendApproveStatus(String status) async {
  //   print(DateFormat("dd/MM/yyyy").format(selectedDate));
  //   setState(() {
  //     isSubmitted = true;
  //   });
  //   final res = await ShipTrackService(repository: shipTrackRepository)
  //       .sendShippingApproveStatusService(
  //     status,
  //     selectedDate: DateFormat("dd/MM/yyyy").format(selectedDate),
  //     days: etd.toString(),
  //   );
  //
  //   if (res.runtimeType == ShippingApproveModel) {
  //     ShippingApproveModel model = res as ShippingApproveModel;
  //     print('success: ${model.message}');
  //     Navigator.pop(context);
  //   } else {
  //     ErrorModel model = res as ErrorModel;
  //     print('error: ${model.message}');
  //     AppConfig().showSnackbar(context, model.message!, isError: true);
  //   }
  //   setState(() {
  //     isSubmitted = false;
  //   });
  // }

  showPopupDialog(ShipmentProviders provider, {bool isForeign = false}) async {
    return await showDialog(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) {
        return Consumer<ShipmentProviders>(
          builder: (context, provider, _) {
            return AlertDialog(
              shape: const RoundedRectangleBorder(
                  borderRadius: BorderRadius.all(Radius.circular(10))),
              title: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (isForeign) buildForeignText(),
                  SizedBox(height: 1.h),
                  Text(
                    'Address : ',
                    style: TextStyle(
                      fontFamily: kFontBold,
                      height: 1.5,
                      color: eUser().mainHeadingColor,
                      fontSize: 15.dp,
                    ),
                  ),
                ],
              ),
              content: SingleChildScrollView(
                child: Form(
                  key: formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      /// PHONE
                      buildLabelTextField('Phone', fontSize: questionFont),
                      TextFormField(
                        controller: provider.phoneController,
                        maxLength: 10,
                        keyboardType: TextInputType.number,
                        cursorColor: kPrimaryColor,
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return 'Please enter your Phone Number';
                          }
                          return null;
                        },
                        decoration: CommonDecoration.buildTextInputDecoration(
                          "Phone Number",
                          provider.phoneController,
                        ),
                      ),

                      SizedBox(height: 2.h),

                      /// HOUSE NUMBER
                      buildLabelTextField('Flat/House Number',
                          fontSize: questionFont),

                      TextFormField(
                        controller: provider.address1Controller,
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return 'Please enter your Flat/House Number';
                          }
                          return null;
                        },
                        decoration: CommonDecoration.buildTextInputDecoration(
                          "Flat/House Number",
                          provider.address1Controller,
                        ),
                      ),

                      SizedBox(height: 2.h),

                      /// ADDRESS
                      buildLabelTextField(
                        'Full Postal Address To Deliver Your Ready To Cook Kit',
                        fontSize: questionFont,
                      ),

                      TextFormField(
                        controller: provider.address2Controller,
                        validator: (value) {
                          if (value == null || value.length < 10) {
                            return 'Please enter your Address';
                          }
                          return null;
                        },
                        decoration: CommonDecoration.buildTextInputDecoration(
                          "Enter your Postal Address",
                          provider.address2Controller,
                        ),
                      ),

                      SizedBox(height: 2.h),

                      /// PINCODE
                      buildLabelTextField('Pin Code', fontSize: questionFont),

                      TextFormField(
                        controller: provider.pinCodeController,
                        keyboardType: TextInputType.number,
                        maxLength: 6,
                        cursorColor: kPrimaryColor,
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return 'Please enter a pincode';
                          } else if (!RegExp(r'^[0-9]{6}$').hasMatch(value)) {
                            return 'Pincode must be exactly 6 digits';
                          }
                          return null;
                        },

                        /// 🔹 PINCODE API HIT
                        onFieldSubmitted: (value) {
                          if (value.length == 6) {
                            provider.fetchCountry(context);
                          }
                        },

                        decoration: CommonDecoration.buildTextInputDecoration(
                          "Enter Pincode",
                          provider.pinCodeController,
                          suffixIcon:
                              provider.pinCodeController.text.length == 6
                                  ? GestureDetector(
                                      onTap: () {
                                        provider.fetchCountry(context);
                                        FocusManager.instance.primaryFocus
                                            ?.unfocus();
                                      },
                                      child: const Icon(
                                        Icons.keyboard_arrow_right,
                                        color: gMainColor,
                                        size: 22,
                                      ),
                                    )
                                  : null,
                        ),
                      ),

                      SizedBox(height: 2.h),

                      /// CITY
                      buildLabelTextField('City', fontSize: questionFont),

                      TextFormField(
                        controller: provider.cityController,
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return 'Please Enter City';
                          }
                          return null;
                        },
                        decoration: CommonDecoration.buildTextInputDecoration(
                          "City",
                          provider.cityController,
                        ),
                      ),

                      SizedBox(height: 2.h),

                      /// STATE
                      buildLabelTextField('State', fontSize: questionFont),

                      TextFormField(
                        controller: provider.stateController,
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return 'Please Enter State';
                          }
                          return null;
                        },
                        decoration: CommonDecoration.buildTextInputDecoration(
                          "State",
                          provider.stateController,
                        ),
                      ),

                      SizedBox(height: 2.h),

                      /// COUNTRY
                      buildLabelTextField('Country', fontSize: questionFont),

                      TextFormField(
                        controller: provider.countryController,
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return 'Please Enter Country';
                          }
                          return null;
                        },
                        decoration: CommonDecoration.buildTextInputDecoration(
                          "Country",
                          provider.countryController,
                        ),
                      ),

                      SizedBox(height: 4.h),
                    ],
                  ),
                ),
              ),
              actions: [
                /// CANCEL
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: Text(
                    "Cancel",
                    style: TextStyle(
                      fontFamily: kFontBook,
                      color: gsecondaryColor,
                      fontSize: 14.dp,
                    ),
                  ),
                ),

                /// SUBMIT
                ButtonWidget(
                  text: "Submit",
                  radius: 10,
                  isLoading: provider.isLoading(ShipmentLoading.updateAddress),
                  onPressed: () async {
                    if (formKey.currentState!.validate()) {
                      await provider.updateAddress(context);

                      /// CLOSE POPUP AFTER SUCCESS
                      if (!provider.isLoading(ShipmentLoading.updateAddress)) {
                        Navigator.pop(context);
                      }
                    }
                  },
                ),
              ],
            );
          },
        );
      },
    );
  }

  bool ignoreFields = true;

  // void fetchCountry(String pinCode, String countryCode) async {
  //   Navigator.of(context).push(
  //     PageRouteBuilder(
  //         opaque: false, // set to false
  //         pageBuilder: (_, __, ___) => Container(
  //               child: buildCircularIndicator(),
  //               width: 70,
  //               height: 70,
  //               decoration: BoxDecoration(
  //                 borderRadius: BorderRadius.circular(10),
  //                 boxShadow: [
  //                   BoxShadow(
  //                       blurRadius: 2, color: Colors.grey.withOpacity(0.5))
  //                 ],
  //               ),
  //             )),
  //   );
  //
  //   final res = await EvaluationFormService(repository: evalRepository)
  //       .getCountryDetailsService(pinCode, countryCode);
  //   print(res);
  //   if (res.runtimeType == GetCountryDetailsModel) {
  //     GetCountryDetailsModel model = res as GetCountryDetailsModel;
  //     if (model.response!.postOffice!.isNotEmpty) {
  //       print(model.response?.postOffice?.first.state);
  //       setState(() {
  //         stateController.text = model.response?.postOffice?.first.state ?? '';
  //         cityController.text =
  //             model.response?.postOffice?.first.district ?? '';
  //         countryController.text =
  //             model.response?.postOffice?.first.country ?? '';
  //       });
  //     }
  //   } else {
  //     ErrorModel model = res as ErrorModel;
  //     print(model.message!);
  //     setState(() {
  //       ignoreFields = false;
  //     });
  //     AppConfig().showSnackbar(context, "Please Enter Valid Pincode",
  //         isError: true, bottomPadding: 100);
  //   }
  //   Navigator.pop(context);
  // }

  bool isLoading = false;

  /// we r showing in stateful builder so this parameter will be used
  /// when we get setstate we will assign to this parameter based on that logout progress is used
  var updateProgressState;

  // updateAddressData(Map user) async {
  //   updateProgressState(() {
  //     isLoading = true;
  //   });
  //
  //   final res = await ShipTrackService(repository: shipTrackRepository)
  //       .sendUserAddressService(user);
  //   Navigator.pop(context);
  //   if (res.runtimeType == ErrorModel) {
  //     updateProgressState(() {
  //       isLoading = false;
  //     });
  //     final result = res as ErrorModel;
  //     AppConfig().showSnackbar(context, result.message ?? '', isError: true);
  //   } else {
  //     updateProgressState(() {
  //       isLoading = false;
  //     });
  //     getUserAddressData();
  //     final result = res as SendUserAddressModel;
  //     AppConfig().showSnackbar(context, result.errorMsg ?? '');
  //   }
  //   updateProgressState(() {
  //     isLoading = false;
  //   });
  // }

  final EvaluationFormRepository evalRepository = EvaluationFormRepository(
    apiClient: ApiClient(
      httpClient: http.Client(),
    ),
  );

  final ShipTrackRepository shipTrackRepository = ShipTrackRepository(
    apiClient: ApiClient(
      httpClient: http.Client(),
    ),
  );

  webViewScreen(ShipmentProviders provider) {
    return Scaffold(
      backgroundColor: profileBackGroundColor,
      body: provider.isLoading(ShipmentLoading.address)
          ? const LoadingIndicator()
          : Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  flex: 3,
                  child: Container(
                    height: double.maxFinite,
                    margin:
                        EdgeInsets.symmetric(vertical: 2.h, horizontal: 3.w),
                    padding:
                        EdgeInsets.symmetric(horizontal: 2.w, vertical: 2.h),
                    decoration: BoxDecoration(
                      color: gWhiteColor,
                      borderRadius: BorderRadius.circular(20),
                      boxShadow: const [
                        BoxShadow(
                          color: Colors.black12,
                          blurRadius: 10,
                          spreadRadius: 2,
                        ),
                      ],
                    ),
                    child: SingleChildScrollView(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          buildAppBar(
                            () {
                              Navigator.pop(context);
                            },
                          ),
                          SizedBox(height: 2.h),
                          Center(
                            child: Image(
                              image: const AssetImage(
                                  "assets/images/Group 76497.png"),
                              height: 30.h,
                            ),
                          ),
                          SizedBox(height: 3.h),
                          Text(
                            provider.getUserAddress?.data?.user?.name ?? '',
                            style: TextStyle(
                              fontFamily: kFontBold,
                              height: 2,
                              color: eUser().mainHeadingColor,
                              fontSize: fontSize14,
                            ),
                          ),
                          Row(
                            children: [
                              // Expanded ensures the Text takes up all available space
                              Expanded(
                                child: Text(
                                  provider.fullAddress,
                                  style: TextStyle(
                                    fontFamily: kFontMedium,
                                    height: 2,
                                    color: eUser().mainHeadingColor,
                                    fontSize: fontSize12,
                                  ),
                                ),
                              ),
                              SizedBox(width: 3.w),
                              GestureDetector(
                                onTap: () {
                                  showPopupDialog(provider);
                                },
                                child: SvgPicture.asset(
                                  "assets/images/Icon feather-edit.svg",
                                  color: gHintTextColor,
                                  fit: BoxFit.contain,
                                  height: 2.5.h,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                Expanded(
                  flex: 6,
                  child: Container(
                    height: double.maxFinite,
                    margin: EdgeInsets.only(top: 2.h, bottom: 2.h, right: 2.w),
                    padding:
                        EdgeInsets.symmetric(horizontal: 2.w, vertical: 3.h),
                    decoration: BoxDecoration(
                      color: gWhiteColor,
                      borderRadius: BorderRadius.circular(20),
                      boxShadow: const [
                        BoxShadow(
                          color: Colors.black12,
                          blurRadius: 10,
                          spreadRadius: 2,
                        ),
                      ],
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          "Please Pick the date on which you'd like us to deliver the kit.",
                          maxLines: 2,
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 15.dp,
                            height: 1.5,
                            fontFamily: kFontMedium,
                            color: gBlackColor,
                          ),
                        ),
                        SizedBox(height: 2.h),
                        Text(
                          "Choose Day",
                          style: TextStyle(
                            fontFamily: kFontMedium,
                            color: eUser().mainHeadingColor,
                            fontSize: 15.dp,
                          ),
                        ),
                        buildChooseDay(provider),
                        if (provider.etd != 0) ...[
                          SizedBox(height: 1.h),
                          Row(
                            children: [
                              Text(
                                "Estimated Delivery : ",
                                style: TextStyle(
                                  fontFamily: fontBook,
                                  color: gHintTextColor,
                                  fontSize: fontSize12,
                                ),
                              ),
                              Text(
                                "${provider.etd.toString()} Days",
                                style: TextStyle(
                                  fontFamily: kFontMedium,
                                  color: gBlackColor,
                                  fontSize: fontSize13,
                                ),
                              ),
                            ],
                          ),
                          SizedBox(height: 2.h),
                        ],
                        Text(
                          "Please note:",
                          style: TextStyle(
                              fontFamily: kFontBold,
                              color: kNumberCircleRed,
                              fontSize: 13.dp),
                        ),
                        SizedBox(height: 1.h),
                        Text(
                          "These are estimates, please allow a 1-2 day margin of variance.",
                          style: TextStyle(
                            height: 1.3,
                            fontFamily: kFontMedium,
                            color: eUser().userTextFieldColor,
                            fontSize: 14.dp,
                          ),
                        ),
                        SizedBox(height: 1.h),
                        Text(
                          'Quick check! Is your address and mobile number still the same? Please confirm.',
                          style: TextStyle(
                            height: 1.3,
                            fontFamily: kFontMedium,
                            color: eUser().userTextFieldColor,
                            fontSize: 14.dp,
                          ),
                        ),
                        widget.isForeign.isEmpty
                            ? const SizedBox()
                            : Text(
                                'Please enter an Indian Mobile Number and Address to  ship your kit.',
                                style: TextStyle(
                                  height: 1.3,
                                  fontFamily: kFontMedium,
                                  color: gsecondaryColor,
                                  fontSize: 12.dp,
                                ),
                              ),
                        Center(
                          child: Padding(
                            padding: EdgeInsets.symmetric(vertical: 4.h),
                            child: ButtonWidget(
                              onPressed: () async {
                                if (!isNotToday(provider.selectedDate)) {
                                  AppConfig().showSnackbar(
                                      context, "Please Select Date",
                                      isError: true);
                                } else {
                                  if (widget.isForeign == "1") {
                                    bool? confirm =
                                        await _showConfirmationDialog(context);
                                    if (confirm == true) {
                                      // Perform the API call
                                      provider.sendApproveStatus(context);
                                    }
                                  } else {
                                    provider.sendApproveStatus(context);
                                  }
                                  // sendApproveStatus("yes");
                                }
                              },
                              text: 'Submit',
                              isLoading: isSubmitted,
                              // buttonWidth: 20.w,
                              radius: 10,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
    );
  }

  // final ShipTrackRepository repository = ShipTrackRepository(
  //   apiClient: ApiClient(
  //     httpClient: http.Client(),
  //   ),
  // );
}
