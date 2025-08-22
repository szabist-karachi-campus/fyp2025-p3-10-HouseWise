import 'package:flutter/material.dart';
import 'package:housewise/admin-features/manage-complaints/presentation/widgets/req_grid_widget.dart';

class RequestCard extends StatelessWidget {
  final MaintenanceRequest request;
  final VoidCallback onApprove;
  final VoidCallback onReject;
  final VoidCallback? onViewImage; // NEW

  const RequestCard({
    super.key,
    required this.request,
    required this.onApprove,
    required this.onReject,
    this.onViewImage, // NEW
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
      color: Colors.blue,
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Request from',
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Flat No: ${request.flatNumber}',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w500,
                color: Colors.white,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              'Issue Raised: ${request.issueDate}',
              style: TextStyle(
                fontSize: 14,
                color: Colors.white,
              ),
            ),
            Text(
              'Comments: ${request.comments}',
              style: TextStyle(
                fontSize: 14,
                color: Colors.white,
              ),
            ),

            // NEW: View Image Button
            if (onViewImage != null) ...[
              const SizedBox(height: 12),
              Align(
                alignment: Alignment.centerRight,
                child: TextButton.icon(
                  onPressed: onViewImage,
                  icon: const Icon(Icons.image, color: Colors.white),
                  label: const Text(
                    'View Image',
                    style: TextStyle(color: Colors.white),
                  ),
                  style: TextButton.styleFrom(
                    foregroundColor: Colors.white,
                  ),
                ),
              ),
            ],

            const SizedBox(height: 16),
            request.isResolved
                ? Center(
                    child: Text(
                      request.isApproved ? 'Approved' : 'Rejected',
                      style: TextStyle(
                        color: request.isApproved
                            ? Colors.green[300]
                            : Colors.red[300],
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),
                  )
                : Padding(
                    padding: const EdgeInsets.only(top: 8.0),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: [
                        Flexible(
                          child: InkWell(
                            onTap: onApprove,
                            child: const CircleAvatar(
                              backgroundColor: Colors.green,
                              radius: 20,
                              child: Icon(Icons.check, color: Colors.white),
                            ),
                          ),
                        ),
                        const SizedBox(width: 20),
                        Flexible(
                          child: InkWell(
                            onTap: onReject,
                            child: const CircleAvatar(
                              backgroundColor: Colors.red,
                              radius: 20,
                              child: Icon(Icons.close, color: Colors.white),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
          ],
        ),
      ),
    );
  }
}
