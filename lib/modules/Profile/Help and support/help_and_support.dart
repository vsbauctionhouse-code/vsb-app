import 'package:flutter/material.dart';
import '../../../core/common/dimensions.dart';
import '../../../core/constant/colors.dart';
import '../../../core/widgets/custom_appbar.dart';
import '../../../core/widgets/custom_buttons.dart';
import '../../../core/widgets/customtext_fields.dart';

class HelpAndSupport extends StatefulWidget {
  const HelpAndSupport({super.key});

  @override
  State<HelpAndSupport> createState() => _HelpAndSupportState();
}

class _HelpAndSupportState extends State<HelpAndSupport> {

  final List<FaqItem> faqList = [
    FaqItem(
      question: "Lorem Ipsum is simply dummy text.",
      answer:
      "The printing and typesetting industry. Lorem Ipsum has been the industry's standard dummy text ever since the 1500s.",
      isExpanded: true,
    ),
    FaqItem(
      question: "Lorem Ipsum is simply dummy text.",
      answer:
      "Lorem Ipsum has been the industry's standard dummy text ever since the 1500s.",
    ),
    FaqItem(
      question: "Lorem Ipsum is simply dummy text.",
      answer:
      "Lorem Ipsum has been the industry's standard dummy text ever since the 1500s.",
    ),
    FaqItem(
      question: "Lorem Ipsum is simply dummy text.",
      answer:
      "Lorem Ipsum has been the industry's standard dummy text ever since the 1500s.",
    ),
    FaqItem(
      question: "Lorem Ipsum is simply dummy text.",
      answer:
      "Lorem Ipsum has been the industry's standard dummy text ever since the 1500s.",
    ),
    FaqItem(
      question: "Lorem Ipsum is simply dummy text.",
      answer:
      "Lorem Ipsum has been the industry's standard dummy text ever since the 1500s.",
    ),
    FaqItem(
      question: "Lorem Ipsum is simply dummy text.",
      answer:
      "Lorem Ipsum has been the industry's standard dummy text ever since the 1500s.",
    ),
    FaqItem(
      question: "Lorem Ipsum is simply dummy text.",
      answer:
      "Lorem Ipsum has been the industry's standard dummy text ever since the 1500s.",
    ),
    FaqItem(
      question: "Lorem Ipsum is simply dummy text.",
      answer:
      "Lorem Ipsum has been the industry's standard dummy text ever since the 1500s.",
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: appWhite,
      appBar: const CustomAppBar(
        title: "Help & Support",
      ),

      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 2, horizontal: 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SearchFilterRow(
                onChanged: (value) { },
              ),
              const HeightGap(gap: 0.010),
               Text(
                "Frequently Asked Questions",
                style: const TextStyle(fontFamily: 'semibold', fontSize: 18),
              ),
              const HeightGap(gap: 0.010),
              Text(
                "Lorem Ipsum is simply dummy text of the printing and  typesetting industry. Lorem Ipsum has been the industry's standard dummy text ever since the 1500s. ",
                style: TextStyle(
                  fontSize: 14,
                  color: Colors.black,
                  fontWeight: FontWeight.w400,
                ),
              ),
              const HeightGap(gap: 0.010),
              ListView.separated(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: faqList.length,
                separatorBuilder: (_, _) => const Divider(height: 1),
                itemBuilder: (context, index) {
                  return _FaqTile(
                    item: faqList[index],
                    onTap: () {
                      setState(() {
                        faqList[index].isExpanded =
                        !faqList[index].isExpanded;
                      });
                    },
                  );
                },
              ),
            ],
          ),
        ),
      ),
      bottomNavigationBar: _bottomPriceBar(),
    );
  }
}

class FaqItem {
  final String question;
  final String answer;
  bool isExpanded;

  FaqItem({
    required this.question,
    required this.answer,
    this.isExpanded = false,
  });
}

class _FaqTile extends StatelessWidget {
  final FaqItem item;
  final VoidCallback onTap;

  const _FaqTile({
    required this.item,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    item.question,
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                Icon(
                  item.isExpanded ? Icons.remove : Icons.add,
                  size: 20,
                ),
              ],
            ),
            if (item.isExpanded) ...[
              const SizedBox(height: 8),
              Text(
                item.answer,
                style: const TextStyle(
                  fontSize: 14,
                  color: Colors.black87,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

Widget _bottomPriceBar() {
  return SafeArea(
    child: Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: appWhite,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha:0.08),
            blurRadius: 8,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      child: AppButton(
        text:  "Get Support Help.",
        onTap: () { },
      ),
    ),
  );
}