String formatRupiah(double value) {
  final rounded = value.round();
  final absStr = rounded.abs().toString();
  final buffer = StringBuffer();
  for (var i = 0; i < absStr.length; i++) {
    if (i > 0 && (absStr.length - i) % 3 == 0) {
      buffer.write('.');
    }
    buffer.write(absStr[i]);
  }
  return rounded < 0 ? '-Rp ${buffer.toString()}' : 'Rp ${buffer.toString()}';
}

String formatDate(DateTime? date) {
  if (date == null) return '-';
  final day = date.day.toString().padLeft(2, '0');
  final month = date.month.toString().padLeft(2, '0');
  return '$day/$month/${date.year}';
}
