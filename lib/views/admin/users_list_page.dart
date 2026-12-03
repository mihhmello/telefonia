import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../controllers/app_controller.dart';
import '../shared/crud_actions.dart';
import '../shared/person_avatar.dart';

class UsersListPage extends StatelessWidget {
  const UsersListPage({super.key});
  @override
  Widget build(BuildContext context) {
    final provider = context.watch<AppController>();
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(16),
          child: ElevatedButton.icon(
            onPressed: provider.isSaving
                ? null
                : () => Navigator.pushNamed(context, '/admin/user-form'),
            icon: const Icon(Icons.person_add),
            label: const Text('Novo Usuário'),
          ),
        ),
        Expanded(
          child: ListView.builder(
            itemCount: provider.users.length,
            itemBuilder: (context, index) {
              final user = provider.users[index];
              return Card(
                child: ListTile(
                  leading: PersonAvatar(photo: user.foto),
                  title: Text(user.nome),
                  subtitle: Text(
                    '${user.username} · ${user.localTrabalho}\n${user.isAdmin ? 'Administrador' : 'Somente consulta'}${user.mustChangePassword ? ' · Senha provisória' : ''}',
                  ),
                  isThreeLine: true,
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        tooltip: 'Editar usuário',
                        icon: const Icon(Icons.edit_outlined),
                        onPressed: provider.isSaving
                            ? null
                            : () => Navigator.pushNamed(
                                context,
                                '/admin/user-form',
                                arguments: user,
                              ),
                      ),
                      IconButton(
                        tooltip: 'Excluir usuário',
                        icon: const Icon(Icons.delete_outline),
                        onPressed:
                            provider.isSaving ||
                                user.id == provider.currentUser?.id
                            ? null
                            : () => confirmDelete(
                                context,
                                () => provider.deleteUser(user.id),
                              ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}
