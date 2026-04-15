import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:goodgames/screens/login_screen.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => ProfileScreenState();
}

class ProfileScreenState extends State<ProfileScreen> {
  final FirebaseFirestore firestore = FirebaseFirestore.instance;
  final FirebaseAuth auth = FirebaseAuth.instance;
  
  late TextEditingController usernameController;
  late TextEditingController emailController;
  late TextEditingController passwordController;
  
  bool notificationsEnabled = false;
  
  String? userId;

  @override
  void initState() {
    super.initState();
    usernameController = TextEditingController();
    emailController = TextEditingController();
    passwordController = TextEditingController();
    
    userId = auth.currentUser?.uid;
    
    if (userId == null || userId!.isEmpty) {
      showToast('Utente non loggato!');
      return;
    }
    
    loadUserData();
  }

  @override
  void dispose() {
    usernameController.dispose();
    emailController.dispose();
    passwordController.dispose();
    super.dispose();
  }

  void loadUserData() async {
    try {
      DocumentSnapshot document = await firestore
          .collection('users')
          .doc(userId)
          .get();

      if (document.exists) {
        usernameController.text = document.get('gamertag') ?? '';
        emailController.text = document.get('email') ?? '';
      }
    } catch (e) {
      showToast('Errore nel caricamento: $e');
    }
  }

  void saveProfile() async {
    try {
      Map<String, dynamic> userMap = {
        'username': usernameController.text,
        'email': emailController.text,
      };

      await firestore
          .collection('users')
          .doc(userId)
          .set(userMap);

      showToast('Profilo salvato!');
    } catch (e) {
      showToast('Errore: $e');
    }
  }

  void showLogoutConfirmation() {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Logout'),
          content: const Text('Sei sicuro di voler uscire?'),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
              },
              child: const Text('Annulla'),
            ),
            TextButton(
              onPressed: () async {
                Navigator.of(context).pop();
                logout();
              },
              style: TextButton.styleFrom(
                foregroundColor: Colors.red,
              ),
              child: const Text('Sì, esci'),
            ),
          ],
        );
      },
    );
  }

  void logout() async {
    try {
      await auth.signOut();
      
      if (mounted) {
        Navigator.of(context).pushAndRemoveUntil(
          MaterialPageRoute(builder: (context) => const LoginScreen()),
          (route) => false,
        );
      }
    } catch (e) {
      showToast('Errore durante il logout: $e');
    }
  }

  void showToast(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }


  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Column(
        children: [

          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 0),
                  
                  // Titolo
                  const Text(
                    'Gestione Profilo',
                    style: TextStyle(
                      color: Colors.black,
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  
                  const SizedBox(height: 4),
                  
                  // Sottotitolo
                  const Text(
                    'Modifica username e password',
                    style: TextStyle(
                      color: Colors.grey,
                      fontSize: 14,
                    ),
                  ),
                  
                  const SizedBox(height: 10),
                  
                  // Campo Username
                  TextField(
                    controller: usernameController,
                    decoration: const InputDecoration(
                      hintText: 'Username',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  
                  const SizedBox(height: 16),
                  
                  // Campo Email
                  TextField(
                    controller: emailController,
                    keyboardType: TextInputType.emailAddress,
                    decoration: const InputDecoration(
                      hintText: 'Email',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  
                  const SizedBox(height: 16),
                  
                  // Campo Password
                  TextField(
                    controller: passwordController,
                    obscureText: true,
                    decoration: const InputDecoration(
                      hintText: 'Nuova Password',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  
                  const SizedBox(height: 24),
                  
                  // Pulsante Salva Modifiche
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: saveProfile,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFFBD1212),
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(4),
                        ),
                      ),
                      child: const Text(
                        'Salva Modifiche',
                        style: TextStyle(
                          fontSize: 14,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ),
                  
                  const SizedBox(height: 32),
                  
                  // Divisore
                  Divider(color: Colors.grey.shade300),
                  
                  const SizedBox(height: 16),
                  
                  // Titolo Notifiche e Privacy
                  const Text(
                    'Notifiche e Privacy',
                    style: TextStyle(
                      color: Colors.black,
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  
                  const SizedBox(height: 16),
                  
                  // Switch Notifiche
                  SwitchListTile(
                    value: notificationsEnabled,
                    onChanged: (bool value) {
                      setState(() {
                        notificationsEnabled = value;
                      });
                    },
                    title: const Text('Attiva notifiche push'),
                    contentPadding: EdgeInsets.zero,
                  ),
                  
                  const Text(
                    'PERMESSI APP',
                    style: TextStyle(
                      color: Colors.black,
                      fontSize: 16,
                    ),              
                  ),
                  const SizedBox(height: 25),
                  
                  const Text(
                    'TERMINI DI SERVIZIO',
                    style: TextStyle(
                      color: Colors.black,
                      fontSize: 16,
                    ),    
                  ),
                  const SizedBox(height: 25),

                  const Text(
                    'INFORMATIVA SULLA PRIVACY',
                    style: TextStyle(
                      color: Colors.black,
                      fontSize: 16,
                    ),    
                  ),
                  
                  const SizedBox(height: 25),
                  
                  // Pulsante Logout
                  SizedBox(
                    width: double.infinity,
                    child: OutlinedButton(
                      onPressed: showLogoutConfirmation,
                      style: OutlinedButton.styleFrom(
                        foregroundColor: Colors.red,
                        side: const BorderSide(color: Colors.red),
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(4),
                        ),
                      ),
                      child: const Text(
                        'Log out',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  ),
                  
                  const SizedBox(height: 20),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}