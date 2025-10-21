import 'package:flutter/material.dart';

import '../models/folder.dart';

class FolderTile extends StatelessWidget {
  final Folder folder;
  final int count;
  final VoidCallback onTap;
  final VoidCallback? onDelete;

  const FolderTile({
    super.key,
    required this.folder,
    required this.count,
    required this.onTap,
    this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(12),
      onTap: onTap,
      child: Card(
        elevation: 2,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        clipBehavior: Clip.antiAlias,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(
              child: folder.previewImage != null
                  ? Image.network(
                      folder.previewImage!,
                      fit: BoxFit.cover,
                    )
                  : Container(
                      alignment: Alignment.center,
                      color: Theme.of(context).colorScheme.surfaceContainerHighest,
                      child: const Icon(Icons.folder, size: 48),
                    ),
            ),
            Padding(
              padding: const EdgeInsets.all(8.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    folder.name,
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '$count cards',
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                ],
              ),
            ),
            if (onDelete != null)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8.0),
                child: TextButton.icon(
                  onPressed: onDelete,
                  icon: const Icon(Icons.delete_forever),
                  label: const Text('Delete'),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
