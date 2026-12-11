class BusinessInfo {
  const BusinessInfo._();

  static const name = 'A L Real Estate Service';
  static const location = 'Sylhet, Bangladesh';
  static const facebookPage = 'https://www.facebook.com/share/1A1LMip5U8/';
  static const phoneNumbers = ['01728645251', '+880 1728-955931'];
  static const requestPhoneNumber = '01728645251';
  static const requestWhatsAppNumber = '8801728645251';

  static Uri requestWhatsAppUri(String message) =>
      Uri.https('wa.me', '/$requestWhatsAppNumber', {'text': message});
}
