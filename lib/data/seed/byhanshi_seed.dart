import '../../core/constants/app_assets.dart';
import '../models/store_models.dart';

/// Complete seeded catalog, collections, feedback gallery, coupons, and editorial pages
/// extracted directly from the saved byhanshi.com HTML and stylesheets.
abstract final class ByHanshiSeed {
  static const List<HeroSlide> heroSlides = [
    HeroSlide(
      id: 'christmas-limited',
      imagePath: AppAssets.heroChristmasBanner,
      targetRoute: '/shop?category=limited-christmas-collection',
      ariaLabel: 'Explore this collection',
      eyebrow: 'LIMITED COLLECTION',
      title: 'ByHanshi Christmas Limited Collection',
    ),
  ];

  static const List<CollectionModel> collections = [
    CollectionModel(
      id: 'mighty-mugs',
      slug: 'mighty-mugs',
      name: 'Mighty Mugs',
      imagePath: AppAssets.colMightyMugs,
      sortOrder: 1,
      description:
          'Thoughtfully shaped ceramic mugs and cup sets crafted to make every morning chai and coffee ritual calmer.',
    ),
    CollectionModel(
      id: 'curated-cobos',
      slug: 'curated-cobos',
      name: 'Curated Combos',
      imagePath: AppAssets.colCuratedCombos,
      sortOrder: 2,
      description:
          'Matched ceramic gift bundles and tabletop pairings, ready for housewarmings and everyday gifting.',
    ),
    CollectionModel(
      id: 'signature-imported-collection',
      slug: 'signature-imported-collection',
      name: 'Signature Imported Collection',
      imagePath: AppAssets.colSignatureImported,
      sortOrder: 3,
      description:
          'Distinctive sculptural showpieces and limited-run imported ceramics for warm, expressive corners.',
    ),
    CollectionModel(
      id: 'limited-christmas-collection',
      slug: 'limited-christmas-collection',
      name: 'Limited Christmas Collection',
      imagePath: AppAssets.colLimitedChristmas,
      sortOrder: 4,
      description:
          'Seasonal festive ceramics, winter mugs, and golden holiday cutlery in small batch quantities.',
    ),
    CollectionModel(
      id: 'beautiful-bowls',
      slug: 'beautiful-bowls',
      name: 'Beautiful Bowls',
      imagePath: AppAssets.colBeautifulBowls,
      sortOrder: 5,
      description:
          'Smooth-glazed serving bowls, snack bowls, and soup bowls for comforting everyday tables.',
    ),
    CollectionModel(
      id: 'joyful-jars',
      slug: 'joyful-jars',
      name: 'Joyful Jars',
      imagePath: AppAssets.colJoyfulJars,
      sortOrder: 6,
      description:
          'Airtight ceramic spice jars, salt keepers, and countertop canisters that brighten your kitchen.',
    ),
    CollectionModel(
      id: 'delightful-dinner-sets',
      slug: 'delightful-dinner-sets',
      name: 'Delightful Dinner Sets',
      imagePath: AppAssets.colDelightfulDinnerSets,
      sortOrder: 7,
      description:
          'Coordinated ceramic plates, katoris, and dinnerware sets built for daily meals and warm hosting.',
    ),
    CollectionModel(
      id: 'pleasant-platters',
      slug: 'pleasant-platters',
      name: 'Pleasant Platters',
      imagePath: AppAssets.colPleasantPlatters,
      sortOrder: 8,
      description:
          'Wide ceramic serving platters, dessert trays, and appetizer dishes for effortless hosting.',
    ),
    CollectionModel(
      id: 'little-treasures',
      slug: 'little-treasures',
      name: 'Little Treasures',
      imagePath: AppAssets.colLittleTreasures,
      sortOrder: 9,
      description:
          'Charming trinket dishes, spoon rests, and small ceramic keepsakes for thoughtful details.',
    ),
  ];

