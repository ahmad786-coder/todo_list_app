class ToDo {
  String? id;
  String? todoText;
  bool isDone;

  ToDo({required this.id, required this.todoText, this.isDone = false});
  static List<ToDo> todoList() {
    return [
      ToDo(id: '01', todoText: "Water Drink", isDone: true),
      ToDo(id: '02', todoText: "Morning Excercise", isDone: true),
      ToDo(id: '03', todoText: "Lunch", isDone: false),
      ToDo(id: '04', todoText: "Cricket Match", isDone: false),
      ToDo(id: '05', todoText: "video Edit", isDone: false),
      ToDo(id: '06', todoText: "App Project", isDone: true),
      ToDo(id: '07', todoText: "Sleep", isDone: false),
      ToDo(id: '08', todoText: "Tea ", isDone: false),
    ];
  }
}
