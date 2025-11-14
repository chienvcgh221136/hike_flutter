class Hike {
  int? id;
  String name;
  String location;
  String date;
  bool parkingAvailable;
  double length;
  String difficulty;
  String? description; 
  String trailType;    
  String companions;  

  Hike({
    this.id,
    required this.name,
    required this.location,
    required this.date,
    required this.parkingAvailable,
    required this.length,
    required this.difficulty,
    this.description,
    required this.trailType,
    required this.companions,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'location': location,
      'date': date,
      'parkingAvailable': parkingAvailable ? 1 : 0, 
      'length': length,
      'difficulty': difficulty,
      'description': description,
      'trailType': trailType,
      'companions': companions,
    };
  }

  factory Hike.fromMap(Map<String, dynamic> map) {
    return Hike(
      id: map['id'],
      name: map['name'],
      location: map['location'],
      date: map['date'],
      parkingAvailable: map['parkingAvailable'] == 1,
      length: map['length'],
      difficulty: map['difficulty'],
      description: map['description'],
      trailType: map['trailType'],
      companions: map['companions'],
    );
  }
}