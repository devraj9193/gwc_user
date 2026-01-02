import 'package:flutter/material.dart';
import 'package:flutter_sizer/flutter_sizer.dart';
import 'package:http/http.dart' as http;

import '../../model/ship_track_model/shopping_model/child_get_shopping_model.dart';
import '../../model/ship_track_model/shopping_model/get_shopping_model.dart';
import '../../repository/api_service.dart';
import '../../repository/shipping_repository/ship_track_repo.dart';
import '../../services/shipping_service/ship_track_service.dart';
import '../../utils/responsive_helper.dart';
import '../../widgets/button_widget.dart';
import '../../widgets/constants.dart';
import '../../widgets/widgets.dart';
import 'new_shopping_list_screen.dart';

class AllShoppingListItems extends StatefulWidget {
  const AllShoppingListItems({Key? key}) : super(key: key);

  @override
  State<AllShoppingListItems> createState() => _AllShoppingListItemsState();
}

class _AllShoppingListItemsState extends State<AllShoppingListItems> {
  Map<String, List<ChildGetShoppingModel>> shoppingList = {};
  List<ChildGetShoppingModel> lst = [];

  @override
  void initState() {
    super.initState();
    getShoppingList();
  }

  bool showShoppingLoading = false;
  bool isFetchError = false;

