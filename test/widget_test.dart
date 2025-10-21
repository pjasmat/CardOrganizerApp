import 'package:act10_2/models/folder.dart';
import 'package:act10_2/widgets/folder_tile.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('FolderTile shows folder name and count', (tester) async {
    final folder = Folder(
      id: 1,
      name: 'Favorites',
      previewImage: null,
      createdAt: DateTime(2024, 5, 20),
    );

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: FolderTile(
            folder: folder,
            count: 4,
            onTap: () {},
            onDelete: () {},
          ),
        ),
      ),
    );

    expect(find.text('Favorites'), findsOneWidget);
    expect(find.text('4 cards'), findsOneWidget);
  });
}
