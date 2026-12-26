import 'package:Galleria/core/constant/app_fonts.dart';
import 'package:Galleria/core/network/api_helper.dart';
import 'package:Galleria/core/services/navigation_service.dart';
import 'package:Galleria/core/utils/provider_ref.dart';
import 'package:Galleria/core/utils/run_after_build.dart';
import 'package:flutter/material.dart';
import 'package:flutter_html/flutter_html.dart';
import 'package:provider/provider.dart';
import 'package:shimmer/shimmer.dart';
import '../../../../../core/common/dimensions.dart';
import '../../../../../core/common/toaster.dart';
import '../../../../../core/constant/colors.dart';
import '../../../../../core/utils/is_login.dart';
import '../../../../../core/widgets/carousel_custom_cards.dart';
import '../../../../../core/widgets/tap_zoom_image.dart';
import '../../../../../core/widgets/custom_appbar.dart';
import '../../../../../core/widgets/custom_buttons.dart';
import '../../../../../core/widgets/custom_cached_image.dart';
import '../../../../../core/widgets/custom_rows.dart';
import '../../../../home/bottomsheet/filter_bottom_sheet.dart';
import '../../../../../core/widgets/place_bid_row.dart';
import '../../../../Auctions/deposit/provider/bid_payment_provider.dart';
import '../../../../Auctions/deposit/provider/current_bid_provider.dart';
import '../../../../Auctions/provider/auction_provider.dart';
import '../../../../profile/profile_section/provider/profile_provider.dart';
import '../../../../profile/cms/provider/cms_provider.dart';
import '../../../../../socket/socket_service/socket_service.dart';
import '../../../../../core/services/auth_service.dart';
import '../../../../../core/widgets/shimmer_effects.dart';
import 'bid_history.dart';

class ItemDetailScreen extends StatefulWidget {
  final String productId;
  final String auctionTime;
  final String? startDate;
  final bool showBottomBar;
  final String auctionId;
  final bool activeStatus;
  final bool favouriteStatus;
  final bool showcurrentbid;
  final bool isPastAuction;
  final bool isUpcomingAuction;
  final bool others;
  final bool showFollowButton;
  final String? bidAmount;

  const ItemDetailScreen(
      {super.key,
      required this.productId,
      required this.auctionId,
      required this.auctionTime,
      this.startDate,
      this.showcurrentbid = true,
      this.activeStatus = true,
      this.favouriteStatus = false,
      this.isUpcomingAuction = false,
      this.others = false,
      this.isPastAuction = false,
      this.showFollowButton = true,
      this.showBottomBar = true,
       this.bidAmount
      });

  @override
  State<ItemDetailScreen> createState() => _ItemDetailScreenState();
}

class _ItemDetailScreenState extends State<ItemDetailScreen> {
  final PageController _pageController = PageController();

  @override
  void initState() {
    super.initState();
    runAfterBuild(()async{
      await auctionProvider().fetchProductDetails(widget.productId);
      _fillNextBid();
    });
    if (widget.showFollowButton) {
      runAfterBuild(() => cmsProvider().fetchListingDetail());
    }
    _loadBidHistory();
    if (_showsLiveBid) {
      _loadCurrentBid();
      _listenForBids();
    }
  }

  @override
  void dispose() {
    _socketService.socket?.off("newBid", _onBidEvent);
    _socketService.socket?.off("refresh", _onBidEvent);
    _socketService.socket?.off("connect", _onSocketConnect);
    _pageController.dispose();
    bidController.dispose();
    _bidFocus.dispose();
    super.dispose();
  }

  // ---------- Live bid ----------

  final SocketService _socketService = SocketService();
  final CurrentBidProvider _bidLoader = CurrentBidProvider();
  final FocusNode _bidFocus = FocusNode();

  // Own copy, so another product's bids never show here.
  final AuctionProvider _historyLoader = AuctionProvider();

  bool get _showsBidHistory =>
      widget.showFollowButton && !widget.isUpcomingAuction && !widget.others;

  void _loadBidHistory() {
    if (!_showsBidHistory || AuthService.instance.isGuestUser) return;
    _historyLoader.fetchBidHistory(
        auctionId: widget.auctionId, productId: widget.productId);
  }

