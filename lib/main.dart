import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:archive/archive.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:http/http.dart' as http;
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:url_launcher/url_launcher.dart';

const purple = Color(0xFF25004F);
const deepPurple = Color(0xFF41008A);
const gold = Color(0xFFFFC32B);
const api = 'https://api.github.com';

void main() => runApp(const BabaApp());

class BabaApp extends StatelessWidget {
  const BabaApp({super.key});
  @override
  Widget build(BuildContext context) => MaterialApp(
    debugShowCheckedModeBanner: false,
    title: 'صانع تطبيقات بابا لبش',
    theme: ThemeData(
      useMaterial3: true,
      fontFamily: 'Roboto',
      colorScheme: ColorScheme.fromSeed(seedColor: deepPurple),
      scaffoldBackgroundColor: const Color(0xFFF8F3FF),
    ),
    home: const DeveloperGatePage(),
  );
}


class DeveloperGatePage extends StatefulWidget {
  const DeveloperGatePage({super.key});
  @override
  State<DeveloperGatePage> createState() => _DeveloperGatePageState();
}

class _DeveloperGatePageState extends State<DeveloperGatePage> {
  final password = TextEditingController();
  final secure = const FlutterSecureStorage();
  bool busy = false, hide = true;
  String error = '';

  Future<String> _storedPassword() async {
    return await secure.read(key: 'developer_gate_password') ?? '2242';
  }

  Future<void> _enter() async {
    setState(() { busy = true; error = ''; });
    final saved = await _storedPassword();
    if (!mounted) return;
    if (password.text == saved) {
      Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const AuthPage()));
    } else {
      setState(() { error = 'كلمة المرور غير صحيحة.'; busy = false; });
    }
  }

  Future<void> _changePassword() async {
    final old = TextEditingController();
    final next = TextEditingController();
    final confirm = TextEditingController();
    final ok = await showDialog<bool>(context: context, builder: (ctx) => AlertDialog(
      title: const Text('تغيير كلمة مرور المطوّر'),
      content: SingleChildScrollView(child: Column(mainAxisSize: MainAxisSize.min, children: [
        TextField(controller: old, obscureText: true, keyboardType: TextInputType.number,
          decoration: const InputDecoration(labelText: 'كلمة المرور الحالية')),
        TextField(controller: next, obscureText: true, keyboardType: TextInputType.number,
          decoration: const InputDecoration(labelText: 'كلمة المرور الجديدة')),
        TextField(controller: confirm, obscureText: true, keyboardType: TextInputType.number,
          decoration: const InputDecoration(labelText: 'تأكيد كلمة المرور الجديدة')),
      ])),
      actions: [
        TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('إلغاء')),
        FilledButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('حفظ')),
      ],
    ));
    if (ok != true) return;
    final saved = await _storedPassword();
    if (old.text != saved) {
      setState(() => error = 'كلمة المرور الحالية غير صحيحة.');
    } else if (next.text.trim().length < 4 || next.text != confirm.text) {
      setState(() => error = 'اكتب كلمة جديدة من 4 أحرف على الأقل، وأكدها بشكل صحيح.');
    } else {
      await secure.write(key: 'developer_gate_password', value: next.text);
      setState(() { error = 'تم تغيير كلمة مرور المطوّر.'; password.clear(); });
    }
    old.dispose(); next.dispose(); confirm.dispose();
  }

  @override
  void dispose() { password.dispose(); super.dispose(); }

  @override
  Widget build(BuildContext context) => Scaffold(
    body: Container(
      decoration: const BoxDecoration(gradient: LinearGradient(
        colors: [Color(0xFF120022), purple, Color(0xFF5100A5)],
        begin: Alignment.topCenter, end: Alignment.bottomCenter)),
      child: SafeArea(child: Center(child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: ConstrainedBox(constraints: const BoxConstraints(maxWidth: 440),
          child: Column(children: [
            const Icon(Icons.lock_person, color: gold, size: 86),
            const Text('دخول المطوّر', style: TextStyle(color: gold, fontSize: 29, fontWeight: FontWeight.w900)),
            const Text('صانع تطبيقات 『 بابا لبش 』',
              textAlign: TextAlign.center, style: TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.bold)),
            const SizedBox(height: 28),
            TextField(controller: password, obscureText: hide, keyboardType: TextInputType.number,
              decoration: InputDecoration(
                filled: true, fillColor: Colors.white, hintText: 'كلمة مرور المطوّر',
                prefixIcon: const Icon(Icons.key),
                suffixIcon: IconButton(onPressed: () => setState(() => hide = !hide),
                  icon: Icon(hide ? Icons.visibility : Icons.visibility_off)),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide.none))),
            if (error.isNotEmpty) Padding(padding: const EdgeInsets.all(10),
              child: Text(error, textAlign: TextAlign.center, style: const TextStyle(color: Colors.orangeAccent))),
            const SizedBox(height: 16),
            SizedBox(width: double.infinity, height: 54, child: FilledButton(
              style: FilledButton.styleFrom(backgroundColor: gold, foregroundColor: purple),
              onPressed: busy ? null : _enter,
              child: busy ? const CircularProgressIndicator() : const Text('دخول',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)))),
            const SizedBox(height: 8),
            TextButton.icon(onPressed: _changePassword,
              icon: const Icon(Icons.password, color: Colors.white),
              label: const Text('تغيير كلمة مرور المطوّر', style: TextStyle(color: Colors.white))),
            OutlinedButton.icon(
              style: OutlinedButton.styleFrom(foregroundColor: Colors.white, side: const BorderSide(color: gold)),
              onPressed: () async {
                final uri = Uri.parse('https://wa.me/201113375050?text=${Uri.encodeComponent('مرحباً، أريد طلب صلاحية الدخول إلى تطبيق صانع تطبيقات بابا لبش.')}');
                await launchUrl(uri, mode: LaunchMode.externalApplication);
              },
              icon: const Icon(Icons.chat), label: const Text('التواصل مع المطوّر عبر واتساب')),
          ]),
        ),
      )))),
  );
}

