# Homie Stays — Flutter Project Architecture Guide

This document describes the complete code structure, conventions, and patterns used in this Flutter project. Any new feature or fix must follow these rules exactly.

---

## 1. Tech Stack

- **Flutter** (Dart) — mobile app
- **State Management** — `provider` package (`ChangeNotifier`)
- **Dependency Injection** — `get_it` + `injectable` (manually maintained `injection.config.dart` — NOT auto-generated, do NOT run build_runner)
- **HTTP** — `http` package via custom `api_helper.dart`
- **Image Caching** — `cached_network_image` via `CustomCachedImage` widget
- **Navigation** — `NavigationService` (global navigator key, no context needed)
- **Local Storage** — `SharedPreferences` via `StorageService`

---

## 2. Folder Structure

```
lib/
├── core/
│   ├── constants/
│   │   ├── api_endpoint.dart       ← ALL API URLs defined here as static const
│   │   ├── app_assets.dart         ← All asset paths
│   │   ├── app_fonts.dart          ← Font family names
│   │   ├── app_string.dart         ← App-wide string constants
│   │   └── colors.dart             ← All theme colors as const
│   ├── di/
│   │   ├── injection.dart          ← GetIt setup, configureDependencies()
│   │   ├── injection.config.dart   ← MANUALLY maintained DI registrations
│   │   └── register_module.dart    ← SharedPreferences factory
│   ├── network/
│   │   └── api_helper.dart         ← callGetApi(), sendJson(), sendMultipart(), sendDioMultipart()
│   ├── services/
│   │   ├── navigation_service.dart ← NavigationService.push/pop/pushAndRemoveUntil
│   │   └── storage_service.dart    ← getString(), setString() wrappers
│   ├── utils/
│   │   ├── date_format_utils.dart  ← formatDateShort(), formatDateFull(), formatDateRange()
│   │   ├── dimesions.dart          ← screenWidth(), screenHeight(), horizontalPadding(), HeightGap, WidthGap, SectionSpacing, TitleSpacing
│   │   ├── provider_ref.dart       ← Global provider accessors (no context needed)
│   │   ├── run_after_build.dart    ← runAfterBuild() helper
│   │   ├── toast_util.dart         ← ToastUtil.showToast(), showErrorToast()
│   │   └── validators.dart         ← Form validators
│   └── widgets/                    ← ALL reusable widgets (see Section 5)
├── modules/                        ← Feature modules (see Section 3)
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
    ├── repository/     ← API calls only (no UI logic)
    ├── views/          ← Screen widgets (StatelessWidget or StatefulWidget)
    └── widgets/        ← Feature-specific reusable widgets
```

### Existing Modules

| Module | Purpose |
|--------|---------|
| `app_option_section` | Landing screen — choose Homie Stays or Homie Connect |
| `authentication` | Login, OTP, Signup |
| `cms` | Terms, Privacy, FAQ, Help |
| `explore` | Home explore screen, search results, trips/bookings list |
| `host/become_host` | Multi-step host listing form (Stay) |
| `host/become_homie_care` | Multi-step care provider form |
| `host/host_booking` | Host's booking list + details + cancel |
| `host/host_calender` | Host calendar view |
| `host/host_leads` | Host leads wallet |
| `host/host_listing` | Host's property listings |
| `host/host_tabs` | Host bottom navigation tabs |
| `onboard` | Onboarding screens |
| `profile` | User profile, personal info, settings |
| `room_detail` | Property detail, booking confirm & pay |
| `splash` | Splash screen |
| `tabs` | Guest bottom navigation tabs |

---

## 4. Dependency Injection Rules

**CRITICAL: Do NOT run `build_runner`. The `injection.config.dart` is maintained manually.**

### How to register a new Provider + Repository

**Step 1** — Add `@lazySingleton` annotation to both the Repository and Provider class.

**Step 2** — Add imports and registrations to `injection.config.dart`:

```dart
// Add import at top
import 'package:homie_stays/modules/feature/provider/feature_provider.dart' as _iXXX;
import 'package:homie_stays/modules/feature/repository/feature_repository.dart' as _iYYY;

// Inside init() — register repository first (no dependencies)
gh.lazySingleton<_iYYY.FeatureRepository>(() => _iYYY.FeatureRepository());

// Then register provider (depends on repository)
gh.lazySingleton<_iXXX.FeatureProvider>(
  () => _iXXX.FeatureProvider(gh<_iYYY.FeatureRepository>()),
);
```

