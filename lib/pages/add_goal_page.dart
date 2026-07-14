import 'package:flutter/material.dart';

import '../extensions/goal_icon_extension.dart';
import '../models/goal_model.dart';
import '../services/firestore_service.dart';
import '../theme/app_colors.dart';

/// Yeni birikim hedefi oluşturma ekranı — ad, ikon, hedef tutar ve
/// opsiyonel başlangıç birikimi.
class AddGoalPage extends StatefulWidget {
  const AddGoalPage({super.key});

  @override
  State<AddGoalPage> createState() => _AddGoalPageState();
}

class _AddGoalPageState extends State<AddGoalPage> {
  final _service = FirestoreService();

  final _nameController = TextEditingController();
  final _targetController = TextEditingController();
  final _currentController = TextEditingController();

  String _selectedIcon = 'savings';
  bool _isSaving = false;

  @override
  void dispose() {
    _nameController.dispose();
    _targetController.dispose();
    _currentController.dispose();
    super.dispose();
  }

  double _parse(TextEditingController c) =>
      double.tryParse(c.text.trim().replaceAll(',', '.')) ?? 0;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Scaffold(
      appBar: AppBar(
        elevation: 0,
        centerTitle: true,
        title: Text(
          'Yeni Hedef',
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w600,
            color: c.textPrimary,
          ),
        ),
        leading: IconButton(
          icon: Icon(
            Icons.arrow_back_ios_new_rounded,
            size: 18,
            color: c.textPrimary,
          ),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _label('Hedef Adı'),
              _inputCard(
                child: TextField(
                  controller: _nameController,
                  textCapitalization: TextCapitalization.sentences,
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                    color: c.textPrimary,
                  ),
                  decoration: _decoration('Örn. Acil Durum Fonu'),
                ),
              ),

              _label('İkon'),
              _iconPicker(),

              _label('Hedef Tutar (₺)'),
              _inputCard(
                child: TextField(
                  controller: _targetController,
                  keyboardType:
                      const TextInputType.numberWithOptions(decimal: true),
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                    color: c.textPrimary,
                  ),
                  decoration: _decoration('Örn. 100000'),
                ),
              ),

              _label('Başlangıç Birikimi (₺) — opsiyonel'),
              _inputCard(
                child: TextField(
                  controller: _currentController,
                  keyboardType:
                      const TextInputType.numberWithOptions(decimal: true),
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                    color: c.textPrimary,
                  ),
                  decoration: _decoration('Örn. 25000'),
                ),
              ),

              const SizedBox(height: 28),
              SizedBox(
                width: double.infinity,
                height: 56,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: c.accent,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(AppColors.radiusL),
                    ),
                  ),
                  onPressed: _isSaving ? null : _submit,
                  child: _isSaving
                      ? SizedBox(
                          width: 22,
                          height: 22,
                          child: CircularProgressIndicator(
                            strokeWidth: 2.5,
                            color: c.onAccent,
                          ),
                        )
                      : Text(
                          'Hedefi Kaydet',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                            color: c.onAccent,
                          ),
                        ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _label(String text) => Padding(
        padding: const EdgeInsets.fromLTRB(2, 18, 2, 8),
        child: Text(
          text,
          style: TextStyle(
            fontSize: 12.5,
            fontWeight: FontWeight.w700,
            color: context.colors.textSecondary,
          ),
        ),
      );

  Widget _inputCard({required Widget child}) {
    final c = context.colors;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14),
      decoration: BoxDecoration(
        color: c.surface,
        borderRadius: BorderRadius.circular(AppColors.radiusM),
        border: Border.all(color: c.cardBorder),
      ),
      child: child,
    );
  }

  InputDecoration _decoration(String hint) => InputDecoration(
        border: InputBorder.none,
        hintText: hint,
        hintStyle: TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.w500,
          color: context.colors.textTertiary,
        ),
      );

  Widget _iconPicker() {
    final c = context.colors;
    return Wrap(
      spacing: 10,
      runSpacing: 10,
      children: goalIcons.entries.map((e) {
        final selected = e.key == _selectedIcon;
        return GestureDetector(
          onTap: () => setState(() => _selectedIcon = e.key),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 140),
            width: 52,
            height: 52,
            decoration: BoxDecoration(
              color: selected ? c.accent : c.surface,
              borderRadius: BorderRadius.circular(AppColors.radiusM),
              border: Border.all(
                color: selected ? c.accent : c.cardBorder,
              ),
            ),
            child: Icon(
              e.value,
              size: 24,
              color: selected ? c.onAccent : c.textSecondary,
            ),
          ),
        );
      }).toList(),
    );
  }

  Future<void> _submit() async {
    final name = _nameController.text.trim();
    final target = _parse(_targetController);
    final current = _parse(_currentController);

    if (name.isEmpty) {
      _showError('Hedef adı boş olamaz');
      return;
    }
    if (target <= 0) {
      _showError('Hedef tutar sıfırdan büyük olmalı');
      return;
    }
    if (current < 0) {
      _showError('Başlangıç birikimi negatif olamaz');
      return;
    }

    setState(() => _isSaving = true);
    try {
      await _service.addGoal(
        GoalModel(
          id: '',
          name: name,
          icon: _selectedIcon,
          targetAmount: target,
          currentAmount: current,
          progress: 0,
          completed: false,
          createdAt: DateTime.now(),
        ),
      );
      if (mounted) Navigator.pop(context, true);
    } catch (e) {
      _showError(e.toString().replaceAll('Exception: ', ''));
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  void _showError(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(msg),
        backgroundColor: context.colors.expense,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
  }
}
