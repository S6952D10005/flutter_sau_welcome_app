// คำสั่ง "dev mode" แบบ npm run dev: รันแอป แล้วคอยดูไฟล์
// พอเซฟไฟล์ จะ reload / restart / รันใหม่ ให้อัตโนมัติ
//
// วิธีใช้:   dart run tool/dev.dart              (เปิดบน Chrome)
//           dart run tool/dev.dart -d edge      (ส่งตัวเลือกให้ flutter run ได้)
//
// แก้ไฟล์อะไร → ทำอะไรให้
//   lib/**.dart (หน้าจอ/วิดเจ็ต)       → Hot Reload  (เร็ว, อยู่หน้าเดิม)
//   lib/main.dart, lib/constants/**  → Hot Restart (เริ่มแอปใหม่ที่หน้าแรก)
//   assets/** (รูปภาพ)               → Hot Restart
//   pubspec.yaml, web/**             → หยุดแล้วรันใหม่ทั้งหมด (+ flutter pub get)
// ถ้า Hot Reload ใช้ไม่ได้กับการแก้ครั้งนั้น จะสลับเป็น Hot Restart ให้เอง
//
// ระหว่างรันยังกดปุ่มเองได้เหมือนเดิม: r = reload, R = restart, q = ออก
import 'dart:async';
import 'dart:convert';
import 'dart:io';

enum _Action { reload, restart, rerun }

late List<String> _runArgs;
Process? _flutter;
bool _ready = false; // flutter run พร้อมรับคำสั่งแล้วหรือยัง
bool _relaunching = false; // กำลังปิดเพื่อรันใหม่ (ไม่ใช่ผู้ใช้กด q)
bool _waitingReload = false; // ส่ง r ไปแล้ว กำลังรอผล
bool _pubspecChanged = false;
_Action? _pending; // งานที่รอทำตอน flutter ยังไม่พร้อม
Timer? _debounce;
final _changed = <String>{};

Future<void> main(List<String> args) async {
  _runArgs = [
    'run',
    if (!args.contains('-d')) ...['-d', 'chrome'],
    ...args,
  ];

  if (stdin.hasTerminal) {
    // ส่งปุ่มที่กดทีละตัวไปให้ flutter run (r / R / q / h ...)
    stdin.echoMode = false;
    stdin.lineMode = false;
  }
  stdin.listen((bytes) => _flutter?.stdin.add(bytes), onError: (_) {});
  ProcessSignal.sigint.watch().listen((_) => _quit());

  for (final dir in ['lib', 'assets', 'web']) {
    if (Directory(dir).existsSync()) {
      Directory(dir).watch(recursive: true).listen((e) => _onFileEvent(e.path));
    }
  }
  Directory.current.watch().listen((e) {
    if (_name(e.path) == 'pubspec.yaml') _onFileEvent(e.path);
  });

  _log(
    'Watching lib/, assets/, web/ and pubspec.yaml — save a file to update the app.',
  );
  await _start();
}

Future<void> _start() async {
  _ready = false;
  _log('Starting: flutter ${_runArgs.join(' ')}');
  final p = await Process.start('flutter', _runArgs, runInShell: true);
  _flutter = p;
  _pipe(p.stdout, stdout);
  _pipe(p.stderr, stderr);
  unawaited(
    p.exitCode.then((code) {
      if (identical(_flutter, p) && !_relaunching) {
        _log('flutter run exited ($code).');
        exit(code);
      }
    }),
  );
}

void _pipe(Stream<List<int>> from, IOSink to) {
  from
      .transform(const Utf8Decoder(allowMalformed: true))
      .transform(const LineSplitter())
      .listen((line) {
        to.writeln(line);
        _onFlutterOutput(line);
      });
}

