import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:google_sign_in/google_sign_in.dart';
import '../auth/google_signin.dart';
import '../models/chat_user.dart';
import 'package:image_picker/image_picker.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'dart:io';

class profile_screen extends StatefulWidget {
  final ChatUser user;
  const profile_screen({super.key, required this.user});

  @override
  State<profile_screen> createState() => _profile_screenState();
}

class _profile_screenState extends State<profile_screen> {
  TextEditingController name = TextEditingController();
  TextEditingController about = TextEditingController();
  bool isLoading = false;
  File? _image;
  final picker = ImagePicker();
  Future<void> pickImage() async {
    final picked = await picker.pickImage(source: ImageSource.gallery);

    if (picked != null) {
      setState(() {
        _image = File(picked.path);
      });

      uploadImage();
    }
  }
  Future<void> uploadImage() async {
    final uid = FirebaseAuth.instance.currentUser!.uid;

    final ref = FirebaseStorage.instance
        .ref()
        .child("profile_images")
        .child("$uid.jpg");

    await ref.putFile(_image!);

    final imageUrl = await ref.getDownloadURL();

    await FirebaseFirestore.instance.collection("users").doc(uid).update({
      "image": imageUrl,
    });

    setState(() {
      widget.user.image = imageUrl;
    });
  }

  @override
  void initState() {
    super.initState();
    name.text = widget.user.username;
    about.text = widget.user.about;
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        FocusScope.of(context).unfocus();
      },
      child: Scaffold(
        appBar: AppBar(
          title: Text(
            "Profile",
            style: GoogleFonts.poppins(
              color: Colors.white,
              fontSize: 20,
              fontWeight: FontWeight.w600,
              letterSpacing: 0.5,
            ),
          ),
          centerTitle: true,
          iconTheme: IconThemeData(color: Colors.white),
          elevation: 10,
          backgroundColor: Colors.transparent,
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
          actions: [
            PopupMenuButton<String>(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              onSelected: (v) {
                if (v == "logout") {
                  logout();
                }
                if (v == "delete_account") {
                  deleteAccount();
                }
              },
              itemBuilder: (context) => const [
                PopupMenuItem(
                  value: "logout",
                  child: Row(
                    children: [
                      Icon(Icons.logout, color: Colors.red),
                      SizedBox(width: 10),
                      Text("Logout"),
                    ],
                  ),
                ),

                PopupMenuItem(
                  child: Row(
                    children: [
                      Icon(Icons.delete, color: Colors.red),
                      SizedBox(width: 10),
                      Text("Delete Account"),
                    ],
                  ),
                  value: "delete_account",
                ),
              ],
            ),
          ],
        ),
        body: SingleChildScrollView(
          child: Center(
            child: Column(
              children: [
                SizedBox(height: 50),
                Stack(
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(100),
                      child: CircleAvatar(
                        radius: 80,
                        backgroundImage: NetworkImage(widget.user.image),
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 20),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.email, size: 18, color: Colors.black54),
                    const SizedBox(width: 8),
                    Text(
                      widget.user.email,
                      style: GoogleFonts.poppins(
                        fontSize: 14.5,
                        fontWeight: FontWeight.w500,
                        color: Colors.black87,
                        letterSpacing: 0.5,
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 10),

                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(
                      CupertinoIcons.phone_fill,
                      size: 18,
                      color: Colors.black54,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      widget.user.phone,
                      style: GoogleFonts.poppins(
                        fontSize: 14.5,
                        fontWeight: FontWeight.w500,
                        color: Colors.black87,
                        letterSpacing: 0.5,
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 30),
                SizedBox(
                  width: 250,
                  child: TextField(
                    controller: name,
                    decoration: InputDecoration(
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(15),
                      ),
                      prefixIcon: Icon(CupertinoIcons.person_alt_circle),
                      hintText: "Name",
                      labelText: "Name",
                      hintStyle: TextStyle(color: Colors.black54),
                    ),
                  ),
                ),
                SizedBox(height: 30),
                SizedBox(
                  width: 250,
                  child: TextField(
                    controller: about,
                    decoration: InputDecoration(
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(15),
                      ),
                      prefixIcon: Icon(CupertinoIcons.info),
                      hintText: "About",
                      labelText: "About",
                      hintStyle: TextStyle(color: Colors.black54),
                    ),
                  ),
                ),
                SizedBox(height: 30),
                const SizedBox(height: 12),
                SizedBox(height: 30),
                Container(
                  width: 300,
                  height: 50,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(12),
                    gradient: const LinearGradient(
                      colors: [Color(0xFFFF9F45), Color(0xFFFF5F8F)],
                    ),
                  ),
                  child: ElevatedButton(
                    onPressed: isLoading ? null : updateProfile,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.transparent,
                      shadowColor: Colors.transparent,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: isLoading
                        ? Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: const [
                              SizedBox(
                                width: 22,
                                height: 22,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2.5,
                                  color: Colors.white,
                                ),
                              ),
                              SizedBox(width: 12),
                              Text(
                                "Updating...",
                                style: TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w600,
                                  letterSpacing: 0.6,
                                ),
                              ),
                            ],
                          )
                        : const Text(
                            "Update Profile",
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                  ),
                ),

                SizedBox(height: 10),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Future<void> updateProfile() async {
    setState(() {
      isLoading = true;
    });
    try {
      final newUsername = name.text.trim();
      final newAbout = about.text.trim();

      if (newUsername.isEmpty || newAbout.isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            behavior: SnackBarBehavior.floating,
            backgroundColor: Colors.red,
            content: Text("Fill both fields"),
          ),
        );
        return;
      }

      final uid = FirebaseAuth.instance.currentUser!.uid;
      final usernameLower = newUsername.toLowerCase();

      // 🔒 duplicate check
      final check = await FirebaseFirestore.instance
          .collection("users")
          .where("username_lower", isEqualTo: usernameLower)
          .get();

      if (check.docs.isNotEmpty && check.docs.first.id != uid) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            behavior: SnackBarBehavior.floating,

            backgroundColor: Colors.red,
            content: Text("Username already taken"),
          ),
        );

