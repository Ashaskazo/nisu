/// Asset paths and exact inline SVG paths from byhanshi.com.
abstract final class AppAssets {
  // Brand & Hero
  static const String brandLogo = 'assets/images/brand/byhanshi-logo.jpeg';
  static const String meganaSignature =
      'assets/images/brand/megana-signature.png';
  static const String heroChristmasBanner =
      'assets/images/hero/christmas-limited-hero.png';

  // Collections
  static const String colMightyMugs = 'assets/images/collections/mighty-mugs.jpg';
  static const String colCuratedCombos =
      'assets/images/collections/curated-combos.jpg';
  static const String colSignatureImported =
      'assets/images/collections/signature-imported.jpg';
  static const String colLimitedChristmas =
      'assets/images/collections/limited-christmas.jpg';
  static const String colBeautifulBowls =
      'assets/images/collections/beautiful-bowls.jpg';
  static const String colJoyfulJars = 'assets/images/collections/joyful-jars.jpg';
  static const String colDelightfulDinnerSets =
      'assets/images/collections/delightful-dinner-sets.jpg';
  static const String colPleasantPlatters =
      'assets/images/collections/pleasant-platters.jpg';
  static const String colLittleTreasures =
      'assets/images/collections/little-treasures.jpg';

  // Products
  static const String prodCatFamily1 =
      'assets/images/products/cute-cat-family-1.png';
  static const String prodCatFamily2 =
      'assets/images/products/cute-cat-family-2.png';
  static const String prodBlueBow1 =
      'assets/images/products/blue-bow-charm-1.jpg';
  static const String prodBlueBow2 =
      'assets/images/products/blue-bow-charm-2.jpg';
  static const String prodPurpleBloom1 =
      'assets/images/products/purple-bloom-1.jpg';
  static const String prodPurpleBloom2 =
      'assets/images/products/purple-bloom-2.jpg';
  static const String prodBloomElegance1 =
      'assets/images/products/bloom-elegance-1.jpg';
  static const String prodBloomElegance2 =
      'assets/images/products/bloom-elegance-2.jpg';
  static const String prodPurplePetal1 =
      'assets/images/products/purple-petal-1.jpg';
  static const String prodPurplePetal2 =
      'assets/images/products/purple-petal-2.jpg';
  static const String prodChristmasCutlery1 =
      'assets/images/products/christmas-cheer-cutlery-1.jpg';
  static const String prodChristmasCutlery2 =
      'assets/images/products/christmas-cheer-cutlery-2.jpg';
  static const String prodSantaCutlery1 =
      'assets/images/products/santa-tree-cutlery-1.jpg';
  static const String prodSantaCutlery2 =
      'assets/images/products/santa-tree-cutlery-2.jpg';
  static const String prodBluebell1 =
      'assets/images/products/bluebell-bloom-1.jpg';
  static const String prodBluebell2 =
      'assets/images/products/bluebell-bloom-2.jpg';

  // Customer feedback tiles (20)
  static const List<String> feedbackImages = [
    'assets/images/feedback/feedback-01.jpg',
    'assets/images/feedback/feedback-02.jpg',
    'assets/images/feedback/feedback-03.jpg',
    'assets/images/feedback/feedback-04.jpg',
    'assets/images/feedback/feedback-05.jpg',
    'assets/images/feedback/feedback-06.jpg',
    'assets/images/feedback/feedback-07.jpg',
    'assets/images/feedback/feedback-08.jpg',
    'assets/images/feedback/feedback-09.jpg',
    'assets/images/feedback/feedback-10.jpg',
    'assets/images/feedback/feedback-11.jpg',
    'assets/images/feedback/feedback-12.jpg',
    'assets/images/feedback/feedback-13.jpg',
    'assets/images/feedback/feedback-14.jpg',
    'assets/images/feedback/feedback-15.jpg',
    'assets/images/feedback/feedback-16.jpg',
    'assets/images/feedback/feedback-17.jpg',
    'assets/images/feedback/feedback-18.jpg',
    'assets/images/feedback/feedback-19.jpg',
    'assets/images/feedback/feedback-20.png',
  ];

  // Payment badge SVGs
  static const List<({String asset, String label})> paymentBadges = [
    (asset: 'assets/svg/visa.svg', label: 'Visa'),
    (asset: 'assets/svg/master.svg', label: 'Mastercard'),
    (asset: 'assets/svg/rupay.svg', label: 'RuPay'),
    (asset: 'assets/svg/upi.svg', label: 'UPI'),
    (asset: 'assets/svg/paytm.svg', label: 'Paytm'),
    (asset: 'assets/svg/phonepe.svg', label: 'PhonePe'),
  ];

  // Exact inline hairline SVG icon strings from website.html
  static String strokeIcon(String body, {double strokeWidth = 1.5}) =>
      '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="$strokeWidth" stroke-linecap="round" stroke-linejoin="round">$body</svg>';

