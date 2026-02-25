import 'package:flutter/material.dart';

class PlaceBidRow extends StatelessWidget {
  final TextEditingController controller;
  final VoidCallback onPlaceBid;

  const PlaceBidRow({
    super.key,
    required this.controller,
    required this.onPlaceBid,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(4),
      color: Colors.grey[50],
      child: Row(
        children: [
          Expanded(
            child: TextField(
              controller: controller,
              keyboardType: TextInputType.number,
              decoration:  InputDecoration(
                hintText: "Enter amount (INR)",
                prefixText: "₹ ",
                hintStyle: TextStyle(fontFamily: 'regular',color: Colors.grey[400]),
                border: InputBorder.none,
                isDense: true,
              ),
            ),
          ),
          const SizedBox(width: 8),

          SizedBox(
            height: 40,
            child: ElevatedButton(
              onPressed: onPlaceBid,
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.black,
                elevation: 0,
                padding: const EdgeInsets.symmetric(horizontal: 20),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              child: Row(
                children: [
                  Icon(Icons.lock,color: Colors.white,),
                  SizedBox(width: 4),
                  const Text(
                    "Place Bid",
                    style: TextStyle(
                      fontFamily: 'regular',
                      fontWeight: FontWeight.w600,color: Colors.white),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class PayNowRow extends StatelessWidget {

  final VoidCallback onPlaceBid;

  const PayNowRow({
    super.key,
    required this.onPlaceBid,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(4),
      color: Colors.grey[50],
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text("\$ 2,230.00",style: TextStyle(fontSize: 14,
                          fontFamily: 'regular', fontWeight: FontWeight.w600,color: Colors.black, ),
                ),
                Text("Pay to start bidding",style: TextStyle(
                fontWeight: FontWeight.w400,color: Colors.black,fontSize: 15)),
              ],
            ),
          ),
          const SizedBox(width: 8),
          SizedBox(
            height: 40,
            child: ElevatedButton(
              onPressed: onPlaceBid,
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.black,
                elevation: 0,
                padding: const EdgeInsets.symmetric(horizontal: 20),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
              child: const Text(
                "Pay Now",
                style: TextStyle(
                    fontWeight: FontWeight.w600,color: Colors.white,
                fontFamily: 'regular'),
              ),
            ),
          ),
        ],
      ),
    );
  }
}