// import 'package:Galleria/core/services/navigation_service.dart';
// import 'package:flutter/material.dart';
// import 'package:Galleria/core/widgets/carousel_custom_cards.dart';
// import 'package:Galleria/modules/category/all_category/all_category.dart';
// import 'package:Galleria/modules/category/provider/buy_now_category_provider.dart';
// import '../../../../core/widgets/customtext_fields.dart';
// import '../../bottomsheet/filter_bottom_sheet.dart';
// import '../../bottomsheet/sub_category_sheet.dart';
//
//
// class CategorySection extends StatelessWidget {
//   const CategorySection({super.key, required this.provider,});
//
//   final BuyNowCategoryProvider provider;
//
//   @override
//   Widget build(BuildContext context) {
//     return Column(
//       children: [
//         const SizedBox(height: 10),
//         TitleActionRow(
//           title: 'Categories',
//           actionText: 'View All',
//           onActionTap: () {
//             NavigationService.push(const AllCategory());
//           },
//         ),
//
//         const SizedBox(height: 10),
//
//         Padding(
//           padding:
//           const EdgeInsets.symmetric(horizontal: 8,),
//           child: GridView.builder(
//             shrinkWrap: true,
//             physics:
//             const NeverScrollableScrollPhysics(),
//             padding: EdgeInsets.zero,
//             itemCount: provider.categories.length >4 ? 4:provider.categories.length,
//             gridDelegate:
//             const SliverGridDelegateWithFixedCrossAxisCount(
//               crossAxisCount: 2,
//               crossAxisSpacing: 8,
//               mainAxisSpacing: 10,
//               mainAxisExtent: 215,
//             ),
//             itemBuilder: (context, index,) {
//               final category = provider.categories[index];
//
//               return CommonCategoryCard(
//                 image: category.categoryLogo,
//                 title: category.categoryName,
//                 label: '${category.totalItems} items',
//                 onTap: () {
//                     openCommonBottomSheet(
//                       initialSize: 0.50,
//                       builder: (controller) {
//                         return SubCategorySheet(
//                           scrollController: controller,
//                           categoryId: category.categoryId,
//                           provider: provider,
//                         );
//                       },
//                     );
//                 },
//               );
//             },
//           ),
//         ),
//       ],
//     );
//   }
// }


import 'package:Galleria/core/services/navigation_service.dart';
import 'package:Galleria/core/widgets/custom_buttons.dart';
import 'package:flutter/material.dart';
import 'package:Galleria/core/widgets/carousel_custom_cards.dart';
import 'package:Galleria/modules/category/all_category/all_category.dart';
import 'package:Galleria/modules/category/provider/buy_now_category_provider.dart';
import '../../../../core/widgets/customtext_fields.dart';
import '../../bottomsheet/filter_bottom_sheet.dart';
import '../../bottomsheet/sub_category_sheet.dart';

class CategorySection extends StatelessWidget {
  const CategorySection({super.key, required this.provider});

  final BuyNowCategoryProvider provider;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        const SizedBox(height: 10),
        TitleActionRow(
          title: 'Categories',
          actionText: 'View All',
          onActionTap: () {
            NavigationService.push(const AllCategory());
          },
        ),
        const SizedBox(height: 10),

        if (provider.categoryLoading)
          const Padding(padding: EdgeInsets.symmetric(vertical: 20),
            child: Center(child: CustomProgressIndicator()),
          )
        else if (provider.categories.isEmpty)
          const Padding(padding: EdgeInsets.symmetric(vertical: 20),
            child: Text('No categories available'),
          )
        else
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8),
            child: GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              padding: EdgeInsets.zero,
              itemCount: provider.categories.length > 4 ? 4 : provider.categories.length,
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                crossAxisSpacing: 8,
                mainAxisSpacing: 10,
                mainAxisExtent: 215,
              ),
              itemBuilder: (context, index) {
                final category = provider.categories[index];

                return CommonCategoryCard(
                  image: category.categoryLogo,
                  title: category.categoryName,
                  label: '${category.totalItems} items',
                  onTap: () {
                    openCommonBottomSheet(
                      initialSize: 0.50,
                      builder: (controller) {
                        return SubCategorySheet(
                          scrollController: controller,
                          categoryId: category.categoryId,
                          provider: provider,
                        );
                      },
                    );
                  },
                );
              },
            ),
          ),
      ],
    );
  }
}