import 'package:flutter/material.dart';
import 'package:flutter_sizer/flutter_sizer.dart';
import 'package:gwc_customer_web/widgets/iamge_picker_widget/thumbnail_view.dart';
import 'package:provider/provider.dart';

import '../../controllers/providers/shipment_providers.dart';
import '../../model/ship_track_model/shopping_model/child_get_shopping_model.dart';
import '../../utils/responsive_helper.dart';
import '../../widgets/app_bar_widgets/common_app_bar_widget.dart';
import '../../widgets/common_search_bar.dart';
import '../../widgets/constants.dart';
import '../../widgets/hover_wrapper.dart';
import '../../widgets/loading_indicator.dart';
import '../../widgets/no_data.dart';
import 'hover_grid.dart';

class NewShoppingListScreen extends StatefulWidget {
  const NewShoppingListScreen({Key? key}) : super(key: key);

  @override
  State<NewShoppingListScreen> createState() => _NewShoppingListScreenState();
}

class _NewShoppingListScreenState extends State<NewShoppingListScreen> {
  final searchController = TextEditingController(); // category search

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
  void dispose() {
    searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final responsive = ResponsiveHelper(context);
    return Consumer<ShipmentProviders>(builder: (context, provider, _) {
      return Scaffold(
        backgroundColor: backgroundColor,
        appBar: CommonAppBarWidget(
          showLogo: true,
          onBackTap: () => Navigator.pop(context),
        ),
        body: SafeArea(
          child: provider.isLoading(ShipmentLoading.getShipmentItems)
              ? const Center(child: LoadingIndicator())
              : responsive.isDesktop
                  ? buildWebLayout(responsive, provider)
                  : Padding(
                      padding:
                          EdgeInsets.symmetric(horizontal: 3.w, vertical: 1.h),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          SizedBox(height: 1.h),
                          Expanded(
                            child: (provider.shoppingList.isNotEmpty)
                                ? DefaultTabController(
                                    length: provider.shoppingList.keys.length,
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          "Used For : ",
                                          style: TextStyle(
                                            fontFamily: kFontMedium,
                                            color: gTextColor,
                                            fontSize: 12.dp,
                                          ),
                                        ),
                                        SizedBox(height: 1.h),
                                        buildItemList(provider),
                                        SizedBox(height: 2.h),
                                        Expanded(
                                          child: provider.selectedCategory !=
                                                  null
                                              ? shoppingUi(
                                                  responsive,
                                                  provider.shoppingList[provider
                                                      .selectedCategory]!)
                                              : const Center(
                                                  child: Text(
                                                      'Select a category to see items'),
                                                ),
                                        ),
                                      ],
                                    ),
                                  )
                                : const NoData(),
                          ),
                        ],
                      ),
                    ),
        ),
      );
    });
  }

  Widget buildItemList(ShipmentProviders provider) {
    final categories = provider.shoppingList.keys.toList();

    return Container(
      height: 6.5.h, // 🔥 increased height
      padding: EdgeInsets.symmetric(horizontal: 1.w, vertical: 0.8.h),
      decoration: BoxDecoration(
        color: gBgColor,
        borderRadius: BorderRadius.circular(12),
      ),
      child: TabBar(
        isScrollable: true,
        tabAlignment: TabAlignment.start,
        dividerColor: Colors.transparent,

        /// 🔥 PILL INDICATOR
        indicator: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(8),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.08),
              blurRadius: 6,
              offset: const Offset(0, 2),
            ),
          ],
        ),

        /// 🔥 IMPORTANT SPACING FIX
        indicatorPadding:
            EdgeInsets.symmetric(vertical: 0.5.h, horizontal: -3.w),
        labelPadding: EdgeInsets.symmetric(horizontal: 3.w),

        labelColor: gsecondaryColor,
        unselectedLabelColor: gHintTextColor,

        labelStyle: TextStyle(
          fontFamily: fontMedium,
          fontSize: fontSize13,
        ),
        unselectedLabelStyle: TextStyle(
          fontFamily: fontBook,
          fontSize: fontSize11,
        ),

        onTap: (index) {
          provider.selectedCategory = categories[index];
          setState(() {});
        },

        tabs: categories.map((category) {
          return Tab(
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: 1.w, vertical: 0.8.h),
              child: Text(category),
            ),
          );
        }).toList(),
      ),
    );
  }

  shoppingUi(
      ResponsiveHelper responsive, List<ChildGetShoppingModel> shoppingItem) {
    if (shoppingItem.isNotEmpty) {
      return buildShippingList(responsive, shoppingItem);
    } else {
      return const NoData();
    }
  }

  Widget buildShippingList(
      ResponsiveHelper responsive, List<ChildGetShoppingModel> shoppingItem) {
    int crossAxisCount;

    if (responsive.isDesktop) {
      crossAxisCount = 5;
    } else if (responsive.isTablet) {
      crossAxisCount = 4;
    } else {
      crossAxisCount = 3;
    }

    return GridView.builder(
      shrinkWrap: true,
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

        for (final item in shoppingItem) {
          debugPrint(
            "Name: ${item.name} | Thumbnail: ${item.thumbnail}",
          );
        }

        return RepaintBoundary(
          child: _shoppingCard(responsive, item),
        );
      },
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
          borderRadius: BorderRadius.circular(
            responsive.isDesktop ? 32 : 24,
          ),
          side: const BorderSide(
            color: borderColor,
          ),
        ),
        child: Padding(
          padding: EdgeInsets.symmetric(
            horizontal: responsive.isDesktop ? 2.w : 4.w,
            vertical: 2.h,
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
              //           item.thumbnail.toString() != "null" &&
              //           item.thumbnail.toString().isNotEmpty)
              //           ? item.thumbnail.toString()
              //           : "",
              //       fileName: item.name.toString(),
              //       height: responsive.isDesktop ? 6.w : 15.w,
              //       width: responsive.isDesktop ? 6.w : 15.w,
              //       fit: BoxFit.fill,
              //     ),
              //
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
    return Wrap(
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
                  shadowColor: Colors.black.withOpacity(isHover ? 0.5 : 0.1),
                  margin: EdgeInsets.zero,
                  color: gWhiteColor,
                  shape: RoundedRectangleBorder(
                    borderRadius:
                        BorderRadius.circular(responsive.isDesktop ? 32 : 24),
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
                              imageUrl:
                                  shoppingItem[index].thumbnail.toString(),
                              fileName: shoppingItem[index].name.toString(),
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
    );
  }

  Widget buildWebLayout(
      ResponsiveHelper responsive, ShipmentProviders provider) {
    List<String> filteredCategories = provider.shoppingList.keys
        .where((c) =>
            c.toLowerCase().contains(searchController.text.toLowerCase()))
        .toList();

    return SizedBox(
      height: double.infinity, // ✅ FULL HEIGHT
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start, // ✅ START FROM TOP
        children: [
          Expanded(
            flex: 2,
            child: Container(
              height: double.infinity,
              color: gWhiteColor,
              padding: EdgeInsets.symmetric(vertical: 1.h, horizontal: 1.5.w),
              child: Column(
                children: [
                  SizedBox(height: 2.h),
                  CommonSearchBar(
                    controller: searchController,
                    hintText: "Search...",
                    onChanged: (_) => setState(() {}),
                    onClear: () {
                      searchController.clear();
                      setState(() {});
                    },
                  ),
                  SizedBox(height: 3.h),
                  Expanded(
                    child: ListView.separated(
                      itemCount: filteredCategories.length,
                      separatorBuilder: (_, __) => SizedBox(height: 1.h),
                      itemBuilder: (context, index) {
                        String category = filteredCategories[index];
                        bool isSelected = provider.selectedCategory == category;

                        return InkWell(
                          borderRadius: BorderRadius.circular(12),
                          onTap: () {
                            setState(() {
                              provider.selectedCategory = category;
                            });
                          },
                          child: Container(
                            padding: EdgeInsets.symmetric(
                                horizontal: 1.w, vertical: 1.4.h),
                            decoration: BoxDecoration(
                              color: isSelected
                                  ? newDashboardGreenButtonColor
                                      .withOpacity(0.15)
                                  : gWhiteColor,
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Row(
                              children: [
                                Container(
                                  height: 2.5.h,
                                  width: 0.4.w,
                                  color: isSelected
                                      ? newDashboardGreenButtonColor
                                      : Colors.transparent,
                                ),
                                SizedBox(width: 1.w),
                                Expanded(
                                  child: Text(
                                    category,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      fontFamily: kFontMedium,
                                      fontSize:
                                          isSelected ? fontSize13 : fontSize12,
                                      color: isSelected
                                          ? newDashboardGreenButtonColor
                                          : gBlackColor,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ],
              ),
            ),
          ),
          Container(width: 1, color: Colors.grey.withOpacity(0.2)),
          Expanded(
            flex: 7,
            child: Container(
              height: double.infinity,
              color: gBackgroundColor,
              child: provider.selectedCategory != null
                  ? SingleChildScrollView(
                      child: Padding(
                        padding: EdgeInsets.symmetric(
                            horizontal: 2.w, vertical: 2.h),
                        child: shoppingUi(
                          responsive,
                          provider.shoppingList[provider.selectedCategory]!,
                        ),
                      ),
                    )
                  : const Center(
                      child: Text('Select a category to see items'),
                    ),
            ),
          ),
        ],
      ),
    );
  }
}
