import 'package:admin/helpers/abrir_home.helper.dart';
import 'package:admin/helpers/abrir_login.helper.dart';
import 'package:admin/widgets/auth_notifier.dart';
import 'package:admin/widgets/logo.widget.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class SplashPage extends StatefulWidget {
  const SplashPage({super.key});

  @override
  State<SplashPage> createState() => _SplashPageState();
}

class _SplashPageState extends State<SplashPage> {
  @override
  void initState() {
    super.initState();
    // aguarda 1º frame para ter context seguro
    WidgetsBinding.instance.addPostFrameCallback((_) => _initApp());
  }

  Future<void> _initApp() async {
    // Simula carregamento de recursos mínimos
    await Future.delayed(const Duration(milliseconds: 500));

    final logged = context.read<AuthNotifier>().logged;

    if (logged) {
      await AbrirHomeHelper.of(this).abrir();
    } else {
      await AbrirLoginHelper.of(this).abrir();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: const [
            LogoWidget(size: 200),
            SizedBox(height: 10),
            Text(
              'Admin',
              textAlign: TextAlign.center,
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 30),
            ),
            SizedBox(height: 30),
            CircularProgressIndicator(), // animação de carregamento
          ],
        ),
      ),
    );
  }
}
