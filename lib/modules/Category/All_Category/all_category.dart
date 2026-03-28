import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/common/navigation.dart';
import '../../../core/constant/colors.dart';
import '../../../core/widgets/Filter_BottomSheet.dart';
import '../../../core/widgets/carousal_custom_cards widget.dart';
import '../../../core/widgets/custom_appbar.dart';
import '../../../core/widgets/customtext_fields.dart';
import '../../../core/widgets/shimmer_effects.dart';
import '../category_product.dart';
import '../provider/category_provider.dart';

class AllCategory extends StatefulWidget {
  const AllCategory({super.key});

  @override
  State<AllCategory> createState() => _AllCategoryState();
}

class _AllCategoryState extends State<AllCategory> {
  void openFilterBottomSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) {
        return DraggableScrollableSheet(
          initialChildSize: 0.75,
          minChildSize: 0.5,
          maxChildSize: 0.9,
          expand: false,
          builder: (context, scrollController) {
            return Container(
              decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
              ),
              child: FilterBottomSheet(scrollController: scrollController),
            );
          },
        );
      },
    );
  }
  void subCategorySheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) {
        return DraggableScrollableSheet(
          initialChildSize: 0.50,
          minChildSize: 0.5,
          maxChildSize: 0.9,
          expand: false,
          builder: (context, scrollController) {
            return Container(
              decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
              ),
              child: SubCategorySheet(scrollController: scrollController),
            );
          },
        );
      },
    );
  }

  final TextEditingController _searchController = TextEditingController();

  Timer? _debounce;

  bool _isNavigating = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<BuyNowCategoryProvider>().fetchCategories();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const CustomAppBar(
        title: "Categories",
      ),
      backgroundColor: appWhite,

      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 10.0,horizontal: 10),
          child: Column(
            children: [
              SearchFilterRow(
                controller: _searchController,
                onChanged: (value) {
                  if (_debounce?.isActive ?? false) _debounce!.cancel();
                  _debounce = Timer(const Duration(milliseconds: 500), () {
                    context.read<BuyNowCategoryProvider>().fetchCategories(search:value);
                  });
                },
                // onFilterTap: () {
                //   openFilterBottomSheet(context);
                // },
              ),

              SizedBox(height: 10,),
              Consumer<BuyNowCategoryProvider>(
                  builder: (context, provider, _) {

                    if (provider.categoryLoading) {
                      return buildCategoryGridShimmer();
                    }

                    if (provider.categories.isEmpty) {
                      return const Center(child: Text("No categories found"));
                    }

                    return GridView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      padding: EdgeInsets.zero,
                      itemCount: provider.categories.length,
                      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 2,
                          crossAxisSpacing: 8,
                          mainAxisSpacing: 10,
                          mainAxisExtent: 215
                      ),
                      itemBuilder: (context, index) {
                        final category = provider.categories[index];

                        return CommonCategoryCard(
                          image: category.categoryLogo,
                          title: category.categoryName,
                          label: "${category.totalItems} items",
                            onTap: () async {

                              if (_isNavigating) return; // 🚫 block multiple taps
                              _isNavigating = true;

                              final provider = context.read<BuyNowCategoryProvider>();

                              await provider.fetchSubCategories(category.categoryId);

                              if (provider.subCategories.isNotEmpty) {

                                subCategorySheet(context);

                              } else {

                                changeScreen(
                                  context,
                                  CategoryProduct(
                                    subCategoryName: category.categoryName,
                                    subCategoryId: "", // empty
                                    categoryId: category.categoryId,
                                  ),
                                );
                              }
                              _isNavigating = false;
                            }
                        );
                        },
                    );
                  }),
            ],
          ),
        ),
      ),
    );
  }
}
