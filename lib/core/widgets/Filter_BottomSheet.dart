import 'package:Galleria/modules/home/filter%20result/filter_result.dart';
import 'package:flutter/material.dart';
import 'package:flutter_html/flutter_html.dart';

import 'Place_BidRow.dart';

class FilterBottomSheet extends StatefulWidget {
  final ScrollController scrollController;

  const FilterBottomSheet({super.key, required this.scrollController});

  @override
  State<FilterBottomSheet> createState() => _FilterBottomSheetState();
}

class _FilterBottomSheetState extends State<FilterBottomSheet> {
  String selectedCategory = "Category A";
  String selectedPricing = "Low to High";
  String selectedSort = "All";
  List<String> selectedStatus = [];
  List<String> selectedType = [];
  RangeValues priceRange = const RangeValues(100, 1000);
  DateTime? selectedDate;

  final categories = ["Category A", "Category B", "Category C"];
  final pricing = ["Low to High", "High to Low"];
  final sort = ["All","Ending Soonest","Most Viewed","Newly Listed","Highest Bids"];
  final auctionStatus = ["All","Live", "Upcoming", "Closed"];
  final auctionType = ["All","Timed Auction", "Reserved Auction", "No-Reserved Auction"];
  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        controller: widget.scrollController,
        child: Padding(
          padding: EdgeInsets.only(
            left: 12,
            right: 12,
            top: 12,
            bottom: MediaQuery.of(context).viewInsets.bottom + 16,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  margin: const EdgeInsets.symmetric(vertical: 12),
                  decoration: BoxDecoration(
                    color: Colors.grey.shade400,
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
              ),

              const Text(
                "Filter",
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
              ),

              const SizedBox(height: 10),
              sectionTitle("Sort By Category"),

              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: categories.map((cat) {
                  return customChoiceChip(
                    label: cat,
                    isSelected: selectedCategory == cat,
                    onTap: () => setState(() => selectedCategory = cat),
                  );
                }).toList(),
              ),

              const SizedBox(height: 20),

              sectionTitle("By Pricing"),

              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: pricing.map((pri) {
                  return customChoiceChip(
                    label: pri,
                    isSelected: selectedPricing == pri,
                    onTap: () => setState(() => selectedPricing = pri),
                  );
                }).toList(),
              ),

              const SizedBox(height: 20),

              sectionTitle("Sort By"),

              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: sort.map((sort) {
                  return customChoiceChip(
                    label: sort,
                    isSelected: selectedSort == sort,
                    onTap: () => setState(() => selectedSort = sort),
                  );
                }).toList(),
              ),
              const SizedBox(height: 20),

              sectionTitle("Auction Status"),

              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: auctionStatus.map((status) {
                  final isSelected = selectedStatus.contains(status);
                  return customChoiceChip(
                    label: status,
                    isSelected: isSelected,
                    onTap: () {
                      setState(() {
                        isSelected
                            ? selectedStatus.remove(status)
                            : selectedStatus.add(status);
                      });
                    },
                  );
                }).toList(),
              ),
              const SizedBox(height: 20),

              sectionTitle("Auction Type"),

              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: auctionType.map((type) {
                  final isSelected = selectedType.contains(type);
                  return customChoiceChip(
                    label: type,
                    isSelected: isSelected,
                    onTap: () {
                      setState(() {
                        isSelected
                            ? selectedType.remove(type)
                            : selectedType.add(type);
                      });
                    },
                  );
                }).toList(),
              ),
              const SizedBox(height: 20),

              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  sectionTitle("Price Range"),
                  Row(
                    children: [
                      Text("₹${priceRange.start.toInt()} - ",
                          style: const TextStyle(fontSize: 12)),
                      Text("₹${priceRange.end.toInt()}",
                          style: const TextStyle(fontSize: 12)),
                    ],
                  ),
                ],
              ),

              RangeSlider(
                values: priceRange,
                min: 0,
                max: 5000,
                divisions: 100,
                activeColor: Colors.black,
                inactiveColor: Colors.grey.shade300,
                labels: RangeLabels(
                  "₹${priceRange.start.toInt()}",
                  "₹${priceRange.end.toInt()}",
                ),
                onChanged: (values) {
                  setState(() => priceRange = values);
                },
              ),


              const SizedBox(height: 20),

              sectionTitle("Date Filter"),

              InkWell(
                onTap: () async {
                  final picked = await showDatePicker(
                    context: context,
                    initialDate: DateTime.now(),
                    firstDate: DateTime(2020),
                    lastDate: DateTime(2030),
                  );
                  if (picked != null) {
                    setState(() => selectedDate = picked);
                  }
                },
                child: Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    border: Border.all(color: Colors.grey.shade300),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.calendar_today, size: 18),
                      const SizedBox(width: 8),
                      Text(
                        selectedDate == null
                            ? "Select Date"
                            : "${selectedDate!.day}/${selectedDate!.month}/${selectedDate!.year}",
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 24),

              /// Buttons
              Row(
                children: [
                  Expanded(
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.grey,
                        minimumSize: const Size.fromHeight(45),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                      onPressed: () {
                        Navigator.pop(context);
                        setState(() {
                          selectedCategory = "Category A";
                          selectedPricing = "Low to High";
                          selectedSort = "All";
                          selectedStatus.clear();
                          priceRange = const RangeValues(100, 1000);
                          selectedDate = null;
                        });
                      },
                      child: const Text(
                        "Clear All or close",
                        style: TextStyle(color: Colors.white),
                      ),
                    ),

                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.black,
                        minimumSize: const Size.fromHeight(45),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                      onPressed: () {
                        Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (_) => const FilterResult(),
                          ),
                        );
                      },
                      child: const Text(
                        "Apply",
                        style: TextStyle(color: Colors.white),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget customChoiceChip({
    required String label,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected ? Colors.black : Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isSelected ? Colors.black : Colors.grey.shade300,
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w500,
            color: isSelected ? Colors.white : Colors.black,
          ),
        ),
      ),
    );
  }
  Widget sectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Text(
        title,
        style: const TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.w500,
          color: Colors.black,
        ),
      ),
    );
  }

}



