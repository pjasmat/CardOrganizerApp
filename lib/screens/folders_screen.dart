import 'package:flutter/material.dart';
import '../models/folder.dart';
import '../widgets/folder_tile.dart';
import 'cards_screen.dart';
import '../data/repositories/folder_repository.dart';

class FoldersScreen extends StatefulWidget {
  const FoldersScreen({super.key});

  @override
  State<FoldersScreen> createState() => _FoldersScreenState();
}

class _FoldersScreenState extends State<FoldersScreen> {
  final _folderRepo = FolderRepository();

  late Future<List<Folder>> _foldersFuture;

  @override
  void initState() {
    super.initState();
    _foldersFuture = _folderRepo.getAllFolders();
  }

  Future<void> _refresh() async {
    final f = _folderRepo.getAllFolders();
    setState(() {
      _foldersFuture = f;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Card Organizer App')),
      body: FutureBuilder<List<Folder>>(
        future: _foldersFuture,
        builder: (context, snap) {
          if (!snap.hasData) return const Center(child: CircularProgressIndicator());
          final folders = snap.data!;
          return RefreshIndicator(
            onRefresh: _refresh,
            child: GridView.builder(
              padding: const EdgeInsets.all(12),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2, childAspectRatio: .82, crossAxisSpacing: 10, mainAxisSpacing: 10),
              itemCount: folders.length,
              itemBuilder: (_, i) {
                final folder = folders[i];
                return FutureBuilder<int>(
                  future: _folderRepo.countCardsInFolder(folder.id!),
                  builder: (context, countSnap) {
                    final count = countSnap.data ?? 0;
                    return FolderTile(
                      folder: folder,
                      count: count,
                      onTap: () async {
                        await Navigator.of(context).push(MaterialPageRoute(
                          builder: (_) => CardsScreen(folderId: folder.id!, folderName: folder.name),
                        ));
                        await _folderRepo.updatePreviewImageFromFirstCard(folder.id!);
                        _refresh();
                      },
                      onDelete: null, // enable if you want bonus delete
                    );
                  },
                );
              },
            ),
          );
        },
      ),
    );
  }
}