  static final List<ProductModel> products = [
    // --- Exact 8 Homepage "New Collection" products in exact order ---
    ProductModel(
      id: 'cute-cat-family-ceramic-showpiece',
      slug: 'cute-cat-family-ceramic-showpiece',
      title: 'Cute Cat Family Ceramic Showpiece',
      categorySlug: 'signature-imported-collection',
      categoryName: 'Signature Imported Collection',
      priceInr: 699,
      compareAtInr: 899,
      stock: 6,
      showStockLeft: true,
      isNewCollection: true,
      images: [
        AppAssets.prodCatFamily1,
        AppAssets.prodCatFamily2,
      ],
      description:
          'Hand-finished glossy cream ceramic cat family sculpture with delicate pink blush noses and hand-painted whiskers. A warm centerpiece for bookshelves, work desks, and bedside tables.',
      dimensions: 'Height: 16.5 cm · Width: 11 cm · Glossy Glazed Ceramic',
    ),
    ProductModel(
      id: 'blue-bow-charm-ceramic-mug',
      slug: 'blue-bow-charm-ceramic-mug',
      title: 'Blue Bow Charm Ceramic Mug',
      categorySlug: 'mighty-mugs',
      categoryName: 'Mighty Mugs',
      priceInr: 249,
      compareAtInr: 349,
      stock: 18,
      showStockLeft: false,
      isNewCollection: true,
      images: [
        AppAssets.prodBlueBow1,
        AppAssets.prodBlueBow2,
      ],
      description:
          'Speckled cream stoneware mug accented with sculpted 3D bow charm and hand-painted hearts. Ideal for iced lattes, matcha, and cozy evening tea.',
      variants: [
        ProductVariant(
          id: 'single',
          label: 'Single Mug (320 ml)',
          priceInr: 249,
          compareAtInr: 349,
          stock: 18,
        ),
        ProductVariant(
          id: 'pair',
          label: 'Set of 2 Mugs',
          priceInr: 479,
          compareAtInr: 649,
          stock: 9,
        ),
      ],
      dimensions: 'Capacity: 320 ml · Stoneware Ceramic',
    ),
    ProductModel(
      id: 'purple-bloom-ceramic-mug-set',
      slug: 'purple-bloom-ceramic-mug-set',
      title: 'Purple Bloom Ceramic Mug Set',
      categorySlug: 'mighty-mugs',
      categoryName: 'Mighty Mugs',
      priceInr: 399,
      compareAtInr: 499,
      stock: 8,
      showStockLeft: true,
      isNewCollection: true,
      images: [
        AppAssets.prodPurpleBloom1,
        AppAssets.prodPurpleBloom2,
      ],
      description:
          'Soft lavender-floral ceramic mug paired with its matching saucer/coaster for relaxed morning pours and aesthetic desk setups.',
      dimensions: 'Capacity: 280 ml · Set includes Mug + Matching Plate',
    ),
    ProductModel(
      id: 'purple-bloom-ceramic-mug-set-of-2',
      slug: 'purple-bloom-ceramic-mug-set-of-2',
      title: 'Bloom Elegance Ceramic Cup Set of 2',
      categorySlug: 'mighty-mugs',
      categoryName: 'Mighty Mugs',
      priceInr: 399,
      compareAtInr: 499,
      stock: 14,
      showStockLeft: false,
      isNewCollection: true,
      images: [
        AppAssets.prodBloomElegance1,
        AppAssets.prodBloomElegance2,
      ],
      description:
          'Delicate pastel floral ceramic cups crafted as a duo for shared tea moments. Smooth rim finish and comfortable rounded handles.',
      dimensions: 'Set of 2 Cups · 250 ml each',
    ),
    ProductModel(
      id: 'purple-petal-ceramic-mug-set-of-2',
      slug: 'purple-petal-ceramic-mug-set-of-2',
      title: 'Purple Petal Ceramic Mug Set of 2',
      categorySlug: 'mighty-mugs',
      categoryName: 'Mighty Mugs',
      priceInr: 399,
      compareAtInr: 529,
      stock: 9,
      showStockLeft: true,
      isNewCollection: true,
      images: [
        AppAssets.prodPurplePetal1,
        AppAssets.prodPurplePetal2,
      ],
      description:
          'Soft petal-shaped ceramic mugs in dreamy lilac tones—designed as a matched pair for gifting or elevating your daily brew.',
      dimensions: 'Set of 2 Mugs · 280 ml each',
    ),
    ProductModel(
      id: 'christmas-cheer-cutlery-set-4-big',
      slug: 'christmas-cheer-cutlery-set-4-big',
      title: 'Christmas Cheer Cutlery Set 4(Big)',
      categorySlug: 'limited-christmas-collection',
      categoryName: 'Limited Christmas Collection',
      priceInr: 499,
      compareAtInr: 649,
      stock: 1,
      showStockLeft: true,
      isNewCollection: true,
      images: [
        AppAssets.prodChristmasCutlery1,
        AppAssets.prodChristmasCutlery2,
      ],
      description:
          'Limited festive set of 4 gold-toned stainless steel dessert spoons & forks topped with sculpted Santa, Gingerbread, Reindeer Stocking, and Christmas Tree charms.',
      dimensions: 'Set of 4 (2 Spoons + 2 Forks) · Approx. 16 cm',
      careNotes:
          'Hand wash gently with soft sponge and wipe dry immediately to preserve the gold finish and festive toppers.',
    ),
    ProductModel(
      id: 'santa-christmas-tree-cutlery-set-of-2-big',
      slug: 'santa-christmas-tree-cutlery-set-of-2-big',
      title: 'Santa & Christmas Tree Cutlery Set of 2(Big)',
      categorySlug: 'limited-christmas-collection',
      categoryName: 'Limited Christmas Collection',
      priceInr: 349,
      compareAtInr: 449,
      stock: 9,
      showStockLeft: true,
      isNewCollection: true,
      images: [
        AppAssets.prodSantaCutlery1,
        AppAssets.prodSantaCutlery2,
      ],
      description:
          'Festive holiday duo featuring a gold spoon and fork crowned with cute Santa and Christmas Tree toppers—great for hot cocoa bars and holiday gifting.',
      dimensions: 'Set of 2 (1 Spoon + 1 Fork) · Approx. 16 cm',
      careNotes:
          'Hand wash gently with soft sponge and wipe dry immediately.',
    ),
    ProductModel(
      id: 'bluebell-bloom-ceramic-mug',
      slug: 'bluebell-bloom-ceramic-mug',
      title: 'Bluebell Bloom Ceramic Mug',
      categorySlug: 'mighty-mugs',
      categoryName: 'Mighty Mugs',
      priceInr: 299,
      compareAtInr: 399,
      stock: 16,
      showStockLeft: false,
      isNewCollection: true,
      images: [
        AppAssets.prodBluebell1,
        AppAssets.prodBluebell2,
      ],
      description:
          'Botanical bluebell motif glazed onto creamy ceramic with a sturdy vintage silhouette. Perfect for cozy mornings and sunlit tables.',
      dimensions: 'Capacity: 300 ml · Glazed Ceramic',
    ),

    // --- Additional curated items across the remaining 6 collections so every category filter works ---
    ProductModel(
      id: 'blush-everyday-curated-combo',
      slug: 'blush-everyday-curated-combo',
      title: 'Everyday Calm Ceramic Mug & Bowl Combo',
      categorySlug: 'curated-cobos',
      categoryName: 'Curated Combos',
      priceInr: 899,
      compareAtInr: 1099,
      stock: 7,
      showStockLeft: true,
      images: [
        AppAssets.colCuratedCombos,
        AppAssets.prodBlueBow1,
      ],
      description:
          'Thoughtfully paired ceramic mug and matching serving bowl curated for cozy solo meals or ready-to-gift housewarming boxes.',
      dimensions: '1 Mug (300 ml) + 1 Bowl (450 ml)',
    ),
    ProductModel(
      id: 'festive-candy-cane-ceramic-mug',
      slug: 'festive-candy-cane-ceramic-mug',
      title: 'Festive Berry & Pine Ceramic Mug',
      categorySlug: 'limited-christmas-collection',
      categoryName: 'Limited Christmas Collection',
      priceInr: 399,
      compareAtInr: 499,
      stock: 5,
      showStockLeft: true,
      images: [
        AppAssets.colLimitedChristmas,
        AppAssets.heroChristmasBanner,
      ],
      description:
          'Hand-illustrated winter berries and pine motifs on warm ivory stoneware with festive striped handle detail.',
      dimensions: 'Capacity: 330 ml · Limited Seasonal Batch',
    ),
    ProductModel(
      id: 'warm-glaze-ceramic-bowl-duo',
      slug: 'warm-glaze-ceramic-bowl-duo',
      title: 'Petal Rim Ceramic Bowl Duo',
      categorySlug: 'beautiful-bowls',
      categoryName: 'Beautiful Bowls',
      priceInr: 549,
      compareAtInr: 699,
      stock: 11,
      showStockLeft: false,
      images: [
        AppAssets.colBeautifulBowls,
        AppAssets.colDelightfulDinnerSets,
      ],
      description:
          'Deep everyday ceramic bowls with soft scalloped edges—sized perfectly for smoothie bowls, ramen, salads, and desserts.',
      variants: [
        ProductVariant(
          id: 'duo',
          label: 'Set of 2 Bowls',
          priceInr: 549,
          compareAtInr: 699,
          stock: 11,
        ),
        ProductVariant(
          id: 'quad',
          label: 'Set of 4 Bowls',
          priceInr: 999,
          compareAtInr: 1299,
          stock: 5,
        ),
      ],
      dimensions: 'Diameter: 15 cm · Capacity: 500 ml each',
    ),
    ProductModel(
      id: 'pantry-ceramic-salt-spice-jars',
      slug: 'pantry-ceramic-salt-spice-jars',
      title: 'Joyful Ceramic Kitchen Storage Jar Set',
      categorySlug: 'joyful-jars',
      categoryName: 'Joyful Jars',
      priceInr: 649,
      compareAtInr: 799,
      stock: 4,
      showStockLeft: true,
      images: [
        AppAssets.colJoyfulJars,
        AppAssets.feedbackImages[1],
      ],
      description:
          'Airtight glazed ceramic countertop jars with matching lids and spoons—designed for salt, sugar, tea leaves, or coffee.',
      dimensions: 'Set of 2 Jars · 350 ml each',
    ),
    ProductModel(
      id: 'artisan-everyday-dinner-set',
      slug: 'artisan-everyday-dinner-set',
      title: 'Heirloom Blush Ceramic Dinner Set (6 Pcs)',
      categorySlug: 'delightful-dinner-sets',
      categoryName: 'Delightful Dinner Sets',
      priceInr: 1699,
      compareAtInr: 2099,
      stock: 6,
      showStockLeft: true,
      images: [
        AppAssets.colDelightfulDinnerSets,
        AppAssets.colPleasantPlatters,
      ],
      description:
          'Complete hosting dinnerware set featuring dinner plates, side plates, and katori bowls in a serene pastel glaze.',
      dimensions: '6 Pieces · Dishwasher & Microwave Safe',
    ),
    ProductModel(
      id: 'scalloped-ceramic-serving-platter',
      slug: 'scalloped-ceramic-serving-platter',
      title: 'Sunlit Oval Ceramic Serving Platter',
      categorySlug: 'pleasant-platters',
      categoryName: 'Pleasant Platters',
      priceInr: 749,
      compareAtInr: 949,
      stock: 10,
      showStockLeft: true,
      images: [
        AppAssets.colPleasantPlatters,
        AppAssets.colDelightfulDinnerSets,
      ],
      description:
          'Generously proportioned ceramic platter crafted for tea-time pastries, snacks, and effortless weekend hosting.',
      dimensions: 'Length: 31 cm · Width: 19 cm',
    ),
    ProductModel(
      id: 'ceramic-trinket-keepsake-dish',
      slug: 'ceramic-trinket-keepsake-dish',
      title: 'Bow Ribbon Ceramic Trinket Tray',
      categorySlug: 'little-treasures',
      categoryName: 'Little Treasures',
      priceInr: 329,
      compareAtInr: 399,
      stock: 12,
      showStockLeft: false,
      images: [
        AppAssets.colLittleTreasures,
        AppAssets.prodCatFamily2,
      ],
      description:
          'Dainty glazed ceramic dish for rings, earrings, tea bags, or keys—a thoughtful little detail for dressers and entryways.',
      dimensions: 'Diameter: 12.5 cm · Hand-glazed Ceramic',
    ),

    // --- Upcoming Collection preview items (/pages/upcoming-collection) ---
    ProductModel(
      id: 'upcoming-rosewater-teapot-set',
      slug: 'upcoming-rosewater-teapot-set',
      title: 'Rosewater Afternoon Ceramic Teapot Set',
      categorySlug: 'signature-imported-collection',
      categoryName: 'Upcoming Drop',
      priceInr: 1299,
      stock: 0,
      isUpcoming: true,
      images: [
        AppAssets.colSignatureImported,
        AppAssets.prodPurpleBloom1,
      ],
      description:
          'Launching soon in small batch quantities: ribbed pastel ceramic teapot with two matching teacup saucers.',
      dimensions: 'Teapot 750 ml + 2 Cups',
    ),
    ProductModel(
      id: 'upcoming-pastel-berry-bowl-set',
      slug: 'upcoming-pastel-berry-bowl-set',
      title: 'Berry Blossom Ceramic Dessert Bowls',
      categorySlug: 'beautiful-bowls',
      categoryName: 'Upcoming Drop',
      priceInr: 649,
      stock: 0,
      isUpcoming: true,
      images: [
        AppAssets.colBeautifulBowls,
        AppAssets.colLittleTreasures,
      ],
      description:
          'Dropping next week: hand-painted berry botanical dessert bowls for cozy Sunday treats.',
      dimensions: 'Set of 2 · 300 ml each',
    ),
  ];

