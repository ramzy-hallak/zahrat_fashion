import 'package:flutter/material.dart';

/// سكيلتون موحد لكل التطبيق: نفس أبعاد وانحناءات واجهات النجاح،
/// مع لمعة متحركة خفيفة، وبيشتغل بالفاتح والدارك.
class SkeletonBox extends StatefulWidget {
  final double? width;
  final double height;
  final double radius;

  const SkeletonBox({
    super.key,
    this.width,
    required this.height,
    this.radius = 12,
  });

  @override
  State<SkeletonBox> createState() => _SkeletonBoxState();
}

class _SkeletonBoxState extends State<SkeletonBox>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1300),
  )..repeat();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    final base = dark ? const Color(0xFF3A2230) : const Color(0xFFEADFD2);
    final highlight =
        dark ? const Color(0xFF553246) : const Color(0xFFF7EFE3);
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, _) {
        final t = _controller.value;
        return Container(
          width: widget.width,
          height: widget.height,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(widget.radius),
            gradient: LinearGradient(
              begin: Alignment(-1.5 + t * 3, 0),
              end: Alignment(-0.5 + t * 3, 0),
              colors: [base, highlight, base],
            ),
          ),
        );
      },
    );
  }
}

class SkeletonCircle extends StatelessWidget {
  final double size;
  const SkeletonCircle({super.key, required this.size});

  @override
  Widget build(BuildContext context) {
    return SkeletonBox(width: size, height: size, radius: size / 2);
  }
}

class SkeletonLine extends StatelessWidget {
  final double widthFactor;
  final double height;
  const SkeletonLine({super.key, this.widthFactor = 1, this.height = 13});

  @override
  Widget build(BuildContext context) {
    return FractionallySizedBox(
      alignment: AlignmentDirectional.centerStart,
      widthFactor: widthFactor,
      child: SkeletonBox(height: height, radius: height / 2),
    );
  }
}

/// بطاقة منتج سكيلتون: نفس تقسيمة البطاقة الحقيقية، صورة ونص جنب بعض
class ProductCardSkeleton extends StatelessWidget {
  const ProductCardSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: Theme.of(context).brightness == Brightness.dark
              ? const Color(0xFF3A2230)
              : const Color(0xFFF0E4D6),
        ),
      ),
      clipBehavior: Clip.antiAlias,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Expanded(
            flex: 5,
            child: SkeletonBox(height: double.infinity, radius: 0),
          ),
          Expanded(
            flex: 5,
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: const [
                  SkeletonBox(width: 52, height: 20, radius: 999),
                  SizedBox(height: 10),
                  SkeletonLine(widthFactor: 0.95),
                  SizedBox(height: 7),
                  SkeletonLine(widthFactor: 0.65),
                  Spacer(),
                  SkeletonLine(widthFactor: 0.55, height: 16),
                  SizedBox(height: 10),
                  Row(
                    children: [
                      SkeletonCircle(size: 34),
                      SizedBox(width: 8),
                      Expanded(child: SkeletonLine(widthFactor: 0.8)),
                    ],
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

/// شبكة منتجات سكيلتون بنفس مقاسات الشبكة الحقيقية
class ProductGridSkeleton extends StatelessWidget {
  final int count;
  final EdgeInsets padding;
  const ProductGridSkeleton({
    super.key,
    this.count = 6,
    this.padding = const EdgeInsets.fromLTRB(20, 4, 20, 30),
  });

  @override
  Widget build(BuildContext context) {
    return GridView.builder(
      physics: const NeverScrollableScrollPhysics(),
      shrinkWrap: true,
      padding: padding,
      gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
        maxCrossAxisExtent: 230,
        mainAxisSpacing: 14,
        crossAxisSpacing: 14,
        childAspectRatio: 0.98,
      ),
      itemCount: count,
      itemBuilder: (_, _) => const ProductCardSkeleton(),
    );
  }
}

/// هيدر الرئيسية سكيلتون: لوغو واسم وبحث وبانر وفئات
class HomeHeaderSkeleton extends StatelessWidget {
  const HomeHeaderSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 14, 20, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: const [
              SkeletonCircle(size: 46),
              SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SkeletonLine(widthFactor: 0.45, height: 17),
                    SizedBox(height: 7),
                    SkeletonLine(widthFactor: 0.6, height: 12),
                  ],
                ),
              ),
              SkeletonCircle(size: 42),
              SizedBox(width: 10),
              SkeletonCircle(size: 42),
            ],
          ),
          const SizedBox(height: 18),
          const SkeletonBox(height: 54, radius: 18),
          const SizedBox(height: 18),
          const SkeletonBox(height: 150, radius: 24),
          const SizedBox(height: 20),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: List.generate(
              5,
              (_) => const Column(
                children: [
                  SkeletonCircle(size: 62),
                  SizedBox(height: 8),
                  SkeletonBox(width: 48, height: 11, radius: 6),
                ],
              ),
            ),
          ),
          const SizedBox(height: 20),
          Row(
            children: List.generate(
              4,
              (index) => Padding(
                padding: EdgeInsetsDirectional.only(end: index == 3 ? 0 : 8),
                child: const SkeletonBox(width: 64, height: 36, radius: 999),
              ),
            ),
          ),
          const SizedBox(height: 16),
        ],
      ),
    );
  }
}

