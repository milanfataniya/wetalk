import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:lottie/lottie.dart';
import 'package:wetalk/models/chat_user.dart';
import 'package:url_launcher/url_launcher.dart';
import 'dart:async';
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:wetalk/screens/profile_screen.dart';
import 'package:wetalk/widgets/modification.dart';
import '../firebase/firestore_service.dart';
import 'dart:ui';
import 'other_user_profile.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';

class ChatScreen extends StatefulWidget {
  final ChatUser user;
  const ChatScreen({super.key, required this.user});

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> with WidgetsBindingObserver {
  TextEditingController sendmsginput = TextEditingController();
  late String myId;
  late String otherId;
  bool showSendButton = false;
  bool _isTyping = false;
  Timer? _typingTimer;
  final FirestoreService firestoreService = FirestoreService();

  Future<void> _makePhoneCall(String phone) async {
    if (phone.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Phone number not available")),
      );
      return;
    }
    final Uri uri = Uri.parse("tel:$phone");
    try {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Cannot make a call on this device")),
      );
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);

    _typingTimer?.cancel();
    _updatetypingstatus(false);
    sendmsginput.dispose();
    super.dispose();
  }

  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    myId = FirebaseAuth.instance.currentUser!.uid;
    otherId = widget.user.id;
    print("MY ID: $myId");
    print("OTHER ID: $otherId");
    firestoreService.markMessagesAsSeen(myId: myId, otherId: otherId);
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.paused ||
        state == AppLifecycleState.inactive ||
        state == AppLifecycleState.detached) {
      _isTyping = false;
      _updatetypingstatus(false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leadingWidth: 30,
        titleSpacing: 0,
        title: _appbar(),
        elevation: 20,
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
        iconTheme: IconThemeData(color: Colors.white),
      ),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Color(0xFFF6F9FF),
              Color(0xFFEFF1FF),
              Color(0xFFFFF4F8),
            ],
          ),
        ),
        child: Column(
          children: [
            Expanded(
              child: StreamBuilder<QuerySnapshot>(
                stream: firestoreService.getMessages(
                  myId: myId,
                  otherId: otherId,
                ),
                builder: (context, snapshot) {
                  if (snapshot.hasData && snapshot.data!.docs.isNotEmpty) {
                    WidgetsBinding.instance.addPostFrameCallback((_) {
                      firestoreService.markMessagesAsSeen(
                        myId: myId,
                        otherId: otherId,
                      );
                    });
                  }
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return Center(
                      child: CircularProgressIndicator(color: Colors.orange),
                    );
                  }
                  if (!snapshot.hasData) {
                    return Center(child: Text("No Massges.."));
                  } else {
                    final doc = snapshot.data!.docs;
                    if (doc.isEmpty) {
                      return Center(
                        child: Container(
                          margin: const EdgeInsets.symmetric(horizontal: 40),
                          padding: const EdgeInsets.symmetric(
                            vertical: 28,
                            horizontal: 20,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(18),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withOpacity(0.08),
                                blurRadius: 12,
                              ),
                            ],
                          ),
                          child: SingleChildScrollView(
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const SizedBox(height: 12),
                                Lottie.asset(
                                  'assets/animation/hello.json', // ✅ SAME animation
                                  width: 120,
                                ),

                                const SizedBox(height: 12),

                                Text(
                                  "Start a Conversation",
                                  style: GoogleFonts.poppins(
                                    fontSize: 18,
                                    fontWeight: FontWeight.w600,
                                    color: Colors.black87,
                                  ),
                                ),

                                const SizedBox(height: 6),

                                Text.rich(
                                  TextSpan(
                                    text: "Send a message to ",
                                    style: GoogleFonts.poppins(
                                      fontSize: 14,
                                      color: Colors.black54,
                                    ),
                                    children: [
                                      TextSpan(
                                        text: widget.user.username,
                                        style: GoogleFonts.bricolageGrotesque(
                                          fontSize: 15,
                                          fontWeight: FontWeight.w600,
                                          letterSpacing: 0.3,
                                          color: Colors.black87,
                                        ),
                                      ),
                                    ],
                                  ),
                                  textAlign: TextAlign.center,
                                ),
                                const SizedBox(height: 18),

                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 22,
                                    vertical: 10,
                                  ),
                                  decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(25),
                                    gradient: const LinearGradient(
                                      colors: [
                                        Color(0xFFFF9F45),
                                        Color(0xFFFF5F8F),
                                      ],
                                    ),
                                  ),
                                  child: InkWell(
                                    onTap: () async {
                                      await firestoreService.sendMessage(
                                        myId: myId,
                                        otherId: otherId,
                                        message: " Hi",
                                      );
                                    },
                                    child: Text(
                                      " Say Hi",
                                      style: GoogleFonts.poppins(
                                        color: Colors.white,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      );
                    } else {
                      return ListView.builder(
                        reverse: true,
                        itemCount: doc.length,

                        itemBuilder: (context, index) {
                          final data =
                              doc[index].data() as Map<String, dynamic>;
                          final messageId = doc[index].id;
                          bool seen = data["seen"] ?? false;
                          Timestamp timeStamp = data["sent"];
                          DateTime dateTime = timeStamp.toDate();
                          int hour = dateTime.hour;
                          int minute = dateTime.minute;

                          String period = hour >= 12 ? "PM" : "AM";

                          if (hour == 0) {
                            hour = 12;
                          } else if (hour > 12) {
                            hour = hour - 12;
                          }
                          String time =
                              "$hour:${minute.toString().padLeft(2, '0')} $period";
                          if (data["fromId"] == myId) {
                            return Align(
                              alignment: Alignment.centerRight,
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.end,
                                children: [
                                  GestureDetector(
                                    onLongPress: () {
                                      HapticFeedback.heavyImpact();
                                      showModalBottomSheet(
                                        context: context,
                                        isScrollControlled: true,
                                        builder: (context) {
                                          return SafeArea(
                                            child: Container(
                                              width: double.infinity,
                                              padding:
                                                  const EdgeInsets.symmetric(
                                                    vertical: 16,
                                                  ),
                                              child: Wrap(
                                                children: [
                                                  modification(
                                                    myId: myId,
                                                    otherId: otherId,
                                                    messageId: messageId,
                                                    message: data["msg"],
                                                  ),
                                                ],
                                              ),
                                            ),
                                          );
                                        },
                                      );
                                    },
                                    child: Container(
                                      constraints: BoxConstraints(
                                        maxWidth:
                                            MediaQuery.of(context).size.width *
                                            0.6,
                                      ),
                                      margin: const EdgeInsets.symmetric(
                                        horizontal: 8,
                                        vertical: 4,
                                      ),
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 12,
                                        vertical: 8,
                                      ),
                                      decoration: BoxDecoration(
                                        color: Colors.green[400],
                                        borderRadius: const BorderRadius.only(
                                          topLeft: Radius.circular(16),
                                          topRight: Radius.circular(1),
                                          bottomLeft: Radius.circular(16),
                                          bottomRight: Radius.circular(16),
                                        ),
                                      ),
                                      child: Text(
                                        data["msg"],
                                        softWrap: true,
                                        style: const TextStyle(
                                          color: Colors.white,
                                          fontSize: 15,
                                        ),
                                      ),
                                    ),
                                  ),

                                  Padding(
                                    padding: const EdgeInsets.only(
                                      top: 5,
                                      right: 6,
                                    ),
                                    child: Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 6,
                                        vertical: 2,
                                      ),
                                      decoration: BoxDecoration(
                                        color: Colors.white.withOpacity(0.75),
                                        borderRadius: BorderRadius.circular(8),
                                      ),
                                      child: Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          Text(
                                            time,
                                            style: const TextStyle(
                                              fontSize: 10,
                                              color: Colors.black54,
                                              fontWeight: FontWeight.w500,
                                            ),
                                          ),

                                          const SizedBox(width: 4),
                                          seen
                                              ? CircleAvatar(
                                                  radius: 8,
                                                  backgroundImage: NetworkImage(
                                                    widget.user.image,
                                                  ),
                                                )
                                              : Icon(
                                                  Icons.done,
                                                  size: 16,
                                                  color: Colors.grey,
                                                ),
                                        ],
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            );
                          } else {
                            return Align(
                              alignment: Alignment.centerLeft,
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Container(
                                    constraints: BoxConstraints(
                                      maxWidth:
                                          MediaQuery.of(context).size.width *
                                          0.7, // 🔴 IMPORTANT
                                    ),
                                    margin: const EdgeInsets.symmetric(
                                      horizontal: 8,
                                      vertical: 4,
                                    ),
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 12,
                                      vertical: 8,
                                    ),
                                    decoration: BoxDecoration(
                                      color: Colors.white,
                                      borderRadius: const BorderRadius.only(
                                        topLeft: Radius.circular(1),
                                        topRight: Radius.circular(16),
                                        bottomLeft: Radius.circular(16),
                                        bottomRight: Radius.circular(16),
                                      ),
                                    ),
                                    child: Text(
                                      data["msg"],
                                      softWrap: true,
                                      style: const TextStyle(
                                        color: Colors.black,
                                        fontSize: 15,
                                      ),
                                    ),
                                  ),

                                  Padding(
                                    padding: const EdgeInsets.only(
                                      left: 8,
                                      top: 4,
                                    ),
                                    child: Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 6,
                                        vertical: 2,
                                      ),
                                      decoration: BoxDecoration(
                                        color: Colors.white.withOpacity(0.65),
                                        borderRadius: BorderRadius.circular(6),
                                      ),
                                      child: Text(
                                        time,
                                        style: const TextStyle(
                                          fontSize: 9.5,
                                          color: Colors.black45,
                                          fontWeight: FontWeight.w500,
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            );
                          }
                        },
                      );
                    }
                  }
                },
              ),
            ),
            _chatinput(),
          ],
        ),
      ),
    );
  }

  Widget _appbar() {
    return InkWell(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => other_profile(user: widget.user)),
        );
      },
      child: StreamBuilder(
        stream: FirebaseFirestore.instance
            .collection("users")
            .doc(widget.user.id)
            .snapshots(),
        builder: (context, snapshot) {
          if (!snapshot.hasData) {
            return const SizedBox();
          }

          final data = snapshot.data!.data() as Map<String, dynamic>;

          return Row(
            children: [
              const SizedBox(width: 10),

              CircleAvatar(
                radius: 18,
                backgroundImage: NetworkImage(data['image']),
              ),

              const SizedBox(width: 10),

              Expanded(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      data['username'],
                      overflow: TextOverflow.ellipsis,
                      style: GoogleFonts.montserrat(
                        fontSize: 17,
                        fontWeight: FontWeight.w600,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(height: 2),
                  ],
                ),
              ),
              IconButton(
                icon: const Icon(Icons.call_rounded, color: Colors.white),
                color: Colors.green,
                tooltip: "Call",
                onPressed: () {
                  _makePhoneCall(data['phone']);
                },
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _chatinput() {
    return StreamBuilder<DocumentSnapshot>(
      stream: FirebaseFirestore.instance
          .collection("users")
          .doc(widget.user.id)
          .snapshots(),
      builder: (context, snapshot) {
        bool otherUserTyping = false;
        if (snapshot.hasData && snapshot.data!.exists) {
          final data = snapshot.data!.data() as Map<String, dynamic>;
          otherUserTyping = data['isTyping'] ?? false;
        }
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (otherUserTyping)
                if (otherUserTyping)
                  Padding(
                    padding: const EdgeInsets.only(left: 12, bottom: 6),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        const SizedBox(height: 20),
                        CircleAvatar(
                          radius: 16,
                          backgroundImage: NetworkImage(widget.user.image),
                        ),
                        const SizedBox(width: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.lightGreen.withOpacity(0.12),
                            borderRadius: BorderRadiusGeometry.only(
                              topRight: Radius.circular(21),
                              bottomLeft: Radius.circular(21),
                            ),
                          ),
                          child: const Text(
                            "typing...",
                            style: TextStyle(
                              fontSize: 13,
                              color: Colors.green,
                              fontStyle: FontStyle.italic,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),

              // 🟢 CHAT INPUT FIELD
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
                decoration: BoxDecoration(
                  color: Colors.white,
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.08),
                      blurRadius: 8,
                      offset: const Offset(0, -2),
                    ),
                  ],
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 14),
                        decoration: BoxDecoration(
                          color: Colors.grey.shade100,
                          borderRadius: BorderRadius.circular(25),
                        ),
                        child: TextField(
                          controller: sendmsginput,
                          minLines: 1,
                          maxLines: 5,
                          decoration: const InputDecoration(
                            hintText: "Type a message",
                            border: InputBorder.none,
                          ),
                          onChanged: (value) {
                            // 🟥 Case 1: text empty → typing OFF immediately
                            if (value.trim().isEmpty) {
                              _typingTimer?.cancel();
                              if (_isTyping) {
                                _isTyping = false;
                                _updatetypingstatus(false);
                              }
                              return;
                            }
                            if (!_isTyping) {
                              _isTyping = true;
                              _updatetypingstatus(true);
                            }

                            _typingTimer?.cancel();
                            _typingTimer = Timer(
                              const Duration(seconds: 3),
                              () {
                                _isTyping = false;
                                _updatetypingstatus(false);
                              },
                            );
                          },
                        ),
                      ),
                    ),
                    const SizedBox(width: 6),
                    CircleAvatar(
                      radius: 22,
                      backgroundColor: Colors.green,
                      child: IconButton(
                        icon: const Icon(
                          Icons.send_rounded,
                          color: Colors.white,
                          size: 20,
                        ),
                        onPressed: () {
                          sendMessage();
                          sendmsginput.clear();
                        },
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  void sendMessage() async {
    if (sendmsginput.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          backgroundColor: Colors.red,
          behavior: SnackBarBehavior.floating,
          content: Text("Type a message"),
        ),
      );
    } else {
      await firestoreService.sendMessage(
        myId: myId,
        otherId: otherId,
        message: sendmsginput.text.trim(),
      );

      _updatetypingstatus(false);
      _isTyping = false;
      sendmsginput.clear();
    }
  }

  void _updatetypingstatus(bool typing) {
    firestoreService.updateTypingStatus(myId, typing);
  }
}
