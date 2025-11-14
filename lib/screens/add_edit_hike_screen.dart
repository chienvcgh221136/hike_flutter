import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/hike.dart';
import '../viewmodels/add_edit_hike_viewmodel.dart';

class AddEditHikeScreen extends StatelessWidget {
  final Hike? hike;
  const AddEditHikeScreen({super.key, this.hike});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => AddEditHikeViewModel(hike: hike),
      child: Consumer<AddEditHikeViewModel>(
        builder: (context, viewModel, child) {
          final formKey = GlobalKey<FormState>();
          return Scaffold(
            appBar: AppBar(
              title: Text(viewModel.appBarTitle!),
            ),
            body: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Form(
                key: formKey,
                child: ListView(
                  children: [
                    TextFormField(
                      controller: viewModel.nameController,
                      decoration: const InputDecoration(labelText: 'Name of hike *'),
                      validator: (value) => (value == null || value.isEmpty) ? 'Please enter a name' : null,
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: viewModel.locationController,
                      decoration: const InputDecoration(labelText: 'Location *'),
                      validator: (value) => (value == null || value.isEmpty) ? 'Please enter a location' : null,
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: viewModel.dateController,
                      decoration: const InputDecoration(
                        labelText: 'Date of hike *',
                        suffixIcon: Icon(Icons.calendar_today),
                      ),
                      readOnly: true,
                      onTap: () => viewModel.selectDate(context),
                      validator: (value) => (value == null || value.isEmpty) ? 'Please select a date' : null,
                    ),
                    const SizedBox(height: 12),
                    SwitchListTile(
                      title: const Text('Parking available *'),
                      value: viewModel.parkingAvailable,
                      onChanged: (bool value) {
                        viewModel.parkingAvailable = value;
                      },
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: viewModel.lengthController,
                      decoration: const InputDecoration(labelText: 'Length of hike (km) *'),
                      keyboardType: TextInputType.number,
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Please enter the length';
                        }
                        if (double.tryParse(value) == null) {
                          return 'Please enter a valid number';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 12),
                    DropdownButtonFormField<String>(
                      value: viewModel.difficulty,
                      decoration: const InputDecoration(labelText: 'Level of difficulty *'),
                      items: ['Easy', 'Medium', 'Hard', 'Expert']
                          .map((label) => DropdownMenuItem(child: Text(label), value: label))
                          .toList(),
                      onChanged: (value) {
                        viewModel.difficulty = value!;
                      },
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: viewModel.descriptionController,
                      decoration: const InputDecoration(labelText: 'Description (Optional)'),
                      maxLines: 3,
                    ),
                    const SizedBox(height: 12),
                    DropdownButtonFormField<String>(
                      value: viewModel.trailType,
                      decoration: const InputDecoration(labelText: 'Trail Type *'),
                      items: ['Loop', 'Out-and-Back', 'Point-to-Point']
                          .map((label) => DropdownMenuItem(child: Text(label), value: label))
                          .toList(),
                      onChanged: (value) {
                        viewModel.trailType = value!;
                      },
                    ),
                    const SizedBox(height: 12),
                    DropdownButtonFormField<String>(
                      value: viewModel.companions,
                      decoration: const InputDecoration(labelText: 'Companions *'),
                      items: ['Solo', 'Group', 'With Dog', 'Family']
                          .map((label) => DropdownMenuItem(child: Text(label), value: label))
                          .toList(),
                      onChanged: (value) {
                        viewModel.companions = value!;
                      },
                    ),
                    const SizedBox(height: 20),
                    ElevatedButton(
                      onPressed: () async {
                        final result = await viewModel.saveHike(formKey);
                        if (result != null) {
                          Navigator.pop(context, result); // Pop with a result indicating success
                        }
                      },
                      child: const Text('Save Hike'),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