/// قائمة محادثات أو إشعارات سكيلتون: أفاتار واسم وسطر ووقت
class ChatListSkeleton extends StatelessWidget {
  final int count;
  const ChatListSkeleton({super.key, this.count = 7});

  @override
  Widget build(BuildContext context) {
    return ListView.separated(
      physics: const NeverScrollableScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 30),
      itemCount: count,
      separatorBuilder: (_, _) => const SizedBox(height: 6),
      itemBuilder: (_, index) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.surface,
          borderRadius: BorderRadius.circular(18),
        ),
        child: Row(
          children: [
            const SkeletonCircle(size: 52),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SkeletonLine(
                    widthFactor: index.isEven ? 0.55 : 0.42,
                    height: 14,
                  ),
                  const SizedBox(height: 8),
                  SkeletonLine(
                    widthFactor: index.isEven ? 0.8 : 0.65,
                    height: 12,
                  ),
                ],
              ),
            ),
            const SizedBox(width: 12),
            const SkeletonBox(width: 36, height: 11, radius: 6),
          ],
        ),
      ),
    );
  }
}

/// فقاعات رسائل سكيلتون بنفس توزيع المحادثة
class ChatMessagesSkeleton extends StatelessWidget {
  const ChatMessagesSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    const widths = [0.62, 0.45, 0.7, 0.38, 0.58, 0.5];
    return ListView.builder(
      physics: const NeverScrollableScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 16),
      itemCount: widths.length,
      itemBuilder: (_, index) {
        final mine = index.isOdd;
        return Align(
          alignment:
              mine ? AlignmentDirectional.centerEnd : AlignmentDirectional.centerStart,
          child: Container(
            margin: const EdgeInsets.only(bottom: 12),
            width: MediaQuery.sizeOf(context).width * widths[index],
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.surface,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: const [
                SkeletonLine(widthFactor: 0.95),
                SizedBox(height: 7),
                SkeletonLine(widthFactor: 0.6),
              ],
            ),
          ),
        );
      },
    );
  }
}

/// حسابي سكيلتون: بطاقة الترويسة والإعدادات
class ProfileSkeleton extends StatelessWidget {
  const ProfileSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return ListView(
      physics: const NeverScrollableScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 30),
      children: const [
        SkeletonLine(widthFactor: 0.35, height: 26),
        SizedBox(height: 18),
        SkeletonBox(height: 118, radius: 26),
        SizedBox(height: 22),
        SkeletonLine(widthFactor: 0.4, height: 15),
        SizedBox(height: 12),
        SkeletonBox(height: 56, radius: 16),
        SizedBox(height: 14),
        SkeletonBox(height: 54, radius: 16),
        SizedBox(height: 26),
        SkeletonLine(widthFactor: 0.3, height: 15),
        SizedBox(height: 12),
        SkeletonBox(height: 132, radius: 20),
        SizedBox(height: 22),
        SkeletonBox(height: 52, radius: 16),
      ],
    );
  }
}

/// تفاصيل منتج سكيلتون: صورة كبيرة وبطاقة معلومات
class ProductDetailsSkeleton extends StatelessWidget {
  const ProductDetailsSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return ListView(
      physics: const NeverScrollableScrollPhysics(),
      children: [
        const SkeletonBox(height: 520, radius: 0),
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 18, 20, 30),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: List.generate(
                  4,
                  (index) => Padding(
                    padding:
                        EdgeInsetsDirectional.only(end: index == 3 ? 0 : 10),
                    child: const SkeletonBox(
                      width: 64,
                      height: 64,
                      radius: 14,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 18),
              const SkeletonLine(widthFactor: 0.65, height: 22),
              const SizedBox(height: 12),
              const SkeletonLine(widthFactor: 0.4, height: 20),
              const SizedBox(height: 22),
              const SkeletonLine(widthFactor: 0.3, height: 15),
              const SizedBox(height: 12),
              Row(
                children: List.generate(
                  4,
                  (index) => Padding(
                    padding:
                        EdgeInsetsDirectional.only(end: index == 3 ? 0 : 12),
                    child: const SkeletonCircle(size: 42),
                  ),
                ),
              ),
              const SizedBox(height: 22),
              const SkeletonLine(widthFactor: 0.3, height: 15),
              const SizedBox(height: 12),
              Row(
                children: List.generate(
                  5,
                  (index) => Expanded(
                    child: Padding(
                      padding:
                          EdgeInsetsDirectional.only(end: index == 4 ? 0 : 8),
                      child: const SkeletonBox(height: 46, radius: 12),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 24),
              const SkeletonLine(widthFactor: 0.95),
              const SizedBox(height: 8),
              const SkeletonLine(widthFactor: 0.8),
              const SizedBox(height: 8),
              const SkeletonLine(widthFactor: 0.55),
            ],
          ),
        ),
      ],
    );
  }
}
