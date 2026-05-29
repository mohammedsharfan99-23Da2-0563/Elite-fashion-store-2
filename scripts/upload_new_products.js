const admin = require('firebase-admin');
const path = require('path');

// Initialize Firebase Admin SDK using the local service account JSON file
const serviceAccountPath = path.join(__dirname, '../fashion-store-app-d83b9-firebase-adminsdk-fbsvc-ddbf8a099f.json');
console.log(`Using service account from: ${serviceAccountPath}`);

admin.initializeApp({
  credential: admin.credential.cert(require(serviceAccountPath))
});

const db = admin.firestore();

// Accessories list: 5 new items + 4 previous items, all categorized under "Accessories"
const newProducts = [
  {
    "id": "elegant_bridal_accessories_set",
    "name": "Elegant Bridal Accessories Set",
    "price": 120.00,
    "category": "Accessories",
    "imageUrl": "https://images.pexels.com/photos/35556925/pexels-photo-35556925.jpeg?auto=compress&cs=tinysrgb&w=800",
    "description": "A sophisticated collection of bridal accessories, perfect for adding the finishing touches to a wedding day look.",
    "rating": 4.8,
    "sizes": [],
    "colors": ["Silver", "Gold", "Rose Gold"],
    "isFeatured": false,
    "inStock": true
  },
  {
    "id": "rustic_wedding_jewelry_collection",
    "name": "Rustic Wedding Jewelry Collection",
    "price": 85.00,
    "category": "Accessories",
    "imageUrl": "https://images.pexels.com/photos/28948506/pexels-photo-28948506.jpeg?auto=compress&cs=tinysrgb&w=800",
    "description": "Beautifully crafted rustic jewelry pieces designed for a charming, bohemian-inspired wedding aesthetic.",
    "rating": 4.6,
    "sizes": [],
    "colors": ["Gold", "Bronze"],
    "isFeatured": false,
    "inStock": true
  },
  {
    "id": "elegant_shell_statement_bracelet",
    "name": "Elegant Shell Statement Bracelet",
    "price": 45.00,
    "category": "Accessories",
    "imageUrl": "https://images.pexels.com/photos/29579397/pexels-photo-29579397.jpeg?auto=compress&cs=tinysrgb&w=800",
    "description": "A stunning, nature-inspired bracelet featuring polished shell elements set in elegant metalwork.",
    "rating": 4.5,
    "sizes": [],
    "colors": ["Gold", "White"],
    "isFeatured": false,
    "inStock": true
  },
  {
    "id": "premium_gold_statement_jewelry",
    "name": "Premium Gold Statement Jewelry",
    "price": 150.00,
    "category": "Accessories",
    "imageUrl": "https://images.pexels.com/photos/29579372/pexels-photo-29579372.jpeg?auto=compress&cs=tinysrgb&w=800",
    "description": "High-end, elegant statement jewelry designed to elevate both evening wear and sophisticated daily outfits.",
    "rating": 4.9,
    "sizes": [],
    "colors": ["Gold"],
    "isFeatured": false,
    "inStock": false
  },
  {
    "id": "assorted_silver_drop_earrings",
    "name": "Assorted Silver Drop Earrings",
    "price": 35.00,
    "category": "Accessories",
    "imageUrl": "https://images.pexels.com/photos/7451619/pexels-photo-7451619.jpeg?auto=compress&cs=tinysrgb&w=800",
    "description": "A versatile collection of delicate silver earrings, ranging from simple hoops to intricate drop designs.",
    "rating": 4.4,
    "sizes": [],
    "colors": ["Silver"],
    "isFeatured": false,
    "inStock": true
  },
  {
    "id": "product4",
    "name": "Designer Leather Handbag",
    "price": 149.99,
    "category": "Accessories",
    "imageUrl": "https://images.unsplash.com/photo-1548036328-c9fa89d128fa?w=400&q=80",
    "description": "Genuine leather handbag with multiple compartments.",
    "rating": 4.8,
    "sizes": [],
    "colors": ["Brown", "Black", "Tan"],
    "isFeatured": true,
    "inStock": true
  },
  {
    "id": "product7",
    "name": "Aviator Sunglasses",
    "price": 49.99,
    "category": "Accessories",
    "imageUrl": "https://images.unsplash.com/photo-1511499767150-a48a237f0083?w=400&q=80",
    "description": "Classic aviator style sunglasses with UV400 protection.",
    "rating": 4.2,
    "sizes": [],
    "colors": ["Gold/Brown", "Silver/Black"],
    "isFeatured": false,
    "inStock": true
  },
  {
    "id": "product9",
    "name": "Minimalist Watch",
    "price": 79.99,
    "category": "Accessories",
    "imageUrl": "https://images.unsplash.com/photo-1524592094714-0f0654e20314?w=400&q=80",
    "description": "Sleek minimalist watch with genuine leather strap.",
    "rating": 4.7,
    "sizes": [],
    "colors": ["Brown/Silver", "Black/Silver"],
    "isFeatured": true,
    "inStock": true
  },
  {
    "id": "product13",
    "name": "Leather Belt",
    "price": 34.99,
    "category": "Accessories",
    "imageUrl": "https://images.unsplash.com/photo-1553062407-98eeb64c6a62?w=400&q=80",
    "description": "Genuine leather belt with classic buckle.",
    "rating": 4.6,
    "sizes": ["S", "M", "L"],
    "colors": ["Brown", "Black"],
    "isFeatured": false,
    "inStock": true
  }
];

async function run() {
  const collectionRef = db.collection('products');
  
  // Fetch existing product count
  const snapshotBefore = await collectionRef.get();
  console.log(`Current products in collection: ${snapshotBefore.size}`);

  console.log('\nUploading products...');
  for (const product of newProducts) {
    const docData = {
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
      createdAt: admin.firestore.FieldValue.serverTimestamp() // standard Firestore Timestamp
    };

    await collectionRef.doc(product.id).set(docData);
    console.log(`✅ Uploaded/Updated: "${product.name}" under category "${product.category}" with ID "${product.id}"`);
  }

  // Fetch final product count
  const snapshotAfter = await collectionRef.get();
  console.log(`\nSuccess! Total products in collection now: ${snapshotAfter.size}`);
}

run()
  .then(() => {
    console.log('Script execution finished successfully.');
    process.exit(0);
  })
  .catch((error) => {
    console.error('Script failed with error:', error);
    process.exit(1);
  });
