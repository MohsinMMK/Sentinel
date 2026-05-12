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

final class BuildingSystem {

  BuildingSystem({
    required this.id,
    required this.name,
    required this.status,
    required this.iconType,
  });
  final String id;
  final String name;
  final BuildingSystemStatus status;
  final BuildingSystemIconType iconType;

  BuildingSystem copyWith({
    String? id,
    String? name,
    BuildingSystemStatus? status,
    BuildingSystemIconType? iconType,
  }) => BuildingSystem(
      id: id ?? this.id,
      name: name ?? this.name,
      status: status ?? this.status,
      iconType: iconType ?? this.iconType,
    );
}
