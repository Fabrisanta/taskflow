import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../../core/task_failure.dart';
import 'task_form_screen.dart';
import 'tasks_view_model.dart';

class TaskListScreen extends StatefulWidget {
  const TaskListScreen({super.key});

  @override
  State<TaskListScreen> createState() => _TaskListScreenState();
}

class _TaskListScreenState extends State<TaskListScreen> {
  final TextEditingController _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final viewModel = context.watch<TasksViewModel>();

    if (_searchController.text != viewModel.query) {
      _searchController.value = TextEditingValue(
        text: viewModel.query,
        selection: TextSelection.collapsed(offset: viewModel.query.length),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Mis tareas'),
        actions: [
          IconButton(
            tooltip: 'Actualizar tareas',
            onPressed: viewModel.isLoading
                ? null
                : () => context.read<TasksViewModel>().loadTasks(),
            icon: const Icon(Icons.refresh),
          ),
          IconButton(
            tooltip: 'Configuración',
            onPressed: () => context.push('/settings'),
            icon: const Icon(Icons.settings),
          ),
        ],
      ),
      body: _buildBody(context, viewModel),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: viewModel.isSaving
            ? null
            : () async {
                final draft = await context.push<TaskDraft>('/new');
                if (!context.mounted || draft == null) return;

                try {
                  await context.read<TasksViewModel>().createTask(
                    draft.title,
                    draft.description,
                    draft.priority,
                  );

                  if (!context.mounted) return;
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Tarea creada')),
                  );
                } on TaskFailure catch (failure) {
                  if (!context.mounted) return;
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text(failure.message)),
                  );
                } catch (error) {
                  if (!context.mounted) return;
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('No se pudo crear la tarea'),
                    ),
                  );
                }
              },
        icon: const Icon(Icons.add),
        label: Text(viewModel.isSaving ? 'Guardando...' : 'Nueva tarea'),
      ),
    );
  }

  Widget _buildBody(BuildContext context, TasksViewModel viewModel) {
    if (viewModel.isLoading) {
      return const Center(child: CircularProgressIndicator());
    }
    if (viewModel.errorMessage != null) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(viewModel.errorMessage!),
            const SizedBox(height: 12),
            ElevatedButton(
              onPressed: () => context.read<TasksViewModel>().loadTasks(),
              child: const Text('Reintentar'),
            ),
          ],
        ),
      );
    }
    if (viewModel.isEmpty) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('Todavía no hay tareas para mostrar.'),
            const SizedBox(height: 12),
            ElevatedButton(
              onPressed: () => context.read<TasksViewModel>().loadTasks(),
              child: const Text('Actualizar'),
            ),
          ],
        ),
      );
    }

    final visibleTasks = viewModel.visibleTasks;
    final hasActiveFilters =
        viewModel.query.trim().isNotEmpty || viewModel.onlyPending;

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
          child: Column(
            children: [
              TextField(
                controller: _searchController,
                onChanged: (value) =>
                    context.read<TasksViewModel>().setQuery(value),
                decoration: InputDecoration(
                  labelText: 'Buscar por título',
                  hintText: 'Escribe para filtrar...',
                  prefixIcon: const Icon(Icons.search),
                  suffixIcon: viewModel.query.isNotEmpty
                      ? IconButton(
                          tooltip: 'Limpiar búsqueda',
                          onPressed: () =>
                              context.read<TasksViewModel>().setQuery(''),
                          icon: const Icon(Icons.clear),
                        )
                      : null,
                  border: const OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  FilterChip(
                    label: const Text('Solo pendientes'),
                    selected: viewModel.onlyPending,
                    onSelected: (selected) => context
                        .read<TasksViewModel>()
                        .setOnlyPending(selected),
                  ),
                  const Spacer(),
                  if (hasActiveFilters)
                    TextButton(
                      onPressed: () =>
                          context.read<TasksViewModel>().clearFilters(),
                      child: const Text('Limpiar filtros'),
                    ),
                ],
              ),
            ],
          ),
        ),
        Expanded(
          child: RefreshIndicator(
            onRefresh: () => context.read<TasksViewModel>().loadTasks(),
            child: visibleTasks.isEmpty
                ? ListView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: const EdgeInsets.all(24),
                    children: [
                      const SizedBox(height: 32),
                      const Center(
                        child: Text(
                          'No hay tareas que coincidan con la búsqueda o el filtro.',
                          textAlign: TextAlign.center,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Center(
                        child: ElevatedButton(
                          onPressed: () =>
                              context.read<TasksViewModel>().clearFilters(),
                          child: const Text('Mostrar todas'),
                        ),
                      ),
                    ],
                  )
                : ListView.builder(
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
                    itemCount: visibleTasks.length,
                    itemBuilder: (context, index) {
                      final task = visibleTasks[index];
                      final statusLabel =
                          task.isCompleted ? 'Completada' : 'Pendiente';
                      return Semantics(
                        label:
                            'Tarea: ${task.title}. Estado: $statusLabel. Prioridad: ${task.priority}.',
                        button: true,
                        child: Card(
                          child: ListTile(
                            leading: Icon(
                              task.isCompleted
                                  ? Icons.check_circle
                                  : Icons.radio_button_unchecked,
                              semanticLabel: statusLabel,
                            ),
                            title: Text(task.title),
                            subtitle: Text('Prioridad: ${task.priority}'),
                            trailing: const Icon(Icons.chevron_right),
                            onTap: () => context.push('/task/${task.id}'),
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ),
      ],
    );
  }
}