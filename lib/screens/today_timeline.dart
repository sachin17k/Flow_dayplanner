import 'dart:async';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../state/app_state.dart';
import '../models/schedule_block.dart';

int _timeToMinutes(String timeStr) {
  try {
    final parts = timeStr.split(':').map(int.parse).toList();
    return parts[0] * 60 + parts[1];
  } catch (e) {
    return 0;
  }
}

class TodayTimelineScreen extends StatefulWidget {
  const TodayTimelineScreen({super.key});

  @override
  State<TodayTimelineScreen> createState() => _TodayTimelineScreenState();
}

class _TodayTimelineScreenState extends State<TodayTimelineScreen> {
  Timer? _minuteTimer;
  DateTime _currentTime = DateTime.now();
  DateTime _selectedDate = DateTime.now();

  bool _isToday(DateTime date) {
    final now = DateTime.now();
    return date.year == now.year && date.month == now.month && date.day == now.day;
  }

  bool _isTomorrow(DateTime date) {
    final tomorrow = DateTime.now().add(const Duration(days: 1));
    return date.year == tomorrow.year && date.month == tomorrow.month && date.day == tomorrow.day;
  }

  @override
  void initState() {
    super.initState();
    // Refresh indicator line position every minute
    _minuteTimer = Timer.periodic(const Duration(seconds: 60), (timer) {
      if (mounted) {
        setState(() {
          _currentTime = DateTime.now();
        });
      }
    });
  }

  @override
  void dispose() {
    _minuteTimer?.cancel();
    super.dispose();
  }

  String _getLocalDateString(DateTime date) {
    return '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
  }

  void _computeOverlaps(List<ScheduleBlock> blocks) {
    for (final b in blocks) {
      b.startMin = _timeToMinutes(b.startTime);
      b.endMin = _timeToMinutes(b.endTime);
      b.colIndex = -1;
      b.totalCols = 1;
    }

    blocks.sort((a, b) => a.startMin.compareTo(b.startMin));

    final Map<String, List<ScheduleBlock>> overlapsMap = {};
    for (final b in blocks) {
      overlapsMap[b.id] = [];
      for (final other in blocks) {
        if (other.id == b.id) continue;
        final bool overlaps = (b.startMin >= other.startMin && b.startMin < other.endMin) ||
            (b.endMin > other.startMin && b.endMin <= other.endMin) ||
            (other.startMin >= b.startMin && other.startMin < b.endMin);
        if (overlaps) {
          overlapsMap[b.id]!.add(other);
        }
      }
    }

    for (final b in blocks) {
      final Set<int> occupiedCols = {};
      for (final other in overlapsMap[b.id]!) {
        if (other.colIndex != -1) {
          occupiedCols.add(other.colIndex);
        }
      }

      int col = 0;
      while (occupiedCols.contains(col)) {
        col++;
      }
      b.colIndex = col;
    }

    for (final b in blocks) {
      int maxCol = b.colIndex;
      for (final other in overlapsMap[b.id]!) {
        if (other.colIndex > maxCol) {
          maxCol = other.colIndex;
        }
      }
      b.totalCols = maxCol + 1;
    }
  }

