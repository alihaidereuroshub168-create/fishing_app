// Tiny i18n helpers. Language comes from the Accept-Language header:
// "fr..." -> French, anything else -> English.

export function langOf(req) {
  const header = String(req.headers['accept-language'] || '').toLowerCase();
  return header.startsWith('fr') ? 'fr' : 'en';
}

/// Picks the message for the request language.
export function t(req, en, fr) {
  return langOf(req) === 'fr' ? fr : en;
}

function pickName(row, lang) {
  if (lang === 'fr') return row.name_fr || row.name_en || row.name;
  return row.name_en || row.name;
}

/// Product JSON in the request language.
export function productOut(row, lang) {
  return {
    id: row.id,
    name: pickName(row, lang),
    unit: row.unit,
    category: row.category,
    type: row.type,
  };
}

/// Local (branch) JSON in the request language.
export function localOut(row, lang) {
  return { id: String(row.id), name: pickName(row, lang) };
}
