import 'package:flutter/material.dart';
import '../data/repositories/card_repository.dart';
import '../data/repositories/folder_repository.dart';
import '../models/playing_card.dart';
import '../widgets/card_tile.dart';

class CardsScreen extends StatefulWidget {
  final int folderId;
  final String folderName;
  const CardsScreen({super.key, required this.folderId, required this.folderName});

  @override
  State<CardsScreen> createState() => _CardsScreenState();
}

class _CardsScreenState extends State<CardsScreen> {
  final _cardRepo = CardRepository();
  final _folderRepo = FolderRepository();

  late Future<List<PlayingCard>> _cardsFuture;

  @override
  void initState() {
    super.initState();
    _cardsFuture = _cardRepo.getCardsByFolder(widget.folderId);
  }

  Future<void> _refresh() async {
    setState(() {
      _cardsFuture = _cardRepo.getCardsByFolder(widget.folderId);
    });
    await _folderRepo.updatePreviewImageFromFirstCard(widget.folderId);
  }

  Future<void> _addCardFromUnassigned() async {
    final currentCount = await _folderRepo.countCardsInFolder(widget.folderId);
    if (currentCount >= 6) {
      _showDialog('Limit reached', 'This folder can only hold 6 cards.');
      return;
    }

    final unassigned = await _cardRepo.getUnassignedCards();
    if (!mounted) return;

    final picked = await showModalBottomSheet<PlayingCard>(
      context: context,
      isScrollControlled: true,
      builder: (ctx) {
        return DraggableScrollableSheet(
          initialChildSize: 0.8,
          expand: false,
          builder: (_, controller) => ListView.builder(
            controller: controller,
            itemCount: unassigned.length,
            itemBuilder: (_, i) {
              final c = unassigned[i];
              return ListTile(
                leading: CircleAvatar(backgroundImage: NetworkImage(c.imageUrl)),
                title: Text('${c.name} of ${c.suit}'),
                subtitle: const Text('Tap to add'),
                onTap: () => Navigator.pop(ctx, c),
              );
            },
          ),
        );
      },
    );

    if (picked != null) {
      await _cardRepo.assignCardToFolder(cardId: picked.id!, folderId: widget.folderId);
      await _refresh();

      final newCount = await _folderRepo.countCardsInFolder(widget.folderId);
      if (newCount < 3) {
        _showSnack('You need at least 3 cards in this folder.');
      }
    }
  }

  Future<void> _removeCard(PlayingCard card) async {
    await _cardRepo.removeCardFromFolder(card.id!);
    await _refresh();
  }

  void _showDialog(String title, String message) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: Text(title), content: Text(message),
        actions: [TextButton(onPressed: () => Navigator.pop(context), child: const Text('OK'))],
      ),
    );
  }

  void _showSnack(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('${widget.folderName} — Cards'),
        actions: [
          IconButton(icon: const Icon(Icons.add), onPressed: _addCardFromUnassigned),
        ],
      ),
      body: FutureBuilder<List<PlayingCard>>(
        future: _cardsFuture,
        builder: (context, snap) {
          if (!snap.hasData) return const Center(child: CircularProgressIndicator());
          final cards = snap.data!;
          return GridView.builder(
            padding: const EdgeInsets.all(12),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2, childAspectRatio: .70, crossAxisSpacing: 10, mainAxisSpacing: 10),
            itemCount: cards.length,
            itemBuilder: (_, i) {
              final c = cards[i];
              return PlayingCardTile(
                card: c,
                onRemove: () => _removeCard(c),
                onDelete: () async {
                  await _cardRepo.deleteCard(c.id!);
                  await _refresh();
                },
              );
            },
          );
        },
      ),
      bottomNavigationBar: FutureBuilder<int>(
        future: _folderRepo.countCardsInFolder(widget.folderId),
        builder: (_, snapshot) {
          final cnt = snapshot.data ?? 0;
          final text = cnt < 3
              ? 'Warning: fewer than 3 cards'
              : cnt > 6
                  ? 'Error: more than 6 (enforce limit)'
                  : 'Cards in folder: $cnt';
          return Container(
            padding: const EdgeInsets.all(12),
            color: Theme.of(context).colorScheme.surfaceContainerHighest,
            child: Text(text, textAlign: TextAlign.center),
          );
        },
      ),
    );
  }
}
