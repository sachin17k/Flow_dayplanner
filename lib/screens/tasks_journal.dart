import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../state/app_state.dart';
import '../models/task.dart';

class TasksJournalScreen extends StatefulWidget {
  const TasksJournalScreen({super.key});

  @override
  State<TasksJournalScreen> createState() => _TasksJournalScreenState();
}

class _TasksJournalScreenState extends State<TasksJournalScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  String _selectedPriority = 'low'; // 'low' | 'medium' | 'high'
  bool _repeatDaily = false;

  String _activeFilter = 'all'; // 'all' | 'active' | 'completed'

  @override
  void dispose() {
    _titleController.dispose();
    super.dispose();
  }

  Color _getPriorityColor(String priority) {
    if (priority == 'high') return const Color(0xFFF43F5E); // Rose
    if (priority == 'medium') return const Color(0xFFEAB308); // Amber
    return const Color(0xFF10B981); // Emerald
  }

  @override
  Widget build(BuildContext context) {
    final state = Provider.of<AppState>(context);
    final themeColor = Theme.of(context).colorScheme.primary;

    // Filter logic
    List<Task> filteredTasks = state.tasks;
    if (_activeFilter == 'active') {
      filteredTasks = state.tasks.where((t) => !t.completed).toList();
    } else if (_activeFilter == 'completed') {
      filteredTasks = state.tasks.where((t) => t.completed).toList();
    }

    // Sort: uncompleted first, then by priority weight (high > medium > low)
    final priorityWeight = {'high': 3, 'medium': 2, 'low': 1};
    filteredTasks.sort((a, b) {
      if (a.completed != b.completed) {
        return a.completed ? 1 : -1;
      }
      final wA = priorityWeight[a.priority] ?? 1;
      final wB = priorityWeight[b.priority] ?? 1;
      return wB.compareTo(wA);
    });

    final totalCount = state.tasks.length;
    final completedCount = state.tasks.where((t) => t.completed).length;

    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // View Header
            const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Quest Journal',
                  style: TextStyle(
                    fontFamily: 'Orbitron',
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                SizedBox(height: 2),
                Text(
                  'Clear daily milestones to accumulate character XP and gold coins.',
                  style: TextStyle(color: Colors.white54, fontSize: 11),
                ),
              ],
            ),
            const SizedBox(height: 16),
  
            // -------------------------------------------------------------
            // ACCEPT NEW QUEST CARD (FORM)
            // -------------------------------------------------------------
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: const Color(0xFF111625),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: Colors.white10),
              ),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const Text(
                      'ACCEPT NEW QUEST',
                      style: TextStyle(
                        fontFamily: 'Orbitron',
                        fontWeight: FontWeight.bold,
                        fontSize: 10,
                        color: Colors.white70,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Title Field
                        Expanded(
                          child: TextFormField(
                            controller: _titleController,
                            style: const TextStyle(fontSize: 12, color: Colors.white),
                            decoration: InputDecoration(
                              hintText: 'e.g. Read 15 pages, Drink water...',
                              hintStyle: const TextStyle(color: Colors.white38, fontSize: 12),
                              fillColor: const Color(0xFF0A0E17),
                              filled: true,
                              contentPadding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(6),
                              ),
                            ),
                            validator: (val) {
                              if (val == null || val.trim().isEmpty) {
                                return 'Quest title required';
                              }
                              return null;
                            },
                          ),
                        ),
                        const SizedBox(width: 8),
                        // Priority select
                        Container(
                          width: 90,
                          padding: const EdgeInsets.symmetric(horizontal: 8),
                          decoration: BoxDecoration(
                            color: const Color(0xFF0A0E17),
                            borderRadius: BorderRadius.circular(6),
                            border: Border.all(color: Colors.white10),
                          ),
                          child: DropdownButtonHideUnderline(
                            child: DropdownButton<String>(
                              value: _selectedPriority,
                              dropdownColor: const Color(0xFF111625),
                              style: const TextStyle(fontSize: 11, color: Colors.white),
                              items: const [
                                DropdownMenuItem(value: 'low', child: Text('Low')),
                                DropdownMenuItem(value: 'medium', child: Text('Medium')),
                                DropdownMenuItem(value: 'high', child: Text('High')),
                              ],
                              onChanged: (val) {
                                if (val != null) {
                                  setState(() {
                                    _selectedPriority = val;
                                  });
                                }
                              },
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    
                    // Row with Switch and button
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        // Repeat daily switch
                        GestureDetector(
                          onTap: () {
                            setState(() {
                              _repeatDaily = !_repeatDaily;
                            });
                          },
                          child: Row(
                            children: [
                              SizedBox(
                                width: 32,
                                height: 18,
                                child: FittedBox(
                                  fit: BoxFit.fill,
                                  child: Switch(
                                    value: _repeatDaily,
                                    activeColor: const Color(0xFF10B981),
                                    onChanged: (val) {
                                      setState(() {
                                        _repeatDaily = val;
                                      });
                                    },
                                  ),
                                ),
                              ),
                              const SizedBox(width: 6),
                              const Text(
                                'Repeat Daily',
                                style: TextStyle(color: Colors.white54, fontSize: 11, fontWeight: FontWeight.w500),
                              ),
                            ],
                          ),
                        ),
                        
                        ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: themeColor,
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(6),
                            ),
                          ),
                          onPressed: () {
                            if (_formKey.currentState!.validate()) {
                              final title = _titleController.text.trim();
                              state.addTask(title, _selectedPriority, _repeatDaily);
                              _titleController.clear();
                              setState(() {
                                _repeatDaily = false;
                              });
                            }
                          },
                          child: const Text(
                            'Accept Quest',
                            style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
  
            // -------------------------------------------------------------
            // FILTER TABS & STATS
            // -------------------------------------------------------------
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    _buildFilterTab('all', 'All'),
                    const SizedBox(width: 4),
                    _buildFilterTab('active', 'Active'),
                    const SizedBox(width: 4),
                    _buildFilterTab('completed', 'Completed'),
                  ],
                ),
                Text(
                  '$completedCount / $totalCount Completed',
                  style: const TextStyle(
                    fontFamily: 'Orbitron',
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                    color: Colors.white54,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
  
            // -------------------------------------------------------------
            // QUEST LIST VIEW
            // -------------------------------------------------------------
            filteredTasks.isEmpty
                ? const Center(
                    child: Padding(
                      padding: EdgeInsets.symmetric(vertical: 36),
                      child: Text(
                        'No quests found. Accepting new quests above!',
                        style: TextStyle(color: Colors.white30, fontSize: 12, fontStyle: FontStyle.italic),
                      ),
                    ),
                  )
                : ListView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: filteredTasks.length,
                    itemBuilder: (context, index) {
                      final task = filteredTasks[index];
                      final pColor = _getPriorityColor(task.priority);
  
                      int xpVal = 10;
                      int goldVal = 5;
                      if (task.priority == 'medium') { xpVal = 15; goldVal = 10; }
                      else if (task.priority == 'high') { xpVal = 25; goldVal = 20; }
  
                      return TweenAnimationBuilder<double>(
                        key: ValueKey(task.id),
                        tween: Tween<double>(begin: 0.0, end: 1.0),
                        duration: const Duration(milliseconds: 300),
                        curve: Curves.easeOutCubic,
                        builder: (context, value, child) {
                          return Transform.translate(
                            offset: Offset(0, 10 * (1 - value)),
                            child: Opacity(
                              opacity: value,
                              child: child,
                            ),
                          );
                        },
                        child: Container(
                          margin: const EdgeInsets.only(bottom: 10),
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                          decoration: BoxDecoration(
                            color: const Color(0xFF111625),
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(color: Colors.white10),
                          ),
                          child: Row(
                            children: [
                              // Circular Checkbox
                              GestureDetector(
                                onTap: () {
                                  state.toggleTaskComplete(task, !task.completed);
                                },
                                child: Container(
                                  width: 22,
                                  height: 22,
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    color: task.completed ? const Color(0xFF10B981) : Colors.black38,
                                    border: Border.all(
                                      color: task.completed ? const Color(0xFF10B981) : Colors.white54,
                                      width: 2,
                                    ),
                                  ),
                                  child: task.completed
                                      ? const Icon(Icons.check, size: 12, color: Colors.white)
                                      : null,
                                ),
                              ),
                              const SizedBox(width: 12),
  
                              // Quest text and tags
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      task.title,
                                      style: TextStyle(
                                        fontWeight: FontWeight.w600,
                                        fontSize: 13,
                                        color: task.completed ? Colors.white54 : Colors.white,
                                        decoration: task.completed ? TextDecoration.lineThrough : null,
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    Wrap(
                                      spacing: 6,
                                      runSpacing: 4,
                                      crossAxisAlignment: WrapCrossAlignment.center,
                                      children: [
                                        // Priority badge
                                        Container(
                                          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                          decoration: BoxDecoration(
                                            color: pColor.withOpacity(0.12),
                                            border: Border.all(color: pColor.withOpacity(0.35)),
                                            borderRadius: BorderRadius.circular(4),
                                          ),
                                          child: Text(
                                            task.priority.toUpperCase(),
                                            style: TextStyle(
                                              fontFamily: 'Orbitron',
                                              fontWeight: FontWeight.bold,
                                              fontSize: 7,
                                              color: pColor,
                                            ),
                                          ),
                                        ),
                                        // Reward tag
                                        Container(
                                          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                          decoration: BoxDecoration(
                                            color: const Color(0xFFEAB308).withOpacity(0.08),
                                            border: Border.all(color: const Color(0xFFEAB308).withOpacity(0.25)),
                                            borderRadius: BorderRadius.circular(4),
                                          ),
                                          child: Row(
                                            mainAxisSize: MainAxisSize.min,
                                            children: [
                                              const Text('🪙', style: TextStyle(fontSize: 8)),
                                              const SizedBox(width: 2),
                                              Text(
                                                '+${goldVal}g',
                                                style: const TextStyle(
                                                  fontFamily: 'Orbitron',
                                                  fontSize: 7,
                                                  fontWeight: FontWeight.bold,
                                                  color: Color(0xFFEAB308),
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                        // Exp tag
                                        Container(
                                          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                          decoration: BoxDecoration(
                                            color: themeColor.withOpacity(0.08),
                                            border: Border.all(color: themeColor.withOpacity(0.25)),
                                            borderRadius: BorderRadius.circular(4),
                                          ),
                                          child: Row(
                                            mainAxisSize: MainAxisSize.min,
                                            children: [
                                              const Text('🌟', style: TextStyle(fontSize: 8)),
                                              const SizedBox(width: 2),
                                              Text(
                                                '+${xpVal} XP',
                                                style: TextStyle(
                                                  fontFamily: 'Orbitron',
                                                  fontSize: 7,
                                                  fontWeight: FontWeight.bold,
                                                  color: themeColor,
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                        // Repeat daily label
                                        if (task.repeatDaily)
                                          Container(
                                            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                            decoration: BoxDecoration(
                                              color: const Color(0xFF06B6D4).withOpacity(0.08),
                                              border: Border.all(color: const Color(0xFF06B6D4).withOpacity(0.25)),
                                              borderRadius: BorderRadius.circular(4),
                                            ),
                                            child: const Row(
                                              mainAxisSize: MainAxisSize.min,
                                              children: [
                                                Text('🔄', style: TextStyle(fontSize: 8)),
                                                SizedBox(width: 2),
                                                Text(
                                                  'DAILY',
                                                  style: TextStyle(
                                                    fontFamily: 'Orbitron',
                                                    fontSize: 7,
                                                    fontWeight: FontWeight.bold,
                                                    color: Color(0xFF06B6D4),
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
  
                              // Delete button
                              IconButton(
                                icon: const Icon(Icons.delete_outline, color: Colors.white30, size: 18),
                                onPressed: () {
                                  state.deleteTask(task);
                                },
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
          ],
        ),
      ),
    );
  }

  Widget _buildFilterTab(String filter, String label) {
    final isActive = _activeFilter == filter;
    final themeColor = Theme.of(context).colorScheme.primary;

    return GestureDetector(
      onTap: () {
        setState(() {
          _activeFilter = filter;
        });
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: isActive ? themeColor.withOpacity(0.15) : Colors.transparent,
          borderRadius: BorderRadius.circular(6),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: isActive ? themeColor : Colors.white54,
            fontWeight: FontWeight.bold,
            fontSize: 11,
          ),
        ),
      ),
    );
  }
}
