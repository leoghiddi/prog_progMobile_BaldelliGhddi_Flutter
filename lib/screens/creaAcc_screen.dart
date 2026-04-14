import 'package:flutter/material.dart';
import 'package:email_validator/email_validator.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:goodgames/services/auth_service.dart';
import 'package:goodgames/ui_compoents/top_bar.dart' as topbar;

class CreaAccScreen extends StatefulWidget {
  const CreaAccScreen({super.key});
  
  @override
  State<CreaAccScreen> createState() => _CreaAccScreen();
}

class _CreaAccScreen extends State<CreaAccScreen> {
  final AuthService auth = AuthService();
  final FirebaseFirestore firestore = FirebaseFirestore.instance;
  
  // Controllers per gestire i valori dei campi di testo
  final TextEditingController emailController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();
  final TextEditingController gamertagController = TextEditingController();
  
  // Variabile per gestire la visibilità della password
  bool obscurePassword = true;
  
  // Variabili per gli errori
  String? emailError;
  String? passwordError;
  String? gamertagError;

  @override
  void dispose() {
    // Pulizia dei controller
    emailController.dispose();
    passwordController.dispose();
    gamertagController.dispose();
    super.dispose();
  }

  // Metodo per validare l'email (equivalente al codice Kotlin)
  bool isValidEmail(String email) {
    return EmailValidator.validate(email);
  }

  // Metodo per verificare se il gamertag è già in uso
  Future<bool> isGamertagInUse(String gamertag) async {
    if (gamertag.isEmpty) return false;
    
    try {
      QuerySnapshot query = await firestore
          .collection('users')
          .where('gamertag', isEqualTo: gamertag)
          .limit(1)
          .get();
      
      return query.docs.isNotEmpty;
    } catch (e) {
      print('Errore nella verifica del gamertag: $e');
      return false;
    }
  }

  // Metodo per verificare se l'email è già in uso
  Future<bool> isEmailInUse(String email) async {
    if (email.isEmpty) return false;
    try {
      // Prima verifica in Firestore
      QuerySnapshot query = await firestore
          .collection('users')
          .where('email', isEqualTo: email)
          .limit(1)
          .get();
      
      if (query.docs.isNotEmpty) {
        return true;
      }
      
      return false;
    } catch (e) {
      print('Errore nella verifica dell email: $e');
      return false;
    }
  }

