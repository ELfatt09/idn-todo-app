import 'package:flutter/material.dart';
import '../models/note.dart';
import '../utils/text_formatter.dart';

class NoteList extends StatelessWidget {
  final List<Note> notes;
  final Function(Note) onTap;
  final Function(Note) onDelete;
  final Function(Note, bool) onToggleComplete;

  const NoteList({
    super.key,
    required this.notes,
    required this.onTap,
    required this.onDelete,
    required this.onToggleComplete,
  });

  @override
  Widget build(BuildContext context) {
    if (notes.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.sticky_note_2_outlined,
                size: 80, color: Colors.grey.shade400),
            const SizedBox(height: 20),
            Text(
              'Belum ada catatan',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w600,
                color: Colors.grey.shade700,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              'Tap + untuk menambah catatan baru',
              style: TextStyle(color: Colors.grey.shade500),
            ),
          ],
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 12),
      itemCount: notes.length,
      itemBuilder: (context, index) {
        final note = notes[index];
        return _buildModernNoteCard(context, note);
      },
    );
  }

  Widget _buildModernNoteCard(BuildContext context, Note note) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Dismissible(
        key: Key(note.id.toString()),
        background: Container(
          decoration: BoxDecoration(
            color: Colors.red.shade400,
            borderRadius: BorderRadius.circular(16),
          ),
          alignment: Alignment.centerRight,
          padding: const EdgeInsets.only(right: 24),
          child: const Icon(Icons.delete_outline, color: Colors.white, size: 28),
        ),
        direction: DismissDirection.endToStart,
        confirmDismiss: (dir) async => await _confirmDeleteDialog(context, note),
        onDismissed: (_) => onDelete(note),
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: () => onTap(note),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 300),
            curve: Curves.easeOut,
            decoration: BoxDecoration(
              color: _getColorFromHex(note.color).withOpacity(0.08),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: note.isCompleted
                    ? Colors.greenAccent.withOpacity(0.4)
                    : Colors.grey.shade200,
                width: 1.5,
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black12.withOpacity(0.08),
                  blurRadius: 8,
                  offset: const Offset(0, 3),
                ),
              ],
            ),
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Transform.scale(
                  scale: 1.2,
                  child: Checkbox(
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(6),
                    ),
                    value: note.isCompleted,
                    onChanged: (value) => onToggleComplete(note, value!),
                    activeColor: Colors.green,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              note.title,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontWeight: FontWeight.w700,
                                fontSize: 17,
                                color: note.isCompleted
                                    ? Colors.grey
                                    : Colors.black87,
                                decoration: note.isCompleted
                                    ? TextDecoration.lineThrough
                                    : TextDecoration.none,
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          AnimatedContainer(
                            duration: const Duration(milliseconds: 250),
                            padding: const EdgeInsets.symmetric(
                                horizontal: 10, vertical: 5),
                            decoration: BoxDecoration(
                              color: _getColorFromHex(note.color),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Text(
                              note.label,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      ..._buildFormattedDescription(
                        note.description,
                        isCompleted: note.isCompleted,
                      ),
                      if (note.imagePath != null) ...[
                        const SizedBox(height: 6),
                        Row(
                          children: const [
                            Icon(Icons.image_outlined,
                                size: 16, color: Colors.grey),
                            SizedBox(width: 4),
                            Text(
                              'Ada gambar',
                              style: TextStyle(
                                fontSize: 13,
                                color: Colors.black54,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ],
                        ),
                      ],
                      const SizedBox(height: 6),
                      Row(
                        children: [
                          Icon(Icons.access_time,
                              size: 13, color: Colors.grey.shade600),
                          const SizedBox(width: 4),
                          Text(
                            _formatDate(note.updatedAt),
                            style: TextStyle(
                              fontSize: 13,
                              color: Colors.grey.shade700,
                              fontWeight: FontWeight.w400,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 6),
                IconButton(
                  icon: const Icon(Icons.more_vert_rounded, size: 20),
                  onPressed: () =>
                      _showNoteOptions(context, note), // future menu
                  splashRadius: 22,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Future<bool> _confirmDeleteDialog(BuildContext context, Note note) async {
    return await showDialog<bool>(
          context: context,
          builder: (context) => AlertDialog(
            shape:
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            title: Row(
              children: const [
                Icon(Icons.warning_amber_rounded,
                    color: Colors.orange, size: 28),
                SizedBox(width: 10),
                Text('Hapus Catatan?'),
              ],
            ),
            content: Text(
              '"${note.title}" akan dihapus secara permanen.',
              style: const TextStyle(fontSize: 15),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context, false),
                child: const Text('Batal'),
              ),
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.red,
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8)),
                ),
                onPressed: () => Navigator.pop(context, true),
                child: const Text('Hapus'),
              ),
            ],
          ),
        ) ??
        false;
  }

  void _showNoteOptions(BuildContext context, Note note) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (_) {
        return SafeArea(
          child: Wrap(
            children: [
              ListTile(
                leading: const Icon(Icons.edit_note_rounded),
                title: const Text('Edit Catatan'),
                onTap: () {
                  Navigator.pop(context);
                  onTap(note);
                },
              ),
              ListTile(
                leading: const Icon(Icons.delete_outline),
                title: const Text('Hapus Catatan'),
                onTap: () {
                  Navigator.pop(context);
                  _confirmDeleteDialog(context, note).then((confirmed) {
                    if (confirmed) onDelete(note);
                  });
                },
              ),
            ],
          ),
        );
      },
    );
  }

  Color _getColorFromHex(String hexColor) {
    hexColor = hexColor.replaceAll("#", "");
    if (hexColor.length == 6) hexColor = "FF$hexColor";
    return Color(int.parse("0x$hexColor"));
  }

  String _formatDate(DateTime date) {
    return '${date.day}/${date.month}/${date.year} • ${date.hour.toString().padLeft(2, '0')}:${date.minute.toString().padLeft(2, '0')}';
  }

  List<Widget> _buildFormattedDescription(String description,
      {bool isCompleted = false}) {
    final style = TextStyle(
      decoration:
          isCompleted ? TextDecoration.lineThrough : TextDecoration.none,
      fontSize: 14,
      color: Colors.grey.shade800,
      height: 1.3,
    );

    if (description.length > 100) {
      return [
        Text('${description.substring(0, 100)}...',
            style: style, overflow: TextOverflow.ellipsis),
      ];
    }

    return TextFormatter.buildFormattedText(description, baseStyle: style);
  }
}
