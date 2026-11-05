import 'package:flutter/material.dart';
import 'package:flutter_html/flutter_html.dart';
import 'package:provider/provider.dart';

import '../../../core/constant/colors.dart';
import '../../../core/utils/provider_ref.dart';
import '../../../core/utils/run_after_build.dart';
import '../../../core/widgets/custom_appbar.dart';
import '../../../core/widgets/custom_buttons.dart';
import '../cms/provider/cms_provider.dart';

class AcknowledgmentScreen extends StatefulWidget {
  const AcknowledgmentScreen({super.key});

  @override
  State<AcknowledgmentScreen> createState() =>
      _AcknowledgmentScreenState();
}

class _AcknowledgmentScreenState extends State<AcknowledgmentScreen> {
  @override
  void initState() {
    super.initState();

    runAfterBuild(() async {
      await cmsProvider().fetchAcknowledgementDetail();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: appWhite,
      appBar: const CustomAppBar(
        title: "Acknowledgment",
      ),
      body: Consumer<CMSProvider>(
        builder: (context, provider, _) {
          if (provider.isLoading) {
            return const Center(
              child: CustomProgressIndicator(),
            );
          }

          if (provider.errorMessage != null) {
            return Center(
              child: Text(provider.errorMessage!),
            );
          }

          return SingleChildScrollView(
            child: Padding(
              padding: const EdgeInsets.symmetric(
                vertical: 2,
                horizontal: 12,
              ),
              child: Html(
                data: provider.acknowledgementDetail?.acknowledge ?? '',
              ),
            ),
          );
        },
      ),
    );
  }
}