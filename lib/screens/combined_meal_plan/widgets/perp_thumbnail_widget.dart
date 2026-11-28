// meal_image_widget.dart
import 'package:flutter/material.dart';
import 'package:flutter_sizer/flutter_sizer.dart';

import '../../../model/combined_meal_model/meal_slot_model.dart';
import '../../../widgets/constants.dart';
import '../../../widgets/iamge_picker_widget/thumbnail_view.dart';

class MealImageWidget extends StatelessWidget {
  final MealSlot? meal;
  final double radius;
  final String? flavorThumbnail;

  const MealImageWidget({
    Key? key,
    this.meal,
    this.radius = 7,
    this.flavorThumbnail,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    String? imageUrl;

    // 1. Matched flavour recipe thumbnail
    if (flavorThumbnail != null &&
        flavorThumbnail!.trim().isNotEmpty &&
        flavorThumbnail!.toLowerCase() != "null") {
      imageUrl = flavorThumbnail;
    }
    // 2. Meal flavour thumbnail
    else if (meal?.flavours != null &&
        meal!.flavours!.isNotEmpty &&
        meal!.flavours!.first.thumbnail != null &&
        meal!.flavours!.first.thumbnail!.isNotEmpty &&
        meal!.flavours!.first.thumbnail!.toLowerCase() != "null") {
      imageUrl = meal!.flavours!.first.thumbnail;
    }
    // 3. Item photo
    else if (meal?.itemPhoto != null &&
        meal!.itemPhoto!.isNotEmpty &&
        meal!.itemPhoto!.toLowerCase() != "null") {
      imageUrl = meal!.itemPhoto;
    }

    return Positioned(
      top: 0.h,
      left: 0,
      child: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: newDashboardGreenButtonColor,
          boxShadow: [
            BoxShadow(
              color: gBlackColor.withOpacity(0.1),
              offset: const Offset(2, 5),
              blurRadius: 5,
            ),
          ],
        ),
        child: CircleAvatar(
          radius: radius.h,
          backgroundColor: Colors.grey.shade200,
          child: ClipOval(
            child: ThumbnailView(
              context: context,
              imageUrl: imageUrl ?? '',
              width: 2 * radius.h,
              height: 2 * radius.h,
            ),
          ),
        ),
      ),
    );
  }
}

// class MealImageWidget extends StatelessWidget {
//   final MealSlot? meal;
//   final double radius;
//
//   const MealImageWidget({Key? key, this.meal, this.radius = 7}) : super(key: key);
//
//   @override
//   Widget build(BuildContext context) {
//     String? imageUrl;
//
//     // Use flavour thumbnail first
//     if (meal?.flavours != null &&
//         meal!.flavours!.isNotEmpty &&
//         meal?.flavours!.first.thumbnail != null &&
//         meal!.flavours!.first.thumbnail!.isNotEmpty &&
//         meal?.flavours!.first.thumbnail!.toLowerCase() != "null") {
//       imageUrl = meal?.flavours!.first.thumbnail!;
//     }
//     // Else use itemPhoto
//     else if (meal?.itemPhoto != null &&
//         meal!.itemPhoto!.isNotEmpty &&
//         meal?.itemPhoto!.toLowerCase() != "null") {
//       imageUrl = meal?.itemPhoto;
//     }
//
//     return Positioned(
//       top: 0.h,
//       left: 0,
//       child: Container(
//         padding: const EdgeInsets.all(8),
//         decoration: BoxDecoration(
//           shape: BoxShape.circle,
//           color: newDashboardGreenButtonColor,
//           boxShadow: [
//             BoxShadow(
//               color: gBlackColor.withOpacity(0.1),
//               offset: const Offset(2, 5),
//               blurRadius: 5,
//             ),
//           ],
//         ),
//         child: CircleAvatar(
//           radius: radius.h,
//           backgroundColor: Colors.grey.shade200,
//           child: ClipOval(
//             child: ThumbnailView(
//               context: context,
//               imageUrl: imageUrl ?? '',
//               width: 2 * radius.h,
//               height: 2 * radius.h,
//             ),
//           ),
//         ),
//       ),
//     );
//   }
// }
