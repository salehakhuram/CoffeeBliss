// The checks for all the text boxes.
// Every check returns the problem, or null if the text is fine.

String? checkName(String text) {
  String name = text.trim();
  if (name.isEmpty) return 'Please enter the name';
  if (name.length < 2) return 'The name is too short';
  // \p{L} is a letter of any language, so Urdu names work too
  if (!RegExp(r"^[\p{L}\p{M} .'\-]+$", unicode: true).hasMatch(name)) {
    return 'The name can have only letters';
  }
  return null;
}

// Same email rule that Android uses (Patterns.EMAIL_ADDRESS)
String? checkEmail(String text) {
  String email = text.trim();
  if (email.isEmpty) return 'Please enter the email';
  bool isValid = RegExp(
    r'^[a-zA-Z0-9+._%\-]{1,256}@[a-zA-Z0-9][a-zA-Z0-9\-]{0,64}(\.[a-zA-Z0-9][a-zA-Z0-9\-]{0,25})+$',
  ).hasMatch(email);
  return isValid ? null : 'Enter a valid email, like name@gmail.com';
}

// For a new password. Says what is still missing.
String? checkNewPassword(String password) {
  if (password.isEmpty) return 'Please enter a password';
  final missing = [
    if (password.length < 8) '8 characters',
    if (!password.contains(RegExp(r'[A-Z]'))) '1 capital letter',
    if (!password.contains(RegExp(r'\d'))) '1 number',
    if (!password.contains(RegExp(r'[^A-Za-z0-9\s]')))
      '1 special character (like @ # !)',
  ];
  return missing.isEmpty ? null : 'Password needs ${missing.join(', ')}';
}

// 10 to 13 digits, and it may start with +
String? checkPhone(String text) {
  String phone = text.replaceAll(RegExp(r'[ -]'), '');
  if (phone.isEmpty) return 'Please enter the phone number';
  return RegExp(r'^\+?\d{10,13}$').hasMatch(phone)
      ? null
      : 'Enter a valid phone number, like 03001234567';
}

String? checkAddress(String text) {
  String address = text.trim();
  if (address.isEmpty) return 'Please enter the address';
  return address.length < 5 ? 'Please write the full address' : null;
}

// Number of a bank account, an IBAN or a JazzCash / Easypaisa account
String? checkBankNumber(String text) {
  String number = text.replaceAll(RegExp(r'[ -]'), '');
  return RegExp(r'^[A-Za-z0-9]{8,34}$').hasMatch(number)
      ? null
      : 'Enter a valid account number or IBAN';
}

// Whole rupees only. 'Rs 1,250' is also fine.
int? readPrice(String text) {
  return int.tryParse(text.replaceAll(RegExp(r'Rs|,| '), ''));
}

// Every item costs between Rs 300 and Rs 1,000
const int minPrice = 300;
const int maxPrice = 1000;

String? checkPrice(String text) {
  int? price = readPrice(text);
  if (price == null) return 'Enter the price in whole rupees';
  if (price < minPrice || price > maxPrice) {
    return 'The price must be between 300 and 1,000';
  }
  return null;
}

String? checkCouponCode(String text) {
  return RegExp(r'^[A-Za-z0-9]{3,20}$').hasMatch(text.trim())
      ? null
      : 'The code needs 3 to 20 letters or numbers';
}

String? checkPercent(String text) {
  int? percent = int.tryParse(text.trim());
  return percent != null && percent >= 1 && percent <= 90
      ? null
      : 'The discount must be between 1 and 90';
}

// The smallest order for a coupon
String? checkMinimum(String text) {
  int? price = readPrice(text);
  return price != null && price >= 0 && price <= 100000
      ? null
      : 'The smallest order must be between 0 and 100,000';
}

// Luhn check: real card numbers follow this rule, so it finds typing mistakes.
// Every second digit is doubled, and the sum must end with 0.
String? checkCardNumber(String text) {
  String card = text.trim();
  if (!RegExp(r'^\d{16}$').hasMatch(card)) {
    return 'The card number has 16 digits';
  }
  int sum = 0;
  for (int i = 0; i < 16; i++) {
    int digit = int.parse(card[i]);
    if (i.isEven) digit *= 2;
    sum += digit > 9 ? digit - 9 : digit;
  }
  // Visa, Mastercard, PayPak and other cards start with 2 to 6
  bool isRight = sum % 10 == 0 && RegExp('^[2-6]').hasMatch(card);
  return isRight ? null : 'This card number is not valid';
}

// Name of the bank of a card, for example HBL
String? checkBankName(String text) {
  return RegExp(r'^[A-Za-z][A-Za-z .&-]{1,39}$').hasMatch(text.trim())
      ? null
      : 'Enter the bank name, like HBL';
}

String? checkExpiry(String text) {
  final match = RegExp(r'^(0[1-9]|1[0-2])/(\d{2})$').firstMatch(text.trim());
  if (match == null) return 'Write the date like 08/29';
  // A card works until the end of its month
  final end = DateTime(2000 + int.parse(match[2]!), int.parse(match[1]!) + 1);
  return end.isAfter(DateTime.now()) ? null : 'This card is expired';
}

String? checkCvv(String text) {
  return RegExp(r'^\d{3}$').hasMatch(text.trim())
      ? null
      : 'The CVV has 3 digits';
}

// For a box that may stay empty
String? Function(String) optional(String? Function(String) check) {
  return (text) => text.trim().isEmpty ? null : check(text);
}
