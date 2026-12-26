import 'package:Galleria/core/constant/app_fonts.dart';
import 'package:Galleria/core/constant/colors.dart';
import 'package:Galleria/core/network/api_helper.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../../modules/Auctions/deposit/provider/deposit_provider.dart';

class PlaceBidRow extends StatelessWidget {
  final TextEditingController controller;
  final bool depositPaid;
  final bool isLoading;
  final VoidCallback onLockedTap;
  final VoidCallback onPlaceBid;

  /// Adds one bid step to the amount. The + button is hidden when this is null.
  final VoidCallback? onAddStep;
  final FocusNode? focusNode;

  /// Ready-made amounts shown as chips under the box. Tapping one fills it in.
  final List<int> quickAmounts;

  const PlaceBidRow({
    super.key,
    required this.controller,
    required this.depositPaid,
    required this.isLoading,
    required this.onLockedTap,
    required this.onPlaceBid,
    this.onAddStep,
    this.focusNode,
    this.quickAmounts = const [],
  });

  static final _money =
      NumberFormat.currency(locale: 'en_IN', symbol: '₹', decimalDigits: 0);

  Widget _amountChip(int amount, bool isSelected) {
    return Material(
      color: isSelected ? themeBlack2 : primaryColor,
      borderRadius: BorderRadius.circular(8),
      child: InkWell(
        borderRadius: BorderRadius.circular(8),
        onTap: isLoading
            ? null
            : () {
                controller.text = amount.toString();
                controller.selection =
                    TextSelection.collapsed(offset: controller.text.length);
              },
        child: Container(
          height: 38,
          alignment: Alignment.center,
          padding: const EdgeInsets.symmetric(horizontal: 6),
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              _money.format(amount),
              style: TextStyle(
                fontFamily: AppFonts.helvetica,
                fontWeight: FontWeight.w700,
                fontSize: 14,
                color: isSelected ? Colors.white : themeBlack2,
              ),
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    developerPrint('depositPaiddd    $depositPaid');
    if (quickAmounts.isEmpty) return _bidRow();

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        _bidRow(),
        const SizedBox(height: 8),
        ValueListenableBuilder<TextEditingValue>(
          valueListenable: controller,
          builder: (context, value, _) {
            final entered = int.tryParse(value.text.trim());
            return Row(
              children: [
                for (var i = 0; i < quickAmounts.length; i++) ...[
                  if (i > 0) const SizedBox(width: 8),
                  Expanded(
                    child: _amountChip(
                        quickAmounts[i], quickAmounts[i] == entered),
                  ),
                ],
              ],
            );
          },
        ),
      ],
    );
  }

  Widget _bidRow() {
    return Row(
      children: [
        Expanded(
          child: Container(
            padding: const EdgeInsets.all(4),
            color: Colors.grey[50],
            child: TextField(
              controller: controller,
              focusNode: focusNode,
              keyboardType: TextInputType.number,
              inputFormatters: [
                FilteringTextInputFormatter.digitsOnly,
              ],
              enabled: !isLoading,
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w800,
                color: themeBlack,
              ),
              decoration: InputDecoration(
                hintText: "Enter amount (INR)",
                prefixText: "INR ",
                prefixStyle: const TextStyle(
                  fontSize: 14,
                  color: Colors.black54,
                ),
                hintStyle: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.normal,
                  fontFamily: 'regular',
                  color: Colors.grey[400],
                ),
                border: InputBorder.none,
                isDense: true,
              ),
            ),
          ),
        ),

        if (onAddStep != null)
          IconButton(
            onPressed: isLoading ? null : onAddStep,
            tooltip: "Increase bid",
            padding: EdgeInsets.zero,
            constraints: const BoxConstraints(minWidth: 40, minHeight: 40),
            style: IconButton.styleFrom(
              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
            ),
            icon: const Icon(Icons.add_circle, color: themeBlack2, size: 30),
          )
        else
          const SizedBox(width: 8),

        SizedBox(
          height: 40,
          child: ElevatedButton(
            onPressed: isLoading
                ? null
                : (depositPaid ? onPlaceBid : onLockedTap),

            style: ElevatedButton.styleFrom(
              backgroundColor: primaryColor,
              elevation: 0,
              padding: const EdgeInsets.symmetric(horizontal: 20),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),

            child: isLoading
                ? const SizedBox(
              height: 18,
              width: 18,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                color: themeBlack2,
              ),
            )
                : Row(
              children: [
                if (!depositPaid) ...[
                  const Icon(Icons.lock, color: themeBlack2, size: 18),
                  const SizedBox(width: 4),
                ],
                Text(
                  depositPaid ? "Place Bid" : "Pay Deposit",
                  style: const TextStyle(
                    fontFamily: AppFonts.helvetica,
                    fontWeight: FontWeight.w700,
                    fontSize: 15,
                    color: themeBlack2,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class PayNowRow extends StatelessWidget {
  final int amount;

  const PayNowRow({
    super.key,
    required this.amount,
  });

  @override
  Widget build(BuildContext context) {
    return Consumer<DepositProvider>(
      builder: (context, provider, _) {
        final bool isButtonDisabled = provider.isLoading || provider.isPaymentLoading || amount <= 0;
        return Container(
          padding: const EdgeInsets.all(4),
          color: cardBgColor,
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      "${amount.toStringAsFixed(2)} INR",
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: themeBlack,
                        fontFamily: AppFonts.timesNewRoman,
                      ),
                    ),
                    Text(
                      "Pay to start bidding",
                      style: TextStyle(
                        fontFamily: AppFonts.timesNewRoman,
                        fontWeight: FontWeight.w400,
                        color: themeBlack.withValues(alpha: 0.8),
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              SizedBox(
                height: 40,
                child: ElevatedButton(
                  onPressed: isButtonDisabled
                      ? null
                      : () {
                    provider.createOrder(context, amount);
                  },
                  // onPressed: provider.isPaymentLoading
                  //     ? null
                  //     : () {
                  //   provider.createOrder(context, amount);
                  // },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: primaryColor,
                    disabledBackgroundColor: Colors.grey.shade300,
                    elevation: 0,
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                  child: provider.isPaymentLoading
                      ? const SizedBox(
                    height: 18,
                    width: 18,
                    child: CircularProgressIndicator(
                      color: themeBlack,
                      strokeWidth: 2,
                    ),
                  )
                      : Text(
                    "Pay Now",
                    style: TextStyle(
                      fontFamily: AppFonts.helvetica,
                      fontWeight: FontWeight.w700,
                      color: isButtonDisabled ? Colors.grey :themeBlack2,
                      fontSize: 15,
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}