**Step 3** — Add to `MultiProvider` in `main.dart`:

```dart
ChangeNotifierProvider(create: (context) => getIt<FeatureProvider>()),
```

**Step 4** — Add accessor to `provider_ref.dart`:

```dart
FeatureProvider featureProvider() =>
    Provider.of<FeatureProvider>(NavigationService.context!, listen: false);
```

### Providers NOT registered via GetIt (manual ChangeNotifier)
- `OnboardingProvider` — `ChangeNotifierProvider(create: (_) => OnboardingProvider())`
- `HostTabProvider` — `ChangeNotifierProvider(create: (_) => HostTabProvider())`
- `TabProvider` — `ChangeNotifierProvider(create: (_) => TabProvider())`
- `LocationProvider` — `ChangeNotifierProvider(create: (_) => LocationProvider())`

---

## 5. Reusable Widgets (core/widgets/)

Always use these instead of raw Flutter widgets:

| Widget | Usage |
|--------|-------|
| `CustomText` | All text. Props: `text`, `fontSize`, `fontWeight`, `color`, `maxLines`, `overflow` |
| `CustomSpanText` | Rich text with `<b>bold</b>` HTML-like syntax |
| `MyButton` | Primary button. Props: `onTap`, `buttonText`, `height`, `width`, `isLiquidEnable`, `isLoading`, `buttonColor`, `buttonTextColor`, `buttonFontSize` |
| `CustomAppBar` | App bar with green background. Props: `title`, `actions`, `isBackEnabled` |
| `CustomCachedImage` | Network image with fallback. Props: `imageUrl`, `fallbackImageUrl`, `height`, `width`, `borderRadius`, `fit` |
| `CustomSearchField` | Search input with icon prefix. Props: `label`, `controller`, `onChanged`, `readOnly`, `onTap` |
| `AppInputField` | Standard form field. Props: `hintLabel`, `textLabel`, `controller`, `maxLines`, `maxLength`, `fillColor`, `contentPadding` |
| `CustomProgressIndicator` | Loading spinner |
| `CustomBoxShimmer` | Shimmer placeholder. Props: `height`, `width`, `borderRadius` |
| `SlidingSelectorTab` | Animated tab selector (index-based). Props: `options`, `selectedIndex`, `onChanged`, `value` |
| `SlidingSelector` | Animated tab selector (string-based). Props: `options`, `value`, `onChanged` |
| `LiquidGlass` | Liquid glass effect container. Props: `color`, `borderRadius`, `child` |
| `SvgAsset` | SVG image. Props: `svgUrl`, `height`, `width`, `iconColor` |
| `ServiceCounter` | +/- counter row. Props: `label`, `subtitle`, `count`, `onIncrement`, `onDecrement` |
| `HeightGap` | Vertical spacing. `HeightGap(gap: 0.01)` = 1% of screen height |
| `WidthGap` | Horizontal spacing. `WidthGap(gap: 0.02)` = 2% of screen width |
| `SectionSpacing` | Standard section gap |
| `TitleSpacing` | Small title gap |

---

## 6. API Layer Rules — Complete Patterns

### ApiEndpoint (core/constants/api_endpoint.dart)

All URLs are `static const String`. Base URL: `https://homiestay.youdoyou.cloud/api/user`

Pattern for grouping:
```dart
static const String featureBaseUrl = '$baseUrl/feature';
static const String featureList    = '$featureBaseUrl/list';
static const String featureDetail  = '$featureBaseUrl/detail-page';
static const String featureCancel  = '$featureBaseUrl/cancel';
```

---

### api_helper.dart — All Methods

#### GET Request
```dart
// Simple GET
final (response, code) = await callGetApi(
  '${ApiEndpoint.featureList}?type=upcoming',
);

// GET with multiple query params — always use Uri.replace()
final uri = Uri.parse(ApiEndpoint.featureList).replace(
  queryParameters: {
    'type': type,
    'page': '1',
    if (searchData.isNotEmpty) 'searchData': searchData,  // conditional param
  },
);
final (response, code) = await callGetApi(uri.toString());
```