class AuthPage extends StatefulWidget {
  const AuthPage({super.key});
  @override
  State<AuthPage> createState() => _AuthPageState();
}

class _AuthPageState extends State<AuthPage> {
  final user = TextEditingController();
  final phone = TextEditingController();
  final pass = TextEditingController();
  bool register = false, busy = false, hide = true;
  String error = '';

  Future<void> submit() async {
    final u = user.text.trim(), p = pass.text;
    if (u.isEmpty || p.length < 4 || (register && phone.text.trim().isEmpty)) {
      setState(() => error = 'أكمل البيانات، وكلمة المرور 4 أحرف على الأقل.');
      return;
    }
    setState(() { busy = true; error = ''; });
    try {
      final prefs = await SharedPreferences.getInstance();
      final key = 'account_${u.toLowerCase()}';
      if (register) {
        if (prefs.containsKey(key)) throw Exception('اسم المستخدم مسجل بالفعل.');
        await prefs.setString(key, jsonEncode({'password': p, 'phone': phone.text.trim()}));
      } else {
        final raw = prefs.getString(key);
        if (raw == null || (jsonDecode(raw)['password'] != p)) {
          throw Exception('اسم المستخدم أو كلمة المرور غير صحيحة.');
        }
      }
      await prefs.setString('active_user', u);
      if (!mounted) return;
      Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => HomePage(username: u)));
    } catch (e) {
      setState(() => error = e.toString().replaceFirst('Exception: ', ''));
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    body: Container(
      decoration: const BoxDecoration(gradient: LinearGradient(
        colors: [Color(0xFF120022), purple, Color(0xFF5100A5)],
        begin: Alignment.topCenter, end: Alignment.bottomCenter)),
      child: SafeArea(child: Center(child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: ConstrainedBox(constraints: const BoxConstraints(maxWidth: 440),
          child: Column(children: [
            const Icon(Icons.workspace_premium, color: gold, size: 86),
            const Text('صانع تطبيقات', style: TextStyle(color: gold, fontSize: 29, fontWeight: FontWeight.w900)),
            const Text('『 بابا لبش 』', style: TextStyle(color: Colors.white, fontSize: 34, fontWeight: FontWeight.w900)),
            const SizedBox(height: 26),
            Text(register ? 'إنشاء حساب جديد' : 'أدخل بيانات الدخول',
              style: const TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold)),
            const SizedBox(height: 18),
            _field(user, 'اسم المستخدم', Icons.person),
            if (register) ...[
              const SizedBox(height: 10), _field(phone, 'رقم الهاتف', Icons.phone, type: TextInputType.phone),
            ],
            const SizedBox(height: 10),
            TextField(controller: pass, obscureText: hide, decoration: InputDecoration(
              filled: true, fillColor: Colors.white, hintText: 'كلمة المرور',
              prefixIcon: const Icon(Icons.lock), suffixIcon: IconButton(
                onPressed: () => setState(() => hide = !hide),
                icon: Icon(hide ? Icons.visibility : Icons.visibility_off)),
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide.none))),
            if (error.isNotEmpty) Padding(padding: const EdgeInsets.all(8),
              child: Text(error, style: const TextStyle(color: Colors.orangeAccent))),
            const SizedBox(height: 18),
            SizedBox(width: double.infinity, height: 54, child: FilledButton(
              style: FilledButton.styleFrom(backgroundColor: gold, foregroundColor: purple),
              onPressed: busy ? null : submit,
              child: busy ? const CircularProgressIndicator() : Text(register ? 'تسجيل حساب' : 'دخول',
                style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)))),
            TextButton(onPressed: () => setState(() { register = !register; error = ''; }),
              child: Text(register ? 'لديك حساب بالفعل؟ تسجيل الدخول' : 'إنشاء حساب جديد',
                style: const TextStyle(color: Colors.white))),
            const SizedBox(height: 12),
            OutlinedButton.icon(
              style: OutlinedButton.styleFrom(
                foregroundColor: Colors.white,
                side: const BorderSide(color: gold, width: 1.5),
              ),
              onPressed: () async {
                final uri = Uri.parse(
                  'https://wa.me/201113375050?text=${Uri.encodeComponent('مرحباً، أريد طلب كلمة مرور الدخول إلى تطبيق صانع تطبيقات بابا لبش.')}',
                );
                if (!await launchUrl(uri, mode: LaunchMode.externalApplication) && mounted) {
                  setState(() => error = 'تعذر فتح واتساب. تأكد من تثبيته أو افتح الرقم يدوياً.');
                }
              },
              icon: const Icon(Icons.chat),
              label: const Text('طلب كلمة المرور من المطور عبر واتساب'),
            ),
            const SizedBox(height: 12),
            const Text('الحسابات هنا محفوظة على هذا الجهاز فقط',
              style: TextStyle(color: Colors.white70, fontSize: 12)),
          ]),
        ),
      )))),
  );

  Widget _field(TextEditingController c, String hint, IconData icon, {TextInputType type = TextInputType.text}) =>
    TextField(controller: c, keyboardType: type, decoration: InputDecoration(
      filled: true, fillColor: Colors.white, hintText: hint, prefixIcon: Icon(icon),
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide.none)));
}

