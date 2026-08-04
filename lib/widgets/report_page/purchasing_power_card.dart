import 'dart:async';

import 'package:flutter/material.dart';

import '../../extensions/purchasing_power_unit_extension.dart';
import '../../models/enums/purchasing_power_unit.dart';
import '../../models/net_worth_report.dart';
import '../../pages/purchasing_power_page.dart';
import '../../services/api_exception.dart';
import '../../services/data_refresh.dart';
import '../../services/net_worth_service.dart';
import '../../theme/app_colors.dart';
import '../../utils/dates.dart';
import '../common/app_ui.dart';
import 'opening_balance_prompt.dart';
import 'purchasing_power_sparkline.dart';
import 'purchasing_power_unit_selector.dart';

enum _CardStatus { loading, setup, backfilling, ready, hidden }

/// Alım Gücü Karnesi kartı — Raporlar sayfasının en üstünde durur.
///
/// Durumlar:
/// - kurulum  : report 400 `OPENING_BALANCE_REQUIRED` → [OpeningBalancePrompt]
/// - backfill : 202 / poll sürerken iskelet + "Geçmişin hazırlanıyor"
/// - veri     : segment seçici + değer + sparkline + AI notu
/// - cache    : ağ hatasında son yanıt + "… itibarıyla" notu
/// - gizli    : ağ hatası ve cache yoksa kart hiç çizilmez
class PurchasingPowerCard extends StatefulWidget {
  /// Test için enjekte edilebilir; verilmezse gerçek servis kullanılır.
  final NetWorthService? service;

  const PurchasingPowerCard({super.key, this.service});

  @override
  State<PurchasingPowerCard> createState() => _PurchasingPowerCardState();
}

class _PurchasingPowerCardState extends State<PurchasingPowerCard> {
  late final NetWorthService _service = widget.service ?? NetWorthService();

  _CardStatus _status = _CardStatus.loading;
  NetWorthReportResult? _result;
  PurchasingPowerUnit _unit = PurchasingPowerUnit.tl;

  Timer? _pollTimer;
  int _pollAttempts = 0;
  bool _pollBusy = false;
  bool _busy = false;

  /// Backfill widget ömrü boyunca en fazla bir kez tetiklenir —
  /// sunucu "tamamlandı" deyip rapor hâlâ backfill'siz dönerse
  /// `_load ↔ _startBackfill` döngüsüne girilmez.
  bool _backfillTriggered = false;

  @override
  void initState() {
    super.initState();
    _load();
    // Her yazma işleminde tetiklenir; aynı-gün cache sayesinde ağa çıkmaz,
    // açılış bakiyesi değişip cache silindiyse yeniden çeker.
    dataRevision.addListener(_onDataChanged);
  }

  @override
  void dispose() {
    _pollTimer?.cancel();
    dataRevision.removeListener(_onDataChanged);
    super.dispose();
  }

  void _onDataChanged() {
    if (_status == _CardStatus.ready || _status == _CardStatus.hidden) {
      _load(quiet: true);
    }
  }

