// String amountFormatter(num number) {
//   return number.toStringAsFixed(1).replaceAllMapped(
//     RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
//     (Match m) => '${m[1]},',
//   );
// }

String amountFormatter(dynamic number) {
  if (number == null) return '0';
  final num value = number is String
      ? (double.tryParse(number) ?? 0)
      : number as num;

  final isWhole = value % 1 == 0;
  String formatted = isWhole
      ? value.toInt().toString()
      : value.toStringAsFixed(1);

  List<String> parts = formatted.split('.');
  String integerPart = parts[0];

  bool isNegative = false;
  if (integerPart.startsWith('-')) {
    isNegative = true;
    integerPart = integerPart.substring(1);
  }

  if (integerPart.length > 3) {
    String lastThree = integerPart.substring(integerPart.length - 3);
    String remaining = integerPart.substring(0, integerPart.length - 3);

    RegExp exp = RegExp(r'\d{1,2}(?=(\d{2})+(?!\d))');
    String formattedRemaining = remaining.replaceAllMapped(
      exp,
      (Match m) => '${m[0]},',
    );

    integerPart = '$formattedRemaining,$lastThree';
  }

  if (isNegative) {
    integerPart = '-$integerPart';
  }

  parts[0] = integerPart;
  return parts.join('.');
}