class HomePage extends StatefulWidget {
  final String username;
  const HomePage({super.key, required this.username});
  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final owner = TextEditingController(), repo = TextEditingController();
  final token = TextEditingController();
  final secure = const FlutterSecureStorage();
  String status = 'ارفع مشروع ZIP لبدء البناء';
  String runId = '', artifactId = '', artifactName = '';
  String? apkPath;
  bool busy = false;
  double progress = 0;
  Timer? timer;

  @override
  void initState() {
    super.initState();
    _loadConfig();
  }
  Future<void> _loadConfig() async {
    final p = await SharedPreferences.getInstance();
    owner.text = p.getString('gh_owner') ?? '';
    repo.text = p.getString('gh_repo') ?? '';
    token.text = await secure.read(key: 'gh_token') ?? '';
    if (mounted) setState(() {});
  }
  Future<void> _saveConfig() async {
    final p = await SharedPreferences.getInstance();
    await p.setString('gh_owner', owner.text.trim());
    await p.setString('gh_repo', repo.text.trim());
    await secure.write(key: 'gh_token', value: token.text.trim());
    _msg('تم حفظ إعدادات GitHub بأمان على الجهاز.');
  }
  Map<String,String> get headers => {
    'Accept':'application/vnd.github+json',
    'Authorization':'Bearer ${token.text.trim()}',
    'X-GitHub-Api-Version':'2022-11-28',
    'Content-Type':'application/json',
  };
  String get base => '$api/repos/${owner.text.trim()}/${repo.text.trim()}';

  Future<dynamic> request(String method, String url, {Object? body, bool binary = false}) async {
    final uri = Uri.parse(url);
    late http.Response r;
    if (method == 'GET') {
      r = await http.get(uri, headers: headers);
    } else if (method == 'PUT') {
      r = await http.put(uri, headers: headers, body: jsonEncode(body));
    } else if (method == 'POST') {
      r = await http.post(uri, headers: headers, body: jsonEncode(body));
    } else {
      throw Exception('طلب غير مدعوم');
    }
    if (r.statusCode < 200 || r.statusCode >= 300) {
      String message = r.body;
      try { message = jsonDecode(r.body)['message'] ?? message; } catch (_) {}
      throw Exception('GitHub (${r.statusCode}): $message');
    }
    if (r.body.isEmpty) return {};
    return jsonDecode(r.body);
  }

