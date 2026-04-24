import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../../modules/auctions/deposit/provider/deposit_provider.dart';

class PlaceBidRow extends StatelessWidget {
  final TextEditingController controller;
  final bool depositPaid;
  final bool isLoading;
  final VoidCallback onLockedTap;
  final VoidCallback onPlaceBid;

  const PlaceBidRow({
    super.key,
    required this.controller,
    required this.depositPaid,
    required this.isLoading,
    required this.onLockedTap,
    required this.onPlaceBid,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Container(
            padding: const EdgeInsets.all(4),
            color: Colors.grey[50],
            child: TextField(
              controller: controller,
              keyboardType: TextInputType.number,
              inputFormatters: [
                FilteringTextInputFormatter.digitsOnly,
              ],
              enabled: !isLoading, // 👈 disable while loading
              decoration: InputDecoration(
                hintText: "Enter amount (INR)",
                prefixText: "INR ",
                hintStyle: TextStyle(
                  fontFamily: 'regular',
                  color: Colors.grey[400],
                ),
                border: InputBorder.none,
                isDense: true,
              ),
            ),
          ),
        ),

        const SizedBox(width: 8),

        SizedBox(
          height: 40,
          child: ElevatedButton(
            onPressed: isLoading
                ? null
                : (depositPaid ? onPlaceBid : onLockedTap),

            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.black,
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
                color: Colors.white,
              ),
            )
                : Row(
              children: [
                if (!depositPaid) ...[
                  const Icon(Icons.lock, color: Colors.white, size: 18),
                  const SizedBox(width: 4),
                ],
                Text(
                  depositPaid ? "Place Bid" : "Pay Deposit",
                  style: const TextStyle(
                    fontFamily: 'regular',
                    fontWeight: FontWeight.w600,
                    color: Colors.white,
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

// class PayNowRow extends StatelessWidget {
//   final VoidCallback onPlaceBid;
//
//   const PayNowRow({super.key, required this.onPlaceBid,});
//
//   @override
//   Widget build(BuildContext context) {
//     return Container(
//       padding: const EdgeInsets.all(4),
//       color: Colors.grey[50],
//       child: Row(
//         children: [
//           Expanded(
//             child: Column(
//               crossAxisAlignment: CrossAxisAlignment.start,
//               children: [
//                 Text("\$ 2,230.00",style: TextStyle(fontSize: 14,
//                   fontFamily: 'regular', fontWeight: FontWeight.w600,color: Colors.black, ),
//                 ),
//                 Text("Pay to start bidding",style: TextStyle(
//                 fontWeight: FontWeight.w400,color: Colors.black,fontSize: 15)),
//               ],
//             ),
//           ),
//           const SizedBox(width: 8),
//           SizedBox(
//             height: 40,
//             child: ElevatedButton(
//               onPressed: onPlaceBid,
//               style: ElevatedButton.styleFrom(
//                 backgroundColor: Colors.black,
//                 elevation: 0,
//                 padding: const EdgeInsets.symmetric(horizontal: 20),
//                 shape: RoundedRectangleBorder(
//                   borderRadius: BorderRadius.circular(4),
//                 ),
//               ),
//               child: const Text("Pay Now",
//                 style: TextStyle(
//                     fontWeight: FontWeight.w600,color: Colors.white,
//                     fontFamily: 'regular'),
//               ),
//             ),
//           ),
//         ],
//       ),
//     );
//   }
// }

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
        return Container(
          padding: const EdgeInsets.all(4),
          color: Colors.grey[50],
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      "${amount.toStringAsFixed(2)} INR",
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: Colors.black,
                      ),
                    ),
                    const Text(
                      "Pay to start bidding",
                      style: TextStyle(
                        fontFamily: 'poppins',
                        fontWeight: FontWeight.w400,
                        color: Colors.black,
                        fontSize: 15,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              SizedBox(
                height: 40,
                child: ElevatedButton(
                  onPressed: provider.isPaymentLoading
                      ? null
                      : () async {
                    await provider.payDeposit(context, amount);

                    if (context.mounted) {
                      Navigator.pop(context);
                    }
                  },
                  // onPressed: provider.isPaymentLoading
                  //     ? null
                  //     : () async {
                  //
                  //   /// 🔥 Step 1: Create Order
                  //   final orderId = await provider.createOrder(
                  //     context,
                  //     amount,
                  //   );
                  //
                  //   if (orderId != null) {
                  //
                  //     /// 🔥 Step 2: Verify Payment (STATIC)
                  //     final success =
                  //     await provider.verifyPayment(
                  //       context,
                  //       orderId,
                  //     );
                  //
                  //     if (success) {
                  //
                  //       /// 🔥 Step 3: Refresh Profile
                  //       await context
                  //           .read<ProfileProvider>()
                  //           .fetchProfile(context);
                  //
                  //       Navigator.pop(context);
                  //     }
                  //   }
                  // },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.black,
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
                      color: Colors.white,
                      strokeWidth: 2,
                    ),
                  )
                      : const Text(
                    "Pay Now",
                    style: TextStyle(
                      fontFamily: 'regular',
                      fontWeight: FontWeight.w600,
                      color: Colors.white,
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