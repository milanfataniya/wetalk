import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:wetalk/screens/profile_screen.dart';
import '../api/apis.dart';
import '../models/chat_user.dart';
import '../widgets/chat_user_card.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class home_screen extends StatefulWidget {
  const home_screen({super.key});

  @override
  State<home_screen> createState() => _home_screenState();
}

class _home_screenState extends State<home_screen> {
  final FirebaseFirestore firestore = FirebaseFirestore.instance;
  final String myId = FirebaseAuth.instance.currentUser!.uid;

  Offset catPosition = const Offset(20, 420);

  List<ChatUser> list = [];
  List<ChatUser> searchList = [];
  bool isSearching = false;
  TextEditingController searchController = TextEditingController();
  bool isloding=false;
  @override
  void initState() {
    super.initState();
    _loadUsers();

  }

  // ================= BUILD =================
  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;

    return Scaffold(
      backgroundColor: Colors.white,

      floatingActionButton: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12),
          gradient: const LinearGradient(
            colors: [
              Color(0xFFFF9F45), // softened orange
              Color(0xFFFF5F8F), // softened pink
            ],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: FloatingActionButton.extended(
          onPressed: _showusers,
          icon: const Icon(Icons.person_add_rounded),
          label: const Text("Add"),
          backgroundColor: Colors.transparent,
          foregroundColor: Colors.white,
          elevation: 0, // important
        ),
      ),


