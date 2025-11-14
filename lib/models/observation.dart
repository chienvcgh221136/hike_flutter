class Observation {
  int? id;
  int hikeId; 
  String observation;
  String time;
  String? comments; 

  Observation({
    this.id,
    required this.hikeId,
    required this.observation,
    required this.time,
    this.comments,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'hikeId': hikeId,
      'observation': observation,
      'time': time,
      'comments': comments,
    };
  }

  factory Observation.fromMap(Map<String, dynamic> map) {
    return Observation(
      id: map['id'],
      hikeId: map['hikeId'],
      observation: map['observation'],
      time: map['time'],
      comments: map['comments'],
    );
  }
}