import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';

import 'app_routes.dart';
import 'app_theme.dart';
import 'cardapio.dart';
import 'controllers/despesas_controller.dart';
import 'despesas.dart';
import 'eventos.dart';
import 'fotos.dart';
import 'firebase_options.dart';
import 'funcionamento.dart';
import 'home.dart';
import 'orcamento.dart';
import 'validades.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  if (FirebaseAuth.instance.currentUser == null) {
    await FirebaseAuth.instance.signInAnonymously();
  }
  try {
    await DespesasController.migrarDadosLocais();
  } catch (_) {
    // Mantém a cópia local para tentar novamente na próxima abertura.
  }
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: "Home's Pizzaria",
      theme: buildAppTheme(),
      initialRoute: AppRoutes.home,
      routes: {
        AppRoutes.home: (_) => const Home(),
        AppRoutes.funcionamento: (_) => const Funcionamento(),
        AppRoutes.cardapio: (_) => const Cardapio(),
        AppRoutes.fotos: (_) => const Fotos(),
        AppRoutes.orcamento: (_) => const Orcamento(),
        AppRoutes.agenda: (_) => const EventosAgenda(),
        AppRoutes.despesas: (_) => const Despesas(),
        AppRoutes.validades: (_) => const Validades(),
      },
    );
  }
}
