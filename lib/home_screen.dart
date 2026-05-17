import 'package:flutter/material.dart';
import 'favorites_manager.dart';

class HomeScreen extends StatefulWidget {
  @override
  _HomeScreenState createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  bool isConcerts = true;
  int selectedBottom = 0;

  String searchQuery = "";
  final searchController = TextEditingController();

  List<Map<String, dynamic>> concerts = [
    {"title": "Травиата", "desc": "Опера, Театр"},
    {"title": "Испанская виолончель", "desc": "Театр 2"},
    {"title": "Кавказский оркестр", "desc": "Театр 3"},
  ];

  List<Map<String, dynamic>> musicians = [
    {"title": "Ася кларнет", "desc": "Санкт-Петербург"},
    {"title": "Прим оркестр", "desc": "Санкт-Петербург"},
    {"title": "Лиза виолончель", "desc": "Санкт-Петербург"},
    {"title": "Снупдог рэп", "desc": "Санкт-Петербург"},
    {"title": "Виталий гитара", "desc": "Санкт-Петербург"},
  ];

  List<Map<String, dynamic>> get filteredList {
    final list = isConcerts ? concerts : musicians;
    return list
        .where((item) => item["title"]
            .toLowerCase()
            .contains(searchQuery.toLowerCase()))
        .toList();
  }

  // КАРТОЧКА С ИЗБРАННЫМ
  Widget buildCard(Map<String, dynamic> item) {
    bool isLiked = FavoritesManager.isFavorite(item["title"]);

    return Container(
      margin: EdgeInsets.symmetric(vertical: 10),
      padding: EdgeInsets.all(15),
      decoration: BoxDecoration(
        border: Border.all(color: Colors.black),
        borderRadius: BorderRadius.circular(15),
      ),
      child: Stack(
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(item["title"],
                  style: TextStyle(fontWeight: FontWeight.bold)),
              SizedBox(height: 5),
              Text(item["desc"]),
            ],
          ),

          Positioned(
            right: 0,
            top: 0,
            child: IconButton(
              icon: Icon(
                Icons.favorite,
                color: isLiked ? Colors.red : Colors.grey,
              ),
              onPressed: () {
                setState(() {
                  FavoritesManager.toggleFavorite(item["title"]);
                });
              },
            ),
          )
        ],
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
      body: Column(
        children: [
          SizedBox(height: 40),

          // ПОИСК
          Padding(
            padding: EdgeInsets.all(12),
            child: TextField(
              controller: searchController,
              decoration: InputDecoration(
                hintText: "Поиск",
                prefixIcon: Icon(Icons.search),

                // крестик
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

          // ПЕРЕКЛЮЧЕНИЕ
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              GestureDetector(
                onTap: () => setState(() => isConcerts = true),
                child: Container(
                  padding: EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    border: Border.all(
                      color: isConcerts ? Colors.black : Colors.grey,
                      width: isConcerts ? 2 : 1,
                    ),
                  ),
                  child: Text("Концерты"),
                ),
              ),
              SizedBox(width: 20),
              GestureDetector(
                onTap: () => setState(() => isConcerts = false),
                child: Container(
                  padding: EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    border: Border.all(
                      color: !isConcerts ? Colors.black : Colors.grey,
                      width: !isConcerts ? 2 : 1,
                    ),
                  ),
                  child: Text("Музыканты"),
                ),
              ),
            ],
          ),

          SizedBox(height: 10),

          // СПИСОК
          Expanded(
            child: ListView.builder(
              itemCount: filteredList.length,
              itemBuilder: (context, index) {
                return buildCard(filteredList[index]);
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