  static final List<FeedbackItem> feedbackGallery = [
    FeedbackItem(
      id: 'fb-1',
      imagePath: AppAssets.feedbackImages[0],
      alt: 'Customer feedback 1',
      order: 1,
    ),
    FeedbackItem(
      id: 'fb-2',
      imagePath: AppAssets.feedbackImages[1],
      alt: 'Kitchen storage jars received by a happy customer',
      order: 2,
    ),
    FeedbackItem(
      id: 'fb-3',
      imagePath: AppAssets.feedbackImages[2],
      alt: 'Ceramic salt jars and a lovely customer message',
      order: 3,
    ),
    FeedbackItem(
      id: 'fb-4',
      imagePath: AppAssets.feedbackImages[3],
      alt: 'Customer feedback 4',
      order: 4,
    ),
    FeedbackItem(
      id: 'fb-5',
      imagePath: AppAssets.feedbackImages[4],
      alt: 'Customer feedback 5',
      order: 5,
    ),
    FeedbackItem(
      id: 'fb-6',
      imagePath: AppAssets.feedbackImages[5],
      alt: 'Customer feedback 6',
      order: 6,
    ),
    FeedbackItem(
      id: 'fb-7',
      imagePath: AppAssets.feedbackImages[6],
      alt: 'Customer feedback 7',
      order: 7,
    ),
    FeedbackItem(
      id: 'fb-8',
      imagePath: AppAssets.feedbackImages[7],
      alt: 'Customer feedback 8',
      order: 8,
    ),
    FeedbackItem(
      id: 'fb-9',
      imagePath: AppAssets.feedbackImages[8],
      alt: 'Customer feedback 9',
      order: 9,
    ),
    FeedbackItem(
      id: 'fb-10',
      imagePath: AppAssets.feedbackImages[9],
      alt: 'Customer feedback 10',
      order: 10,
    ),
    FeedbackItem(
      id: 'fb-11',
      imagePath: AppAssets.feedbackImages[10],
      alt: 'Customer feedback 11',
      order: 11,
    ),
    FeedbackItem(
      id: 'fb-12',
      imagePath: AppAssets.feedbackImages[11],
      alt: 'Customer feedback 12',
      order: 12,
    ),
    FeedbackItem(
      id: 'fb-13',
      imagePath: AppAssets.feedbackImages[12],
      alt: 'Customer feedback 13',
      order: 13,
    ),
    FeedbackItem(
      id: 'fb-14',
      imagePath: AppAssets.feedbackImages[13],
      alt: 'Customer feedback 14',
      order: 14,
    ),
    FeedbackItem(
      id: 'fb-15',
      imagePath: AppAssets.feedbackImages[14],
      alt: 'Customer feedback 15',
      order: 15,
    ),
    FeedbackItem(
      id: 'fb-16',
      imagePath: AppAssets.feedbackImages[15],
      alt: 'Customer feedback 16',
      order: 16,
    ),
    FeedbackItem(
      id: 'fb-17',
      imagePath: AppAssets.feedbackImages[16],
      alt: 'Customer feedback 17',
      order: 17,
    ),
    FeedbackItem(
      id: 'fb-18',
      imagePath: AppAssets.feedbackImages[17],
      alt: 'Customer feedback 18',
      order: 18,
    ),
    FeedbackItem(
      id: 'fb-19',
      imagePath: AppAssets.feedbackImages[18],
      alt: 'Customer feedback 19',
      order: 19,
    ),
    FeedbackItem(
      id: 'fb-20',
      imagePath: AppAssets.feedbackImages[19],
      alt: 'Customer feedback 20',
      order: 20,
    ),
  ];

