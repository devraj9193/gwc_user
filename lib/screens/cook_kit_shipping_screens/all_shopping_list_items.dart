import 'package:flutter/material.dart';
import 'package:flutter_sizer/flutter_sizer.dart';
import 'package:gwc_customer_web/widgets/loading_indicator.dart';
import 'package:gwc_customer_web/widgets/no_data.dart';
import 'package:provider/provider.dart';

import '../../controllers/providers/shipment_providers.dart';
import '../../model/ship_track_model/shopping_model/child_get_shopping_model.dart';
import '../../utils/navigation_helper.dart';
import '../../utils/responsive_helper.dart';
import '../../widgets/app_bar_widgets/common_app_bar_widget.dart';
import '../../widgets/button_widget.dart';
import '../../widgets/constants.dart';
import '../../widgets/hover_wrapper.dart';
import '../../widgets/iamge_picker_widget/thumbnail_view.dart';
import 'hover_grid.dart';
import 'new_shopping_list_screen.dart';

class AllShoppingListItems extends StatefulWidget {
  const AllShoppingListItems({Key? key}) : super(key: key);

  @override
  State<AllShoppingListItems> createState() => _AllShoppingListItemsState();
}

class _AllShoppingListItemsState extends State<AllShoppingListItems> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        context.read<ShipmentProviders>().getShipmentItems(context);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final responsive = ResponsiveHelper(context);

    return Consumer<ShipmentProviders>(builder: (context, provider, _) {
      return Scaffold(
        backgroundColor: gBgColor,
        appBar: CommonAppBarWidget(
          showLogo: true,
          onBackTap: () => Navigator.pop(context),
          customAction: Padding(
            padding: EdgeInsets.only(right: 2.w),
            child: ButtonWidget(
              text: "Meal Item wise",
              onPressed: () {
                NavigationHelper.push(context, const NewShoppingListScreen());
              },
              isLoading: false,
              radius: 8,
            ),
          ),
        ),
        body: SafeArea(
          child: Consumer<ShipmentProviders>(builder: (context, provider, _) {
            if (provider.isLoading(ShipmentLoading.getShipmentItems)) {
              return const LoadingIndicator();
            }

            if (provider.lst.isEmpty) {
              return const NoData();
            }

            int crossAxisCount;

            if (responsive.isDesktop) {
              crossAxisCount = 6;
            } else if (responsive.isTablet) {
              crossAxisCount = 4;
            } else {
              crossAxisCount = 3;
            }

            return CustomScrollView(
              slivers: [
                SliverPadding(
                  padding: EdgeInsets.symmetric(
                    horizontal: responsive.isDesktop ? 2.w : 3.w,
                    vertical: 2.h,
                  ),
                  sliver: SliverGrid(
                    gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: crossAxisCount,
                      crossAxisSpacing: 12,
                      mainAxisSpacing: 12,
                      mainAxisExtent: responsive.isDesktop
                          ? 180
                          : responsive.isTablet
                              ? 170
                              : 150,
                    ),
                    delegate: SliverChildBuilderDelegate(
                      (context, index) {
                        final item = provider.lst[index];
                        return RepaintBoundary(
                          child: _shoppingCard(responsive, item),
                        );
                      },
                      childCount: provider.lst.length,
                    ),
                  ),
                ),
              ],
            );
          }),
        ),
      );
    });
  }

  Widget buildShippingList(
      ResponsiveHelper responsive, List<ChildGetShoppingModel> shoppingItem) {
    int crossAxisCount;

    if (responsive.isDesktop) {
      crossAxisCount = 6;
    } else if (responsive.isTablet) {
      crossAxisCount = 4;
    } else {
      crossAxisCount = 3;
    }

    return SingleChildScrollView(
      physics: const AlwaysScrollableScrollPhysics(),
      child: GridView.builder(
        shrinkWrap: true, // 🔥 Important when inside SingleChildScrollView
        physics:
            const NeverScrollableScrollPhysics(), // 🔥 Disable internal scroll
        padding: EdgeInsets.symmetric(
            horizontal: responsive.isDesktop ? 2.w : 3.w, vertical: 2.h),
        itemCount: shoppingItem.length,
        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: crossAxisCount,
          crossAxisSpacing: 12,
          mainAxisSpacing: 12,
          mainAxisExtent: responsive.isDesktop
              ? 180
              : responsive.isTablet
                  ? 170
                  : 150,
        ),
        itemBuilder: (context, index) {
          final item = shoppingItem[index];
          return RepaintBoundary(child: _shoppingCard(responsive, item));
        },
      ),
    );
  }

  Widget _shoppingCard(
      ResponsiveHelper responsive, ChildGetShoppingModel item) {
    return HoverCard(
      child: Card(
        elevation: 3,
        margin: EdgeInsets.zero,
        color: gWhiteColor,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(responsive.isDesktop ? 32 : 24),
          side: const BorderSide(color: borderColor),
        ),
        child: Padding(
          padding: EdgeInsets.symmetric(
            horizontal: responsive.isDesktop ? 2.w : 4.w,
            vertical: 1.h,
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // Container(
              //   padding: const EdgeInsets.all(6),
              //   decoration: BoxDecoration(
              //     color: gWhiteColor,
              //     shape: BoxShape.circle,
              //     boxShadow: [
              //       BoxShadow(
              //         color: Colors.black.withOpacity(.08),
              //         blurRadius: 6,
              //         offset: const Offset(0, 3),
              //       ),
              //     ],
              //   ),
              //   child: ClipOval(
              //     child: ThumbnailView(
              //       context: context,
              //       imageUrl: (item.thumbnail != null &&
              //               item.thumbnail.toString() != "null" &&
              //               item.thumbnail.toString().isNotEmpty)
              //           ? item.thumbnail.toString()
              //           : "",
              //       fileName: item.name.toString(),
              //       height: responsive.isDesktop ? 6.w : 15.w,
              //       width: responsive.isDesktop ? 6.w : 15.w,
              //       fit: BoxFit.fill,
              //     ),
              //   ),
              // ),
              // SizedBox(height: 1.5.h),
              Text(
                item.name ?? '',
                textAlign: TextAlign.center,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontFamily: kFontMedium,
                  color: gTextColor,
                  fontSize: 12.dp,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget buildShippingLists(
      ResponsiveHelper responsive, List<ChildGetShoppingModel> shoppingItem) {
    return SingleChildScrollView(
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 3.w, vertical: 2.h),
        child: Center(
          child: Wrap(
            spacing: responsive.isDesktop ? 1.w : 3.w,
            runSpacing: 2.h,
            children: List.generate(shoppingItem.length, (index) {
              return HoverWrapper(
                onTap: () {},
                builder: (isHover) {
                  return AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    transform: Matrix4.identity()
                      ..translate(0.0, isHover ? -6.0 : 0.0)
                      ..scale(isHover ? 1.03 : 1.0),
                    child: InkWell(
                      borderRadius: BorderRadius.circular(20),
                      onTap: () {},

                      /// 🔥 REMOVE ALL MATERIAL OVERLAY COLORS
                      hoverColor: Colors.transparent,
                      splashColor: Colors.transparent,
                      highlightColor: Colors.transparent,
                      child: Card(
                        elevation: isHover ? 8 : 3,
                        shadowColor:
                            Colors.black.withOpacity(isHover ? 0.5 : 0.1),
                        margin: EdgeInsets.zero,
                        color: gWhiteColor,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(
                              responsive.isDesktop ? 32 : 24),
                          side: const BorderSide(color: borderColor),
                        ),
                        child: Padding(
                          padding: EdgeInsets.symmetric(
                              horizontal: responsive.isDesktop ? 3.w : 5.w,
                              vertical: 3.h),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              /// IMAGE
                              Container(
                                padding: const EdgeInsets.all(6),
                                decoration: BoxDecoration(
                                  color: gWhiteColor,
                                  shape: BoxShape.circle,
                                  boxShadow: [
                                    BoxShadow(
                                      color: Colors.black
                                          .withOpacity(isHover ? 0.2 : 0.1),
                                      blurRadius: isHover ? 10 : 5,
                                      spreadRadius: 2,
                                      offset: const Offset(2, 3),
                                    ),
                                  ],
                                ),
                                child: ClipOval(
                                  child: ThumbnailView(
                                    context: context,
                                    imageUrl: (shoppingItem[index].thumbnail !=
                                                null &&
                                            shoppingItem[index]
                                                .thumbnail
                                                .toString()
                                                .isNotEmpty)
                                        ? shoppingItem[index]
                                            .thumbnail
                                            .toString()
                                        : "",
                                    fileName:
                                        shoppingItem[index].name.toString(),
                                    height: responsive.isDesktop ? 6.w : 15.w,
                                    width: responsive.isDesktop ? 6.w : 15.w,
                                    fit: BoxFit.fill,
                                  ),
                                ),
                              ),

                              SizedBox(height: 3.h),

                              /// TEXT
                              Text(
                                "${shoppingItem[index].name}",
                                textAlign: TextAlign.center,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontFamily: kFontMedium,
                                  color: isHover ? gBlackColor : gTextColor,
                                  fontSize: 12.dp,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  );
                },
              );
            }),
          ),
        ),
      ),
    );
  }

  // buildShippingLists(List<ChildGetShoppingModel> shoppingItem) {
  //   final responsive = ResponsiveHelper(context);
  //
  //   return Padding(
  //     padding: EdgeInsets.only(left: 0.w, top: 2.h, right: 0.w),
  //     child: GridView.builder(
  //         scrollDirection: Axis.vertical,
  //         physics: const ScrollPhysics(),
  //         shrinkWrap: true,
  //         gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
  //           mainAxisSpacing: 20,
  //           crossAxisSpacing: 0,
  //           crossAxisCount: responsive.isMobile ? 2 : 3,
  //           mainAxisExtent: 35.h,
  //           // childAspectRatio: MediaQuery.of(context).size.width /
  //           //     (MediaQuery.of(context).size.height / 1.4),
  //         ),
  //         // gridDelegate:SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 4),
  //         itemCount: shoppingItem.length,
  //         itemBuilder: (context, index) {
  //           print("image : ${shoppingItem[index].thumbnail}");
  //           return InkWell(
  //             onTap: () {},
  //             child: Container(
  //               padding: EdgeInsets.symmetric(horizontal: 3.w, vertical: 1.h),
  //               margin: EdgeInsets.symmetric(horizontal: 3.w, vertical: 0.h),
  //               decoration: BoxDecoration(
  //                 borderRadius: BorderRadius.circular(15),
  //                 color: gWhiteColor,
  //                 // border: Border.all(
  //                 //     color: eUser().buttonBorderColor,
  //                 //     width: eUser().buttonBorderWidth
  //                 // ),
  //                 boxShadow: [
  //                   BoxShadow(
  //                     color: Colors.grey.withOpacity(0.3),
  //                     blurRadius: 10,
  //                     offset: const Offset(4, 5),
  //                   ),
  //                 ],
  //               ),
  //               child: Column(
  //                 mainAxisAlignment: MainAxisAlignment.center,
  //                 children: [
  //                   Container(
  //                     height: 20.h,
  //                     padding: const EdgeInsets.all(5),
  //                     decoration: const BoxDecoration(
  //                       color: profileBackGroundColor,
  //                       shape: BoxShape.circle,
  //                       boxShadow: [
  //                         BoxShadow(
  //                           color: Colors.black12,
  //                           blurRadius: 10,
  //                           spreadRadius: 2,
  //                         ),
  //                       ],
  //                     ),
  //                     child: Container(
  //                       decoration: BoxDecoration(
  //                         shape: BoxShape.circle,
  //                         image: DecorationImage(
  //                           image: NetworkImage(
  //                             shoppingItem[index].thumbnail.toString(),
  //                           ),
  //                         ),
  //                       ),
  //                     ),
  //                   ),
  //                   // Padding(
  //                   //   padding: EdgeInsets.symmetric(vertical: 1.h),
  //                   //   child: ImageNetwork(
  //                   //     image: shoppingItem[index].thumbnail.toString(),
  //                   //     height: 100,
  //                   //     width: 100,
  //                   //     duration: 1500,
  //                   //     curve: Curves.easeIn,
  //                   //     onPointer: true,
  //                   //     debugPrint: false,
  //                   //     fullScreen: false,
  //                   //     fitAndroidIos: BoxFit.cover,
  //                   //     fitWeb: BoxFitWeb.contain,
  //                   //     borderRadius: BorderRadius.circular(10),
  //                   //     onLoading: const CircularProgressIndicator(
  //                   //       color: Colors.indigoAccent,
  //                   //     ),
  //                   //     onError: const Icon(
  //                   //       Icons.error,
  //                   //       color: Colors.red,
  //                   //     ),
  //                   //     onTap: () {
  //                   //       debugPrint("©gabriel_patrick_souza");
  //                   //     },
  //                   //   ),
  //                   // ),
  //                   SizedBox(height: 2.h),
  //                   Text(
  //                     "${shoppingItem[index].name}",
  //                     textAlign: TextAlign.center,
  //                     style: TextStyle(
  //                       fontFamily: kFontMedium,
  //                       color: gTextColor,
  //                       fontSize: 12.dp,
  //                     ),
  //                   ),
  //                 ],
  //               ),
  //             ),
  //           );
  //           //   Container(
  //           //   padding: EdgeInsets.symmetric(vertical: 2.h),
  //           //   decoration: BoxDecoration(
  //           //     color: gWhiteColor,
  //           //     borderRadius: BorderRadius.circular(10),
  //           //     boxShadow: [
  //           //       BoxShadow(
  //           //         color: Colors.grey.withOpacity(0.3),
  //           //         blurRadius: 5,
  //           //         offset: const Offset(3, 8),
  //           //       ),
  //           //     ],
  //           //   ),
  //           //   child: Column(mainAxisAlignment: MainAxisAlignment.center,
  //           //     children: [
  //           //       Container(color: gsecondaryColor,
  //           //         child: ImageNetwork(
  //           //           image: shoppingItem[index].thumbnail.toString(),
  //           //           height: 15.h,
  //           //           width: 30.w,
  //           //           fitAndroidIos: BoxFit.contain,
  //           //           fitWeb: BoxFitWeb.contain,
  //           //           onLoading: const CircularProgressIndicator(
  //           //             color: Colors.indigoAccent,
  //           //           ),
  //           //           onError: Image.asset(
  //           //               "assets/images/placeholder.png"),
  //           //           onTap: () {
  //           //             debugPrint("©gabriel_patrick_souza");
  //           //           },
  //           //         ),
  //           //       ),
  //           //       SizedBox(height: 1.5.h),
  //           //       Text(
  //           //         "${shoppingItem[index].name}",
  //           //         textAlign: TextAlign.center,
  //           //         style: TextStyle(
  //           //           fontSize: 13.dp,
  //           //           fontFamily: "GothamMedium",
  //           //           color: gTextColor,
  //           //         ),
  //           //       ),
  //           //       // SizedBox(height: 0.5.h),
  //           //       // Padding(
  //           //       //   padding: EdgeInsets.only(left: 5.w),
  //           //       //   child: RichText(
  //           //       //     textAlign: TextAlign.center,
  //           //       //     text: TextSpan(children: [
  //           //       //       TextSpan(
  //           //       //         text: "Used for : ",
  //           //       //         style: TextStyle(
  //           //       //           fontFamily: kFontBook,
  //           //       //           color: gHintTextColor,
  //           //       //           fontSize: 8.sp,
  //           //       //         ),
  //           //       //       ),
  //           //       //       TextSpan(
  //           //       //         text:
  //           //       //             "${shoppingList[index].ingredients?.childIngredientCategory?.name}",
  //           //       //         style: TextStyle(
  //           //       //           fontFamily: "GothamMedium",
  //           //       //           color: gHintTextColor,
  //           //       //           fontSize: 8.sp,
  //           //       //         ),
  //           //       //       ),
  //           //       //     ]),
  //           //       //   ),
  //           //       // ),
  //           //       // Center(
  //           //       //   child: Row(
  //           //       //     children: [
  //           //       //       Text(
  //           //       //         "Used for : ",
  //           //       //         style: TextStyle(
  //           //       //             fontFamily: "GothamMedium",
  //           //       //             color: gTextColor,
  //           //       //             fontSize: 8.sp),
  //           //       //       ),
  //           //       //       Text(
  //           //       //         "${shoppingList[index].ingredients?.childIngredientCategory?.name}" ??
  //           //       //             "2 minutes ago",
  //           //       //         style: TextStyle(
  //           //       //             height: 1.3,
  //           //       //             fontFamily: kFontBook,
  //           //       //             color: eUser().mainHeadingColor,
  //           //       //             fontSize: bottomSheetSubHeadingSFontSize),
  //           //       //       ),
  //           //       //     ],
  //           //       //   ),
  //           //       // ),
  //           //     ],
  //           //   ),
  //           // );
  //         }),
  //   );
  // }
}
