import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'dart:ui';
import 'package:pedo_metreapp/components/button.dart';
import 'package:pedo_metreapp/components/text_field.dart';

class Login2 extends StatefulWidget {
  final Function()? onTap;
  const Login2({super.key , required this.onTap});

  @override
  State<Login2> createState() => _Login2State();
}

class _Login2State extends State<Login2> {

  // This is the controller for the email text field
  final TextEditingController emailController = TextEditingController();
// This is the controller for the password text field
  final TextEditingController passwordController = TextEditingController();
void signIn() async {
  showDialog(context: context, builder: (context) => const Center(
    child: CircularProgressIndicator(),
  )
  );

    try{
      await FirebaseAuth.instance.signInWithEmailAndPassword(
      email: emailController.text, 
      password: passwordController.text);
      Navigator.pop(context); // Close the loading dialog
    }on FirebaseAuthException catch (e) {
      Navigator.pop(context); // Close the loading dialog
      displaymessage(e.code.toString());
    }
  }
  void displaymessage(String message){
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          backgroundColor: Colors.white,
          title: Row(
            children: [
              Icon(Icons.error_outline, color: Colors.red, size: 28),
              SizedBox(width: 8),
              Text(
                'Sign In Failed',
                style: TextStyle(
                  color: Colors.red[400],
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          content: Padding(
            padding: const EdgeInsets.only(top: 3.0, bottom: 8.0),
            child: Text(
              message,
              style: TextStyle(
                color: Colors.black87,
                fontSize: 16,
              ),
            ),
          ),
          actions: [
            TextButton(
              style: TextButton.styleFrom(
                foregroundColor: Colors.white,
                backgroundColor: Colors.red[400],
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              onPressed: () {
                Navigator.of(context).pop();
              },
              child: const Text('OK'),
            ),
          ],
        );
      },
    );
  }
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      body: Stack(
        children: [
          SizedBox(height: 30),
          // Background image
          Container(
            decoration: const BoxDecoration(
              image: DecorationImage(
                image: AssetImage("assets/images/bgAuth.png"), // Your background image
                fit: BoxFit.cover,
              ),
            ),
          ),
          // Blur effect and login container
          Align(
            alignment: Alignment.bottomCenter,
            child: Padding(
              padding: const EdgeInsets.only(bottom: 150),
              child: ClipRRect(
                  borderRadius: BorderRadius.circular(30),
                  child: BackdropFilter(
                    filter: ImageFilter.blur(sigmaX: 15, sigmaY: 15),
                    child: Container(
                      padding: EdgeInsets.all(24),
                      width: 350,
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.15),
                        borderRadius: BorderRadius.circular(30),
                        border: Border.all(
                          color: Colors.white.withOpacity(0.2),
                        ),
                      ),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          // Email field
                        const Text(
                          'Welcome back !',
                          style: TextStyle(color: Colors.white,fontSize: 24),
                        ),
                        const SizedBox(height: 20),
                    
                        MyTextField(controller: emailController , 
                        hintText: "Email" , 
                        obscureText: false
                        ),
                        
                        const SizedBox(height: 10),
                    
                        MyTextField(controller: passwordController , 
                        hintText:"Password",
                        obscureText: true
                        ),
                              
                        const SizedBox(height: 15
                        ),
                              
                        MyButton(text: "Sign In", onTap: signIn),
                        ],
                      ),
                    ),
                  ),
                ),
            ),
          ),
                                    
          const SizedBox(height: 25),
                
          Align(
            alignment: Alignment.bottomCenter,
            child: Padding(
              padding: const EdgeInsets.only(bottom: 110),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
              
                children: [
                  const Text(
                    'Not a member?',
                    style: TextStyle(color: Color.fromARGB(255, 191, 191, 191)),
                  ),
                  GestureDetector(
                    onTap: widget.onTap,
                    child: const Text(
                      ' Register now',
                      style: TextStyle(
                        
                        color: Color.fromARGB(255, 69, 157, 230),
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}