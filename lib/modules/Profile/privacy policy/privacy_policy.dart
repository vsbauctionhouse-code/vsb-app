import 'package:flutter/material.dart';
import 'package:flutter_html/flutter_html.dart';
import 'package:provider/provider.dart';

import '../../../core/constant/colors.dart';
import '../../../core/widgets/custom_appbar.dart';
import '../../../core/widgets/custom_back_buttons.dart';
import '../CMS/provider/cms_provider.dart';

class PrivacyPolicy extends StatefulWidget {
  const PrivacyPolicy({super.key});

  @override
  State<PrivacyPolicy> createState() => _PrivacyPolicyState();
}

class _PrivacyPolicyState extends State<PrivacyPolicy> {

  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<CMSProvider>().fetchPrivacyPolicy();
    });
  }


  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: appWhite,
      appBar: const CustomAppBar(
        title: "Privacy Policy",
      ),
        body: Consumer<CMSProvider>(
            builder: (context, provider, _) {
              if (provider.isLoading) {
                return const Center(child: CircularProgressIndicator());
              }

              if (provider.errorMessage != null) {
                return Center(child: Text(provider.errorMessage!));
              }


              return SingleChildScrollView(
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                      vertical: 2, horizontal: 12),
                  child: Column(
                    children: [
                      Html(
                        data: provider.privacyPolicyDescription,
                      ),
                    ],
                  ),
                ),
              );
            })
    );
  }
}
