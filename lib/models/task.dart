class Task {
  int? id; // شناسه کار، nullable چون هنگام اضافه کردن هنوز ساخته نشده
  String title;
  String description;

  Task({this.id, required this.title, required this.description});

  // تبدیل Task به Map برای ذخیره در دیتابیس
  Map<String, dynamic> toMap() {
    var map = <String, dynamic>{
      'title': title,
      'description': description,
    };
    if (id != null) {
      map['id'] = id;
    }
    return map;
  }

  // تبدیل Map دیتابیس به Task
  factory Task.fromMap(Map<String, dynamic> map) {
    return Task(
      id: map['id'],
      title: map['title'],
      description: map['description'],
    );
  }
}