  Future<void> pickAndBuild() async {
    if (owner.text.trim().isEmpty || repo.text.trim().isEmpty || token.text.trim().isEmpty) {
      _msg('افتح إعدادات GitHub وأدخل اسم المستخدم والمستودع ومفتاح الوصول.');
      return;
    }
    final picked = await FilePicker.platform.pickFiles(type: FileType.custom, allowedExtensions: ['zip'], withData: true);
    if (picked == null) return;
    final bytes = picked.files.single.bytes;
    if (bytes == null) { _msg('تعذر قراءة الملف. اختره مرة أخرى.'); return; }
    setState(() { busy = true; progress = .1; status = 'جارٍ رفع ملف المشروع...'; apkPath = null; });
    try {
      final branchInfo = await request('GET', '$base');
      final branch = branchInfo['default_branch'] ?? 'main';
      final path = 'incoming/project.zip';
      await request('PUT', '$base/contents/$path', body: {
        'message':'Upload project ZIP from Baba Labsh app',
        'content':base64Encode(bytes),
        'branch':branch,
      });
      setState(() { progress = .35; status = 'تم رفع الملف، جارٍ تشغيل البناء...'; });
      await Future.delayed(const Duration(seconds: 2));
      final runs = await request('GET', '$base/actions/runs?per_page=10');
      final list = (runs['workflow_runs'] as List?) ?? [];
      final candidates = list.where((x) => x['event'] == 'push' || x['event'] == 'workflow_dispatch').toList();
      if (candidates.isEmpty) throw Exception('لم يظهر تشغيل للبناء. تأكد من وجود build.yml في المستودع.');
      runId = candidates.first['id'].toString();
      setState(() { progress = .55; status = 'جارٍ بناء APK...'; });
      _poll();
    } catch (e) {
      setState(() { busy = false; status = 'فشل: ${e.toString()}'; });
    }
  }

  void _poll() {
    timer?.cancel();
    timer = Timer.periodic(const Duration(seconds: 12), (_) async {
      try {
        final run = await request('GET', '$base/actions/runs/$runId');
        final s = run['status'];
        if (s == 'completed') {
          timer?.cancel();
          if (run['conclusion'] != 'success') throw Exception('فشل البناء. افتح سجل GitHub Actions لمعرفة السبب.');
          final data = await request('GET', '$base/actions/runs/$runId/artifacts');
          final arts = (data['artifacts'] as List?) ?? [];
          if (arts.isEmpty) throw Exception('اكتمل البناء لكن لم يتم العثور على ملف APK.');
          artifactId = arts.first['id'].toString();
          artifactName = arts.first['name'].toString();
          setState(() { progress = 1; status = 'تم البناء بنجاح! اضغط تحميل APK.'; busy = false; });
        } else {
          setState(() { progress = (progress + .04).clamp(.55, .9); status = 'جارٍ بناء التطبيق...'; });
        }
      } catch (e) {
        timer?.cancel();
        if (mounted) setState(() { busy = false; status = 'فشل: $e'; });
      }
    });
  }

  Future<void> downloadApk() async {
    if (artifactId.isEmpty) return;
    setState(() { busy = true; status = 'جارٍ تنزيل ملف البناء...'; });
    try {
      final url = '$base/actions/artifacts/$artifactId/zip';
      final response = await http.get(Uri.parse(url), headers: headers);
      if (response.statusCode != 200) throw Exception('تعذر تنزيل الـ artifact (${response.statusCode}).');
      final archive = ZipDecoder().decodeBytes(response.bodyBytes);
      final apk = archive.files.where((f) => f.isFile && f.name.toLowerCase().endsWith('.apk')).toList();
      if (apk.isEmpty) throw Exception('ملف APK غير موجود داخل الأرشيف.');
      final dir = await getApplicationDocumentsDirectory();
      final file = File('${dir.path}/BabaLabsh-${DateTime.now().millisecondsSinceEpoch}.apk');
      await file.writeAsBytes(apk.first.content as List<int>);
      setState(() { apkPath = file.path; busy = false; status = 'تم تنزيل APK داخل التطبيق: ${file.path}'; });
    } catch (e) {
      setState(() { busy = false; status = 'تعذر التنزيل: $e'; });
    }
  }

