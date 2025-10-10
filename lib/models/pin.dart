class Pin {
  int? reference;
  String setName;
  String pin;
  int stock;
  int received;
  int sold;
  double price;
  Map<double, int> soldByDiscount = {}; // Ejemplo: {0.1: 2, 0.3: 1}

  Pin({
    required this.reference,
    required this.setName,
    required this.pin,
    required this.stock,
    required this.received,
    required this.sold,
    required this.price,
  });

  factory Pin.fromMap(Map<String, dynamic> map) {
    return Pin(
      reference: map['reference'],
      setName: map['set_name'],
      pin: map['pin'],
      stock: map['stock'],
      received: map['received'],
      sold: map['sold'],
      price: map['price'],
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'reference': reference,
      'set_name': setName,
      'pin': pin,
      'stock': stock,
      'received': received,
      'sold': sold,
      'price': price,
    };
  }
}
