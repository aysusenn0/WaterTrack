import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'data/app_database.dart';
import 'data/water_dao.dart';
import 'data/water_repository.dart';
import 'ui/main_screen.dart';
import 'utils/app_theme.dart';
import 'viewmodel/water_view_model.dart';

void main() {
  // Veritabanı gibi eklentiler runApp'ten önce kullanılacaksa gereklidir
  WidgetsFlutterBinding.ensureInitialized();

  // Katmanları birbirine bağla: Database -> DAO -> Repository
  final WaterDao dao = WaterDao(AppDatabase.instance);
  final WaterRepository repository = WaterRepository(dao);

  runApp(WaterTrackApp(repository: repository));
}

/// Uygulamanın kök widget'ı.
class WaterTrackApp extends StatelessWidget {
  final WaterRepository repository;

  const WaterTrackApp({super.key, required this.repository});

  @override
  Widget build(BuildContext context) {
    // ChangeNotifierProvider: ViewModel'i bir kez oluşturur ve
    // altındaki tüm ekranların erişebilmesini sağlar.
    return ChangeNotifierProvider<WaterViewModel>(
      create: (BuildContext context) {
        final WaterViewModel viewModel = WaterViewModel(repository);
        viewModel.loadAll(); // Uygulama açılınca verileri yükle
        return viewModel;
      },
      child: MaterialApp(
        title: 'WaterTrack',
        debugShowCheckedModeBanner: false, // Sağ üstteki "DEBUG" yazısını gizle
        theme: AppTheme.lightTheme,
        home: const MainScreen(),
      ),
    );
  }
}