  static final String iconMenu =
      strokeIcon('<path d="M3 6h18M3 12h18M3 18h18"/>');
  static final String iconSearch = strokeIcon(
      '<circle cx="10.5" cy="10.5" r="6.5"/><path d="m16 16 5 5"/>');
  static final String iconUser = strokeIcon(
      '<circle cx="12" cy="8" r="4"/><path d="M4 21a8 8 0 0 1 16 0"/>');
  static final String iconBag = strokeIcon(
      '<path d="M5 7h14l1 14H4L5 7Z"/><path d="M9 8V6a3 3 0 0 1 6 0v2"/>');
  static final String iconClose =
      strokeIcon('<path d="m6 6 12 12M6 18 18 6"/>');
  static final String iconArrowRight =
      strokeIcon('<path d="M4 12h16m-6-6 6 6-6 6"/>');
  static String iconHeart({bool filled = false}) =>
      '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 24 24" fill="${filled ? 'currentColor' : 'none'}" stroke="currentColor" stroke-width="1.5" stroke-linecap="round" stroke-linejoin="round"><path d="M20.8 4.6a5.5 5.5 0 0 0-7.8 0l-1 1-1-1a5.5 5.5 0 0 0-7.8 7.8L12 21l8.8-8.6a5.5 5.5 0 0 0 0-7.8Z"/></svg>';
  static final String iconPhone = strokeIcon(
      '<path d="M22 16.9v3a2 2 0 0 1-2.2 2 19.8 19.8 0 0 1-8.6-3.1 19.5 19.5 0 0 1-6-6A19.8 19.8 0 0 1 2.1 4.2 2 2 0 0 1 4.1 2h3a2 2 0 0 1 2 1.7c.1 1 .4 2 .7 2.9a2 2 0 0 1-.5 2.1L8 10a16 16 0 0 0 6 6l1.3-1.3a2 2 0 0 1 2.1-.5c.9.3 1.9.6 2.9.7a2 2 0 0 1 1.7 2Z"/>');
  static final String iconMail = strokeIcon(
      '<rect x="3" y="5" width="18" height="14" rx="2"/><path d="m3 7 9 6 9-6"/>');
  static final String iconTruck = strokeIcon(
      '<path d="M2 5h12v12H2zM14 9h4l4 4v4h-8"/><circle cx="6" cy="18" r="2"/><circle cx="18" cy="18" r="2"/>');
  static final String iconShield = strokeIcon(
      '<path d="m12 3 8 3v6c0 5-4 8-8 10-4-2-8-5-8-10V6l8-3Z"/>');
  static final String iconReturns =
      strokeIcon('<path d="M3 4h18v4H3zM5 8v13h14V8M10 12h4"/>');

  static const String iconInstagram =
      '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round"><rect x="2.5" y="2.5" width="19" height="19" rx="5"/><circle cx="12" cy="12" r="4.2"/><circle cx="17.5" cy="6.5" r="1" fill="currentColor" stroke="none"/></svg>';

  static const String iconWhatsApp =
      '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 24 24" fill="currentColor"><path d="M12.04 2a9.92 9.92 0 0 0-8.46 15.1L2 22l5.05-1.54A9.93 9.93 0 1 0 12.04 2Zm0 18.14a8.18 8.18 0 0 1-4.17-1.14l-.3-.18-3 .91.93-2.92-.2-.3a8.2 8.2 0 1 1 6.74 3.63Zm4.5-6.14c-.25-.12-1.46-.72-1.69-.8-.22-.08-.39-.12-.55.12-.17.25-.64.8-.79.97-.14.16-.29.18-.54.06a6.75 6.75 0 0 1-2-1.23 7.56 7.56 0 0 1-1.39-1.73c-.15-.25-.02-.38.11-.5.11-.11.25-.29.37-.43.12-.14.17-.25.25-.41.08-.17.04-.31-.02-.43-.06-.12-.55-1.33-.76-1.82-.2-.48-.4-.41-.55-.42h-.47a.9.9 0 0 0-.65.31 2.74 2.74 0 0 0-.86 2.04 4.78 4.78 0 0 0 1 2.53 10.9 10.9 0 0 0 4.18 3.69c.58.25 1.04.4 1.39.51a3.35 3.35 0 0 0 1.54.1 2.52 2.52 0 0 0 1.65-1.16 2.05 2.05 0 0 0 .14-1.16c-.06-.11-.22-.17-.47-.29Z"/></svg>';

  static const String svgBotanicalLeaf =
      '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 150 180" fill="none"><path d="M5 178C55 150 76 103 132 8M24 163C12 136 20 119 48 102C47 131 35 153 24 163ZM52 135C44 108 61 86 89 75C80 105 67 126 52 135ZM80 91C73 61 96 39 117 32C111 57 93 82 80 91ZM37 153C67 150 88 137 96 108C68 117 46 135 37 153Z" stroke="currentColor" stroke-width="1.4"/></svg>';
}
