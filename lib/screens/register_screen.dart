import 'package:flutter/material.dart';
import '../firebase/email_auth.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});
  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final conEmail = TextEditingController();
  final conPass = TextEditingController();
  bool isLoading = false;
  
  @override
  Widget build(BuildContext context) {
    final EmailAuth emailAuth = EmailAuth();

    return Scaffold(
      backgroundColor: Colors.red[700], // Fondo Rojo Oczo
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        iconTheme: IconThemeData(color: Colors.white),
      ),
      body: Center(
        child: SingleChildScrollView(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                padding: EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                decoration: BoxDecoration(
                  color: Colors.yellowAccent,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  "NUEVO CAJERO",
                  style: TextStyle(fontSize: 30, fontWeight: FontWeight.bold, color: Colors.red[700]),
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
                        labelText: "Correo Electrónico",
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
                            backgroundColor: Colors.red[700],
                            foregroundColor: Colors.white,
                            minimumSize: Size(double.infinity, 50)
                          ),
                          onPressed: () async {
                            setState(() => isLoading = true);
                            try {
                              bool res = await emailAuth.createUser(conEmail.text, conPass.text);
                              setState(() => isLoading = false);
                              if (res) {
                                ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Registro exitoso. Revisa tu correo.', style: TextStyle(color: Colors.white)), backgroundColor: Colors.green));
                                Navigator.pop(context); // Regresa al login
                              } else {
                                throw Exception("Ocurrió un error");
                              }
                            } catch (e) {
                              setState(() => isLoading = false);
                              ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error: ${e.toString()}'), backgroundColor: Colors.red));
                            }
                          },
                          child: Text("Registrar Cajero", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                        ),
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