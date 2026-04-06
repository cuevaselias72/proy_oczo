import 'package:flutter/material.dart';
import '../firebase/email_auth.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  bool isLoading = false;
  final conEmail = TextEditingController();
  final conPass = TextEditingController();
  final EmailAuth emailAuth = EmailAuth();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.red[700], // Fondo Rojo Oczo
      body: Center(
        child: SingleChildScrollView(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // Logo simulado de Oczo
              Container(
                padding: EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                decoration: BoxDecoration(
                  color: Colors.yellowAccent,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  "OCZO",
                  style: TextStyle(fontSize: 50, fontWeight: FontWeight.bold, color: Colors.red[700], letterSpacing: 5),
                ),
              ),
              SizedBox(height: 40),
              Container(
                width: 350,
                padding: EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: [BoxShadow(color: Colors.black26, blurRadius: 10)]
                ),
                child: Column(
                  children: [
                    TextFormField(
                      controller: conEmail,
                      decoration: InputDecoration(
                        labelText: "Correo",
                        prefixIcon: Icon(Icons.email, color: Colors.red),
                        border: OutlineInputBorder(),
                      )
                    ),
                    SizedBox(height: 20),
                    TextFormField(
                      controller: conPass,
                      obscureText: true,
                      decoration: InputDecoration(
                        labelText: "Contraseña",
                        prefixIcon: Icon(Icons.lock, color: Colors.red),
                        border: OutlineInputBorder(),
                      )
                    ),
                    SizedBox(height: 30),
                    isLoading 
                      ? CircularProgressIndicator(color: Colors.red)
                      : ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.yellowAccent,
                            foregroundColor: Colors.red[800],
                            minimumSize: Size(double.infinity, 50)
                          ),
                          onPressed: () async {
                            setState(() => isLoading = true);
                            bool res = await emailAuth.login(conEmail.text, conPass.text);
                            setState(() => isLoading = false);
                            if (res) {
                              Navigator.pushReplacementNamed(context, '/dash');
                            } else {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(content: Text('Error al iniciar sesión'), backgroundColor: Colors.red),
                              );
                            }
                          },
                          child: Text("Entrar al Punto de Venta", style: TextStyle(fontWeight: FontWeight.bold)),
                        ),
                    SizedBox(height: 15),
                    TextButton(
                      onPressed: () => Navigator.pushNamed(context, '/register'),
                      child: Text("¿No eres cajero? Regístrate", style: TextStyle(color: Colors.red[700])),
                    )
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}