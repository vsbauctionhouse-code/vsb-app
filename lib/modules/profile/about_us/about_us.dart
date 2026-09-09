import 'package:Galleria/core/constant/app_assets.dart';
import 'package:Galleria/core/widgets/custom_buttons.dart';
import 'package:flutter/material.dart';
import 'package:flutter_html/flutter_html.dart';
import 'package:provider/provider.dart';
import '../../../core/constant/colors.dart';
import '../../../core/widgets/custom_back_buttons.dart';
import '../cms/provider/cms_provider.dart';

class AboutUs extends StatefulWidget {
  const AboutUs({super.key});

  @override
  State<AboutUs> createState() => _AboutUsState();
}

class _AboutUsState extends State<AboutUs> {

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<CMSProvider>().fetchAboutUs();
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
        title: const Text("About Us",
          style: TextStyle(fontSize: 18,fontWeight: FontWeight.w400,color: Colors.black),
        ),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 2, horizontal: 12),
          child: Column(
            children: [
              Container(
                width: double.infinity,
                margin: const EdgeInsets.all(8),
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(6),
                  border: Border.all(color: Colors.grey.shade300),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.05),
                      blurRadius: 8,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Image.asset(
                      AppAssets.splashLogo,
                      height: 120,
                    ),

                    const SizedBox(height: 10),

                    Image.asset(
                      AppAssets.logoText,
                      height: 30,
                    ),

                  ],
                ),
              ),
              Consumer<CMSProvider>(
                builder: (context, provider, _) {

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

                  if (provider.aboutDescription.isEmpty) {
                    return const Padding(
                      padding: EdgeInsets.all(20),
                      child: Text("No data available"),
                    );
                  }

                  return AboutGalleriaCard(
                    description: provider.aboutDescription,
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class AboutGalleriaCard extends StatelessWidget {
  final String description;

  const AboutGalleriaCard({
    super.key,
    required this.description,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8),
      child: Html(
        data: description,
      ),
    );
  }
}
// class AboutGalleriaCard extends StatelessWidget {
//   const AboutGalleriaCard({super.key});
//
//   @override
//   Widget build(BuildContext context) {
//     return Column(
//       crossAxisAlignment: CrossAxisAlignment.start,
//       children: [
//         const Text(
//           "Lorem Ipsum is simply dummy text of the printing and typesetting industry. Lorem Ipsum has been the industry's standard dummy text ever since the 1500s, when an unknown printer took a galley of type and scrambled it to make a type specimen book.",
//           textAlign: TextAlign.start,
//           style: TextStyle(
//             fontSize: 14,
//             height: 1.4,
//             color: Colors.black87,
//           ),
//         ),
//
//         const HeightGap(gap: 0.010),
//
//         bullet("Lorem ipsum dolor sit amet, consectetur adipiscing elit."),
//         bullet("Praesent et nunc placerat, interdum erat sed, euismod risus."),
//         bullet("Fusce feugiat lectus at metus fringilla consectetur."),
//         bullet("Etiam tempor est a metus semper."),
//         bullet("Etiam tempor est a metus semper."),
//         bullet("Etiam tempor est a metus semper."),
//         bullet("Etiam tempor est a metus semper."),
//         const HeightGap(gap: 0.010),
//         const Text(
//           "It was popularised in the 1960s with  the release of Letraset sheets containing Lorem Ipsum passages, and more recently.",
//
//           textAlign: TextAlign.start,
//           style: TextStyle(
//             fontSize: 14,
//             height: 1.4,
//             color: Colors.black87,
//           ),
//         ),
//       ],
//     );
//   }
// }
