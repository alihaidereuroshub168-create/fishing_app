import '../models/product.dart';

/// Mock catalog products from the prototype (PRD section 6).
const List<Product> mockProducts = [
  Product(
    id: '1',
    name: 'Pulpo Entero Crudo',
    unit: 'Kg',
    category: 'frescos',
    type: 'mariscos',
  ),
  Product(
    id: '2',
    name: 'Medallón de Atún',
    unit: 'Doc',
    category: 'frescos',
    type: 'pescados',
  ),
  Product(
    id: '3',
    name: 'Langostinos Jumbo',
    unit: 'Kg',
    category: 'frescos',
    type: 'mariscos',
  ),
  Product(
    id: '4',
    name: 'Chita Entera',
    unit: 'Und',
    category: 'frescos',
    type: 'pescados',
  ),
  Product(
    id: '5',
    name: 'Langostinos Medianos',
    unit: 'Kg',
    category: 'frescos',
    type: 'mariscos',
  ),
  Product(
    id: '6',
    name: 'Langostinos Jumbo',
    unit: 'Kg',
    category: 'congelados',
    type: 'mariscos',
  ),
  Product(
    id: '7',
    name: 'Langostinos Medianos',
    unit: 'Kg',
    category: 'congelados',
    type: 'mariscos',
  ),
  Product(
    id: '8',
    name: 'ALMEJAS EN MEDIA CONCHA',
    unit: 'KG',
    category: 'frescos',
    type: 'mariscos',
  ),
  Product(
    id: '9',
    name: 'ATUN ENTERO CON CABEZA',
    unit: 'KG',
    category: 'frescos',
    type: 'pescados',
  ),
  Product(
    id: '10',
    name: 'BONITO ENTERO FRESCO',
    unit: 'KG',
    category: 'frescos',
    type: 'pescados',
  ),
];

/// Mock favorites from the prototype.
const List<Product> mockFavoriteProducts = [
  Product(
    id: '101',
    name: 'Langostino Jumbo',
    unit: 'Kg',
    category: 'frescos',
    type: 'mariscos',
  ),
  Product(
    id: '102',
    name: 'Conchas de Abanico',
    unit: 'Doc',
    category: 'frescos',
    type: 'mariscos',
  ),
];

/// Text shown under each favorite in the prototype.
const String favoriteSubtitle = 'In et eros eget lectus lobortis viverra.';
