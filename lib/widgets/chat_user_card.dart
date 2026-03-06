import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:wetalk/models/chat_user.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../screens/ChatScreen.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class ChatUserCard extends StatefulWidget {
  final ChatUser user;
  const ChatUserCard({super.key, required this.user});

  @override
  State<ChatUserCard> createState() => _ChatUserCardState();
}

class _ChatUserCardState extends State<ChatUserCard> {
  String _getChatId(String id1, String id2) {
    return id1.hashCode <= id2.hashCode
        ? '${id1}_$id2'
        : '${id2}_$id1';
  }

   String formatLastMessageTime(DateTime messageTime) {
    final now = DateTime.now();
    final difference = now.difference(messageTime);

    if (difference.inDays >= 1) {
      return "${messageTime.day.toString().padLeft(2, '0')}-"
          "${messageTime.month.toString().padLeft(2, '0')}-"
          "${messageTime.year}";
    } else {
      final hour = messageTime.hour % 12 == 0 ? 12 : messageTime.hour % 12;
      final minute = messageTime.minute.toString().padLeft(2, '0');
      final period = messageTime.hour >= 12 ? "PM" : "AM";
      return "$hour:$minute $period";
    }
  }

  @override
  Widget build(BuildContext context) {
    final myId = FirebaseAuth.instance.currentUser!.uid;
    final otherId = widget.user.id;
    final chatId = _getChatId(myId, otherId);

    return Padding(
      padding: const EdgeInsets.all(2),
      child: Dismissible(
        key: ValueKey(widget.user.id),
        direction: DismissDirection.endToStart,
        confirmDismiss: (direction) async {
          _deletedilog();
          return false;
        },
        background: Container(
          alignment: Alignment.centerRight,
          padding: const EdgeInsets.only(right: 20),
          decoration: BoxDecoration(
            color: Colors.red.shade400,
            borderRadius: BorderRadius.circular(10),
          ),
          child: const Icon(
            Icons.delete,
            color: Colors.white,
            size: 28,
          ),
        ),

        child: Card(
          color: Colors.white,
          elevation: 1,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
          child: InkWell(
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => ChatScreen(user: widget.user),
                ),
              );
            },
            child: StreamBuilder<QuerySnapshot>(
              stream: FirebaseFirestore.instance
                  .collection("chats")
                  .doc(chatId)
                  .collection("messages")
                  .orderBy("sent", descending: true)
                  .limit(1)
                  .snapshots(),
              builder: (context, snapshot) {

                String lastMsg = widget.user.about;
                DateTime? lastMessageTime;
                bool hasUnread = false;

                if (snapshot.hasData && snapshot.data!.docs.isNotEmpty) {
                  final data =
                  snapshot.data!.docs.first.data() as Map<String, dynamic>;

                  lastMsg = data['msg'];

                  // ✅ unread logic
                  if (data['fromId'] != myId && data['read'] == '') {
                    hasUnread = true;
                  }

                  final Timestamp ts = data['sent'];
                  lastMessageTime = ts.toDate();
                }

                return ListTile(
                  leading: CircleAvatar(
                    backgroundImage: NetworkImage(widget.user.image),
                  ),
                  title: Text(widget.user.username,style: TextStyle(fontWeight: FontWeight.bold),),
                  subtitle: Text(
                    lastMsg,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (lastMessageTime != null)
                        Text(
                          formatLastMessageTime(lastMessageTime),
                          style: TextStyle(
                            fontSize: 12,
                            color: hasUnread ? Colors.blue : Colors.grey,
                            fontWeight:
                            hasUnread ? FontWeight.bold : FontWeight.normal,
                          ),
                        ),

                      const SizedBox(width: 8),

                      IconButton(
                        icon: const Icon(Icons.arrow_back_ios_new, color: Colors.grey),
                        onPressed: () {

                        },
                      ),
                    ],
                  ),

                );
              },
            ),
          ),
        ),
      ),
    );
  }

  void _deletedilog() {
      showDialog(context: context, builder: (dialogContext){
        return Container(

          child: AlertDialog(
            titlePadding: EdgeInsets.zero,
            title: Container(
                padding: const EdgeInsets.all(16),

                decoration: BoxDecoration(
                borderRadius: BorderRadiusGeometry.only(topRight: Radius.circular(22),topLeft: Radius.circular(22)),
                    gradient: LinearGradient(
                        colors: [
                          Color(0xFFFF9F45), // softened orange
                          Color(0xFFFF5F8F), // softened pink
                        ]
                    )
                ),
                child: Row(
                  children: [

                    Expanded(
                      child: Text("Delete Chat",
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
                    }, icon: Icon(Icons.close,color: Colors.white,))
                  ],
                )),
            content: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Icon(
                    Icons.warning_amber_rounded,
                    color: Colors.orange,
                    size: 50,
                  ),
                  const SizedBox(height: 12), // width નહીં, height
                  Text.rich(
                    TextSpan(
                      text: "Are you sure you want to delete ",
                      style: const TextStyle(color: Colors.black),
                      children: [
                        TextSpan(
                          text: widget.user.username,
                          style: const TextStyle(
                            color: Colors.red,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const TextSpan(
                          text: " ?",
                          style: TextStyle(color: Colors.black),
                        ),
                      ],
                    ),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),

            actions: [
              Row(
                children: [
                SizedBox(width: 120,),
                  Container(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: Colors.red),
                      gradient: LinearGradient(
                        colors: [
                          Color(0xFFFF9F45), // softened orange
                          Color(0xFFFF5F8F), // softened pink
                        ]
                      )
                    ),
                    child: ElevatedButton(onPressed: (){
                      deletechat(dialogContext);
                    }, child:Text("Delete ",style: TextStyle(color: Colors.white),),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.transparent,
                      shadowColor: Colors.transparent
                    ),
                    ),

                  )
                ],
              )
            ],

          ),
        );
      });
  }

  void deletechat(dialogContext) async{
    final myId = FirebaseAuth.instance.currentUser!.uid;
    final otherId = widget.user.id;
    try{
      await FirebaseFirestore.instance
          .collection('users')
          .doc(myId)
          .collection('contacts')
          .doc(otherId)
          .delete();
      Navigator.pop(dialogContext);

    }
    catch(e){
      print(e);
      Navigator.pop(dialogContext);
      ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(widget.user.username+" Deleted",style: TextStyle(color: Colors.white),))
      );
    }
  }
}
