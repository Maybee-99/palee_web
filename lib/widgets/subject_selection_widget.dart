import 'package:flutter/material.dart';
import 'package:skeletonizer/skeletonizer.dart';

/// Widget for selecting subjects with one level per subject
class SubjectSelectionWidget extends StatefulWidget {
  final Map<String, Map<String, dynamic>> subjectsData;
  final Map<String, String> selectedSubjects; // Map<subject, selectedLevel>
  final Function(Map<String, String>) onChanged;
  final bool isLoading;

  const SubjectSelectionWidget({
    super.key,
    required this.subjectsData,
    required this.selectedSubjects,
    required this.onChanged,
    this.isLoading = false,
  });

  @override
  State<SubjectSelectionWidget> createState() =>
      _SubjectSelectionWidgetState();
}

class _SubjectSelectionWidgetState extends State<SubjectSelectionWidget> {
  late Map<String, String> _localSelection;

  @override
  void initState() {
    super.initState();
    _localSelection = Map.from(widget.selectedSubjects);
  }

  @override
  void didUpdateWidget(covariant SubjectSelectionWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.selectedSubjects != widget.selectedSubjects) {
      _localSelection = Map.from(widget.selectedSubjects);
    }
  }

  void _updateSelection(String subject, String? level) {
    if (widget.isLoading) return;

    setState(() {
      if (level == null || level.isEmpty) {
        _localSelection.remove(subject);
      } else {
        _localSelection[subject] = level;
      }
    });
    widget.onChanged(Map.from(_localSelection));
  }

  Widget _buildSubjectTile({
    required String subjectName,
    required IconData icon,
    required List<String> levels,
  }) {
    final selectedLevel = _localSelection[subjectName];

    return AnimatedContainer(
      duration: const Duration(milliseconds: 250),
      curve: Curves.easeInOut,
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: selectedLevel != null
              ? Colors.blue.shade600
              : Colors.grey.shade300,
          width: selectedLevel != null ? 2 : 1,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(selectedLevel != null ? 0.1 : 0.05),
            blurRadius: selectedLevel != null ? 12 : 6,
            offset: Offset(0, selectedLevel != null ? 4 : 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                height: 40,
                width: 40,
                decoration: BoxDecoration(
                  color: selectedLevel != null
                      ? Colors.blue.shade50
                      : Colors.grey.shade50,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  icon,
                  color: selectedLevel != null
                      ? Colors.blue.shade700
                      : Colors.grey.shade600,
                  size: 22,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      subjectName,
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: Colors.grey.shade900,
                        fontSize: 16,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'ເລືອກລະດັບດຽວຕໍ່ວິຊາ',
                      style: TextStyle(
                        color: Colors.grey.shade500,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
              if (selectedLevel != null)
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  decoration: BoxDecoration(
                    color: Colors.blue.shade50,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.check_circle,
                        size: 18,
                        color: Colors.blue.shade700,
                      ),
                      const SizedBox(width: 6),
                      Text(
                        selectedLevel,
                        style: TextStyle(
                          color: Colors.blue.shade800,
                          fontWeight: FontWeight.bold,
                          fontSize: 13,
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ),
          const SizedBox(height: 14),
          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: levels.map((level) {
              final isSelected = selectedLevel == level;
              return ChoiceChip(
                label: Text(level),
                selected: isSelected,
                onSelected: widget.isLoading
                    ? null
                    : (selected) {
                        if (selected) {
                          _updateSelection(subjectName, level);
                        } else {
                          _updateSelection(subjectName, null);
                        }
                      },
                selectedColor: Colors.blue.shade100,
                backgroundColor: Colors.grey.shade50,
                labelStyle: TextStyle(
                  color: isSelected
                      ? Colors.blue.shade800
                      : Colors.grey.shade700,
                  fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
                  fontSize: 13,
                ),
                side: BorderSide(
                  color: isSelected
                      ? Colors.blue.shade600
                      : Colors.grey.shade300,
                  width: isSelected ? 2 : 1,
                ),
                avatar: isSelected
                    ? Icon(
                        Icons.star,
                        color: Colors.blue.shade700,
                        size: 16,
                      )
                    : null,
                showCheckmark: false,
                materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
              );
            }).toList(),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Skeletonizer(
      enabled: widget.isLoading,
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          border: Border.all(
            color: Colors.grey.shade300,
          ),
          borderRadius: BorderRadius.circular(16),
          color: Colors.grey.shade50,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: Colors.blue.shade50,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(
                    Icons.book,
                    color: Colors.blue.shade700,
                    size: 24,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'ເລືອກວິຊາຮຽນ *',
                        style: TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.bold,
                          color: Colors.grey.shade900,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'ນັກຮຽນສາມາດເລືອກຫຼາຍວິຊາ, ແຕ່ລະວິຊາເລືອກໄດ້ 1 ລະດັບ',
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.grey.shade600,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 10),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: Colors.blue.shade50,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text(
                    '${_localSelection.length}/${widget.subjectsData.length}',
                    style: TextStyle(
                      fontSize: 14,
                      color: Colors.blue.shade700,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                if (_localSelection.isNotEmpty && !widget.isLoading)
                  TextButton.icon(
                    onPressed: () {
                      setState(() => _localSelection.clear());
                      widget.onChanged({});
                    },
                    icon: const Icon(Icons.refresh, size: 16),
                    label: const Text('ລ້າງການເລືອກ'),
                    style: TextButton.styleFrom(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 8,
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 18),
            ...widget.subjectsData.entries.map((entry) {
              final subjectName = entry.key;
              final subjectInfo = entry.value;
              final icon = subjectInfo['icon'] as IconData;
              final levels = subjectInfo['levels'] as List<String>;

              return _buildSubjectTile(
                subjectName: subjectName,
                icon: icon,
                levels: levels,
              );
            }).toList(),
          ],
        ),
      ),
    );
  }
}
