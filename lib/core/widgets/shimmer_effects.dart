import 'package:flutter/material.dart';
import 'package:shimmer/shimmer.dart';

// Widget buildCategoryShimmer() {
//   return Wrap(
//     spacing: 8,
//     runSpacing: 8,
//     children: List.generate(40, (index) {
//       return Shimmer.fromColors(
//         baseColor: Colors.grey[300]!,
//         highlightColor: Colors.grey[100]!,
//         child: Container(
//           height: 36,
//           width: 80,
//           decoration: BoxDecoration(
//             color: Colors.grey,
//             borderRadius: BorderRadius.circular(20),
//           ),
//         ),
//       );
//     }),
//   );
// }

Widget buildCategoryShimmer() {
  return LayoutBuilder(
    builder: (context, constraints) {
      const spacing = 8.0;

      return Wrap(
        spacing: spacing,
        runSpacing: spacing,
        children: List.generate(60, (index) {
          final isFourItemsRow = (index ~/ 4).isEven;

          final itemCount = isFourItemsRow ? 4 : 3;

          final itemWidth =
              (constraints.maxWidth - (spacing * (itemCount - 1))) /
                  itemCount;

          return Shimmer.fromColors(
            baseColor: Colors.grey[300]!,
            highlightColor: Colors.grey[100]!,
            child: Container(
              height: 36,
              width: itemWidth,
              decoration: BoxDecoration(
                color: Colors.grey,
                borderRadius: BorderRadius.circular(20),
              ),
            ),
          );
        }),
      );
    },
  );
}

Widget buildProfileShimmer() {
  return SingleChildScrollView(
    child: Padding(
      padding: const EdgeInsets.symmetric(vertical: 2, horizontal: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 12),

          _shimmerField(),
          const SizedBox(height: 16),

          _shimmerField(),
          const SizedBox(height: 16),

          _shimmerField(),
          const SizedBox(height: 16),


          _shimmerField(),
        ],
      ),
    ),
  );
}

Widget _shimmerField() {
  return Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Shimmer.fromColors(
        baseColor: Colors.grey[300]!,
        highlightColor: Colors.grey[100]!,
        child: Container(height: 12,width: 100,color: Colors.grey),
      ),

      const SizedBox(height: 8),

      Shimmer.fromColors(
        baseColor: Colors.grey[300]!,
        highlightColor: Colors.grey[100]!,
        child: Container(
          height: 48,
          width: double.infinity,
          decoration: BoxDecoration(
            color: Colors.grey,
            borderRadius: BorderRadius.circular(8),
          ),
        ),
      ),
    ],
  );
}

Widget buildProductGridShimmer() {
  return GridView.builder(
    shrinkWrap: true,
    physics: const NeverScrollableScrollPhysics(),
    padding: EdgeInsets.zero,
    itemCount: 6,
    gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
      crossAxisCount: 2,
      crossAxisSpacing: 8,
      mainAxisSpacing: 10,
      mainAxisExtent: 256,
    ),
    itemBuilder: (context, index) {
      return Shimmer.fromColors(
        baseColor: Colors.grey[300]!,
        highlightColor: Colors.grey[100]!,
        child: Container(
          decoration: BoxDecoration(
            color: Colors.grey,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                height: 140,
                width: double.infinity,
                decoration: const BoxDecoration(
                  color: Colors.grey,
                  borderRadius: BorderRadius.vertical(
                    top: Radius.circular(12),
                  ),
                ),
              ),

              const SizedBox(height: 8),

              Container(height: 12,width: 100,color: Colors.grey),

              const SizedBox(height: 6),

              Container(height: 10,width: 80,color: Colors.grey),

              const Spacer(),

              Container(height: 12,width: 60,color: Colors.grey),

              const SizedBox(height: 8),
            ],
          ),
        ),
      );
    },
  );
}

Widget buildBidHistoryShimmer() {
  return Column(
    children: List.generate(5, (index) {
      return Padding(
        padding: const EdgeInsets.only(bottom: 20),
        child: Shimmer.fromColors(
          baseColor: Colors.grey[300]!,
          highlightColor: Colors.grey[100]!,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                height: 36,
                width: 36,
                decoration: const BoxDecoration(
                  color: Colors.grey,
                  shape: BoxShape.circle,
                ),
              ),

              const SizedBox(width: 10),

              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      height: 12,
                      width: 120,
                      color: Colors.grey,
                    ),

                    const SizedBox(height: 6),

                    Container(height: 12,width: 80,color: Colors.grey),

                    const SizedBox(height: 6),

                    Container(height: 10,width: 140,color: Colors.grey),
                  ],
                ),
              ),
            ],
          ),
        ),
      );
    }),
  );
}

Widget buildContactInfoShimmer() {
  final widths = [1.0, 0.9, 0.95, 0.7, 0.85, 0.6];

  return Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: List.generate(widths.length, (index) {
      return Padding(
        padding: const EdgeInsets.only(bottom: 10),
        child: Shimmer.fromColors(
          baseColor: Colors.grey[300]!,
          highlightColor: Colors.grey[100]!,
          child: FractionallySizedBox(
            widthFactor: widths[index],
            child: Container(
              height: 12,
              color: Colors.grey,
            ),
          ),
        ),
      );
    }),
  );
}

