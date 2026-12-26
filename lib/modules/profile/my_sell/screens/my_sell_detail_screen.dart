import 'package:flutter/material.dart';
import '../../../../core/common/common_text.dart';
import '../../../../core/constant/colors.dart';
import '../../../../core/widgets/custom_appbar.dart';
import '../model/my_sell_model.dart';
import '../widgets/my_sell_widgets.dart';

class MySellDetailScreen extends StatefulWidget {
  const MySellDetailScreen({super.key, required this.item});

  final MySellItem item;

  @override
  State<MySellDetailScreen> createState() => _MySellDetailScreenState();
}

class _MySellDetailScreenState extends State<MySellDetailScreen> {
  final PageController _pageController = PageController();
  int _photoIndex = 0;

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final item = widget.item;
    return Scaffold(
      backgroundColor: appWhite,
      appBar: const CustomAppBar(title: 'Item Details'),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(12, 4, 12, 24),
          children: [
            _photos(item.photos),
            const SizedBox(height: 16),
            CommonText(
              text: item.categoryName.isEmpty ? '-' : item.categoryName,
              fontSize: 19,
              fontWeight: FontWeight.w700,
            ),
            const SizedBox(height: 10),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                SellTypeChip(sellType: item.sellType),
                SellStatusChip(status: item.status),
              ],
            ),
            const SizedBox(height: 18),
            if (item.adminMessage.isNotEmpty) ...[
              _section(
                title: 'Message from VSB',
                child: SizedBox(
                  width: double.infinity,
                  child: CommonText(text: item.adminMessage),
                ),
              ),
              const SizedBox(height: 14),
            ],
            _section(
              title: 'Submission Details',
              child: Column(
                children: [
                  _detail(Icons.calendar_today_outlined, 'Submitted on',
                      formatSellDate(item.addedDate)),
                  _detail(Icons.location_on_outlined, 'Item located in',
                      item.country),
                  _detail(Icons.storefront_outlined, 'Acquired from',
                      item.acquiredFrom),
                  _detail(Icons.hourglass_empty, 'Listing period',
                      item.listingPeriod,
                      isLast: true),
                ],
              ),
            ),
            const SizedBox(height: 14),
            _section(
              title: 'Description',
              child: SizedBox(
                width: double.infinity,
                child: CommonText(
                  text: item.description.isEmpty
                      ? 'No description'
                      : item.description,
                  color: sellMutedText,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _photos(List<String> photos) {
    if (photos.isEmpty) {
      return const SellPhoto(url: '', height: 180, radius: 14);
    }
    return Column(
      children: [
        SizedBox(
          height: 250,
          child: Stack(
            children: [
              PageView.builder(
                controller: _pageController,
                itemCount: photos.length,
                onPageChanged: (index) => setState(() => _photoIndex = index),
                itemBuilder: (context, index) => GestureDetector(
                  onTap: () => _openPhoto(photos[index]),
                  child: SellPhoto(
                    url: photos[index],
                    width: double.infinity,
                    height: 250,
                    radius: 14,
                  ),
                ),
              ),
              Positioned(
                right: 10,
                bottom: 10,
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                  decoration: BoxDecoration(
                    color: themeBlack.withValues(alpha: 0.55),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: CommonText(
                    text: '${_photoIndex + 1}/${photos.length}',
                    fontSize: 12,
                    color: appWhite,
                  ),
                ),
              ),
            ],
          ),
        ),
        if (photos.length > 1) ...[
          const SizedBox(height: 10),
          SizedBox(
            height: 58,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: photos.length,
              separatorBuilder: (_, __) => const SizedBox(width: 8),
              itemBuilder: (context, index) => GestureDetector(
                onTap: () => _pageController.animateToPage(
                  index,
                  duration: const Duration(milliseconds: 250),
                  curve: Curves.easeInOut,
                ),
                child: Container(
                  padding: const EdgeInsets.all(2),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(
                      width: 2,
                      color:
                          index == _photoIndex ? themeBlack2 : primaryColor,
                    ),
                  ),
                  child: SellPhoto(
                    url: photos[index],
                    width: 50,
                    height: 50,
                    radius: 6,
                  ),
                ),
              ),
            ),
          ),
        ],
      ],
    );
  }

  Widget _section({required String title, required Widget child}) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: cardBgColor,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CommonText(text: title, fontSize: 15, fontWeight: FontWeight.w700),
          const SizedBox(height: 12),
          child,
        ],
      ),
    );
  }

  Widget _detail(IconData icon, String label, String value,
      {bool isLast = false}) {
    return Padding(
      padding: EdgeInsets.only(bottom: isLast ? 0 : 14),
      child: Row(
        children: [
          Container(
            height: 34,
            width: 34,
            decoration: const BoxDecoration(
              color: primaryColor,
              shape: BoxShape.circle,
            ),
            child: Icon(icon, size: 17, color: themeBlack2),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                CommonText(text: label, fontSize: 12, color: sellMutedText),
                const SizedBox(height: 2),
                CommonText(
                  text: value.isEmpty ? '-' : value,
                  fontWeight: FontWeight.w700,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  void _openPhoto(String photo) {
    showDialog(
      context: context,
      builder: (dialogContext) => Dialog(
        backgroundColor: appWhite,
        clipBehavior: Clip.antiAlias,
        child: Stack(
          children: [
            InteractiveViewer(
              maxScale: 4,
              child: SellPhoto(
                url: photo,
                width: double.infinity,
                height: MediaQuery.of(context).size.height * 0.6,
                fit: BoxFit.contain,
                radius: 0,
              ),
            ),
            Positioned(
              top: 8,
              right: 8,
              child: IconButton.filled(
                style: IconButton.styleFrom(
                  backgroundColor: primaryColor,
                  foregroundColor: themeBlack2,
                ),
                icon: const Icon(Icons.close, size: 20),
                onPressed: () => Navigator.of(dialogContext).pop(),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
