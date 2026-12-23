class UnitItem {
  const UnitItem({
    required this.id,
    required this.name,
    required this.symbol,
    required this.toBase,
  });

  final String id;
  final String name;
  final String symbol;
  final double toBase; // Multiply by toBase to convert to category base unit
}

class UnitCategory {
  const UnitCategory({
    required this.id,
    required this.name,
    required this.units,
    this.isTemperature = false,
    this.note,
  });

  final String id;
  final String name;
  final List<UnitItem> units;
  final bool isTemperature;
  final String? note;
}

const List<UnitCategory> kUnitCategories = [
  UnitCategory(
    id: 'currency',
    name: 'Moeda',
    note: 'Cotações de referência offline',
    units: [
      UnitItem(id: 'BRL', name: 'Real Brasileiro', symbol: 'R\$', toBase: 1.0),
      UnitItem(id: 'USD', name: 'Dólar Americano', symbol: 'US\$', toBase: 5.85),
      UnitItem(id: 'EUR', name: 'Euro', symbol: '€', toBase: 6.18),
      UnitItem(id: 'GBP', name: 'Libra Esterlina', symbol: '£', toBase: 7.36),
      UnitItem(id: 'ARS', name: 'Peso Argentino', symbol: 'ARS', toBase: 0.0056),
      UnitItem(id: 'JPY', name: 'Iene Japonês', symbol: '¥', toBase: 0.038),
      UnitItem(id: 'BTC', name: 'Bitcoin', symbol: '₿', toBase: 560000.0),
    ],
  ),
  UnitCategory(
    id: 'length',
    name: 'Distância',
    units: [
      UnitItem(id: 'mm', name: 'Milímetro', symbol: 'mm', toBase: 0.001),
      UnitItem(id: 'cm', name: 'Centímetro', symbol: 'cm', toBase: 0.01),
      UnitItem(id: 'm', name: 'Metro', symbol: 'm', toBase: 1.0),
      UnitItem(id: 'km', name: 'Quilômetro', symbol: 'km', toBase: 1000.0),
      UnitItem(id: 'in', name: 'Polegada', symbol: 'pol', toBase: 0.0254),
      UnitItem(id: 'ft', name: 'Pé', symbol: 'pé', toBase: 0.3048),
      UnitItem(id: 'yd', name: 'Jarda', symbol: 'jd', toBase: 0.9144),
      UnitItem(id: 'mi', name: 'Milha', symbol: 'mi', toBase: 1609.344),
    ],
  ),
  UnitCategory(
    id: 'mass',
    name: 'Peso',
    units: [
      UnitItem(id: 'mg', name: 'Miligrama', symbol: 'mg', toBase: 0.000001),
      UnitItem(id: 'g', name: 'Grama', symbol: 'g', toBase: 0.001),
      UnitItem(id: 'kg', name: 'Quilograma', symbol: 'kg', toBase: 1.0),
      UnitItem(id: 't', name: 'Tonelada', symbol: 't', toBase: 1000.0),
      UnitItem(id: 'oz', name: 'Onça', symbol: 'oz', toBase: 0.0283495),
      UnitItem(id: 'lb', name: 'Libra', symbol: 'lb', toBase: 0.45359237),
    ],
  ),
  UnitCategory(
    id: 'temp',
    name: 'Temp.',
    isTemperature: true,
    units: [
      UnitItem(id: 'C', name: 'Celsius', symbol: '°C', toBase: 1.0),
      UnitItem(id: 'F', name: 'Fahrenheit', symbol: '°F', toBase: 1.0),
      UnitItem(id: 'K', name: 'Kelvin', symbol: 'K', toBase: 1.0),
    ],
  ),
  UnitCategory(
    id: 'area',
    name: 'Área',
    units: [
      UnitItem(id: 'cm2', name: 'Centímetro²', symbol: 'cm²', toBase: 0.0001),
      UnitItem(id: 'm2', name: 'Metro²', symbol: 'm²', toBase: 1.0),
      UnitItem(id: 'ha', name: 'Hectare', symbol: 'ha', toBase: 10000.0),
      UnitItem(id: 'km2', name: 'Quilômetro²', symbol: 'km²', toBase: 1000000.0),
      UnitItem(id: 'ft2', name: 'Pé²', symbol: 'ft²', toBase: 0.09290304),
      UnitItem(id: 'ac', name: 'Acre', symbol: 'ac', toBase: 4046.8564),
    ],
  ),
  UnitCategory(
    id: 'volume',
    name: 'Volume',
    units: [
      UnitItem(id: 'ml', name: 'Mililitro', symbol: 'mL', toBase: 0.001),
      UnitItem(id: 'l', name: 'Litro', symbol: 'L', toBase: 1.0),
      UnitItem(id: 'm3', name: 'Metro³', symbol: 'm³', toBase: 1000.0),
      UnitItem(id: 'cup', name: 'Xícara', symbol: 'xíc', toBase: 0.24),
      UnitItem(id: 'floz', name: 'Onça fluida', symbol: 'fl oz', toBase: 0.0295735),
      UnitItem(id: 'gal', name: 'Galão (EUA)', symbol: 'gal', toBase: 3.7854118),
    ],
  ),
  UnitCategory(
    id: 'speed',
    name: 'Veloc.',
    units: [
      UnitItem(id: 'ms', name: 'Metros/seg', symbol: 'm/s', toBase: 1.0),
      UnitItem(id: 'kmh', name: 'Km/hora', symbol: 'km/h', toBase: 0.27777778),
      UnitItem(id: 'mph', name: 'Milhas/hora', symbol: 'mph', toBase: 0.44704),
      UnitItem(id: 'kn', name: 'Nó', symbol: 'kn', toBase: 0.51444444),
    ],
  ),
  UnitCategory(
    id: 'data',
    name: 'Dados',
    units: [
      UnitItem(id: 'B', name: 'Byte', symbol: 'B', toBase: 1.0),
      UnitItem(id: 'KB', name: 'Kilobyte', symbol: 'KB', toBase: 1024.0),
      UnitItem(id: 'MB', name: 'Megabyte', symbol: 'MB', toBase: 1048576.0),
      UnitItem(id: 'GB', name: 'Gigabyte', symbol: 'GB', toBase: 1073741824.0),
      UnitItem(id: 'TB', name: 'Terabyte', symbol: 'TB', toBase: 1099511627776.0),
    ],
  ),
  UnitCategory(
    id: 'time',
    name: 'Tempo',
    units: [
      UnitItem(id: 's', name: 'Segundo', symbol: 's', toBase: 1.0),
      UnitItem(id: 'min', name: 'Minuto', symbol: 'min', toBase: 60.0),
      UnitItem(id: 'h', name: 'Hora', symbol: 'h', toBase: 3600.0),
      UnitItem(id: 'd', name: 'Dia', symbol: 'dia', toBase: 86400.0),
      UnitItem(id: 'wk', name: 'Semana', symbol: 'sem', toBase: 604800.0),
    ],
  ),
];

double convertUnitValue({
  required UnitCategory category,
  required UnitItem from,
  required UnitItem to,
  required double value,
}) {
  if (from.id == to.id) return value;
  if (category.isTemperature) {
    final celsius = switch (from.id) {
      'C' => value,
      'F' => (value - 32.0) * 5.0 / 9.0,
      'K' => value - 273.15,
      _ => value,
    };
    return switch (to.id) {
      'C' => celsius,
      'F' => (celsius * 9.0 / 5.0) + 32.0,
      'K' => celsius + 273.15,
      _ => celsius,
    };
  }
  final base = value * from.toBase;
  return base / to.toBase;
}