  int? _currentBid; // null until the server answers
  int _bidRequest = 0;
  String _autoFilled = "";
  DateTime? _lastBidAt;

  bool get _showsLiveBid =>
      widget.showcurrentbid &&
      !widget.isUpcomingAuction &&
      !widget.isPastAuction &&
      !widget.others &&
      widget.auctionId.isNotEmpty;

  /// Same rule as the server: current bid + bid step, or the reserved price
  /// when there is no bid yet.
  int? get _nextBid {
    final product = auctionProvider().getProductDetails(widget.productId);
    final currentBid = _currentBid;
    if (product == null || currentBid == null) return null;
    return currentBid > 0 ? currentBid + product.stepBid : product.reservePrice;
  }

  /// The next bid, then one and two bid steps more.
  List<int> get _quickAmounts {
    final product = auctionProvider().getProductDetails(widget.productId);
    final nextBid = _nextBid;
    if (product == null || nextBid == null || nextBid <= 0) return const [];
    if (product.stepBid <= 0) return [nextBid];
    return [for (var i = 0; i < 3; i++) nextBid + product.stepBid * i];
  }

  Future<void> _loadCurrentBid() async {
    final request = ++_bidRequest;
    final loaded = await _bidLoader.fetchCurrentBidWithoutSocket(
      auctionId: widget.auctionId,
      productId: widget.productId,
    );
    if (!mounted || !loaded || request != _bidRequest) return;

    setState(() => _currentBid = _bidLoader.currentBid);
    _fillNextBid();
    auctionProvider().updateCurrentBid(
        widget.auctionId, widget.productId, _bidLoader.currentBid);
  }

  /// Puts the next bid in the box, but never while the user types an amount.
  void _fillNextBid() {
    if (!mounted) return;
    final nextBid = _nextBid;
    if (nextBid == null || nextBid <= 0) return;

    final text = bidController.text.trim();
    final isTooLow = (int.tryParse(text) ?? 0) < nextBid;
    if (text == _autoFilled || (!_bidFocus.hasFocus && isTooLow)) {
      _autoFilled = nextBid.toString();
      bidController.text = _autoFilled;
    }
  }

  void _addBidStep() {
    final product = auctionProvider().getProductDetails(widget.productId);
    final nextBid = _nextBid;
    if (product == null || nextBid == null) return;

    final entered = int.tryParse(bidController.text.trim()) ?? 0;
    final amount = entered < nextBid ? nextBid : entered + product.stepBid;
    bidController.text = amount.toString();
    bidController.selection =
        TextSelection.collapsed(offset: bidController.text.length);
  }

  void _listenForBids() {
    _socketService.socket?.on("newBid", _onBidEvent);
    _socketService.socket?.on("refresh", _onBidEvent);
    _socketService.socket?.on("connect", _onSocketConnect);
    _joinBidRoom();
  }

  void _joinBidRoom() => _socketService.joinBidRoom(
      auctionId: widget.auctionId, productId: widget.productId);

  // The message does not say which product it is for, so ask the server
  // for this product's bid instead of using the amount in the message.
  void _onBidEvent(dynamic _) {
    if (!mounted) return;
    _loadCurrentBid();
    _loadBidHistory();
  }

  // After the internet comes back: join again and get what was missed.
  void _onSocketConnect(dynamic _) {
    if (!mounted) return;
    _joinBidRoom();
    _loadCurrentBid();
    _loadBidHistory();
  }

  int selectedIndex = 0;

  void openFilterBottomSheet(BuildContext context) {
    openCommonBottomSheetSecond(
      context: context,
      initialSize: 0.75,
      item: BidInstructionSheet(),
    );
  }

