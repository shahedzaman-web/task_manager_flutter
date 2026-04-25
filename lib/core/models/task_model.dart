class TaskModel {
  String? id;
  String? title;
  String? description;
  String? status;
  DateTime? createdAt;

  TaskModel({
    this.id,
    this.title,
    this.description,
    this.status,
    this.createdAt,
  });

  Map<String, dynamic> toJson() => {
    '_id': id,
    'title': title,
    'description': description,
    'status': status,
    'createdAt': createdAt?.toIso8601String(),
  };

  factory TaskModel.fromJson(Map<String, dynamic> json) => TaskModel(
    id: json['_id'],
    title: json['title'],
    description: json['description'],
    status: json['status'],
    createdAt: json['createdAt'] != null
        ? DateTime.parse(json['createdAt'])
        : null,
  );
}
