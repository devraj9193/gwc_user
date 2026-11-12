import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_sizer/flutter_sizer.dart';
import 'package:gwc_customer_web/widgets/loading_indicator.dart';
import 'package:provider/provider.dart';

import '../../controllers/models/mpg_forms_models/unique_meal_items_model.dart';
import '../../controllers/providers/mpg_form_provider.dart';
import '../../widgets/common_empty_state.dart';
import '../../widgets/constants.dart';

/// Product/category data is loaded from the Unique Meal Items API.

class ExperienceRating {
  final int value;
  final String label;
  final String emoji;
  final Color color;

  const ExperienceRating({
    required this.value,
    required this.label,
    required this.emoji,
    required this.color,
  });
}

class ExperienceFeedback {
  final String label;
  final IconData icon;

  const ExperienceFeedback({required this.label, required this.icon});
}

/// ===============================================================
/// SCREEN
/// ===============================================================

class ProductExperienceScreen extends StatefulWidget {
  final int questionNumber;
  final int totalQuestions;

  final List<int>? initiallySelectedIds;

  /// Returns selected item IDs and additional feedback.
  final Function(List<int>, String)? onContinue;
  final VoidCallback? onSkip;

  const ProductExperienceScreen({
    Key? key,
    this.questionNumber = 6,
    this.totalQuestions = 8,
    this.initiallySelectedIds,
    this.onContinue,
    this.onSkip,
  }) : super(key: key);

  @override
  State<ProductExperienceScreen> createState() =>
      _ProductExperienceScreenState();
}

class _ProductExperienceScreenState extends State<ProductExperienceScreen> {
  static const Color primaryGreen = Color(0xFF176746);
  static const Color headingColor = Color(0xFF153D32);
  static const Color pageColor = Color(0xFFFFFEFB);

  final Set<int> selectedProductIds = {};
  final Map<String, int> categoryRatings = {};
  final Set<String> collapsedCategories = {};
  final Set<String> selectedFeedback = {};

  final TextEditingController feedbackController = TextEditingController();

  final List<ExperienceFeedback> feedbackOptions = const [
    ExperienceFeedback(
      label: 'Loved the taste',
      icon: Icons.thumb_up_alt_outlined,
    ),
    ExperienceFeedback(
      label: 'Easy to prepare',
      icon: Icons.soup_kitchen_outlined,
    ),
    ExperienceFeedback(
      label: 'Felt beneficial for my gut',
      icon: Icons.sentiment_satisfied_alt_outlined,
    ),
    ExperienceFeedback(
      label: 'Would recommend to others',
      icon: Icons.favorite_border,
    ),
  ];

  static const List<ExperienceRating> ratings = [
    ExperienceRating(
      value: 1,
      label: 'Very bad',
      emoji: '😠',
      color: Color(0xFFFF7777),
    ),
    ExperienceRating(
      value: 2,
      label: 'Bad',
      emoji: '🙁',
      color: Color(0xFFFFA45D),
    ),
    ExperienceRating(
      value: 3,
      label: 'Okay',
      emoji: '😐',
      color: Color(0xFFFFD64F),
    ),
    ExperienceRating(
      value: 4,
      label: 'Good',
      emoji: '🙂',
      color: Color(0xFFB9DE72),
    ),
    ExperienceRating(
      value: 5,
      label: 'Loved it',
      emoji: '😄',
      color: Color(0xFF69CA83),
    ),
  ];

