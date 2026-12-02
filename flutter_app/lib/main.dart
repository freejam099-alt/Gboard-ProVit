import 'dart:async';
import 'package:flutter/material.dart';
import 'core/services/release_service.dart';
import 'core/services/settings_store.dart';
import 'features/home/root_settings_page.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const GboardProApp());
}

class GboardProApp extends StatefulWidget {
  final GboardSettingsStore? store;
  final ReleaseAndBetaService? releaseService;

  const GboardProApp({super.key, this.store, this.releaseService});

  @override
  State<GboardProApp> createState() => _GboardProAppState();
}

class _GboardProAppState extends State<GboardProApp> {
  late final GboardSettingsStore _store = widget.store ?? GboardSettingsStore();
  late final ReleaseAndBetaService _releaseService = widget.releaseService ?? ReleaseAndBetaService();

  @override
  void initState() {
    super.initState();
    unawaited(_store.init());
  }

  @override
  void dispose() {
    if (widget.store == null) _store.dispose();
    if (widget.releaseService == null) _releaseService.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _store,
      builder: (context, _) {
        return MaterialApp(
          title: 'Gboard Pro',
          debugShowCheckedModeBanner: false,
          themeMode: _store.amoledBlackEnabled ? ThemeMode.dark : ThemeMode.system,
          theme: ThemeData(useMaterial3: true, brightness: Brightness.light),
          darkTheme: ThemeData(useMaterial3: true, brightness: Brightness.dark),
          home: RootSettingsPage(
            store: _store,
            releaseService: _releaseService,
          ),
        );
      },
    );
  }
}
