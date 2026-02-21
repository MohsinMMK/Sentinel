enum BuildingSystemStatus {
  operational,
  warning,
  error,
}

enum BuildingSystemIconType {
  elevator,
  hvac,
  garage,
  fire,
}

class BuildingSystem {
  final String id;
  final String name;
  final BuildingSystemStatus status;
  final BuildingSystemIconType iconType;

  BuildingSystem({
    required this.id,
    required this.name,
    required this.status,
    required this.iconType,
  });

  BuildingSystem copyWith({
    String? id,
    String? name,
    BuildingSystemStatus? status,
    BuildingSystemIconType? iconType,
  }) {
    return BuildingSystem(
      id: id ?? this.id,
      name: name ?? this.name,
      status: status ?? this.status,
      iconType: iconType ?? this.iconType,
    );
  }
}
