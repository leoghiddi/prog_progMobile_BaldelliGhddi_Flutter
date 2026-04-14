import 'package:email_validator/email_validator.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:goodgames/screens/creaAcc_screen.dart';
import 'package:goodgames/services/auth_service.dart';
import 'package:goodgames/ui_compoents/top_bar.dart' as topbar;

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => LoginScreenState();
}

class LoginScreenState extends State<LoginScreen> {
  final AuthService _auth = AuthService();
  
  // Controllers per gestire i valori dei campi di testo
  final TextEditingController emailController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();
  
  // Variabile per gestire la visibilità della password
  bool obscurePassword = true;

  @override
  void dispose() {
    // Pulizia dei controller
    emailController.dispose();
    passwordController.dispose();
    super.dispose();
  }

  // Funzione per gestire il login
  Future<void> handleLogin() async {
    // Validazione campi
    if (emailController.text.trim().isEmpty) {
      showSnackBar('Inserisci email o gamertag', Colors.red);
      return;
    }
    
    if (passwordController.text.isEmpty) {
      showSnackBar('Inserisci la password', Colors.red);
      return;
    }
    try {
      if(EmailValidator.validate(emailController.text.trim())) {
        // Se è un'email valida, prova a fare il login con email
        User? user = await _auth.signInWithEmail(
          emailController.text.trim(),
          passwordController.text,
        );
        if (user != null && mounted) {
          showSnackBar('Login effettuato con successo!', Colors.green);
          // Il login è avvenuto, il main.dart gestirà automaticamente la navigazione
        }
      } else {
        // Altrimenti, prova a fare il login con gamertag
        User? user = await _auth.signInWithGamertag(
          emailController.text.trim(),
          passwordController.text,
        );
        if (user != null && mounted) {
          showSnackBar('Login effettuato con successo!', Colors.green);
          // Il login è avvenuto, il main.dart gestirà automaticamente la navigazione
        }
      }
    } on FirebaseAuthException catch (e) {
      String message;
      switch (e.code) {
        case 'user-not-found':
          message = 'Utente non trovato';
          break;
        case 'wrong-password':
          message = 'Password errata';
          break;
        case 'invalid-email':
          message = 'Email non valida';
          break;
        case 'user-disabled':
          message = 'Account disabilitato';
          break;
        default:
          message = 'Errore: ${e.message}';
      }
      showSnackBar(message, Colors.red);
    } catch (e) {
      showSnackBar('Errore login: $e', Colors.red);
    } finally {}
    
  }

  void showSnackBar(String message, Color color) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: color,
        duration: const Duration(seconds: 2),
      ),
    );
  }
  

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const topbar.Topbar(title: 'GoodGames'),
      body: Column(
        children: [
          SizedBox(
            height: 0,
              child: Align(
                alignment: Alignment.centerLeft,
              ),
          ),
          Expanded(
            child: SingleChildScrollView(
              child: Column(
                children: [
                  const SizedBox(height: 25),

                // Card rossa
                Container(
                  margin: const EdgeInsets.symmetric(horizontal: 20),
                  width: 329,
                  height: 232,
                  decoration: BoxDecoration(
                    color: const Color(0xFFBD1212),
                    borderRadius: BorderRadius.circular(16),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.25),
                        blurRadius: 4,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: const Padding(
                    padding: EdgeInsets.only(left: 15, top: 15),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          'Benvenuto!',
                          style: TextStyle(
                            color: Color(0xFFFFFAF0),
                            fontSize: 42,
                            fontWeight: FontWeight.bold,
                          ),
                          textAlign: TextAlign.start,
                        ),
                        SizedBox(height: 1),
                        Text(
                          'For Gamers',
                          style: TextStyle(
                            color: Color(0xFFFFFAF0),
                            fontSize: 35,
                          ),
                          textAlign: TextAlign.start,
                        ),
                        SizedBox(height: 1),
                        Text(
                          'From Gamers',
                          style: TextStyle(
                            color: Color(0xFFFFFAF0),
                            fontSize: 35,
                          ),
                          textAlign: TextAlign.start,
                        ),
                        SizedBox(height: 6),
                        Text(
                          '                   you will have only GGs',
                          style: TextStyle(
                            color: Color(0xFFFFFAF0),
                            fontSize: 15,
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ],
                    ),
                  ),
                ),

                const SizedBox(height: 40),

                // Campo Email / Gamertag
                Container(
                  width: 291,
                  height: 53,
                  decoration: BoxDecoration(
                    border: Border.all(color: Colors.grey.shade400),
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: TextField(
                    controller: emailController,
                    decoration: const InputDecoration(
                      hintText: 'Gamertag o Email',
                      hintStyle: TextStyle(
                        fontSize: 11,
                        color: Colors.grey,
                      ),
                      border: InputBorder.none,
                      contentPadding: EdgeInsets.symmetric(horizontal: 12),
                    ),
                    style: const TextStyle(fontSize: 12),
                    keyboardType: TextInputType.emailAddress,
                  ),
                ),

                const SizedBox(height: 16),

                // Campo Password
                Container(
                  width: 291,
                  height: 53,
                  decoration: BoxDecoration(
                    border: Border.all(color: Colors.grey.shade400),
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: TextField(
                    controller: passwordController,
                    obscureText: obscurePassword,
                    decoration: InputDecoration(
                      hintText: 'Password',
                      hintStyle: const TextStyle(
                        fontSize: 11,
                        color: Colors.grey,
                      ),
                      border: InputBorder.none,
                      contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 16),
                      suffixIcon: IconButton(
                        icon: Icon(
                          obscurePassword ? Icons.visibility_off_outlined : Icons.visibility_outlined,
                          size: 20,
                          color: Colors.grey,
                        ),
                        onPressed: () {
                          setState(() {
                            obscurePassword = !obscurePassword;
                          });
                        },
                      ),
                    ),
                    style: const TextStyle(fontSize: 12),
                  ),
                ),

                const SizedBox(height: 30),

                // Bottone Login
                ElevatedButton(
                  onPressed:  handleLogin,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFFBD1212),
                    foregroundColor: Colors.white,
                    minimumSize: const Size(90, 48),
                  ),
                  child: const Text('Log In')
                ),

                const SizedBox(height: 15),

                // Testo "NON HAI UN ACCOUNT? CREALO ORA"
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Text(
                      'Non hai un account? ',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: Color(0xFF0B0101),
                        fontSize: 11,
                      ),
                    ),
                    GestureDetector(
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(builder: (context) {
                            return const CreaAccScreen();
                          }),
                        );
                      },
                      child: const Text(
                        'Crealo ora!',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: Color(0xFF0000ff),
                          fontSize: 11,
                          decoration: TextDecoration.underline,
                        ),
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 80),

                // Testo "ONLY GOODGAMES"
                Opacity(
                  opacity: 0.6,
                  child: const Text(
                    'Only GoodGames',
                    style: TextStyle(
                      color: Color(0xFF0B0101),
                    ),
                  ),
                ),

                const SizedBox(height: 50),
              ],
              ),
            ),
          ),
        ]
      ),
    );
  }
}