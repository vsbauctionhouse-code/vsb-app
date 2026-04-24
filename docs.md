# Galleria — Flutter Project Architecture Guide

This document describes the complete code structure, conventions, and patterns used in this Flutter project. Any new feature or fix must follow these rules exactly.

---

## 1. Tech Stack

- **Flutter** (Dart) — mobile app
- **State Management** — `provider` package (`ChangeNotifier`)
- **HTTP** — `http` package via custom `api_helper.dart`
- **Local Storage** — `hive` (cart) + `shared_preferences` via `StorageService`
- **Real-time** — `socket_io_client` via `SocketService` singleton
- **Push Notifications** — `firebase_messaging` + `flutter_local_notifications`
- **Navigation** — `NavigationService` (global navigator key, no context needed)
- **Font** — Times New Roman (custom, family: `TimesNewRoman`)

---

## 2. Folder Structure

```
lib/
├── core/
│   ├── constants/
│   │   ├── api_endpoint.dart       ← ALL API URLs defined here as static const
│   │   ├── app_assets.dart         ← All asset paths
│   │   ├── app_fonts.dart          ← Font family names
│   │   └── colors.dart             ← All theme colors as const
│   ├── network/
│   │   └── api_helper.dart         ← callGetApi(), sendJson(), sendMultipart(), sendDelete()
│   ├── services/
│   │   ├── navigation_service.dart ← NavigationService.push/pop/pushAndRemoveUntil
│   │   └── storage_service.dart    ← getString(), setString(), getBool() wrappers
│   ├── utils/
│   │   ├── provider_ref.dart       ← Global provider accessors (no context needed)
│   │   └── run_after_build.dart    ← runAfterBuild() helper
│   ├── common/
│   │   ├── common_text.dart        ← CommonText widget
│   │   ├── dimensions.dart         ← screenWidth(), screenHeight(), HeightGap, WidthGap
│   │   ├── navigation.dart         ← changeScreen(), replaceScreen(), clearAndNavigate()
│   │   ├── custom_tab_bar.dart
│   │   └── toaster.dart            ← showSnackBar()
│   ├── constant/                   ← Legacy folder (kept for compatibility)
│   │   ├── api_url.dart            ← Use ApiEndpoint instead for new code
│   │   ├── app_assets.dart
│   │   ├── app_fonts.dart
│   │   └── colors.dart
│   ├── Launcher/
│   │   └── app_launcher.dart       ← Auth flow router (splash → home/login/otp/signup)
│   └── widgets/                    ← ALL reusable widgets (see Section 5)
├── modules/                        ← Feature modules (see Section 3)
├── socket/
│   ├── provider/socket_provider.dart
│   └── socket_service/socket_service.dart  ← SocketService singleton
├── notification_service/
│   └── notification_service.dart
└── main.dart                       ← App entry, MultiProvider setup
```

---

## 3. Module Structure

Every feature module follows this exact folder pattern:

```
modules/
└── feature_name/
    ├── model/          ← Response models with fromJson/toJson
    ├── provider/       ← ChangeNotifier provider (business logic + state)
    ├── repository/     ← API calls only (no UI logic)  ← ADD THIS for new modules
    ├── views/          ← Screen widgets (use screens/ for existing modules)
    └── widgets/        ← Feature-specific reusable widgets
```

### Existing Modules

| Module | Purpose |
|--------|---------|
| `Authentication` | Login, OTP, Signup, AuthProvider |
| `home` | HomeScreen, Search, Filter, Notifications |
| `Auctions` | Live, Upcoming, Past auctions + Bidding |
| `Auctions/deposit` | Deposit payment, bid payment, current bid |
| `Auctions/Live_Auction` | Live auction screen, bid screen, lot screen, follow |
| `Buy Now` | Buy Now product listing & detail |
| `Bag` | Cart (Hive local storage) |
| `Category` | Category & subcategory browsing |
| `Profile` | Profile, Address, Favourites, CMS pages, Bidding history |
| `sell_with_us` | Seller submission form |
| `splash` | Splash screen |

---

## 4. Provider Registration Rules

All providers are registered manually in `main.dart` via `MultiProvider`. There is no `get_it` / `injectable` — do NOT add it.