  // Metodo per la registrazione
  Future<void> handleRegister() async {
    // Resetta gli errori
    setState(() {
      emailError = null;
      passwordError = null;
      gamertagError = null;
    });

    final String email = emailController.text.trim();
    final String password = passwordController.text;
    final String gamertag = gamertagController.text.trim();

    // Validazione gamertag
    if (gamertag.isEmpty) {
      setState(() {
        gamertagError = 'Inserisci un gamertag';
      });
      return;
    }

    // Validazione email
    if (!isValidEmail(email)) {
      setState(() {
        emailError = 'Inserisci un indirizzo email valido';
      });
      return;
    }
    
    // Validazione password
    if (password.isEmpty) {
      setState(() {
        passwordError = 'Inserisci la password';
      });
      return;
    }
    
    if (password.length < 6) {
      setState(() {
        passwordError = 'La password deve avere almeno 6 caratteri';
      });
      return;
    }

    // Verifica se il gamertag è già in uso
    bool gamertagExists = await isGamertagInUse(gamertag);
    
    if (gamertagExists) {
      setState(() {
        gamertagError = 'Questo gamertag è già in uso. Scegline un altro';
      });
      return;
    }

    // Verifica se l'email è già in uso
    bool emailExists = await isEmailInUse(email);
    
    if (emailExists) {
      setState(() {
        emailError = 'Questa email è già registrata';
      });
      return;
    }

    try {
      //Registra l'utente con Firebase Auth
      User? user = await auth.registerNewUser(email, password, gamertag);
      
      if (user != null) {
        
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Registrazione completata con successo!'),
              backgroundColor: Colors.green,
              duration: Duration(seconds: 2),
            ),
          );
          
          // Torna alla schermata di login dopo 1 secondo
          Future.delayed(const Duration(seconds: 1), () {
            if (mounted) {
              Navigator.pop(context);
            }
          });
        }
      }
    } on FirebaseAuthException catch (e) {
      String message;
      switch (e.code) {
        case 'email-already-in-use':
          message = 'Questa email è già registrata';
          setState(() {
            emailError = message;
          });
          break;
        case 'invalid-email':
          message = 'Email non valida';
          setState(() {
            emailError = message;
          });
          break;
        case 'weak-password':
          message = 'Password troppo debole';
          setState(() {
            passwordError = message;
          });
          break;
        default:
          message = 'Errore: ${e.message}';
      }
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(message),
          backgroundColor: Colors.red,
          duration: const Duration(seconds: 2),
        ),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Errore durante la registrazione: $e'),
          backgroundColor: Colors.red,
          duration: const Duration(seconds: 2),
        ),
      );
      print('Errore registrazione: $e');
    }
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

          // Contenuto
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
                            'Crea il tuo account inserendo il tuo gamertag!',
                            style: TextStyle(
                              color: Color(0xFFFFFAF0),
                              fontSize: 27,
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

                  // Campo Gamertag con validazione
                  Container(
                    width: 291,
                    height: 53,
                    decoration: BoxDecoration(
                      border: Border.all(
                        color: gamertagError != null ? Colors.red : Colors.grey.shade400,
                      ),
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: TextField(
                      controller: gamertagController,
                      decoration: InputDecoration(
                        hintText: 'Gamertag',
                        hintStyle: const TextStyle(
                          fontSize: 11,
                          color: Colors.grey,
                        ),
                        border: InputBorder.none,
                        contentPadding: const EdgeInsets.symmetric(horizontal: 12),
                        errorText: gamertagError,
                        errorStyle: const TextStyle(fontSize: 10),
                      ),
                      style: const TextStyle(fontSize: 12),
                      onChanged: (_) {
                        if (gamertagError != null) {
                          setState(() {
                            gamertagError = null;
                          });
                        }
                      },
                    ),
                  ),

                  const SizedBox(height: 16),

                  // Campo Email con validazione
                  Container(
                    width: 291,
                    height: 53,
                    decoration: BoxDecoration(
                      border: Border.all(
                        color: emailError != null ? Colors.red : Colors.grey.shade400,
                      ),
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: TextField(
                      controller: emailController,
                      decoration: InputDecoration(
                        hintText: 'Inserisci Email',
                        hintStyle: const TextStyle(
                          fontSize: 11,
                          color: Colors.grey,
                        ),
                        border: InputBorder.none,
                        contentPadding: const EdgeInsets.symmetric(horizontal: 12),
                        errorText: emailError,
                        errorStyle: const TextStyle(fontSize: 10),
                      ),
                      style: const TextStyle(fontSize: 12),
                      keyboardType: TextInputType.emailAddress,
                      onChanged: (_) {
                        if (emailError != null) {
                          setState(() {
                            emailError = null;
                          });
                        }
                      },
                    ),
                  ),
                  
                  const SizedBox(height: 16),

                  // Campo Password con validazione
                  Container(
                    width: 291,
                    height: 53,
                    decoration: BoxDecoration(
                      border: Border.all(
                        color: passwordError != null ? Colors.red : Colors.grey.shade400,
                      ),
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
                        errorText: passwordError,
                        errorStyle: const TextStyle(fontSize: 10),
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
                      onChanged: (_) {
                        if (passwordError != null) {
                          setState(() {
                            passwordError = null;
                          });
                        }
                      },
                    ),
                  ),

                  const SizedBox(height: 40),

                  // Bottone Sign In
                  ElevatedButton(
                    onPressed: handleRegister,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFFBD1212),
                      foregroundColor: Colors.white,
                      minimumSize: const Size(90, 48),
                    ),
                    child: const Text('Sign In'),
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
        ],
      ),
    );
  }
}