import 'package:flutter/material.dart';
import 'package:flutter_sizer/flutter_sizer.dart';
import 'package:gwc_customer_web/widgets/constants.dart';
import 'package:gwc_customer_web/widgets/widgets.dart';

import '../../../model/combined_meal_model/meal_slot_model.dart';

class MealDetailScreen extends StatelessWidget {
  final MealSlot item;

  const MealDetailScreen({Key? key, required this.item}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFF784F),
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: EdgeInsets.symmetric(vertical: 1.h, horizontal: 3.w),
              child: buildAppBar(
                () => Navigator.pop(context),
                backIconColor: true,
                showLogo: false,
              ),
            ),
            Center(
              child: Padding(
                padding: EdgeInsets.symmetric(vertical: 4.h),
                child: Image(
                  height: 30.h,
                  image: AssetImage(item.itemPhoto.toString()),
                  fit: BoxFit.cover,
                ),
              ),
            ),
            Expanded(
              child: Container(
                padding: const EdgeInsets.all(20),
                decoration: const BoxDecoration(
                  color: gWhiteColor,
                  borderRadius: BorderRadius.only(
                    topRight: Radius.circular(50),
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            item.name ?? '',
                            style: TextStyle(
                              fontSize: 18.dp,
                              fontFamily: kFontMedium,
                              color: gBlackColor,
                            ),
                          ),
                          SizedBox(height: 2.h),
                          Text(
                            "This ${item.name} is a Western Recipe that is so delicious and healthy as well. It will give you enough calorie and it is easy to cook.",
                            style: TextStyle(
                              fontSize: 15.dp,
                              fontFamily: kFontBook,
                              color: gBlackColor,
                            ),
                          ),
                          SizedBox(height: 3.h),
                          // Row(
                          //   children: [
                          //     Icon(Icons.timer, color: gBlackColor, size: 2.h),
                          //     SizedBox(width: 1.w),
                          //     Text(
                          //       item['time']!,
                          //       style: TextStyle(
                          //         color: gBlackColor,
                          //         fontSize: 15.dp,
                          //         fontFamily: kFontBook,
                          //       ),
                          //     ),
                          //     SizedBox(width: 5.w),
                          //     Icon(Icons.local_fire_department,
                          //         color: gBlackColor, size: 2.h),
                          //     SizedBox(width: 1.w),
                          //     Text(
                          //       item['calories']!,
                          //       style: TextStyle(
                          //         color: gBlackColor,
                          //         fontSize: 15.dp,
                          //         fontFamily: kFontBook,
                          //       ),
                          //     ),
                          //     SizedBox(width: 5.w),
                          //     Icon(Icons.shopping_basket_outlined,
                          //         color: gBlackColor, size: 2.h),
                          //     SizedBox(width: 1.w),
                          //     Text(
                          //       "05 Ing",
                          //       style: TextStyle(
                          //         color: gBlackColor,
                          //         fontSize: 15.dp,
                          //         fontFamily: kFontBook,
                          //       ),
                          //     ),
                          //   ],
                          // ),
                          SizedBox(height: 3.h),
                          Row(
                            children: [
                              CircleAvatar(
                                  radius: 15,
                                  backgroundImage: AssetImage(item.itemPhoto.toString())),
                              SizedBox(width: 2.w),
                              Text(
                                "28K People liked this.",
                                style: TextStyle(
                                  fontSize: 15.dp,
                                  fontFamily: kFontBook,
                                  color: gBlackColor,
                                ),
                              ),
                              const Spacer(),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 8, vertical: 4),
                                decoration: BoxDecoration(
                                  color: Colors.orange.shade100,
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Text(
                                  "Rate this food",
                                  style: TextStyle(
                                    fontSize: 15.dp,
                                    fontFamily: kFontBook,
                                    color: gBlackColor,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          SizedBox(height: 3.h),
                        ],
                      ),
                    ),
                    ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFFFF784F),
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10)),
                        minimumSize: const Size(double.infinity, 48),
                      ),
                      onPressed: () {},
                      child: Text(
                        "Start Cooking",
                        style: TextStyle(
                          fontSize: 15.dp,
                          fontFamily: kFontMedium,
                          color: gWhiteColor,
                        ),
                      ),
                    ),
                    SizedBox(height: 3.h),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
