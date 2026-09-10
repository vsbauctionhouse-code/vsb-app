import 'dart:async';
import 'package:Galleria/core/utils/provider_ref.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/constant/colors.dart';
import '../../../core/services/navigation_service.dart';
import '../../../core/utils/run_after_build.dart';
import '../../../core/widgets/carousel_custom_cards.dart';
import '../../../core/widgets/custom_appbar.dart';
import '../../../core/widgets/custom_buttons.dart';
import '../../../core/widgets/customtext_fields.dart';
import '../../../core/widgets/shimmer_effects.dart';
import '../../category/category_product.dart';
import '../../home/bottomsheet/filter_bottom_sheet.dart';
import '../../home/bottomsheet/sub_category_sheet.dart';
import 'package:Galleria/modules/category/provider/buy_now_category_provider.dart';

class AllCategory extends StatefulWidget {
  const AllCategory({super.key});

  @override
  State<AllCategory> createState() => _AllCategoryState();
}

class _AllCategoryState extends State<AllCategory> {
  final ScrollController _scrollController = ScrollController();
  Timer? _debounce;

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);

    runAfterBuild(() {
      buyNowCategoryProvider().refreshCategories();
    });
  }

  @override
  void dispose() {
    _scrollController.dispose();
    _debounce?.cancel();
    super.dispose();
  }

  void _onScroll() {
    if (!_scrollController.hasClients) return;

    final maxScroll = _scrollController.position.maxScrollExtent;
    final currentScroll = _scrollController.position.pixels;

    if (maxScroll - currentScroll <= 200) {
      final provider = context.read<BuyNowCategoryProvider>();
      if (provider.canLoadMore && !provider.isCategoryListLoading && !provider.isLoading && !provider.categoryLoading) {
        provider.loadMoreCategories();
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const CustomAppBar(
        title: "Categories",
      ),
      backgroundColor: appWhite,
      body: Padding(
        padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 10),
        child: Column(
          children: [
            Consumer<BuyNowCategoryProvider>(
              builder: (context, provider, _) {
                return SearchFilterRow(
                  controller: provider.searchController,
                  onChanged: (value) {
                    if (_debounce?.isActive ?? false) _debounce!.cancel();
                    _debounce = Timer(const Duration(milliseconds: 500), () {
                      provider.searchCategories();
                    });
                  },
                );
              },
            ),
            const SizedBox(height: 10),
            Expanded(
              child: Consumer<BuyNowCategoryProvider>(
                builder: (context, provider, _) {
                  if (provider.isLoading || provider.categoryLoading) {
                    return buildCategoryGridShimmer();
                  }

                  if (provider.errorMessage != null && provider.categories.isEmpty) {
                    return Center(child: Text(provider.errorMessage!));
                  }

                  if (provider.categories.isEmpty) {
                    return const Center(
                      child: Text("No categories found", style: TextStyle(fontSize: 16, color: Colors.grey),
                      ),
                    );
                  }

                  return SingleChildScrollView(
                    controller: _scrollController,
                    child: Column(
                      children: [
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 4),
                          child: GridView.builder(
                            shrinkWrap: true,
                            physics: const NeverScrollableScrollPhysics(),
                            padding: EdgeInsets.zero,
                            itemCount: provider.categories.length,
                            gridDelegate:
                            const SliverGridDelegateWithFixedCrossAxisCount(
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
                                label: "${category.totalItems} items",
                                onTap: () {
                                  if(!category.isSubCategory){
                                    NavigationService.push(CategoryProduct(
                                      subCategoryName: category.categoryName,
                                      categoryId: category.categoryId,)
                                    );
                                  }else{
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
                                  }
                                },
                              );
                            },
                          ),
                        ),
                        if (provider.isCategoryListLoading)
                          const Padding(
                            padding: EdgeInsets.symmetric(vertical: 16.0),
                            child: Center(
                              child: CustomProgressIndicator(),
                            ),
                          ),
                      ],
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}