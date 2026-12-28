import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/messaging.dart';
import '../../ui/empty_state.dart';
import 'chat_screen.dart';

class MessagesScreen extends ConsumerWidget {
  const MessagesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final rooms = ref.watch(chatRoomsProvider);
    final displayName = ref.watch(displayNameProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Messagerie'),
        actions: [
          IconButton(
            tooltip: 'Changer de pseudo',
            icon: const Icon(Icons.person_outline),
            onPressed: () => _editName(context, ref, displayName),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _newRoom(context, ref),
        icon: const Icon(Icons.add_comment_outlined),
        label: const Text('Salon'),
      ),
      body: Column(
        children: [
          _Notice(displayName: displayName),
          Expanded(
            child: rooms.isEmpty
                ? const EmptyState(
                    icon: Icons.forum_outlined,
                    title: 'Aucune conversation',
                    subtitle:
                        'Créez un salon ou rejoignez-en un avec un code partagé.',
                  )
                : ListView.separated(
                    padding: const EdgeInsets.only(bottom: 96),
                    itemCount: rooms.length,
                    separatorBuilder: (_, _) => const Divider(height: 1),
                    itemBuilder: (context, index) {
                      final room = rooms[index];
                      return ListTile(
                        leading: CircleAvatar(
                          child: Text(
                            room.name.isEmpty
                                ? '?'
                                : room.name.substring(0, 1).toUpperCase(),
                          ),
                        ),
                        title: Text(
                          room.name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        subtitle: Text(
                          room.topic,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        trailing: const Icon(Icons.chevron_right),
                        onTap: () => Navigator.of(context).push(
                          MaterialPageRoute<void>(
                            builder: (_) => ChatScreen(room: room),
                          ),
                        ),
                        onLongPress: () => _removeRoom(context, ref, room),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }

  Future<void> _newRoom(BuildContext context, WidgetRef ref) async {
    final nameController = TextEditingController();
    final topicController = TextEditingController();
    final result = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Nouveau salon'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: nameController,
              autofocus: true,
              textCapitalization: TextCapitalization.sentences,
              decoration: const InputDecoration(labelText: 'Nom du salon'),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: topicController,
              decoration: const InputDecoration(
                labelText: 'Code existant (optionnel)',
                hintText: 'durelle-…',
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Annuler'),
          ),
          FilledButton(
            onPressed: () {
              final name = nameController.text.trim();
              if (name.isEmpty) return;
              final code = topicController.text.trim();
              Navigator.pop(ctx, '$name\n${code.isEmpty ? ChatRoom.generateTopic() : code}');
            },
            child: const Text('Ouvrir'),
          ),
        ],
      ),
    );
    nameController.dispose();
    topicController.dispose();
    if (result == null || !context.mounted) return;
    final parts = result.split('\n');
    final room = ChatRoom(
      topic: parts[1],
      name: parts[0],
      createdAt: DateTime.now(),
    );
    await ref.read(chatRoomsProvider.notifier).add(room);
    if (!context.mounted) return;
    Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => ChatScreen(room: room)),
    );
  }

  Future<void> _editName(
    BuildContext context,
    WidgetRef ref,
    String current,
  ) async {
    final controller = TextEditingController(text: current);
    final value = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Votre pseudo'),
        content: TextField(
          controller: controller,
          autofocus: true,
          maxLength: 24,
          decoration: const InputDecoration(
            labelText: 'Pseudo affiché dans les salons',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Annuler'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, controller.text.trim()),
            child: const Text('Enregistrer'),
          ),
        ],
      ),
    );
    controller.dispose();
    if (value != null && value.isNotEmpty) {
      await ref.read(displayNameProvider.notifier).set(value);
    }
  }

  Future<void> _removeRoom(
    BuildContext context,
    WidgetRef ref,
    ChatRoom room,
  ) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Quitter le salon ?'),
        content: Text(
          'Le salon « ${room.name} » sera retiré de cet appareil. '
          'Le code restera valide pour les autres participants.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Annuler'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Quitter'),
          ),
        ],
      ),
    );
    if (ok == true) {
      await ref.read(chatRoomsProvider.notifier).remove(room.topic);
    }
  }
}

class _Notice extends StatelessWidget {
  const _Notice({required this.displayName});

  final String displayName;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.fromLTRB(16, 8, 16, 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        'Vous écrivez en tant que $displayName. Les salons sont publics '
        'et hébergés par ntfy.sh : partagez le code uniquement avec les '
        'personnes concernées.',
        style: Theme.of(context).textTheme.bodySmall,
      ),
    );
  }
}