  static const List<CouponModel> coupons = [
    CouponModel(
      code: 'HANSHI10',
      description: '10% off on your ByHanshi order',
      discountPercent: 10,
      minOrderInr: 299,
    ),
    CouponModel(
      code: 'WELCOME100',
      description: 'Flat ₹100 off on orders ₹599+',
      flatDiscountInr: 100,
      minOrderInr: 599,
    ),
    CouponModel(
      code: 'FESTIVE15',
      description: '15% off on orders ₹999+',
      discountPercent: 15,
      minOrderInr: 999,
    ),
  ];

  static final List<AddressModel> demoAddresses = [
    const AddressModel(
      id: 'addr-1',
      label: 'Home',
      fullName: 'Hanshika Reddy',
      phone: '9014551125',
      line1: 'Flat 302, Blossom Residency, Road No. 12',
      line2: 'Banjara Hills',
      city: 'Hyderabad',
      state: 'Telangana',
      pincode: '500034',
      isDefault: true,
    ),
  ];

  static final List<OrderModel> demoOrders = [
    OrderModel(
      id: 'ord-1001',
      orderNumber: 'BH-2026-1042',
      createdAt: DateTime(2026, 12, 16, 14, 30),
      status: OrderStatus.transit,
      items: const [
        OrderItem(
          productId: 'cute-cat-family-ceramic-showpiece',
          slug: 'cute-cat-family-ceramic-showpiece',
          title: 'Cute Cat Family Ceramic Showpiece',
          imagePath: AppAssets.prodCatFamily1,
          unitPriceInr: 699,
          quantity: 1,
        ),
        OrderItem(
          productId: 'blue-bow-charm-ceramic-mug',
          slug: 'blue-bow-charm-ceramic-mug',
          title: 'Blue Bow Charm Ceramic Mug',
          variantLabel: 'Single Mug (320 ml)',
          imagePath: AppAssets.prodBlueBow1,
          unitPriceInr: 249,
          quantity: 2,
        ),
      ],
      subtotalInr: 1197,
      discountInr: 0,
      shippingInr: 0,
      totalInr: 1197,
      paymentMethod: 'UPI (PhonePe / GPay / Paytm)',
      paymentPaid: true,
      shippingAddress: demoAddresses.first,
      note: 'Please bubble-wrap the cat showpiece extra carefully.',
      tracking: [
        ShipmentTracking(
          carrier: 'Delhivery Express',
          trackingNumber: 'DLV9912485012',
          statusNote: 'In transit · Arrived at Hyderabad Hub',
          updatedAt: DateTime(2026, 12, 18, 9, 15),
        ),
      ],
    ),
  ];