### How to register a new Provider

**Step 1** — Create `modules/feature_name/provider/feature_provider.dart` extending `ChangeNotifier`.

**Step 2** — Add to `MultiProvider` in `main.dart`:

```dart
ChangeNotifierProvider(create: (context) => FeatureProvider()),
```

**Step 3** — Add accessor to `core/utils/provider_ref.dart`:

```dart
FeatureProvider featureProvider() =>
    Provider.of<FeatureProvider>(NavigationService.context!, listen: false);
```

---

## 5. Reusable Widgets (core/widgets/)

Always use these instead of raw Flutter widgets:

| Widget | Usage |
|--------|-------|
| `CommonText` | All text. Props: `text`, `fontSize`, `fontWeight`, `color`, `maxLines`, `overflow`, `decoration` |
| `AppButton` | Primary button. Props: `text`, `onTap`, `height`, `radius`, `backgroundColor`, `textColor`, `isLoading`, `isDisabled` |
| `CustomAppBar` | App bar. Props: `title`, `actions`, `backgroundColor`, `centerTitle` |
| `CustomTextField` | Form field with label. Props: `label`, `hintText`, `controller`, `isRequired`, `isDropdown`, `isDescription`, `maxLines` |
| `SearchFilterRow` | Search bar with optional filter button. Props: `controller`, `onChanged`, `onFilterTap`, `readOnly`, `onTap` |
| `TitleActionRow` | Section header with "View All" link. Props: `title`, `actionText`, `onActionTap` |
| `HeightGap` | Vertical spacing. `HeightGap(gap: 0.01)` = 1% of screen height |
| `WidthGap` | Horizontal spacing. `WidthGap(gap: 0.02)` = 2% of screen width |
| `SwipeToStartButton` | Swipe-to-confirm button. Props: `onComplete` |
| `FollowButton` | Follow/unfollow toggle. Props: `lotId`, `productId`, `auctionId`, `initialFollowing` |

### Shimmer widgets (core/widgets/shimmer_effects.dart)

| Function | Use |
|----------|-----|
| `buildProductGridShimmer()` | Product grid loading |
| `buildBuyNowShimmer()` | Buy Now grid loading |
| `buildCategoryGridShimmer()` | Category grid loading |
| `buildCategoryShimmer()` | Category chips loading |
| `buildProfileShimmer()` | Profile form loading |
| `buildBidHistoryShimmer()` | Bid history list loading |
| `buildNotificationShimmer()` | Notification list loading |
| `buildCartListShimmer()` | Cart list loading |
| `buildSellStepOneShimmer()` | Sell form loading |
| `buildContactInfoShimmer()` | Contact info loading |

---

## 6. API Layer Rules — Complete Patterns

### ApiEndpoint (core/constants/api_endpoint.dart)

All URLs are `static const String`. Base URL: `https://vsb.youdoyou.cloud/api/user`

```dart
static const String featureList    = '$apiBaseUrl/feature-list';
static const String featureDetail  = '$apiBaseUrl/feature-detail';
static const String featureCreate  = '$apiBaseUrl/feature-create';
```

---

### api_helper.dart — All Methods

#### GET Request

```dart
// Simple GET
final (response, code) = await callGetApi(
  '${ApiEndpoint.auctionList}?auctionType=live',
);

// GET with multiple query params — always use Uri.replace()
final uri = Uri.parse(ApiEndpoint.productsByAuction).replace(
  queryParameters: {
    '_id': auctionId,
    if (search != null && search.isNotEmpty) 'searchData': search,
  },
);
final (response, code) = await callGetApi(uri.toString());
```

#### POST Request

```dart
await sendJson(
  url: ApiEndpoint.login,
  method: 'POST',
  body: {'email': email},
  onSuccess: (json, code) {
    if (code == 200 || code == 201) {
      final token = json['data']?['token'] ?? '';
    }
  },
  onBadRequest: (json) {
    // handle 400
  },
);
```

#### PUT Request

```dart
await sendJson(
  url: ApiEndpoint.updateProfile,
  method: 'PUT',
  body: {'fullName': name},
  onSuccess: (_, code) => success = code == 200 || code == 201,
  onBadRequest: (_) => success = false,
);
```