#### POST Request
```dart
await sendJson(
  url: ApiEndpoint.featureCreate,
  method: 'POST',
  body: {
    'title': title,
    'description': description,
    'amount': amount,
  },
  onSuccess: (json, code) {
    if (code == 200 || code == 201) {
      // handle success
      final id = json['data']?['_id'] ?? '';
    }
  },
  onBadRequest: (json) {
    // handle 400 error
  },
);
```

#### PUT Request
```dart
await sendJson(
  url: ApiEndpoint.featureUpdate,
  method: 'PUT',
  body: {
    'bookingId': bookingId,
    'cancelReason': cancelReason,
    'cancelNote': cancelNote,
  },
  onSuccess: (_, code) => success = code == 200 || code == 201,
  onBadRequest: (_) => success = false,
);
```

#### DELETE Request
```dart
await sendJson(
  url: '${ApiEndpoint.featureDelete}/$id',
  method: 'DELETE',
  body: {},
  onSuccess: (_, code) => success = true,
  onBadRequest: (_) => success = false,
);
```

#### Multipart (File Upload) — http package
```dart
await sendMultipart(
  method: 'POST',
  url: ApiEndpoint.uploadSelfies,
  body: {'title': 'My Place'},
  files: {
    'image': '/path/to/single/file.jpg',          // single file
    'images': ['/path/file1.jpg', '/path/file2.jpg'], // multiple files
  },
  onSuccess: (json, code) {
    // handle success
  },
);
```

#### Multipart (File Upload) — Dio
```dart
final formData = FormData.fromMap({
  'title': 'value',
  'file': await MultipartFile.fromFile(filePath, filename: 'photo.jpg'),
});
await sendDioMultipart(
  url: ApiEndpoint.uploadEndpoint,
  formData: formData,
  isPost: true,
  onSuccess: (json, code) {},
  onError: (msg) {},
);
```

---

### Complete Repository Examples

#### Fetch list (GET)
```dart
Future<List<FeatureItem>> fetchList({
  required String type,
  String searchData = '',
}) async {
  try {
    final uri = Uri.parse(ApiEndpoint.featureList).replace(
      queryParameters: {
        'type': type,
        if (searchData.isNotEmpty) 'searchData': searchData,
      },
    );
    final (response, code) = await callGetApi(uri.toString());
    if (code == 200 && response != null) {
      return FeatureListModel.fromJson(response).data?.data ?? [];
    }
    return [];
  } catch (e) {
    developerPrint(e);
    return [];
  }
}
```

#### Fetch single detail (GET)
```dart
Future<FeatureDetailItem?> fetchDetail({required String id}) async {
  try {
    final (response, code) = await callGetApi(
      '${ApiEndpoint.featureDetail}?id=$id',
    );
    if (code == 200 && response != null) {
      return FeatureDetailModel.fromJson(response).data;
    }
    return null;
  } catch (e) {
    developerPrint(e);
    return null;
  }
}
```

#### Create / Submit (POST)
```dart
Future<String?> createItem({required String title, required num amount}) async {
  try {
    String? createdId;
    await sendJson(
      url: ApiEndpoint.featureCreate,
      method: 'POST',
      body: {'title': title, 'amount': amount},
      onSuccess: (json, code) {
        if (code == 200 || code == 201) {
          createdId = json['data']?['_id'] ?? '';
        }
      },
      onBadRequest: (_) => createdId = null,
    );
    return createdId;
  } catch (e) {
    developerPrint(e);
    return null;
  }
}
```

#### Update (PUT) — returns bool
```dart
Future<bool> updateItem({
  required String id,
  required String reason,
  required String note,
}) async {
  try {
    bool success = false;
    await sendJson(
      url: ApiEndpoint.featureUpdate,
      method: 'PUT',
      body: {'id': id, 'reason': reason, 'note': note},
      onSuccess: (_, code) => success = code == 200 || code == 201,
      onBadRequest: (_) => success = false,
    );
    return success;
  } catch (e) {
    developerPrint(e);
    return false;
  }
}
```

---

### Complete Provider Examples

