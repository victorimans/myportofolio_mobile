import 'package:flutter/material.dart';
import 'package:myportofolio_mobile/screens/project_form.dart';
import 'package:myportofolio_mobile/widgets/left_drawer.dart';

class ExperienceFormPage extends StatefulWidget {
  const ExperienceFormPage({super.key});

  @override
  State<ExperienceFormPage> createState() => _ExperienceFormPageState();
}

class _ExperienceFormPageState extends State<ExperienceFormPage> {
  final _formKey = GlobalKey<FormState>();
  final _startController = TextEditingController();
  final _endController = TextEditingController();
  DateTime? _startDate;
  DateTime? _endDate;
  bool _ongoing = false;
  final Map<String, String> _textValues = {};

  void _showSummary() {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    _formKey.currentState!.save();
    final location = _textValues['Lokasi'] ?? '';
    showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Ringkasan Pengalaman'),
        content: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text('Posisi/Jabatan: ${_textValues['Posisi/Jabatan']}'),
              Text(
                'Perusahaan/Organisasi: ${_textValues['Perusahaan/Organisasi']}',
              ),
              Text(
                'Lokasi: ${location.isEmpty ? 'Tidak dicantumkan' : location}',
              ),
              Text(
                'Tanggal mulai: ${MaterialLocalizations.of(context).formatFullDate(_startDate!)}',
              ),
              Text(
                'Tanggal selesai: ${_ongoing ? 'Masih berlangsung' : MaterialLocalizations.of(context).formatFullDate(_endDate!)}',
              ),
              Text('Deskripsi: ${_textValues['Deskripsi']}'),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Tutup'),
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    _startController.dispose();
    _endController.dispose();
    super.dispose();
  }

  Widget _dateField({required bool start}) {
    final label = start ? 'Tanggal mulai' : 'Tanggal selesai';
    return Padding(
      padding: const EdgeInsets.all(8.0),
      child: TextFormField(
        controller: start ? _startController : _endController,
        readOnly: true,
        enabled: start || !_ongoing,
        decoration: InputDecoration(
          labelText: label,
          suffixIcon: const Icon(Icons.calendar_today),
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(5.0)),
        ),
        onTap: () async {
          final today = DateUtils.dateOnly(DateTime.now());
          final date = await showDatePicker(
            context: context,
            initialDate: (start ? _startDate : _endDate) ?? today,
            firstDate: DateTime(1),
            lastDate: today,
          );
          if (date == null || !mounted) return;
          setState(() {
            if (start) {
              _startDate = date;
              _startController.text = MaterialLocalizations.of(context)
                  .formatMediumDate(date);
            } else {
              _endDate = date;
              _endController.text = MaterialLocalizations.of(context)
                  .formatMediumDate(date);
            }
          });
        },
        validator: (_) {
          if (!start && _ongoing) return null;
          final date = start ? _startDate : _endDate;
          if (date == null) return '$label wajib dipilih!';
          if (date.isAfter(DateUtils.dateOnly(DateTime.now()))) {
            return '$label tidak boleh setelah hari ini!';
          }
          if (!start && _startDate != null && date.isBefore(_startDate!)) {
            return 'Tanggal selesai tidak boleh sebelum tanggal mulai!';
          }
          return null;
        },
      ),
    );
  }

  Widget _textField(
    String label,
    int limit, {
    int maxLines = 1,
    bool required = true,
  }) {
    return Padding(
      padding: const EdgeInsets.all(8.0),
      child: TextFormField(
        maxLines: maxLines,
        onSaved: (value) => _textValues[label] = value?.trim() ?? '',
        decoration: InputDecoration(
          labelText: label,
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(5.0)),
        ),
        validator: (value) {
          final text = value?.trim() ?? '';
          if (required && text.isEmpty) {
            return '$label tidak boleh kosong!';
          }
          if (text.characters.length > limit) {
            return '$label maksimal $limit karakter!';
          }
          return null;
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Center(child: Text('Form Pengalaman')),
        backgroundColor: Colors.indigo,
        foregroundColor: Colors.white,
      ),
      drawer: LeftDrawer(
        onHomeTap: () {
          Navigator.popUntil(context, (route) => route.isFirst);
        },
        onExperienceTap: () => Navigator.pop(context),
        onAddProjectTap: () {
          Navigator.pop(context);
          Navigator.push(
            context,
            MaterialPageRoute<void>(
              builder: (context) => const ProjectFormPage(),
            ),
          );
        },
      ),
      body: Form(
        key: _formKey,
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _textField('Posisi/Jabatan', 100),
              _textField('Perusahaan/Organisasi', 150),
              _textField('Lokasi', 100, required: false),
              _dateField(start: true),
              CheckboxListTile(
                title: const Text('Masih berlangsung'),
                value: _ongoing,
                onChanged: (value) {
                  setState(() {
                    _ongoing = value ?? false;
                    if (_ongoing) {
                      _endDate = null;
                      _endController.clear();
                    }
                  });
                },
              ),
              _dateField(start: false),
              _textField('Deskripsi', 1000, maxLines: 5),
              Center(
                child: Padding(
                  padding: const EdgeInsets.all(8.0),
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.indigo,
                      foregroundColor: Colors.white,
                    ),
                    onPressed: _showSummary,
                    child: const Text('Simpan'),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