  void _showAddBlockDialog(BuildContext context, Color themeColor) {
    showDialog(
      context: context,
      builder: (context) => AddBlockDialog(
        themeColor: themeColor,
        initialDate: _selectedDate,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = Provider.of<AppState>(context);
    final themeColor = Theme.of(context).colorScheme.primary;

    final selectedDateStr = _getLocalDateString(_selectedDate);
    final int dayOfWeek = _selectedDate.weekday == 7 ? 0 : _selectedDate.weekday; // Convert Dart Mon=1, Sun=7 to Sun=0, Mon=1 index

    // Filter schedule blocks matching selected date
    final todayBlocks = state.schedule.where((block) {
      if (block.repeatType == 'single') {
        return block.date == selectedDateStr;
      } else if (block.repeatType == 'weekdays') {
        return (dayOfWeek >= 1 && dayOfWeek <= 5);
      } else if (block.repeatType == 'custom') {
        return block.repeatDays.contains(dayOfWeek);
      }
      return false;
    }).toList();

    _computeOverlaps(todayBlocks);

    // Timeline math parameters: 6:00 to 23:00 span = 17 hours = 1020 mins. Total height = 850px.
    const double hourHeight = 50.0;
    const double totalHeight = 17 * hourHeight; // 850.0
    const double labelWidth = 65.0;

    // Time indicator offset calculation
    final currentMin = _currentTime.hour * 60 + _currentTime.minute;
    final showIndicator = _isToday(_selectedDate) && currentMin >= 360 && currentMin <= 1380;
    final double indicatorTop = showIndicator 
        ? ((currentMin - 360) / 1020.0) * totalHeight 
        : 0.0;

    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      _isToday(_selectedDate)
                          ? "Today's Timeline"
                          : _isTomorrow(_selectedDate)
                              ? "Tomorrow's Timeline"
                              : "Timeline",
                      style: const TextStyle(
                        fontFamily: 'Orbitron',
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        GestureDetector(
                          onTap: () {
                            setState(() {
                              _selectedDate = _selectedDate.subtract(const Duration(days: 1));
                            });
                          },
                          child: const Icon(Icons.arrow_left, color: Colors.white70, size: 20),
                        ),
                        const SizedBox(width: 4),
                        GestureDetector(
                          onTap: () async {
                            final picked = await showDatePicker(
                              context: context,
                              initialDate: _selectedDate,
                              firstDate: DateTime.now().subtract(const Duration(days: 365)),
                              lastDate: DateTime.now().add(const Duration(days: 365)),
                              builder: (context, child) {
                                return Theme(
                                  data: Theme.of(context).copyWith(
                                    colorScheme: ColorScheme.dark(
                                      primary: themeColor,
                                      surface: const Color(0xFF111625),
                                      onSurface: Colors.white,
                                    ),
                                    dialogBackgroundColor: const Color(0xFF111625),
                                  ),
                                  child: child!,
                                );
                              },
                            );
                            if (picked != null) {
                              setState(() {
                                _selectedDate = picked;
                              });
                            }
                          },
                          child: Text(
                            _getCurrentDateDisplayStr(_selectedDate),
                            style: const TextStyle(
                              color: Colors.white54,
                              fontSize: 11,
                              decoration: TextDecoration.underline,
                            ),
                          ),
                        ),
                        const SizedBox(width: 4),
                        GestureDetector(
                          onTap: () {
                            setState(() {
                              _selectedDate = _selectedDate.add(const Duration(days: 1));
                            });
                          },
                          child: const Icon(Icons.arrow_right, color: Colors.white70, size: 20),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              ElevatedButton.icon(
                icon: const Icon(Icons.add, size: 16),
                label: const Text(
                  'Time Block',
                  style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: themeColor,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(6),
                  ),
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                ),
                onPressed: () => _showAddBlockDialog(context, themeColor),
              ),
            ],
          ),
          const SizedBox(height: 16),
          
          // Timeline Scrolling Area
          Expanded(
            child: Container(
              decoration: BoxDecoration(
                color: const Color(0xFF111625),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.white10),
              ),
              child: SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 10),
                child: LayoutBuilder(
                  builder: (context, constraints) {
                    final availableWidth = constraints.maxWidth - labelWidth - 10;
                    
                    return Stack(
                      children: [
                        // 1. Grid Hourly separator lines
                        Column(
                          children: List.generate(18, (index) {
                            final int hour = 6 + index;
                            final hourStr = '${hour.toString().padLeft(2, '0')}:00';
                            
                            return SizedBox(
                              height: hourHeight,
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  SizedBox(
                                    width: labelWidth,
                                    child: Padding(
                                      padding: const EdgeInsets.only(right: 12),
                                      child: Text(
                                        hourStr,
                                        textAlign: TextAlign.right,
                                        style: const TextStyle(
                                          fontFamily: 'Orbitron',
                                          color: Colors.white30,
                                          fontSize: 10,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                    ),
                                  ),
                                  const Expanded(
                                    child: Divider(
                                      color: Colors.white10,
                                      height: 1,
                                    ),
                                  ),
                                ],
                              ),
                            );
                          }),
                        ),

                        // 2. Positioned Blocks
                        ...todayBlocks.map((block) {
                          final double top = ((block.startMin - 360) / 1020.0) * totalHeight;
                          final double height = ((block.endMin - block.startMin) / 1020.0) * totalHeight;
                          final double width = availableWidth / block.totalCols;
                          final double left = labelWidth + (block.colIndex * width);

                          final isCompleted = block.repeatType == 'single' 
                              ? block.completed 
                              : block.completedDates.containsKey(selectedDateStr);

                          String repeatSymbol = '';
                          if (block.repeatType == 'weekdays') repeatSymbol = '🔄 Wk ';
                          if (block.repeatType == 'custom') repeatSymbol = '🔄 Cust ';

                          return Positioned(
                            top: top,
                            left: left,
                            width: width - 4,
                            height: height,
                            child: TweenAnimationBuilder<double>(
                              key: ValueKey(block.id),
                              tween: Tween<double>(begin: 0.0, end: 1.0),
                              duration: const Duration(milliseconds: 400),
                              curve: Curves.easeOutCubic,
                              builder: (context, value, child) {
                                return Transform.scale(
                                  scale: 0.95 + 0.05 * value,
                                  child: Opacity(
                                    opacity: value,
                                    child: child,
                                  ),
                                );
                              },
                              child: AnimatedContainer(
                                duration: const Duration(milliseconds: 200),
                                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                decoration: BoxDecoration(
                                  gradient: LinearGradient(
                                    colors: isCompleted
                                        ? [const Color(0xFF10B981).withOpacity(0.12), const Color(0xFF10B981).withOpacity(0.04)]
                                        : [themeColor.withOpacity(0.15), themeColor.withOpacity(0.04)],
                                  ),
                                  border: Border.all(
                                    color: isCompleted ? const Color(0xFF10B981) : themeColor,
                                  ),
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    Row(
                                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                      children: [
                                        // Custom Checkbox
                                        GestureDetector(
                                          onTap: () {
                                            state.toggleBlockComplete(block, !isCompleted, dateStr: selectedDateStr);
                                          },
                                          child: Container(
                                            width: 16,
                                            height: 16,
                                            decoration: BoxDecoration(
                                              color: isCompleted ? const Color(0xFF10B981) : Colors.black38,
                                              border: Border.all(
                                                color: isCompleted ? const Color(0xFF10B981) : themeColor,
                                              ),
                                              borderRadius: BorderRadius.circular(4),
                                            ),
                                            child: isCompleted
                                                ? const Icon(Icons.check, size: 10, color: Colors.white)
                                                : null,
                                          ),
                                        ),
                                        const SizedBox(width: 4),
                                        Expanded(
                                          child: Text(
                                            '$repeatSymbol${block.startTime}–${block.endTime}',
                                            textAlign: TextAlign.center,
                                            style: const TextStyle(
                                              fontFamily: 'Orbitron',
                                              color: Colors.white54,
                                              fontSize: 8,
                                            ),
                                            overflow: TextOverflow.ellipsis,
                                          ),
                                        ),
                                        const SizedBox(width: 4),
                                        // Delete button
                                        GestureDetector(
                                          onTap: () {
                                            state.deleteScheduleBlock(block, dateStr: selectedDateStr);
                                          },
                                          child: const Icon(
                                            Icons.close,
                                            size: 12,
                                            color: Colors.white30,
                                          ),
                                        ),
                                      ],
                                    ),
                                    Expanded(
                                      child: Center(
                                        child: Text(
                                          block.title,
                                          textAlign: TextAlign.center,
                                          style: TextStyle(
                                            fontWeight: FontWeight.bold,
                                            fontSize: 10,
                                            color: isCompleted ? Colors.white54 : Colors.white,
                                            decoration: isCompleted ? TextDecoration.lineThrough : null,
                                          ),
                                          overflow: TextOverflow.ellipsis,
                                          maxLines: 2,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          );
                        }),

                        // 3. Live Red Indicator Line
                        if (showIndicator)
                          Positioned(
                            top: indicatorTop,
                            left: labelWidth,
                            right: 0,
                            height: 2,
                            child: Stack(
                              clipBehavior: Clip.none,
                              children: [
                                Container(
                                  color: const Color(0xFFEF4444),
                                ),
                                Positioned(
                                  top: -9,
                                  left: -32,
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
                                    decoration: BoxDecoration(
                                      color: const Color(0xFFEF4444),
                                      borderRadius: BorderRadius.circular(4),
                                    ),
                                    child: Text(
                                      '${_currentTime.hour.toString().padLeft(2, '0')}:${_currentTime.minute.toString().padLeft(2, '0')}',
                                      style: const TextStyle(
                                        fontFamily: 'Orbitron',
                                        color: Colors.white,
                                        fontWeight: FontWeight.bold,
                                        fontSize: 7,
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                      ],
                    );
                  },
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  String _getCurrentDateDisplayStr(DateTime date) {
    const weekdays = ['Monday', 'Tuesday', 'Wednesday', 'Thursday', 'Friday', 'Saturday', 'Sunday'];
    const months = ['January', 'February', 'March', 'April', 'May', 'June', 'July', 'August', 'September', 'October', 'November', 'December'];
    
    return '${weekdays[date.weekday - 1]}, ${months[date.month - 1]} ${date.day}, ${date.year}';
  }
}

// -------------------------------------------------------------
// FORGE TIME BLOCK DIALOG
// -------------------------------------------------------------
class AddBlockDialog extends StatefulWidget {
  final Color themeColor;
  final DateTime? initialDate;
  const AddBlockDialog({super.key, required this.themeColor, this.initialDate});

  @override
  State<AddBlockDialog> createState() => _AddBlockDialogState();
}

class _AddBlockDialogState extends State<AddBlockDialog> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  
  TimeOfDay _startTime = const TimeOfDay(hour: 9, minute: 0);
  TimeOfDay _endTime = const TimeOfDay(hour: 10, minute: 0);
  late DateTime _selectedDate;
  String _repeatType = 'single'; // 'single' | 'weekdays' | 'custom'

  final List<bool> _customRepeatDays = List.generate(7, (_) => false); // index maps to Sun=0, Mon=1... Sat=6

  @override
  void initState() {
    super.initState();
    _selectedDate = widget.initialDate ?? DateTime.now();
  }

  @override
  void dispose() {
    _titleController.dispose();
    super.dispose();
  }

  String _timeToString(TimeOfDay time) {
    final h = time.hour.toString().padLeft(2, '0');
    final m = time.minute.toString().padLeft(2, '0');
    return '$h:$m';
  }

  Future<void> _pickTime(BuildContext context, bool isStart) async {
    final picked = await showTimePicker(
      context: context,
      initialTime: isStart ? _startTime : _endTime,
    );
    if (picked != null) {
      setState(() {
        if (isStart) {
          _startTime = picked;
        } else {
          _endTime = picked;
        }
      });
    }
  }

  Future<void> _pickDate(BuildContext context) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime.now().subtract(const Duration(days: 365)),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );
    if (picked != null) {
      setState(() {
        _selectedDate = picked;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: const Color(0xFF111625),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: const BorderSide(color: Colors.white10),
      ),
      child: Container(
        constraints: const BoxConstraints(maxWidth: 400),
        padding: const EdgeInsets.all(20),
        child: SingleChildScrollView(
          child: Form(
            key: _formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Forge Time Block',
                      style: TextStyle(
                        fontFamily: 'Orbitron',
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: widget.themeColor,
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.close, color: Colors.white54),
                      onPressed: () => Navigator.of(context).pop(),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                
                // Title
                const Text('Quest Block Title', style: TextStyle(fontSize: 10, color: Colors.white60)),
                const SizedBox(height: 4),
                TextFormField(
                  controller: _titleController,
                  style: const TextStyle(fontSize: 12, color: Colors.white),
                  decoration: InputDecoration(
                    hintText: 'e.g. Exercise, Code, Reading...',
                    hintStyle: const TextStyle(color: Colors.white38, fontSize: 12),
                    fillColor: const Color(0xFF0A0E17),
                    filled: true,
                    contentPadding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(6)),
                  ),
                  validator: (val) {
                    if (val == null || val.trim().isEmpty) return 'Enter a title';
                    return null;
                  },
                ),
                const SizedBox(height: 12),

                // Times
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text('Start Time', style: TextStyle(fontSize: 10, color: Colors.white60)),
                          const SizedBox(height: 4),
                          InkWell(
                            onTap: () => _pickTime(context, true),
                            child: Container(
                              padding: const EdgeInsets.all(8),
                              decoration: BoxDecoration(
                                color: const Color(0xFF0A0E17),
                                border: Border.all(color: Colors.white10),
                                borderRadius: BorderRadius.circular(6),
                              ),
                              child: Center(
                                child: Text(
                                  _timeToString(_startTime),
                                  style: const TextStyle(fontFamily: 'Orbitron', fontSize: 12, color: Colors.white),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text('End Time', style: TextStyle(fontSize: 10, color: Colors.white60)),
                          const SizedBox(height: 4),
                          InkWell(
                            onTap: () => _pickTime(context, false),
                            child: Container(
                              padding: const EdgeInsets.all(8),
                              decoration: BoxDecoration(
                                color: const Color(0xFF0A0E17),
                                border: Border.all(color: Colors.white10),
                                borderRadius: BorderRadius.circular(6),
                              ),
                              child: Center(
                                child: Text(
                                  _timeToString(_endTime),
                                  style: const TextStyle(fontFamily: 'Orbitron', fontSize: 12, color: Colors.white),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),

                // Repeat Type
                const Text('Repeat Interval', style: TextStyle(fontSize: 10, color: Colors.white60)),
                const SizedBox(height: 4),
                DropdownButtonFormField<String>(
                  value: _repeatType,
                  dropdownColor: const Color(0xFF111625),
                  decoration: InputDecoration(
                    fillColor: const Color(0xFF0A0E17),
                    filled: true,
                    contentPadding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(6)),
                  ),
                  style: const TextStyle(fontSize: 12, color: Colors.white),
                  items: const [
                    DropdownMenuItem(value: 'single', child: Text('Single Day')),
                    DropdownMenuItem(value: 'weekdays', child: Text('Weekdays (Mon-Fri)')),
                    DropdownMenuItem(value: 'custom', child: Text('Custom Days')),
                  ],
                  onChanged: (val) {
                    if (val != null) {
                      setState(() {
                        _repeatType = val;
                      });
                    }
                  },
                ),
                const SizedBox(height: 12),

                // Conditional Day/Date picker inputs
                if (_repeatType == 'single') ...[
                  const Text('Date', style: TextStyle(fontSize: 10, color: Colors.white60)),
                  const SizedBox(height: 4),
                  InkWell(
                    onTap: () => _pickDate(context),
                    child: Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: const Color(0xFF0A0E17),
                        border: Border.all(color: Colors.white10),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            '${_selectedDate.year}-${_selectedDate.month.toString().padLeft(2, '0')}-${_selectedDate.day.toString().padLeft(2, '0')}',
                            style: const TextStyle(fontFamily: 'Orbitron', fontSize: 12, color: Colors.white),
                          ),
                          const Icon(Icons.calendar_today, size: 14, color: Colors.white54),
                        ],
                      ),
                    ),
                  ),
                ],
                if (_repeatType == 'custom') ...[
                  const Text('Select Repeat Days', style: TextStyle(fontSize: 10, color: Colors.white60)),
                  const SizedBox(height: 6),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: List.generate(7, (index) {
                      // Index maps to Sunday=0, Monday=1, ..., Saturday=6
                      const labels = ['S', 'M', 'T', 'W', 'T', 'F', 'S'];
                      final isSelected = _customRepeatDays[index];
                      
                      return GestureDetector(
                        onTap: () {
                          setState(() {
                            _customRepeatDays[index] = !isSelected;
                          });
                        },
                        child: Container(
                          width: 32,
                          height: 32,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: isSelected ? widget.themeColor.withOpacity(0.2) : const Color(0xFF0A0E17),
                            border: Border.all(
                              color: isSelected ? widget.themeColor : Colors.white10,
                            ),
                            boxShadow: isSelected
                                ? [BoxShadow(color: widget.themeColor.withOpacity(0.3), blurRadius: 4)]
                                : null,
                          ),
                          child: Center(
                            child: Text(
                              labels[index],
                              style: TextStyle(
                                fontFamily: 'Orbitron',
                                fontSize: 11,
                                fontWeight: FontWeight.bold,
                                color: isSelected ? Colors.white : Colors.white54,
                              ),
                            ),
                          ),
                        ),
                      );
                    }),
                  ),
                ],
                
                const SizedBox(height: 20),
                
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    TextButton(
                      child: const Text('Cancel', style: TextStyle(color: Colors.white54)),
                      onPressed: () => Navigator.of(context).pop(),
                    ),
                    const SizedBox(width: 8),
                    ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: widget.themeColor,
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
                      ),
                      onPressed: () {
                        if (_formKey.currentState!.validate()) {
                          final title = _titleController.text.trim();
                          final startStr = _timeToString(_startTime);
                          final endStr = _timeToString(_endTime);
                          
                          // Validate bounds
                          final startM = _timeToMinutes(startStr);
                          final endM = _timeToMinutes(endStr);
                          if (startM < 360 || startM > 1380 || endM < 360 || endM > 1380) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(content: Text('Error: Times must fall within 6:00 AM - 11:00 PM')),
                            );
                            return;
                          }
                          if (endM <= startM) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(content: Text('Error: End time must fall after start time')),
                            );
                            return;
                          }

                          String dateStr = '';
                          List<int> repeatDays = [];

                          if (_repeatType == 'single') {
                            dateStr = '${_selectedDate.year}-${_selectedDate.month.toString().padLeft(2, '0')}-${_selectedDate.day.toString().padLeft(2, '0')}';
                          } else if (_repeatType == 'custom') {
                            for (int i = 0; i < 7; i++) {
                              if (_customRepeatDays[i]) {
                                repeatDays.add(i);
                              }
                            }
                            if (repeatDays.isEmpty) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(content: Text('Error: Select at least one repeat day')),
                              );
                              return;
                            }
                          }

                          Provider.of<AppState>(context, listen: false).addScheduleBlock(
                            title,
                            startStr,
                            endStr,
                            _repeatType,
                            dateStr,
                            repeatDays,
                          );

                          Navigator.of(context).pop();
                        }
                      },
                      child: const Text('Schedule Block', style: TextStyle(fontWeight: FontWeight.bold)),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
