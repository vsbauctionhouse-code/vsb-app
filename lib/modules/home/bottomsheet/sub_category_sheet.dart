import 'package:Galleria/core/utils/run_after_build.dart';
import 'package:Galleria/core/widgets/custom_buttons.dart';
import 'package:flutter/material.dart';
import '../../../core/common/dimensions.dart';
import '../../../core/constant/app_fonts.dart';
import '../../../core/services/navigation_service.dart';
import '../../../core/widgets/custom_cached_image.dart';
import '../../category/category_product.dart';
import '../../category/provider/buy_now_category_provider.dart';

class SubCategorySheet extends StatefulWidget {
  final ScrollController scrollController;
  final String? categoryId;
  final BuyNowCategoryProvider provider;

  const SubCategorySheet({
    super.key,
    required this.scrollController,
    this.categoryId,
    required this.provider,
  });

  @override
  State<SubCategorySheet> createState() => _SubCategorySheet();
}

class _SubCategorySheet extends State<SubCategorySheet> {

  @override
  void initState() {
    super.initState();

    runAfterBuild(() async {
      widget.provider.fetchSubCategories(widget.categoryId ?? "");
    });
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.provider,
      builder: (context, _) {
        final provider = widget.provider;

        return SafeArea(
          child: SingleChildScrollView(
            physics: const BouncingScrollPhysics(),
            controller: widget.scrollController,
            child: Padding(
              padding: EdgeInsets.only(
                left: 12,
                right: 12,
                top: 2,
                bottom: MediaQuery.of(context).viewInsets.bottom + 16,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Center(
                    child: Container(
                      width: 40,
                      height: 4,
                      margin: const EdgeInsets.symmetric(vertical: 12),
                      decoration: BoxDecoration(
                        color: Colors.grey.shade400,
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                  ),

                  Text(
                    "Sub Category",
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      fontFamily: AppFonts.timesNewRoman,
                    ),
                  ),

                  const HeightGap(gap: 0.020),

                  if (provider.subCategoryLoading)
                    const SizedBox(
                      height: 200,
                      child: Center(
                        child: CustomProgressIndicator(),
                      ),
                    )
                  else if (provider.subCategories.isEmpty)
                    const SizedBox(
                      height: 200,
                      child: Center(
                        child: Text(
                          "No sub categories found",
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                    )
                  else
                    GridView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      padding: EdgeInsets.zero,
                      itemCount: provider.subCategories.length,
                      gridDelegate:
                      const SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 4,
                        crossAxisSpacing: 6,
                        mainAxisSpacing: 10,
                        mainAxisExtent: 120,
                      ),
                      itemBuilder: (context, index) {
                        final item = provider.subCategories[index];

                        return _subCategoryCard(
                          title: item.subCategoryName,
                          price: "${item.totalItems} Items",
                          image: item.subCategoryLogo,
                          onTap: () {
                            NavigationService.pop();
                            NavigationService.push(CategoryProduct(
                              subCategoryName: item.subCategoryName,
                              subCategoryId: item.subCategoryId,)
                            );
                          },
                        );
                      },
                    ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _subCategoryCard({
    required String title,
    required String price,
    required String image,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Container(
        padding: const EdgeInsets.all(6),
        decoration: BoxDecoration(
          border: Border.all(
            color: Colors.grey.shade300,
          ),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            ClipOval(
              child: CustomCachedImage(
                imageUrl: image,
                height: 44,
                width: 44,
                fit: BoxFit.cover,
              ),
            ),

            const SizedBox(height: 4),

            Text(
              title,
              maxLines: 2,
              textAlign: TextAlign.center,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w500,
              ),
            ),

            const SizedBox(height: 2),

            Text(
              price,
              style: const TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w500,
                color: Colors.black,
              ),
            ),
          ],
        ),
      ),
    );
  }
}