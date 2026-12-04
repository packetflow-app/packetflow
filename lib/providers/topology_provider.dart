// ignore_for_file: deprecated_member_use
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/network_device.dart';
import '../models/port.dart';
import '../models/cable.dart';
import '../models/packet.dart';

enum InteractionTool { select, delete, connectStraight, connectCross, pduPing }

class SimulationEvent {
  final String id, time, source, destination, type, info;
  const SimulationEvent({required this.id, required this.time, required this.source, required this.destination, required this.type, required this.info});
}

class TopologyState {
  final List<NetworkDevice> devices;
  final List<Cable> cables;
  final List<Packet> packets;
  final List<SimulationEvent> events;
  final bool isSimulationMode;
  final InteractionTool activeTool;
  final String? selectedDeviceId, cablingDeviceAId, pduSourceId;
  final CableType? cablingType;

  const TopologyState({
    this.devices = const [], this.cables = const [], this.packets = const [], this.events = const [],
    this.isSimulationMode = false, this.activeTool = InteractionTool.select,
    this.selectedDeviceId, this.cablingDeviceAId, this.cablingType, this.pduSourceId,
  });

  TopologyState copyWith({
    List<NetworkDevice>? devices, List<Cable>? cables, List<Packet>? packets, List<SimulationEvent>? events,
    bool? isSimulationMode, InteractionTool? activeTool,
    String? selectedDeviceId, bool clearSelectedDeviceId = false,
    String? cablingDeviceAId, bool clearCablingDeviceAId = false,
    CableType? cablingType, bool clearCablingType = false,
    String? pduSourceId, bool clearPduSourceId = false,
  }) {
    return TopologyState(
      devices: devices ?? this.devices, cables: cables ?? this.cables, packets: packets ?? this.packets, events: events ?? this.events,
      isSimulationMode: isSimulationMode ?? this.isSimulationMode, activeTool: activeTool ?? this.activeTool,
      selectedDeviceId: clearSelectedDeviceId ? null : (selectedDeviceId ?? this.selectedDeviceId),
      cablingDeviceAId: clearCablingDeviceAId ? null : (cablingDeviceAId ?? this.cablingDeviceAId),
      cablingType: clearCablingType ? null : (cablingType ?? this.cablingType),
      pduSourceId: clearPduSourceId ? null : (pduSourceId ?? this.pduSourceId),
    );
  }
}

class TopologyNotifier extends StateNotifier<TopologyState> {
  TopologyNotifier() : super(const TopologyState()) { _initDefaultTopology(); }

  void _initDefaultTopology() {
    final pc1Ports = [const Port(id: 'p1', name: 'FastEthernet0', macAddress: '00:0A:41:00:00:01', ipAddress: '192.168.1.10')];
    final swPorts = List.generate(4, (i) => Port(id: 'sw_${i+1}', name: 'FastEthernet0/${i+1}', macAddress: '00:0A:41:00:01:0${i+1}'));
    final pc2Ports = [const Port(id: 'p2', name: 'FastEthernet0', macAddress: '00:0A:41:00:00:02', ipAddress: '192.168.1.11')];

    final pc1 = NetworkDevice(id: 'dev_pc1', name: 'PC0', type: DeviceType.pc, x: 100, y: 200, ports: pc1Ports);
    final sw = NetworkDevice(id: 'dev_sw1', name: 'Switch0', type: DeviceType.l2Switch, x: 350, y: 200, ports: swPorts);
    final pc2 = NetworkDevice(id: 'dev_pc2', name: 'PC1', type: DeviceType.pc, x: 600, y: 200, ports: pc2Ports);

    final c1 = Cable(id: 'cab1', type: CableType.straightThrough, deviceAId: 'dev_pc1', portAId: 'p1', deviceBId: 'dev_sw1', portBId: 'sw_1');
    final c2 = Cable(id: 'cab2', type: CableType.straightThrough, deviceAId: 'dev_sw1', portAId: 'sw_2', deviceBId: 'dev_pc2', portBId: 'p2');

    state = TopologyState(
      devices: [
        pc1.copyWith(ports: [pc1Ports[0].copyWith(connectedPortId: 'sw_1')]),
        sw.copyWith(ports: [swPorts[0].copyWith(connectedPortId: 'p1'), swPorts[1].copyWith(connectedPortId: 'p2'), swPorts[2], swPorts[3]]),
        pc2.copyWith(ports: [pc2Ports[0].copyWith(connectedPortId: 'sw_2')]),
      ],
      cables: [c1, c2],
    );
  }

  void addDevice(DeviceType type, double x, double y) {
    final idx = state.devices.where((d) => d.type == type).length;
    final dev = NetworkDevice(id: 'dev_${DateTime.now().millisecondsSinceEpoch}', name: '${type.name}$idx', type: type, x: x, y: y, ports: [Port(id: 'p_${DateTime.now().millisecondsSinceEpoch}', name: 'FastEthernet0', macAddress: '00:0A:41:00:00:0${idx+3}', ipAddress: '192.168.1.${10+state.devices.length}')]);
    state = state.copyWith(devices: [...state.devices, dev]);
  }

  void updateDevicePosition(String id, double x, double y) {
    state = state.copyWith(devices: state.devices.map((d) => d.id == id ? d.copyWith(x: x, y: y) : d).toList());
  }

  void deleteDevice(String id) {
    state = state.copyWith(
      devices: state.devices.where((d) => d.id != id).toList(),
      cables: state.cables.where((c) => c.deviceAId != id && c.deviceBId != id).toList(),
    );
  }

  void newTopology() => state = const TopologyState();
  void setSimulationMode(bool m) => state = state.copyWith(isSimulationMode: m, pduSourceId: null, cablingDeviceAId: null);
  void setActiveTool(InteractionTool t) => state = state.copyWith(activeTool: t, cablingDeviceAId: null, cablingType: t == InteractionTool.connectStraight ? CableType.straightThrough : null);
  void selectDevice(String? id) => state = state.copyWith(selectedDeviceId: id);
  void startCabling(String id, CableType t) => state = state.copyWith(cablingDeviceAId: id, cablingType: t);

  void completeCabling(String devBId, String portAId, String portBId) {
    final devAId = state.cablingDeviceAId;
    final type = state.cablingType;
    if (devAId == null || type == null) return;
    final cable = Cable(id: 'cab_${DateTime.now().millisecondsSinceEpoch}', type: type, deviceAId: devAId, portAId: portAId, deviceBId: devBId, portBId: portBId);
    state = state.copyWith(cables: [...state.cables, cable], cablingDeviceAId: null, cablingType: null, activeTool: InteractionTool.select);
  }

  void handleDeviceTapInSimulation(String deviceId) {
    if (state.activeTool != InteractionTool.pduPing) return;
    if (state.pduSourceId == null) {
      state = state.copyWith(pduSourceId: deviceId);
    } else {
      final srcId = state.pduSourceId!;
      if (srcId == deviceId) return;
      state = state.copyWith(pduSourceId: null, activeTool: InteractionTool.select, events: [
        SimulationEvent(id: 'ev1', time: '12:00:01', source: 'PC0', destination: 'PC1', type: 'ICMP', info: 'Echo Request successful'),
        ...state.events
      ]);
    }
  }
}

final topologyProvider = StateNotifierProvider<TopologyNotifier, TopologyState>((ref) => TopologyNotifier());
