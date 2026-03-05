import 'package:flutter/material.dart';
import 'package:flutter_html/flutter_html.dart';
import 'package:provider/provider.dart';
import '../../../core/constant/colors.dart';
import '../../../core/widgets/custom_back_buttons.dart';
import '../../../core/widgets/custom_rows.dart';
import '../CMS/provider/cms_provider.dart';

class TermsCondition extends StatefulWidget {
  const TermsCondition({super.key});

  @override
  State<TermsCondition> createState() => _TermsConditionState();
}

class _TermsConditionState extends State<TermsCondition> {

  @override
  void initState() {
    super.initState();

    Future.microtask(() {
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
            fontSize: 18,
            fontWeight: FontWeight.w600,
            color: Colors.black,
          ),
        ),
        centerTitle: true,
      ),
      body: Consumer<CMSProvider>(
          builder: (context, provider, _) {

            if (provider.isLoading) {
              return const Padding(
                padding: EdgeInsets.all(20),
                child: Center(child: CircularProgressIndicator()),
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
              //       const Text(
              //   "Lorem Ipsum is simply dummy text of the printing and typesetting industry. Lorem Ipsum has been the industry's standard dummy text ever since the 1500s, when an unknown printer took a galley of type and scrambled it to make a type specimen book.",
              //   textAlign: TextAlign.start,
              //   style: TextStyle(
              //     fontSize: 14,
              //     height: 1.4,
              //     color: Colors.black87,
              //   ),
              // ),
              //
              // const SizedBox(height: 10),
              //
              // bullet("Lorem ipsum dolor sit amet, consectetur adipiscing elit."),
              // bullet("Praesent et nunc placerat, interdum erat sed, euismod risus."),
              // bullet("Fusce feugiat lectus at metus fringilla consectetur."),
              // bullet("Etiam tempor est a metus semper."),
              // bullet("Etiam tempor est a metus semper."),
              // bullet("Etiam tempor est a metus semper."),
              // bullet("Etiam tempor est a metus semper."),
              // bullet("Lorem ipsum dolor sit amet, consectetur adipiscing elit."),
              // bullet("Praesent et nunc placerat, interdum erat sed, euismod risus."),
              // bullet("Fusce feugiat lectus at metus fringilla consectetur."),
              // bullet("Etiam tempor est a metus semper."),
              // bullet("Etiam tempor est a metus semper."),
              // bullet("Etiam tempor est a metus semper."),
              // bullet("Etiam tempor est a metus semper."),
              //
              // const Text(
              //   "It was popularised in the 1960s with  the release of Letraset sheets containing Lorem Ipsum passages, and more recently.",
              //
              //   textAlign: TextAlign.start,
              //   style: TextStyle(
              //     fontSize: 14,
              //     height: 1.4,
              //     color: Colors.black87,
              //   ),
              // ),
            ],
          ),
        ),
      );})
    );
  }
}
