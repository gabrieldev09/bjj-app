import 'package:app/helpers/login_com_google/login_com_google.helper.dart';
import 'package:app/helpers/splash/abrir_splash.helper.dart';
import 'package:app/widgets/icones/icone_google.widget.dart';
import 'package:flutter/material.dart';

class SignInWithGoogleButtonWidget extends StatefulWidget {
  final bool habilitado;

  const SignInWithGoogleButtonWidget({Key? key, this.habilitado = false})
    : super(key: key);

  @override
  State<SignInWithGoogleButtonWidget> createState() =>
      _SignInWithGoogleButtonWidgetState();
}

class _SignInWithGoogleButtonWidgetState
    extends State<SignInWithGoogleButtonWidget> {
  @override
  Widget build(BuildContext context) {
    var size = MediaQuery.of(context).size;

    var fontSize = 16.0;

    if (size.width < 400) {
      fontSize = 16.0;
    }

    return MaterialButton(
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(50),
        side: const BorderSide(color: Color(0xFF222222)),
      ),
      color: Colors.white,
      onPressed:
          !widget.habilitado
              ? null
              : () async {
                await _fazerLoginComGoogle();
              },
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 16.0),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: <Widget>[
            ColorFiltered(
              colorFilter:
                  widget.habilitado
                      ? const ColorFilter.mode(
                        Colors.transparent,
                        BlendMode.multiply,
                      )
                      : const ColorFilter.matrix(<double>[
                        0.2126,
                        0.7152,
                        0.0722,
                        0,
                        0,
                        0.2126,
                        0.7152,
                        0.0722,
                        0,
                        0,
                        0.2126,
                        0.7152,
                        0.0722,
                        0,
                        0,
                        0,
                        0,
                        0,
                        1,
                        0,
                      ]),
              child: const IconeGoogleWidget(size: 30),
            ),
            const SizedBox(width: 10),
            Text(
              "Entrar com o Google",
              style: TextStyle(
                fontSize: fontSize,
                fontWeight: FontWeight.bold,
                color: const Color(0xFF333333),
              ),
              maxLines: 1,
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _fazerLoginComGoogle() async {
    final sucesso = await LoginComGoogleHelper.of(this).login();

    if (sucesso) {
      AbrirSplashHelper.of(this).abrir();
    }
  }
}
