import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:pedo_metreapp/screens/auth/SignIn_or_SignUp.dart';
import 'package:pedo_metreapp/screens/main_navigation.dart';


class Authpage extends StatelessWidget {
  const Authpage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: StreamBuilder(stream: FirebaseAuth.instance.authStateChanges(),
      builder: (context, snapshot){
        if(snapshot.hasData){
          // If the user is logged in, show the home page

          return const MainNavigation(userName: '',);

        } else{
          // If the user is not logged in, show the login or register page
          
          return const LoginOrRegister();

        }
      }),
    );
  }
}