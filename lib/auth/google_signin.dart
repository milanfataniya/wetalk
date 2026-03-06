import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/cupertino.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:wetalk/api/apis.dart';
import 'internet_check.dart';
import 'package:lottie/lottie.dart';
import '../screens/home_screen.dart';

class google_signin extends StatefulWidget {
  const google_signin({super.key});
  @override
  State<google_signin> createState() => _google_signinState();
}

class _google_signinState extends State<google_signin> {
  FirebaseAuth auth = FirebaseAuth.instance;
  bool _isLoading = false;
  String? _usernameError;
  String? _phoneError;
  bool isSaving = false;

  final TextEditingController _usernameController = TextEditingController();
  final TextEditingController _phoneController = TextEditingController();

  @override
  void dispose() {
    _usernameController.dispose();
    _phoneController.dispose();
    super.dispose();
  }

  Future<bool> _showProfileDialog(User user) async {
    return await showDialog<bool>(
          context: context,
          barrierDismissible: false,
          builder: (context) {
            bool isSaving = false; // ✅ ADD THIS (ONLY ONCE)

            return StatefulBuilder(
              builder: (context, setDialogState) {
                return WillPopScope(
                  onWillPop: () async => false,
                  child: AlertDialog(
                    titlePadding: EdgeInsets.zero,
                    title: Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        borderRadius: const BorderRadius.only(
                          topLeft: Radius.circular(22),
                          topRight: Radius.circular(22),
                        ),
                        gradient: const LinearGradient(
                          colors: [
                            Color(0xFFFF9F45),
                            Color(0xFFFF5F8F),
                          ],
                        ),
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: Text(
                              "Complete your profile",
                              style: GoogleFonts.poppins(
                                color: Colors.white,
                                fontSize: 18,
                                fontWeight: FontWeight.w600,
                                letterSpacing: 0.8,
                              ),
                            ),
                          ),
                          IconButton(
                            onPressed: () {
                              _clearProfileFields();
                              Navigator.pop(context, false); // ❌ not completed
                            },
                            icon: const Icon(Icons.close, color: Colors.white),
                          ),
                        ],
                      ),
                    ),
                    content: SingleChildScrollView(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          TextField(
                            maxLength: 8,
                            controller: _usernameController,
                            decoration: InputDecoration(
                              labelText: "Username",
                              border: const OutlineInputBorder(),
                              prefixIcon: const Icon(Icons.person),
                              errorText: _usernameError,
                            ),
                          ),
                          const SizedBox(height: 12),
                          TextField(
                            controller: _phoneController,
                            keyboardType: TextInputType.phone,
                            maxLength: 10,
                            decoration: InputDecoration(
                              border: const OutlineInputBorder(),
                              labelText: "Mobile number",
                              prefixIcon: const Icon(Icons.phone),
                              errorText: _phoneError,
                            ),
                          ),
                        ],
                      ),
                    ),
                    actions: [
                      Container(
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(12),
                          gradient: const LinearGradient(
                            colors: [Color(0xFFFF9F45), Color(0xFFFF5F8F)],
                          ),
                        ),
                        child: ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.transparent,
                            shadowColor: Colors.transparent,
                          ),
                          onPressed: () async {
                            final username = _usernameController.text
                                .trim()
                                .toLowerCase();
                            final phone = _phoneController.text.trim();

                            setDialogState(() {
                              _usernameError = null;
                              _phoneError = null;
                            });

                            if (username.isEmpty) {
                              setDialogState(() {
                                _usernameError = "Username required";
                              });
                              return;
                            }

                            if (phone.isEmpty) {
                              setDialogState(() {
                                _phoneError = "Phone number required";
                              });
                              return;
                            }

                            if (!RegExp(
                              r'^[a-z0-9_]{4,}$',
                            ).hasMatch(username)) {
                              setDialogState(() {
                                _usernameError = "Min 4 chars (a-z, 0-9, _)";
                              });
                              return;
                            }

                            if (!RegExp(r'^[6-9]\d{9}$').hasMatch(phone)) {
                              setDialogState(() {
                                _phoneError =
                                    "Enter valid 10-digit Indian number";
                              });
                              return;
                            }

                            final usernameCheck = await FirebaseFirestore
                                .instance
                                .collection('users')
                                .where('username_lower', isEqualTo: username)
                                .get();

                            if (usernameCheck.docs.isNotEmpty) {
                              setDialogState(() {
                                _usernameError = "Username already taken";
                              });
                              return;
                            }

                            final phoneCheck = await FirebaseFirestore.instance
                                .collection('users')
                                .where('phone', isEqualTo: phone)
                                .get();

                            if (phoneCheck.docs.isNotEmpty) {
                              setDialogState(() {
                                _phoneError =
                                    "This mobile number already exists";
                              });
                              return;
                            }
                            setDialogState(() {
                              isSaving = true;
                            });

                            await FirebaseFirestore.instance
                                .collection('users')
                                .doc(user.uid)
                                .set({
                                  "id": user.uid,
                                  "username": _usernameController.text.trim(),
                                  "username_lower": username,
                                  "phone": phone,
                                  "name": user.displayName,
                                  "email": user.email,
                                  "image": user.photoURL,
                                  "about": "Hey I'm using WeTalk",
                                  "is_online": true,
                                  "created_at": DateTime.now()
                                      .millisecondsSinceEpoch
                                      .toString(),
                                });

                            Navigator.pop(context, true); // ✅ completed
                          },
                          child: isSaving
                              ? const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(
                              strokeWidth: 2.5,
                              valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                            ),
                          )
                              : const Text(
                            "Continue",
                            style: TextStyle(color: Colors.white),
                          ),

                        ),
                      ),
                    ],
                  ),
                );
              },
            );
          },
        ) ??
        false;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        elevation: 8,
        backgroundColor: Colors.white,
        centerTitle: false,
        flexibleSpace: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [
                Color(0xFFFF9F45), // softened orange
                Color(0xFFFF5F8F), // softened pink
              ],
            ),
          ),
        ),
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              "WeTalk",
              style: GoogleFonts.righteous(
                fontSize: 22,
                fontWeight: FontWeight.w500,
                color: Colors.white,
              ),
            ),
            Text(
              "Sign in to connect with friends",
              style: GoogleFonts.poppins(
                fontSize: 12,
                fontWeight: FontWeight.w400,
                color: Colors.white,
              ),
            ),
          ],
        ),
      ),
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFFFFEFE8), Color(0xFFFFF4EE), Colors.white],
          ),
        ),
        child: Center(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: _isLoading
                ? SizedBox(
                    width: 160,
                    height: 160,
                    child: Container(
                      width: 180,
                      height: 180,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: const LinearGradient(
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                          colors: [
                            Color(0xFFFF9F45), // same as AppBar
                            Color(0xFFFF5F8F),
                          ],
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.15),
                            blurRadius: 20,
                            offset: const Offset(0, 10),
                          ),
                        ],
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: const [
                          SizedBox(
                            width: 42,
                            height: 42,
                            child: CircularProgressIndicator(
                              strokeWidth: 3,
                              valueColor: AlwaysStoppedAnimation<Color>(
                                Colors.white,
                              ),
                            ),
                          ),
                          SizedBox(height: 16),
                          Text(
                            "Connecting you…",
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 13.5,
                              fontWeight: FontWeight.w600,
                              color: Colors.white,
                              letterSpacing: 0.4,
                            ),
                          ),
                        ],
                      ),
                    ),
                  )
                : SingleChildScrollView(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        // 🔹 Main message
                        Lottie.asset('assets/animation/Chat.json', width: 150),

                        Text(
                          "Welcome to WeTalk",
                          style: GoogleFonts.poppins(
                            fontSize: 26,
                            fontWeight: FontWeight.w600,
                            color: Colors.black87,
                          ),
                        ),

                        const SizedBox(height: 8),

                        Text(
                          "Chat instantly with people you trust",
                          textAlign: TextAlign.center,
                          style: GoogleFonts.poppins(
                            fontSize: 14,
                            color: Colors.black54,
                          ),
                        ),

                        const SizedBox(height: 30),

                        // 🔹 Google Sign In Button
                        SizedBox(
                          width: double.infinity,
                          child: ElevatedButton.icon(
                            onPressed: _signInWithGoogle,
                            icon: const Icon(
                              Icons.g_mobiledata_rounded,
                              size: 28,
                            ),
                            label: const Text("Continue with Google"),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.black,
                              foregroundColor: Colors.white,
                              padding: const EdgeInsets.symmetric(vertical: 14),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(30),
                              ),
                              elevation: 6,
                            ),
                          ),
                        ),

                        const SizedBox(height: 20),

                        // 🔹 Small disclaimer (professional)
                        Text(
                          "By continuing, you agree to use WeTalk responsibly.",
                          textAlign: TextAlign.center,
                          style: GoogleFonts.poppins(
                            fontSize: 11,
                            color: Colors.grey,
                          ),
                        ),
                        const SizedBox(height: 20),

                        RichText(
                          textAlign: TextAlign.center,
                          text: TextSpan(
                            style: GoogleFonts.inter(
                              fontSize: 13.5,
                              fontWeight: FontWeight.w500,
                              letterSpacing: 0.3,
                            ),
                            children: [
                              TextSpan(
                                text: "Chat simply. ",
                                style: TextStyle(
                                  color: Colors.blueGrey.shade700,
                                ),
                              ),
                              TextSpan(
                                text: "Connect instantly. ",
                                style: TextStyle(
                                  color: Colors.deepPurple.shade400,
                                ),
                              ),
                              TextSpan(
                                text: "Stay in touch.",
                                style: TextStyle(color: Colors.green.shade600),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 20),
                      ],
                    ),
                  ),
          ),
        ),
      ),
    );
  }

  void _signInWithGoogle() async {
    bool internet = await hasInternet();

    // ❌ INTERNET OFF → SHOW SAME ANIMATION DIALOG
    if (!internet) {
      if (!mounted) return;

      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (_) => AlertDialog(
          titlePadding: EdgeInsets.zero,
          contentPadding: const EdgeInsets.fromLTRB(24, 20, 24, 0),
          actionsPadding: const EdgeInsets.only(bottom: 12, right: 12),

          title: Container(
            padding: const EdgeInsets.all(16),
            decoration: const BoxDecoration(
              borderRadius: BorderRadius.only(
                topLeft: Radius.circular(22),
                topRight: Radius.circular(22),
              ),
              gradient: LinearGradient(colors: [Colors.orange, Colors.pink]),
            ),
            child: const Center(
              child: Text(
                "No Internet Connection",
                style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                ),
              ),
            ),
          ),

          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const SizedBox(height: 12),
              Lottie.asset(
                'assets/animation/no_internet.json', // ✅ SAME animation
                width: 120,
              ),
              const SizedBox(height: 16),
              const Text(
                "Please check your internet connection and try again.",
                textAlign: TextAlign.center,
              ),
            ],
          ),

          actions: [
            Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.only(
                  topLeft: Radius.circular(22),
                  bottomRight: Radius.circular(22),
                  topRight: Radius.circular(2),
                  bottomLeft: Radius.circular(2),
                ),
                gradient: const LinearGradient(
                  colors: [Colors.orange, Colors.pink],
                ),
              ),
              child: TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text("OK", style: TextStyle(color: Colors.white)),
              ),
            ),
          ],
        ),
      );

      return; // ⛔ STOP SIGN-IN
    }

    // =====================
    // GOOGLE SIGN-IN FLOW
    // =====================
    setState(() => _isLoading = true);

    try {
      GoogleSignIn signIn = GoogleSignIn.instance;
      await signIn.initialize(
        serverClientId:
            "327529514272-kdi6omsf3bb20ero3c6stgh9hv1shvtd.apps.googleusercontent.com",
      );

      GoogleSignInAccount account = await signIn.authenticate();
      GoogleSignInAuthentication googleAuth = account.authentication;

      final credential = GoogleAuthProvider.credential(
        idToken: googleAuth.idToken,
      );

      UserCredential userCred = await auth.signInWithCredential(credential);
      User user = userCred.user!;
      String? token = await FirebaseMessaging.instance.getToken();

      print("FCM TOKEN: $token");

      await FirebaseFirestore.instance
          .collection('users')
          .doc(user.uid)
          .set({
        "fcmToken": token,
      }, SetOptions(merge: true));

      final userDoc = await FirebaseFirestore.instance
          .collection('users')
          .doc(user.uid)
          .get();

      if (userDoc.exists &&
          userDoc.data()?['username'] != null &&
          userDoc.data()?['phone'] != null &&
          userDoc.data()!['username'].toString().isNotEmpty &&
          userDoc.data()!['phone'].toString().isNotEmpty) {
        // ✅ PROFILE ALREADY COMPLETE
        Navigator.pushAndRemoveUntil(
          context,
          MaterialPageRoute(builder: (_) => const home_screen()),
          (route) => false,
        );
      } else {
        // 🔴 FIRST TIME → SHOW PROFILE
        final completed = await _showProfileDialog(user);

        if (completed == true) {
          Navigator.pushAndRemoveUntil(
            context,
            MaterialPageRoute(builder: (_) => const home_screen()),
            (route) => false,
          );
        } else {
          // ❌ NOT COMPLETED → STAY HERE
          await FirebaseAuth.instance.signOut();
        }
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  void _clearProfileFields() {
    _usernameController.clear();
    _phoneController.clear();
    _usernameError = null;
    _phoneError = null;
  }
}
