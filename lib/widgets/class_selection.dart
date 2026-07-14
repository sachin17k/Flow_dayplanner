import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../state/app_state.dart';

class ClassSelectionDialog extends StatefulWidget {
  const ClassSelectionDialog({super.key});

  @override
  State<ClassSelectionDialog> createState() => _ClassSelectionDialogState();
}

class _ClassSelectionDialogState extends State<ClassSelectionDialog> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  String _selectedClass = 'chronomancer'; // default

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  Widget _buildClassOptionCard({
    required String value,
    required String title,
    required String bonus,
    required String icon,
    required Color activeColor,
  }) {
    final isSelected = _selectedClass == value;

    return GestureDetector(
      onTap: () {
        setState(() {
          _selectedClass = value;
        });
      },
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: isSelected ? activeColor.withOpacity(0.06) : const Color(0x05FFFFFF),
          border: Border.all(
            color: isSelected ? activeColor : Colors.white10,
            width: isSelected ? 2 : 1,
          ),
          borderRadius: BorderRadius.circular(8),
          boxShadow: isSelected
              ? [
                  BoxShadow(
                    color: activeColor.withOpacity(0.2),
                    blurRadius: 8,
                    spreadRadius: 1,
                  )
                ]
              : null,
        ),
        child: Row(
          children: [
            Text(
              icon,
              style: const TextStyle(fontSize: 28),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      fontFamily: 'Orbitron',
                      fontWeight: FontWeight.bold,
                      fontSize: 13,
                      color: isSelected ? activeColor : Colors.white,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    bonus,
                    style: const TextStyle(
                      color: Colors.white54,
                      fontSize: 10,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
            Radio<String>(
              value: value,
              groupValue: _selectedClass,
              activeColor: activeColor,
              onChanged: (val) {
                if (val != null) {
                  setState(() {
                    _selectedClass = val;
                  });
                }
              },
            ),
          ],
        ),
      ),
    );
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
          physics: const BouncingScrollPhysics(),
          child: Form(
            key: _formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Center(
                  child: Text(
                    'Character Customization',
                    style: TextStyle(
                      fontFamily: 'Orbitron',
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                
                // Name Field
                const Text(
                  'Enter Hero Name',
                  style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: Colors.white70),
                ),
                const SizedBox(height: 4),
                TextFormField(
                  controller: _nameController,
                  style: const TextStyle(fontSize: 13, color: Colors.white),
                  maxLength: 15,
                  decoration: InputDecoration(
                    counterText: '',
                    hintText: 'Your name...',
                    hintStyle: const TextStyle(color: Colors.white38, fontSize: 13),
                    fillColor: const Color(0xFF0A0E17),
                    filled: true,
                    contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                      borderSide: const BorderSide(color: Colors.white10),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                      borderSide: const BorderSide(color: Color(0xFF10B981)),
                    ),
                  ),
                  validator: (val) {
                    if (val == null || val.trim().isEmpty) {
                      return 'Please enter a name';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16),
                
                // Class choices
                const Text(
                  'Select Character Class',
                  style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: Colors.white70),
                ),
                const SizedBox(height: 8),
                _buildClassOptionCard(
                  value: 'chronomancer',
                  title: 'Chronomancer',
                  bonus: '+10% Structure XP (Schedule Blocks)',
                  icon: '🔮',
                  activeColor: const Color(0xFF06B6D4),
                ),
                _buildClassOptionCard(
                  value: 'focus_knight',
                  title: 'Focus Knight',
                  bonus: '+10% Focus XP (Hourglass Sessions)',
                  icon: '🛡️',
                  activeColor: const Color(0xFF8B5CF6),
                ),
                _buildClassOptionCard(
                  value: 'discipline_rogue',
                  title: 'Discipline Rogue',
                  bonus: '+10% Discipline XP (Quests Completed)',
                  icon: '⚡',
                  activeColor: const Color(0xFFF59E0B),
                ),
                const SizedBox(height: 10),
                
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF10B981),
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                  onPressed: () {
                    if (_formKey.currentState!.validate()) {
                      final name = _nameController.text.trim();
                      Provider.of<AppState>(context, listen: false)
                          .updateCharacterDetails(name, _selectedClass);
                      Navigator.of(context).pop();
                    }
                  },
                  child: const Text(
                    'Begin Adventure',
                    style: TextStyle(
                      fontFamily: 'Orbitron',
                      fontWeight: FontWeight.bold,
                      fontSize: 13,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
