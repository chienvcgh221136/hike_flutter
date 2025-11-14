import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../helpers/database_helper.dart';
import '../models/hike.dart';
import '../models/observation.dart';
import 'add_edit_hike_screen.dart';

class HikeDetailScreen extends StatefulWidget {
  final Hike hike;
  const HikeDetailScreen({super.key, required this.hike});

  @override
  State<HikeDetailScreen> createState() => _HikeDetailScreenState();
}

class _HikeDetailScreenState extends State<HikeDetailScreen> {
  final DatabaseHelper _dbHelper = DatabaseHelper();
  late Future<List<Observation>> _observationsFuture;

  @override
  void initState() {
    super.initState();
    _refreshObservations();
  }

  void _refreshObservations() {
    setState(() {
      _observationsFuture = _dbHelper.getObservationsForHike(widget.hike.id!);
    });
  }

  void _deleteHike() async {
    await _dbHelper.deleteHike(widget.hike.id!);
    if (!mounted) return;
    Navigator.pop(context, true); // Pop with a result indicating deletion
  }

  void _showAddEditObservationDialog({Observation? observation}) {
    final _obsFormKey = GlobalKey<FormState>();
    final _obsController = TextEditingController(text: observation?.observation ?? '');
    final _commentsController = TextEditingController(text: observation?.comments ?? '');

    showDialog(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: Text(observation == null ? 'Add Observation' : 'Edit Observation'),
          content: Form(
            key: _obsFormKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextFormField(
                  controller: _obsController,
                  decoration: const InputDecoration(labelText: 'Observation *'),
                  validator: (value) => (value == null || value.isEmpty) ? 'Required' : null,
                ),
                TextFormField(
                  controller: _commentsController,
                  decoration: const InputDecoration(labelText: 'Comments (Optional)'),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () async {
                if (_obsFormKey.currentState!.validate()) {
                  final now = DateFormat('yyyy-MM-dd HH:mm:ss').format(DateTime.now());
                  final isNew = observation == null;
                  
                  if (isNew) {
                    Observation newObs = Observation(
                      hikeId: widget.hike.id!,
                      observation: _obsController.text,
                      time: now, 
                      comments: _commentsController.text,
                    );
                    await _dbHelper.insertObservation(newObs);
                  } else {
                    Observation updatedObs = Observation(
                      id: observation!.id,
                      hikeId: observation.hikeId,
                      observation: _obsController.text,
                      time: observation.time, 
                      comments: _commentsController.text,
                    );
                    await _dbHelper.updateObservation(updatedObs);
                  }
                  
                  Navigator.pop(dialogContext);
                  _refreshObservations();
                  
                  if (!mounted) return;
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text(isNew ? 'Observation added' : 'Observation updated')),
                  );
                }
              },
              child: const Text('Save'),
            ),
          ],
        );
      },
    );
  }

  void _deleteObservation(int id) async {
    await _dbHelper.deleteObservation(id);
    _refreshObservations();
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Observation deleted')),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.hike.name),
        actions: [
          IconButton(
            icon: const Icon(Icons.edit),
            onPressed: () async {
              final result = await Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => AddEditHikeScreen(hike: widget.hike),
                ),
              );
              if(result != null) {
                Navigator.pop(context, result);
              }
            },
          ),
          IconButton(
            icon: const Icon(Icons.delete),
            onPressed: () {
              showDialog(
                context: context,
                builder: (BuildContext context) {
                  return AlertDialog(
                    title: const Text('Confirm'),
                    content: Text('Are you sure you want to delete ${widget.hike.name}?'),
                    actions: [
                      TextButton(
                        child: const Text('Cancel'),
                        onPressed: () => Navigator.of(context).pop(),
                      ),
                      TextButton(
                        child: const Text('Delete', style: TextStyle(color: Colors.red)),
                        onPressed: () {
                          Navigator.of(context).pop(); // Close the dialog
                          _deleteHike(); // Then delete the hike and pop the screen
                        },
                      ),
                    ],
                  );
                },
              );
            },
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: ListView(
          children: [
            _buildDetailRow('Location:', widget.hike.location),
            _buildDetailRow('Date:', widget.hike.date),
            _buildDetailRow('Parking:', widget.hike.parkingAvailable ? 'Yes' : 'No'),
            _buildDetailRow('Length:', '${widget.hike.length} km'),
            _buildDetailRow('Difficulty:', widget.hike.difficulty),
            _buildDetailRow('Trail Type:', widget.hike.trailType),
            _buildDetailRow('Companions:', widget.hike.companions),
            if (widget.hike.description != null && widget.hike.description!.isNotEmpty)
              _buildDetailRow('Description:', widget.hike.description!),
            
            const Divider(height: 30, thickness: 1),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text('Observations', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                IconButton(
                  icon: const Icon(Icons.add_circle, color: Colors.green),
                  onPressed: () => _showAddEditObservationDialog(),
                ),
              ],
            ),
            
            FutureBuilder<List<Observation>>(
              future: _observationsFuture,
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
                  return const Center(child: Text('No observations yet.'));
                }

                final observations = snapshot.data!;
                return ListView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: observations.length,
                  itemBuilder: (context, index) {
                    final obs = observations[index];
                    return Card(
                      child: ListTile(
                        title: Text(obs.observation),
                        subtitle: Text('Time: ${obs.time}\nComments: ${obs.comments ?? 'N/A'}'),
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            IconButton(
                              icon: const Icon(Icons.edit, size: 20),
                              onPressed: () => _showAddEditObservationDialog(observation: obs),
                            ),
                            IconButton(
                              icon: const Icon(Icons.delete, size: 20, color: Colors.red),
                              onPressed: () => _deleteObservation(obs.id!),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDetailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('$label ', style: const TextStyle(fontWeight: FontWeight.bold)),
          Expanded(child: Text(value)),
        ],
      ),
    );
  }
}