  Future<void> _load({bool force = false, bool quiet = false}) async {
    if (_busy) return;
    _busy = true;
    if (!quiet) setState(() => _status = _CardStatus.loading);
    try {
      final res = await _service.fetchReport(forceRefresh: force);
      if (!mounted) return;
      if (!res.report.isBackfilled && !res.stale && !_backfillTriggered) {
        _backfillTriggered = true;
        await _startBackfill();
        return;
      }
      setState(() {
        _result = res;
        _status = _CardStatus.ready;
      });
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() => _status = e.code == 'OPENING_BALANCE_REQUIRED'
          ? _CardStatus.setup
          : _CardStatus.hidden);
    } on NetWorthException {
      if (mounted) setState(() => _status = _CardStatus.hidden);
    } finally {
      _busy = false;
    }
  }

  /// `isBackfilled: false` görüldüğünde bir kez tetiklenir (idempotent).
  Future<void> _startBackfill() async {
    setState(() => _status = _CardStatus.backfilling);
    try {
      final res = await _service.triggerBackfill();
      if (!mounted) return;
      if (res.processing) {
        _startPolling();
      } else {
        _busy = false;
        await _load(force: true, quiet: true);
        if (mounted && _status == _CardStatus.backfilling) {
          // Rapor gelmediyse kartı kilitli bırakma.
          setState(() => _status = _CardStatus.hidden);
        }
      }
    } on NetWorthException {
      // NOT_ENOUGH_HISTORY vb. — gösterilecek geçmiş yok, kartı gizle.
      if (mounted) setState(() => _status = _CardStatus.hidden);
    }
  }

  /// Backfill 202 döndü: rapor hazır olana dek 2 sn arayla yokla.
  void _startPolling() {
    _pollAttempts = 0;
    _pollTimer?.cancel();
    _pollTimer = Timer.periodic(const Duration(seconds: 2), (t) async {
      if (!mounted) {
        t.cancel();
        return;
      }
      if (++_pollAttempts > 60) {
        t.cancel();
        setState(() => _status = _CardStatus.hidden);
        return;
      }
      if (_pollBusy) return; // önceki yoklama hâlâ sürüyor
      _pollBusy = true;
      try {
        final res = await _service.fetchReport(forceRefresh: true);
        if (!res.report.isBackfilled || res.stale) return; // hazır değil
        t.cancel();
        if (mounted) {
          setState(() {
            _result = res;
            _status = _CardStatus.ready;
          });
        }
      } on ApiException catch (e) {
        if (e.code == 'OPENING_BALANCE_REQUIRED' && mounted) {
          t.cancel();
          setState(() => _status = _CardStatus.setup);
        }
      } on NetWorthException {
        // geçici hata — yoklamaya devam
      } finally {
        _pollBusy = false;
      }
    });
  }

  Future<void> _submitOpeningBalance(double amount, DateTime date) async {
    await _service.setOpeningBalance(amount, date);
    _backfillTriggered = true;
    if (mounted) await _startBackfill();
  }

  @override
  Widget build(BuildContext context) {
    switch (_status) {
      case _CardStatus.hidden:
        return const SizedBox.shrink();
      case _CardStatus.loading:
        return const Padding(
          padding: EdgeInsets.only(bottom: 14),
          child: _SkeletonCard(),
        );
      case _CardStatus.backfilling:
        return const Padding(
          padding: EdgeInsets.only(bottom: 14),
          child: _SkeletonCard(message: 'Geçmişin hazırlanıyor…'),
        );
      case _CardStatus.setup:
        return Padding(
          padding: const EdgeInsets.only(bottom: 14),
          child: OpeningBalancePrompt(onSubmit: _submitOpeningBalance),
        );
      case _CardStatus.ready:
        return Padding(
          padding: const EdgeInsets.only(bottom: 14),
          child: _buildReady(context),
        );
    }
  }

  Widget _buildReady(BuildContext context) {
    final c = context.colors;
    final result = _result!;
    final report = result.report;
    final stat = report.statFor(_unit);

    return AppCard(
      radius: AppColors.radiusL,
      onTap: () => Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => PurchasingPowerPage(
            report: report,
            initialUnit: _unit,
            service: _service,
          ),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  'ALIM GÜCÜ',
                  style: TextStyle(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 1,
                    color: c.textTertiary,
                  ),
                ),
              ),
              PurchasingPowerUnitSelector(
                selected: _unit,
                onChanged: (u) => setState(() => _unit = u),
              ),
            ],
          ),
          if (result.stale) ...[
            const SizedBox(height: 6),
            Row(
              children: [
                Icon(Icons.wifi_off_rounded, size: 12, color: c.textTertiary),
                const SizedBox(width: 5),
                Text(
                  '${formatShortDateTime(result.fetchedAt)} itibarıyla',
                  style: TextStyle(fontSize: 11, color: c.textTertiary),
                ),
              ],
            ),
          ],
          const SizedBox(height: 10),
          Text(
            _unit.format(stat.value),
            style: TextStyle(
              fontSize: 26,
              fontWeight: FontWeight.w700,
              letterSpacing: -0.5,
              color: c.textPrimary,
              fontFamily: 'SpaceGrotesk',
            ),
          ),
          const SizedBox(height: 4),
          _deltaRow(c, stat),
          const SizedBox(height: 12),
          PurchasingPowerSparkline(
            values: [for (final p in report.series) p.valueFor(_unit)],
            color: c.accent,
          ),
          if (report.insight != null) ...[
            const SizedBox(height: 12),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(Icons.auto_awesome, size: 14, color: c.gold),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    report.insight!.textFor(_unit),
                    style: TextStyle(
                      fontSize: 12.5,
                      height: 1.45,
                      color: c.textSecondary,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  Widget _deltaRow(AppColors c, NetWorthUnitStat stat) {
    final pct = stat.changePct;
    if (pct == null) {
      return Text(
        'Karşılaştırma için 1 ay daha gerek',
        style: TextStyle(fontSize: 12.5, color: c.textTertiary),
      );
    }
    // Birim fark etmeksizin: değer artıyorsa kazanç, düşüyorsa kayıp rengi.
    final color = pct >= 0 ? c.gainColor : c.lossColor;
    final abs = stat.changeAbs;
    return Row(
      children: [
        Icon(
          pct >= 0 ? Icons.trending_up_rounded : Icons.trending_down_rounded,
          size: 16,
          color: color,
        ),
        const SizedBox(width: 5),
        Text(
          // Backend 2 haneye yuvarlanmış gönderir; tekrar yuvarlanmaz.
          _fmtPct(pct),
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w700,
            color: color,
          ),
        ),
        if (abs != null) ...[
          Text(
            '  ·  ${_unit.format(abs, sign: true)}',
            style: TextStyle(
              fontSize: 12.5,
              fontWeight: FontWeight.w600,
              color: color,
            ),
          ),
        ],
        const SizedBox(width: 6),
        Text(
          '3 ayda',
          style: TextStyle(fontSize: 12, color: c.textTertiary),
        ),
      ],
    );
  }
}

