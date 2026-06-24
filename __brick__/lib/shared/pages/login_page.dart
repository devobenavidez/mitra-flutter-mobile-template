import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Pantalla de login. El botón de Google es un *seam*: añade `google_sign_in`,
/// obtén el `idToken` y pásalo a `loginWithIdToken`. Aquí queda el cableado al
/// AuthController; falta solo el SDK de Google sign-in.
class LoginPage extends ConsumerWidget {
  const LoginPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      body: Center(
        child: ElevatedButton.icon(
          icon: const Icon(Icons.login),
          label: const Text('Iniciar sesión con Google'),
          onPressed: () async {
            // TODO(auth): obtener idToken con google_sign_in y luego:
            // await ref.read(authControllerProvider.notifier)
            //     .loginWithIdToken(idToken);
          },
        ),
      ),
    );
  }
}