#### Fetch list with loading state
```dart
List<FeatureItem> _items = [];
List<FeatureItem> get items => _items;

bool _isLoading = false;
bool get isLoading => _isLoading;

Future<void> fetchItems({String searchData = ''}) async {
  _isLoading = true;
  notifyListeners();
  try {
    _items = await _repo.fetchList(type: 'all', searchData: searchData);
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
Future<void> fetchAll({String searchData = ''}) async {
  _isLoading = true;
  notifyListeners();
  try {
    final results = await Future.wait([
      _repo.fetchList(type: 'today', searchData: searchData),
      _repo.fetchList(type: 'upcoming', searchData: searchData),
      _repo.fetchList(type: 'cancelled', searchData: searchData),
    ]);
    _todayList    = results[0];
    _upcomingList = results[1];
    _cancelledList = results[2];
  } catch (e) {
    developerPrint(e);
  } finally {
    _isLoading = false;
    notifyListeners();
  }
}
```

#### Action with separate loading state (PUT/POST)
```dart
bool _isActionLoading = false;
bool get isActionLoading => _isActionLoading;

Future<bool> cancelItem({
  required String id,
  required String reason,
  required String note,
}) async {
  _isActionLoading = true;
  notifyListeners();
  try {
    return await _repo.updateItem(id: id, reason: reason, note: note);
  } catch (e) {
    developerPrint(e);
    return false;
  } finally {
    _isActionLoading = false;
    notifyListeners();
  }
}
```

#### Fetch single detail (used with FutureBuilder in UI)
```dart
// Provider just delegates — no loading state needed (FutureBuilder handles it)
Future<FeatureDetailItem?> fetchDetail({required String id}) async {
  try {
    return await _repo.fetchDetail(id: id);
  } catch (e) {
    developerPrint(e);
    return null;
  }
}
```

---

### Full Flow: Endpoint → Repository → Provider → UI

```
ApiEndpoint.featureList          (URL constant)
       ↓
FeatureRepository.fetchList()    (raw HTTP call, returns typed data)
       ↓
FeatureProvider.fetchItems()     (calls repo, manages _isLoading + notifyListeners)
       ↓
FeatureScreen (Consumer<FeatureProvider>)  (reads provider.isLoading + provider.items)
       ↓
FeatureItemCard(item: items[index])        (displays single item)
       ↓  (onTap)
FeatureDetailScreen(id: item.id)           (FutureBuilder → featureProvider().fetchDetail())
```

---

## 7. Model Pattern

```dart
class FeatureModel {
  FeatureModel({this.code = 0, this.message = '', this.data});

  final num code;
  final String message;
  final FeatureData? data;

  factory FeatureModel.fromJson(Map<String, dynamic> json) {
    return FeatureModel(
      code: json['code'] ?? 0,
      message: json['message'] ?? '',
      data: json['data'] == null ? null : FeatureData.fromJson(json['data']),
    );
  }

  Map<String, dynamic> toJson() => {'code': code, 'message': message, 'data': data?.toJson()};
}
```

All fields default to empty string `''` or `0` — never null for primitives.

---

## 8. Navigation

```dart
// Push new screen
NavigationService.push(ScreenWidget());

// Pop
NavigationService.pop();

// Push and remove all
NavigationService.pushAndRemoveUntil(ScreenWidget());
```

Never use `Navigator.of(context)` directly except inside bottom sheets.

---

## 9. Date Formatting (core/utils/date_format_utils.dart)

```dart
formatDateShort('2024-12-15')          // → "15 December"
formatDateFull('2024-12-15')           // → "15 December 2024"
formatDateRange('2024-12-15', end: '2024-12-20')  // → "15 December – 20 December 2024"
```

Always use these helpers — never use `DateFormat` directly in UI.

---

## 10. Colors (core/constants/colors.dart)

| Constant | Value | Use |
|----------|-------|-----|
| `themeColor` | `#235027` | Primary green — AppBar, buttons, active states |
| `themeLightColor` | `#55A244` | Light green |
| `lightGreenColor` | `#55a244` | Homie Stays section color |
| `themeBlack` | `#202020` | Primary text |
| `themeWhite` | `#FFFFFF` | Card backgrounds |
| `themeGrey` | `#8B939F` | Secondary text, borders |
| `themeBorder` | `#B7B7B7` | Input borders |
| `themeOrange` | `#F39320` | Stars, accents |
| `appBackground` | `#F8F8F8` | Scaffold background |
| `themePink` | Homie Connect section color |
| `themeRed` | Error color |

