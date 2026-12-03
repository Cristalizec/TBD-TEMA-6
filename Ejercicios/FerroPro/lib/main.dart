import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'app.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  const url = String.fromEnvironment('SUPABASE_URL', defaultValue: 'http://10.0.2.2:54321');
  const key = String.fromEnvironment('SUPABASE_KEY');
  if (key.isEmpty) {
    runApp(const MaterialApp(home: Scaffold(body: Center(child: Padding(padding: EdgeInsets.all(24), child: Text('Falta SUPABASE_KEY. Ejecuta scripts/run_local.ps1 o configura --dart-define según README.md.'))))));
    return;
  }
  try {
    await Supabase.initialize(url: url, anonKey: key);
    runApp(const FerroApp());
  } catch (e) {
    runApp(MaterialApp(home: Scaffold(body: Center(child: Padding(padding: const EdgeInsets.all(24), child: Text('No se pudo inicializar Supabase: $e'))))));
  }
}
