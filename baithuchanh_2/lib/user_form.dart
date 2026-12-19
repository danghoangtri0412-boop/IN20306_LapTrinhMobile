import 'package:material_ui/material_ui.dart';

class UserForm extends StatefulWidget {
  const UserForm({super.key});

  @override
  State<UserForm> createState() => _UserFormState();
}

class _UserFormState extends State<UserForm> {
  final _formKey = GlobalKey<FormState>();
  final _hoController = TextEditingController();
  final _tenController = TextEditingController();
  final _ngaySinhController = TextEditingController();
  String _gioiTinh = 'Nam';
  double _tuoi = 0;

  String? _validateTren3(String? value) {
    if (value == null || value.trim().length <= 3) {
      return 'Phải nhập hơn 3 ký tự';
    }
    return null;
  }

  Future<void> _chonNgay() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: DateTime(2000),
      firstDate: DateTime(1900),
      lastDate: DateTime.now(),
    );
    if (picked != null) {
      _ngaySinhController.text = '${picked.day}/${picked.month}/${picked.year}';
    }
  }

  void _gui() {
    if (_formKey.currentState!.validate()) {
      final hoTen = '${_hoController.text} ${_tenController.text}';

      showDialog(
        context: context,
        builder: (ctx) => AlertDialog(
          title: const Text('Chúc mừng!'),
          content: Text('Chúc mừng $hoTen đã đăng ký thành công.'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Đóng'),
            ),
          ],
        ),
      );

      _formKey.currentState!.reset();
      _hoController.clear();
      _tenController.clear();
      _ngaySinhController.clear();
      setState(() {
        _gioiTinh = 'Nam';
        _tuoi = 0;
      });
    }
  }

  @override
  void dispose() {
    _hoController.dispose();
    _tenController.dispose();
    _ngaySinhController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: TextFormField(
                    controller: _hoController,
                    decoration: const InputDecoration(
                      labelText: 'Họ',
                      border: OutlineInputBorder(),
                    ),
                    validator: _validateTren3,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: TextFormField(
                    controller: _tenController,
                    decoration: const InputDecoration(
                      labelText: 'Tên',
                      border: OutlineInputBorder(),
                    ),
                    validator: _validateTren3,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            const Text('Giới tính'),
            RadioGroup<String>(
              groupValue: _gioiTinh,
              onChanged: (value) {
                setState(() {
                  _gioiTinh = value!;
                });
              },
              child: const Row(
                children: [
                  Radio<String>(value: 'Nam'),
                  Text('Nam'),
                  SizedBox(width: 24),
                  Radio<String>(value: 'Nữ'),
                  Text('Nữ'),
                ],
              ),
            ),
            const SizedBox(height: 8),
            Text('Độ tuổi: ${_tuoi.round()}'),
            Slider(
              value: _tuoi,
              min: 0,
              max: 100,
              divisions: 100,
              label: _tuoi.round().toString(),
              onChanged: (value) {
                setState(() {
                  _tuoi = value;
                });
              },
            ),
            const SizedBox(height: 8),
            TextFormField(
              controller: _ngaySinhController,
              readOnly: true,
              onTap: _chonNgay,
              decoration: InputDecoration(
                labelText: 'Ngày sinh',
                border: const OutlineInputBorder(),
                suffixIcon: IconButton(
                  icon: const Icon(Icons.calendar_today),
                  onPressed: _chonNgay,
                ),
              ),
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return 'Vui lòng chọn ngày sinh';
                }
                return null;
              },
            ),
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(onPressed: _gui, child: const Text('Gửi')),
            ),
          ],
        ),
      ),
    );
  }
}
