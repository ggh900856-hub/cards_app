import 'dart:io';
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:gal/gal.dart';
import 'package:image_picker/image_picker.dart';

void main() => runApp(const CardsApp());

class CardsApp extends StatelessWidget {
  const CardsApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'بطاقات وشهادات',
      locale: const Locale('ar'),
      supportedLocales: const [Locale('ar')],
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      theme: ThemeData(
        useMaterial3: true,
        colorSchemeSeed: const Color(0xFF1B5E8C),
      ),
      home: const HomeScreen(),
    );
  }
}

// ---------------------------------------------------------------------------
// حفظ أي تصميم كصورة في المعرض
// ---------------------------------------------------------------------------
Future<void> saveBoundaryToGallery(
    BuildContext context, GlobalKey key, String prefix) async {
  final messenger = ScaffoldMessenger.of(context);
  try {
    final boundary =
        key.currentContext!.findRenderObject() as RenderRepaintBoundary;
    final ratio = 1800 / boundary.size.width;
    final ui.Image image = await boundary.toImage(pixelRatio: ratio);
    final data = await image.toByteData(format: ui.ImageByteFormat.png);
    final bytes = data!.buffer.asUint8List();
    await Gal.putImageBytes(bytes,
        name: '${prefix}_${DateTime.now().millisecondsSinceEpoch}');
    messenger.showSnackBar(
        const SnackBar(content: Text('تم الحفظ في المعرض ✅')));
  } catch (e) {
    messenger.showSnackBar(SnackBar(content: Text('تعذر الحفظ: $e')));
  }
}

Widget buildField(TextEditingController c, String label,
    {TextInputType? type, int maxLines = 1, ValueChanged<String>? onChanged}) {
  return Padding(
    padding: const EdgeInsets.only(bottom: 12),
    child: TextField(
      controller: c,
      keyboardType: type,
      maxLines: maxLines,
      onChanged: onChanged,
      decoration: InputDecoration(
        labelText: label,
        border: const OutlineInputBorder(),
      ),
    ),
  );
}

