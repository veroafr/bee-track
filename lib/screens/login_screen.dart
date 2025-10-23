import 'package:flutter/material.dart';
import '../services/auth_services.dart';

class LoginScreen extends StatefulWidget {
  final VoidCallback onLogin;
  const LoginScreen({super.key, required this.onLogin});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _form = GlobalKey<FormState>();
  final userCtrl = TextEditingController(text: 'admin@beetrack');
  final passCtrl = TextEditingController(text: 'Bee2025!');
  bool loading = false;
  String? error;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 420),
          child: Card(
            margin: const EdgeInsets.all(24),
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Form(
                key: _form,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Text('BeeTrack — Ingresar', style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: userCtrl,
                      decoration: const InputDecoration(labelText: 'Usuario'),
                      validator: (v)=> v==null||v.isEmpty? 'Obligatorio': null,
                    ),
                    TextFormField(
                      controller: passCtrl,
                      obscureText: true,
                      decoration: const InputDecoration(labelText: 'Contraseña'),
                      validator: (v)=> v==null||v.isEmpty? 'Obligatorio': null,
                    ),
                    if (error!=null) Padding(
                      padding: const EdgeInsets.only(top: 8),
                      child: Text(error!, style: const TextStyle(color: Colors.red)),
                    ),
                    const SizedBox(height: 16),
                    FilledButton.icon(
                      onPressed: loading? null : () async {
                        if(!_form.currentState!.validate()) return;
                        setState(()=>loading=true);
                        final ok = await AuthService.login(userCtrl.text, passCtrl.text);
                        setState(()=>loading=false);
                        if (ok) {
                          widget.onLogin();
                        } else {
                          setState(()=> error='Usuario o contraseña inválidos');
                        }
                      },
                      icon: const Icon(Icons.login),
                      label: Text(loading? 'Ingresando...' : 'Ingresar'),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
