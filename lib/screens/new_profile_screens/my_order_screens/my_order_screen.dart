import 'dart:convert';

import 'package:intl/intl.dart';
import 'package:flutter/material.dart';
import 'package:flutter_sizer/flutter_sizer.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../model/error_model.dart';
import '../../../model/tracking_model/get_tracking_model.dart';
import '../../../repository/api_service.dart';
import '../../../repository/profile_repository/settings_repo.dart';
import '../../../utils/app_config.dart';
import '../../../widgets/button_widget.dart';
import '../../../widgets/constants.dart';
import '../../../widgets/widgets.dart';
import 'package:http/http.dart' as http;

class MyOrderScreen extends StatefulWidget {
  const MyOrderScreen({Key? key}) : super(key: key);

  @override
  State<MyOrderScreen> createState() => _MyOrderScreenState();
}

class _MyOrderScreenState extends State<MyOrderScreen> {
  final SharedPreferences _pref = AppConfig().preferences!;
  bool showProgress = false;
  List<GetTracking> ordersLists = [];

  @override
  void initState() {
    super.initState();
    getMyOrders();
  }

  getMyOrders() async {
    setState(() {
      showProgress = true;
    });

    print("MY ORDERS");

    var phone = "${_pref.getString(AppConfig.User_Number)}";

    print("User Number : $phone");

    final result = await repository.getMyOrdersRepo(phone);
    print("result: $result");

    if (result.runtimeType == GetTrackingModel) {
      GetTrackingModel model = result as GetTrackingModel;

      ordersLists = model.data ?? [];
    } else {
      ErrorModel model = result as ErrorModel;
      print("error: ${model.message}");
    }
    setState(() {
      showProgress = false;
    });

    print(result);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: profileBackGroundColor,
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 3.w, vertical: 1.h),
              child: buildAppBar(
                () {
                  Navigator.pop(context);
                },
                isBackEnable: true,
              ),
            ),
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 3.w, vertical: 1.h),
              child: Text(
                "My Orders",
                textAlign: TextAlign.center,
                style: TextStyle(
                    fontFamily: kFontBold, color: gBlackColor, fontSize: 16.dp),
              ),
            ),
            (showProgress)
                ? Center(
                    child: Padding(
                      padding: EdgeInsets.symmetric(vertical: 30.h),
                      child: buildCircularIndicator(),
                    ),
                  )
                : ordersLists.isEmpty
                    ? Center(
                        child: Padding(
                          padding: EdgeInsets.symmetric(vertical: 30.h),
                          child: Text(
                            "No Data",
                            style: TextStyle(
                                fontFamily: kFontMedium,
                                color: gBlackColor,
                                fontSize: 13.dp),
                          ),
                        ),
                      )
                    : Expanded(
                        child: SingleChildScrollView(
                          child: Column(
                            children: [
                              ListView.builder(
                                scrollDirection: Axis.vertical,
                                physics: const ScrollPhysics(),
                                shrinkWrap: true,
                                itemCount: ordersLists.length,
                                itemBuilder: ((context, index) {
                                  var item = ordersLists[index];
                                  return Padding(
                                    padding: EdgeInsets.symmetric(
                                      vertical: 1.h,
                                    ),
                                    child: buildItems(item),
                                  );
                                }),
                              ),
                            ],
                          ),
                        ),
                      ),
          ],
        ),
      ),
    );
  }

  buildItems(GetTracking item) {
    List<dynamic> productList = jsonDecode(item.productDetails.toString());
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 5.w),
      child: Card(
        color: gWhiteColor,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
        elevation: 4,
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                item.name ?? '',
                style: TextStyle(
                  height: 1.5,
                  fontFamily: kFontBold,
                  fontSize: 15.dp,
                  color: gBlackColor,
                ),
              ),
              Text(
                "${item.houseNo}, ${item.address}.",
                style: TextStyle(
                  height: 2,
                  fontFamily: kFontMedium,
                  fontSize: 14.dp,
                  color: gBlackColor.withOpacity(0.8),
                ),
              ),
              Text(
                item.phone ?? '',
                style: TextStyle(
                  height: 1.5,
                  fontFamily: kFontBook,
                  fontSize: 14.dp,
                  color: gBlackColor.withOpacity(0.8),
                ),
              ),
              SizedBox(height: 1.h),
              ListView.builder(
                shrinkWrap: true, // To prevent infinite height issue
                physics: const NeverScrollableScrollPhysics(),
                itemCount: productList.length,
                itemBuilder: (context, index) {
                  return Padding(
                    padding: EdgeInsets.symmetric(vertical: 0.5.h),
                    child: Row(
                      children: [
                        Text(
                          "${productList[index]['item_qty']}",
                          style: TextStyle(
                            fontFamily: kFontMedium,
                            fontSize: 14.dp,
                            color: gBlackColor,
                          ),
                        ),
                        SizedBox(width: 0.5.w),
                        Text(
                          "x",
                          style: TextStyle(
                            fontFamily: kFontBook,
                            fontSize: 11.dp,
                            color: gBlackColor.withOpacity(0.5),
                          ),
                        ),
                        SizedBox(width: 1.w),
                        Text(
                          productList[index]['item_name'],
                          style: TextStyle(
                            fontFamily: kFontBook,
                            fontSize: 14.dp,
                            color: gBlackColor,
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
              Padding(
                padding: EdgeInsets.symmetric(vertical: 0.5.h),
                child: const Divider(),
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      buildStatusText(
                        " Order Placed on ",
                        DateFormat("dd MMM, hh:mm a").format(item.createdAt!),
                      ),
                      SizedBox(height: 0.5.h),
                      buildStatusText("",
                          item.additionalOrderDetails?.status ?? "",clr: gsecondaryColor),
                    ],
                  ),
                  buildStatusText(
                      "", "\u20B9${item.totalAmount?.toString()}",clr: gBlackColor),
                ],
              ),
              item.additionalOrderDetails == null
                  ? const SizedBox()
                  : Padding(
                      padding: EdgeInsets.symmetric(vertical: 0.5.h),
                      child: const Divider(),
                    ),
              SizedBox(height: 1.h),
              item.additionalOrderDetails == null
                  ? const SizedBox()
                  : Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          item.additionalOrderDetails?.courierName ?? '',
                          style: TextStyle(
                            fontFamily: kFontMedium,
                            fontSize: 14.dp,
                            color: gBlackColor,
                          ),
                        ),
                        SizedBox(
                          height: 6.h,
                          child: FloatingActionButton.extended(
                            onPressed: () async {
                              String googleMapUrl =
                                  "https://shiprocket.co/tracking/${item.additionalOrderDetails?.awbCode ?? ''}";
                              Uri uri = Uri.parse(googleMapUrl);

                              if (await canLaunchUrl(uri)) {
                                await launchUrl(uri,
                                    mode: LaunchMode.externalApplication);
                              } else {
                                AppConfig().showSnackbar(
                                    context, "Could not open Google Maps.",
                                    isError: true);
                              }
                            },
                            backgroundColor: gBlackColor,
                            icon: Icon(
                              Icons.location_on_outlined,
                              color: gWhiteColor,
                              size: 3.5.h,
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(
                                  10), // Reduce border radius
                            ),
                            label: Text(
                              "Track Order",
                              style: TextStyle(
                                fontSize: 15.dp,
                                fontFamily: kFontMedium,
                                color: gWhiteColor,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
            ],
          ),
        ),
      ),
    );
  }

  showItemsList(GetTracking item) {
    return Container(
      margin: EdgeInsets.symmetric(vertical: 1.h, horizontal: 5.w),
      decoration: BoxDecoration(
        color: gWhiteColor,
        borderRadius: BorderRadius.circular(20),
        boxShadow: const [
          BoxShadow(
            color: Colors.black12,
            blurRadius: 5,
            spreadRadius: 1,
          ),
        ],
        border: Border.all(color: gGreyColor.withOpacity(0.5), width: 1),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 3.w, vertical: 1.5.h),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.name ?? '',
                  style: TextStyle(
                    fontFamily: kFontBold,
                    fontSize: 18.dp,
                    color: gBlackColor,
                  ),
                ),
                Text(
                  item.phone ?? '',
                  style: TextStyle(
                    fontFamily: kFontMedium,
                    fontSize: 16.dp,
                    color: gBlackColor,
                  ),
                ),
                item.email == ""
                    ? const SizedBox()
                    : Text(
                        item.email ?? '',
                        style: TextStyle(
                          fontFamily: kFontMedium,
                          fontSize: 14.dp,
                          color: gBlackColor,
                        ),
                      ),
                Text(
                  "${item.houseNo}, ${item.address}.",
                  style: TextStyle(
                    fontFamily: kFontBook,
                    fontSize: 13.dp,
                    color: gBlackColor,
                  ),
                ),
                item.additionalOrderDetails == null
                    ? const SizedBox()
                    : buildStatusText(
                        "Status :", "${item.additionalOrderDetails?.status}"),
                item.additionalOrderDetails == null
                    ? const SizedBox()
                    : buildStatusText("Estimated Delivery Date :",
                        "${item.additionalOrderDetails?.etd}"),
              ],
            ),
          ),
          const Divider(),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              item.productDetails == null
                  ? const SizedBox()
                  : Expanded(
                      child: TextButton.icon(
                        onPressed: () {
                          showProductDialog(context, item.productDetails ?? '');
                        },
                        icon: Icon(
                          Icons.remove_red_eye_outlined,
                          color: gBlackColor,
                          size: 3.h,
                        ),
                        label: Text(
                          "View",
                          style: TextStyle(
                            fontSize: 13.dp,
                            fontFamily: kFontBook,
                            color: gBlackColor,
                          ),
                        ),
                      ),
                    ),
              item.additionalOrderDetails == null
                  ? const SizedBox()
                  : Container(
                      height: 40,
                      width: 1,
                      color: Colors.grey,
                      margin: const EdgeInsets.symmetric(horizontal: 8),
                    ),
              item.additionalOrderDetails == null
                  ? const SizedBox()
                  : Expanded(
                      child: TextButton.icon(
                        onPressed: () async {
                          String googleMapUrl =
                              "https://shiprocket.co/tracking/${item.additionalOrderDetails?.awbCode ?? ''}";
                          Uri uri = Uri.parse(googleMapUrl);

                          if (await canLaunchUrl(uri)) {
                            await launchUrl(uri,
                                mode: LaunchMode.externalApplication);
                          } else {
                            AppConfig().showSnackbar(
                                context, "Could not open Google Maps.",
                                isError: true);
                          }
                        },
                        icon: Icon(
                          Icons.location_on,
                          color: gBlackColor,
                          size: 3.h,
                        ),
                        label: Text(
                          "Track",
                          style: TextStyle(
                            fontSize: 13.dp,
                            fontFamily: kFontBook,
                            color: gBlackColor,
                          ),
                        ),
                      ),
                    ),
            ],
          ),
          SizedBox(height: 1.h),
        ],
      ),
    );
  }

  Widget buildStatusText(String que, String? answer,{Color? clr}) {
    return Visibility(
      visible: answer != null && answer.isNotEmpty,
      child: Row(crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Text(
            que,
            style: TextStyle(
              fontSize: 13.5.dp,
              fontFamily: kFontBook,
              color: clr ?? gBlackColor.withOpacity(0.5),
            ),
          ),
          SizedBox(width: 1.w),
          Text(
            answer ?? "N/A",
            style: TextStyle(
              fontSize: 14.dp,
              fontFamily: kFontMedium,
              color: clr ?? gBlackColor.withOpacity(0.5),
            ),
          ),
        ],
      ),
    );
  }

  void showProductDialog(BuildContext context, String productDetails) {
    List<dynamic> productList = jsonDecode(productDetails);
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text(
            'Product Details',
            style: TextStyle(
              fontSize: 15.dp,
              fontFamily: kFontMedium,
              color: gBlackColor,
            ),
          ),
          content: Container(
            // width: double.maxFinite,
            margin: EdgeInsets.symmetric(vertical: 2.h, horizontal: 0.w),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: gBlackColor.withOpacity(0.3), width: 1),
            ),
            child: DataTable(
              columnSpacing: 5.w,
              headingTextStyle: TextStyle(
                height: 1.3,
                fontFamily: kFontBold,
                color: gBlackColor,
                fontSize: 14.dp,
              ),
              headingRowHeight: 7.h,
              horizontalMargin: 7.w,
              showCheckboxColumn: false,
              columns: const [
                DataColumn(label: Text('Name')),
                DataColumn(label: Text('Qty')),
                DataColumn(label: Text('Weight')),
              ],
              rows: productList.map((product) {
                return DataRow(cells: [
                  DataCell(Text(product['item_name'])),
                  DataCell(Center(child: Text(product['item_qty'].toString()))),
                  DataCell(product['item_weight'] == null
                      ? const SizedBox()
                      : Text(product['item_weight'].toString())),
                ]);
              }).toList(),
            ),
          ),
          actions: [
            ButtonWidget(
              text: "Close",
              onPressed: () {
                Navigator.pop(context);
              },
              isLoading: false,
              buttonWidth: 15.w,
              radius: 10,
            ),
          ],
        );
      },
    );
  }

  final SettingsRepository repository = SettingsRepository(
    apiClient: ApiClient(
      httpClient: http.Client(),
    ),
  );
}