  final TextEditingController bidController = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return Consumer2<AuctionProvider, CurrentBidProvider>(
        builder: (context, provider, bidProvider, _) {
      final isLoading = provider.isProductDetailsLoading(widget.productId);
      final error = provider.getProductDetailsError(widget.productId);
      final product = provider.getProductDetails(widget.productId);
      final images = product?.productPhotos ?? [];
      return Scaffold(
        resizeToAvoidBottomInset: true,
        backgroundColor: appWhite,
        appBar: const CustomAppBar(
          title: "Item Details",
        ),
        body: error != null
            ? Center(child: Text(error))
            : (isLoading && product == null)
                ? _buildShimmer()
                : product == null
                    ? const Center(
                        child: Text("No product details found"),
                      )
                    : SingleChildScrollView(
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                              vertical: 4.0, horizontal: 8),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              SizedBox(
                                height: 200,
                                child: Row(
                                  children: [
                                    Expanded(
                                      child: Column(
                                        children: [
                                          SizedBox(
                                            height: 180,
                                            child: PageView.builder(
                                              controller: _pageController,
                                              itemCount: images.length,

                                              onPageChanged: (index) {
                                                setState(() {
                                                  selectedIndex = index;
                                                });
                                              },

                                              itemBuilder: (context, index) {
                                                return GestureDetector(
                                                  onTap: () {
                                                    _showImagePreview(
                                                      context,
                                                      images,
                                                      index,
                                                    );
                                                  },
                                                  child: CustomCachedImage(
                                                    imageUrl: images[index],
                                                    borderRadius: 12,
                                                    fit: BoxFit.cover,
                                                    width: double.infinity,
                                                  ),
                                                );
                                              },
                                            ),
                                          ),
                                          const HeightGap(gap: 0.010),
                                          Row(
                                            mainAxisAlignment:
                                                MainAxisAlignment.center,
                                            children: List.generate(
                                              images.length,
                                              (index) => Container(
                                                margin:
                                                    const EdgeInsets.symmetric(
                                                        horizontal: 3),
                                                height: 6,
                                                width: selectedIndex == index
                                                    ? 18
                                                    : 6,
                                                decoration: BoxDecoration(
                                                  color: selectedIndex == index
                                                      ? primaryColor
                                                      : Colors.grey.shade400,
                                                  borderRadius:
                                                      BorderRadius.circular(10),
                                                ),
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    SizedBox(
                                      width: 50,
                                      child: ListView.builder(
                                        itemCount: images.length > 4
                                            ? 4
                                            : images.length,
                                        itemBuilder: (context, index) {
                                          final bool isLast =
                                              index == 3 && images.length > 4;

                                          return GestureDetector(
                                            onTap: () {
                                              if (isLast) {
                                                Navigator.push(
                                                  context,
                                                  MaterialPageRoute(
                                                    builder: (_) =>
                                                        FullImageGallery(
                                                            images: images),
                                                  ),
                                                );
                                              } else {
                                                setState(() =>
                                                    selectedIndex = index);
                                                _pageController
                                                    .jumpToPage(index);
                                              }
                                            },
                                            child: Padding(
                                              padding: const EdgeInsets.only(
                                                  bottom: 6),
                                              child: Stack(
                                                children: [
                                                  CustomCachedImage(
                                                    imageUrl: images[index],
                                                    borderRadius: 8,
                                                    height: 40,
                                                    width: 40,
                                                    fit: BoxFit.cover,
                                                  ),
                                                  if (isLast)
                                                    Container(
                                                      height: 40,
                                                      width: 40,
                                                      decoration: BoxDecoration(
                                                        color: Colors.black
                                                            .withValues(
                                                                alpha: 0.6),
                                                        borderRadius:
                                                            BorderRadius
                                                                .circular(8),
                                                      ),
                                                      child: Center(
                                                        child: Text(
                                                          "+${images.length - 4}",
                                                          style: const TextStyle(
                                                              color:
                                                                  Colors.white,
                                                              fontWeight:
                                                                  FontWeight
                                                                      .bold),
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
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Expanded(
                                    child: Text(
                                      product.productName,
                                      maxLines: 2,
                                      overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(
                                        fontSize: 16,
                                        fontWeight: FontWeight.w700,
                                        fontFamily: AppFonts.timesNewRoman,
                                        color: themeBlack
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 10),
                                  if (widget.showFollowButton)
                                    FollowButton(
                                      productId: widget.productId,
                                      auctionId: widget.auctionId,
                                      isFollow: product.isFollow,
                                      isLoading: isLoading,
                                      buttonColor: primaryColor,
                                      followingButtonColor: primaryColor.withValues(alpha: 0.2),
                                      followingButtonTextColor: themeBlack2.withValues(alpha: 0.8),
                                      buttonTextColor: themeBlack2.withValues(alpha: 0.8),
                                    ),
                                ],
                              ),
                              const HeightGap(gap: 0.010),
                              if (widget.isUpcomingAuction)
                                PriceRowContainer(
                                    label: "Auction Start",
                                    amount: widget.startDate ?? ""),
                              if (widget.isUpcomingAuction)
                                const HeightGap(gap: 0.010),
                              if (!widget.isUpcomingAuction)
                                const HeightGap(gap: 0.010),
                              PriceRowContainer(
                                label: widget.isPastAuction
                                    ? "Auction Closed on"
                                    : "Auction Closes",
                                amount: widget.auctionTime,
                              ),
                              const HeightGap(gap: 0.010),
                              PriceRowContainer(
                                label: "Reserved Price",
                                amount: "${product.reservePrice} INR",
                              ),
                              const HeightGap(gap: 0.010),
                              if (!widget.isUpcomingAuction)
                                if (widget.showcurrentbid && !widget.others)
                                  PriceRowContainer(
                                    label: widget.isPastAuction
                                        ? "Last Bid"
                                        : "Current Bid",
                                    amount: _currentBid != null
                                        ? "$_currentBid INR"
                                        : widget.bidAmount??"",
                                  ),
                              if (!widget.isUpcomingAuction)
                                const HeightGap(gap: 0.010),
                              PriceRowContainer(
                                label: "Estimate",
                                amount: "${product.estimatePrice} INR",
                              ),
                              const HeightGap(gap: 0.010),
                              Html(
                                data: product.productDescription,
                              ),
                              if (_showsBidHistory)
                                DetailSection(
                                  title: "Bid History",
                                  child: AuthService.instance.isGuestUser
                                      ? Center(
                                          child: TextButton(
                                            onPressed: requireLogin,
                                            child: const Text(
                                              "Login to see the bid history",
                                              style:
                                                  TextStyle(color: themeBlack),
                                            ),
                                          ),
                                        )
                                      : BidHistorySection(
                                          loader: _historyLoader,
                                          onRetry: _loadBidHistory,
                                        ),
                                ),
                              if (widget.showFollowButton) _infoSections(),
                              if (!widget.isUpcomingAuction && !widget.others)
                                const HeightGap(gap: 0.01),
                              InfoCard(
                                sellerName: product.sellerInfo?.sellerName ??
                                    "Unknown Seller",
                                sellerMobile:
                                    product.sellerInfo?.sellerMobile ??
                                        "No mobile",
                                sellerEmail: product.sellerInfo?.sellerEmail ??
                                    "No email",
                                sellerImage: product.sellerInfo?.sellerPhoto ??
                                    "Unknown Seller",
                              ),
                              const HeightGap(gap: 0.010),
                              const HeightGap(gap: 0.010),
                            ],
                          ),
                        ),
                      ),
        bottomNavigationBar: (widget.showBottomBar && (widget.activeStatus))
            ? _bottomBar()
            : null,
      );
    });
  }

  Widget _infoSections() {
    return Consumer<CMSProvider>(builder: (context, provider, _) {
      final info = provider.listingDetail;

      Widget section(String title, String? text) => DetailSection(
            title: title,
            child: info == null && provider.isLoading
                ? buildContactInfoShimmer()
                : (text ?? "").trim().isEmpty
                    ? const Text("Not available right now.")
                    : Html(data: text),
          );

      return Column(
        children: [
          section("What will the transport cost?", info?.transportCost),
          section("Purchasing info", info?.purchaseInfo),
          section("Contact Info", info?.contactInfo),
        ],
      );
    });
  }

  Widget _bottomBar() {
    return Consumer2<ProfileProvider, AuctionProvider>(
        builder: (context, profileProvider, auctionProvider, _) {
      final depositPaid = profileProvider.profile?.depositPaid ?? false;
      final product = auctionProvider.getProductDetails(widget.productId);

      developerPrint("ffffffff   $depositPaid");

      final bottomInset = MediaQuery.of(context).viewInsets.bottom;
      return AnimatedPadding(
        duration: const Duration(milliseconds: 0),
        curve: Curves.linear,
        padding: EdgeInsets.only(bottom: bottomInset),
        child: SafeArea(
          child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              decoration: BoxDecoration(
                color: appWhite,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.08),
                    blurRadius: 8,
                    offset: const Offset(0, -2),
                  ),
                ],
              ),
              child: Consumer<BidPaymentProvider>(
                builder: (context, provider, _) {
                  return PlaceBidRow(
                    controller: bidController,
                    focusNode: _bidFocus,
                    onAddStep: _showsLiveBid ? _addBidStep : null,
                    quickAmounts: _showsLiveBid ? _quickAmounts : const [],
                    depositPaid: depositPaid,
                    isLoading: provider.isLoading,
                    onLockedTap: () {
                      if (requireLogin()) {
                        return;
                      }
                      openFilterBottomSheet(context);
                    },
                    onPlaceBid: () async {
                      if (requireLogin()) {
                        return;
                      }
                        if (provider.isLoading) return;

                        final enteredAmount = int.tryParse(bidController.text.trim()) ?? 0;

                        if (enteredAmount <= 0) {
                          showSnackBar("Enter valid bid amount", context);
                          return;
                        }

                        if (product == null) return;

                        // The next amount fills in after a bid, so a quick
                        // second tap must not place another bid.
                        final lastBidAt = _lastBidAt;
                        if (lastBidAt != null &&
                            DateTime.now().difference(lastBidAt) <
                                const Duration(seconds: 2)) {
                          return;
                        }

                        final nextBid = _nextBid;
                        if (nextBid != null && enteredAmount < nextBid) {
                          showSnackBar(
                              "Bid must be at least $nextBid", context);
                          return;
                        }

                        final sellerId = product.sellerInfo?.id;

                        if (sellerId == null) {
                          ToastUtil.showErrorToast("Seller info not available");
                          return;
                        }

                        final success = await provider.createBidOrder(
                          context: context,
                          amount: enteredAmount,
                          auctionId: widget.auctionId,
                          productId: widget.productId,
                          sellerId: sellerId,
                        );

                        if (!context.mounted) return;

                        if (success) {
                          _lastBidAt = DateTime.now();
                          FocusScope.of(context).unfocus();
                          bidController.clear();
                          _autoFilled = "";
                          _loadBidHistory();
                        }
                        if (_showsLiveBid) _loadCurrentBid();

                    },
                  );
                },
              )),
        ),
      );
    });
  }

  Widget _buildShimmer() {
    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Shimmer.fromColors(
            baseColor: Colors.grey.shade300,
            highlightColor: Colors.grey.shade100,
            child: Container(
              height: 220,
              width: double.infinity,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          ),
          const SizedBox(height: 20),
          Shimmer.fromColors(
            baseColor: Colors.grey.shade300,
            highlightColor: Colors.grey.shade100,
            child: Container(height: 20, width: 200, color: Colors.white),
          ),
          const SizedBox(height: 10),
          Shimmer.fromColors(
            baseColor: Colors.grey.shade300,
            highlightColor: Colors.grey.shade100,
            child: Container(height: 18, width: 120, color: Colors.white),
          ),
        ],
      ),
    );
  }

  void _showImagePreview(
      BuildContext context,
      List<String> images,
      int initialIndex,
      ) {
    showDialog(
      context: context,
      barrierDismissible: true,
      barrierColor: Colors.black.withValues(
        alpha: 0.65,
      ),
      builder: (context) {
        return Dialog(
          backgroundColor: Colors.white,
          elevation: 0,
          insetPadding: const EdgeInsets.symmetric(
            horizontal: 20,
            vertical: 80,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          clipBehavior: Clip.antiAlias,
          child: _ImageZoomViewer(
            images: images,
            initialIndex: initialIndex,
          ),
        );
      },
    );
  }
}

class _ImageZoomViewer extends StatefulWidget {
  final List<String> images;
  final int initialIndex;

  const _ImageZoomViewer({
    required this.images,
    required this.initialIndex,
  });

  @override
  State<_ImageZoomViewer> createState() =>
      _ImageZoomViewerState();
}

class _ImageZoomViewerState
    extends State<_ImageZoomViewer> {

  late final PageController _pageController;

  int _currentIndex = 0;

  bool _isZoomed = false;

  @override
  void initState() {
    super.initState();

    _currentIndex = widget.initialIndex;

    _pageController = PageController(
      initialPage: widget.initialIndex,
    );
  }

  @override
  void dispose() {
    _pageController.dispose();

    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height:
      MediaQuery.of(context).size.height * 0.65,
      width: double.infinity,
      child: Stack(
        children: [

          PageView.builder(
            controller: _pageController,
            itemCount: widget.images.length,

            // When zoomed, the finger moves the photo instead of the page
            physics: _isZoomed ? const NeverScrollableScrollPhysics() : null,

            onPageChanged: (index) {
              setState(() {
                _currentIndex = index;
                _isZoomed = false;
              });
            },

            itemBuilder: (context, index) {
              return TapZoomImage(
                onZoomChanged: (isZoomed) {
                  setState(() {
                    _isZoomed = isZoomed;
                  });
                },
                child: CustomCachedImage(
                  imageUrl: widget.images[index],
                  zoomable: true,
                  width: double.infinity,
                  height: double.infinity,
                  fit: BoxFit.cover,
                ),
              );
            },
          ),

          Positioned(
            top: 12,
            right: 12,
            child: GestureDetector(
              onTap: () {
                NavigationService.pop();
              },
              child: Container(
                height: 30,
                width: 30,
                decoration: BoxDecoration(
                  color: Colors.black.withValues(
                    alpha: 0.55,
                  ),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.close,
                  color: Colors.white,
                  size: 22,
                ),
              ),
            ),
          ),

          if (widget.images.length > 1)
            Positioned(
              top: 15,
              left: 15,
              child: Container(
                padding:
                const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 5,
                ),
                decoration: BoxDecoration(
                  color: Colors.black.withValues(
                    alpha: 0.55,
                  ),
                  borderRadius:
                  BorderRadius.circular(20),
                ),
                child: Text(
                  '${_currentIndex + 1}/${widget.images.length}',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),

          if (widget.images.length > 1)
            Positioned(
              bottom: 15,
              left: 0,
              right: 0,
              child: Row(
                mainAxisAlignment:
                MainAxisAlignment.center,
                children: List.generate(
                  widget.images.length,
                      (index) {
                    return AnimatedContainer(
                      duration:
                      const Duration(
                        milliseconds: 250,
                      ),
                      margin:
                      const EdgeInsets.symmetric(
                        horizontal: 3,
                      ),
                      height: 6,
                      width:
                      _currentIndex == index
                          ? 18
                          : 6,
                      decoration: BoxDecoration(
                        color:
                        _currentIndex == index
                            ? primaryColor
                            : Colors.grey.shade400,
                        borderRadius:
                        BorderRadius.circular(10),
                      ),
                    );
                  },
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class FullImageGallery extends StatefulWidget {
  final List<String> images;

  const FullImageGallery({super.key, required this.images});

  @override
  State<FullImageGallery> createState() => _FullImageGalleryState();
}

class _FullImageGalleryState extends State<FullImageGallery> {
  bool _isZoomed = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(),
      body: PageView.builder(
        itemCount: widget.images.length,
        physics: _isZoomed ? const NeverScrollableScrollPhysics() : null,
        onPageChanged: (_) => setState(() => _isZoomed = false),
        itemBuilder: (context, index) {
          return TapZoomImage(
            onZoomChanged: (isZoomed) {
              setState(() {
                _isZoomed = isZoomed;
              });
            },
            child: CustomCachedImage(
              imageUrl: widget.images[index],
              zoomable: true,
              fit: BoxFit.contain,
            ),
          );
        },
      ),
    );
  }
}