class BidInstructionSheet extends StatefulWidget {
  final ScrollController scrollController;

  const BidInstructionSheet({super.key, required this.scrollController});

  @override
  State<BidInstructionSheet> createState() => _BidInstructionSheet();
}

class _BidInstructionSheet extends State<BidInstructionSheet> {

  final String lotDescriptionHtml = """

<ul>
  <li>This amount will be locked as a safety deposit</li>
  <li>You can bid freely after payment</li>
  <li>No charges will be deducted unless policy is violated</li>
</ul>

""";
  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        controller: widget.scrollController,
        child: Padding(
          padding: EdgeInsets.only(
            left: 12,
            right: 12,
            top: 12,
            bottom: MediaQuery.of(context).viewInsets.bottom + 16,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  margin: const EdgeInsets.symmetric(vertical: 12),
                  decoration: BoxDecoration(
                    color: Colors.grey.shade400,
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
              ),

              Center(child: Image.asset("assets/images/lock.png",height: 80,width: 80)),
              const SizedBox(height: 10),
              Center(
                child: const Text(
                  "Security Deposit Required",
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
                ),
              ),

              const SizedBox(height: 10),
              sectionTitle("To start bidding, a refundable security deposit is required. This helps maintain a safe and trusted bidding environment."),
              Center(
                child: const Text(
                  "₹ 2,230.00 (Refundable)",
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
                ),
              ),

              Html(
                data: lotDescriptionHtml,
                style: {
                  "li": Style(
                    fontSize: FontSize(12),
                    padding: HtmlPaddings.only(left: 6),
                  ),
                },
              ),
              const Text(
                "Refund Assurance",
                style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700),
              ),
              Html(
                data: lotDescriptionHtml,
                style: {
                  "li": Style(
                    fontSize: FontSize(12),
                    padding: HtmlPaddings.only(left: 6),
                  ),
                },
              ),
              const Text(
                "Refunds are processed within 5–10 business days after account closure.",
                style: TextStyle(fontSize: 11, fontWeight: FontWeight.w500),
              ),
              const Text(
                "Why This Deposit?",
                style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700),
              ),
              Html(
                data: lotDescriptionHtml,
                style: {
                  "li": Style(
                    fontSize: FontSize(12),
                    padding: HtmlPaddings.only(left: 6),
                  ),
                },
              ),
              Center(
                child: const Text(
                  "By continuing, you agree to our Security Deposit Policy \nand Terms & Conditions",
                  style: TextStyle(fontSize: 11, fontWeight: FontWeight.w500),
                ),
              ),

              PayNowRow(
                onPlaceBid: () { },
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget customChoiceChip({
    required String label,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected ? Colors.black : Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isSelected ? Colors.black : Colors.grey.shade300,
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w500,
            color: isSelected ? Colors.white : Colors.black,
          ),
        ),
      ),
    );
  }
  Widget sectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Text(
        title,
        style: const TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w400,
          color: Colors.black,
        ),
      ),
    );
  }

}
