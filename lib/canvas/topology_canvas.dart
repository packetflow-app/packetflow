// ignore_for_file: deprecated_member_use
import 'package:flutter/material.dart';

class TopologyCanvas extends StatelessWidget {
  const TopologyCanvas({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      color: Colors.grey[900],
      child: const Center(
        child: Text(
          'Topology Canvas (Phase 0)',
          style: TextStyle(color: Colors.white, fontSize: 18),
        ),
      ),
    );
  }
}
