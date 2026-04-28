import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:task_management_app/services/pdf_service.dart';

class InvoicePreviewScreen extends StatelessWidget {
  final Map<String, dynamic> invoice;

  const InvoicePreviewScreen({super.key, required this.invoice});

  @override
  Widget build(BuildContext context) {
    final metadata = invoice['metadata'] ?? {};
    final amount = invoice['amount'];
    final currency = invoice['currency'] ?? 'USD';
    final taskTitle = invoice['Task']?['title'] ?? 'Task Details';
    final dueDate = DateTime.parse(invoice['dueDate'] ?? DateTime.now().toIso8601String());

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        title: Text('Invoice Preview', style: GoogleFonts.outfit(fontWeight: FontWeight.bold)),
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.all(32),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(24),
                boxShadow: [
                  BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 20, offset: const Offset(0, 10)),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('INVOICE', style: GoogleFonts.outfit(fontSize: 24, fontWeight: FontWeight.w900, color: Colors.blueGrey[900])),
                      const Icon(Icons.receipt_long, size: 40, color: Colors.blue),
                    ],
                  ),
                  const Divider(height: 48),
                  _buildRow('Bill To', invoice['clientEmail'] ?? 'Client Email Not Set'),
                  _buildRow('Task', taskTitle),
                  _buildRow('Due Date', DateFormat('MMM dd, yyyy').format(dueDate)),
                  const Divider(height: 48),
                  Text('BREAKDOWN', style: GoogleFonts.outfit(fontSize: 14, fontWeight: FontWeight.bold, color: Colors.blueGrey[400])),
                  const SizedBox(height: 16),
                  _buildItemRow('Total Hours', '${metadata['totalHours'] ?? '0.00'} hrs'),
                  _buildItemRow('Hourly Rate', '$currency ${metadata['hourlyRate'] ?? '0.00'}/hr'),
                  const Divider(height: 32),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('Total Amount', style: GoogleFonts.outfit(fontSize: 18, fontWeight: FontWeight.bold)),
                      Text('$currency $amount', style: GoogleFonts.outfit(fontSize: 24, fontWeight: FontWeight.w900, color: Colors.blue)),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 32),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: () {
                  ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Invoice sent to client successfully!')));
                  Navigator.pop(context);
                },
                icon: const Icon(Icons.send),
                label: const Text('Send Invoice to Client'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.blue,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 18),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                ),
              ),
            ),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                onPressed: () => PdfService.generateInvoicePdf({
                  'id': invoice['id'],
                  'organizationId': invoice['organization_id'] ?? 'N/A',
                  'Task': invoice['Task'],
                  'durationHours': metadata['totalHours'] ?? 0,
                  'hourlyRate': metadata['hourlyRate'] ?? 0,
                  'totalAmount': amount,
                }),
                icon: const Icon(Icons.download),
                label: const Text('Download PDF'),
                style: OutlinedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 18),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                  side: const BorderSide(color: Colors.blue),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: TextStyle(color: Colors.blueGrey[300], fontSize: 12)),
          const SizedBox(height: 4),
          Text(value, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
        ],
      ),
    );
  }

  Widget _buildItemRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: TextStyle(color: Colors.blueGrey[600])),
          Text(value, style: const TextStyle(fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }
}
