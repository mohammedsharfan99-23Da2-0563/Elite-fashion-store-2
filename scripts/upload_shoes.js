const admin = require('firebase-admin');
const path = require('path');

const serviceAccountPath = path.join(__dirname, '../fashion-store-app-d83b9-firebase-adminsdk-fbsvc-ddbf8a099f.json');
console.log(`Using service account: ${serviceAccountPath}`);

admin.initializeApp({
  credential: admin.credential.cert(require(serviceAccountPath))
});

const db = admin.firestore();

const shoeProducts = [
  {
    id: 'trendy_streetwear_sneakers',
    name: 'Trendy Streetwear Sneakers',
    price: 85.00,
    category: 'Shoes',
    sizes: ['US 7', 'US 8', 'US 9', 'US 10', 'US 11'],
    imageUrl: 'https://images.pexels.com/photos/36463721/pexels-photo-36463721.jpeg?auto=compress&cs=tinysrgb&w=800',
    description: 'Modern and trendy sneakers featuring a sleek design, perfect for everyday casual wear and streetwear styling.',
    rating: 4.5,
    colors: ['Black', 'White', 'Grey'],
    isFeatured: true,
    inStock: true,
  },
  {
    id: 'cute_pink_casual_trainers',
    name: 'Cute Pink Casual Trainers',
    price: 60.00,
    category: 'Shoes',
    sizes: ['US 5', 'US 6', 'US 7', 'US 8', 'US 9'],
    imageUrl: 'https://images.pexels.com/photos/27180558/pexels-photo-27180558.jpeg?auto=compress&cs=tinysrgb&w=800',
    description: 'Adorable pink casual trainers that add a bright pop of color and all-day comfort to any playful outfit.',
    rating: 4.3,
    colors: ['Pink'],
    isFeatured: false,
    inStock: true,
  },
  {
    id: 'classic_everyday_lace_ups',
    name: 'Classic Everyday Lace-Ups',
    price: 75.00,
    category: 'Shoes',
    sizes: ['US 7', 'US 8', 'US 9', 'US 10'],
    imageUrl: 'https://images.pexels.com/photos/24196271/pexels-photo-24196271.jpeg?auto=compress&cs=tinysrgb&w=800',
    description: 'Versatile lace-up shoes built with quality materials, blending durability with effortless everyday style.',
    rating: 4.2,
    colors: ['White', 'Beige'],
    isFeatured: false,
    inStock: false,
  },
  {
    id: 'rugged_black_leather_boots',
    name: 'Rugged Black Leather Boots',
    price: 130.00,
    category: 'Shoes',
    sizes: ['US 8', 'US 9', 'US 10', 'US 11', 'US 12'],
    imageUrl: 'https://images.pexels.com/photos/389696/pexels-photo-389696.jpeg?auto=compress&cs=tinysrgb&w=800',
    description: 'Heavy-duty black leather boots offering exceptional durability, secure lacing, and a bold, rugged aesthetic.',
    rating: 4.7,
    colors: ['Black'],
    isFeatured: true,
    inStock: true,
  },
  {
    id: 'chunky_sole_platform_loafers',
    name: 'Chunky Sole Platform Loafers',
    price: 95.00,
    category: 'Shoes',
    sizes: ['US 6', 'US 7', 'US 8', 'US 9', 'US 10'],
    imageUrl: 'https://images.pexels.com/photos/17577101/pexels-photo-17577101.jpeg?auto=compress&cs=tinysrgb&w=800',
    description: 'Contemporary loafers featuring a trendy thick rubber sole, providing elevated height and a strong modern appeal.',
    rating: 4.4,
    colors: ['Black', 'Brown', 'Beige'],
    isFeatured: false,
    inStock: true,
  },
];

async function run() {
  const collectionRef = db.collection('products');

  const snapshotBefore = await collectionRef.get();
  console.log(`\nCurrent products in Firestore: ${snapshotBefore.size}`);
  console.log('\nUploading shoe products...\n');

  let success = 0;
  let failed = 0;

  for (const product of shoeProducts) {
    try {
      await collectionRef.doc(product.id).set({
        name: product.name,
        price: Number(product.price),
        category: product.category,
        imageUrl: product.imageUrl,
        description: product.description,
        rating: Number(product.rating),
        sizes: product.sizes,
        colors: product.colors,
        isFeatured: Boolean(product.isFeatured),
        inStock: Boolean(product.inStock),
        createdAt: admin.firestore.FieldValue.serverTimestamp(),
      });
      console.log(`✅ Uploaded: "${product.name}" — ID: "${product.id}"`);
      success++;
    } catch (e) {
      console.error(`❌ Failed: "${product.name}" — ${e.message}`);
      failed++;
    }
  }

  const snapshotAfter = await collectionRef.get();
  console.log(`\n📊 Summary: ${success} uploaded, ${failed} failed`);
  console.log(`🗂️  Total products in Firestore now: ${snapshotAfter.size}`);
}

run()
  .then(() => { console.log('\n✔ Script finished.'); process.exit(0); })
  .catch((err) => { console.error('\n✘ Script error:', err); process.exit(1); });