  void _msg(String s) => ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(s)));
  @override
  void dispose() { timer?.cancel(); owner.dispose(); repo.dispose(); token.dispose(); super.dispose(); }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(backgroundColor: purple, foregroundColor: Colors.white,
      title: const Text('صانع تطبيقات بابا لبش', style: TextStyle(fontWeight: FontWeight.bold)),
      actions: [IconButton(onPressed: _settings, icon: const Icon(Icons.settings))]),
    body: ListView(padding: const EdgeInsets.all(18), children: [
      Container(padding: const EdgeInsets.all(20), decoration: BoxDecoration(
        gradient: const LinearGradient(colors:[purple, deepPurple]),
        borderRadius: BorderRadius.circular(22)),
        child: const Column(children:[
          Icon(Icons.android, color: Color(0xFF7CFF36), size: 54),
          Text('اصنع تطبيقك بسهولة واحترافية', textAlign: TextAlign.center,
            style: TextStyle(color: gold, fontSize: 21, fontWeight: FontWeight.w900)),
          Text('ارفع مشروع Flutter بصيغة ZIP ثم تابع بناء APK',
            textAlign: TextAlign.center, style: TextStyle(color: Colors.white)),
        ])),
      const SizedBox(height: 18),
      Row(children:[
        Expanded(child: _tile('رفع ملف ZIP', Icons.upload_file, Colors.blue, pickAndBuild)),
        const SizedBox(width: 12),
        Expanded(child: _tile('متابعة البناء', Icons.rocket_launch, Colors.green, () {
          if (runId.isEmpty) _msg('ارفع مشروع ZIP أولاً.');
          else _poll();
        })),
      ]),
      const SizedBox(height: 12),
      Row(children:[
        Expanded(child: _tile('تحميل APK', Icons.download, Colors.orange, downloadApk)),
        const SizedBox(width: 12),
        Expanded(child: _tile('إعدادات GitHub', Icons.settings, deepPurple, _settings)),
      ]),
      const SizedBox(height: 18),
      Card(child: Padding(padding: const EdgeInsets.all(16), child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children:[
        const Text('حالة البناء', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
        const SizedBox(height: 12),
        LinearProgressIndicator(value: progress),
        const SizedBox(height: 12),
        Text(status, textAlign: TextAlign.center),
        if (busy) const Padding(padding: EdgeInsets.all(12), child: Center(child: CircularProgressIndicator())),
        if (apkPath != null) SelectableText(apkPath!, textAlign: TextAlign.center),
      ]))),
      const SizedBox(height: 14),
      OutlinedButton.icon(onPressed: () async {
        final p = await SharedPreferences.getInstance(); await p.remove('active_user');
        if (!context.mounted) return;
        Navigator.pushAndRemoveUntil(context, MaterialPageRoute(builder: (_) => const AuthPage()), (_) => false);
      }, icon: const Icon(Icons.logout), label: const Text('تسجيل الخروج')),
      const Center(child: Text('معاً نصنع المستقبل ⭐', style: TextStyle(color: deepPurple, fontWeight: FontWeight.bold))),
    ]),
  );

  Widget _tile(String title, IconData icon, Color color, VoidCallback action) =>
    Material(color: color, borderRadius: BorderRadius.circular(18), child: InkWell(
      onTap: busy ? null : action, borderRadius: BorderRadius.circular(18),
      child: Padding(padding: const EdgeInsets.symmetric(vertical: 22, horizontal: 8),
        child: Column(children:[Icon(icon, color: Colors.white, size: 34),
          const SizedBox(height: 8), Text(title, textAlign: TextAlign.center,
            style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold))]))));

  void _settings() {
    showDialog(context: context, builder: (ctx) => AlertDialog(
      title: const Text('إعدادات GitHub'),
      content: SingleChildScrollView(child: Column(mainAxisSize: MainAxisSize.min, children:[
        TextField(controller: owner, decoration: const InputDecoration(labelText:'اسم مستخدم GitHub')),
        TextField(controller: repo, decoration: const InputDecoration(labelText:'اسم المستودع (Repository)')),
        TextField(controller: token, obscureText:true, decoration: const InputDecoration(labelText:'GitHub Personal Access Token')),
        const SizedBox(height: 8),
        const Text('يلزم Token بصلاحيات Contents: Read and write و Actions: Read. لا تشارك المفتاح مع أحد.',
          style: TextStyle(fontSize: 12)),
      ])),
      actions:[
        TextButton(onPressed:()=>Navigator.pop(ctx), child:const Text('إلغاء')),
        FilledButton(onPressed:() async { await _saveConfig(); if (ctx.mounted) Navigator.pop(ctx); }, child:const Text('حفظ')),
      ]));
  }
}
