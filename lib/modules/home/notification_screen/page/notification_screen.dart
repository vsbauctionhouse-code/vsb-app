import 'package:Galleria/core/constant/app_assets.dart';
import 'package:flutter/material.dart';

import '../../../../core/common/dimensions.dart';
import '../../../../core/constant/colors.dart';
import '../../../../core/widgets/custom_back_buttons.dart';

class NotificationScreen extends StatefulWidget {
  const NotificationScreen({super.key});

  @override
  State<NotificationScreen> createState() => _NotificationScreenState();
}

class _NotificationScreenState extends State<NotificationScreen> {
  final List<Map<String, String>> notifications = [
    {
      "message": "Hey Peter, we’ve got a new user research opportunity for you. Adam from The Mayor’s Office is looking for people like you.",
      "time": "1 month ago",
      "image": AppAssets.oldUser,
    },
    {
      "message": "Hey Peter, we’ve got a new user research opportunity for you. ",
      "time": "5 month ago",
      "image":  AppAssets.specsUser,
    },
    {
      "message": "Hey Peter, we’ve got a new user research opportunity for you. ",
      "time": "1 month ago",
      "image":  AppAssets.youngUser,
    },
    {
      "message": "Hey Peter, we’ve got a new user research opportunity for you. ",
      "time": "5 month ago",
      "image":  AppAssets.userNew,
    },
    {
      "message": "Hey Peter, we’ve got a new user research opportunity for you. ",
      "time": "1 month ago",
      "image":  AppAssets.oldUser,
    },
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: appWhite,
        elevation: 0,
        scrolledUnderElevation: 0,
        leadingWidth: 44,
        leading: const Padding(
          padding: EdgeInsets.only(left: 8),
          child: CustomBackButtons(),
        ),
        title: const Text(
          "Notification",
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w600,
            color: Colors.black,
          ),
        ),
        centerTitle: true,
      ),
      backgroundColor: appWhite,
      body: SafeArea(
        child: ListView.separated(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          itemCount: notifications.length,
          separatorBuilder: (_, __) => const Divider(height: 20),
          itemBuilder: (context, index) {
            final item = notifications[index];
            return Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                CircleAvatar(
                  radius: 24,
                  backgroundColor: Colors.grey.shade200,
                  backgroundImage: AssetImage(item["image"]!),
                ),

                const SizedBox(width: 12),

                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        item["message"]!,
                        style: TextStyle(
                          fontSize: 14,
                          color: Colors.grey.shade600,
                        ),
                      ),
                      const HeightGap(gap: 0.010),

                      /// Time
                      Text(
                        item["time"]!,
                        style: TextStyle(
                          fontSize: 13,
                          color: Colors.grey.shade500,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

