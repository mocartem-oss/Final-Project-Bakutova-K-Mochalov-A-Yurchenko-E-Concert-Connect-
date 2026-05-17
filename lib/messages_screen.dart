import 'package:flutter/material.dart';

class MessagesScreen extends StatefulWidget {
  @override
  _MessagesScreenState createState() => _MessagesScreenState();
}

class _MessagesScreenState extends State<MessagesScreen> {
  String searchQuery = "";
  final searchController = TextEditingController();

  int selectedBottom = 1;

  List<Map<String, String>> messages = [
    {
      "name": "Аня",
      "message": "Ждём тебя завтра",
      "time": "10:11"
    },
    {
      "name": "Snoop Dogg",
      "message": "Тунец зачёт с острым соусом",
      "time": "11:30"
    },
  ];

  List<Map<String, String>> get filteredMessages {
    return messages
        .where((msg) => msg["name"]!
            .toLowerCase()
            .contains(searchQuery.toLowerCase()))
        .toList();
  }

  Widget buildMessage(Map<String, String> msg) {
    return GestureDetector(
      onTap: () {
        Navigator.pushNamed(
          context,
          '/chat',
          arguments: msg,
        );
      },
      child: Container(
        padding: EdgeInsets.symmetric(vertical: 10, horizontal: 15),
        child: Row(
          children: [
            CircleAvatar(
              radius: 25,
              child: Icon(Icons.person),
            ),

            SizedBox(width: 10),

            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    msg["name"]!,
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
                  SizedBox(height: 3),
                  Text(
                    msg["message"]!,
                    style: TextStyle(
                      color: Colors.grey[600],
                    ),
                  ),
                ],
              ),
            ),

            Text(
              msg["time"]!,
              style: TextStyle(color: Colors.grey),
            ),
          ],
        ),
      ),
    );
  }

  // НИЖНЕЕ МЕНЮ
  Widget buildBottomIcon(IconData icon, int index) {
    return IconButton(
      icon: Icon(
        icon,
        color: selectedBottom == index ? Colors.black : Colors.grey,
      ),
      onPressed: () {
        setState(() {
          selectedBottom = index;
        });

        if (index == 0) {
          Navigator.pushNamed(context, '/home');
        }

        if (index == 1) {
          Navigator.pushNamed(context, '/messages');
        }

        if (index == 2) {
          Navigator.pushNamed(context, '/profile');
        }
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        title: Text("Сообщения"),
        centerTitle: true,
      ),

      body: Column(
        children: [
          // ПОИСК
          Padding(
            padding: EdgeInsets.all(12),
            child: TextField(
              controller: searchController,
              decoration: InputDecoration(
                hintText: "Поиск по имени",
                prefixIcon: Icon(Icons.search),

                suffixIcon: searchController.text.isNotEmpty
                    ? IconButton(
                        icon: Icon(Icons.close),
                        onPressed: () {
                          searchController.clear();
                          setState(() {
                            searchQuery = "";
                          });
                        },
                      )
                    : null,

                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(20),
                ),
              ),
              onChanged: (value) {
                setState(() {
                  searchQuery = value;
                });
              },
            ),
          ),

          // СПИСОК
          Expanded(
            child: ListView.builder(
              itemCount: filteredMessages.length,
              itemBuilder: (context, index) {
                return buildMessage(filteredMessages[index]);
              },
            ),
          ),

          // НИЖНЕЕ МЕНЮ
          Container(
            decoration: BoxDecoration(
              border: Border(top: BorderSide(color: Colors.black)),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                buildBottomIcon(Icons.search, 0),
                buildBottomIcon(Icons.message, 1),
                buildBottomIcon(Icons.person, 2),
              ],
            ),
          ),
        ],
      ),
    );
  }
}