/// "%8" / "−%7,55" — backend'in yuvarladığı değeri olduğu gibi gösterir.
String _fmtPct(double pct) {
  final neg = pct < 0;
  var s = pct.abs().toString();
  if (s.contains('.')) {
    s = s.replaceFirst(RegExp(r'0+$'), '').replaceFirst(RegExp(r'\.$'), '');
  }
  return '${neg ? '−' : '+'}%${s.replaceAll('.', ',')}';
}

/// Yükleme / backfill iskeleti — hafif nabız animasyonlu çubuklar.
class _SkeletonCard extends StatefulWidget {
  final String? message;

  const _SkeletonCard({this.message});

  @override
  State<_SkeletonCard> createState() => _SkeletonCardState();
}

class _SkeletonCardState extends State<_SkeletonCard>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 900),
    lowerBound: 0.45,
    upperBound: 1,
  )..repeat(reverse: true);

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    Widget bar(double width, double height) => Container(
          width: width,
          height: height,
          decoration: BoxDecoration(
            color: c.surfaceVariant,
            borderRadius: BorderRadius.circular(6),
          ),
        );
    return AppCard(
      radius: AppColors.radiusL,
      child: FadeTransition(
        opacity: _controller,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            bar(90, 12),
            const SizedBox(height: 14),
            bar(160, 26),
            const SizedBox(height: 10),
            bar(double.infinity, 44),
            if (widget.message != null) ...[
              const SizedBox(height: 12),
              Text(
                widget.message!,
                style: TextStyle(fontSize: 12.5, color: c.textTertiary),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
