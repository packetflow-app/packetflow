import '../models/network_device.dart';
import '../models/cable.dart';
import '../models/packet.dart';

class SimulationEngine {
  final List<NetworkDevice> devices;
  final List<Cable> cables;
  final List<Packet> activePackets;

  SimulationEngine({
    this.devices = const [],
    this.cables = const [],
    this.activePackets = const [],
  });

  void update(double deltaTime) {
    // Packet traversal and simulation logic will be implemented here in subsequent phases.
  }
}