      body: Container(
        decoration: const BoxDecoration(
          borderRadius: BorderRadius.only(
            bottomLeft: Radius.circular(30),
            bottomRight: Radius.circular(30),
          ),
          gradient: const LinearGradient(
            colors: [
              Color(0xFFFFEFE8),
              Color(0xFFFFF4EE),
              Colors.white,
            ],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: Column(
          children: [
            customAppBar(),
            Expanded(
              child: list.isEmpty
                  ? _emptyView(size)
                  : ListView.builder(
                physics: const BouncingScrollPhysics(),
                itemCount: searchList.length,
                itemBuilder: (context, index) {
                  return ChatUserCard(user: searchList[index]);
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ================= EMPTY VIEW =================
  Widget _emptyView(Size size) {
    return Center(
      child: Container(
        width: size.width * 0.9,
        height: size.height * 0.3,
        child: Card(
          elevation: 5,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          child: SingleChildScrollView(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(
                  Icons.people_outline_rounded,
                  size: 48,
                  color: Colors.grey,
                ),
                const SizedBox(height: 10),
                Text(
                  "No users yet",
                  style: GoogleFonts.poppins(
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                    letterSpacing: 0.4,
                    color: Colors.blueGrey.shade800,
                  ),
                ),
                const SizedBox(height: 8),
                const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 20),
                  child: Text(
                    "Start chatting by adding friends.\n\n"
                        "Invite them using the mobile number they provided during account setup.",
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 14.5,
                      fontWeight: FontWeight.w500,
                      color: Colors.grey,
                      height: 1.6,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // ================= ADD USER DIALOG =================
  void _showusers() {

    TextEditingController phoneController = TextEditingController();

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) {
        return AlertDialog(
          titlePadding: EdgeInsets.zero,
          title: Container(
            padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.only(topRight:Radius.circular(22),topLeft: Radius.circular(22)),
          gradient:LinearGradient(
            colors: [
              Color(0xFFFF9F45), // softened orange
              Color(0xFFFF5F8F), // softened pink
            ]
          )
        ),
            child: Row(
              children: [
                Image.asset(
                  "assets/images/user.png",
                  width: 50,
                ),
                SizedBox(width: 15,),
                Expanded(
                  child: Text(
                    "Add Your Friend",
                    style: GoogleFonts.poppins(
                      color: Colors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                      letterSpacing: 0.8,
                    ),
                  ),
                ),
                IconButton(onPressed: (){
                  Navigator.pop(context);
                }, icon: Icon(Icons.close,color: Colors.white,)),
              ],
            ),
          ),

          content: SingleChildScrollView(
            child: Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(12),
              ),
              child: TextField(
                controller: phoneController,
                keyboardType: TextInputType.number,
                decoration: InputDecoration(
                  hintText: "",
                  labelText: "Enter Mobile No.",
                  prefixIcon: const Icon(Icons.call),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
            ),
          ),
          actionsPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
          actions: [
            Row(
              children: [

                // 🔹 Add button (gradient)
                Expanded(
                  child: Container(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(12),
                      gradient: const LinearGradient(
                        colors: [
                          Color(0xFFFF9F45),
                          Color(0xFFFF5F8F),
                        ],
                      ),
                    ),
                    child: ElevatedButton(
                      onPressed: () async {
                        Navigator.pop(context);
                        await _addUserByPhone(phoneController.text.trim());
                      },

                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.transparent,
                        shadowColor: Colors.transparent,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        padding: const EdgeInsets.symmetric(vertical: 14),
                      ),
                      child: Text(
                        "Add",
                        style: GoogleFonts.poppins(
                          fontWeight: FontWeight.w600,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ],

        );
      },
    );
  }

  // ================= ADD USER LOGIC =================
  Future<void> _addUserByPhone(String phone) async {
    if (phone.isEmpty) return;

    try {
      final query = await firestore
          .collection("users")
          .where("phone", isEqualTo: phone)
          .get();

      if (query.docs.isEmpty) {
        _showInfo(
          title: "User Not Found",
          message: "No user found with this number.",
          color: Colors.redAccent,
        );
        return;
      }

      final user = ChatUser.fromJson(query.docs.first.data());

      if (user.id == myId) {
        _showInfo(
          title: "Action Not Allowed",
          message: "You cannot add yourself.",
          color: Colors.orange,
        );
        return;
      }

      if (list.any((u) => u.id == user.id)) {
        _showInfo(
          title: "Already Added",
          message: "This user is already in your contacts.",
          color: Colors.blueAccent,
        );
        return;
      }

      await firestore
          .collection('users')
          .doc(myId)
          .collection('contacts')
          .doc(user.id)
          .set(user.toJson());
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Something went wrong"),
          backgroundColor: Colors.red,
        ),
      );
    }
  }


  // ================= LOAD USERS =================
  void _loadUsers() {
    firestore
        .collection('users')
        .doc(myId)
        .collection('contacts')
        .snapshots()
        .listen((snapshot) {
      setState(() {
        list = snapshot.docs
            .map((doc) => ChatUser.fromJson(doc.data()))
            .toList();
        searchList = list;
      });
    });
  }

  // ================= INFO DIALOG =================
  void _showInfo({
    required String title,
    required String message,
    required Color color,
  }) {
    showDialog(
      context: context,
      builder: (_) => Dialog(
        backgroundColor: Colors.transparent,
        child: Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(20),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.info, color: Colors.white, size: 40),
              const SizedBox(height: 10),
              Text(
                title,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                message,
                textAlign: TextAlign.center,
                style: const TextStyle(color: Colors.white),
              ),
              const SizedBox(height: 16),
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.white,
                  foregroundColor: color,
                ),
                onPressed: () => Navigator.pop(context),
                child: const Text("OK"),
              ),
            ],
          ),
        ),
      ),
    );
  }
  Widget customAppBar() {
    return SizedBox(
      height: isSearching ? 220 : 160,
      width: double.infinity,
      child: Container(
        decoration: const BoxDecoration(
          borderRadius: BorderRadius.only(
            bottomLeft: Radius.circular(30),
            bottomRight: Radius.circular(30),
          ),
          gradient: LinearGradient(
            colors: [
              Color(0xFFFF9F45), // softened orange
              Color(0xFFFF5F8F), // softened pink
            ],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.only(left: 30, right: 20, top: 60),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [

              // 🔹 TOP ROW
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        "WeTalk",
                        style: GoogleFonts.righteous(
                          fontSize: 30,
                          color: Colors.white,
                        ),
                      ),
                      const SizedBox(height: 5),
                      Text(
                        getGreeting(),
                        style: GoogleFonts.poppins(
                          fontSize: 14,
                          color: Colors.white70,
                        ),
                        overflow: TextOverflow.ellipsis, // 🔥 IMPORTANT

                      ),

                    ],
                  ),

                  Row(
                    children: [
                      IconButton(
                        icon: Icon(
                          isSearching ? Icons.close : Icons.search,
                          color: Colors.white,
                        ),
                        onPressed: () {
                          setState(() {
                            isSearching = !isSearching;
                            searchController.clear();
                            searchList = list;
                          });
                        },
                      ),
                      Material(
                        elevation: 10,
                        shape: const CircleBorder(),
                        child: InkWell(
                          customBorder: const CircleBorder(),
                          onTap: () async {
                            final uid =
                                FirebaseAuth.instance.currentUser!.uid;
                            final doc = await firestore
                                .collection("users")
                                .doc(uid)
                                .get();
                            if (!doc.exists) return;
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => profile_screen(
                                  user: ChatUser.fromJson(doc.data()!),
                                ),
                              ),
                            );
                          },
                          child: Image.asset(
                            "assets/images/man.png",
                            width:40,
                          ),

                        ),
                      ),
                    ],
                  ),
                ],
              ),

              // 🔍 SEARCH BAR
              if (isSearching)
                Padding(
                  padding: const EdgeInsets.only(top: 15),
                  child: TextField(
                    controller: searchController,
                    onChanged: (value) {
                      setState(() {
                        searchList = list
                            .where((u) =>
                            u.username
                                .toLowerCase()
                                .contains(value.toLowerCase()))
                            .toList();
                      });
                    },
                    decoration: InputDecoration(
                      hintText: "Search users...",
                      filled: true,
                      fillColor: Colors.white,
                      prefixIcon: const Icon(Icons.search),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(11),
                        borderSide: BorderSide.none,
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
  String getGreeting() {
    final hour = DateTime.now().hour;

    if (hour >= 5 && hour < 12) {
      return "Good Morning ";
    } else if (hour >= 12 && hour < 17) {
      return "Good Afternoon ";
    } else if (hour >= 17 && hour < 21) {
      return "Good Evening ";
    } else {
      return "Good Night";
    }
  }


}
