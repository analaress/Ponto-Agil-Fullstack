String formatDateTime(DateTime? dateTime) {
  if (dateTime == null) return 'em aberto';
  final local = dateTime.toLocal();
  String two(int value) => value.toString().padLeft(2, '0');
  return '${two(local.day)}/${two(local.month)}/${local.year} '
      '${two(local.hour)}:${two(local.minute)}';
}

String statusLabel(String status) {
  return status == 'EM_ANDAMENTO' ? 'Em andamento' : 'Encerrada';
}

String nameInitial(String value) {
  final trimmed = value.trim();
  return trimmed.isEmpty ? '?' : trimmed.substring(0, 1).toUpperCase();
}
