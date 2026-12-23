import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../../core/common/common_text.dart';
import '../../../../core/constant/colors.dart';
import '../../../../core/services/navigation_service.dart';
import '../../../../core/utils/provider_ref.dart';
import '../../../../core/utils/run_after_build.dart';
import '../../../../core/widgets/custom_appbar.dart';
import '../../../../core/widgets/custom_buttons.dart';
import '../../../../core/widgets/shimmer_effects.dart';
import '../../../sell_with_us/sell/sell_screen.dart';
import '../model/my_sell_model.dart';
import '../provider/my_sell_provider.dart';
import '../widgets/my_sell_widgets.dart';
import 'my_sell_detail_screen.dart';

class MySellScreen extends StatefulWidget {
  const MySellScreen({super.key});

  @override
  State<MySellScreen> createState() => _MySellScreenState();
}

class _MySellScreenState extends State<MySellScreen> {
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    mySellProvider().reset();
    runAfterBuild(() => mySellProvider().fetchMySell());
    _scrollController.addListener(() {
      if (_scrollController.position.pixels >=
          _scrollController.position.maxScrollExtent - 200) {
        mySellProvider().loadMore();
      }
    });
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: appWhite,
      appBar: const CustomAppBar(title: 'My Sell'),
      body: Consumer<MySellProvider>(
        builder: (context, provider, _) {
          if (provider.isLoading) {
            return Padding(
              padding: const EdgeInsets.all(12),
              child: buildCartListShimmer(),
            );
          }
          if (provider.errorMessage != null) {
            return _MySellMessage(
              icon: Icons.wifi_off_rounded,
              title: 'Could not load your items',
              message: provider.errorMessage!,
              buttonText: 'Try Again',
              onTap: provider.fetchMySell,
            );
          }
          if (provider.items.isEmpty) {
            return _MySellMessage(
              icon: Icons.sell_outlined,
              title: 'Nothing here yet',
              message: 'Items you submit through Sell With Us will show here.',
              buttonText: 'Sell an Item',
              onTap: () => NavigationService.push(const SellScreen()),
            );
          }
          return RefreshIndicator(
            color: themeBlack,
            backgroundColor: appWhite,
            onRefresh: provider.fetchMySell,
            child: ListView.separated(
              controller: _scrollController,
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.all(12),
              itemCount: provider.items.length + (provider.hasMore ? 1 : 0),
              separatorBuilder: (_, __) => const SizedBox(height: 12),
              itemBuilder: (context, index) {
                if (index == provider.items.length) {
                  return Center(
                    child: provider.isLoadingMore
                        ? const CircularProgressIndicator(color: themeBlack)
                        : TextButton(
                            onPressed: provider.loadMore,
                            child: const CommonText(text: 'Load more'),
                          ),
                  );
                }
                return _MySellCard(item: provider.items[index]);
              },
            ),
          );
        },
      ),
    );
  }
}

class _MySellCard extends StatelessWidget {
  const _MySellCard({required this.item});

  final MySellItem item;

  @override
  Widget build(BuildContext context) {
    final photoCount = item.photos.length;
    return Material(
      color: appWhite,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: sellBorder),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => NavigationService.push(MySellDetailScreen(item: item)),
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(12),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SellPhoto(
                    url: item.photos.isNotEmpty ? item.photos.first : '',
                    width: 88,
                    height: 88,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        CommonText(
                          text:
                              item.categoryName.isEmpty ? '-' : item.categoryName,
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 4),
                        CommonText(
                          text: item.description.isEmpty
                              ? 'No description'
                              : item.description,
                          fontSize: 13,
                          color: sellMutedText,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 8),
                        Wrap(
                          spacing: 6,
                          runSpacing: 6,
                          children: [
                            SellTypeChip(sellType: item.sellType),
                            SellStatusChip(status: item.status),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            Container(
              color: cardBgColor,
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
              child: Row(
                children: [
                  Icon(Icons.calendar_today_outlined,
                      size: 13, color: sellMutedText),
                  const SizedBox(width: 5),
                  CommonText(
                    text: formatSellDate(item.addedDate),
                    fontSize: 12,
                    color: sellMutedText,
                  ),
                  const SizedBox(width: 14),
                  Icon(Icons.photo_library_outlined,
                      size: 14, color: sellMutedText),
                  const SizedBox(width: 5),
                  CommonText(
                    text: photoCount == 1 ? '1 photo' : '$photoCount photos',
                    fontSize: 12,
                    color: sellMutedText,
                  ),
                  const Spacer(),
                  const Icon(Icons.arrow_forward_ios,
                      size: 13, color: themeBlack2),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _MySellMessage extends StatelessWidget {
  const _MySellMessage({
    required this.icon,
    required this.title,
    required this.message,
    required this.buttonText,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String message;
  final String buttonText;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 32),
        child: Column(
          children: [
            Container(
              height: 88,
              width: 88,
              decoration: const BoxDecoration(
                color: primaryColor,
                shape: BoxShape.circle,
              ),
              child: Icon(icon, size: 38, color: themeBlack2),
            ),
            const SizedBox(height: 18),
            CommonText(text: title, fontSize: 17, fontWeight: FontWeight.w700),
            const SizedBox(height: 6),
            CommonText(
              text: message,
              fontSize: 13,
              color: sellMutedText,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 20),
            SizedBox(
              width: 180,
              child: AppButton(text: buttonText, height: 42, onTap: onTap),
            ),
          ],
        ),
      ),
    );
  }
}
