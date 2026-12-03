enum PortMode { access, trunk, routed }

class Port {
  final String id;
  final String name;
  final String macAddress;
  final String ipAddress;
  final String subnetMask;
  final bool isUp;
  final String? connectedPortId;
  final int vlanId;
  final PortMode portMode;

  const Port({
    required this.id,
    required this.name,
    this.macAddress = '',
    this.ipAddress = '',
    this.subnetMask = '255.255.255.0',
    this.isUp = true,
    this.connectedPortId,
    this.vlanId = 1,
    this.portMode = PortMode.access,
  });

  factory Port.fromJson(Map<String, dynamic> json) {
    return Port(
      id: json['id'] as String,
      name: json['name'] as String,
      macAddress: json['macAddress'] as String? ?? '',
      ipAddress: json['ipAddress'] as String? ?? '',
      subnetMask: json['subnetMask'] as String? ?? '255.255.255.0',
      isUp: json['isUp'] as bool? ?? true,
      connectedPortId: json['connectedPortId'] as String?,
      vlanId: json['vlanId'] as int? ?? 1,
      portMode: PortMode.values.firstWhere(
        (e) => e.name == json['portMode'],
        orElse: () => PortMode.access,
      ),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'macAddress': macAddress,
      'ipAddress': ipAddress,
      'subnetMask': subnetMask,
      'isUp': isUp,
      'connectedPortId': connectedPortId,
      'vlanId': vlanId,
      'portMode': portMode.name,
    };
  }

  Port copyWith({
    String? id,
    String? name,
    String? macAddress,
    String? ipAddress,
    String? subnetMask,
    bool? isUp,
    String? connectedPortId,
    int? vlanId,
    PortMode? portMode,
  }) {
    return Port(
      id: id ?? this.id,
      name: name ?? this.name,
      macAddress: macAddress ?? this.macAddress,
      ipAddress: ipAddress ?? this.ipAddress,
      subnetMask: subnetMask ?? this.subnetMask,
      isUp: isUp ?? this.isUp,
      connectedPortId: connectedPortId ?? this.connectedPortId,
      vlanId: vlanId ?? this.vlanId,
      portMode: portMode ?? this.portMode,
    );
  }
}
