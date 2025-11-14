import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/hike.dart';
import '../viewmodels/hike_list_viewmodel.dart';
import 'add_edit_hike_screen.dart';
import 'hike_detail_screen.dart';

class HikeListScreen extends StatelessWidget {
  const HikeListScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => HikeListViewModel(),
      child: Consumer<HikeListViewModel>(
        builder: (context, viewModel, child) {
          return Scaffold(
            appBar: AppBar(
              title: const Text('My Hikes'),
              actions: [
                IconButton(
                  icon: const Icon(Icons.delete_sweep),
                  onPressed: () => _showDeleteAllConfirmationDialog(context, viewModel),
                ),
              ],
            ),
            body: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                children: [
                  TextField(
                    decoration: InputDecoration(
                      labelText: 'Search Hikes...',
                      prefixIcon: const Icon(Icons.search),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    onChanged: (query) {
                      viewModel.searchHikes(query);
                    },
                  ),
                  const SizedBox(height: 16),
                  Expanded(
                    child: viewModel.hikes.isEmpty
                        ? const Center(child: Text('No hikes found. Add one!'))
                        : ListView.builder(
                            itemCount: viewModel.hikes.length,
                            itemBuilder: (context, index) {
                              final hike = viewModel.hikes[index];
                              return Card(
                                margin: const EdgeInsets.symmetric(vertical: 8),
                                child: ListTile(
                                  title: Text(hike.name, style: const TextStyle(fontWeight: FontWeight.bold)),
                                  subtitle: Text(hike.location),
                                  trailing: Text('${hike.length} km'),
                                  onTap: () async {
                                    final result = await Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                        builder: (context) => HikeDetailScreen(hike: hike),
                                      ),
                                    );
                                    if (result != null) {
                                      if (result == true) {
                                        ScaffoldMessenger.of(context)
                                          ..removeCurrentSnackBar()
                                          ..showSnackBar(const SnackBar(content: Text('Hike deleted')));
                                      } else if (result == 'edited') {
                                        ScaffoldMessenger.of(context)
                                          ..removeCurrentSnackBar()
                                          ..showSnackBar(const SnackBar(content: Text('Hike updated successfully')));
                                      }
                                    }
                                    viewModel.loadHikes();
                                  },
                                ),
                              );
                            },
                          ),
                  ),
                ],
              ),
            ),
            floatingActionButton: FloatingActionButton(
              onPressed: () async {
                final result = await Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => const AddEditHikeScreen()),
                );
                if (result == 'added') {
                  ScaffoldMessenger.of(context)
                    ..removeCurrentSnackBar()
                    ..showSnackBar(const SnackBar(content: Text('Hike added successfully')));
                }
                viewModel.loadHikes();
              },
              child: const Icon(Icons.add),
            ),
          );
        },
      ),
    );
  }

  void _showDeleteAllConfirmationDialog(BuildContext context, HikeListViewModel viewModel) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Confirm'),
          content: const Text('Are you sure you want to delete ALL hikes? This action cannot be undone.'),
          actions: [
            TextButton(
              child: const Text('Cancel'),
              onPressed: () => Navigator.of(context).pop(),
            ),
            TextButton(
              child: const Text('Delete All', style: TextStyle(color: Colors.red)),
              onPressed: () async {
                await viewModel.deleteAllHikes();
                if (!context.mounted) return;
                Navigator.of(context).pop();
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('All hikes deleted')),
                );
              },
            ),
          ],
        );
      },
    );
  }
}