#### DELETE Request

```dart
await sendDelete(
  url: '${ApiEndpoint.deleteAddress}/$id',
  onSuccess: (_, code) => success = true,
  onBadRequest: (_) => success = false,
);
```

#### Multipart (File Upload)

```dart
await sendMultipart(
  method: 'POST',
  url: ApiEndpoint.addUserProduct,
  body: {'title': 'My Item', 'description': 'desc'},
  files: {
    'image': '/path/to/single/file.jpg',           // single file
    'images': ['/path/file1.jpg', '/path/file2.jpg'], // multiple files
  },
  onSuccess: (json, code) {
    // handle success
  },
);
```

---

### Complete Repository Example

```dart
@lazySingleton  // annotation for documentation only — no build_runner
class AuctionRepository {
  Future<List<Auction>> fetchAuctions({required String type}) async {
    try {
      final uri = Uri.parse(ApiEndpoint.auctionList).replace(
        queryParameters: {'auctionType': type},
      );
      final (response, code) = await callGetApi(uri.toString());
      if (code == 200 && response != null) {
        return AuctionListResponse.fromJson(response).data;
      }
      return [];
    } catch (e) {
      developerPrint(e);
      return [];
    }
  }

  Future<bool> followAuction({required String auctionId}) async {
    try {
      bool success = false;
      await sendJson(
        url: ApiEndpoint.followAuction,
        body: {'auctionId': auctionId},
        onSuccess: (_, code) => success = code == 200 || code == 201,
        onBadRequest: (_) => success = false,
      );
      return success;
    } catch (e) {
      developerPrint(e);
      return false;
    }
  }
}
```

---

### Complete Provider Examples

#### Fetch list with loading state

```dart
List<Auction> _auctions = [];
List<Auction> get auctions => _auctions;

bool _isLoading = false;
bool get isLoading => _isLoading;

Future<void> fetchAuctions({required String type}) async {
  _isLoading = true;
  notifyListeners();
  try {
    _auctions = await _repo.fetchAuctions(type: type);
  } catch (e) {
    developerPrint(e);
  } finally {
    _isLoading = false;
    notifyListeners();
  }
}
```

#### Fetch multiple lists in parallel

```dart
Future<void> fetchAll() async {
  _isLoading = true;
  notifyListeners();
  try {
    final results = await Future.wait([
      _repo.fetchAuctions(type: 'live'),
      _repo.fetchAuctions(type: 'upcoming'),
      _repo.fetchAuctions(type: 'past'),
    ]);
    _liveAuctions     = results[0];
    _upcomingAuctions = results[1];
    _pastAuctions     = results[2];
  } catch (e) {
    developerPrint(e);
  } finally {
    _isLoading = false;
    notifyListeners();
  }
}
```

#### Action with separate loading state

```dart
bool _isActionLoading = false;
bool get isActionLoading => _isActionLoading;

Future<bool> placeBid({required String productId, required double amount}) async {
  _isActionLoading = true;
  notifyListeners();
  try {
    return await _repo.placeBid(productId: productId, amount: amount);
  } catch (e) {
    developerPrint(e);
    return false;
  } finally {
    _isActionLoading = false;
    notifyListeners();
  }
}
```

---

### Full Flow: Endpoint → Repository → Provider → UI

```
ApiEndpoint.auctionList              (URL constant)
       ↓
AuctionRepository.fetchAuctions()    (raw HTTP call, returns typed data)
       ↓
AuctionProvider.fetchAuctions()      (calls repo, manages _isLoading + notifyListeners)
       ↓
HomeScreen (Consumer<AuctionProvider>)  (reads provider.isLoading + provider.liveAuctions)
       ↓
CommonCarouselSection(auctions: auctions)  (displays auction cards)
       ↓  (onTap)
LiveAuctions(auctionId: auction.id)        (detail screen)
```

---

## 7. Model Pattern

