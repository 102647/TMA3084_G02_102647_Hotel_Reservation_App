import 'ai_assistant_page.dart';
import 'package:flutter/material.dart';
import 'service_service.dart';
import 'auth_service.dart';

class ServicePage extends StatefulWidget {
  const ServicePage({super.key});

  @override
  State<ServicePage> createState() => _ServicePageState();
}

class _ServicePageState extends State<ServicePage> {
  final ServiceService _serviceService = ServiceService();
  final AuthService _authService = AuthService();

  IconData _getIcon(String icon) {
    switch (icon) {
      case 'study':
        return Icons.menu_book;
      case 'laundry':
        return Icons.local_laundry_service;
      case 'printing':
        return Icons.print;
      default:
        return Icons.miscellaneous_services;
    }
  }

  Future<void> _showServiceDialog({
    String? serviceId,
    String? currentTitle,
    String? currentDescription,
    String? currentIcon,
  }) async {
    final formKey = GlobalKey<FormState>();
    final titleController = TextEditingController(text: currentTitle ?? '');
    final descriptionController =
        TextEditingController(text: currentDescription ?? '');

    String selectedIcon = currentIcon ?? 'study';

    await showDialog(
      context: context,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              title: Text(serviceId == null ? 'Add Service' : 'Edit Service'),
              content: Form(
                key: formKey,
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      TextFormField(
                        controller: titleController,
                        decoration: const InputDecoration(
                          labelText: 'Service Title',
                        ),
                        validator: (value) {
                          if (value == null || value.trim().isEmpty) {
                            return 'Please enter a title';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: descriptionController,
                        maxLines: 2,
                        decoration: const InputDecoration(
                          labelText: 'Description',
                        ),
                        validator: (value) {
                          if (value == null || value.trim().isEmpty) {
                            return 'Please enter a description';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 16),
                      DropdownButtonFormField<String>(
  initialValue: selectedIcon,
                        decoration: const InputDecoration(
                          labelText: 'Choose Icon',
                        ),
                        items: const [
                          DropdownMenuItem(
                            value: 'study',
                            child: Text('Study Room'),
                          ),
                          DropdownMenuItem(
                            value: 'laundry',
                            child: Text('Laundry'),
                          ),
                          DropdownMenuItem(
                            value: 'printing',
                            child: Text('Printing'),
                          ),
                        ],
                        onChanged: (value) {
                          if (value != null) {
                            setDialogState(() {
                              selectedIcon = value;
                            });
                          }
                        },
                      ),
                    ],
                  ),
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(dialogContext),
                  child: const Text('Cancel'),
                ),
                ElevatedButton(
                  onPressed: () async {
                    if (!formKey.currentState!.validate()) return;

                    try {
                      if (serviceId == null) {
                        await _serviceService.addService(
                          title: titleController.text.trim(),
                          description: descriptionController.text.trim(),
                          icon: selectedIcon,
                        );
                      } else {
                        await _serviceService.updateService(
                          serviceId,
                          title: titleController.text.trim(),
                          description: descriptionController.text.trim(),
                          icon: selectedIcon,
                        );
                      }

                      if (!dialogContext.mounted) return;
                      Navigator.pop(dialogContext);

                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(
                            serviceId == null
                                ? 'Service added successfully!'
                                : 'Service updated successfully!',
                          ),
                        ),
                      );
                    } catch (e) {
                      if (!dialogContext.mounted) return;
                      ScaffoldMessenger.of(dialogContext).showSnackBar(
                        SnackBar(content: Text('Error: $e')),
                      );
                    }
                  },
                  child: const Text('Save'),
                ),
              ],
            );
          },
        );
      },
    );

    titleController.dispose();
    descriptionController.dispose();
  }

  Future<void> _deleteService(String serviceId) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Delete Service'),
        content: const Text(
          'Are you sure you want to delete this service?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
            ),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (confirmed != true) return;

    try {
      await _serviceService.deleteService(serviceId);

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Service deleted successfully!')),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Delete failed: $e')),
      );
    }
  }

  Future<void> _logout() async {
    try {
      await _authService.logout();

      if (!mounted) return;

      Navigator.of(context).popUntil((route) => route.isFirst);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Logout failed: $e')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF7F5EC),
      appBar: AppBar(
        title: const Text('Green Haven Services'),
        backgroundColor: const Color(0xFF527A5A),
        foregroundColor: Colors.white,
        actions: [
  IconButton(
    onPressed: () {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => const AiAssistantPage(),
        ),
      );
    },
    icon: const Icon(Icons.smart_toy),
    tooltip: 'AI Assistant',
  ),
  IconButton(
    onPressed: _logout,
    icon: const Icon(Icons.logout),
    tooltip: 'Logout',
  ),
],
      ),
      body: StreamBuilder<List<Map<String, dynamic>>>(
        stream: _serviceService.getServices(),
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return Center(
              child: Text('Error loading services: ${snapshot.error}'),
            );
          }

          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          final services = snapshot.data ?? [];

          if (services.isEmpty) {
            return const Center(
              child: Text(
                'No services available.\nTap + to add your first service.',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 16),
              ),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: services.length,
            itemBuilder: (context, index) {
              final service = services[index];
              final serviceId = service['id'] as String;

              return Card(
                margin: const EdgeInsets.only(bottom: 12),
                color: Colors.white,
                child: ListTile(
                  contentPadding: const EdgeInsets.all(16),
                  leading: CircleAvatar(
                    backgroundColor: const Color(0xFFE4EDDF),
                    child: Icon(
                      _getIcon(service['icon'] ?? ''),
                      color: const Color(0xFF527A5A),
                    ),
                  ),
                  title: Text(
                    service['title'] ?? '',
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  subtitle: Padding(
                    padding: const EdgeInsets.only(top: 6),
                    child: Text(service['description'] ?? ''),
                  ),
                  trailing: PopupMenuButton<String>(
                    onSelected: (value) {
                      if (value == 'edit') {
                        _showServiceDialog(
                          serviceId: serviceId,
                          currentTitle: service['title'],
                          currentDescription: service['description'],
                          currentIcon: service['icon'],
                        );
                      } else if (value == 'delete') {
                        _deleteService(serviceId);
                      }
                    },
                    itemBuilder: (context) => const [
                      PopupMenuItem(
                        value: 'edit',
                        child: Text('Edit'),
                      ),
                      PopupMenuItem(
                        value: 'delete',
                        child: Text('Delete'),
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showServiceDialog(),
        backgroundColor: const Color(0xFF527A5A),
        foregroundColor: Colors.white,
        child: const Icon(Icons.add),
      ),
    );
  }
}