  getShoppingList() async {
    setState(() {
      showShoppingLoading = true;
    });

    final result = await ShipTrackService(repository: repository)
        .getShoppingDetailsListService();

    print(result.runtimeType);
    if (result.runtimeType == GetShoppingListModel) {
      print("Shopping List");
      GetShoppingListModel model = result as GetShoppingListModel;
      shoppingList = model.ingredients!;
      if (shoppingList.isNotEmpty) {
        Set<int> seenIds = {};

        model.ingredients?.forEach((key, value) {
          for (var item in value) {
            if (!seenIds.contains(item.id)) {
              lst.add(item);
              seenIds.add(item.id ?? 0);
            }
          }
        });
      }

      setState(() {
        showShoppingLoading = false;
      });
    } else {
      setState(() {
        showShoppingLoading = false;
        isFetchError = true;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final responsive = ResponsiveHelper(context);

    return Scaffold(
      backgroundColor: profileBackGroundColor,
      body: SafeArea(
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 3.w, vertical: 1.h),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              buildAppBar(
                () {
                  Navigator.pop(context);
                },
                showChild: true,
                showLogo: false,
                child: Text(
                  "Shopping",
                  style: TextStyle(
                      fontFamily: kFontMedium,
                      color: gBlackColor,
                      fontSize: 15.dp),
                ),
                customAction: true,
                actions: [
                  ButtonWidget(
                    text: "Meal Item wise",
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const NewShoppingListScreen(),
                        ),
                      );
                    },
                    isLoading: false,
                    buttonWidth: responsive.isMobile ? 25.w : 12.w,
                    radius: 8,
                  ),
                ],
              ),
              Expanded(
                child: (showShoppingLoading)
                    ? buildCircularIndicator()
                    : lst.isNotEmpty
                        ? buildShippingList(lst)
                        : const Center(
                            child: Text('No Data'),
                          ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  buildShippingList(List<ChildGetShoppingModel> shoppingItem) {
    final responsive = ResponsiveHelper(context);

    return Padding(
      padding: EdgeInsets.only(left: 0.w, top: 2.h, right: 0.w),
      child: GridView.builder(
          scrollDirection: Axis.vertical,
          physics: const ScrollPhysics(),
          shrinkWrap: true,
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            mainAxisSpacing: 20,
            crossAxisSpacing: 0,
            crossAxisCount: responsive.isMobile ? 2 : 3,
            mainAxisExtent: 35.h,
            // childAspectRatio: MediaQuery.of(context).size.width /
            //     (MediaQuery.of(context).size.height / 1.4),
          ),
          // gridDelegate:SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 4),
          itemCount: shoppingItem.length,
          itemBuilder: (context, index) {
            print("image : ${shoppingItem[index].thumbnail}");
            return InkWell(
              onTap: () {},
              child: Container(
                padding: EdgeInsets.symmetric(horizontal: 3.w, vertical: 1.h),
                margin: EdgeInsets.symmetric(horizontal: 3.w, vertical: 0.h),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(15),
                  color: gWhiteColor,
                  // border: Border.all(
                  //     color: eUser().buttonBorderColor,
                  //     width: eUser().buttonBorderWidth
                  // ),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.grey.withOpacity(0.3),
                      blurRadius: 10,
                      offset: const Offset(4, 5),
                    ),
                  ],
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Container(
                      height: 20.h,
                      padding: const EdgeInsets.all(5),
                      decoration: const BoxDecoration(
                        color: profileBackGroundColor,
                        shape: BoxShape.circle,
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black12,
                            blurRadius: 10,
                            spreadRadius: 2,
                          ),
                        ],
                      ),
                      child: Container(
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          image: DecorationImage(
                            image: NetworkImage(
                              shoppingItem[index].thumbnail.toString(),
                            ),
                          ),
                        ),
                      ),
                    ),
                    // Padding(
                    //   padding: EdgeInsets.symmetric(vertical: 1.h),
                    //   child: ImageNetwork(
                    //     image: shoppingItem[index].thumbnail.toString(),
                    //     height: 100,
                    //     width: 100,
                    //     duration: 1500,
                    //     curve: Curves.easeIn,
                    //     onPointer: true,
                    //     debugPrint: false,
                    //     fullScreen: false,
                    //     fitAndroidIos: BoxFit.cover,
                    //     fitWeb: BoxFitWeb.contain,
                    //     borderRadius: BorderRadius.circular(10),
                    //     onLoading: const CircularProgressIndicator(
                    //       color: Colors.indigoAccent,
                    //     ),
                    //     onError: const Icon(
                    //       Icons.error,
                    //       color: Colors.red,
                    //     ),
                    //     onTap: () {
                    //       debugPrint("©gabriel_patrick_souza");
                    //     },
                    //   ),
                    // ),
                    SizedBox(height: 2.h),
                    Text(
                      "${shoppingItem[index].name}",
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontFamily: kFontMedium,
                        color: gTextColor,
                        fontSize: 12.dp,
                      ),
                    ),
                  ],
                ),
              ),
            );
            //   Container(
            //   padding: EdgeInsets.symmetric(vertical: 2.h),
            //   decoration: BoxDecoration(
            //     color: gWhiteColor,
            //     borderRadius: BorderRadius.circular(10),
            //     boxShadow: [
            //       BoxShadow(
            //         color: Colors.grey.withOpacity(0.3),
            //         blurRadius: 5,
            //         offset: const Offset(3, 8),
            //       ),
            //     ],
            //   ),
            //   child: Column(mainAxisAlignment: MainAxisAlignment.center,
            //     children: [
            //       Container(color: gsecondaryColor,
            //         child: ImageNetwork(
            //           image: shoppingItem[index].thumbnail.toString(),
            //           height: 15.h,
            //           width: 30.w,
            //           fitAndroidIos: BoxFit.contain,
            //           fitWeb: BoxFitWeb.contain,
            //           onLoading: const CircularProgressIndicator(
            //             color: Colors.indigoAccent,
            //           ),
            //           onError: Image.asset(
            //               "assets/images/placeholder.png"),
            //           onTap: () {
            //             debugPrint("©gabriel_patrick_souza");
            //           },
            //         ),
            //       ),
            //       SizedBox(height: 1.5.h),
            //       Text(
            //         "${shoppingItem[index].name}",
            //         textAlign: TextAlign.center,
            //         style: TextStyle(
            //           fontSize: 13.dp,
            //           fontFamily: "GothamMedium",
            //           color: gTextColor,
            //         ),
            //       ),
            //       // SizedBox(height: 0.5.h),
            //       // Padding(
            //       //   padding: EdgeInsets.only(left: 5.w),
            //       //   child: RichText(
            //       //     textAlign: TextAlign.center,
            //       //     text: TextSpan(children: [
            //       //       TextSpan(
            //       //         text: "Used for : ",
            //       //         style: TextStyle(
            //       //           fontFamily: kFontBook,
            //       //           color: gHintTextColor,
            //       //           fontSize: 8.sp,
            //       //         ),
            //       //       ),
            //       //       TextSpan(
            //       //         text:
            //       //             "${shoppingList[index].ingredients?.childIngredientCategory?.name}",
            //       //         style: TextStyle(
            //       //           fontFamily: "GothamMedium",
            //       //           color: gHintTextColor,
            //       //           fontSize: 8.sp,
            //       //         ),
            //       //       ),
            //       //     ]),
            //       //   ),
            //       // ),
            //       // Center(
            //       //   child: Row(
            //       //     children: [
            //       //       Text(
            //       //         "Used for : ",
            //       //         style: TextStyle(
            //       //             fontFamily: "GothamMedium",
            //       //             color: gTextColor,
            //       //             fontSize: 8.sp),
            //       //       ),
            //       //       Text(
            //       //         "${shoppingList[index].ingredients?.childIngredientCategory?.name}" ??
            //       //             "2 minutes ago",
            //       //         style: TextStyle(
            //       //             height: 1.3,
            //       //             fontFamily: kFontBook,
            //       //             color: eUser().mainHeadingColor,
            //       //             fontSize: bottomSheetSubHeadingSFontSize),
            //       //       ),
            //       //     ],
            //       //   ),
            //       // ),
            //     ],
            //   ),
            // );
          }),
    );
  }

  final ShipTrackRepository repository = ShipTrackRepository(
    apiClient: ApiClient(
      httpClient: http.Client(),
    ),
  );
}
