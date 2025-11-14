import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../helpers/database_helper.dart';
import '../models/hike.dart';

class AddEditHikeViewModel extends ChangeNotifier {
  final DatabaseHelper _dbHelper = DatabaseHelper();
  late Hike? _initialHike;

  late TextEditingController nameController;
  late TextEditingController locationController;
  late TextEditingController dateController;
  late TextEditingController lengthController;
  late TextEditingController descriptionController;

  bool _parkingAvailable = false;
  bool get parkingAvailable => _parkingAvailable;
  set parkingAvailable(bool value) {
    _parkingAvailable = value;
    notifyListeners();
  }

  String _difficulty = 'Easy';
  String get difficulty => _difficulty;
  set difficulty(String value) {
    _difficulty = value;
    notifyListeners();
  }

  String _trailType = 'Loop';
  String get trailType => _trailType;
  set trailType(String value) {
    _trailType = value;
    notifyListeners();
  }

  String _companions = 'Solo';
  String get companions => _companions;
  set companions(String value) {
    _companions = value;
    notifyListeners();
  }
  
  String? get appBarTitle => _initialHike == null ? 'Add New Hike' : 'Edit Hike';

  AddEditHikeViewModel({Hike? hike}) {
    _initialHike = hike;
    nameController = TextEditingController(text: _initialHike?.name ?? '');
    locationController = TextEditingController(text: _initialHike?.location ?? '');
    dateController = TextEditingController(text: _initialHike?.date ?? '');
    lengthController = TextEditingController(text: _initialHike?.length.toString() ?? '');
    descriptionController = TextEditingController(text: _initialHike?.description ?? '');
    _parkingAvailable = _initialHike?.parkingAvailable ?? false;
    _difficulty = _initialHike?.difficulty ?? 'Easy';
    _trailType = _initialHike?.trailType ?? 'Loop';
    _companions = _initialHike?.companions ?? 'Solo';
  }

  Future<void> selectDate(BuildContext context) async {
    DateTime? picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(2000),
      lastDate: DateTime(2101),
    );
    if (picked != null) {
      dateController.text = DateFormat('yyyy-MM-dd').format(picked);
      notifyListeners();
    }
  }

  Future<String?> saveHike(GlobalKey<FormState> formKey) async {
    if (formKey.currentState!.validate()) {
      Hike hike = Hike(
        id: _initialHike?.id,
        name: nameController.text,
        location: locationController.text,
        date: dateController.text,
        parkingAvailable: _parkingAvailable,
        length: double.tryParse(lengthController.text) ?? 0.0,
        difficulty: _difficulty,
        description: descriptionController.text,
        trailType: _trailType,
        companions: _companions,
      );

      if (_initialHike == null) {
        await _dbHelper.insertHike(hike);
        return 'added';
      } else {
        await _dbHelper.updateHike(hike);
        return 'edited';
      }
    }
    return null;
  }
}
