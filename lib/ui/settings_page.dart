import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../utils/app_colors.dart';
import '../viewmodel/water_view_model.dart';

/// Ayarlar: Hazır hedeflerden birini seçme veya özel hedef girme.
/// Hedef değişince ViewModel tüm ekranları (Ana Sayfa dahil) günceller.
class SettingsPage extends StatefulWidget {
  const SettingsPage({super.key});

  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
  final TextEditingController _goalController = TextEditingController();
  String? _errorText;

  @override
  void dispose() {
    _goalController.dispose();
    super.dispose();
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context).hideCurrentSnackBar();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  /// Hazır hedef seçildiğinde (1500 / 2000 / 2500 / 3000)
  Future<void> _selectGoal(int goal) async {
    await context.read<WaterViewModel>().updateDailyGoal(goal);
    if (!mounted) return;
    _showMessage('Günlük hedef $goal ml olarak güncellendi');
  }

  /// Özel hedef "Kaydet" butonu
  Future<void> _saveCustomGoal() async {
    final String text = _goalController.text.trim();
    final String? error =
        await context.read<WaterViewModel>().updateCustomGoal(text);
    if (!mounted) return;

    if (error != null) {
      setState(() {
        _errorText = error;
      });
      return;
    }

    setState(() {
      _errorText = null;
    });
    _goalController.clear();
    FocusScope.of(context).unfocus();
    _showMessage('Günlük hedef $text ml olarak güncellendi');
  }

  @override
  Widget build(BuildContext context) {
    final WaterViewModel vm = context.watch<WaterViewModel>();

    if (vm.isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        // ---------- Mevcut hedef ----------
        Card(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              children: [
                const Icon(Icons.flag, size: 40, color: AppColors.blue),
                const SizedBox(height: 8),
                const Text(
                  'Mevcut günlük hedef',
                  style: TextStyle(color: AppColors.grey),
                ),
                Text(
                  '${vm.dailyGoal} ml',
                  style: const TextStyle(
                    fontSize: 32,
                    fontWeight: FontWeight.bold,
                    color: AppColors.navy,
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 24),

        // ---------- Hazır hedefler ----------
        const Text('Hazır Hedefler', style: _sectionTitle),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final int goal in WaterViewModel.goalOptions)
              ChoiceChip(
                label: Text('$goal ml'),
                selected: vm.dailyGoal == goal,
                onSelected: (_) => _selectGoal(goal),
                showCheckmark: false,
                shape: const StadiumBorder(), // Yuvarlak köşeler
                selectedColor: AppColors.navy,
                backgroundColor: AppColors.white,
                labelStyle: TextStyle(
                  color: vm.dailyGoal == goal
                      ? AppColors.white
                      : AppColors.navy,
                  fontWeight: FontWeight.bold,
                ),
              ),
          ],
        ),
        const SizedBox(height: 24),

        // ---------- Özel hedef ----------
        const Text('Özel Hedef', style: _sectionTitle),
        const SizedBox(height: 8),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: TextField(
                controller: _goalController,
                keyboardType: TextInputType.number,
                decoration: InputDecoration(
                  labelText: 'Hedef (ml)',
                  hintText: 'Örn. 1800',
                  helperText:
                      '${WaterViewModel.minGoal} - ${WaterViewModel.maxGoal} ml arası',
                  errorText: _errorText,
                ),
                onSubmitted: (_) => _saveCustomGoal(),
              ),
            ),
            const SizedBox(width: 8),
            SizedBox(
              height: 56,
              child: ElevatedButton(
                onPressed: _saveCustomGoal,
                child: const Text('Kaydet'),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

const TextStyle _sectionTitle = TextStyle(
  fontSize: 18,
  fontWeight: FontWeight.bold,
  color: AppColors.navy,
);