---

## 11. Screen Structure Pattern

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
          backgroundColor: appBackground,
          appBar: CustomAppBar(title: 'Feature'),
          body: provider.isLoading
              ? Center(child: CustomProgressIndicator())
              : ListView.builder(...),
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
  late Future<ItemModel?> _future;

  @override
  void initState() {
    super.initState();
    _future = featureProvider().fetchDetail(id: widget.id);
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<ItemModel?>(
      future: _future,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return Scaffold(appBar: CustomAppBar(title: '...'), body: Center(child: CustomProgressIndicator()));
        }
        if (snapshot.data == null) {
          return Scaffold(appBar: CustomAppBar(title: '...'), body: Center(child: CustomText(text: 'Failed to load')));
        }
        final d = snapshot.data!;
        return Scaffold(...);
      },
    );
  }
}
```

---

## 12. Bottom Sheet Pattern

```dart
showModalBottomSheet(
  context: context,
  isScrollControlled: true,
  backgroundColor: Colors.transparent,
  builder: (_) => Container(
    padding: EdgeInsets.fromLTRB(20, 12, 20, MediaQuery.of(context).viewInsets.bottom + 24),
    decoration: const BoxDecoration(
      color: themeWhite,
      borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
    ),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        // Drag handle
        Center(
          child: Container(
            height: 4, width: 50,
            margin: const EdgeInsets.only(bottom: 12),
            decoration: BoxDecoration(
              color: themeGrey.withOpacity(0.3),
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

## 13. Loading / Shimmer Pattern

```dart
provider.isLoading
    ? ListView.builder(
        itemCount: 4,
        itemBuilder: (_, __) => Padding(
          padding: const EdgeInsets.symmetric(vertical: 7),
          child: CustomBoxShimmer(borderRadius: 12, height: 114),
        ),
      )
    : items.isEmpty
        ? Center(child: CustomText(text: 'No items found', color: themeGrey))
        : ListView.builder(
            itemCount: items.length,
            itemBuilder: (context, index) => ItemCard(item: items[index]),
          )
```

---

## 14. Homie Connect vs Homie Stays (Module Switching)

The app has two modes set via `ExploreProvider.selectedOption`:
- `"homie_stays"` — uses `/stay-booking/*` endpoints
- `"homie_connect"` — uses `/connect-booking/*` endpoints

This is set in `AppOptionSection` before navigating to `TabsPage`. The `ExploreRespositary` and `RoomRepositary` check this value to switch endpoints. `PropertyDetailScreen` accepts `isConnect: bool` — when true, hides the booking bottom bar.

---

## 15. Host Booking Module (Complete Example)

This is the most recently built module and is the best reference for new features.

**Files:**
- `modules/host/host_booking/model/fetch_all_host_booking_model.dart` — list model
- `modules/host/host_booking/model/fetch_host_booking_details_model.dart` — detail model
- `modules/host/host_booking/repository/host_booking_repository.dart` — API calls
- `modules/host/host_booking/provider/host_booking_provider.dart` — state management
- `modules/host/host_booking/views/host_booking_screen.dart` — list screen with 3-tab selector + search
- `modules/host/host_booking/views/host_booking_details_screen.dart` — detail screen with FutureBuilder + cancel FAB + cancel bottom sheet
- `modules/host/host_booking/widgets/booking_item_card.dart` — list item card

**API Endpoints used:**
- `GET /host/booking-list?type=today|upcoming|cancelled&searchData=...`
- `GET /host/detail-page?bookingId=...`
- `PUT /host/booking-cancel` body: `{bookingId, cancelReason, cancelNote}`

---

## 16. Common Mistakes to Avoid

1. **Never** run `build_runner` — `injection.config.dart` is manual
2. **Never** use `Navigator.of(context).push()` — always use `NavigationService.push()`
3. **Never** hardcode colors — always use constants from `colors.dart`
4. **Never** use `Text()` directly — always use `CustomText()`
5. **Never** use `Image.network()` — always use `CustomCachedImage()`
6. **Always** add `@lazySingleton` to both Repository and Provider
7. **Always** register in `injection.config.dart` AND `main.dart` AND `provider_ref.dart`
8. **Always** use `runAfterBuild()` in `initState` for provider calls
9. **Always** use `developerPrint(e)` in catch blocks — never `print()`
10. **Always** use `formatDateFull/formatDateRange` from `date_format_utils.dart` for dates
11. Repository folder is sometimes named `repository/` and sometimes `repositary/` — match the existing module's naming when adding to it
12. Profile module uses `repo/` instead of `repository/`

---

## 17. Adding a New Feature — Checklist

- [ ] Create `modules/feature_name/model/feature_model.dart`
- [ ] Create `modules/feature_name/repository/feature_repository.dart` with `@lazySingleton`
- [ ] Create `modules/feature_name/provider/feature_provider.dart` with `@lazySingleton`
- [ ] Create `modules/feature_name/views/feature_screen.dart`
- [ ] Add endpoint to `core/constants/api_endpoint.dart`
- [ ] Register repository in `injection.config.dart` (import + `gh.lazySingleton`)
- [ ] Register provider in `injection.config.dart` (import + `gh.lazySingleton` with repo dependency)
- [ ] Add `ChangeNotifierProvider(create: (context) => getIt<FeatureProvider>())` to `main.dart`
- [ ] Add accessor function to `core/utils/provider_ref.dart`

---

## 18. API Service Class — Exact Source (core/network/api_helper.dart)

This is the ONLY file used for all HTTP calls. Never use `http` or `dio` directly in repositories.

### Function Signatures

```dart
// GET — returns (responseBody, statusCode)
Future<(dynamic, int)> callGetApi(String url, {int blockToast = 1000})

// POST / PUT / DELETE — JSON body
Future<void> sendJson({
  String method = 'POST',           // 'POST' | 'PUT' | 'DELETE'
  required String url,
  required Map<String, dynamic> body,
  required void Function(Map<String, dynamic> json, int statusCode) onSuccess,
  void Function(Map<String, dynamic> json)? onBadRequest,
  bool shouldEncode = true,
})

// Multipart file upload — uses http package
Future<void> sendMultipart({
  required String method,           // 'POST' | 'PUT'
  required String url,
  required Map<String, String> body,
  required void Function(Map<String, dynamic>, int code) onSuccess,
  Map<String, dynamic>? files,      // key → String (single) or List<String> (multiple)
  BuildContext? context,
})

// Multipart file upload — uses Dio
Future<void> sendDioMultipart({
  required String url,
  required FormData formData,
  bool isPost = true,               // false = PUT
  required void Function(Map<String, dynamic> data, int) onSuccess,
  void Function(String message)? onError,
})
```

### Auto-handled by api_helper (you don't need to do these manually)
- Adds `Authorization: <token>` header from `StorageService`
- Adds `Content-Type: application/json` for JSON requests
- Adds `hosttype` header if set in storage
- On **401** → clears storage + shows toast + redirects to Login
- On **400** → shows error toast from `response['message']`
- On **500+** → shows generic error toast

### Status codes treated as success in sendJson
`200, 201, 202, 204` → calls `onSuccess`

---

## 19. Reusable Widgets — Exact Signatures from Source

### CustomText (core/widgets/custom_text.dart)
```dart
CustomText({
  required String text,
  double fontSize = 16,
  Color? color = themeBlack,        // default: themeBlack
  FontWeight fontWeight = FontWeight.normal,
  double? height,                   // line height
  TextAlign textAlign = TextAlign.start,
  FontStyle? fontStyle,
  int? maxLines,
  TextOverflow? overflow,
  TextDecoration? decoration,
  Color? decorationColor,
  double? letterSpacing,
})
```

### CustomSpanText (core/widgets/custom_text.dart)
Parses `<b>text</b>` tags as bold. First positional arg is the text string.
```dart
CustomSpanText(
  '<b>Label:</b> value text here',
  fontSize: 13,
  boldFontSize: 13,
  color: themeBlack,
  boldColor: themeBlack,
  fontWeight: FontWeight.w400,
  boldFontWeight: FontWeight.w800,
  textAlign: TextAlign.start,
  maxLines: null,
  underlineBold: false,             // underline the bold parts
  underlineColor: null,
)
```

### MyButton (core/widgets/buttons.dart)
```dart
MyButton({
  required VoidCallback onTap,
  required String buttonText,
  double height = 46,
  double? width,                    // null = wrap content
  double borderRadius = 28,
  bool isLiquidEnable = true,       // false = solid color button
  Color buttonColor = themeColor,
  Color? buttonTextColor = themeWhite,
  double buttonFontSize = 16,
  FontWeight fontWeight = FontWeight.w700,
  bool isLoading = false,           // shows spinner instead of text
  Widget? prefixIcon,
  Widget? suffix,
  Color liquidColor = Colors.white,
  BorderRadius? liquidBorderRadius,
  // liquid glass effect params (usually leave as defaults):
  double liquidBlur = 5.0,
  double liquidOpacity = 0.15,
  double refraction = 0.63,
  double depth = 0.54,
})
```

### CustomAppBar (core/widgets/custom_appBar.dart)
```dart
CustomAppBar({
  required String title,
  VoidCallback? onTap,              // custom back button action
  List<Widget>? actions,
  bool isBackEnabled = true,
})
// preferredSize = Size.fromHeight(66)
// background = themeColor (dark green)
// title style = white, 18px, w700
```

### CustomScaffold (core/widgets/custom_scaffold.dart)
Guest-side scaffold with green header bar.
```dart
CustomScaffold({
  String title = '',
  bool canBack = true,
  required Widget body,
  Widget? bottomNavigationBar,
  Color? backgroundColor,
  Function? onBack,
})
```

### CustomHostScaffold (core/widgets/custom_scaffold.dart)
Host-side scaffold — plain white AppBar, no back button.
```dart
CustomHostScaffold({
  String title = '',
  Widget? body,
})
```

### CustomCachedImage (core/widgets/custom_cached_image.dart)
```dart
CustomCachedImage({
  required String imageUrl,
  double? height,
  double? width,                    // null = full screen width
  BoxFit fit = BoxFit.fill,
  double borderRadius = 12,         // applied via ClipRRect
  String fallbackImageUrl = 'https://cdn-icons-png.flaticon.com/512/2748/2748558.png',
})
// Shows shimmer while loading, fallback image on error
// Auto-scales for tablets (screenWidth >= 600 → 1.5x)
```

### CustomSearchField (core/widgets/App_input_field.dart)
Rounded search bar with green circle search icon prefix.
```dart
CustomSearchField({
  required String label,            // placeholder text
  required TextEditingController controller,
  ValueChanged<String>? onChanged,
  bool readOnly = false,
  VoidCallback? onTap,              // use for read-only tap
  Widget? suffixIcon,
  FocusNode? focusNode,
  Color? fillColor = Colors.white,
  TextInputType? keyboardType,
})
```

### AppInputField (core/widgets/App_input_field.dart)
Standard form text field with validation support.
```dart
AppInputField({
  String hintLabel = '',
  String textLabel = '',            // label shown above field via LabelWidget
  TextEditingController? controller,
  bool readOnly = false,
  bool obscureText = false,
  int maxLines = 1,
  int? maxLength,
  Color? fillColor = Colors.white,
  EdgeInsetsGeometry? contentPadding,
  Widget? suffixIcon,
  Widget? prefixIcon,
  TextInputType? keyboardType,
  FormFieldValidator<String>? validator,
  Function(String)? onChanged,
  VoidCallback? onTap,
  bool enableFloatingLabel = false,
  List<TextInputFormatter>? inputFormatters,
})
```

### CustomProgressIndicator (core/widgets/custom_progress_indicator.dart)
Animated rotating SVG spinner.
```dart
CustomProgressIndicator({
  Color color = Color.fromRGBO(207, 216, 220, 1),  // spinner color
  double height = 40,
  Color progressColor = themeColor,
})
// Use: Center(child: CustomProgressIndicator())
```

### CustomBoxShimmer (core/widgets/custom_shimmer.dart)
Shimmer loading placeholder box.
```dart
CustomBoxShimmer({
  double height = 15,
  double width = 70,
  double borderRadius = 3,
  double verticalPadding = 3,
  double horizontalPadding = 0,
})
```

### CustomShimmer (core/widgets/custom_shimmer.dart)
Wrap any widget with shimmer effect.
```dart
CustomShimmer({
  required Widget child,
})
```

### SlidingSelectorTab (core/widgets/sliding_selector.dart)
Animated tab bar — index-based. Use this for screens with multiple tabs.
```dart
SlidingSelectorTab({
  required List<String> options,    // e.g. ['Today', 'Upcoming', 'Cancelled']
  required ValueChanged<int> onChanged,  // returns selected index
  required String value,            // current selected label string
  int selectedIndex = 0,
})
```

### SlidingSelector (core/widgets/sliding_selector.dart)
Animated tab bar — string-based.
```dart
SlidingSelector({
  required List<String> options,
  required ValueChanged<String> onChanged,  // returns selected string
  required String value,            // current selected string
})
```

### LiquidGlass (core/widgets/liquid_glass.dart)
Frosted glass effect container. Used for cards, buttons, tab bars.
```dart
LiquidGlass({
  required Widget child,
  Color color = Colors.white,       // tint color
  BorderRadius? borderRadius,       // default: BorderRadius.circular(40)
  bool isLiquidEnable = true,       // false = renders child directly (no effect)
  double blur = 5.0,
  double opacity = 0.15,
  double refraction = 0.63,
  double depth = 0.54,
  double dispersion = 0.79,
  double frost = 0.27,
  double reflection = 0.8,
  double lightAngle = -45.0,
  double lightIntensity = 0.8,
  EdgeInsetsGeometry? padding,
})
```

### SvgAsset (core/widgets/svg_asset.dart)
Renders SVG from assets.
```dart
SvgAsset({
  required String svgUrl,           // asset path e.g. AppAssets.searchIconSvg
  Color? iconColor,                 // tint color
  double height = 22,
  double width = 22,
  bool isUsedcolorFilter = true,
})
```

### ServiceCounter (core/widgets/service_counter.dart)
+/- counter row for guest counts.
```dart
ServiceCounter({
  required String label,            // e.g. 'Adults'
  String? subtitle,                 // e.g. 'Age 13 or above'
  required int count,
  required VoidCallback onIncrement,
  required VoidCallback onDecrement,
})
```

### Spacing Widgets (core/utils/dimesions.dart)
```dart
HeightGap(gap: 0.01)    // SizedBox height = screenHeight * 0.01
WidthGap(gap: 0.02)     // SizedBox width  = screenWidth  * 0.02
SectionSpacing()        // HeightGap(gap: 0.03) — between major sections
TitleSpacing()          // HeightGap(gap: 0.01) — between title and content

// Functions (use in padding/sizing):
horizontalPadding()     // screenWidth * 0.04
screenWidth()           // MediaQuery width
screenHeight()          // MediaQuery height

// Constant margins (use in Padding):
Dimensions.horizontalMargin  // 12.0
Dimensions.verticalMargin    // 12.0
```

---

## 20. Widget Usage Decision Guide

| Situation | Use |
|-----------|-----|
| Any text | `CustomText` |
| Text with bold parts | `CustomSpanText('<b>bold</b> normal')` |
| Primary action button | `MyButton(isLiquidEnable: false)` |
| Glass-effect button | `MyButton(isLiquidEnable: true)` |
| Loading button | `MyButton(isLoading: true)` |
| Screen with green header | `CustomScaffold` (guest) or `CustomAppBar` |
| Host screen header | `CustomHostScaffold` |
| Network image | `CustomCachedImage` |
| Search bar | `CustomSearchField` |
| Form input | `AppInputField` |
| Loading state | `CustomProgressIndicator` |
| Skeleton loading | `CustomBoxShimmer` |
| Tab switcher (index) | `SlidingSelectorTab` |
| Tab switcher (string) | `SlidingSelector` |
| Glass card/container | `LiquidGlass` |
| SVG icon | `SvgAsset` |
| Guest count +/- | `ServiceCounter` |
| Vertical space | `HeightGap` / `SectionSpacing` / `TitleSpacing` |
| Horizontal space | `WidthGap` |
