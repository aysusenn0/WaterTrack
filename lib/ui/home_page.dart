import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../utils/app_colors.dart';
import '../viewmodel/water_view_model.dart';

/// Ana Sayfa: bugünkü toplam, hedef, kalan, yüzde, dairesel gösterge,
/// hızlı ekleme butonları, özel miktar girişi ve "son kaydı sil" butonu.
class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final TextEditingController _amountController = TextEditingController();
  String? _errorText; // Özel miktar hatalıysa TextField'ın altında görünür

  @override
  void dispose() {
    _amountController.dispose();
    super.dispose();
  }

  /// Ekranın altında kısa bir bilgi mesajı gösterir.
  void _showMessage(String message) {
    ScaffoldMessenger.of(context).hideCurrentSnackBar();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  /// +200 / +250 / +500 butonları
  Future<void> _addQuick(int amount) async {
    await context.read<WaterViewModel>().addWater(amount);
    if (!mounted) return; // Sayfa kapandıysa context kullanma
    _showMessage('+$amount ml eklendi');
  }

  /// Özel miktar "Ekle" butonu
  Future<void> _addCustom() async {
    final String text = _amountController.text.trim();
    final String? error =
        await context.read<WaterViewModel>().addCustomWater(text);
    if (!mounted) return;

    if (error != null) {
      // Hatalı giriş: mesajı TextField'ın altında göster
      setState(() {
        _errorText = error;
      });
      return;
    }

    // Başarılı: alanı temizle, klavyeyi kapat, mesaj göster
    setState(() {
      _errorText = null;
    });
    _amountController.clear();
    FocusScope.of(context).unfocus();
    _showMessage('+$text ml eklendi');
  }

  /// "Son kaydı sil" butonu
  Future<void> _deleteLast() async {
    final bool deleted =
        await context.read<WaterViewModel>().deleteLastIntake();
    if (!mounted) return;
    _showMessage(deleted ? 'Son kayıt silindi' : 'Bugün silinecek kayıt yok');
  }

  @override
  Widget build(BuildContext context) {
    // watch: ViewModel'deki veri değişince bu sayfa yeniden çizilir
    final WaterViewModel vm = context.watch<WaterViewModel>();

    if (vm.isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (vm.errorMessage != null)
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Text(
                vm.errorMessage!,
                style: const TextStyle(color: AppColors.red),
              ),
            ),

          // ---------- İlerleme kartı ----------
          Card(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                children: [
                  SizedBox(
                    width: 200,
                    height: 200,
                    child: Stack(
                      fit: StackFit.expand,
                      children: [
                        CircularProgressIndicator(
                          value: vm.progress,
                          strokeWidth: 16,
                          strokeCap: StrokeCap.round,
                          backgroundColor: AppColors.lightBlue,
                          color: AppColors.blue,
                        ),
                        Center(
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                '%${vm.percent}',
                                style: const TextStyle(
                                  fontSize: 40,
                                  fontWeight: FontWeight.bold,
                                  color: AppColors.navy,
                                ),
                              ),
                              Text(
                                '${vm.todayTotal} / ${vm.dailyGoal} ml',
                                style: const TextStyle(color: AppColors.grey),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),
                  Row(
                    children: [
                      Expanded(
                        child: _InfoBox(
                          title: 'Bugün',
                          value: '${vm.todayTotal} ml',
                        ),
                      ),
                      Expanded(
                        child: _InfoBox(
                          title: 'Hedef',
                          value: '${vm.dailyGoal} ml',
                        ),
                      ),
                      Expanded(
                        child: _InfoBox(
                          title: 'Kalan',
                          value: '${vm.remaining} ml',
                        ),
                      ),
                    ],
                  ),
                  if (vm.remaining == 0) ...[
                    const SizedBox(height: 16),
                    const Text(
                      'Tebrikler! Bugünkü hedefine ulaştın 🎉',
                      style: TextStyle(
                        color: AppColors.navy,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
          const SizedBox(height: 24),

          // ---------- Hızlı ekleme butonları ----------
          const Text('Hızlı Ekle', style: _sectionTitle),
          const SizedBox(height: 8),
          Row(
            children: [
              // quickAmounts listesindeki her miktar için bir buton oluştur
              for (final int amount in WaterViewModel.quickAmounts)
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                    child: ElevatedButton(
                      onPressed: () => _addQuick(amount),
                      child: Text('+$amount ml'),
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 24),

          // ---------- Özel miktar ----------
          const Text('Özel Miktar', style: _sectionTitle),
          const SizedBox(height: 8),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: TextField(
                  controller: _amountController,
                  keyboardType: TextInputType.number,
                  decoration: InputDecoration(
                    labelText: 'Miktar (ml)',
                    hintText: 'Örn. 330',
                    errorText: _errorText,
                  ),
                  onSubmitted: (_) => _addCustom(),
                ),
              ),
              const SizedBox(width: 8),
              SizedBox(
                height: 56,
                child: ElevatedButton(
                  onPressed: _addCustom,
                  child: const Text('Ekle'),
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),

          // ---------- Son kaydı sil ----------
          OutlinedButton.icon(
            onPressed: _deleteLast,
            icon: const Icon(Icons.undo),
            label: const Text('Son kaydı sil'),
            style: OutlinedButton.styleFrom(
              foregroundColor: AppColors.red,
              side: const BorderSide(color: AppColors.red),
            ),
          ),
        ],
      ),
    );
  }
}

const TextStyle _sectionTitle = TextStyle(
  fontSize: 18,
  fontWeight: FontWeight.bold,
  color: AppColors.navy,
);

/// "Bugün / Hedef / Kalan" kutucuklarından biri.
class _InfoBox extends StatelessWidget {
  final String title;
  final String value;

  const _InfoBox({required this.title, required this.value});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(title, style: const TextStyle(color: AppColors.grey)),
        const SizedBox(height: 4),
        Text(
          value,
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            color: AppColors.navy,
          ),
        ),
      ],
    );
  }
}
