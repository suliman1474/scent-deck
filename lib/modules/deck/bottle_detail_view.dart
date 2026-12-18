import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

import '../../core/constants/app_colors.dart';
import '../../core/constants/app_text_styles.dart';
import '../../core/utils/fragrance_resolver.dart';
import '../../core/widgets/gold_cta_button.dart';
import '../../core/widgets/procedural_bottle_widget.dart';
import '../../core/widgets/scent_note_chip.dart';
import '../../data/repositories/catalog_repository.dart';
import '../../data/repositories/deck_repository.dart';

class BottleDetailView extends StatefulWidget {
  const BottleDetailView({super.key});

  @override
  State<BottleDetailView> createState() => _BottleDetailViewState();
}

class _BottleDetailViewState extends State<BottleDetailView> {
  late final String itemId;
  late final TextEditingController _noteController;

  @override
  void initState() {
    super.initState();
    itemId = Get.arguments as String;
    final deck = Get.find<DeckRepository>();
    final item = deck.byId(itemId);
    _noteController = TextEditingController(text: item?.personalNote ?? '');
  }

  @override
  void dispose() {
    _noteController.dispose();
    super.dispose();
  }

  Future<void> _saveNote() async {
    final deck = Get.find<DeckRepository>();
    final item = deck.byId(itemId);
    if (item == null) return;
    await deck.update(item.copyWith(personalNote: _noteController.text.trim()));
    Get.snackbar('Saved', 'Personal note updated');
  }

  Future<void> _delete() async {
    final confirmed = await Get.dialog<bool>(
      AlertDialog(
        backgroundColor: AppColors.surfaceElevated,
        title: const Text('Remove bottle?'),
        content: const Text('This removes the bottle from your deck.'),
        actions: [
          TextButton(onPressed: () => Get.back(result: false), child: const Text('Cancel')),
          TextButton(onPressed: () => Get.back(result: true), child: const Text('Remove')),
        ],
      ),
    );
    if (confirmed != true) return;
    await Get.find<DeckRepository>().remove(itemId);
    Get.back();
  }

  @override
  Widget build(BuildContext context) {
    final deck = Get.find<DeckRepository>();
    final catalog = Get.find<CatalogRepository>();

    return Obx(() {
      final item = deck.byId(itemId);
      if (item == null) {
        return Scaffold(
          appBar: AppBar(title: const Text('Bottle')),
          body: const Center(child: Text('Bottle not found')),
        );
      }

      final resolved = FragranceResolver.resolve(item, catalog);
      if (resolved == null) {
        return Scaffold(
          appBar: AppBar(title: const Text('Bottle')),
          body: const Center(child: Text('Could not load fragrance')),
        );
      }

      final allNotes = [
        ...resolved.topNotes,
        ...resolved.middleNotes,
        ...resolved.baseNotes,
      ];

      return Scaffold(
        appBar: AppBar(
          title: Text(resolved.name, maxLines: 1, overflow: TextOverflow.ellipsis),
          actions: [
            IconButton(
              icon: const Icon(Icons.delete_outline),
              onPressed: _delete,
            ),
          ],
        ),
        body: SingleChildScrollView(
          padding: EdgeInsets.all(20.w),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Center(
                child: ProceduralBottleWidget(
                  accentHex: resolved.accentHex,
                  concentration: resolved.concentration,
                  width: 120.w,
                  height: 160.h,
                  showLabel: true,
                  name: resolved.name,
                  brand: resolved.brand,
                ),
              ),
              SizedBox(height: 20.h),
              Text(
                '${resolved.scentFamily} · ${resolved.concentration}',
                style: AppTextStyles.label(),
                textAlign: TextAlign.center,
              ),
              SizedBox(height: 24.h),
              Row(
                children: [
                  Expanded(
                    child: _StatCard(
                      label: 'Wears',
                      value: '${item.wearCount}',
                      onTap: () => deck.incrementWear(itemId),
                    ),
                  ),
                  SizedBox(width: 12.w),
                  Expanded(
                    child: _StatCard(
                      label: 'Compliments',
                      value: '${item.complimentCount}',
                      onTap: () => deck.incrementCompliment(itemId),
                    ),
                  ),
                ],
              ),
              SizedBox(height: 24.h),
              Text('Notes', style: AppTextStyles.title(fontSize: 18)),
              SizedBox(height: 10.h),
              Wrap(
                spacing: 8.w,
                runSpacing: 8.h,
                children: allNotes.isEmpty
                    ? [const ScentNoteChip(label: 'No notes listed')]
                    : allNotes.map((n) => ScentNoteChip(label: n)).toList(),
              ),
              SizedBox(height: 24.h),
              Text('Personal note', style: AppTextStyles.title(fontSize: 18)),
              SizedBox(height: 10.h),
              TextField(
                controller: _noteController,
                maxLines: 4,
                decoration: const InputDecoration(
                  hintText: 'How does this wear for you?',
                ),
              ),
              SizedBox(height: 12.h),
              GoldCtaButton(label: 'Save note', onPressed: _saveNote),
            ],
          ),
        ),
      );
    });
  }
}

class _StatCard extends StatelessWidget {
  const _StatCard({
    required this.label,
    required this.value,
    required this.onTap,
  });

  final String label;
  final String value;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.surfaceElevated,
      borderRadius: BorderRadius.circular(12.r),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12.r),
        child: Padding(
          padding: EdgeInsets.symmetric(vertical: 16.h, horizontal: 12.w),
          child: Column(
            children: [
              Text(value, style: AppTextStyles.display(fontSize: 28)),
              SizedBox(height: 4.h),
              Text(label, style: AppTextStyles.label()),
              SizedBox(height: 4.h),
              Text('Tap +1', style: AppTextStyles.label(fontSize: 10)),
            ],
          ),
        ),
      ),
    );
  }
}