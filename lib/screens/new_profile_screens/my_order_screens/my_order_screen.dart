
import 'package:gwc_customer_web/utils/responsive_helper.dart';
import 'package:gwc_customer_web/widgets/loading_indicator.dart';
import 'package:intl/intl.dart';
import 'package:flutter/material.dart';
import 'package:flutter_sizer/flutter_sizer.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../controllers/providers/profile_provider.dart';
import '../../../model/tracking_model/get_tracking_model.dart';
import '../../../utils/app_config.dart';
import '../../../utils/common_utils.dart';
import '../../../utils/opacity_to_alpha.dart';
import '../../../widgets/app_bar_widgets/common_app_bar_widget.dart';
import '../../../widgets/common_divider.dart';
import '../../../widgets/constants.dart';

class MyOrderScreen extends StatefulWidget {
  final bool isWeb;
  const MyOrderScreen({Key? key, this.isWeb = false}) : super(key: key);

  @override
  State<MyOrderScreen> createState() => _MyOrderScreenState();
}

class _MyOrderScreenState extends State<MyOrderScreen> {
  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      final provider = context.read<ProfileProvider>();
      provider.fetchMyOrders(context);
    });
  }

  @override
  Widget build(BuildContext context) {
    final responsive = ResponsiveHelper(context);
    final provider = context.watch<ProfileProvider>();

    return widget.isWeb
        ? mainView(responsive, provider)
        : Scaffold(
            backgroundColor: gWhiteColor,
            appBar: CommonAppBarWidget(
              showLogo: true,
              onBackTap: () => Navigator.pop(context),
            ),
            body: mainView(responsive, provider));
  }

  bool isExpanded = false;
  int expandedIndex = 0;

  mainView(ResponsiveHelper responsive, ProfileProvider provider) {
    final filteredList = provider.ordersLists;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
       if(widget.isWeb) SizedBox(height: 2.h),
        Padding(
          padding: EdgeInsets.only(left: 3.w, right: 3.w, top: 2.h),
          child: Text(
            "My Orders",
            textAlign: TextAlign.center,
            style: TextStyle(
                fontFamily: kFontBold, color: gBlackColor, fontSize: 16.dp),
          ),
        ),
        (provider.isLoading(ProfileLoading.myOrders))
            ? const Expanded(child: Center(child: LoadingIndicator()))
            : provider.ordersLists.isEmpty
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
                    child: ListView.builder(
                      scrollDirection: Axis.vertical,
                      padding:
                          EdgeInsets.symmetric(horizontal: 3.w, vertical: 2.h),
                      physics: const ScrollPhysics(),
                      shrinkWrap: true,
                      itemCount: filteredList.length,
                      itemBuilder: (context, index) {
                        var item = filteredList[index];

                        return OrderCard(
                          order: item,
                          isExpanded: expandedIndex == index,
                          onTap: () {
                            setState(() {
                              expandedIndex =
                                  expandedIndex == index ? -1 : index;
                            });
                          },
                        );
                      },
                    ),
                  ),
      ],
    );
  }
}

class OrderCard extends StatelessWidget {
  final GetTracking order;
  final bool isExpanded;
  final VoidCallback onTap;

  const OrderCard({
    Key? key,
    required this.order,
    required this.isExpanded,
    required this.onTap,
  }) : super(key: key);

  String formatDate(DateTime? date) {
    if (date == null) return "-";
    return DateFormat("dd MMM, hh:mm a").format(date);
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 20),
      decoration: BoxDecoration(
        color: gBgColor,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        children: [
          /// 🔴 HEADER (CLICKABLE)
          InkWell(
            onTap: onTap,
            borderRadius: BorderRadius.vertical(
              top: const Radius.circular(16),
              bottom: isExpanded ? Radius.zero : const Radius.circular(16),
            ),
            child: Container(
              padding: EdgeInsets.symmetric(horizontal: 16, vertical: 1.5.h),
              decoration: BoxDecoration(
                color: order.additionalOrderDetails?.status != "DELIVERED"
                    ? gsecondaryColor
                    : gBlackColor,
                borderRadius: BorderRadius.vertical(
                  top: const Radius.circular(16),
                  bottom: isExpanded ? Radius.zero : const Radius.circular(16),
                ),
              ),
              child: Row(
                children: [
                  Icon(Icons.inventory, size: 2.5.h, color: gWhiteColor),
                  SizedBox(width: 1.w),

                  /// ORDER ID
                  Expanded(
                    child: Text(
                      SafeString.value(order.cfOrderId ?? ''),
                      style: TextStyle(
                        color: gWhiteColor,
                        fontFamily: fontMedium,
                        fontSize: fontSize13,
                      ),
                    ),
                  ),

                  /// STATUS
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: gWhiteColor.withAlpha(120),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      order.additionalOrderDetails?.status ?? "",
                      style: TextStyle(
                        color: gWhiteColor,
                        fontSize: fontSize07,
                        fontFamily: fontMedium,
                      ),
                    ),
                  ),

                  SizedBox(width: 1.w),

                  /// 🔽 ICON
                  Icon(
                    isExpanded
                        ? Icons.keyboard_arrow_up
                        : Icons.keyboard_arrow_down,
                    color: gWhiteColor,
                  ),
                ],
              ),
            ),
          ),

