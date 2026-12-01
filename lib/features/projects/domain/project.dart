/// A project groups related tasks, for example "Website relaunch".
class Project {
  const Project({
    required this.id,
    required this.name,
    this.description = '',
    required this.createdAt,
  });

  final String id;
  final String name;
  final String description;
  final DateTime createdAt;

  Project copyWith({String? name, String? description}) {
    return Project(
      id: id,
      name: name ?? this.name,
      description: description ?? this.description,
      createdAt: createdAt,
    );
  }

  @override
  bool operator ==(Object other) =>
      other is Project &&
      other.id == id &&
      other.name == name &&
      other.description == description &&
      other.createdAt == createdAt;

  @override
  int get hashCode => Object.hash(id, name, description, createdAt);

  @override
  String toString() => 'Project($id, $name)';
}
