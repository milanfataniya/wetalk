import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../auth/google_signin.dart';
import 'home_screen.dart';

class splash_screen extends StatefulWidget {
  const splash_screen({super.key});

  @override
  State<splash_screen> createState() => _splash_screenState();
}

class _splash_screenState extends State<splash_screen> {


  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    _checkuser();


  }


  FirebaseAuth auth=FirebaseAuth.instance;
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body:Center(
        child: Image.asset(
          "assets/images/spash.png",
          width: 180,
        ),
      ),
    );
  }

  void _checkuser()async {
      await Future.delayed(Duration(seconds: 0));
   final user=auth.currentUser;
   if(user!=null){
    Navigator.pushAndRemoveUntil(context, MaterialPageRoute(builder: (context)=>home_screen()), (value)=>false);

   }
   else{
     Navigator.pushAndRemoveUntil(context, MaterialPageRoute(builder: (context)=>google_signin()), (value)=>false);
   }
  }
}