  @override
  void initState() {
    super.initState();

    selectedProductIds.addAll(widget.initiallySelectedIds ?? []);

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final provider = context.read<MpgFormProvider>();
      if (provider.uniqueMealItems.isEmpty) {
        provider.fetchUniqueMealItems(context);
      }
    });
  }

  @override
  void dispose() {
    feedbackController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: pageColor,
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final isDesktop = constraints.maxWidth > 700;
            final horizontalPadding = isDesktop ? 30.0 : 16.0;

            return Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 1000),
                child: Column(
                  children: [
                    _buildHeader(horizontalPadding),
                    Consumer<MpgFormProvider>(
                      builder: (context, provider, _) {
                        if (provider.isLoading(MpgLoading.uniqueMealItems) &&
                            provider.uniqueMealItems.isEmpty) {
                          return const Expanded(
                              child: Center(child: LoadingIndicator()));
                        }

                        if (provider.uniqueMealItems.isEmpty) {
                          return const Expanded(
                            child: Center(
                              child: CommonEmptyState(
                                title: 'No Meal Items Found',
                                message:
                                    'There are no meal items available at the moment.',
                                icon: Icons.restaurant_menu_outlined,
                              ),
                            ),
                          );
                        }

                        return Expanded(
                          child: SingleChildScrollView(
                            padding: EdgeInsets.fromLTRB(
                                horizontalPadding, 6, horizontalPadding, 18),
                            child: Column(
                              children: [
                                _buildTitle(),
                                const SizedBox(height: 18),
                                Column(
                                  children: List.generate(
                                    provider.uniqueMealItems.length,
                                    (index) => Padding(
                                      padding: const EdgeInsets.only(bottom: 9),
                                      child: _buildCategoryCard(
                                        provider.uniqueMealItems[index],
                                        isDesktop,
                                        index,
                                      ),
                                    ),
                                  ),
                                ),
                                _buildFeedbackSection(isDesktop),
                                const SizedBox(height: 12),
                                _buildContinueButton(),
                                _buildSkipButton(),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  /// ===============================================================
  /// HEADER
  /// ===============================================================

  Widget _buildHeader(double horizontalPadding) {
    final progress = widget.totalQuestions > 0
        ? (widget.questionNumber / widget.totalQuestions).clamp(0.0, 1.0)
        : 0.0;

    return Padding(
      padding: EdgeInsets.fromLTRB(horizontalPadding, 12, horizontalPadding, 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          IconButton(
            onPressed: () => Navigator.maybePop(context),
            icon: const Icon(
              Icons.arrow_back,
              color: headingColor,
              size: 25,
            ),
          ),
          const Spacer(),
          Column(
            children: [
              const Icon(
                Icons.eco_outlined,
                size: 22,
                color: primaryGreen,
              ),
              const Text(
                'GWC',
                style: TextStyle(
                  fontFamily: 'Georgia',
                  fontSize: 27,
                  height: 1,
                  fontWeight: FontWeight.bold,
                  color: headingColor,
                ),
              ),
              const SizedBox(height: 3),
              const Text(
                'G U T   W E L L N E S S   C L U B',
                style: TextStyle(
                  fontSize: 7,
                  letterSpacing: 0.5,
                  fontWeight: FontWeight.w600,
                  color: primaryGreen,
                ),
              ),
            ],
          ),
          const Spacer(),
          SizedBox(
            width: 110,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${widget.questionNumber} of ${widget.totalQuestions}',
                  style: const TextStyle(
                    color: headingColor,
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 7),
                ClipRRect(
                  borderRadius: BorderRadius.circular(20),
                  child: LinearProgressIndicator(
                    value: progress,
                    minHeight: 9,
                    backgroundColor: const Color(0xFFE4E8DF),
                    valueColor: const AlwaysStoppedAnimation<Color>(
                      primaryGreen,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTitle() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Which of these GWC food products did you enjoy?',
          style: TextStyle(
              fontFamily: 'Courier Prime',
              fontSize: fontSize22,
              color: headingColor,
              height: 0,
              fontWeight: FontWeight.w700),
        ),
        SizedBox(height: 5),
        Text(
          'Select the products you received and rate your experience '
          'for each category. Only products received by you are shown.',
          style: TextStyle(
            fontSize: fontSize11,
            fontFamily: fontBook,
            color: Color(0xFF687078),
          ),
        ),
      ],
    );
  }

  /// ===============================================================
  /// CATEGORY CARD
  /// ===============================================================

  String _categoryName(Categories category) =>
      (category.category ?? '').trim().isNotEmpty
          ? category.category!.trim()
          : 'Category';

  Color _categoryAccent(int index) {
    const colors = [
      Color(0xFFB84316),
      Color(0xFF9D193B),
      Color(0xFF245C42),
      Color(0xFF145B5C),
    ];
    return colors[index % colors.length];
  }

  Color _categoryBackground(int index) {
    const colors = [
      Color(0xFFFFF2E4),
      Color(0xFFFFEDF0),
      Color(0xFFEDF6E8),
      Color(0xFFEAF7F8),
    ];
    return colors[index % colors.length];
  }

  Color _categoryIconBackground(int index) {
    const colors = [
      Color(0xFFFFDFC0),
      Color(0xFFF9D9E0),
      Color(0xFFD9EBCB),
      Color(0xFFD1EBEC),
    ];
    return colors[index % colors.length];
  }

  IconData _categoryIcon(int index) {
    const icons = [
      Icons.local_fire_department_outlined,
      Icons.spa_outlined,
      Icons.grain,
      Icons.health_and_safety_outlined,
    ];
    return icons[index % icons.length];
  }

  Widget _buildCategoryCard(
    Categories category,
    bool isDesktop,
    int index,
  ) {
    final categoryName = _categoryName(category);
    final isCollapsed = collapsedCategories.contains(categoryName);
    final accentColor = _categoryAccent(index);

    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: _categoryBackground(index),
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          InkWell(
            onTap: () {
              setState(() {
                if (isCollapsed) {
                  collapsedCategories.remove(categoryName);
                } else {
                  collapsedCategories.add(categoryName);
                }
              });
            },
            borderRadius: BorderRadius.circular(12),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(6),
                  decoration: BoxDecoration(
                    color: _categoryIconBackground(index),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    _categoryIcon(index),
                    size: 4.h,
                    color: accentColor,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        categoryName,
                        style: TextStyle(
                          fontFamily: fontBold,
                          fontSize: fontSize20,
                          color: accentColor,
                        ),
                      ),
                      Text(
                        '${category.totalItems ?? category.items?.length ?? 0} items',
                        style: TextStyle(
                          fontSize: fontSize12,
                          fontFamily: fontBook,
                          color: const Color(0xFF59636A),
                        ),
                      ),
                    ],
                  ),
                ),
                Icon(
                  isCollapsed
                      ? Icons.keyboard_arrow_down
                      : Icons.keyboard_arrow_up,
                  size: 28,
                  color: accentColor,
                ),
              ],
            ),
          ),
          if (!isCollapsed) ...[
            const SizedBox(height: 12),
            _buildRatingPanel(category, accentColor),
            const SizedBox(height: 9),
            Text(
              'Select the $categoryName products you enjoyed',
              style: TextStyle(
                fontSize: fontSize12,
                fontFamily: fontBold,
                color: const Color(0xFF263A3D),
              ),
            ),
            const SizedBox(height: 8),
            _buildProductGrid(category, isDesktop, accentColor),
          ],
        ],
      ),
    );
  }

  /// ===============================================================
  /// RATING PANEL
  /// ===============================================================

  Widget _buildRatingPanel(Categories category, Color accentColor) {
    final categoryName = _categoryName(category);
    final selectedRating = categoryRatings[categoryName];

    return Container(
      padding: const EdgeInsets.fromLTRB(9, 10, 9, 9),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.64),
        borderRadius: BorderRadius.circular(15),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'How was your overall experience with $categoryName products?',
            style: TextStyle(
              fontSize: fontSize13,
              fontFamily: fontBold,
              color: Color(0xFF24363A),
            ),
          ),
          const SizedBox(height: 9),
          Row(
            children: ratings.map((rating) {
              final isSelected = selectedRating == rating.value;

              return Expanded(
                child: InkWell(
                  onTap: () {
                    setState(() {
                      categoryRatings[categoryName] = rating.value;
                    });
                  },
                  borderRadius: BorderRadius.circular(12),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 160),
                    padding: EdgeInsets.all(5),
                    decoration: BoxDecoration(
                      color: isSelected
                          ? rating.color.withValues(alpha: 0.20)
                          : Colors.transparent,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Column(
                      children: [
                        Container(
                          padding: EdgeInsets.all(5),
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: rating.color,
                            shape: BoxShape.circle,
                            border: isSelected
                                ? Border.all(
                                    color: accentColor,
                                    width: 2,
                                  )
                                : null,
                          ),
                          child: Text(
                            rating.emoji,
                            style: TextStyle(fontSize: fontSize18),
                          ),
                        ),
                        const SizedBox(height: 5),
                        FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Text(
                            rating.label,
                            style: TextStyle(
                              fontSize: fontSize10,
                              fontFamily: isSelected ? fontBold : fontBook,
                              color: rating.color,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }

  /// ===============================================================
  /// PRODUCT GRID
  /// ===============================================================

  Widget _buildProductGrid(
    Categories category,
    bool isDesktop,
    Color accentColor,
  ) {
    final items = category.items ?? [];

    if (items.isEmpty) {
      return Container(
        width: double.infinity,
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.6),
          borderRadius: BorderRadius.circular(12),
        ),
        child: const Text(
          'No products available in this category.',
          style: TextStyle(
            fontSize: 13,
            color: Color(0xFF69736E),
          ),
        ),
      );
    }

    return LayoutBuilder(
      builder: (context, constraints) {
        final crossAxisCount = isDesktop
            ? (constraints.maxWidth > 750 ? 3 : 3)
            : (constraints.maxWidth < 360 ? 1 : 3);

        return GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: items.length,
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: crossAxisCount,
            crossAxisSpacing: 8,
            mainAxisSpacing: 8,
            mainAxisExtent: 120,
          ),
          itemBuilder: (context, index) {
            final item = items[index];
            final itemId = item.itemId;
            final isSelected =
                itemId != null && selectedProductIds.contains(itemId);

            return _buildProductCard(item, isSelected, accentColor);
          },
        );
      },
    );
  }

  Widget _buildProductCard(
    UniqueMealItems product,
    bool isSelected,
    Color accentColor,
  ) {
    final productName = (product.name ?? '').trim();
    final details = [
      if ((product.totalWeight ?? '').trim().isNotEmpty &&
          product.totalWeight != 'null')
        product.totalWeight,
      if ((product.unit ?? '').trim().isNotEmpty && product.unit != 'null')
        product.unit,
    ].whereType<String>().join(' ');

    return InkWell(
      onTap: () {
        setState(() {
          final itemId = product.itemId;
          if (itemId == null) return;

          if (isSelected) {
            selectedProductIds.remove(itemId);
          } else {
            selectedProductIds.add(itemId);
          }
        });
      },
      borderRadius: BorderRadius.circular(14),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color:
              isSelected ? Colors.white : Colors.white.withValues(alpha: 0.85),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: isSelected ? accentColor : const Color(0xFFECECE7),
            width: isSelected ? 1.8 : 1,
          ),
        ),
        child: Stack(
          children: [
            Column(
              children: [
                Expanded(
                  child: Center(
                    child: Icon(
                      Icons.restaurant_menu_outlined,
                      size: 38,
                      color: accentColor.withValues(alpha: 0.75),
                    ),
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  productName.isEmpty ? 'Unnamed item' : productName,
                  textAlign: TextAlign.center,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 13,
                    height: 1.2,
                    fontWeight: FontWeight.w500,
                    color: Color(0xFF172E34),
                  ),
                ),
                if (details.isNotEmpty)
                  Text(
                    details,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 10,
                      color: Color(0xFF69736E),
                    ),
                  ),
              ],
            ),
            Positioned(
              top: 0,
              left: 0,
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 150),
                height: 23,
                width: 23,
                decoration: BoxDecoration(
                  color: isSelected ? accentColor : Colors.white,
                  borderRadius: BorderRadius.circular(6),
                  border: Border.all(
                    color: isSelected ? accentColor : const Color(0xFF52656B),
                    width: 1.3,
                  ),
                ),
                child: isSelected
                    ? const Icon(
                        Icons.check,
                        color: Colors.white,
                        size: 17,
                      )
                    : null,
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// ===============================================================
  /// FEEDBACK CHIPS
  /// ===============================================================

  Widget _buildFeedbackSection(bool isDesktop) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE7E8E2)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                height: 42,
                width: 42,
                decoration: const BoxDecoration(
                  color: Color(0xFFE7F2DD),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.spa_outlined,
                  color: primaryGreen,
                  size: 25,
                ),
              ),
              const SizedBox(width: 10),
              const Expanded(
                child: Text(
                  'Is there anything else you’d like to share about '
                  'your experience with these food products?',
                  style: TextStyle(
                    fontFamily: 'Georgia',
                    fontSize: 15,
                    height: 1.2,
                    fontWeight: FontWeight.bold,
                    color: headingColor,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: feedbackOptions.map((option) {
              final isSelected = selectedFeedback.contains(option.label);

              return InkWell(
                onTap: () {
                  setState(() {
                    if (isSelected) {
                      selectedFeedback.remove(option.label);
                    } else {
                      selectedFeedback.add(option.label);
                    }
                  });
                },
                borderRadius: BorderRadius.circular(11),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 150),
                  constraints: BoxConstraints(
                    minWidth: isDesktop ? 145 : 125,
                    maxWidth: isDesktop ? 210 : 180,
                  ),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 10,
                  ),
                  decoration: BoxDecoration(
                    color: isSelected ? const Color(0xFFE6F2E9) : Colors.white,
                    borderRadius: BorderRadius.circular(11),
                    border: Border.all(
                      color:
                          isSelected ? primaryGreen : const Color(0xFFE2E4DF),
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        option.icon,
                        color:
                            isSelected ? primaryGreen : const Color(0xFF294A3B),
                        size: 23,
                      ),
                      const SizedBox(width: 8),
                      Flexible(
                        child: Text(
                          option.label,
                          style: const TextStyle(
                            fontSize: 11,
                            height: 1.2,
                            color: Color(0xFF39464A),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }).toList(),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: feedbackController,
            maxLength: 300,
            maxLines: 2,
            minLines: 2,
            decoration: InputDecoration(
              hintText: 'Additional comments (optional)',
              hintStyle: const TextStyle(
                fontSize: 12,
                color: Color(0xFF929A96),
              ),
              filled: true,
              fillColor: const Color(0xFFFCFCF9),
              contentPadding: const EdgeInsets.all(12),
              counterStyle: const TextStyle(fontSize: 10),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
                borderSide: const BorderSide(
                  color: Color(0xFFE4E6E0),
                ),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
                borderSide: const BorderSide(
                  color: Color(0xFFE4E6E0),
                ),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
                borderSide: const BorderSide(
                  color: primaryGreen,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// ===============================================================
  /// CONTINUE / SKIP
  /// ===============================================================
  Widget _buildContinueButton() {
    return Consumer<MpgFormProvider>(
      builder: (context, provider, _) {
        final isSubmitting =
            provider.isLoading(MpgLoading.submitUniqueMealItems);

        return SizedBox(
          width: double.infinity,
          height: 48,
          child: ElevatedButton(
            onPressed: isSubmitting
                ? null
                : () async {
                    FocusScope.of(context).unfocus();

                    // Trigger validation through Provider.
                    provider.setShowFeedbackValidation(true);

                    final comment = feedbackController.text.trim();

                    if (selectedFeedback.isEmpty || comment.length < 3) {
                      return;
                    }

                    final List<Map<String, dynamic>> categoryPayload = [];

                    for (final category in provider.uniqueMealItems) {
                      final categoryId = category.categoryId;

                      if (categoryId == null) continue;

                      final categoryName = _categoryName(category);

                      final selectedIds = (category.items ?? [])
                          .where((item) =>
                              item.itemId != null &&
                              selectedProductIds.contains(item.itemId))
                          .map((item) => item.itemId!)
                          .toList();

                      if (selectedIds.isNotEmpty) {
                        categoryPayload.add({
                          'category_id': categoryId,
                          'rating': categoryRatings[categoryName] ?? 5,
                          'item_ids': selectedIds,
                        });
                      }
                    }

                    final Map<String, dynamic> requestBody = {
                      'categories': categoryPayload,
                      'feedback': selectedFeedback.toList(),
                      'comments': comment,
                    };

                    debugPrint(
                      'UNIQUE MEAL ITEMS BODY:\n'
                      '${const JsonEncoder.withIndent('  ').convert(requestBody)}',
                    );

                    final success = await provider.submitUniqueMealItemsApi(
                        context: context, requestBody: requestBody);

                    if (!mounted) return;

                    if (success) {
                      final selectedIds = selectedProductIds.toList();

                      final ratingText = categoryRatings.entries
                          .map((entry) => '${entry.key}: ${entry.value}/5')
                          .join(', ');

                      final feedbackText = [
                        'Feedback: ${selectedFeedback.join(', ')}',
                        comment,
                        if (ratingText.isNotEmpty) 'Ratings: $ratingText',
                      ].join('\n');

                      widget.onContinue?.call(selectedIds, feedbackText);
                    }
                  },
            style: ElevatedButton.styleFrom(
              backgroundColor: primaryGreen,
              foregroundColor: Colors.white,
              disabledBackgroundColor: primaryGreen.withValues(alpha: 0.65),
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
            child: isSubmitting
                ? const SizedBox(
                    width: 22,
                    height: 22,
                    child: CircularProgressIndicator(
                      strokeWidth: 2.2,
                      valueColor: AlwaysStoppedAnimation<Color>(
                        Colors.white,
                      ),
                    ),
                  )
                : const Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        'Continue',
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      SizedBox(width: 8),
                      Icon(Icons.arrow_forward_rounded, size: 18),
                    ],
                  ),
          ),
        );
      },
    );
  }

  Widget _buildSkipButton() {
    return Center(
      child: TextButton(
        onPressed: widget.onSkip,
        style: TextButton.styleFrom(
          foregroundColor: primaryGreen,
          minimumSize: Size.zero,
          padding: const EdgeInsets.symmetric(
            horizontal: 12,
            vertical: 8,
          ),
          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
        ),
        child: const Text(
          'Skip',
          style: TextStyle(
            fontSize: 12,
            decoration: TextDecoration.underline,
          ),
        ),
      ),
    );
  }
}