void _onFlutterOutput(String line) {
  if (!_ready && line.contains('Flutter run key commands')) {
    _ready = true;
    final pending = _pending;
    _pending = null;
    if (pending != null) _perform(pending);
    return;
  }
  if (!_waitingReload) return;
  final lower = line.toLowerCase();
  if (lower.contains('hot reload rejected') ||
      lower.contains('hot restart instead') ||
      lower.contains('requires a hot restart') ||
      lower.contains('requires a full restart') ||
      lower.contains('reload is not supported')) {
    _waitingReload = false;
    _log('Hot Reload not enough for this change → Hot Restart');
    _send('R');
  } else if (lower.contains('reloaded ') || lower.contains('restarted ')) {
    _waitingReload = false;
  }
}

void _onFileEvent(String path) {
  final p = path.replaceAll('\\', '/');
  // ข้ามไฟล์ชั่วคราวของ editor
  if (p.endsWith('~') || p.endsWith('.tmp') || p.contains('/.')) return;
  _changed.add(p);
  _debounce?.cancel();
  _debounce = Timer(const Duration(milliseconds: 400), _flush);
}

void _flush() {
  if (_changed.isEmpty) return;
  var action = _Action.reload;
  for (final p in _changed) {
    _Action a;
    if (p.endsWith('pubspec.yaml')) {
      _pubspecChanged = true;
      a = _Action.rerun;
    } else if (p.contains('web/')) {
      a = _Action.rerun;
    } else if (p.contains('assets/') ||
        p.endsWith('lib/main.dart') ||
        p.contains('lib/constants/')) {
      a = _Action.restart;
    } else if (p.endsWith('.dart')) {
      a = _Action.reload;
    } else {
      continue;
    }
    if (a.index > action.index) action = a;
  }
  // แสดงเฉพาะชื่อไฟล์จริง (ข้ามชื่อโฟลเดอร์ / ไฟล์ชั่วคราวที่ไม่มีนามสกุล)
  final names = _changed.map(_name).where((n) => n.contains('.')).toSet();
  if (names.isEmpty) {
    _changed.clear();
    return;
  }
  _changed.clear();
  _log('Changed: ${names.join(', ')}');

  if (!_ready && action != _Action.rerun) {
    // flutter ยังโหลดไม่เสร็จ → เก็บไว้ทำทีหลัง (เอางานที่หนักกว่า)
    if (_pending == null || action.index > _pending!.index) _pending = action;
    return;
  }
  _perform(action);
}

void _perform(_Action action) {
  switch (action) {
    case _Action.reload:
      _log('Hot Reload');
      _waitingReload = true;
      _send('r');
    case _Action.restart:
      _log('Hot Restart');
      _send('R');
    case _Action.rerun:
      unawaited(_relaunch());
  }
}

Future<void> _relaunch() async {
  if (_relaunching) return;
  _relaunching = true;
  _log('Project settings changed → stopping and running again');
  await _stopFlutter();
  if (_pubspecChanged) {
    _pubspecChanged = false;
    _log('flutter pub get');
    final r = await Process.run('flutter', ['pub', 'get'], runInShell: true);
    stdout.write(r.stdout);
    stderr.write(r.stderr);
  }
  _relaunching = false;
  await _start();
}

Future<void> _stopFlutter() async {
  final p = _flutter;
  if (p == null) return;
  _send('q');
  final code = await p.exitCode.timeout(
    const Duration(seconds: 15),
    onTimeout: () => -1,
  );
  if (code == -1) {
    // ปิดไม่ลง → บังคับปิดทั้งชุด process
    if (Platform.isWindows) {
      await Process.run('taskkill', ['/PID', '${p.pid}', '/T', '/F']);
    } else {
      p.kill(ProcessSignal.sigkill);
    }
  }
}

Future<void> _quit() async {
  _relaunching = true; // กันไม่ให้ exit ซ้ำจาก exitCode listener
  await _stopFlutter();
  exit(0);
}

void _send(String key) {
  try {
    _flutter?.stdin.write(key);
  } catch (_) {}
}

String _name(String path) => path.replaceAll('\\', '/').split('/').last;

void _log(String message) => stdout.writeln('\x1B[36m[dev]\x1B[0m $message');