```dart
class AuctionListResponse {
  AuctionListResponse({this.code = 0, this.message = '', this.data = const []});

  final int code;
  final String message;
  final List<Auction> data;

  factory AuctionListResponse.fromJson(Map<String, dynamic> json) {
    return AuctionListResponse(
      code: json['code'] ?? 0,
      message: json['message'] ?? '',
      data: json['data'] != null
          ? List<Auction>.from(json['data'].map((x) => Auction.fromJson(x)))
          : [],
    );
  }
}

class Auction {
  Auction({
    this.id = '',
    this.title = '',
    this.auctionImage = '',
    this.startDate,
    this.endDate,
    this.streamURL,
    this.isFavourite = false,
  });

  final String id;
  final String title;
  final String auctionImage;
  final DateTime? startDate;
  final DateTime? endDate;
  final String? streamURL;
  final bool isFavourite;

  factory Auction.fromJson(Map<String, dynamic> json) {
    return Auction(
      id: json['_id'] ?? '',
      title: json['title'] ?? '',
      auctionImage: json['auctionImage'] ?? '',
      startDate: json['startDate'] != null ? DateTime.tryParse(json['startDate']) : null,
      endDate: json['endDate'] != null ? DateTime.tryParse(json['endDate']) : null,
      streamURL: json['streamURL'],
      isFavourite: json['isFollow'] ?? false,
    );
  }
}
```

All primitive fields default to `''` or `0` or `false` — never null for primitives.

---

## 8. Navigation

```dart
// Push new screen (slide from right)
changeScreen(context, ScreenWidget());

// Replace current screen
replaceScreen(context, ScreenWidget());

// Push and remove all (used after login/logout)
clearAndNavigate(context, ScreenWidget());

// Without context (from providers/repositories)
NavigationService.push(ScreenWidget());
NavigationService.pop();
NavigationService.pushAndRemoveUntil(ScreenWidget());
```

Prefer `changeScreen()` / `replaceScreen()` in UI code (they use `SlideTransitionPageRoute`).
Use `NavigationService` only when no `BuildContext` is available.

---

## 9. Colors (core/constant/colors.dart)

| Constant | Value | Use |
|----------|-------|-----|
| `appWhite` | `Colors.white` | Scaffold backgrounds, cards |
| `themeBlack` | `#040404` | Primary text |
| `greyColor` | `#9B9B9B` | Secondary text, hints |
| `themegrey` | `#F1F1F1` | Light backgrounds |
| `containerGrey` | `#F8F5F1` | Container fills |
| `cardGrey` | `#F1F1F1` | Card backgrounds |
| `cardBgColor` | `#F8F5F1` | Card background |
| `themeRed` | `#FF0000` | Errors, required markers |
| `themeYellow` | `#FCDC2A` | Accents |
| `greenColor` | `#4CAF50` | Success states |

---

## 10. Screen Structure Pattern

```dart
class FeatureScreen extends StatefulWidget {
  const FeatureScreen({super.key});
  @override
  State<FeatureScreen> createState() => _FeatureScreenState();
}

class _FeatureScreenState extends State<FeatureScreen> {
  @override
  void initState() {
    super.initState();
    runAfterBuild(() => context.read<FeatureProvider>().fetchItems());
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<FeatureProvider>(
      builder: (context, provider, _) {
        return Scaffold(
          backgroundColor: appWhite,
          appBar: CustomAppBar(title: 'Feature'),
          body: provider.isLoading
              ? buildProductGridShimmer()
              : provider.items.isEmpty
                  ? const Center(child: Text('No items found'))
                  : ListView.builder(
                      itemCount: provider.items.length,
                      itemBuilder: (context, index) =>
                          FeatureItemCard(item: provider.items[index]),
                    ),
        );
      },
    );
  }
}
```

For detail screens that fetch by ID, use `FutureBuilder`:

```dart
class DetailScreen extends StatefulWidget {
  const DetailScreen({super.key, required this.id});
  final String id;
  @override
  State<DetailScreen> createState() => _DetailScreenState();
}

class _DetailScreenState extends State<DetailScreen> {
  late Future<FeatureItem?> _future;

  @override
  void initState() {
    super.initState();
    _future = featureProvider().fetchDetail(id: widget.id);
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<FeatureItem?>(
      future: _future,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return Scaffold(
            appBar: CustomAppBar(title: '...'),
            body: buildProductGridShimmer(),
          );
        }
        if (snapshot.data == null) {
          return Scaffold(
            appBar: CustomAppBar(title: '...'),
            body: const Center(child: Text('Failed to load')),
          );
        }
        final item = snapshot.data!;
        return Scaffold(appBar: CustomAppBar(title: item.title), body: ...);
      },
    );
  }
}
```

