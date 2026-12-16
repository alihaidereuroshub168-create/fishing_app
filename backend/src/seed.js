// Seed data. Products/locals carry English and French names too.
// Spanish `name` stays as the base value.

export const products = [
  {
    id: '1',
    name: 'Pulpo Entero Crudo',
    nameEn: 'Whole Raw Octopus',
    nameFr: 'Poulpe entier cru',
    unit: 'Kg',
    category: 'frescos',
    type: 'mariscos',
  },
  {
    id: '2',
    name: 'Medallón de Atún',
    nameEn: 'Tuna Medallion',
    nameFr: 'Médaillon de thon',
    unit: 'Doc',
    category: 'frescos',
    type: 'pescados',
  },
  {
    id: '3',
    name: 'Langostinos Jumbo',
    nameEn: 'Jumbo Prawns',
    nameFr: 'Crevettes géantes',
    unit: 'Kg',
    category: 'frescos',
    type: 'mariscos',
  },
  {
    id: '4',
    name: 'Chita Entera',
    nameEn: 'Whole Chita Fish',
    nameFr: 'Chita entière',
    unit: 'Und',
    category: 'frescos',
    type: 'pescados',
  },
  {
    id: '5',
    name: 'Langostinos Medianos',
    nameEn: 'Medium Prawns',
    nameFr: 'Crevettes moyennes',
    unit: 'Kg',
    category: 'frescos',
    type: 'mariscos',
  },
  {
    id: '6',
    name: 'Langostinos Jumbo',
    nameEn: 'Jumbo Prawns',
    nameFr: 'Crevettes géantes',
    unit: 'Kg',
    category: 'congelados',
    type: 'mariscos',
  },
  {
    id: '7',
    name: 'Langostinos Medianos',
    nameEn: 'Medium Prawns',
    nameFr: 'Crevettes moyennes',
    unit: 'Kg',
    category: 'congelados',
    type: 'mariscos',
  },
  {
    id: '8',
    name: 'ALMEJAS EN MEDIA CONCHA',
    nameEn: 'Clams on the Half Shell',
    nameFr: 'Palourdes en coquille',
    unit: 'KG',
    category: 'frescos',
    type: 'mariscos',
  },
  {
    id: '9',
    name: 'ATUN ENTERO CON CABEZA',
    nameEn: 'Whole Tuna with Head',
    nameFr: 'Thon entier avec tête',
    unit: 'KG',
    category: 'frescos',
    type: 'pescados',
  },
  {
    id: '10',
    name: 'BONITO ENTERO FRESCO',
    nameEn: 'Whole Fresh Bonito',
    nameFr: 'Bonito entier frais',
    unit: 'KG',
    category: 'frescos',
    type: 'pescados',
  },
  {
    id: '101',
    name: 'Langostino Jumbo',
    nameEn: 'Jumbo Prawn',
    nameFr: 'Crevette géante',
    unit: 'Kg',
    category: 'frescos',
    type: 'mariscos',
  },
  {
    id: '102',
    name: 'Conchas de Abanico',
    nameEn: 'Scallops',
    nameFr: 'Coquilles Saint-Jacques',
    unit: 'Doc',
    category: 'frescos',
    type: 'mariscos',
  },
];

export const locals = [
  { id: 1, name: 'Sede Principal', nameEn: 'Main Branch', nameFr: 'Agence principale' },
  { id: 2, name: 'Sede Norte', nameEn: 'North Branch', nameFr: 'Agence Nord' },
  { id: 3, name: 'Sede Sur', nameEn: 'South Branch', nameFr: 'Agence Sud' },
];

export const timeSlots = [
  { id: 1, label: '08:00 - 10:00' },
  { id: 2, label: '10:00 - 12:00' },
  { id: 3, label: '14:00 - 16:00' },
  { id: 4, label: '16:00 - 18:00' },
];

// Default favorite products from the prototype.
export const defaultFavorites = ['101', '102'];
