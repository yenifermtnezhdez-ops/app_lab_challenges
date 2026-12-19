/// Returns a Spanish display label for a DummyJSON category slug.
String displayCategoryName(String category) {
  const labels = {
    'beauty': 'Belleza',
    'fragrances': 'Fragancias',
    'furniture': 'Muebles',
    'groceries': 'Despensa',
    'home-decoration': 'Decoración',
    'kitchen-accessories': 'Cocina',
    'laptops': 'Laptops',
    'mens-shirts': 'Ropa de hombre',
    'mens-shoes': 'Calzado de hombre',
    'mens-watches': 'Relojes de hombre',
    'mobile-accessories': 'Accesorios móviles',
    'motorcycle': 'Motocicletas',
    'skin-care': 'Cuidado de la piel',
    'smartphones': 'Celulares',
    'sports-accessories': 'Deportes',
    'sunglasses': 'Lentes de sol',
    'tablets': 'Tablets',
    'tops': 'Blusas y tops',
    'vehicle': 'Vehículos',
    'womens-bags': 'Bolsas',
    'womens-dresses': 'Vestidos',
    'womens-jewellery': 'Joyería',
    'womens-shoes': 'Calzado de mujer',
    'womens-watches': 'Relojes de mujer',
  };

  return labels[category] ??
      category
          .split('-')
          .map(
            (word) => word.isEmpty
                ? word
                : '${word[0].toUpperCase()}${word.substring(1)}',
          )
          .join(' ');
}