          /// 🔥 EXPAND CONTENT
          AnimatedCrossFade(
            duration: const Duration(milliseconds: 300),
            crossFadeState: isExpanded
                ? CrossFadeState.showFirst
                : CrossFadeState.showSecond,

            /// EXPANDED
            firstChild: Column(
              children: [
                SizedBox(height: 2.h),
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: 1.5.w),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      /// 🟢 LEFT - ORDER ITEMS
                      Expanded(
                        child: Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: gWhiteColor,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Column(
                            children: order.productDetails != null &&
                                    order.productDetails!.isNotEmpty
                                ? List.generate(order.productDetails!.length,
                                    (index) {
                                    final item = order.productDetails![index];

                                    return Column(
                                      children: [
                                        ItemTile(
                                          title: (() {
                                            String name =
                                                item.itemName.toString();
                                            String servings =
                                                item.itemWeight?.toString() ??
                                                    '';
                                            List<String> parts = [
                                              name,
                                              if (servings.isNotEmpty) servings
                                            ];
                                            return parts.join(' | ');
                                          })(),
                                          subtitle:
                                              "${item.itemQty ?? 0} unit • ₹${item.itemPrice ?? 0}",
                                        ),

                                        /// 🔥 Divider (not for last item)
                                        if (index !=
                                            order.productDetails!.length - 1)
                                          const CommonDivider(
                                              verticalMargin: 2, opacity: 0.3)
                                      ],
                                    );
                                  })
                                : [
                                    const Text("No items"),
                                  ],
                          ),
                        ),
                      ),
                      SizedBox(width: 1.5.w),
                      /// 🔵 RIGHT SIDE
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            /// 📍 ADDRESS
                            Container(
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color: gWhiteColor,
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      Icon(Icons.location_on_outlined,
                                          color: gsecondaryColor, size: 2.h),
                                      SizedBox(width: 0.5.w),
                                      Text(
                                        "SENT TO",
                                        style: TextStyle(
                                          fontSize: fontSize08,
                                          color: gGreyColor,
                                          fontFamily: fontBook,
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    "${order.name}, ${order.houseNo}, ${order.address}, ${order.city}, ${order.state}, ${order.country} - ${order.pincode}.",
                                    style: TextStyle(
                                      fontSize: fontSize11,
                                      color: gBlackColor,
                                      fontFamily: fontMedium,
                                    ),
                                  ),
                                ],
                              ),
                            ),

                            const SizedBox(height: 10),

                            /// 💰 TOTAL + DATE
                            Container(
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color: const Color(0xFF0B1B33),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Row(
                                children: [
                                  Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        "CREATED",
                                        style: TextStyle(
                                          color: gWhiteColor.withAlpha(
                                              AlphaHelper.fromOpacity(0.6)),
                                          fontSize: fontSize07,
                                          fontFamily: fontBook,
                                        ),
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                                        DateFormat("dd MMM, hh:mm a")
                                            .format(order.createdAt!),
                                        style: TextStyle(
                                          color: gWhiteColor,
                                          fontSize: fontSize12,
                                          fontFamily: fontBold,
                                        ),
                                      ),
                                    ],
                                  ),
                                  const Spacer(),
                                  Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        "TOTAL PAID",
                                        style: TextStyle(
                                          color: gWhiteColor.withAlpha(
                                              AlphaHelper.fromOpacity(0.6)),
                                          fontSize: fontSize07,
                                          fontFamily: fontBook,
                                        ),
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                                        "₹${order.totalAmount ?? "0"}",
                                        style: TextStyle(
                                          color: gWhiteColor,
                                          fontSize: fontSize12,
                                          fontFamily: fontBold,
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      )
                    ],
                  ),
                ),
                SizedBox(height: 1.h),
                order.additionalOrderDetails == null
                    ? const SizedBox()
                    : Padding(
                        padding:
                            EdgeInsets.only(left: 2.w, right: 2.w, bottom: 2.h),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.center,
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              order.additionalOrderDetails?.courierName ?? '',
                              style: TextStyle(
                                fontFamily: kFontMedium,
                                fontSize: 14.dp,
                                color: gBlackColor,
                              ),
                            ),
                            SizedBox(
                              height: 5.h,
                              child: FloatingActionButton.extended(
                                onPressed: () async {
                                  String googleMapUrl =
                                      "https://shiprocket.co/tracking/${order.additionalOrderDetails?.awbCode ?? ''}";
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
                                  size: 2.5.h,
                                ),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(
                                      10), // Reduce border radius
                                ),
                                label: Text(
                                  "Track Order",
                                  style: TextStyle(
                                    fontSize: fontSize12,
                                    fontFamily: kFontMedium,
                                    color: gWhiteColor,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
              ],
            ),

            /// COLLAPSED
            secondChild: Padding(
              padding: const EdgeInsets.all(12),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      "${order.productDetails?.length ?? 0} items",
                      style: TextStyle(color: gGreyColor),
                    ),
                  ),
                  Text(
                    "₹${order.totalAmount}",
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: gBlackColor,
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
}

class ItemTile extends StatelessWidget {
  final String title;
  final String subtitle;

  const ItemTile({
    Key? key,
    required this.title,
    required this.subtitle,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(6),
          decoration: BoxDecoration(
            color: gGreyColor.withAlpha(AlphaHelper.fromOpacity(0.15)),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(
            Icons.shopping_bag,
            size: 2.5.h,
            color: gGreyColor,
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: fontSize12,
                  fontFamily: kFontMedium,
                  color: gBlackColor,
                ),
              ),
              Text(
                subtitle,
                style: TextStyle(
                  fontSize: fontSize10,
                  fontFamily: kFontMedium,
                  color: gGreyColor,
                ),
              ),
            ],
          ),
        )
      ],
    );
  }
}
