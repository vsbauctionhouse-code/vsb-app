import 'package:Galleria/core/constant/app_assets.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../../core/common/dimensions.dart';
import '../../../../core/constant/colors.dart';
import '../../../../core/widgets/custom_appbar.dart';
import '../provider/notification_provider.dart';

class NotificationScreen extends StatefulWidget {
  const NotificationScreen({super.key});

  @override
  State<NotificationScreen> createState() => _NotificationScreenState();
}

class _NotificationScreenState extends State<NotificationScreen> {
  // final List<Map<String, String>> notifications = [
  //   {
  //     "message": "Hey Peter, we’ve got a new user research opportunity for you. Adam from The Mayor’s Office is looking for people like you.",
  //     "time": "1 month ago",
  //     "image": AppAssets.oldUser,
  //   },
  //   {
  //     "message": "Hey Peter, we’ve got a new user research opportunity for you. ",
  //     "time": "5 month ago",
  //     "image":  AppAssets.specsUser,
  //   },
  //   {
  //     "message": "Hey Peter, we’ve got a new user research opportunity for you. ",
  //     "time": "1 month ago",
  //     "image":  AppAssets.youngUser,
  //   },
  //   {
  //     "message": "Hey Peter, we’ve got a new user research opportunity for you. ",
  //     "time": "5 month ago",
  //     "image":  AppAssets.userNew,
  //   },
  //   {
  //     "message": "Hey Peter, we’ve got a new user research opportunity for you. ",
  //     "time": "1 month ago",
  //     "image":  AppAssets.oldUser,
  //   },
  // ];

  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<NotificationProvider>().fetchNotifications();
    });

    _scrollController.addListener(() {
      if (_scrollController.position.pixels >=
          _scrollController.position.maxScrollExtent - 200) {

        context.read<NotificationProvider>()
            .fetchNotifications(isLoadMore: true);
      }
    });
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  // @override
  // void initState() {
  //   super.initState();
  //   WidgetsBinding.instance.addPostFrameCallback((_) {
  //     context.read<NotificationProvider>().fetchNotifications();
  //   });
  // }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const CustomAppBar(
        title: "Notification",
      ),
      backgroundColor: appWhite,
      body: SafeArea(
        child: Consumer<NotificationProvider>(
            builder: (context, provider, _) {

              if (provider.isLoading) {
                return const Center(child: CircularProgressIndicator());
              }

              if (provider.errorMessage != null) {
                return Center(child: Text(provider.errorMessage!));
              }

              final notifications = provider.notifications;
              // final notifications = provider.notificationResponse.data ?? [];

              if (notifications.isEmpty) {
                return const Center(child: Text("No Notifications"));
              }

              return ListView.separated(
                controller: _scrollController,
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                itemCount: notifications.length + (provider.hasMore ? 1 : 0),
                separatorBuilder: (_, _) => const Divider(height: 20),
                itemBuilder: (context, index) {

                  /// 🔥 Bottom Loader
                  if (index == notifications.length) {
                    return const Padding(
                      padding: EdgeInsets.all(16),
                      child: Center(child: CircularProgressIndicator()),
                    );
                  }

                  final item = notifications[index];

                  return Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      CircleAvatar(
                        radius: 24,
                        backgroundColor: Colors.blue.shade100,
                        child: Text(
                          (item.message != null && item.message!.isNotEmpty)
                              ? item.message![0].toUpperCase()
                              : "N",
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: Colors.black,
                          ),
                        ),
                      ),

                      const SizedBox(width: 12),

                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              item.message ?? "",
                              style: TextStyle(
                                  fontSize: 14,
                                  color: Colors.grey.shade600),
                            ),
                            const HeightGap(gap: 0.010),
                            Text(
                              _formatDate(item.addedDate),
                              style: TextStyle(
                                  fontSize: 13,
                                  color: Colors.grey.shade500),
                            ),
                          ],
                        ),
                      ),
                    ],
                  );
                },
              );
              // return  ListView.separated(
              //   padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              //   itemCount: notifications.length,
              //   separatorBuilder: (_, _) => const Divider(height: 20),
              //   itemBuilder: (context, index) {
              //     final item = notifications[index];
              //     return Row(
              //       crossAxisAlignment: CrossAxisAlignment.start,
              //       children: [
              //         CircleAvatar(
              //           radius: 24,
              //           backgroundColor: Colors.blue.shade100,
              //           child: Text(
              //             (item.title != null && item.title!.isNotEmpty)
              //                 ? item.title![0].toUpperCase()
              //                 : "N",
              //             style: const TextStyle(
              //               fontSize: 18,
              //               fontWeight: FontWeight.bold,
              //               color: Colors.black,
              //             ),
              //           ),
              //         ),
              //         // CircleAvatar(
              //         //   radius: 24,
              //         //   backgroundColor: Colors.grey.shade200,
              //         //   backgroundImage: AssetImage(item["image"]!),
              //         // ),
              //
              //         const SizedBox(width: 12),
              //
              //         Expanded(
              //           child: Column(
              //             crossAxisAlignment: CrossAxisAlignment.start,
              //             children: [
              //               Text(
              //                 item.message ?? "",
              //                 style: TextStyle(fontSize: 14,color: Colors.grey.shade600),
              //               ),
              //               const HeightGap(gap: 0.010),
              //
              //               Text(
              //                 _formatDate(item.addedDate),
              //                 style: TextStyle(fontSize: 13,color: Colors.grey.shade500),
              //
              //               ),
              //             ],
              //           ),
              //         ),
              //       ],
              //     );
              //     },
              // );
            }),
      ),
    );
  }

  String _formatDate(String? date) {
    if (date == null) return "";
    final parsed = DateTime.parse(date);

    return "${parsed.day}/${parsed.month}/${parsed.year}";
  }
}

