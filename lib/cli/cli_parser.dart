class CliParser {
  static List<String> parseCommand(String commandLine) {
    return commandLine.trim().split(RegExp(r'\s+'));
  }

  static String execute(String deviceId, String commandLine) {
    final args = parseCommand(commandLine);
    if (args.isEmpty) return '';

    final cmd = args[0].toLowerCase();
    switch (cmd) {
      case 'ping':
        if (args.length < 2) return '% Error: No destination IP address specified';
        return 'Pinging ${args[1]} with 32 bytes of data:';
      case 'show':
        if (args.length > 1 && args[1].toLowerCase() == 'ip') {
          return 'Interface IP configuration:\nEthernet0: 192.168.1.10 / 255.255.255.0';
        }
        return '% Invalid show command';
      case 'help':
        return 'Available commands: ping, show ip, help';
      default:
        return '% Unknown command: $cmd';
    }
  }
}
