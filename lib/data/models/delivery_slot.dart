class Local {
  const Local({required this.id, required this.name});

  factory Local.fromJson(Map<String, dynamic> json) {
    return Local(id: json['id'].toString(), name: json['name'] as String);
  }

  final String id;
  final String name;
}

class TimeSlot {
  const TimeSlot({required this.id, required this.label});

  factory TimeSlot.fromJson(Map<String, dynamic> json) {
    return TimeSlot(id: json['id'].toString(), label: json['label'] as String);
  }

  final String id;
  final String label;
}