        return;
      }

      // ✅ update own profile
      await FirebaseFirestore.instance.collection("users").doc(uid).update({
        "username": newUsername,
        "username_lower": usernameLower,
        "about": newAbout,
      });

      // ✅ update contacts
      final users = await FirebaseFirestore.instance.collection("users").get();
      for (var userDoc in users.docs) {
        final contactRef = FirebaseFirestore.instance
            .collection("users")
            .doc(userDoc.id)
            .collection("contacts")
            .doc(uid);

        if ((await contactRef.get()).exists) {
          await contactRef.update({"username": newUsername, "about": newAbout});
        }
      }

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          behavior: SnackBarBehavior.floating,

          backgroundColor: Colors.green,
          content: Text("Profile updated successfully"),
        ),
      );
    } catch (e) {
      print(e.toString());
    } finally {
      setState(() {
        isLoading = false;
      });
    }
  }

  void logout() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(22),
          ),
          titlePadding: EdgeInsets.zero,

          title: Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            decoration: const BoxDecoration(
              borderRadius: BorderRadius.only(
                topLeft: Radius.circular(22),
                topRight: Radius.circular(22),
              ),
              gradient: LinearGradient(
                colors: [Color(0xFFFF9F45), Color(0xFFFF5F8F)],
              ),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    "Log out",
                    style: GoogleFonts.poppins(
                      color: Colors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                      letterSpacing: 0.8,
                    ),
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.close, color: Colors.white),
                  onPressed: () => Navigator.pop(context),
                ),
              ],
            ),
          ),

          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.logout, color: Colors.orange, size: 30),

              const Text(
                "You’ll need to sign in again to continue chatting.",
                textAlign: TextAlign.center,
              ),
            ],
          ),

          actionsAlignment: MainAxisAlignment.center,

          actions: [
            SizedBox(
              width:
                  MediaQuery.of(context).size.width * 0.6,
              child: ElevatedButton(
                onPressed: () async {
                  await FirebaseAuth.instance.signOut();
                  await GoogleSignIn.instance.signOut();

                  Navigator.pushAndRemoveUntil(
                    context,
                    MaterialPageRoute(builder: (_) => google_signin()),
                    (route) => false,
                  );
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.red,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  padding: const EdgeInsets.symmetric(vertical: 14),
                ),
                child: const Text(
                  "Log out",
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  void deleteAccount() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) {
        bool isDeleting = false;

        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              titlePadding: EdgeInsets.zero,
              title: Container(
                padding: const EdgeInsets.all(16),
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    colors: [Color(0xFFFF9F45), Color(0xFFFF5F8F)],
                  ),
                  borderRadius: BorderRadius.only(
                    topLeft: Radius.circular(22),
                    topRight: Radius.circular(22),
                  ),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        "Delete Account",
                        style: GoogleFonts.poppins(
                          color: Colors.white,
                          fontSize: 18,
                          fontWeight: FontWeight.w600,
                          letterSpacing: 0.8,
                        ),
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.close, color: Colors.white),
                      onPressed: isDeleting
                          ? null
                          : () => Navigator.pop(context),
                    ),
                  ],
                ),
              ),
              content: const Text(
                "This will permanently delete your account and all data.",
              ),
              actions: [
                Container(
                  width: double.infinity,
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
                    onPressed: isDeleting
                        ? null
                        : () async {
                            setDialogState(() {
                              isDeleting = true; // 🔄 start loader
                            });

                            try {
                              final uid =
                                  FirebaseAuth.instance.currentUser!.uid;

                              final usersSnapshot = await FirebaseFirestore
                                  .instance
                                  .collection("users")
                                  .get();

                              for (var userDoc in usersSnapshot.docs) {
                                final contactRef = FirebaseFirestore.instance
                                    .collection("users")
                                    .doc(userDoc.id)
                                    .collection("contacts")
                                    .doc(uid);

                                if ((await contactRef.get()).exists) {
                                  await contactRef.delete();
                                }
                              }

                              await FirebaseFirestore.instance
                                  .collection("users")
                                  .doc(uid)
                                  .delete();

                              await FirebaseAuth.instance.currentUser!.delete();
                              await GoogleSignIn.instance.signOut();

                              Navigator.pushAndRemoveUntil(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => google_signin(),
                                ),
                                (route) => false,
                              );
                            } catch (e) {
                              setDialogState(() {
                                isDeleting = false;
                              });

                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  backgroundColor: Colors.red,
                                  content: Text(
                                    "Delete failed. Re-login required.",
                                  ),
                                ),
                              );
                            }
                          },
                    child: isDeleting
                        ? Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              const SizedBox(
                                width: 20,
                                height: 20,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2.5,
                                  color: Colors.white,
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Text(
                                  "${widget.user.username} is being deleted…",
                                  maxLines: 20,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(color: Colors.white),
                                ),
                              ),
                            ],
                          )
                        : const Text(
                            "Delete",
                            style: TextStyle(color: Colors.white),
                          ),
                  ),
                ),
              ],
            );
          },
        );
      },
    );
  }
}
