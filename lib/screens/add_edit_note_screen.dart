import 'dart:io';
import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../models/note.dart';
import '../utils/text_formatter.dart';

class AddEditNoteScreen extends StatefulWidget {
  final Note? note;

  const AddEditNoteScreen({super.key, this.note});

  @override
  State<AddEditNoteScreen> createState() => _AddEditNoteScreenState();
}

class _AddEditNoteScreenState extends State<AddEditNoteScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _descriptionController = TextEditingController();

  String _selectedLabel = 'Umum';
  String _selectedColor = '#000000'; // Accent hitam elegan
  String? _imagePath;
  String _previousText = '';

  final List<String> _labels = ['Umum', 'Pekerjaan', 'Pribadi', 'Belanja', 'Kesehatan'];
  final Map<String, Color> _colors = {
    '#000000': Colors.black,
    '#4CAF50': Colors.green,
    '#FF9800': Colors.orange,
    '#F44336': Colors.red,
    '#9C27B0': Colors.purple,
  };

  @override
  void initState() {
    super.initState();
    if (widget.note != null) {
      _titleController.text = widget.note!.title;
      _descriptionController.text = widget.note!.description;
      _selectedLabel = widget.note!.label;
      _selectedColor = widget.note!.color;
      _imagePath = widget.note!.imagePath;
    }
    _previousText = _descriptionController.text;
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  Future<void> _pickImage() async {
    try {
      final picker = ImagePicker();
      final pickedFile = await picker.pickImage(source: ImageSource.gallery);

      if (pickedFile != null) {
        setState(() => _imagePath = pickedFile.path);
      }
    } catch (e) {
      _showError('Gagal memilih gambar');
    }
  }

  void _removeImage() => setState(() => _imagePath = null);

  void _showError(String message) => ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(message), backgroundColor: Colors.red),
      );

  void _saveNote() {
    if (_formKey.currentState!.validate()) {
      Navigator.of(context).pop({
        'title': _titleController.text.trim(),
        'description': _descriptionController.text.trim(),
        'label': _selectedLabel,
        'color': _selectedColor,
        'imagePath': _imagePath,
      });
    }
  }

  Widget _buildFormatButton(IconData icon, String tooltip, VoidCallback onPressed) => Tooltip(
        message: tooltip,
        child: InkWell(
          onTap: onPressed,
          borderRadius: BorderRadius.circular(8),
          child: Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: Colors.grey.shade100,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: Colors.grey.shade300),
            ),
            child: Icon(icon, size: 18, color: Colors.black),
          ),
        ),
      );

  void _handleTextChange(String newValue) {
    if (newValue.length > _previousText.length && newValue.endsWith('\n')) {
      final cursor = _descriptionController.selection.baseOffset;
      final result = TextFormatter.handleEnterPress(newValue, cursor);
      if (result['shouldUpdate'] == true) {
        _descriptionController.text = result['newText'];
        _descriptionController.selection = TextSelection.fromPosition(
          TextPosition(offset: result['newCursorPosition']),
        );
      }
    }
    _previousText = newValue;
  }

  @override
  Widget build(BuildContext context) {
    final isEditing = widget.note != null;

    return Scaffold(
      backgroundColor: Theme.of(context).colorScheme.surface,
      appBar: AppBar(
        elevation: 0,
        title: Text(isEditing ? 'Edit Catatan' : 'Tambah Catatan'),
        actions: [
          IconButton(
            icon: const Icon(Icons.save_rounded, color: Colors.black),
            tooltip: 'Simpan',
            onPressed: _saveNote,
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: ListView(
            children: [
              TextFormField(
                controller: _titleController,
                decoration: InputDecoration(
                  labelText: 'Judul',
                  hintText: 'Masukkan judul catatan...',
                  filled: true,
                  fillColor: Colors.grey.shade100,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide.none,
                  ),
                ),
                validator: (v) => v == null || v.trim().isEmpty ? 'Judul wajib diisi' : null,
              ),
              const SizedBox(height: 16),

              Row(
                children: [
                  _buildFormatButton(Icons.check_box_outline_blank, 'Checklist kosong', () => _addChecklistItem(false)),
                  const SizedBox(width: 8),
                  _buildFormatButton(Icons.check_box, 'Checklist tercentang', () => _addChecklistItem(true)),
                  const SizedBox(width: 8),
                  _buildFormatButton(Icons.format_list_numbered, 'Numbered list', _addNumberedItem),
                  const SizedBox(width: 8),
                  _buildFormatButton(Icons.toggle_on_rounded, 'Toggle checklist', _toggleChecklistItem),
                ],
              ),
              const SizedBox(height: 8),

              TextFormField(
                controller: _descriptionController,
                onChanged: _handleTextChange,
                maxLines: 8,
                decoration: InputDecoration(
                  labelText: 'Deskripsi',
                  hintText: 'Tulis catatan kamu di sini...',
                  filled: true,
                  fillColor: Colors.grey.shade100,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide.none,
                  ),
                ),
                validator: (v) => v == null || v.trim().isEmpty ? 'Deskripsi wajib diisi' : null,
              ),

              const SizedBox(height: 16),

              DropdownButtonFormField<String>(
                value: _selectedLabel,
                items: _labels.map((label) => DropdownMenuItem(value: label, child: Text(label))).toList(),
                onChanged: (v) => setState(() => _selectedLabel = v!),
                decoration: InputDecoration(
                  labelText: 'Label',
                  filled: true,
                  fillColor: Colors.grey.shade100,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),

              const SizedBox(height: 16),

              DropdownButtonFormField<String>(
                value: _selectedColor,
                items: _colors.entries
                    .map((e) => DropdownMenuItem(
                          value: e.key,
                          child: Row(
                            children: [
                              Container(width: 20, height: 20, color: e.value, margin: const EdgeInsets.only(right: 8)),
                              Text(e.key),
                            ],
                          ),
                        ))
                    .toList(),
                onChanged: (v) => setState(() => _selectedColor = v!),
                decoration: InputDecoration(
                  labelText: 'Warna',
                  filled: true,
                  fillColor: Colors.grey.shade100,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),

              const SizedBox(height: 20),

              if (_imagePath != null)
                ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: Image.file(
                    File(_imagePath!),
                    fit: BoxFit.cover,
                    height: 150,
                    width: double.infinity,
                  ),
                ),

              const SizedBox(height: 10),

              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  ElevatedButton.icon(
                    onPressed: _pickImage,
                    icon: const Icon(Icons.photo_library_rounded, color: Colors.black),
                    label: const Text('Tambah Gambar', style: TextStyle(color: Colors.black)),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.grey.shade200,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                  ),
                  if (_imagePath != null)
                    TextButton.icon(
                      onPressed: _removeImage,
                      icon: const Icon(Icons.delete_outline, color: Colors.red),
                      label: const Text('Hapus', style: TextStyle(color: Colors.red)),
                    ),
                ],
              ),

              const SizedBox(height: 30),

              ElevatedButton(
                onPressed: _saveNote,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.black,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
                child: Text(
                  isEditing ? 'UPDATE CATATAN' : 'SIMPAN CATATAN',
                  style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _addChecklistItem(bool checked) => setState(() {
        final cursor = _descriptionController.selection.baseOffset;
        final newText = TextFormatter.addChecklistItem(_descriptionController.text, cursor, checked: checked);
        _descriptionController.text = newText;
      });

  void _addNumberedItem() => setState(() {
        final cursor = _descriptionController.selection.baseOffset;
        final newText = TextFormatter.addNumberedItem(_descriptionController.text, cursor);
        _descriptionController.text = newText;
      });

  void _toggleChecklistItem() => setState(() {
        final cursor = _descriptionController.selection.baseOffset;
        final newText = TextFormatter.toggleChecklistAtCursor(_descriptionController.text, cursor);
        _descriptionController.text = newText;
      });
}