// ---------------------------------------------------------------------------
// الشاشة الرئيسية
// ---------------------------------------------------------------------------
class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  Widget _tile(BuildContext context, IconData icon, String title, String sub,
      Widget page) {
    return Card(
      elevation: 3,
      margin: const EdgeInsets.only(bottom: 16),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: () =>
            Navigator.push(context, MaterialPageRoute(builder: (_) => page)),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Row(
            children: [
              Icon(icon, size: 48, color: Theme.of(context).colorScheme.primary),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title,
                        style: const TextStyle(
                            fontSize: 20, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 4),
                    Text(sub, style: const TextStyle(color: Colors.black54)),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('بطاقات وشهادات')),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            _tile(context, Icons.badge, 'بطاقة شخصية افتراضية',
                'املأ البيانات وصمم بطاقتك', const IdCardScreen()),
            _tile(context, Icons.workspace_premium, 'شهادة تقدير',
                'اكتب البيانات واحفظ الشهادة كصورة', const CertificateScreen()),
          ],
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// قسم البطاقة الشخصية الافتراضية
// ---------------------------------------------------------------------------
class IdCardScreen extends StatefulWidget {
  const IdCardScreen({super.key});

  @override
  State<IdCardScreen> createState() => _IdCardScreenState();
}

class _IdCardScreenState extends State<IdCardScreen> {
  final _key = GlobalKey();
  final _name = TextEditingController();
  final _mother = TextEditingController();
  final _age = TextEditingController();
  final _job = TextEditingController();
  final _address = TextEditingController();
  final _number = TextEditingController();
  File? _photo;

  @override
  void dispose() {
    for (final c in [_name, _mother, _age, _job, _address, _number]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _pickPhoto() async {
    final x = await ImagePicker()
        .pickImage(source: ImageSource.gallery, imageQuality: 90);
    if (x != null) setState(() => _photo = File(x.path));
  }

  String _v(TextEditingController c) =>
      c.text.trim().isEmpty ? '—' : c.text.trim();

  Widget _row(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 7),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 70,
            child: Text('$label:',
                style: const TextStyle(
                    fontSize: 12.5,
                    color: Color(0xFF5A6B7B),
                    fontWeight: FontWeight.w600)),
          ),
          Expanded(
            child: Text(value,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                    fontSize: 14.5,
                    color: Color(0xFF0D1B2A),
                    fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }

  Widget _card() {
    return RepaintBoundary(
      key: _key,
      child: FittedBox(
        child: SizedBox(
          width: 420,
          height: 265,
          child: Container(
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFFE8F1F8), Color(0xFFCFE0EE)],
                begin: Alignment.topRight,
                end: Alignment.bottomLeft,
              ),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: const Color(0xFF1B5E8C), width: 3),
            ),
            child: Column(
              children: [
                Container(
                  height: 42,
                  alignment: Alignment.center,
                  decoration: const BoxDecoration(
                    color: Color(0xFF1B5E8C),
                    borderRadius:
                        BorderRadius.vertical(top: Radius.circular(12)),
                  ),
                  child: const Text('بطاقة تعريف شخصية',
                      style: TextStyle(
                          color: Colors.white,
                          fontSize: 18,
                          fontWeight: FontWeight.bold)),
                ),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(14, 12, 14, 4),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              _row('الاسم', _v(_name)),
                              _row('اسم الأم', _v(_mother)),
                              _row('العمر', _v(_age)),
                              _row('الوظيفة', _v(_job)),
                              _row('العنوان', _v(_address)),
                            ],
                          ),
                        ),
                        const SizedBox(width: 12),
                        Container(
                          width: 95,
                          height: 120,
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(
                                color: const Color(0xFF1B5E8C), width: 2),
                          ),
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(6),
                            child: _photo == null
                                ? const Icon(Icons.person,
                                    size: 60, color: Color(0xFF9FB3C4))
                                : Image.file(_photo!, fit: BoxFit.cover),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 14),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text('الرقم:',
                          style: TextStyle(
                              fontSize: 12.5,
                              color: Color(0xFF5A6B7B),
                              fontWeight: FontWeight.w600)),
                      Text(_v(_number),
                          textDirection: TextDirection.ltr,
                          style: const TextStyle(
                              fontSize: 16,
                              letterSpacing: 2,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFF0D1B2A))),
                    ],
                  ),
                ),
                const SizedBox(height: 6),
                Container(
                  height: 24,
                  alignment: Alignment.center,
                  decoration: const BoxDecoration(
                    color: Color(0xFFB71C1C),
                    borderRadius:
                        BorderRadius.vertical(bottom: Radius.circular(12)),
                  ),
                  child: const Text('بطاقة افتراضية - غير رسمية',
                      style: TextStyle(
                          color: Colors.white,
                          fontSize: 11.5,
                          fontWeight: FontWeight.bold)),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('بطاقة شخصية افتراضية')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _card(),
          const SizedBox(height: 20),
          OutlinedButton.icon(
            onPressed: _pickPhoto,
            icon: const Icon(Icons.add_a_photo),
            label: const Text('اختيار الصورة الشخصية'),
          ),
          const SizedBox(height: 16),
          buildField(_name, 'الاسم', onChanged: (_) => setState(() {})),
          buildField(_mother, 'اسم الأم', onChanged: (_) => setState(() {})),
          buildField(_age, 'العمر',
              type: TextInputType.number, onChanged: (_) => setState(() {})),
          buildField(_job, 'الوظيفة', onChanged: (_) => setState(() {})),
          buildField(_address, 'العنوان', onChanged: (_) => setState(() {})),
          buildField(_number, 'الرقم',
              type: TextInputType.number, onChanged: (_) => setState(() {})),
          const SizedBox(height: 8),
          FilledButton.icon(
            onPressed: () => saveBoundaryToGallery(context, _key, 'id_card'),
            icon: const Icon(Icons.save_alt),
            label: const Padding(
              padding: EdgeInsets.symmetric(vertical: 12),
              child: Text('حفظ البطاقة كصورة', style: TextStyle(fontSize: 16)),
            ),
          ),
          const SizedBox(height: 24),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// قسم شهادة التقدير
// ---------------------------------------------------------------------------
class CertificateScreen extends StatefulWidget {
  const CertificateScreen({super.key});

  @override
  State<CertificateScreen> createState() => _CertificateScreenState();
}

class _CertificateScreenState extends State<CertificateScreen> {
  final _key = GlobalKey();
  final _name = TextEditingController();
  final _reason = TextEditingController();
  final _date = TextEditingController();
  final _issuer = TextEditingController();

  @override
  void initState() {
    super.initState();
    final n = DateTime.now();
    _date.text = '${n.year}/${n.month}/${n.day}';
  }

  @override
  void dispose() {
    for (final c in [_name, _reason, _date, _issuer]) {
      c.dispose();
    }
    super.dispose();
  }

  String _v(TextEditingController c, [String empty = '................']) =>
      c.text.trim().isEmpty ? empty : c.text.trim();

  Widget _certificate() {
    const gold = Color(0xFFB8860B);
    return RepaintBoundary(
      key: _key,
      child: FittedBox(
        child: SizedBox(
          width: 620,
          height: 440,
          child: Container(
            padding: const EdgeInsets.all(10),
            color: const Color(0xFFFFFBF0),
            child: Container(
              decoration: BoxDecoration(
                border: Border.all(color: gold, width: 5),
              ),
              padding: const EdgeInsets.all(6),
              child: Container(
                decoration: BoxDecoration(
                  border: Border.all(color: gold, width: 1.5),
                ),
                padding:
                    const EdgeInsets.symmetric(horizontal: 30, vertical: 18),
                child: Column(
                  children: [
                    const Icon(Icons.workspace_premium, size: 56, color: gold),
                    const Text('شهادة تقدير',
                        style: TextStyle(
                            fontSize: 38,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF5C3D00))),
                    const SizedBox(height: 10),
                    const Text('تُمنح هذه الشهادة إلى',
                        style:
                            TextStyle(fontSize: 18, color: Color(0xFF444444))),
                    const SizedBox(height: 8),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.only(bottom: 4),
                      decoration: const BoxDecoration(
                        border: Border(
                            bottom: BorderSide(color: gold, width: 1.5)),
                      ),
                      child: Text(_v(_name),
                          textAlign: TextAlign.center,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                              fontSize: 30,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFF1B5E8C))),
                    ),
                    const SizedBox(height: 14),
                    Expanded(
                      child: Text(
                        _v(_reason, 'وذلك تقديرًا لجهوده المتميزة وعطائه المستمر'),
                        textAlign: TextAlign.center,
                        maxLines: 4,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                            fontSize: 19, height: 1.6, color: Color(0xFF333333)),
                      ),
                    ),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Column(
                          children: [
                            const Text('التاريخ',
                                style: TextStyle(
                                    fontSize: 13, color: Color(0xFF777777))),
                            Text(_v(_date, '----/--/--'),
                                style: const TextStyle(
                                    fontSize: 16, fontWeight: FontWeight.bold)),
                          ],
                        ),
                        Column(
                          children: [
                            const Text('المُصدِر / التوقيع',
                                style: TextStyle(
                                    fontSize: 13, color: Color(0xFF777777))),
                            Text(_v(_issuer, '................'),
                                style: const TextStyle(
                                    fontSize: 16, fontWeight: FontWeight.bold)),
                          ],
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('شهادة تقدير')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _certificate(),
          const SizedBox(height: 20),
          buildField(_name, 'اسم المُكرَّم', onChanged: (_) => setState(() {})),
          buildField(_reason, 'نص التقدير (سبب التكريم)',
              maxLines: 3, onChanged: (_) => setState(() {})),
          buildField(_date, 'التاريخ', onChanged: (_) => setState(() {})),
          buildField(_issuer, 'اسم المُصدِر / الجهة',
              onChanged: (_) => setState(() {})),
          const SizedBox(height: 8),
          FilledButton.icon(
            onPressed: () =>
                saveBoundaryToGallery(context, _key, 'certificate'),
            icon: const Icon(Icons.save_alt),
            label: const Padding(
              padding: EdgeInsets.symmetric(vertical: 12),
              child: Text('حفظ الشهادة كصورة', style: TextStyle(fontSize: 16)),
            ),
          ),
          const SizedBox(height: 24),
        ],
      ),
    );
  }
}