import 'package:Galleria/core/widgets/custom_buttons.dart';
import 'package:flutter/material.dart';
import 'package:flutter_html/flutter_html.dart';
import 'package:provider/provider.dart';

import '../../../core/constant/colors.dart';
import '../../../core/widgets/custom_back_buttons.dart';
import '../../profile/cms/provider/cms_provider.dart';

class TermsCondition extends StatefulWidget {
  const TermsCondition({super.key});

  @override
  State<TermsCondition> createState() => _TermsConditionState();
}

class _TermsConditionState extends State<TermsCondition> {
  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<CMSProvider>().fetchTermsCondition();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
        backgroundColor: appWhite,
        appBar: AppBar(
          backgroundColor: appWhite,
          elevation: 0,
          scrolledUnderElevation: 0,
          leadingWidth: 44,
          leading: Padding(
            padding: const EdgeInsets.only(left: 8),
            child: CustomBackButtons(),
          ),
          title: const Text(
            "Terms & Conditions",
            style: TextStyle(
                fontSize: 18, fontWeight: FontWeight.w600, color: Colors.black),
          ),
          centerTitle: true,
        ),
        body: Consumer<CMSProvider>(builder: (context, provider, _) {
          if (provider.isLoading) {
            return const Padding(
              padding: EdgeInsets.all(20),
              child: Center(child: CustomProgressIndicator()),
            );
          }

          if (provider.errorMessage != null) {
            return Padding(
              padding: const EdgeInsets.all(20),
              child: Text(provider.errorMessage!),
            );
          }

          if (provider.termsConditionDescription.isEmpty) {
            return const Padding(
              padding: EdgeInsets.all(20),
              child: Text("No data available"),
            );
          }

          return SingleChildScrollView(
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 2, horizontal: 12),
              child: Column(
                children: [
                  Html(
                    data: provider.termsConditionDescription,
                  ),
                ],
              ),
            ),
          );
        }));
  }
}