Widget buildBuyNowShimmer() {
  return GridView.builder(
    shrinkWrap: true,
    physics: const NeverScrollableScrollPhysics(),
    padding: const EdgeInsets.symmetric(horizontal: 4),
    itemCount: 10,
    gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
      crossAxisCount: 2,
      crossAxisSpacing: 8,
      mainAxisSpacing: 10,
      mainAxisExtent: 215,
    ),
    itemBuilder: (context, index) {
      return Shimmer.fromColors(
        baseColor: Colors.grey[300]!,
        highlightColor: Colors.grey[100]!,
        child: Container(
          decoration: BoxDecoration(
            color: Colors.grey,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [

              Stack(
                children: [
                  Container(
                    height: 120,
                    width: double.infinity,
                    decoration: const BoxDecoration(
                      color: Colors.grey,
                      borderRadius: BorderRadius.vertical(
                        top: Radius.circular(12),
                      ),
                    ),
                  ),

                ],
              ),

              const SizedBox(height: 8),

              Container(
                height: 12,
                width: 100,
                color: Colors.grey,
              ),

              const SizedBox(height: 6),

              Container(
                height: 10,
                width: 60,
                color: Colors.grey,
              ),

              const Spacer(),

              Container(
                height: 12,
                width: 80,
                color: Colors.grey,
              ),

              const SizedBox(height: 8),
            ],
          ),
        ),
      );
    },
  );
}

Widget buildCategoryGridShimmer() {
  return GridView.builder(
    shrinkWrap: true,
    physics: const NeverScrollableScrollPhysics(),
    padding: EdgeInsets.zero,
    itemCount: 6,
    gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
      crossAxisCount: 2,
      crossAxisSpacing: 8,
      mainAxisSpacing: 10,
      mainAxisExtent: 215,
    ),
    itemBuilder: (context, index) {
      return Shimmer.fromColors(
        baseColor: Colors.grey[300]!,
        highlightColor: Colors.grey[100]!,
        child: Container(
          decoration: BoxDecoration(
            color: Colors.grey,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                height: 130,
                width: double.infinity,
                decoration: const BoxDecoration(
                  color: Colors.grey,
                  borderRadius: BorderRadius.vertical(
                    top: Radius.circular(12),
                  ),
                ),
              ),

              const SizedBox(height: 8),

              Container(
                height: 12,
                width: 100,
                color: Colors.grey,
              ),

              const SizedBox(height: 6),

              Container(
                height: 10,
                width: 70,
                color: Colors.grey,
              ),
            ],
          ),
        ),
      );
    },
  );
}

Widget buildNotificationShimmer() {
  return ListView.separated(
    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
    itemCount: 6,
    separatorBuilder: (_, i) => const SizedBox(height: 20),
    itemBuilder: (context, index) {
      return Shimmer.fromColors(
        baseColor: Colors.grey[300]!,
        highlightColor: Colors.grey[100]!,
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              height: 48,
              width: 48,
              decoration: const BoxDecoration(
                color: Colors.grey,
                shape: BoxShape.circle,
              ),
            ),

            const SizedBox(width: 12),

            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    height: 12,
                    width: double.infinity,
                    color: Colors.grey,
                  ),

                  const SizedBox(height: 8),

                  Container(
                    height: 10,
                    width: 150,
                    color: Colors.grey,
                  ),
                ],
              ),
            ),
          ],
        ),
      );
    },
  );
}

Widget buildCartListShimmer() {
  return ListView.builder(
    shrinkWrap: true,
    physics: const NeverScrollableScrollPhysics(),
    itemCount: 3,
    itemBuilder: (context, index) {
      return Padding(
        padding: const EdgeInsets.only(bottom: 12),
        child: Shimmer.fromColors(
          baseColor: Colors.grey[300]!,
          highlightColor: Colors.grey[100]!,
          child: Row(
            children: [
              Container(
                height: 70,
                width: 70,
                decoration: BoxDecoration(
                  color: Colors.grey,
                  borderRadius: BorderRadius.circular(8),
                ),
              ),

              const SizedBox(width: 10),

              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(height: 12, width: 120, color: Colors.grey),
                    const SizedBox(height: 6),
                    Container(height: 10, width: 80, color: Colors.grey),
                    const SizedBox(height: 6),
                    Container(height: 10, width: 60, color: Colors.grey),
                  ],
                ),
              ),
            ],
          ),
        ),
      );
    },
  );
}

Widget buildSellStepOneShimmer() {
  return Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [

      Shimmer.fromColors(
        baseColor: Colors.grey[300]!,
        highlightColor: Colors.grey[100]!,
        child: Container(
          height: 12,
          width: 80,
          color: Colors.grey,
        ),
      ),

      const SizedBox(height: 8),

      Shimmer.fromColors(
        baseColor: Colors.grey[300]!,
        highlightColor: Colors.grey[100]!,
        child: Container(
          height: 48,
          width: double.infinity,
          decoration: BoxDecoration(
            color: Colors.grey,
            borderRadius: BorderRadius.circular(8),
          ),
        ),
      ),

      const SizedBox(height: 16),

      Shimmer.fromColors(
        baseColor: Colors.grey[300]!,
        highlightColor: Colors.grey[100]!,
        child: Container(
          height: 12,
          width: 100,
          color: Colors.grey,
        ),
      ),

      const SizedBox(height: 8),

      Shimmer.fromColors(
        baseColor: Colors.grey[300]!,
        highlightColor: Colors.grey[100]!,
        child: Container(
          height: 100,
          width: double.infinity,
          decoration: BoxDecoration(
            color: Colors.grey,
            borderRadius: BorderRadius.circular(8),
          ),
        ),
      ),
    ],
  );
}