---

## 11. Bottom Sheet Pattern

```dart
showModalBottomSheet(
  context: context,
  isScrollControlled: true,
  backgroundColor: Colors.transparent,
  builder: (_) => Container(
    padding: EdgeInsets.fromLTRB(
      16, 12, 16, MediaQuery.of(context).viewInsets.bottom + 24),
    decoration: const BoxDecoration(
      color: appWhite,
      borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
    ),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Center(
          child: Container(
            height: 4, width: 50,
            margin: const EdgeInsets.only(bottom: 12),
            decoration: BoxDecoration(
              color: Colors.grey.shade300,
              borderRadius: BorderRadius.circular(10),
            ),
          ),
        ),
        // Content...
      ],
    ),
  ),
);
```

---

## 12. Loading / Shimmer Pattern

```dart
provider.isLoading
    ? buildProductGridShimmer()
    : provider.items.isEmpty
        ? const Center(child: Text('No items found'))
        : GridView.builder(
            itemCount: provider.items.length,
            itemBuilder: (context, index) => ItemCard(item: provider.items[index]),
          )
```

---

## 13. Socket Service (Real-time Bidding)

`SocketService` is a singleton connecting to `https://vsb.youdoyou.cloud`.

```dart
final socket = SocketService();

// Join a bid room
await socket.joinBidRoom(auctionId: id, productId: productId);

// Listen for new bids
socket.onNewBid((data) { ... });

// Listen for refresh events
socket.onRefresh((data) { ... });

// Place a bid
await socket.placeBid(productId: productId, amount: 5000.0);

// Clean up listeners
socket.removeAllListeners();
```

Socket reconnects automatically when app resumes (handled by `AppLifecycleHandler` in `main.dart`).

---

## 14. App Launch Flow (AppLauncher)

```
App starts → SplashScreen (2s delay)
       ↓
Check SharedPreferences:
  isGuestUser == true  → HomeScreen
  isSignedUp == false  → SignupScreen
  token == null        → LoginScreen
  isOtpVerified==false → OtpScreen
  all good             → HomeScreen
```

`PrefKeys` constants are defined in `app_launcher.dart`. Use `StorageKeys` from `storage_service.dart` for new code.

---

## 15. Adding a New Feature — Checklist

- [ ] Create `modules/feature_name/model/feature_model.dart`
- [ ] Create `modules/feature_name/provider/feature_provider.dart`
- [ ] Add endpoint(s) to `core/constants/api_endpoint.dart`
- [ ] Add `ChangeNotifierProvider(create: (context) => FeatureProvider())` to `main.dart`
- [ ] Add accessor to `core/utils/provider_ref.dart`
- [ ] Create `modules/feature_name/views/feature_screen.dart`
- [ ] Use `runAfterBuild()` in `initState` for provider calls
- [ ] Use `Consumer<FeatureProvider>` in screen build
- [ ] Use shimmer functions for loading states

---

## 16. Common Mistakes to Avoid

1. **Never** hardcode API URLs — always use `ApiEndpoint` constants
2. **Never** hardcode colors — always use constants from `colors.dart`
3. **Never** use `Text()` directly — always use `CommonText()`
4. **Never** use `Image.network()` directly — wrap with error/loading builders
5. **Always** use `runAfterBuild()` in `initState` for provider calls
6. **Always** use `developerPrint(e)` in catch blocks — never `print()`
7. **Always** default primitive model fields to `''`, `0`, or `false` — never null
8. **Always** use `Uri.replace(queryParameters: {...})` for GET with multiple params
9. **Never** call `notifyListeners()` after `dispose()` — use `finally` blocks carefully
10. **Never** use `Navigator.of(context).push()` directly — use `changeScreen()` or `NavigationService`
