
import 'package:flutter/material.dart';
import 'package:capstone_romanos/models/clinical_visit.dart';
class VisitCard extends StatelessWidget {
 const VisitCard({
   super.key,
   required this.visit,
   required this.onToggleAttended,
   this.onTap,
 });
 final ClinicVisit visit;
 final VoidCallback onToggleAttended;
 final VoidCallback? onTap;

  static const Color graphite = Color(0xFF22252A);
  static const Color mistBlue = Color(0xFFCCDCEF);
  static const Color coralPink = Color(0xFFFF6674);

 String _formatTime(DateTime dt) {
   final hour = dt.hour % 12 == 0 ? 12 : dt.hour % 12;
   final minute = dt.minute.toString().padLeft(2, '0');
   final period = dt.hour >= 12 ? 'PM' : 'AM';
   return '$hour:$minute $period';
 }

@override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      decoration: BoxDecoration(
        color: visit.isAttended ? const Color(0xFFEAF1F8) : Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: visit.isAttended ? mistBlue : coralPink.withValues(alpha: 0.45),
          width: 1.2,
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        child: Row(
          children: [
            CircleAvatar(
              radius: 22,
              backgroundColor: visit.isAttended ? mistBlue : coralPink,
              child: Icon(
                visit.isAttended ? Icons.check_rounded : Icons.local_hospital_rounded,
                color: visit.isAttended ? graphite : Colors.white,
                size: 22,
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Flexible(
                        child: Text(
                          visit.studentName,
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: graphite,
                            decoration: visit.isAttended
                                ? TextDecoration.lineThrough
                                : null,
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                        decoration: BoxDecoration(
                          color: mistBlue.withValues(alpha: 0.55),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          visit.studentId,
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: graphite,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    visit.symptom,
                    style: TextStyle(
                      fontSize: 14,
                      color: graphite.withValues(alpha: 0.85),
                    ),
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      Icon(Icons.access_time, size: 13, color: graphite.withValues(alpha: 0.55)),
                      const SizedBox(width: 4),
                      Text(
                        'Logged at ${_formatTime(visit.timestamp)}',
                        style: TextStyle(
                          fontSize: 12,
                          color: graphite.withValues(alpha: 0.6),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: visit.isAttended
                        ? mistBlue
                        : coralPink.withValues(alpha: 0.16),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    visit.isAttended ? 'Attended' : 'In Queue',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: visit.isAttended ? graphite : coralPink,
                    ),
                  ),
                ),
                Checkbox(
                  value: visit.isAttended,
                  activeColor: graphite,
                  checkColor: Colors.white,
                  onChanged: (_) => onToggleAttended(),
                ),
              ],
            ),
          ],
        ),
      ),
    ),
    );
  }
}