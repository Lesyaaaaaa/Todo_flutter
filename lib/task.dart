class Task {
  String title;
  String description;
  bool done;

  Task({required this.title, required this.description, this.done = false});

  Map<String, dynamic> toJson() {
    return {"title": title, "description": description, "done": done};
  }

  static Task fromJson(Map<String, dynamic> json) {
    return Task(
      title: json["title"] ?? "",
      description: json["description"] ?? "",
      done: json["done"] ?? false,
    );
  }
}