  static const Map<String, CmsPage> cmsPages = {
    'our-story': CmsPage(
      slug: 'our-story',
      eyebrow: 'OUR STORY',
      title: 'Her Home, Her Way.',
      content:
          'ByHanshi began with a simple belief: the objects you reach for every morning—your tea mug, the jar holding your everyday spices, the bowl on your dining table—should carry quiet joy and thoughtful beauty.\n\nEach collection is carefully curated and quality-checked in small batches so every home across India can celebrate warm, expressive everyday living without compromise.\n\nFrom whimsical ceramic mugs and festive holiday cutlery to heirloom-inspired platters and signature showpieces, thank you for making ByHanshi a little part of your home.',
    ),
    'upcoming-collection': CmsPage(
      slug: 'upcoming-collection',
      eyebrow: 'COMING SOON',
      title: 'Upcoming Collection',
      content:
          'A quiet preview of our upcoming small-batch ceramic drops. Tap any preview below to save it to your favourites or message us on WhatsApp for early pre-booking.',
    ),
    'shipping': CmsPage(
      slug: 'shipping',
      eyebrow: 'DELIVERY & PACKAGING',
      title: 'Shipping Policy',
      content:
          '• Free Shipping Across India on all orders of ₹999 and above.\n• Orders below ₹999 carry a flat ₹79 protective-packaging & courier fee.\n• Dispatch Time: All in-stock orders are inspected, bubble-cushioned, and dispatched within 24–48 business hours.\n• Estimated Delivery: 3–6 business days across metro cities and 5–8 business days across rest of India.\n• Live tracking links are shared on your Account Orders page and via WhatsApp/email once shipped.',
    ),
    'returns': CmsPage(
      slug: 'returns',
      eyebrow: 'CARE & ASSURANCE',
      title: 'Returns & Refund Policy',
      content:
          'Because ceramics are delicate, every ByHanshi parcel is wrapped in multi-layer protective cushioning.\n\n• Transit Damage Replacement: If any item arrives chipped or broken, please record a quick unboxing video and share photos on WhatsApp (7013271125) or email (byhanshi@gmail.com) within 48 hours of delivery. We will dispatch a free replacement or issue a full refund immediately.\n• Easy Returns: Unused items in original packaging can be requested for return within 7 days of delivery.\n• Support Hours: Monday–Saturday, 10 AM–7 PM IST (Sunday closed).',
    ),
    'terms': CmsPage(
      slug: 'terms',
      eyebrow: 'STORE POLICIES',
      title: 'Terms & Conditions',
      content:
          'Welcome to ByHanshi. By browsing or placing an order through our store, you agree to the following terms:\n\n1. All prices are listed in Indian Rupees (INR ₹) inclusive of applicable taxes.\n2. Small-batch handcrafted ceramics may show subtle natural glaze variations that make each piece unique.\n3. Orders may be modified or cancelled prior to dispatch by contacting customer support at 9014551125 or byhanshi@gmail.com.\n4. Bulk & corporate gift orders follow custom dispatch timelines confirmed over email/WhatsApp.',
    ),
    'privacy': CmsPage(
      slug: 'privacy',
      eyebrow: 'YOUR DATA & TRUST',
      title: 'Privacy Policy',
      content:
          'ByHanshi respects your privacy and collects only the details needed to deliver your orders, maintain your wishlist and address book, and provide customer support.\n\n• Your phone number and shipping details are used strictly for OTP authentication, courier delivery updates, and WhatsApp order assistance.\n• Payments are processed securely through encrypted UPI/card payment partners; ByHanshi never stores card numbers.\n• To request deletion of your account data, email byhanshi@gmail.com.',
    ),
  };
}
