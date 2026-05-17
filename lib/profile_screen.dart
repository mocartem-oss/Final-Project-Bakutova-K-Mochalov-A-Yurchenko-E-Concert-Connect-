import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'favorites_manager.dart';

class ProfileScreen extends StatefulWidget {
  @override
  _ProfileScreenState createState() => _ProfileScreenState();
}

// 📄 модель анкеты
class ProfileForm {
  String text;
  bool isPublished;
  bool isEditing;

  ProfileForm(this.text, this.isPublished, {this.isEditing = false});
}

class _ProfileScreenState extends State<ProfileScreen> {
  bool isEditingProfile = false;

  String name = "";
  String age = "";
  String tools = "";
  String experience = "";
  String genres = "";

  final nameController = TextEditingController();
  final ageController = TextEditingController();
  final toolsController = TextEditingController();
  final expController = TextEditingController();
  final genresController = TextEditingController();

  List<ProfileForm> forms = [];
  List<TextEditingController> formControllers = [];

  int selectedBottom = 2;

  @override
  void initState() {
    super.initState();
    loadProfile();
  }

  // 📥 загрузка
  Future<void> loadProfile() async {
    final prefs = await SharedPreferences.getInstance();

    setState(() {
      name = prefs.getString('name') ?? "";
      age = prefs.getString('age') ?? "";
      tools = prefs.getString('tools') ?? "";
      experience = prefs.getString('experience') ?? "";
      genres = prefs.getString('genres') ?? "";

      // стартовая анкета
      forms = [
        ProfileForm(
          "Ищу виолончелиста\nЖанры: Классика\nУровень: Средний\nЛокация: Санкт-Петербург",
          true,
        )
      ];

      formControllers =
          forms.map((f) => TextEditingController(text: f.text)).toList();
    });
  }

  // 💾 сохранение профиля
  Future<void> saveProfile() async {
    final prefs = await SharedPreferences.getInstance();

    await prefs.setString('name', name);
    await prefs.setString('age', age);
    await prefs.setString('tools', tools);
    await prefs.setString('experience', experience);
    await prefs.setString('genres', genres);
  }

  // ✏️ редактирование профиля
  void startEditProfile() {
    nameController.text = name;
    ageController.text = age;
    toolsController.text = tools;
    expController.text = experience;
    genresController.text = genres;

    setState(() => isEditingProfile = true);
  }

  void saveEditProfile() {
    setState(() {
      name = nameController.text;
      age = ageController.text;
      tools = toolsController.text;
      experience = expController.text;
      genres = genresController.text;
      isEditingProfile = false;
    });

    saveProfile();
  }

  void cancelEditProfile() {
    setState(() => isEditingProfile = false);
  }

  // ➕ добавить анкету
  void addForm() {
    setState(() {
      forms.add(ProfileForm("", true, isEditing: true));
      formControllers.add(TextEditingController());
    });
  }

  // 🗑 удалить
  void removeForm(int index) {
    setState(() {
      forms.removeAt(index);
      formControllers.removeAt(index);
    });
  }

  // 📢 публикация
  void togglePublish(int index) {
    setState(() {
      forms[index].isPublished = !forms[index].isPublished;
    });
  }

  // 🔤 поле профиля
  Widget buildField(String title, String value,
      TextEditingController controller) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: TextStyle(fontWeight: FontWeight.bold)),
        SizedBox(height: 5),
        isEditingProfile
            ? TextField(controller: controller)
            : Text(value.isNotEmpty ? value : "-"),
        SizedBox(height: 15),
      ],
    );
  }

  // 📄 карточка анкеты
  Widget buildForm(int index) {
    return Container(
      margin: EdgeInsets.only(bottom: 15),
      padding: EdgeInsets.all(15),
      decoration: BoxDecoration(
        border: Border.all(),
        borderRadius: BorderRadius.circular(15),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // текст анкеты
          forms[index].isEditing
              ? TextField(
                  controller: formControllers[index],
                  maxLines: 4,
                  onChanged: (val) => forms[index].text = val,
                )
              : Text(
                  forms[index].text.isNotEmpty
                      ? forms[index].text
                      : "Пустая анкета",
                ),

          Row(
            children: [
              // ✏️ редактировать
              TextButton(
                onPressed: () {
                  setState(() {
                    forms[index].isEditing =
                        !forms[index].isEditing;
                  });
                },
                child: Text(
                  forms[index].isEditing
                      ? "Сохранить"
                      : "Редактировать",
                ),
              ),

              // 📢 публикация
              TextButton(
                onPressed: () => togglePublish(index),
                child: Text(
                  forms[index].isPublished
                      ? "Снять с публикации"
                      : "Опубликовать",
                ),
              ),

              // 🗑 удалить
              TextButton(
                onPressed: () => removeForm(index),
                child: Text("Удалить"),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // нижнее меню
  Widget buildBottomIcon(IconData icon, int index) {
    return IconButton(
      icon: Icon(
        icon,
        color: selectedBottom == index ? Colors.black : Colors.grey,
      ),
      onPressed: () {
        if (index == 0) Navigator.pushNamed(context, '/home');
        if (index == 1) Navigator.pushNamed(context, '/messages');
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              child: Padding(
                padding: EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SizedBox(height: 40),

                    // верх профиля
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        SizedBox(width: 40),

                        Column(
                          children: [
                            CircleAvatar(
                              radius: 50,
                              child: Icon(Icons.person, size: 50),
                            ),
                            SizedBox(height: 10),
                            Text("$name, $age лет"),
                          ],
                        ),

                        IconButton(
                          icon: Icon(Icons.edit),
                          onPressed: startEditProfile,
                        ),
                      ],
                    ),

                    SizedBox(height: 20),

                    buildField("Имя", name, nameController),
                    buildField("Возраст", age, ageController),
                    buildField("Инструменты", tools, toolsController),
                    buildField("Опыт", experience, expController),
                    buildField("Жанры", genres, genresController),

                    if (isEditingProfile)
                      Row(
                        children: [
                          Expanded(
                            child: OutlinedButton(
                              onPressed: saveEditProfile,
                              child: Text("Готово",
                                  style: TextStyle(color: Colors.teal)),
                            ),
                          ),
                          SizedBox(width: 10),
                          Expanded(
                            child: OutlinedButton(
                              onPressed: cancelEditProfile,
                              child: Text("Отмена",
                                  style: TextStyle(color: Colors.brown)),
                            ),
                          ),
                        ],
                      ),

                    SizedBox(height: 20),

                    // анкеты
                    Text("Мои анкеты",
                        style: TextStyle(fontWeight: FontWeight.bold)),

                    SizedBox(height: 10),

                    ...List.generate(forms.length, (index) {
                      return buildForm(index);
                    }),

                    ElevatedButton(
                      onPressed: addForm,
                      child: Text("Добавить анкету"),
                    ),

                    SizedBox(height: 20),

                    // избранное
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Icon(Icons.favorite, color: Colors.red),
                            SizedBox(width: 5),
                            Text("Отмеченные"),
                          ],
                        ),
                        SizedBox(height: 10),
                        FavoritesManager.favorites.isEmpty
                            ? Text("Нет избранного")
                            : Column(
                                crossAxisAlignment:
                                    CrossAxisAlignment.start,
                                children: FavoritesManager.favorites
                                    .map((item) => Text("• $item"))
                                    .toList(),
                              ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),

          // нижнее меню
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