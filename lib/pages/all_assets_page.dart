import 'package:flutter/material.dart';
import '../models/asset_model.dart';
import '../services/data_refresh.dart';
import '../services/firestore_service.dart';
import '../widgets/asset_page/asset_detail_card.dart';
import '../widgets/asset_page/date_range_dropdown.dart';
import '../theme/app_colors.dart';

class AllAssetsPage extends StatefulWidget {
  const AllAssetsPage({super.key});

  @override
  State<AllAssetsPage> createState() => _AllAssetsPageState();
}

class _AllAssetsPageState extends State<AllAssetsPage> with DataRefreshMixin {
  final _service = FirestoreService();
  DateTime? _start;
  DateTime? _end;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: context.colors.scaffoldBg,
        elevation: 0,
        scrolledUnderElevation: 0,
        foregroundColor: context.colors.textPrimary,
        title: const Text(
          'Varlık Detayları',
          style: TextStyle(fontSize: 17, fontWeight: FontWeight.w600),
        ),
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
            child: DateRangeDropdown(
              onChanged: (start, end) => setState(() {
                _start = start;
                _end = end;
              }),
            ),
          ),
          Expanded(
            child: StreamBuilder<List<AssetModel>>(
              stream: _service.getAssets(),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }
                if (snapshot.hasError) {
                  return Center(child: Text('Hata: ${snapshot.error}'));
                }

                final assets = (snapshot.data ?? []).where((a) {
                  if (_start != null && a.date.isBefore(_start!)) return false;
                  if (_end != null && a.date.isAfter(_end!)) return false;
                  return true;
                }).toList();

                if (assets.isEmpty) {
                  return Center(
                    child: Text(
                      'Bu döneme ait varlık bulunamadı.',
                      style: TextStyle(
                        color: Theme.of(
                          context,
                        ).colorScheme.onSurface.withValues(alpha: 0.4),
                      ),
                    ),
                  );
                }

                return ListView.builder(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  itemCount: assets.length,
                  itemBuilder: (context, index) =>
                      AssetDetailCard(asset: assets[index]),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
