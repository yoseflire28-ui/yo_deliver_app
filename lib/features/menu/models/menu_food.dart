part of '../../../app/app.dart';

class MenuFood {
  const MenuFood({
    required this.name,
    required this.category,
    required this.description,
    required this.price,
    required this.image,
    this.imageCredit,
    this.imageCreditUrl,
    this.rating = 4.7,
    this.badge,
    this.available = true,
    this.reviewCount = 0,
  });
  final String name;
  final String category;
  final String description;
  final int price;
  final String image;
  final String? imageCredit;
  final String? imageCreditUrl;
  final double rating;
  final String? badge;
  final bool available;
  final int reviewCount;
}

const _menuFoods = <MenuFood>[
  // ── Ethiopian Food ──────────────────────────────────────────────────────
  MenuFood(
    name: 'Special Beyaynet',
    category: 'Ethiopian Food',
    description:
        'A colorful platter of traditional vegetarian dishes and injera.',
    price: 285,
    image:
        'https://images.unsplash.com/photo-1585937421612-70a008356fbe?w=600&fit=crop&auto=format',
    badge: 'Popular',
    reviewCount: 238,
  ),
  MenuFood(
    name: 'Regular Beyaynet',
    category: 'Ethiopian Food',
    description: 'Classic Ethiopian vegetarian combo with fresh injera.',
    price: 180,
    image:
        'https://images.unsplash.com/photo-1541518763669-27fef04b14ea?w=600&fit=crop&auto=format',
  ),
  MenuFood(
    name: 'Special Tibs',
    category: 'Main Dishes',
    description:
        'Tender sautéed beef with onions, peppers and Ethiopian spices.',
    price: 420,
    image:
        'https://images.unsplash.com/photo-1544025162-d76694265947?w=600&fit=crop&auto=format',
    badge: 'Chef pick',
  ),
  MenuFood(
    name: 'Awaze Tibs',
    category: 'Main Dishes',
    description: 'Spiced beef tibs tossed in rich awaze sauce.',
    price: 390,
    image:
        'https://images.unsplash.com/photo-1555939594-58d7cb561ad1?w=600&fit=crop&auto=format',
  ),
  MenuFood(
    name: 'Kitfo',
    category: 'Ethiopian Food',
    description: 'Finely minced beef prepared Ethiopian style with mitmita.',
    price: 410,
    image:
        'https://images.unsplash.com/photo-1558030006-450675393462?w=600&fit=crop&auto=format',
  ),
  MenuFood(
    name: 'Special Kitfo',
    category: 'Ethiopian Food',
    description: 'Premium kitfo with ayib, gomen and house spices.',
    price: 480,
    image:
        'https://images.unsplash.com/photo-1529692236671-f1f6cf9683ba?w=600&fit=crop&auto=format',
    badge: 'Special',
    reviewCount: 186,
  ),
  MenuFood(
    name: 'Doro Wot',
    category: 'Ethiopian Food',
    description: 'Slow-cooked chicken in aromatic berbere sauce with egg.',
    price: 520,
    image:
        'https://images.unsplash.com/photo-1604908176997-125f25cc6f3d?w=600&fit=crop&auto=format',
    reviewCount: 164,
  ),
  MenuFood(
    name: 'Shiro',
    category: 'Ethiopian Food',
    description:
        'Smooth chickpea stew cooked with garlic and Ethiopian spices.',
    price: 170,
    image:
        'https://images.unsplash.com/photo-1546069901-ba9599a7e63c?w=600&fit=crop&auto=format',
  ),
  // ── Breakfast ───────────────────────────────────────────────────────────
  MenuFood(
    name: 'Firfir',
    category: 'Breakfast',
    description: 'Injera torn and simmered with spicy berbere sauce.',
    price: 195,
    image:
        'https://thumb.wikimedia.org/wikipedia/commons/thumb/b/b8/Firfir.JPG/960px-Firfir.JPG',
    imageCredit: 'Photo by Lelaw Wondimu · CC BY-SA 4.0',
    imageCreditUrl: 'https://commons.wikimedia.org/wiki/File:Firfir.JPG',
  ),
  MenuFood(
    name: 'Special Firfir',
    category: 'Breakfast',
    description: 'Firfir topped with fresh vegetables and house seasoning.',
    price: 250,
    image:
        'https://images.unsplash.com/photo-1540420773420-3366772f4999?w=600&fit=crop&auto=format',
  ),
  MenuFood(
    name: 'Chechebsa',
    category: 'Breakfast',
    description:
        'Warm flatbread tossed with spiced clarified butter and honey.',
    price: 220,
    image:
        'https://images.unsplash.com/photo-1509722747041-616f39b57569?w=600&fit=crop&auto=format',
  ),
  MenuFood(
    name: 'Enkulal Firfir',
    category: 'Breakfast',
    description: 'Firfir served with seasoned scrambled eggs.',
    price: 240,
    image:
        'https://images.unsplash.com/photo-1525351484163-7529414344d8?w=600&fit=crop&auto=format',
  ),
  // ── Ethiopian Specialties ────────────────────────────────────────────────
  MenuFood(
    name: 'Gored Gored',
    category: 'Ethiopian Food',
    description: 'Cubed raw beef served with mitmita and mustard.',
    price: 450,
    image:
        'https://images.unsplash.com/photo-1603048588665-791ca8aea617?w=600&fit=crop&auto=format',
  ),
  MenuFood(
    name: 'Dulet',
    category: 'Ethiopian Food',
    description: 'Traditional minced beef and offal seasoned with spices.',
    price: 360,
    image:
        'https://images.unsplash.com/photo-1547592180-85f173990554?w=600&fit=crop&auto=format',
  ),
  MenuFood(
    name: 'Bozena Shiro',
    category: 'Ethiopian Food',
    description: 'Shiro stew enriched with seasoned beef pieces.',
    price: 300,
    image:
        'https://images.unsplash.com/photo-1565557623262-b51c2513a641?w=600&fit=crop&auto=format',
  ),
  // ── Burgers ─────────────────────────────────────────────────────────────
  MenuFood(
    name: 'Beef Burger',
    category: 'Burgers',
    description: 'Juicy beef patty, lettuce, tomato and house sauce.',
    price: 340,
    image:
        'https://images.unsplash.com/photo-1568901346375-23c9450c58cd?w=600&fit=crop&auto=format',
  ),
  MenuFood(
    name: 'Chicken Burger',
    category: 'Burgers',
    description: 'Crispy chicken breast with fresh salad and sauce.',
    price: 320,
    image:
        'https://images.unsplash.com/photo-1606755962773-d324e0a13086?w=600&fit=crop&auto=format',
  ),
  MenuFood(
    name: 'Special Burger',
    category: 'Burgers',
    description: 'Double beef, cheese, egg and signature sauce.',
    price: 470,
    image:
        'https://images.unsplash.com/photo-1550547660-d9450f859349?w=600&fit=crop&auto=format',
    badge: 'Popular',
  ),
  // ── Pizza ────────────────────────────────────────────────────────────────
  MenuFood(
    name: 'Margherita Pizza',
    category: 'Pizza',
    description: 'Tomato, mozzarella and fresh herbs.',
    price: 380,
    image:
        'https://images.unsplash.com/photo-1513104890138-7c749659a591?w=600&fit=crop&auto=format',
  ),
  MenuFood(
    name: 'Chicken Pizza',
    category: 'Pizza',
    description: 'Chicken, peppers, onions and melted cheese.',
    price: 460,
    image:
        'https://images.unsplash.com/photo-1565299624946-b28f40a0ae38?w=600&fit=crop&auto=format',
  ),
  // ── Chicken & Snacks ─────────────────────────────────────────────────────
  MenuFood(
    name: 'Fried Chicken',
    category: 'Chicken',
    description: 'Crispy fried chicken served with house fries.',
    price: 390,
    image:
        'https://images.unsplash.com/photo-1562967914-608f82629710?w=600&fit=crop&auto=format',
  ),
  MenuFood(
    name: 'Chicken Sandwich',
    category: 'Snacks',
    description: 'Grilled chicken, vegetables and creamy sauce.',
    price: 280,
    image:
        'https://images.unsplash.com/photo-1553909489-cd47e0907980?w=600&fit=crop&auto=format',
  ),
  MenuFood(
    name: 'French Fries',
    category: 'Snacks',
    description: 'Golden fries with a light Ethiopian spice blend.',
    price: 160,
    image:
        'https://images.unsplash.com/photo-1573080496219-bb080dd4f877?w=600&fit=crop&auto=format',
  ),
  // ── Main Dishes ──────────────────────────────────────────────────────────
  MenuFood(
    name: 'Pasta',
    category: 'Main Dishes',
    description: 'Pasta with tomato sauce and grated cheese.',
    price: 260,
    image:
        'https://images.unsplash.com/photo-1473093295043-cdd812d0e601?w=600&fit=crop&auto=format',
  ),
  MenuFood(
    name: 'Special Pasta',
    category: 'Main Dishes',
    description: 'Creamy chicken pasta with vegetables and herbs.',
    price: 380,
    image:
        'https://images.unsplash.com/photo-1551183053-bf91a1d81141?w=600&fit=crop&auto=format',
    badge: '10% off',
  ),
  MenuFood(
    name: 'Grilled Fish',
    category: 'Main Dishes',
    description: 'Char-grilled fish served with lemon and seasoned vegetables.',
    price: 440,
    image:
        'https://images.unsplash.com/photo-1519708227418-c8fd9a32b7a2?w=600&fit=crop&auto=format',
  ),
  MenuFood(
    name: 'Rice with Vegetables',
    category: 'Main Dishes',
    description: 'Fragrant rice with sauteed vegetables and house seasoning.',
    price: 230,
    image:
        'https://images.unsplash.com/photo-1512058564366-18510be2db19?w=600&fit=crop&auto=format',
  ),
  // ── Drinks ───────────────────────────────────────────────────────────────
  MenuFood(
    name: 'Fresh Juice',
    category: 'Drinks',
    description: 'Seasonal fresh juice mixed to order.',
    price: 120,
    image:
        'https://images.unsplash.com/photo-1600271886742-f049cd451bba?w=600&fit=crop&auto=format',
  ),
  MenuFood(
    name: 'Mango Juice',
    category: 'Drinks',
    description: 'Fresh mango blended smooth and chilled.',
    price: 140,
    image:
        'https://images.unsplash.com/photo-1623065422902-30a2d299bbe4?w=600&fit=crop&auto=format',
  ),
  MenuFood(
    name: 'Avocado Juice',
    category: 'Drinks',
    description: 'Creamy avocado juice with milk.',
    price: 150,
    image:
        'https://images.unsplash.com/photo-1553279768-865429fa0078?w=600&fit=crop&auto=format',
  ),
  MenuFood(
    name: 'Macchiato',
    category: 'Drinks',
    description: 'Traditional Ethiopian macchiato.',
    price: 65,
    image:
        'https://images.unsplash.com/photo-1572442388796-11668a67e53d?w=600&fit=crop&auto=format',
  ),
  MenuFood(
    name: 'Tea',
    category: 'Drinks',
    description: 'Freshly brewed Ethiopian tea.',
    price: 45,
    image:
        'https://images.unsplash.com/photo-1576092762791-dd9e2220abd1?w=600&fit=crop&auto=format',
  ),
  // ── Desserts ─────────────────────────────────────────────────────────────
  MenuFood(
    name: 'Baklava',
    category: 'Desserts',
    description:
        'Crispy golden layered pastry filled with spiced walnuts and pure honey.',
    price: 150,
    image:
        'https://images.unsplash.com/photo-1519676867240-f03562e64548?w=600&fit=crop&auto=format',
    badge: 'Sweet',
    reviewCount: 94,
  ),
  MenuFood(
    name: 'Chocolate Fudge Cake',
    category: 'Desserts',
    description:
        'Rich dark chocolate cake layered with velvety smooth fudge ganache.',
    price: 180,
    image:
        'https://images.unsplash.com/photo-1578985545062-69928b1d9587?w=600&fit=crop&auto=format',
    reviewCount: 112,
  ),
];
