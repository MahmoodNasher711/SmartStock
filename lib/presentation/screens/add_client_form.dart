import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:image_picker/image_picker.dart';
import '../../constant/string.dart';
import '../../data/models/clients.dart';
import '../../domain/cubit/client_cubit.dart';
import '../../l10n/app_localizations.dart';
import '../shared/component.dart';

class AddClientForm extends StatefulWidget {
  const AddClientForm({super.key, this.client});
  final Client? client;

  @override
  _AddClientFormState createState() => _AddClientFormState();
}

class _AddClientFormState extends State<AddClientForm> {
  Client? client;
  File? _selectedImage;
  final ImagePicker _picker = ImagePicker();
  final TextEditingController nameController = TextEditingController();
  final TextEditingController companyController = TextEditingController();
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();

  @override
  void initState() {
    super.initState();
    client = widget.client?.copyWith();
    _initializeFields();
  }

  void _initializeFields() {
    if (client != null) {
      nameController.text = client!.name;
      companyController.text = client!.company;
      if (client!.imageUrl != null) {
        _selectedImage = File(client!.imageUrl!);
      }
    }
  }

  Future<void> _pickImage() async {
    final pickedFile = await _picker.pickImage(source: ImageSource.gallery);
    if (pickedFile != null) {
      setState(() {
        _selectedImage = File(pickedFile.path);
      });
    }
  }

  void _saveClient() {
    if (_formKey.currentState!.validate()) {
      final newClient = Client(
        id: client?.id,
        name: nameController.text,
        company: companyController.text,
        date: client?.date ?? DateTime.now().toString(),
        imageUrl: _selectedImage?.path,
      );

      if (widget.client == null) {
        context.read<ClientCubit>().insertClient(client: newClient);
      } else {
        context.read<ClientCubit>().updateClient(client: newClient);
      }
      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isUpdate = widget.client != null;
    final l10n = AppLocalizations.of(context)!;

    return Scaffold(
      appBar: AppBar(
        title: Text(isUpdate ? l10n.editClient : l10n.createClient),
        centerTitle: true,
      ),
      body: GestureDetector(
        onTap: () => FocusScope.of(context).unfocus(),
        child: Padding(
          padding: const EdgeInsets.all(20.0),
          child: SingleChildScrollView(
            child: Column(
              children: [
                GestureDetector(
                  onTap: _pickImage,
                  child: CircleAvatar(
                    radius: 50,
                    backgroundColor: Theme.of(context).colorScheme.surfaceContainerHighest,
                    backgroundImage: _selectedImage != null
                        ? FileImage(_selectedImage!)
                        : (client?.imageUrl != null
                        ? FileImage(File(client!.imageUrl!))
                        : null),
                    child: _selectedImage == null && client?.imageUrl == null
                        ? Icon(Icons.camera_alt, size: 40, color: Theme.of(context).colorScheme.onSurfaceVariant)
                        : null,
                  ),
                ),
                const SizedBox(height: 20),
                Form(
                  key: _formKey,
                  child: Column(
                    children: [
                      TextFormField(
                        controller: nameController,
                        decoration: _inputDecoration(l10n.clientName, Icons.person),
                        validator: (value) => _validateField(value, l10n.nameLabel),
                      ),
                      const SizedBox(height: 20),
                      TextFormField(
                        controller: companyController,
                        decoration: _inputDecoration(l10n.companyName, Icons.business),
                        validator: (value) => _validateField(value, l10n.companyLabel),
                      ),
                      const SizedBox(height: 30),
                      ElevatedButton(
                        onPressed: _saveClient,
                        style: ElevatedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 15),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                        child: Text(isUpdate ? l10n.updateData : l10n.saveClient),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  InputDecoration _inputDecoration(String label, IconData icon) {
    return InputDecoration(
      labelText: label,
      prefixIcon: Icon(icon),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      focusedBorder: OutlineInputBorder(
        //borderSide: const BorderSide(color: Colors.blue),
        borderRadius: BorderRadius.circular(12),
      ),
    );
  }

  String? _validateField(String? value, String fieldName) {
    if (value == null || value.isEmpty) {
      return AppLocalizations.of(context)!.pleaseEnterField(fieldName);
    }
    return null;
  }
}