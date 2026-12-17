import 'dart:convert';
import 'dart:io';
import 'dart:math';
import 'package:cryptography/cryptography.dart';
import 'dart:ui' as ui;
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter/gestures.dart' as gestures;
import 'package:flutter/services.dart';
import 'package:path_provider/path_provider.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:window_manager/window_manager.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  if (Platform.isWindows || Platform.isLinux) {
    await windowManager.ensureInitialized();
    const options = WindowOptions(
      title: 'OmegaCollection',
      minimumSize: Size(850, 550),
      center: true,
    );
    await windowManager.waitUntilReadyToShow(options, () async {
      await windowManager.setTitle('OmegaCollection');
      // Inicia em janela normal para evitar artefatos na primeira renderização.
      // O usuário ainda pode maximizar manualmente pelo botão do Windows.
      await windowManager.show();
      await windowManager.focus();
    });
  }
  runApp(const OmegaApp());
}

const red = Color(0xFFC81024);
const silver = Color(0xFFC7CBD2);
const bg = Color(0xFF111216);
const categories = ['Filmes', 'Séries', 'Livros', 'Jogos', 'Sites'];
const categoryOrderLabels = <String, String>{
  'recent': 'Alteração mais recente',
  'alphabetical': 'Alfabética (A–Z)',
  'count': 'Quantidade de registros',
  'manual': 'Personalizada',
};

// Case- and accent-insensitive ordering for Portuguese category names.
String categorySortName(String name) {
  var result = name.trim().toLowerCase();
  const accents = {
    'á': 'a', 'à': 'a', 'â': 'a', 'ã': 'a', 'ä': 'a',
    'é': 'e', 'è': 'e', 'ê': 'e', 'ë': 'e',
    'í': 'i', 'ì': 'i', 'î': 'i', 'ï': 'i',
    'ó': 'o', 'ò': 'o', 'ô': 'o', 'õ': 'o', 'ö': 'o',
    'ú': 'u', 'ù': 'u', 'û': 'u', 'ü': 'u', 'ç': 'c',
  };
  for (final entry in accents.entries) {
    result = result.replaceAll(entry.key, entry.value);
  }
  return result.replaceAll(RegExp(r'[\u0300-\u036f]'), '');
}

// Compare JSON-compatible data without serializing images or unchanged records.
bool sameJsonValue(dynamic a, dynamic b) {
  if (identical(a, b)) return true;
  if (a is List && b is List) {
    if (a.length != b.length) return false;
    for (var i = 0; i < a.length; i++) {
      if (!sameJsonValue(a[i], b[i])) return false;
    }
    return true;
  }
  if (a is Map && b is Map) {
    if (a.length != b.length) return false;
    for (final key in a.keys) {
      if (!b.containsKey(key) || !sameJsonValue(a[key], b[key])) return false;
    }
    return true;
  }
  return a == b;
}
Map<String, dynamic> categoryContent(Map<String, dynamic> category) =>
    Map<String, dynamic>.from(category)..remove('alteradoEm');
const builtinIcons = [Icons.movie_outlined, Icons.tv_outlined, Icons.menu_book_outlined, Icons.sports_esports_outlined, Icons.language_outlined];
IconData categoryIcon(String category) => categories.contains(category) ? builtinIcons[categories.indexOf(category)] : Icons.category_outlined;
const categoryIconChoices = <String, IconData>{
  'movie': Icons.movie,
  'tv': Icons.tv,
  'menu_book': Icons.menu_book,
  'sports_esports': Icons.sports_esports,
  'language': Icons.language,
  'music_note': Icons.music_note,
  'directions_car': Icons.directions_car,
  'directions_bike': Icons.directions_bike,
  'camera_alt': Icons.camera_alt,
  'computer': Icons.computer,
  'smartphone': Icons.smartphone,
  'headphones': Icons.headphones,
  'monetization_on': Icons.monetization_on,
  'account_balance_wallet': Icons.account_balance_wallet,
  'shopping_cart': Icons.shopping_cart,
  'home': Icons.home,
  'build': Icons.build,
  'checkroom': Icons.checkroom,
  'watch': Icons.watch,
  'flight': Icons.flight,
  'restaurant': Icons.restaurant,
  'local_cafe': Icons.local_cafe,
  'pets': Icons.pets,
  'local_florist': Icons.local_florist,
  'favorite': Icons.favorite,
  'star': Icons.star,
  'card_giftcard': Icons.card_giftcard,
  'folder': Icons.folder,
  'archive': Icons.archive,
  'school': Icons.school,
  'work': Icons.work,
  'fitness_center': Icons.fitness_center,
  'sports_soccer': Icons.sports_soccer,
  'sports_basketball': Icons.sports_basketball,
  'beach_access': Icons.beach_access,
  'landscape': Icons.landscape,
  'map': Icons.map,
  'public': Icons.public,
  'location_on': Icons.location_on,
  'train': Icons.train,
  'directions_bus': Icons.directions_bus,
  'local_shipping': Icons.local_shipping,
  'book': Icons.book,
  'library_books': Icons.library_books,
  'palette': Icons.palette,
  'brush': Icons.brush,
  'photo': Icons.photo,
  'image': Icons.image,
  'videocam': Icons.videocam,
  'mic': Icons.mic,
  'radio': Icons.radio,
  'cake': Icons.cake,
  'local_pizza': Icons.local_pizza,
  'shopping_bag': Icons.shopping_bag,
  'store': Icons.store,
  'credit_card': Icons.credit_card,
  'receipt': Icons.receipt,
  'event': Icons.event,
  'schedule': Icons.schedule,
  'alarm': Icons.alarm,
  'today': Icons.today,
  'assignment': Icons.assignment,
  'list': Icons.list,
  'grid_on': Icons.grid_on,
  'dashboard': Icons.dashboard,
  'science': Icons.science,
  'medical_services': Icons.medical_services,
  'local_hospital': Icons.local_hospital,
  'lightbulb': Icons.lightbulb,
  'agriculture': Icons.agriculture,
  'eco': Icons.eco,
  'wb_sunny': Icons.wb_sunny,
  'cloud': Icons.cloud,
  'ac_unit': Icons.ac_unit,
  'fireplace': Icons.fireplace,
  'kitchen': Icons.kitchen,
  'chair': Icons.chair,
  'bed': Icons.bed,
  'weekend': Icons.weekend,
  'child_care': Icons.child_care,
  'toys': Icons.toys,
  'extension': Icons.extension,
  'casino': Icons.casino,
  'emoji_events': Icons.emoji_events,
  'flag': Icons.flag,
  'security': Icons.security,
  'lock': Icons.lock,
  'vpn_key': Icons.vpn_key,
  'email': Icons.email,
  'chat': Icons.chat,
  'phone': Icons.phone,
  'contacts': Icons.contacts,
  'people': Icons.people,
  'person': Icons.person,
  'business': Icons.business,
  'apartment': Icons.apartment,
  'museum': Icons.museum,
  'music_video': Icons.music_video,
  'album': Icons.album,
 };
// Copies of standard categories retain their original field schema independently of their ID.
String categoryBase(Map<String, dynamic> category) {
  final id = '${category['id'] ?? ''}';
  if (categories.contains(id)) return id;
  final base = category['basePadrao'];
  return categories.contains(base) ? base as String : '';
}

IconData chosenCategoryIcon(Map<String, dynamic> category) => categoryIconChoices[category['icone']] ?? categoryIcon(categoryBase(category));
Color chosenCategoryColor(Map<String, dynamic> category) {
  final value = int.tryParse('${category['corIcone'] ?? ''}', radix: 16);
  return value != null && value >= 0 && value <= 0xFFFFFF ? Color(0xFF000000 | value) : red;
}
String newId() => DateTime.now().microsecondsSinceEpoch.toString();
Map<String, dynamic> defaultCategory(String name) => {'id': name, 'nome': name, 'padrao': true, 'oculta': false, 'campos': <dynamic>[]};

Map<String, String> standardFields(String category) => {
  if (category == 'Filmes' || category == 'Livros') 'ano': 'Ano',
  if (category == 'Livros') 'autor': 'Autor',
  if (categories.contains(category) && category != 'Sites') 'formato': 'Formato',
  if (category == 'Jogos') ...{'preco': 'Preço pago', 'situacao': 'Situação'},
  if (categories.contains(category) && category != 'Sites') 'avaliacao': 'Avaliação',
  if (category == 'Sites') 'descricao': 'Sobre o que é o site',
  if (category == 'Séries') 'temporadas': 'Temporadas',
  if (categories.contains(category) && category != 'Sites') ...{'capaBase64': 'Capa', 'colecao': 'Coleção'},
  if (categories.contains(category)) 'observacoes': 'Observações',
};
bool fieldVisible(Map<String, dynamic> category, String key) =>
    !(category['camposOcultos'] is List && (category['camposOcultos'] as List).contains(key));

Map<String, String> orderedFieldLabels(Map<String, dynamic> category) {
  final id = categoryBase(category);
  final standard = standardFields(id);
  final labels = <String, String>{
    if (id == 'Sites') 'site': 'Endereço do site' else 'nome': 'Nome',
    for (final e in standard.entries)
      if (!['colecao', 'observacoes'].contains(e.key)) e.key: e.value,
    for (final f in category['campos'] as List) 'custom:${f['id']}': '${f['nome']}',
    for (final e in standard.entries)
      if (['colecao', 'observacoes'].contains(e.key)) e.key: e.value,
  };
  final saved = category['ordemCampos'];
  final order = <String>{if (saved is List) ...saved.whereType<String>(), ...labels.keys};
  return {for (final key in order) if (labels.containsKey(key)) key: labels[key]!};
}

// Group metadata belongs to the category; records retain the original schema.
List<Map<String, dynamic>> categoryGroups(Map<String, dynamic> category) {
  final raw = category['grupos'];
  if (raw is! List) return [];
  return raw.whereType<Map>().where((g) => g['id'] is String && g['nome'] is String)
      .map((g) => <String, dynamic>{'icone': 'folder', ...Map<String, dynamic>.from(g)}).toList();
}
Map<String, dynamic> categoryWithGroups(Map<String, dynamic> category, List<Map<String, dynamic>> groups) {
  final copy = {...category}..remove('grupos');
  if (groups.isNotEmpty) copy['grupos'] = groups;
  return copy;
}
String? recordGroup(Map<String, dynamic> record) {
  final value = record['grupoId'];
  return value is String && value.isNotEmpty ? value : null;
}
Map<String, dynamic> withGroup(Map<String, dynamic> record, String? group) {
  final copy = {...record}..remove('grupoId');
  if (group != null && group.isNotEmpty) copy['grupoId'] = group;
  return copy;
}
String? groupParent(Map<String, dynamic> group) => group['paiId'] as String?;
String? parentOf(List<Map<String, dynamic>> groups, String? id) {
  for (final g in groups) {
    if (g['id'] == id) return groupParent(g);
  }
  return null;
}
List<Map<String, dynamic>> groupChildren(List<Map<String, dynamic>> groups, String? parent) =>
    groups.where((g) => groupParent(g) == parent).toList();
List<Map<String, dynamic>> groupTree(List<Map<String, dynamic>> groups) => [
  for (final g in groupChildren(groups, null)) ...[g, ...groupChildren(groups, g['id'] as String)],
];
bool groupContains(List<Map<String, dynamic>> groups, String? scope, String? recordId) =>
    scope == null || (scope == '' ? recordId == null : recordId == scope || parentOf(groups, recordId) == scope);
Map<String, dynamic> withGroupParent(Map<String, dynamic> group, String? parent) {
  final copy = {...group}..remove('paiId');
  if (parent != null) copy['paiId'] = parent;
  return copy;
}
List<Map<String, dynamic>> recordsAfterGroupDeletion(
    List<Map<String, dynamic>> records, String category, Set<String> removedIds,
    String? destination, {required bool keepRecords}) {
  bool affected(Map<String, dynamic> record) =>
      record['categoria'] == category && removedIds.contains(recordGroup(record));
  return [
    for (final record in records)
      if (!affected(record))
        record
      else if (keepRecords)
        withGroup(record, destination),
  ];
}
String groupLabel(Map<String, dynamic> category, String? group) {
  final groups = categoryGroups(category);
  for (final g in groups) {
    if (g['id'] == group) {
      final parent = groupParent(g);
      final roots = groups.where((r) => r['id'] == parent);
      return roots.isEmpty ? '${g['nome']}' : '${roots.first['nome']} / ${g['nome']}';
    }
  }
  return 'Sem grupo';
}
String statisticGroup(Map<String, dynamic> category, String? scope, String? id) {
  final groups = categoryGroups(category);
  if (scope == null) return groupLabel(category, parentOf(groups, id) ?? id);
  if (id == scope) return 'Diretamente neste grupo';
  return groupLabel(category, id);
}

int ratingValue(dynamic value) {
  final n = int.tryParse('$value') ?? 0;
  return n >= 1 && n <= 5 ? n : 0;
}

class RatingStars extends StatelessWidget {
  final int value;
  final ValueChanged<int>? onChanged;
  const RatingStars({super.key, required this.value, this.onChanged});
  @override
  Widget build(BuildContext context) => Wrap(children: [
    for (var i = 1; i <= 5; i++)
      if (onChanged == null)
        Icon(Icons.star, size: 17, color: i <= value ? Colors.amber : Colors.grey.shade700)
      else
        IconButton(tooltip: '$i estrela(s)', onPressed: () => onChanged!(value == i ? 0 : i),
          icon: Icon(Icons.star, size: 30, color: i <= value ? Colors.amber : Colors.grey.shade700)),
  ]);
}

// Scope exports include only the relevant group tree; retain ancestors of subgroups.
Map<String, dynamic> scopedCategory(Map<String, dynamic> category,
    List<Map<String, dynamic>> records, String kind, {String? groupId}) {
  if (kind == 'categoria') return {...category};
  if (kind == 'modelo') {
    // A shared model contains the schema and appearance, but no personal images or group names.
    return {...category}..remove('grupos')..remove('capaBase64')..remove('alteradoEm');
  }
  final groups = categoryGroups(category);
  final keep = <String>{};
  void include(String? id) {
    if (id == null || id.isEmpty || !keep.add(id)) return;
    final parent = parentOf(groups, id);
    if (parent != null) keep.add(parent);
  }
  for (final record in records) {
    include(recordGroup(record));
  }
  if (kind == 'grupo' && groupId != null && groupId.isNotEmpty) {
    include(groupId);
    for (final child in groupChildren(groups, groupId)) {
      include(child['id'] as String);
    }
  }
  return categoryWithGroups(category, groups.where((g) => keep.contains(g['id'])).toList());
}

String uniqueCategoryName(String original, List<Map<String, dynamic>> defs, {String? except}) {
  final names = defs.where((d) => d['id'] != except)
      .map((d) => '${d['nome']}'.trim().toLowerCase()).toSet();
  var result = original.trim();
  if (result.isEmpty) result = 'Categoria importada';
  final base = result;
  var i = 2;
  while (names.contains(result.toLowerCase())) {
    result = '$base ($i)';
    i++;
  }
  return result;
}

// Change the ID without changing the built-in record schema.
Map<String, dynamic> categoryIdentity(Map<String, dynamic> source, String id, String name) {
  final base = categoryBase(source);
  final copy = {...source, 'id': id, 'nome': name, 'padrao': categories.contains(id)};
  copy.remove('basePadrao');
  if (base.isNotEmpty && id != base) copy['basePadrao'] = base;
  return copy;
}

class Store {
  static Future<File> get file async {
    final dir = await getApplicationSupportDirectory();
    await dir.create(recursive: true);
    final id = Profiles.active?['id'];
    return File('${dir.path}${Platform.pathSeparator}${id == null ? 'omega_collection.json' : 'perfil_$id.json'}');
  }
  static Map<String, dynamic> decode(String source, {bool allowPartial = false}) {
    final root = jsonDecode(source);
    if (root is! Map || root['items'] is! List ||
        (root['version'] != 1 && root['version'] != 2 && !(allowPartial && root['version'] == 3))) {
      throw const FormatException('Arquivo de coleção incompatível.');
    }
    if (root['version'] != 1 && root['categorias'] is! List) {
      throw const FormatException('Lista de categorias ausente ou inválida no backup.');
    }
    // Version 2 stores the exact category list, including an empty list.
    // Only the older version 1 format requires implicit default categories.
    final categoryList = root['version'] != 1
        ? (root['categorias'] as List).map((e) => Map<String, dynamic>.from(e as Map)).toList()
        : categories.map(defaultCategory).toList();
    final partial = root['version'] == 3;
    final kind = partial ? root['tipoExportacao'] : null;
    if (partial && (!['categoria', 'grupo', 'selecionados', 'modelo'].contains(kind) ||
        categoryList.isEmpty || (kind != 'selecionados' && categoryList.length != 1) ||
        (kind == 'modelo' && (root['items'] as List).isNotEmpty) ||
        (kind == 'selecionados' && (root['items'] as List).isEmpty))) {
      throw const FormatException('Exportação parcial inválida.');
    }
    final names = categoryList.map((e) => e['id'].toString()).toSet();
    if (categoryList.any((c) => c['id'] is! String || c['nome'] is! String || c['campos'] is! List) || names.length != categoryList.length) {
      throw const FormatException('Categorias inválidas no backup.');
    }
    final items = (root['items'] as List).map((e) {
      if (e is! Map || !names.contains(e['categoria'])) throw const FormatException('Registro inválido no backup.');
      return Map<String, dynamic>.from(e);
    }).toList();
    for (final c in categoryList) {
      if (c['basePadrao'] != null && !categories.contains(c['basePadrao'])) {
        throw const FormatException('Modelo de categoria inválido.');
      }
      final fields = c['campos'] as List;
      if (fields.any((f) => f is! Map || f['id'] is! String || f['nome'] is! String || f['tipo'] is! String) ||
          fields.map((f) => f['id']).toSet().length != fields.length) {
        throw const FormatException('Campos personalizados inválidos.');
      }
      final groups = categoryGroups(c);
      final raw = c['grupos'];
      if (raw != null && (raw is! List || raw.length != groups.length ||
          groups.any((g) => (g['id'] as String).isEmpty || (g['nome'] as String).trim().isEmpty ||
              ['sem grupo', 'todos'].contains((g['nome'] as String).trim().toLowerCase())) ||
          groups.map((g) => jsonEncode([g['paiId'], (g['nome'] as String).trim().toLowerCase()])).toSet().length != groups.length ||
          groups.any((g) => g['paiId'] != null && (g['paiId'] is! String || g['paiId'] == g['id'] ||
              !groups.any((p) => p['id'] == g['paiId'] && p['paiId'] == null))) ||
          groups.map((g) => g['id']).toSet().length != groups.length)) {
        throw const FormatException('Grupos inválidos no backup.');
      }
      if (c['estatisticas'] != null && c['estatisticas'] is! Map) {
        throw const FormatException('Configuração de estatísticas inválida.');
      }
      final valid = groups.map((g) => g['id']).toSet();
      for (final record in items.where((r) => r['categoria'] == c['id'])) {
        if (!valid.contains(recordGroup(record))) record.remove('grupoId');
      }
    }
    return {'version': partial ? 3 : 2, 'items': items, 'categorias': categoryList, if (partial) 'tipoExportacao': kind};
  }
  static String encode(List<Map<String, dynamic>> items, List<Map<String, dynamic>> cats) =>
      const JsonEncoder.withIndent('  ').convert({'version': 2, 'categorias': cats, 'items': items});
  static String encodePartial(String kind, List<Map<String, dynamic>> records,
      List<Map<String, dynamic>> defs) =>
      const JsonEncoder.withIndent('  ').convert({
        'version': 3, 'tipoExportacao': kind, 'categorias': defs, 'items': records,
      });
  static Future<Map<String, dynamic>> load() async {
    final f = await file;
    if (!await f.exists()) return {'items': <Map<String, dynamic>>[], 'categorias': categories.map(defaultCategory).toList()};
    return decode(await f.readAsString());
  }
  static Future<void> reset() async {
    final f = await file;
    final tmp = File('${f.path}.tmp');
    if (await tmp.exists()) await tmp.delete();
    if (await f.exists()) await f.delete();
  }
  static Future<void> save(List<Map<String, dynamic>> items, List<Map<String, dynamic>> cats) async {
    final f = await file;
    final tmp = File('${f.path}.tmp');
    await tmp.writeAsString(encode(items, cats), flush: true);
    if (await f.exists()) await f.delete();
    await tmp.rename(f.path);
  }
}

class VisualSettings {
  static final font = ValueNotifier<double>(1.0);
  static double cover = 1.0;
  static String categoryOrder = 'recent';
  static Future<File> get file => Profiles.local('visual_${Profiles.active?['id'] ?? 'local'}.json');
  static Future<void> load() async {
    double nextFont = 1.0, nextCover = 1.0;
    var nextOrder = 'recent';
    try {
      final f = await file;
      if (await f.exists()) {
        final data = jsonDecode(await f.readAsString());
        if (data is Map) {
          final c = data['cover'];
          final t = data['font'];
          final order = data['categoryOrder'];
          if (order is String && categoryOrderLabels.containsKey(order)) nextOrder = order;
          if (c is num && [0.8, 1.0, 1.25].contains(c.toDouble())) nextCover = c.toDouble();
          if (t is num && t.isFinite) nextFont = t.toDouble().clamp(0.85, 1.2).toDouble();
        }
      }
    } catch (_) { /* Preferências inválidas: usar padrão. */ }
    cover = nextCover;
    categoryOrder = nextOrder;
    font.value = nextFont;
  }
  static Future<void> save(double c, double t, {String? order}) async {
    final nextOrder = order ?? categoryOrder;
    final f = await file;
    await f.writeAsString(jsonEncode({'cover': c, 'font': t, 'categoryOrder': nextOrder}), flush: true);
    cover = c;
    categoryOrder = nextOrder;
    font.value = t;
  }
}

class Profiles {
  static List<Map<String, dynamic>> entries = [];
  static Map<String, dynamic>? active;
  static Future<File> local(String name) async {
    final dir = await getApplicationSupportDirectory();
    await dir.create(recursive: true);
    return File('${dir.path}${Platform.pathSeparator}$name');
  }
  static Future<void> load() async {
    final f = await local('profiles.json');
    if (await f.exists()) {
      entries = (jsonDecode(await f.readAsString()) as List).map((e) => Map<String, dynamic>.from(e as Map)).toList();
    }
  }
  static Future<void> save() async {
    final f = await local('profiles.json');
    await f.writeAsString(const JsonEncoder.withIndent('  ').convert(entries), flush: true);
  }
  static String slug(String name) {
    final s = name.replaceAll(RegExp(r'[^a-zA-Z0-9_-]+'), '_');
    return s.isEmpty ? 'Perfil' : s;
  }
  static String get backupName => active == null ? 'OmegaCollection.json' : 'OmegaCollection_${slug(active!['name'] as String)}.json';
  static Future<String> digest(String password, String salt) async {
    final key = await Pbkdf2(macAlgorithm: Hmac.sha256(), iterations: 600000, bits: 256).deriveKey(secretKey: SecretKey(utf8.encode(password)), nonce: base64Decode(salt));
    return base64Encode(await key.extractBytes());
  }
  static Future<void> password(Map<String, dynamic> p, String value) async {
    if (value.isEmpty) { p.remove('salt'); p.remove('hash'); return; }
    final random = Random.secure();
    final salt = base64Encode(List<int>.generate(16, (_) => random.nextInt(256)));
    p['salt'] = salt;
    p['hash'] = await digest(value, salt);
  }
}

class ProfileAvatar extends StatelessWidget {
  final String? photo;
  final double size;
  const ProfileAvatar({super.key, this.photo, this.size = 48});
  @override
  Widget build(BuildContext context) {
    final fallback = Icon(Icons.person_outline, color: red, size: size * 0.6);
    Widget child = fallback;
    if (photo != null && photo!.isNotEmpty) {
      try {
        child = Image.memory(base64Decode(photo!), width: size, height: size,
          fit: BoxFit.cover, errorBuilder: (_, error, stackTrace) => fallback);
      } catch (_) { child = fallback; }
    }
    return SizedBox(width: size, height: size, child: ClipOval(
      child: ColoredBox(color: Theme.of(context).colorScheme.surfaceContainerHighest,
        child: Center(child: child))));
  }
}

class ProfileGate extends StatefulWidget {
  const ProfileGate({super.key});
  @override State<ProfileGate> createState() => _ProfileGateState();
}
class _ProfileGateState extends State<ProfileGate> {
  bool ready = false, opened = false, busy = false;
  String? error;
  @override void initState() { super.initState(); initialize(); }
  Future<void> initialize() async {
    try {
      await Profiles.load();
      if (!mounted) return;
      setState(() {
        ready = true;
        opened = Profiles.entries.isEmpty || (Profiles.entries.length == 1 && Profiles.entries.single['hash'] == null);
        Profiles.active = opened && Profiles.entries.isNotEmpty ? Profiles.entries.single : null;
      });
    } catch (e) { if (mounted) setState(() { error = '$e'; ready = true; }); }
  }
  void message(String s) { if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(s))); }
  Future<bool> unlock(Map<String, dynamic> p) async {
    if (p['hash'] == null) return true;
    String value = '';
    final ok = await showDialog<bool>(context: context, builder: (ctx) => AlertDialog(title: Text('Senha de ${p['name']}'), content: TextField(obscureText: true, autofocus: true, onChanged: (v) => value = v, decoration: const InputDecoration(labelText: 'Senha')), actions: [TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancelar')), FilledButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Entrar'))]));
    if (ok != true) return false;
    final valid = await Profiles.digest(value, p['salt'] as String) == p['hash'];
    if (!valid) message('Senha incorreta.');
    return valid;
  }
  Future<void> select(Map<String, dynamic> p) async {
    if (busy) return;
    setState(() => busy = true);
    try { if (await unlock(p) && mounted) setState(() { Profiles.active = p; opened = true; }); }
    catch (e) { message('$e'); }
    finally { if (mounted) setState(() => busy = false); }
  }
  Future<void> edit([Map<String, dynamic>? p]) async {
    if (busy) return;
    setState(() => busy = true);
    try {
      if (p != null && !await unlock(p)) return;
      if (!mounted) return;
      String name = p?['name'] as String? ?? '', password = '';
      String? photo = p?['photoBase64'] as String?;
      bool pickingPhoto = false;
      bool change = p == null, migrate = Profiles.entries.isEmpty;
      final ok = await showDialog<bool>(context: context, barrierDismissible: false,
        builder: (ctx) => StatefulBuilder(builder: (ctx, update) => AlertDialog(
          title: Text(p == null ? 'Criar perfil' : 'Editar perfil'),
          content: SingleChildScrollView(child: Column(mainAxisSize: MainAxisSize.min, children: [
            ProfileAvatar(photo: photo, size: 96),
            const SizedBox(height: 8),
            Wrap(alignment: WrapAlignment.center, children: [
              TextButton.icon(icon: const Icon(Icons.image_outlined),
                label: Text(photo == null ? 'Escolher foto' : 'Alterar foto'),
                onPressed: pickingPhoto ? null : () async {
                  update(() => pickingPhoto = true);
                  try {
                    final value = await pickOptimizedImage(profile: true);
                    if (ctx.mounted && value != null) update(() => photo = value);
                  } catch (e) {
                    message('Falha ao escolher foto: $e');
                  } finally {
                    if (ctx.mounted) update(() => pickingPhoto = false);
                  }
                }),
              if (photo != null) TextButton.icon(icon: const Icon(Icons.delete_outline),
                label: const Text('Remover foto'),
                onPressed: pickingPhoto ? null : () => update(() => photo = null)),
            ]),
            if (pickingPhoto) const LinearProgressIndicator(),
            TextFormField(initialValue: name, decoration: const InputDecoration(labelText: 'Nome'), onChanged: (v) => name = v),
            if (p != null) CheckboxListTile(value: change, title: const Text('Alterar ou remover senha'), onChanged: (v) => update(() => change = v ?? false)),
            if (change) TextField(obscureText: true, onChanged: (v) => password = v, decoration: const InputDecoration(labelText: 'Senha (opcional)')),
            if (p == null && Profiles.entries.isEmpty) CheckboxListTile(value: migrate, title: const Text('Usar coleção atual'), onChanged: (v) => update(() => migrate = v ?? false)),
          ])),
          actions: [TextButton(onPressed: pickingPhoto ? null : () => Navigator.pop(ctx, false), child: const Text('Cancelar')),
            FilledButton(onPressed: pickingPhoto ? null : () => Navigator.pop(ctx, true), child: const Text('Salvar'))],
        )));
      if (ok != true) return;
      name = name.trim();
      if (name.isEmpty || Profiles.entries.any((e) => e != p && '${e['name']}'.toLowerCase() == name.toLowerCase())) { message('Informe um nome único.'); return; }
      final next = p == null ? <String, dynamic>{'id': newId(), 'name': name} : (Map<String, dynamic>.from(p)..['name'] = name);
      if (photo == null) { next.remove('photoBase64'); } else { next['photoBase64'] = photo; }
      if (change) await Profiles.password(next, password);
      if (p == null && migrate && Profiles.entries.isEmpty) {
        final old = await Profiles.local('omega_collection.json');
        if (await old.exists()) await old.copy((await Profiles.local('perfil_${next['id']}.json')).path);
      }
      final previous = List<Map<String, dynamic>>.from(Profiles.entries);
      if (p == null) { Profiles.entries.add(next); } else { Profiles.entries[Profiles.entries.indexOf(p)] = next; }
      try { await Profiles.save(); } catch (_) { Profiles.entries = previous; rethrow; }
      if (mounted) setState(() {});
    } catch (e) { message('Falha ao salvar perfil: $e'); }
    finally { if (mounted) setState(() => busy = false); }
  }
  Future<void> remove(Map<String, dynamic> p) async {
    if (busy) return;
    setState(() => busy = true);
    try {
      if (!await unlock(p) || !mounted) return;
      final ok = await showDialog<bool>(context: context, builder: (ctx) => AlertDialog(title: Text('Excluir ${p['name']}?'), content: const Text('O perfil será removido da seleção. O JSON local será preservado para recuperação manual.'), actions: [TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancelar')), FilledButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Excluir'))]));
      if (ok != true) return;
      final previous = List<Map<String, dynamic>>.from(Profiles.entries);
      Profiles.entries.remove(p);
      try { await Profiles.save(); } catch (_) { Profiles.entries = previous; rethrow; }
      if (mounted) setState(() {});
    } catch (e) { message('$e'); }
    finally { if (mounted) setState(() => busy = false); }
  }
  @override Widget build(BuildContext context) {
    if (!ready) return const Scaffold(body: Center(child: CircularProgressIndicator()));
    if (error != null) return Scaffold(body: Center(child: Text('Erro ao carregar perfis: $error')));
    if (opened) return Home(key: ValueKey(Profiles.active?['id'] ?? 'local'), onProfiles: () => setState(() { opened = false; Profiles.active = null; }));
    return Scaffold(appBar: AppBar(title: const Text('OmegaCollection — Perfis')), body: ListView(padding: const EdgeInsets.all(20), children: [
      const Text('Selecione ou gerencie seu perfil', style: TextStyle(fontSize: 22)),
      for (final p in Profiles.entries) Card(child: ListTile(leading: ProfileAvatar(photo: p['photoBase64'] as String?), title: Text('${p['name']}'), subtitle: Text(p['hash'] == null ? 'Sem senha' : 'Com senha'), onTap: busy ? null : () => select(p), trailing: Row(mainAxisSize: MainAxisSize.min, children: [IconButton(tooltip: 'Editar perfil', onPressed: busy ? null : () => edit(p), icon: const Icon(Icons.edit_outlined)), IconButton(tooltip: 'Excluir perfil', onPressed: busy ? null : () => remove(p), icon: const Icon(Icons.delete_outline))]))),
      const SizedBox(height: 16), FilledButton.icon(onPressed: busy ? null : () => edit(), icon: const Icon(Icons.add), label: const Text('Criar perfil')),
      if (Profiles.entries.isEmpty) OutlinedButton(onPressed: busy ? null : () => setState(() { Profiles.active = null; opened = true; }), child: const Text('Continuar sem perfil')),
      if (busy) const LinearProgressIndicator(),
    ]));
  }
}

class OmegaApp extends StatelessWidget {
  const OmegaApp({super.key});
  @override Widget build(BuildContext context) => MaterialApp(
    title: 'OmegaCollection', debugShowCheckedModeBanner: false,
    theme: ThemeData(useMaterial3: true, brightness: Brightness.dark,
      scaffoldBackgroundColor: bg, colorScheme: ColorScheme.fromSeed(seedColor: red, brightness: Brightness.dark).copyWith(
        primary: red, onPrimary: Colors.white,
        primaryContainer: const Color(0xFF710B19), onPrimaryContainer: Colors.white,
        secondary: red, onSecondary: Colors.white,
        surface: bg, onSurface: silver,
        surfaceContainer: const Color(0xFF1C1D22),
        surfaceContainerHigh: const Color(0xFF25262B),
        onSurfaceVariant: silver,
      ),
      filledButtonTheme: FilledButtonThemeData(style: FilledButton.styleFrom(
        backgroundColor: red, foregroundColor: Colors.white,
        disabledBackgroundColor: const Color(0xFF55202A),
        disabledForegroundColor: const Color(0xFFBBA9AC),
      )),
      appBarTheme: const AppBarTheme(backgroundColor: bg, foregroundColor: silver),
      bottomSheetTheme: const BottomSheetThemeData(backgroundColor: Color(0xFF1C1D22), modalBackgroundColor: Color(0xFF1C1D22)),
      dialogTheme: const DialogThemeData(backgroundColor: Color(0xFF1C1D22)),
      drawerTheme: const DrawerThemeData(backgroundColor: Color(0xFF17181D), surfaceTintColor: Colors.transparent),
      textButtonTheme: TextButtonThemeData(style: TextButton.styleFrom(foregroundColor: red)),
      outlinedButtonTheme: OutlinedButtonThemeData(style: OutlinedButton.styleFrom(foregroundColor: red, side: const BorderSide(color: red))),
      cardTheme: CardThemeData(color: const Color(0xFF22252D)),
      inputDecorationTheme: const InputDecorationTheme(border: OutlineInputBorder())),
    builder: (context, child) => ValueListenableBuilder<double>(
      valueListenable: VisualSettings.font,
      builder: (context, scale, _) {
        final media = MediaQuery.of(context);
        return MediaQuery(data: media.copyWith(textScaler: TextScaler.linear(media.textScaler.scale(1.0) * scale)), child: child!);
      }),
    home: const ProfileGate());
}

class Home extends StatefulWidget { final VoidCallback onProfiles; const Home({super.key, required this.onProfiles}); @override State<Home> createState() => _HomeState(); }
// A history entry is an in-memory snapshot of a navigation screen, not a record
// in the collection. No additional data is written to the JSON.
class CollectionLocation {
  final String? category;
  final String? group;
  final String query;
  final bool favorites;
  final double offset;
  const CollectionLocation({
    this.category,
    this.group,
    this.query = '',
    this.favorites = false,
    this.offset = 0,
  });
}

class _HomeState extends State<Home> {
  List<Map<String, dynamic>> items = [];
  List<Map<String, dynamic>> categoryDefs = categories.map(defaultCategory).toList();
  bool loading = true;
  bool saving = false;
  String search = '';
  String? selectedCategory;
  // null = all records; empty string = ungrouped; otherwise a group ID.
  String? selectedGroup;
  // Missing category entry means all groups are included in category statistics.
  final Map<String, Set<String>> statisticGroupFilters = {};
  Map<String, dynamic> get currentCategory => categoryDefs.firstWhere((c) => c['id'] == selectedCategory);
  bool inSelectedGroup(Map<String, dynamic> record) =>
      selectedGroup == null || groupContains(categoryGroups(currentCategory), selectedGroup, recordGroup(record));
  final _scaffoldKey = GlobalKey<ScaffoldState>();
  final _navigationFocus = FocusNode(debugLabel: 'Collection navigation');
  final _searchFocus = FocusNode(debugLabel: 'Collection search');
  final _searchController = TextEditingController();
  final _scrollController = ScrollController(keepScrollOffset: false);
  final _backHistory = <CollectionLocation>[];
  final _forwardHistory = <CollectionLocation>[];
  int _navigationRevision = 0;
  double? _pendingOffset;
  DateTime? _lastHardwareNavigation;
  String? _lastHardwareSource;
  bool? _lastHardwareForward;

  ScrollPosition? get _listPosition =>
      _scrollController.positions.length == 1 ? _scrollController.position : null;

  CollectionLocation _currentLocation() => CollectionLocation(
    category: selectedCategory,
    group: selectedGroup,
    query: _searchController.text,
    favorites: favoritesOnly,
    offset: _pendingOffset ?? _listPosition?.pixels ?? 0,
  );

  bool _validLocation(CollectionLocation location) {
    if (location.category == null) return location.group == null;
    final matches = categoryDefs.where((c) => c['id'] == location.category && c['oculta'] != true);
    if (matches.isEmpty) return false;
    if (location.group == null) return true;
    final groups = categoryGroups(matches.first);
    return location.group == '' ? groups.isNotEmpty : groups.any((g) => g['id'] == location.group);
  }

  void _pruneHistory() {
    _backHistory.removeWhere((location) => !_validLocation(location));
    _forwardHistory.removeWhere((location) => !_validLocation(location));
  }

  void _remember(List<CollectionLocation> history, CollectionLocation location) {
    if (!_validLocation(location)) return;
    history.add(location);
    if (history.length > 100) history.removeAt(0);
  }

  void _applyLocation(CollectionLocation location) {
    if (!mounted) return;
    if (ModalRoute.of(context)?.isCurrent == true) {
      _navigationFocus.requestFocus();
    }
    setState(() {
      selectedCategory = location.category;
      selectedGroup = location.group;
      search = location.query.toLowerCase();
      favoritesOnly = location.favorites;
      _searchController.text = location.query;
      stopSelection();
      _navigationRevision++;
      _pendingOffset = location.offset;
    });
    // A newly built list may have a different extent; clamp the saved position.
    final revision = _navigationRevision;
    void restoreOffset(int attempt) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted || revision != _navigationRevision) return;
        final position = _listPosition;
        if (position != null && position.hasContentDimensions) {
          final target = location.offset.clamp(position.minScrollExtent, position.maxScrollExtent).toDouble();
          position.jumpTo(target);
          if (target < location.offset && attempt < 2) {
            restoreOffset(attempt + 1);
            WidgetsBinding.instance.ensureVisualUpdate();
            return;
          }
        }
        _pendingOffset = null;
      });
    }
    restoreOffset(0);
  }

  void _navigate(CollectionLocation location) {
    if (!_validLocation(location)) return;
    final current = _currentLocation();
    if (current.category == location.category && current.group == location.group &&
        current.query == location.query && current.favorites == location.favorites) {
      return;
    }
    _remember(_backHistory, current);
    _forwardHistory.clear();
    _applyLocation(location);
  }

  void openCategory(String category) => _navigate(CollectionLocation(
    category: category,
    favorites: favoritesOnly,
  ));

  void openGroup(String? group) => _navigate(CollectionLocation(
    category: selectedCategory,
    group: group,
    query: _searchController.text,
    favorites: favoritesOnly,
  ));

  void goHome() => _navigate(const CollectionLocation());

  bool get canGoBack => _backHistory.any(_validLocation) ||
      selectedCategory != null || search.isNotEmpty || favoritesOnly;
  bool get canGoForward => _forwardHistory.any(_validLocation);

  void goBack() {
    _pruneHistory();
    final current = _currentLocation();
    if (_backHistory.isNotEmpty) {
      _remember(_forwardHistory, current);
      _applyLocation(_backHistory.removeLast());
    } else if (selectedCategory != null) {
      _remember(_forwardHistory, current);
      final parent = selectedGroup == null ? null : parentOf(categoryGroups(currentCategory), selectedGroup);
      _applyLocation(selectedGroup == null
          ? const CollectionLocation()
          : CollectionLocation(category: selectedCategory, group: parent,
              query: current.query, favorites: current.favorites));
    } else if (search.isNotEmpty || favoritesOnly) {
      _remember(_forwardHistory, current);
      _applyLocation(const CollectionLocation());
    }
  }

  void goForward() {
    _pruneHistory();
    if (_forwardHistory.isEmpty) return;
    _remember(_backHistory, _currentLocation());
    _applyLocation(_forwardHistory.removeLast());
  }

  // Clear navigation only after a successful import or collection reset.
  void _clearNavigation() {
    _backHistory.clear();
    _forwardHistory.clear();
    _applyLocation(const CollectionLocation());
  }

  bool get _navigationAvailable => mounted && !loading && !saving &&
      ModalRoute.of(context)?.isCurrent == true &&
      _scaffoldKey.currentState?.isDrawerOpen != true;

  bool get _editingText {
    if (_searchFocus.hasFocus) return true;
    final focusContext = FocusManager.instance.primaryFocus?.context;
    return focusContext != null &&
        (focusContext.widget is EditableText ||
            focusContext.findAncestorStateOfType<EditableTextState>() != null);
  }

  void _scrollList(LogicalKeyboardKey key) {
    final position = _listPosition;
    if (position == null || !position.hasContentDimensions) return;
    final double target;
    if (key == LogicalKeyboardKey.home) {
      target = position.minScrollExtent;
    } else if (key == LogicalKeyboardKey.end) {
      target = position.maxScrollExtent;
    } else {
      final page = key == LogicalKeyboardKey.pageUp || key == LogicalKeyboardKey.pageDown;
      final double step = page ? position.viewportDimension * 0.9 : 68.0;
      final up = key == LogicalKeyboardKey.arrowUp || key == LogicalKeyboardKey.pageUp;
      target = position.pixels + (up ? -step : step);
    }
    position.jumpTo(target.clamp(position.minScrollExtent, position.maxScrollExtent).toDouble());
  }

  void _focusSearch() {
    if (_searchFocus.hasFocus) return;
    final position = _listPosition;
    if (position != null && position.hasContentDimensions) {
      position.jumpTo(position.minScrollExtent);
    }
    if (_searchFocus.context != null) {
      _searchFocus.requestFocus();
      return;
    }
    final revision = _navigationRevision;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!_navigationAvailable || revision != _navigationRevision) return;
      if (_searchFocus.context != null) _searchFocus.requestFocus();
    });
    WidgetsBinding.instance.ensureVisualUpdate();
  }

  // Some mouse drivers emit both an XButton pointer event and a BrowserBack
  // or BrowserForward key. Suppress only the corresponding cross-source echo.
  void _hardwareNavigate(bool forward, String source) {
    final now = DateTime.now();
    final previous = _lastHardwareNavigation;
    final crossSourceEcho = (source == 'mouse' && _lastHardwareSource == 'browserKey') ||
        (source == 'browserKey' && _lastHardwareSource == 'mouse');
    if (previous != null && _lastHardwareForward == forward &&
        crossSourceEcho && now.difference(previous).inMilliseconds < 200) {
      return;
    }
    _lastHardwareNavigation = now;
    _lastHardwareSource = source;
    _lastHardwareForward = forward;
    if (forward) {
      goForward();
    } else {
      goBack();
    }
  }

  KeyEventResult _onNavigationKey(FocusNode node, KeyEvent event) {
    if (!_navigationAvailable || event.synthesized ||
        (event is! KeyDownEvent && event is! KeyRepeatEvent)) {
      return KeyEventResult.ignored;
    }
    final key = event.logicalKey;
    // Escape ends focus in the home search, but never closes the app.
    if (key == LogicalKeyboardKey.escape && _searchFocus.hasFocus) {
      _navigationFocus.requestFocus();
      return KeyEventResult.handled;
    }
    // Do not consume text editing keys, including Backspace, arrows and Home/End.
    if (_editingText) return KeyEventResult.ignored;

    final keyboard = HardwareKeyboard.instance;
    final ctrl = keyboard.isControlPressed;
    final alt = keyboard.isAltPressed;
    final shift = keyboard.isShiftPressed;
    final meta = keyboard.isMetaPressed;
    if (ctrl && !alt && !shift && !meta && key == LogicalKeyboardKey.keyF) {
      if (event is KeyDownEvent) _focusSearch();
      return KeyEventResult.handled;
    }
    if (ctrl && !alt && !shift && !meta && key == LogicalKeyboardKey.keyN) {
      if (event is KeyDownEvent) newRecord();
      return KeyEventResult.handled;
    }
    if (alt && !ctrl && !shift && !meta &&
        (key == LogicalKeyboardKey.arrowLeft || key == LogicalKeyboardKey.arrowRight)) {
      if (event is KeyDownEvent) {
        _hardwareNavigate(key == LogicalKeyboardKey.arrowRight, 'shortcut');
      }
      return KeyEventResult.handled;
    }
    if (ctrl || alt || shift || meta) return KeyEventResult.ignored;
    if (key == LogicalKeyboardKey.backspace || key == LogicalKeyboardKey.browserBack ||
        key == LogicalKeyboardKey.browserForward) {
      if (event is KeyDownEvent) {
        _hardwareNavigate(key == LogicalKeyboardKey.browserForward,
            key == LogicalKeyboardKey.backspace ? 'shortcut' : 'browserKey');
      }
      // Ignore repeats so a held Backspace cannot race through the history.
      return KeyEventResult.handled;
    }
    if (key == LogicalKeyboardKey.escape && selecting) {
      setState(stopSelection);
      return KeyEventResult.handled;
    }
    if (key == LogicalKeyboardKey.arrowUp || key == LogicalKeyboardKey.arrowDown ||
        key == LogicalKeyboardKey.pageUp || key == LogicalKeyboardKey.pageDown ||
        key == LogicalKeyboardKey.home || key == LogicalKeyboardKey.end) {
      _scrollList(key);
      return KeyEventResult.handled;
    }
    return KeyEventResult.ignored;
  }

  void _onNavigationPointer(gestures.PointerDownEvent event) {
    if (!_navigationAvailable || _editingText || event.kind != ui.PointerDeviceKind.mouse) return;
    if ((event.buttons & gestures.kBackMouseButton) != 0) {
      _hardwareNavigate(false, 'mouse');
    } else if ((event.buttons & gestures.kForwardMouseButton) != 0) {
      _hardwareNavigate(true, 'mouse');
    }
  }
  Widget fixedCategoryHeader() => Padding(
    padding: const EdgeInsets.fromLTRB(16, 4, 16, 4),
    child: Row(children: [
      IconButton(
        tooltip: 'Voltar (Backspace ou Alt + ←)',
        onPressed: canGoBack ? goBack : null,
        icon: const Icon(Icons.arrow_back),
      ),
      Expanded(child: Text(
        selectedCategory == null ? 'Tela inicial'
            : selectedGroup == null ? '${currentCategory['nome']}'
                : '${currentCategory['nome']} / ${groupLabel(currentCategory, selectedGroup)}',
        maxLines: 2,
        overflow: TextOverflow.ellipsis,
        style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
      )),
      if (canGoForward) IconButton(
        tooltip: 'Avançar (Alt + →)',
        onPressed: goForward,
        icon: const Icon(Icons.arrow_forward),
      ),
      if (selectedCategory != null) _categoryExportMenu(),
      if (selectedCategory != null) IconButton(
        tooltip: 'Ir para a tela inicial',
        onPressed: goHome,
        icon: const Icon(Icons.home_outlined),
      ),
    ]),
  );
  Future<void> manageGroups() async {
    final category = selectedCategory;
    if (category == null || saving) return;
    final oldGroups = categoryGroups(currentCategory);
    final result = await showGroupManager(context, currentCategory, items,
        initialParent: selectedGroup == null || selectedGroup == '' ? null : parentOf(oldGroups, selectedGroup) ?? selectedGroup);
    if (result == null || !mounted) return;
    final groups = result.groups;
    await _persist(result.records,
        categoryDefs.map((c) => c['id'] == category ? categoryWithGroups(c, groups) : c).toList());
    if (mounted) setState(stopSelection);
    if (mounted && selectedGroup != null && (categoryGroups(currentCategory).isEmpty ||
        (selectedGroup != '' && !categoryGroups(currentCategory).any((g) => g['id'] == selectedGroup)))) {
      final parent = parentOf(oldGroups, selectedGroup);
      _applyLocation(CollectionLocation(category: selectedCategory,
          group: groups.any((g) => g['id'] == parent) ? parent : null,
          query: _searchController.text, favorites: favoritesOnly));
    }
    if (mounted) _pruneHistory();
  }
  Future<void> moveRecords(String category, Set<String> ids) async {
    final def = categoryDefs.firstWhere((c) => c['id'] == category);
    final groups = categoryGroups(def);
    if (groups.isEmpty) return;
    final destination = await showDialog<String>(context: context, builder: (ctx) => SimpleDialog(
      title: Text('Mover ${ids.length} registro(s) para'),
      children: [
        SimpleDialogOption(onPressed: () => Navigator.pop(ctx, ''), child: const Text('Sem grupo')),
        for (final g in groupTree(groups)) SimpleDialogOption(onPressed: () => Navigator.pop(ctx, g['id']), child: Text(groupLabel(def, g['id'] as String))),
      ],
    ));
    if (destination == null || !mounted || saving) return;
    await _persist(items.map((r) => r['categoria'] == category && ids.contains('${r['id']}') ? withGroup(r, destination) : r).toList());
    if (mounted) setState(stopSelection);
  }
  Widget groupControls() {
    final groups = categoryGroups(currentCategory);
    final records = items.where((r) => r['categoria'] == selectedCategory);
    final visibleGroups = selectedGroup == '' ? <Map<String, dynamic>>[] : groupChildren(groups, selectedGroup);
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Wrap(spacing: 8, runSpacing: 8, crossAxisAlignment: WrapCrossAlignment.center, children: [
        OutlinedButton.icon(onPressed: saving ? null : manageGroups, icon: const Icon(Icons.create_new_folder_outlined), label: const Text('Gerenciar grupos')),
        if (groups.isNotEmpty) ...[
          ChoiceChip(label: Text('Todos (${records.length})'), selected: selectedGroup == null, onSelected: (_) => openGroup(null)),
          ChoiceChip(label: Text('Sem grupo (${records.where((r) => recordGroup(r) == null).length})'), selected: selectedGroup == '', onSelected: (_) => openGroup('')),
        ],
      ]),
      if (visibleGroups.isNotEmpty) Padding(padding: const EdgeInsets.symmetric(vertical: 8), child: LayoutBuilder(builder: (_, constraints) => Wrap(spacing: 8, runSpacing: 8, children: [
        for (final group in visibleGroups) SizedBox(width: min(190.0, constraints.maxWidth), child: Card(
          color: selectedGroup == group['id'] ? red.withAlpha(65) : null,
          clipBehavior: Clip.antiAlias,
          child: InkWell(onTap: () => openGroup('${group['id']}'), child: Padding(padding: const EdgeInsets.all(10), child: Column(children: [
            SizedBox(height: 65, child: CategoryCover(category: group)),
            const SizedBox(height: 6),
            Text('${group['nome']}', maxLines: 2, overflow: TextOverflow.ellipsis, textAlign: TextAlign.center),
            Text('${records.where((r) => groupContains(groups, group['id'] as String, recordGroup(r))).length} registros', style: const TextStyle(color: silver)),
          ]))),
        )),
      ]))),
    ]);
  }
  bool favoritesOnly = false;
  final Map<String, String> sortBy = {};
  final Map<String, bool> descending = {};
  final Map<String, Map<String, String>> filters = {};
  String get scope => selectedCategory ?? '';
  Map<String, String> fieldOptions(String category, {bool numeric = false}) {
    final def = categoryDefs.firstWhere((c) => c['id'] == category);
    return {
      if (!numeric) 'nome': 'Nome',
      if (!numeric && categoryBase(def) == 'Sites') 'site': 'Endereço',
      for (final e in standardFields(categoryBase(def)).entries)
        if (fieldVisible(def, e.key) && e.key != 'capaBase64' && (!numeric || ['ano', 'preco', 'avaliacao'].contains(e.key))) e.key: e.value,
      for (final f in def['campos'] as List)
        if (f['tipo'] != 'Imagem' && (!numeric || ['Número', 'Dinheiro', 'Avaliação'].contains(f['tipo']))) 'custom:${f['id']}': '${f['nome']}',
    };
  }
  dynamic fieldValue(Map<String, dynamic> item, String key) => key.startsWith('custom:')
      ? (item['personalizados'] is Map ? (item['personalizados'] as Map)[key.substring(7)] : null) : item[key];
  String filterText(dynamic value) {
    if (value is Map) return filterText(value['tipo'] == 'tabela' ? value['dados'] : value.values.toList());
    if (value is List) return value.map(filterText).join(' ');
    return value is bool ? (value ? 'Sim' : 'Não') : '${value ?? ''}';
  }
  num? numericValue(dynamic value) {
    final raw = '${value ?? ''}'.trim().split(' ').last.replaceAll(',', '.');
    return num.tryParse(raw);
  }
  List<Map<String, dynamic>> get displayedRecords {
    final activeFilters = filters[scope] ?? {};
    final result = items.where((item) =>
      (selectedCategory == null ? categoryDefs.any((c) => c['id'] == item['categoria'] && c['oculta'] != true) : item['categoria'] == selectedCategory) &&
      (selectedCategory == null || inSelectedGroup(item)) &&
      (!favoritesOnly || item['favorito'] == true) && matchesRecord(item) &&
      activeFilters.entries.every((e) => filterText(fieldValue(item, e.key)).toLowerCase().contains(e.value.toLowerCase()))).toList();
    final order = sortBy[scope] ?? 'original';
    if (order != 'original') {
      result.sort((a, b) {
        int comparison;
        if (order == 'title') { comparison = _title(a).toLowerCase().compareTo(_title(b).toLowerCase()); }
        else if (order == 'created') {
          comparison = creationDate(a).compareTo(creationDate(b));
        } else {
          final av = numericValue(fieldValue(a, order));
          final bv = numericValue(fieldValue(b, order));
          if (av == null || bv == null) return av == bv ? 0 : av == null ? 1 : -1;
          comparison = av.compareTo(bv);
        }
        return descending[scope] == true ? -comparison : comparison;
      });
    }
    return result;
  }
  DateTime creationDate(Map<String, dynamic> item) {
    final saved = DateTime.tryParse('${item['criadoEm'] ?? ''}');
    final micros = int.tryParse('${item['id']}');
    return saved ?? (micros != null && micros > 0 && micros < 8640000000000000000 ? DateTime.fromMicrosecondsSinceEpoch(micros) : DateTime.fromMillisecondsSinceEpoch(0));
  }
  Future<void> toggleFavorite(Map<String, dynamic> item) async {
    await _persist(items.map((e) => e['id'] == item['id'] ? {...e, 'favorito': e['favorito'] != true} : e).toList());
  }
  Future<void> duplicateRecord(Map<String, dynamic> item) async {
    final copy = Map<String, dynamic>.from(jsonDecode(jsonEncode(item)) as Map);
    copy['id'] = newId();
    copy['criadoEm'] = DateTime.now().toUtc().toIso8601String();
    copy['favorito'] = false;
    await _persist([...items, copy]);
  }
  Future<void> configureFilters() async {
    final category = selectedCategory;
    if (category == null) return;
    final options = fieldOptions(category);
    final controllers = {for (final key in options.keys) key: TextEditingController(text: filters[category]?[key] ?? '')};
    final result = await showDialog<Map<String, String>>(context: context, builder: (ctx) => AlertDialog(
      title: const Text('Filtros avançados'),
      content: SizedBox(width: 450, child: SingleChildScrollView(child: Column(mainAxisSize: MainAxisSize.min, children: [
        const Text('Preencha os campos desejados. Todos os filtros serão combinados.'),
        for (final e in options.entries) Padding(padding: const EdgeInsets.only(top: 10), child: TextField(controller: controllers[e.key], decoration: InputDecoration(labelText: e.value, hintText: 'Contém...'))),
      ]))),
      actions: [TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancelar')),
        TextButton(onPressed: () => Navigator.pop(ctx, <String, String>{}), child: const Text('Limpar')),
        FilledButton(onPressed: () => Navigator.pop(ctx, {for (final e in controllers.entries) if (e.value.text.trim().isNotEmpty) e.key: e.value.text.trim()}), child: const Text('Aplicar'))]));
    for (final c in controllers.values) { c.dispose(); }
    if (result != null && mounted) setState(() => filters[category] = result);
  }
  String get viewMode => selectedCategory == null ? 'lista' : '${categoryDefs.firstWhere((c) => c['id'] == selectedCategory)['visualizacao'] ?? 'lista'}';
  Future<void> changeView(String mode) async {
    final category = selectedCategory;
    if (category == null) return;
    await _persist(items, categoryDefs.map((c) => c['id'] == category ? {...c, 'visualizacao': mode} : c).toList());
  }
  bool selecting = false;
  final Set<String> selectedIds = {};
  void stopSelection() { selecting = false; selectedIds.clear(); }
  void selectRecord(Map<String, dynamic> item) {
    setState(() { final id = '${item['id']}'; if (!selectedIds.add(id)) selectedIds.remove(id); });
  }
  Future<void> bulkAction(String action) async {
    if (saving) return;
    final ids = displayedRecords.map((e) => '${e['id']}').where(selectedIds.contains).toSet();
    if (ids.isEmpty) return;
    if (action == 'export') {
      await _exportPartial('selecionados', ids: ids);
      return;
    }
    if (action == 'move' && selectedCategory != null) {
      await moveRecords(selectedCategory!, ids);
      return;
    }
    if (action == 'delete') {
      final ok = await showDialog<bool>(context: context, builder: (ctx) => AlertDialog(title: Text('Excluir ${ids.length} registros?'), content: const Text('Esta ação não pode ser desfeita.'), actions: [TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancelar')), FilledButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Excluir'))]));
      if (ok != true || !mounted) return;
    }
    final next = <Map<String, dynamic>>[];
    final used = items.map((e) => '${e['id']}').toSet();
    var stamp = DateTime.now().microsecondsSinceEpoch;
    for (final item in items) {
      if (!ids.contains('${item['id']}')) { next.add(item); continue; }
      if (action == 'delete') continue;
      if (action == 'duplicate') {
        next.add(item);
        while (used.contains('$stamp')) { stamp++; }
        final id = '$stamp'; used.add(id); stamp++;
        next.add({...Map<String, dynamic>.from(jsonDecode(jsonEncode(item)) as Map), 'id': id, 'criadoEm': DateTime.now().toUtc().toIso8601String(), 'favorito': false});
      } else { next.add({...item, 'favorito': action == 'favorite'}); }
    }
    await _persist(next);
    if (mounted) setState(stopSelection);
  }
  Widget selectionControls() {
    final visible = displayedRecords.map((e) => '${e['id']}').toSet();
    final count = visible.where(selectedIds.contains).length;
    return Wrap(spacing: 8, runSpacing: 4, crossAxisAlignment: WrapCrossAlignment.center, children: [
      Text('$count selecionados'),
      TextButton(onPressed: saving ? null : () => setState(() => selectedIds.addAll(visible)), child: const Text('Selecionar todos')),
      TextButton(onPressed: saving ? null : () => setState(() { for (final id in visible) { if (!selectedIds.add(id)) selectedIds.remove(id); } }), child: const Text('Inverter seleção')),
      PopupMenuButton<String>(enabled: count > 0 && !saving, onSelected: bulkAction, itemBuilder: (_) => [const PopupMenuItem(value: 'favorite', child: Text('Marcar favoritos')), const PopupMenuItem(value: 'unfavorite', child: Text('Desmarcar favoritos')), const PopupMenuItem(value: 'duplicate', child: Text('Duplicar selecionados')), const PopupMenuItem(value: 'export', child: Text('Exportar selecionados (JSON)')), if (selectedCategory != null && categoryGroups(currentCategory).isNotEmpty) const PopupMenuItem(value: 'move', child: Text('Mover para grupo')), const PopupMenuItem(value: 'delete', child: Text('Excluir selecionados'))], child: const Padding(padding: EdgeInsets.all(8), child: Text('Ações em massa'))),
      TextButton(onPressed: saving ? null : () => setState(stopSelection), child: const Text('Cancelar')),
    ]);
  }
  Map<String, String> statisticTypes(Map<String, dynamic> def) {
    final id = categoryBase(def);
    return {
      if (id == 'Sites') 'site': 'Link' else 'nome': 'Texto',
      for (final e in standardFields(id).entries)
        if (fieldVisible(def, e.key)) e.key: (const {
          'ano': 'Número', 'preco': 'Dinheiro', 'avaliacao': 'Avaliação',
          'formato': 'Seleção', 'situacao': 'Seleção', 'temporadas': 'Tabela',
          'capaBase64': 'Imagem',
        })[e.key] ?? 'Texto',
      for (final f in def['campos'] as List) 'custom:${f['id']}': '${f['tipo']}',
    };
  }
  List<String> availableMetrics(String type) => [
    'filled',
    if (['Número', 'Dinheiro'].contains(type)) ...['sum', 'average', 'min', 'max'],
    if (type == 'Avaliação') ...['average', 'min', 'max', 'distribution'],
    if (['Seleção', 'Seleção múltipla', 'Sim/Não', 'Caixa de seleção', 'Texto', 'Cor'].contains(type)) 'distribution',
  ];
  static const metricLabels = <String, String>{
    'filled': 'Preenchidos', 'sum': 'Soma', 'average': 'Média', 'min': 'Menor valor',
    'max': 'Maior valor', 'distribution': 'Distribuição por valor',
  };
  Map<String, dynamic> statisticsConfig(Map<String, dynamic> def) {
    final raw = def['estatisticas'];
    if (raw is Map) return Map<String, dynamic>.from(raw);
    return {
      'quantidade': true, 'favoritos': false, 'graficos': true,
      'campos': {
        for (final f in statisticTypes(def).entries)
          if (f.value == 'Dinheiro') f.key: ['filled', 'sum', 'average', 'min', 'max'],
      },
    };
  }
  Future<void> configureStatistics() async {
    final category = selectedCategory;
    if (category == null || saving) return;
    final def = currentCategory;
    final labels = orderedFieldLabels(def);
    final types = statisticTypes(def);
    final config = statisticsConfig(def);
    final raw = config['campos'];
    final choices = <String, Set<String>>{
      for (final f in types.entries) f.key: raw is Map && raw[f.key] is List ?
        (raw[f.key] as List).whereType<String>().where(availableMetrics(f.value).contains).toSet() : <String>{},
    };
    bool count = config['quantidade'] != false, favorites = config['favoritos'] == true, charts = config['graficos'] != false;
    final result = await showDialog<Map<String, dynamic>>(context: context, builder: (ctx) => StatefulBuilder(
      builder: (ctx, update) => AlertDialog(
        title: const Text('Configurar estatísticas'),
        content: SizedBox(width: 480, child: SingleChildScrollView(child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
          const Text('As escolhas valem para a categoria e seus grupos. Cada campo oferece operações compatíveis com seu tipo.'),
          CheckboxListTile(title: const Text('Quantidade de registros'), value: count, onChanged: (v) => update(() => count = v == true)),
          CheckboxListTile(title: const Text('Favoritos'), value: favorites, onChanged: (v) => update(() => favorites = v == true)),
          CheckboxListTile(title: const Text('Exibir gráficos de barras'), value: charts, onChanged: (v) => update(() => charts = v == true)),
          for (final f in types.entries) ExpansionTile(
            title: Text(labels[f.key] ?? f.key), subtitle: Text('${f.value} · ${choices[f.key]!.length} selecionado(s)'),
            children: [for (final metric in availableMetrics(f.value)) CheckboxListTile(
              title: Text(metricLabels[metric]!), value: choices[f.key]!.contains(metric),
              onChanged: (v) => update(() { if (v == true) {choices[f.key]!.add(metric);} else {choices[f.key]!.remove(metric);} }),
            )],
          )
        ]))),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancelar')),
          TextButton(onPressed: () => Navigator.pop(ctx, <String, dynamic>{}), child: const Text('Restaurar padrão')),
          FilledButton(onPressed: () => Navigator.pop(ctx, <String, dynamic>{
            'quantidade': count, 'favoritos': favorites, 'graficos': charts,
            'campos': {for (final e in choices.entries) if (e.value.isNotEmpty) e.key: e.value.toList()},
          }), child: const Text('Salvar')),
        ],
      )));
    if (result == null || !mounted) return;
    await _persist(items, categoryDefs.map((c) {
      if (c['id'] != category) return c;
      final updated = {...c};
      if (result.isEmpty) { updated.remove('estatisticas'); }
      else { updated['estatisticas'] = result; }
      return updated;
    }).toList());
  }
  bool statisticFilled(dynamic value, String type) {
    if (type == 'Avaliação') return ratingValue(value) > 0;
    if (value is List) return value.isNotEmpty;
    if (type == 'Tabela' && value is Map) return tableFilled(value);
    return value != null && '$value'.trim().isNotEmpty;
  }
  String statNumber(num n) => !n.isFinite ? '—' : n == n.roundToDouble() ? n.toStringAsFixed(0) : n.toStringAsFixed(2).replaceAll('.', ',');
  Widget statisticBars(String title, Map<String, num> values, bool charts, {String currency = ''}) {
    final positiveMax = values.values.where((v) => v.isFinite).fold<num>(0, (a, b) => max(a, b.abs()));
    final entries = values.entries.toList();
    return Padding(padding: const EdgeInsets.fromLTRB(16, 8, 16, 8), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
      for (final e in entries) Padding(padding: const EdgeInsets.symmetric(vertical: 4), child: Column(children: [
        Row(children: [Expanded(child: Text(e.key)), Text(currency.isEmpty ? statNumber(e.value) : '$currency ${e.value.toStringAsFixed(2).replaceAll('.', ',')}')]),
        if (charts) LinearProgressIndicator(value: positiveMax == 0 || !e.value.isFinite ? 0.0 : (e.value.abs() / positiveMax).clamp(0.0, 1.0).toDouble(), color: red),
      ])),
    ]));
  }
  Future<void> configureStatisticGroups(Map<String, dynamic> def, List<Map<String, dynamic>> groups) async {
    final category = selectedCategory!;
    const noGroup = '__sem_grupo__';
    final options = <String, String>{
      for (final group in groups) group['id'] as String: groupLabel(def, group['id'] as String),
      if (selectedGroup == null) noGroup: 'Sem grupo',
      if (selectedGroup != null && selectedGroup!.isNotEmpty) '__direto__': 'Diretamente neste grupo',
    };
    final current = statisticGroupFilters[category];
    final selected = Set<String>.from(current ?? options.keys);
    final result = await showDialog<Set<String>>(context: context, builder: (ctx) => StatefulBuilder(
      builder: (ctx, update) => AlertDialog(
        title: const Text('Grupos nas estatísticas'),
        content: SizedBox(width: 380, child: SingleChildScrollView(child: Column(mainAxisSize: MainAxisSize.min, children: [
          const Text('Escolha quais grupos serão considerados nas estatísticas. Você pode alterar esta seleção quando quiser.'),
          const SizedBox(height: 8),
          Row(children: [
            TextButton(onPressed: () => update(() => selected.addAll(options.keys)), child: const Text('Todos')),
            TextButton(onPressed: () => update(selected.clear), child: const Text('Nenhum')),
          ]),
          for (final entry in options.entries) CheckboxListTile(
            dense: true, contentPadding: EdgeInsets.zero,
            title: Text(entry.value), value: selected.contains(entry.key),
            onChanged: (value) => update(() { if (value == true) { selected.add(entry.key); } else { selected.remove(entry.key); } }),
          ),
        ]))),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancelar')),
          FilledButton(onPressed: () => Navigator.pop(ctx, Set<String>.from(selected)), child: const Text('Aplicar')),
        ],
      ),
    ));
    if (result == null || !mounted) return;
    setState(() {
      if (result.length == options.length) {
        statisticGroupFilters.remove(category);
      } else {
        statisticGroupFilters[category] = result;
      }
    });
  }
  Widget categoryStatistics() {
    final category = selectedCategory!;
    final def = currentCategory;
    final allGroups = categoryGroups(def);
    final groupDefs = selectedGroup == '' ? <Map<String, dynamic>>[] : groupChildren(allGroups, selectedGroup);
    final filter = statisticGroupFilters[category];
    final filterGroups = selectedGroup == null ? groupChildren(allGroups, null) : groupDefs;
    final filteredRecords = items.where((e) => e['categoria'] == category && inSelectedGroup(e)).where((record) {
      if (filter == null) return true;
      final id = recordGroup(record);
      if (id == null) return filter.contains('__sem_grupo__') && selectedGroup == null;
      if (selectedGroup != null && id == selectedGroup) return filter.contains('__direto__');
      final groups = categoryGroups(def);
      final root = parentOf(groups, id) ?? id;
      return filter.contains(selectedGroup == null ? root : id);
    }).toList();
    final records = filteredRecords;
    final config = statisticsConfig(def);
    final types = statisticTypes(def);
    final labels = orderedFieldLabels(def);
    final charts = config['graficos'] != false;
    final metrics = config['campos'];
    final totals = <Widget>[];
    if (config['quantidade'] != false) totals.add(ListTile(title: const Text('Quantidade de registros'), trailing: Text('${records.length}')));
    if (config['favoritos'] == true) totals.add(ListTile(title: const Text('Favoritos'), trailing: Text('${records.where((r) => r['favorito'] == true).length}')));
    if (groupDefs.isNotEmpty && config['quantidade'] != false) {
      totals.add(statisticBars('Registros por grupo', {
        for (final g in groupDefs) groupLabel(def, g['id'] as String): records.where((r) => groupContains(allGroups, g['id'] as String, recordGroup(r))).length,
        if (selectedGroup == null) 'Sem grupo': records.where((r) => recordGroup(r) == null).length
        else 'Diretamente neste grupo': records.where((r) => recordGroup(r) == selectedGroup).length,
      }, charts));
    }
    for (final f in types.entries) {
      if (metrics is! Map || metrics[f.key] is! List) continue;
      final ops = (metrics[f.key] as List).whereType<String>().where(availableMetrics(f.value).contains).toSet();
      if (ops.isEmpty) continue;
      final label = labels[f.key] ?? f.key;
      final filled = records.where((r) => statisticFilled(fieldValue(r, f.key), f.value)).toList();
      if (ops.contains('filled') && (filled.isNotEmpty || def['estatisticas'] is Map)) totals.add(ListTile(title: Text('$label · Preenchidos'), trailing: Text('${filled.length} / ${records.length}')));
      if (ops.contains('distribution')) {
        final counts = <String, num>{};
        for (final r in filled) {
          final value = fieldValue(r, f.key);
          final parts = value is List ? value.map(filterText).toSet() : {filterText(value)};
          for (final v in parts.where((v) => v.trim().isNotEmpty)) {
            counts.update(v, (n) => n + 1, ifAbsent: () => 1);
          }
        }
        final sorted = counts.entries.toList()..sort((a, b) => b.value.compareTo(a.value));
        if (sorted.isNotEmpty) totals.add(statisticBars('$label · Distribuição', Map.fromEntries(sorted), charts));
      }
      if (!ops.any((o) => ['sum', 'average', 'min', 'max'].contains(o))) continue;
      final byCurrency = <String, List<double>>{};
      final byGroup = <String, Map<String, num>>{};
      for (final r in filled) {
        final raw = '${fieldValue(r, f.key)}'.trim();
        final parts = raw.split(RegExp(r'\s+'));
        final currency = f.value == 'Dinheiro' ? (parts.length > 1 ? parts.first : 'R\$') : '';
        final value = double.tryParse(parts.last.replaceAll(',', '.'));
        if (value == null || !value.isFinite) continue;
        byCurrency.putIfAbsent(currency, () => []).add(value);
        final group = statisticGroup(def, selectedGroup, recordGroup(r));
        byGroup.putIfAbsent(currency, () => {}).update(group, (n) => n + value, ifAbsent: () => value);
      }
      for (final e in byCurrency.entries) {
        final values = e.value;
        final sum = values.fold<double>(0, (a, b) => a + b);
        String fmt(num n) => e.key.isEmpty ? statNumber(n) : '${e.key} ${n.toStringAsFixed(2).replaceAll('.', ',')}';
        totals.add(ListTile(title: Text('$label${e.key.isEmpty ? '' : ' · ${e.key}'}'), subtitle: Text([
          if (ops.contains('sum')) 'Soma: ${fmt(sum)}',
          if (ops.contains('average')) 'Média: ${fmt(sum / values.length)}',
          if (ops.contains('min')) 'Menor valor: ${fmt(values.reduce((a, b) => a < b ? a : b))}',
          if (ops.contains('max')) 'Maior valor: ${fmt(values.reduce((a, b) => a > b ? a : b))}',
        ].join('\n'))));
        if (charts && groupDefs.isNotEmpty && ops.contains('sum')) {
          totals.add(statisticBars('$label · Soma por grupo', byGroup[e.key]!, true, currency: e.key));
        }
      }
    }
    final title = selectedGroup == null ? 'Estatísticas da categoria' : 'Estatísticas: ${groupLabel(def, selectedGroup)}';
    return Card(child: ExpansionTile(key: ValueKey('stats:$category:$selectedGroup'),
      title: Text(title), subtitle: config['quantidade'] != false ? Text('${records.length} registros') : null,
      children: [
        Padding(padding: const EdgeInsets.fromLTRB(16, 4, 16, 0), child: Wrap(alignment: WrapAlignment.end, spacing: 8, children: [
          if (filterGroups.isNotEmpty) TextButton.icon(
            onPressed: saving ? null : () => configureStatisticGroups(def, filterGroups),
            icon: const Icon(Icons.filter_list),
            label: Text(filter == null ? 'Grupos: todos' : 'Grupos: ${filter.length} de ${filterGroups.length}'),
          ),
          TextButton.icon(onPressed: saving ? null : configureStatistics, icon: const Icon(Icons.settings), label: const Text('Configurar estatísticas')),
        ])),
        if (totals.isEmpty) const ListTile(title: Text('Nenhuma estatística disponível.')),
        ...totals,
      ]));
  }
  Widget recordsView() {
    final records = displayedRecords;
    if (viewMode == 'galeria') {
      return LayoutBuilder(builder: (ctx, constraints) => GridView.builder(
        shrinkWrap: true, physics: const NeverScrollableScrollPhysics(),
        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: (constraints.maxWidth / (210 * VisualSettings.cover)).floor().clamp(1, 6).toInt(), mainAxisExtent: 130 + (selectedCategory != null && categoryGroups(currentCategory).isNotEmpty ? 25 : 0) + 150 * VisualSettings.cover + 40 * (VisualSettings.font.value - 1), crossAxisSpacing: 8, mainAxisSpacing: 8),
        itemCount: records.length, itemBuilder: (ctx, index) {
          final item = records[index];
          final def = categoryDefs.firstWhere((c) => c['id'] == item['categoria']);
          return Card(child: InkWell(onTap: saving ? null : () => selecting ? selectRecord(item) : _edit('${item['categoria']}', item), child: Column(children: [
            const SizedBox(height: 8), CoverImage(base64Value: fieldVisible(def, 'capaBase64') ? '${item['capaBase64'] ?? ''}' : '', size: 150 * VisualSettings.cover),
            Padding(padding: const EdgeInsets.all(6), child: Text(_title(item), maxLines: 2, overflow: TextOverflow.ellipsis, textAlign: TextAlign.center)),
            if (recordGroup(item) != null) Text(groupLabel(def, recordGroup(item)), maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(color: silver)),
            const Spacer(), recordActions(item),
          ])));
        }));
    }
    if (viewMode == 'planilha' && selectedCategory != null) {
      final fields = fieldOptions(selectedCategory!);
      final showGroups = categoryGroups(currentCategory).isNotEmpty;
      return SingleChildScrollView(scrollDirection: Axis.horizontal, child: DataTable(
        columns: [if (showGroups) const DataColumn(label: Text('Grupo')), for (final label in fields.values) DataColumn(label: Text(label)), const DataColumn(label: Text('Ações'))],
        rows: [for (final item in records) DataRow(cells: [
          if (showGroups) DataCell(Text(groupLabel(currentCategory, recordGroup(item)))),
          for (final key in fields.keys) DataCell(ConstrainedBox(constraints: const BoxConstraints(maxWidth: 220), child: Text(key == 'nome' ? _title(item) : filterText(fieldValue(item, key)), maxLines: 2, overflow: TextOverflow.ellipsis)), onTap: saving ? null : () => selecting ? selectRecord(item) : _edit('${item['categoria']}', item)),
          DataCell(recordActions(item)),
        ])],
      ));
    }
    return Column(children: [for (final item in records) recordCard(item)]);
  }
  Widget recordControls() {
    final options = <String, String>{'original': 'Ordem original', 'title': 'Nome', 'created': 'Data de criação', 'avaliacao': 'Avaliação', if (selectedCategory != null) ...fieldOptions(selectedCategory!, numeric: true)};
    return Wrap(spacing: 8, runSpacing: 8, crossAxisAlignment: WrapCrossAlignment.center, children: [
      FilterChip(label: const Text('Favoritos'), avatar: Icon(favoritesOnly ? Icons.favorite : Icons.favorite_border, color: red), selected: favoritesOnly, onSelected: (v) => setState(() { selectedIds.clear(); favoritesOnly = v; })),
      if (selectedCategory != null || favoritesOnly || search.trim().isNotEmpty) ...[
        OutlinedButton.icon(onPressed: saving ? null : () => setState(() { if (selecting) { stopSelection(); } else { selecting = true; } }), icon: const Icon(Icons.checklist), label: Text(selecting ? 'Sair da seleção' : 'Selecionar registros')),
        DropdownButton<String>(value: options.containsKey(sortBy[scope]) ? sortBy[scope] : 'original', items: options.entries.map((e) => DropdownMenuItem(value: e.key, child: Text(e.value))).toList(), onChanged: (v) => setState(() => sortBy[scope] = v ?? 'original')),
        IconButton(tooltip: 'Inverter ordem', onPressed: () => setState(() => descending[scope] = !(descending[scope] ?? false)), icon: Icon(descending[scope] == true ? Icons.arrow_downward : Icons.arrow_upward)),
        if (selectedCategory != null) DropdownButton<String>(value: ['lista', 'galeria', 'planilha'].contains(viewMode) ? viewMode : 'lista', items: const [DropdownMenuItem(value: 'lista', child: Text('Lista')), DropdownMenuItem(value: 'galeria', child: Text('Galeria')), DropdownMenuItem(value: 'planilha', child: Text('Planilha'))], onChanged: saving ? null : (v) { if (v != null) changeView(v); }),
        if (selectedCategory != null) OutlinedButton.icon(onPressed: configureFilters, icon: const Icon(Icons.filter_list), label: Text('Filtros (${filters[scope]?.length ?? 0})')),
      ],
    ]);
  }
  Widget recordActions(Map<String, dynamic> item) {
    if (selecting) return Checkbox(value: selectedIds.contains('${item['id']}'), onChanged: saving ? null : (_) => selectRecord(item));
    final category = '${item['categoria']}';
    final site = categoryBase(categoryDefs.firstWhere((c) => c['id'] == category)) == 'Sites' && '${item['site'] ?? ''}'.trim().isNotEmpty;
    return Row(mainAxisSize: MainAxisSize.min, children: [
        IconButton(tooltip: item['favorito'] == true ? 'Remover dos favoritos' : 'Adicionar aos favoritos', icon: Icon(item['favorito'] == true ? Icons.favorite : Icons.favorite_border, color: red), onPressed: saving ? null : () => toggleFavorite(item)),
        PopupMenuButton<String>(enabled: !saving, onSelected: (choice) {
          if (choice == 'edit') _edit(category, item);
          if (choice == 'duplicate') duplicateRecord(item);
          if (choice == 'move') moveRecords(category, {'${item['id']}'});
          if (choice == 'delete') _delete(item);
          if (choice == 'open') _openSite('${item['site']}');
        }, itemBuilder: (_) => [const PopupMenuItem(value: 'edit', child: Text('Editar')), const PopupMenuItem(value: 'duplicate', child: Text('Duplicar registro')), if (categoryGroups(categoryDefs.firstWhere((c) => c['id'] == category)).isNotEmpty) const PopupMenuItem(value: 'move', child: Text('Mover para grupo')), if (site) const PopupMenuItem(value: 'open', child: Text('Abrir no navegador')), const PopupMenuItem(value: 'delete', child: Text('Excluir'))]),
      ]);
  }
  Widget recordCard(Map<String, dynamic> item) {
    final category = '${item['categoria']}';
    final def = categoryDefs.firstWhere((c) => c['id'] == category);
    final site = categoryBase(def) == 'Sites' && '${item['site'] ?? ''}'.trim().isNotEmpty;
    return Card(child: ListTile(
      minTileHeight: 54 * VisualSettings.cover + 16,
      leading: CoverImage(base64Value: fieldVisible(def, 'capaBase64') ? '${item['capaBase64'] ?? ''}' : '', size: 54 * VisualSettings.cover),
      title: Text(_title(item)), subtitle: _recordSubtitle(item, global: selectedCategory == null),
      onTap: saving ? null : () { if (selecting) { selectRecord(item); } else if (site) { _openSite('${item['site']}'); } else { _edit(category, item); } },
      trailing: recordActions(item),
    ));
  }

  String duplicateKey(String value) {
    var text = value.toLowerCase().trim();
    const accents = {'á':'a','à':'a','ã':'a','â':'a','ä':'a','é':'e','ê':'e','è':'e','í':'i','ì':'i','ó':'o','ô':'o','õ':'o','ò':'o','ú':'u','ü':'u','ù':'u','ç':'c'};
    for (final e in accents.entries) { text = text.replaceAll(e.key, e.value); }
    return text.replaceAll(RegExp(r'\s+'), ' ');
  }
  List<List<Map<String, dynamic>>> duplicateGroups() {
    final groups = <String, List<Map<String, dynamic>>>{};
    for (final item in items) {
      final def = categoryDefs.firstWhere((c) => c['id'] == item['categoria']);
      final raw = '${item[categoryBase(def) == 'Sites' ? 'site' : 'nome'] ?? ''}';
      final name = duplicateKey(raw);
      if (name.isEmpty) continue;
      final key = jsonEncode([item['categoria'], name]);
      groups.putIfAbsent(key, () => []).add(item);
    }
    return groups.values.where((g) => g.length > 1).toList();
  }
  Future<void> showDuplicates() async {
    await Navigator.push<void>(context, MaterialPageRoute(builder: (ctx) {
      final groups = duplicateGroups();
      return Scaffold(appBar: AppBar(title: const Text('Possíveis duplicados')), body: ListView(padding: const EdgeInsets.all(16), children: [
        const Text('Registros da mesma categoria com nome ou endereço igual, ignorando maiúsculas, acentos e espaços repetidos. Confira antes de alterar: podem ser registros diferentes.'),
        const SizedBox(height: 12),
        Text('${groups.length} grupo(s) · ${groups.fold<int>(0, (n, g) => n + g.length)} registros'),
        if (groups.isEmpty) const ListTile(title: Text('Nenhum possível duplicado encontrado.')),
        for (final group in groups) Card(child: Column(children: [
          ListTile(title: Text(_title(group.first)), subtitle: Text('${categoryDefs.firstWhere((c) => c['id'] == group.first['categoria'])['nome']} · ${group.length} registros')),
          for (final item in group) ListTile(leading: const Icon(Icons.description_outlined), title: Text(_title(item)), subtitle: Text([if (recordGroup(item) != null) groupLabel(categoryDefs.firstWhere((c) => c['id'] == item['categoria']), recordGroup(item)), _subtitle(item)].join(' · '), maxLines: 3, overflow: TextOverflow.ellipsis), trailing: const Icon(Icons.edit_outlined), onTap: () async {
            Navigator.pop(ctx);
            await _edit('${item['categoria']}', item);
          }),
        ])),
      ]));
    }));
  }
  Future<void> showVisualSettings() async {
    var cover = VisualSettings.cover;
    var font = VisualSettings.font.value;
    final result = await showDialog<bool>(context: context, builder: (ctx) => StatefulBuilder(
      builder: (ctx, update) => AlertDialog(
        title: const Text('Personalização visual'),
        content: SingleChildScrollView(child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
          const Text('Tamanho das capas'),
          Wrap(spacing: 8, children: [
            for (final entry in {0.8: 'Pequeno', 1.0: 'Médio', 1.25: 'Grande'}.entries)
              ChoiceChip(label: Text(entry.value), selected: cover == entry.key, onSelected: (_) => update(() => cover = entry.key)),
          ]),
          const SizedBox(height: 16),
          Text('Tamanho das fontes: ${(font * 100).round()}%'),
          Slider(value: font, min: 0.85, max: 1.2, divisions: 7, label: '${(font * 100).round()}%', onChanged: (v) => update(() => font = v)),
          Text('Exemplo de texto', textScaler: TextScaler.linear(font)),
          TextButton(onPressed: () => update(() { cover = 1.0; font = 1.0; }), child: const Text('Restaurar padrão')),
        ])),
        actions: [TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancelar')), FilledButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Salvar'))],
      )));
    if (result != true || !mounted) return;
    try {
      await VisualSettings.save(cover, font);
      if (mounted) setState(() {});
    } catch (e) { _message('Falha ao salvar preferências: $e'); }
  }

  Future<void> showStatistics() async {
    final counts = <String, int>{};
    var ratings = 0;
    var ratingSum = 0;
    void addRating(dynamic value) {
      final n = ratingValue(value);
      if (n > 0) { ratings++; ratingSum += n; }
    }
    for (final item in items) {
      final category = '${item['categoria']}';
      counts.update(category, (n) => n + 1, ifAbsent: () => 1);
      final def = categoryDefs.firstWhere((c) => c['id'] == category);
      if (standardFields(categoryBase(def)).containsKey('avaliacao') && fieldVisible(def, 'avaliacao')) addRating(item['avaliacao']);
      for (final f in def['campos'] as List) {
        final value = fieldValue(item, 'custom:${f['id']}');
        if (f['tipo'] == 'Avaliação') addRating(value);
      }
    }
    final bytes = utf8.encode(Store.encode(items, categoryDefs)).length;
    final size = bytes >= 1048576 ? '${(bytes / 1048576).toStringAsFixed(2)} MiB' : '${(bytes / 1024).toStringAsFixed(2)} KiB';
    await Navigator.push<void>(context, MaterialPageRoute(builder: (_) => Scaffold(appBar: AppBar(title: const Text('Estatísticas')), body: ListView(padding: const EdgeInsets.all(16), children: [
      Text(Profiles.active == null ? 'Coleção atual' : 'Perfil: ${Profiles.active!['name']}', style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
      Card(child: Column(children: [
        ListTile(title: const Text('Total de registros'), trailing: Text('${items.length}')),
        ListTile(title: const Text('Categorias'), trailing: Text('${categoryDefs.length}')),
        ListTile(title: const Text('Favoritos'), trailing: Text('${items.where((i) => i['favorito'] == true).length}')),
        ListTile(title: const Text('Avaliação média'), subtitle: Text('$ratings avaliações preenchidas'), trailing: Text(ratings == 0 ? '—' : '${(ratingSum / ratings).toStringAsFixed(2)} / 5')),
        ListTile(title: const Text('Tamanho estimado do JSON'), trailing: Text(size)),
        ListTile(title: const Text('Grupos de possíveis duplicados'), trailing: Text('${duplicateGroups().length}')),
      ])),
      const SizedBox(height: 16),
      const Text('Registros por categoria', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
      for (final c in categoryDefs) Padding(padding: const EdgeInsets.symmetric(vertical: 6), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [Expanded(child: Text('${c['nome']}')), Text('${counts[c['id']] ?? 0}')]),
        const SizedBox(height: 5),
        LinearProgressIndicator(value: items.isEmpty ? 0.0 : (counts[c['id']] ?? 0) / items.length, color: red),
      ])),
    ]))));
  }

  @override void initState() { super.initState(); _load(); }
  @override
  void dispose() {
    _navigationFocus.dispose();
    _searchFocus.dispose();
    _searchController.dispose();
    _scrollController.dispose();
    super.dispose();
  }
  Future<void> _load() async {
    try {
      await VisualSettings.load();
      final f = await Store.file;
      if (!await f.exists()) {
        if (!mounted) return;
        final defaults = await showDialog<bool>(context: context, barrierDismissible: false, builder: (ctx) => PopScope(canPop: false, child: AlertDialog(
          title: const Text('Carregar categorias padrão?'),
          content: const Text('Deseja começar com as categorias Filmes, Séries, Livros, Jogos e Sites?'),
          actions: [TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Não')), FilledButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Sim'))],
        )));
        if (!mounted) return;
        await Store.save([], defaults == true ? categories.map(defaultCategory).toList() : []);
      }
      final result = await Store.load();
      if (mounted) setState(() {items = List<Map<String, dynamic>>.from(result['items']); categoryDefs = List<Map<String, dynamic>>.from(result['categorias']); loading = false;});
    }
    catch (e) { if (mounted) {setState(() => loading = false); _message('Erro ao carregar: $e');} }
  }
  void _message(String text) { if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text))); }
  // Generate a category timestamp only when its definition or records change.
  // Keep the stored manual order independent of the current display order.
  List<Map<String, dynamic>> stampCategoryChanges(List<Map<String, dynamic>> next, List<Map<String, dynamic>> nextCats) {
    Map<String, List<Map<String, dynamic>>> byCategory(List<Map<String, dynamic>> records) {
      final grouped = <String, List<Map<String, dynamic>>>{};
      for (final r in records) {
        grouped.putIfAbsent('${r['categoria']}', () => []).add(r);
      }
      return grouped;
    }
    final previousRecords = byCategory(items);
    final nextRecords = byCategory(next);
    final previous = {for (final c in categoryDefs) '${c['id']}': c};
    final now = DateTime.now().toUtc().toIso8601String();
    return nextCats.map((c) {
      final id = '${c['id']}';
      final old = previous[id];
      final oldTimestamp = old?['alteradoEm'];
      final changed = old == null ||
          !sameJsonValue(categoryContent(old), categoryContent(c)) ||
          !sameJsonValue(previousRecords[id] ?? [], nextRecords[id] ?? []);
      final copy = {...c}..remove('alteradoEm');
      if (changed) {
        copy['alteradoEm'] = now;
      } else if (oldTimestamp != null) {
        // CategoryManager can have a snapshot predating the last save.
        copy['alteradoEm'] = oldTimestamp;
      }
      return copy;
    }).toList();
  }

  List<Map<String, dynamic>> orderedCategories() {
    final result = categoryDefs.where((c) => c['oculta'] != true).toList();
    final order = VisualSettings.categoryOrder;
    if (order == 'manual') return result;
    final position = {for (var i = 0; i < result.length; i++) '${result[i]['id']}': i};
    final counts = <String, int>{};
    final dates = <String, DateTime>{};
    final epoch = DateTime.fromMillisecondsSinceEpoch(0, isUtc: true);
    for (final item in items) {
      final id = '${item['categoria']}';
      counts.update(id, (n) => n + 1, ifAbsent: () => 1);
      final created = creationDate(item);
      if (created.isAfter(dates[id] ?? epoch)) {
        dates[id] = created;
      }
    }
    DateTime modified(Map<String, dynamic> c) {
      final saved = DateTime.tryParse('${c['alteradoEm'] ?? ''}');
      if (saved != null) return saved;
      // Old backups have no modification timestamp: use creation information.
      final id = '${c['id']}';
      final micros = id.startsWith('custom_') ? int.tryParse(id.substring(7)) : null;
      final categoryCreated = micros != null && micros > 0 && micros < 8640000000000000000
          ? DateTime.fromMicrosecondsSinceEpoch(micros, isUtc: true) : epoch;
      final recordCreated = dates[id] ?? epoch;
      return categoryCreated.isAfter(recordCreated) ? categoryCreated : recordCreated;
    }
    int alphabetical(Map<String, dynamic> a, Map<String, dynamic> b) =>
        categorySortName('${a['nome']}').compareTo(categorySortName('${b['nome']}'));
    result.sort((a, b) {
      int comparison;
      if (order == 'count') {
        comparison = (counts['${b['id']}'] ?? 0).compareTo(counts['${a['id']}'] ?? 0);
        if (comparison == 0) {
          comparison = alphabetical(a, b);
        }
      } else if (order == 'alphabetical') {
        comparison = alphabetical(a, b);
      } else {
        comparison = modified(b).compareTo(modified(a));
      }
      // Dart sort is not stable. Use the saved manual order for equal keys.
      return comparison != 0 ? comparison : position['${a['id']}']!.compareTo(position['${b['id']}']!);
    });
    return result;
  }

  Future<void> changeCategoryOrder(String order) async {
    if (loading || saving || !categoryOrderLabels.containsKey(order) || order == VisualSettings.categoryOrder) return;
    setState(() => saving = true);
    try {
      await VisualSettings.save(VisualSettings.cover, VisualSettings.font.value, order: order);
    } catch (e) {
      _message('Falha ao salvar ordenação: $e');
    } finally {
      if (mounted) setState(() => saving = false);
    }
  }

  Widget categoryOrderControl() => Wrap(
    spacing: 8,
    crossAxisAlignment: WrapCrossAlignment.center,
    children: [
      const Icon(Icons.sort, color: red),
      const Text('Ordenar categorias:'),
      DropdownButton<String>(
        value: VisualSettings.categoryOrder,
        items: [for (final entry in categoryOrderLabels.entries)
          DropdownMenuItem(value: entry.key, child: Text(entry.value))],
        onChanged: loading || saving ? null : (value) {
          if (value != null) changeCategoryOrder(value);
        },
      ),
    ],
  );

  Future<void> _persist(List<Map<String, dynamic>> next, [List<Map<String, dynamic>>? nextCats]) async {
    if (loading || saving) return;
    setState(() => saving = true);
    try {
      final stamped = stampCategoryChanges(next, nextCats ?? categoryDefs);
      await Store.save(next, stamped);
      if (mounted) setState(() { items = next; categoryDefs = stamped; });
    } catch (e) { _message('Não foi possível salvar: $e'); }
    finally { if (mounted) setState(() => saving = false); }
  }
  Future<void> _edit(String category, [Map<String, dynamic>? existing]) async {
    final result = await Navigator.push<EditorResult>(context, MaterialPageRoute(builder: (_) => Editor(category: category, existing: existing, definition: categoryDefs.firstWhere((e) => e['id'] == category), initialGroup: existing == null && selectedCategory == category ? selectedGroup : null)));
    if (result == null || !mounted) return;
    final updated = result.record;
    final next = [...items];
    if (existing == null) {next.add({...updated, 'criadoEm': DateTime.now().toUtc().toIso8601String(), 'favorito': false});} else {
      final index = next.indexWhere((e) => e['id'] == existing['id']);
      if (index < 0) return;
      next[index] = {...updated, 'favorito': existing['favorito'] == true, 'criadoEm': creationDate(existing).toUtc().toIso8601String()};
    }
    // Persist a new group and its first record together, in the same JSON write.
    final newGroups = result.newGroups;
    final nextCats = newGroups.isEmpty ? categoryDefs : categoryDefs.map((c) =>
        c['id'] == category ? categoryWithGroups(c, [...categoryGroups(c), ...newGroups]) : c).toList();
    await _persist(next, nextCats);
  }
  Future<void> _delete(Map<String, dynamic> item) async {
    final ok = await showDialog<bool>(context: context, builder: (ctx) => AlertDialog(
      title: const Text('Excluir registro?'), content: const Text('Esta ação não pode ser desfeita.'),
      actions: [TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancelar')),
        TextButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Excluir'))]));
    if (ok == true) await _persist(items.where((e) => e['id'] != item['id']).toList());
  }
  Future<void> _saveExport(String json, String fileName, String dialogTitle, String success) async {
    if (loading || saving) return;
    setState(() => saving = true);
    try {
      final bytes = utf8.encode(json);
      final result = await FilePicker.platform.saveFile(
        dialogTitle: dialogTitle, fileName: fileName, type: FileType.custom,
        allowedExtensions: ['json'], bytes: Uint8List.fromList(bytes),
      );
      if (result == null) return;
      if (Platform.isWindows || Platform.isLinux || Platform.isMacOS) {
        final path = result.toLowerCase().endsWith('.json') ? result : '$result.json';
        final output = File(path);
        await output.writeAsBytes(bytes, flush: true);
        if (await output.length() != bytes.length) {
          throw const FileSystemException('Backup incompleto.');
        }
      }
      _message(success);
    } catch (e) {
      _message('Falha ao exportar: $e');
    } finally {
      if (mounted) setState(() => saving = false);
    }
  }

  Future<void> _export() async {
    if (loading || saving) return;
    try {
      await _saveExport(Store.encode(items, categoryDefs), Profiles.backupName,
          'Exportar coleção', 'Backup completo exportado.');
    } catch (e) {
      _message('Falha ao exportar: $e');
    }
  }

  String _exportSlug(String name) {
    final slug = categorySortName(name).replaceAll(RegExp(r'[^a-z0-9_-]+'), '-')
        .replaceAll(RegExp(r'^-+|-+$'), '');
    return slug.isEmpty ? 'categoria' : slug;
  }

  Future<void> _exportPartial(String kind, {String? category, String? groupId, Set<String>? ids}) async {
    if (loading || saving) return;
    try {
      final defs = <Map<String, dynamic>>[];
      final records = <Map<String, dynamic>>[];
      var name = 'selecionados';
      if (kind == 'selecionados') {
        if (ids == null || ids.isEmpty) return;
        records.addAll(items.where((r) => ids.contains('${r['id']}')));
        if (records.isEmpty) return;
        final used = records.map((r) => r['categoria']).toSet();
        for (final def in categoryDefs.where((c) => used.contains(c['id']))) {
          defs.add(scopedCategory(def, records.where((r) => r['categoria'] == def['id']).toList(), kind));
        }
        if (defs.length == 1) {
          name = '${_exportSlug(defs.first['nome'].toString())}-selecionados';
        }
      } else {
        final def = categoryDefs.firstWhere((c) => c['id'] == category);
        name = _exportSlug('${def['nome']}');
        final groups = categoryGroups(def);
        if (kind == 'grupo') {
          if (groupId == null || (groupId.isNotEmpty && !groups.any((g) => g['id'] == groupId))) return;
          name = '$name-${_exportSlug(groupLabel(def, groupId))}';
        }
        if (kind == 'modelo') {
          name = '$name-modelo';
        } else {
          records.addAll(items.where((r) => r['categoria'] == category &&
              (kind != 'grupo' || groupContains(groups, groupId, recordGroup(r)))));
        }
        defs.add(scopedCategory(def, records, kind, groupId: groupId));
      }
      final json = Store.encodePartial(kind, records, defs);
      await _saveExport(json, 'OmegaCollection-$name.json', 'Exportar JSON',
          kind == 'modelo' ? 'Modelo exportado, sem registros.' : '${records.length} registro(s) exportado(s).');
    } catch (e) {
      _message('Falha ao exportar: $e');
    }
  }

  Future<void> _chooseExportCategory() async {
    if (loading || saving || categoryDefs.isEmpty) return;
    final category = await showModalBottomSheet<String>(context: context, builder: (ctx) => SafeArea(
      child: ListView(shrinkWrap: true, children: [
        const ListTile(title: Text('Escolha a categoria para exportar')),
        for (final def in categoryDefs)
          ListTile(
            leading: Icon(chosenCategoryIcon(def), color: chosenCategoryColor(def)),
            title: Text('${def['nome']}'),
            subtitle: Text('${items.where((r) => r['categoria'] == def['id']).length} registro(s)${def['oculta'] == true ? ' · Oculta' : ''}'),
            onTap: () => Navigator.pop(ctx, def['id'] as String),
          ),
      ]),
    ));
    if (!mounted || category == null || loading || saving) return;
    final kind = await showDialog<String>(context: context, builder: (ctx) => AlertDialog(
      title: const Text('Exportar categoria'),
      content: const Text('Exporte todos os registros, grupos e campos ou apenas o modelo de campos, sem registros, grupos e imagens pessoais.'),
      actions: [
        TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancelar')),
        TextButton(onPressed: () => Navigator.pop(ctx, 'modelo'), child: const Text('Modelo')),
        FilledButton(onPressed: () => Navigator.pop(ctx, 'categoria'), child: const Text('Categoria completa')),
      ],
    ));
    if (mounted && kind != null) await _exportPartial(kind, category: category);
  }

  Widget _categoryExportMenu() => PopupMenuButton<String>(
    enabled: !saving,
    tooltip: 'Exportar JSON',
    icon: const Icon(Icons.file_upload_outlined),
    onSelected: (kind) => _exportPartial(kind, category: selectedCategory, groupId: selectedGroup),
    itemBuilder: (_) => [
      const PopupMenuItem(value: 'categoria', child: Text('Exportar categoria')),
      if (selectedGroup != null)
        PopupMenuItem(value: 'grupo', child: Text(selectedGroup == '' ? 'Exportar registros sem grupo' : 'Exportar grupo')),
      const PopupMenuItem(value: 'modelo', child: Text('Exportar modelo (sem registros)')),
    ],
  );

  String mergeKey(dynamic value) {
    dynamic canonical(dynamic v) {
      if (v is Map) {
        final keys = v.keys.map((k) => k.toString()).toList()..sort();
        return {for (final k in keys) k: canonical(v[k])};
      }
      if (v is List) return v.map(canonical).toList();
      return v;
    }
    return jsonEncode(canonical(value));
  }
  String recordMergeKey(Map<String, dynamic> record) => mergeKey(
    Map<String, dynamic>.from(record)..remove('id')..remove('criadoEm')..remove('favorito'));

  Map<String, dynamic>? _matchingCategory(Map<String, dynamic> incoming, List<Map<String, dynamic>> defs) {
    final base = categoryBase(incoming);
    final sameBase = defs.where((c) => categoryBase(c) == base);
    for (final c in sameBase) {
      if (c['id'] == incoming['id']) return c;
    }
    for (final c in sameBase) {
      if ('${c['nome']}'.trim().toLowerCase() == '${incoming['nome']}'.trim().toLowerCase()) return c;
    }
    return null;
  }

  Future<String?> _choosePartialImport(String kind, List<Map<String, dynamic>> defs,
      List<Map<String, dynamic>> records, Map<String, dynamic>? target) {
    final description = {'categoria': 'Categoria', 'grupo': 'Grupo',
      'selecionados': 'Registros selecionados', 'modelo': 'Modelo de categoria'}[kind]!;
    return showDialog<String>(context: context, builder: (ctx) => AlertDialog(
      title: Text('Importar: $description'),
      content: SizedBox(width: 430, child: SingleChildScrollView(child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Text('${defs.map((c) => c['nome']).join(', ')}\n${records.length} registro(s).'),
        const SizedBox(height: 12),
        const Text('Somente as categorias deste arquivo serão afetadas.'),
        const Divider(),
        ListTile(
          leading: const Icon(Icons.merge_type),
          title: const Text('Mesclar'),
          subtitle: const Text('Acrescentar registros e campos às categorias correspondentes, sem apagar os dados atuais. Criar as que não existirem.'),
          onTap: () => Navigator.pop(ctx, 'merge'),
        ),
        ListTile(
          leading: const Icon(Icons.create_new_folder_outlined),
          title: Text(defs.length == 1 ? 'Importar como nova categoria' : 'Importar como novas categorias'),
          subtitle: const Text('Criar cópias independentes, preservando as categorias existentes.'),
          onTap: () => Navigator.pop(ctx, 'newCategory'),
        ),
        if (kind == 'categoria' && target != null)
          ListTile(
            leading: const Icon(Icons.swap_horiz, color: red),
            title: Text('Substituir: ${target['nome']}'),
            subtitle: const Text('Substituir somente esta categoria e seus registros.'),
            onTap: () => Navigator.pop(ctx, 'replaceCategory'),
          ),
      ]))),
      actions: [TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancelar'))],
    ));
  }

  Future<void> _import() async {
    if (loading || saving) return;
    try {
      final picked = await FilePicker.platform.pickFiles(type: FileType.custom, allowedExtensions: ['json'], withData: true);
      if (picked == null) return;
      final p = picked.files.single;
      final bytes = p.bytes ?? (p.path != null ? await File(p.path!).readAsBytes() : null);
      if (bytes == null) throw const FormatException('Não foi possível ler o arquivo.');
      final decoded = Store.decode(utf8.decode(bytes), allowPartial: true);
      final imported = List<Map<String, dynamic>>.from(decoded['items']);
      final importedCats = List<Map<String, dynamic>>.from(decoded['categorias']);
      if (!mounted) return;
      final kind = decoded['tipoExportacao'] as String?;
      final target = kind == 'categoria' ? _matchingCategory(importedCats.single, categoryDefs) : null;
      final String? mode;
      if (kind != null) {
        mode = await _choosePartialImport(kind, importedCats, imported, target);
      } else {
        if (!mounted) return;
        mode = await showDialog<String>(context: context, builder: (ctx) => AlertDialog(
          title: const Text('Importar backup?'),
          content: Text('${imported.length} registro(s) e ${importedCats.length} categoria(s).\n\n'
            'Restaurar backup: substitui toda a coleção e recupera exatamente as categorias do arquivo, inclusive se não houver categorias padrão.\n\n'
            'Mesclar: acrescenta os dados do arquivo, mantendo as categorias e registros atuais.'),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancelar')),
            if (items.isEmpty) ...[
              TextButton(onPressed: () => Navigator.pop(ctx, 'merge'), child: const Text('Mesclar')),
              FilledButton(onPressed: () => Navigator.pop(ctx, 'replace'), child: const Text('Restaurar backup')),
            ] else ...[
              TextButton(onPressed: () => Navigator.pop(ctx, 'replace'), child: const Text('Restaurar backup')),
              FilledButton(onPressed: () => Navigator.pop(ctx, 'merge'), child: const Text('Mesclar')),
            ],
          ]));
      }
      if (!mounted || mode == null || loading || saving) return;
      // Partial files can never reach the whole-collection restoration branch.
      if (kind != null && !['merge', 'newCategory', 'replaceCategory'].contains(mode)) return;
      if (mode == 'replace') {
        final ok = await showDialog<bool>(context: context, builder: (ctx) => AlertDialog(
          title: const Text('Restaurar backup?'),
          content: const Text('Todos os registros e categorias atuais serão substituídos pelos do arquivo. Exporte um backup antes, se necessário.'),
          actions: [TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancelar')),
            FilledButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Restaurar'))]));
        if (!mounted || ok != true || loading || saving) return;
      }
      if (mode == 'replaceCategory') {
        if (kind != 'categoria' || target == null) return;
        final count = items.where((r) => r['categoria'] == target['id']).length;
        final ok = await showDialog<bool>(context: context, builder: (ctx) => AlertDialog(
          title: Text('Substituir ${target['nome']}?'),
          content: Text('Os $count registro(s), campos, grupos e configurações atuais desta categoria serão substituídos pelos do arquivo. As demais categorias serão mantidas.'),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancelar')),
            FilledButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Substituir categoria')),
          ],
        ));
        if (!mounted || ok != true || loading || saving) return;
      }
      final nextCats = mode == 'replace' ? importedCats : (jsonDecode(jsonEncode(categoryDefs)) as List).map((e) => Map<String, dynamic>.from(e as Map)).toList();
      final next = mode == 'replace' ? imported : [...items];
      var added = 0, skipped = 0;
      final usedCats = nextCats.map((c) => '${c['id']}').toSet();
      final usedRecords = next.map((r) => '${r['id']}').toSet();
      var serial = DateTime.now().microsecondsSinceEpoch;
      String fresh(Set<String> used, [String prefix = '']) {
        String id;
        do { id = '$prefix${serial++}'; } while (!used.add(id));
        return id;
      }
      void addImportedRecord(Map<String, dynamic> record) {
        final copy = {...record};
        final id = '${copy['id'] ?? ''}';
        if (id.isEmpty || !usedRecords.add(id)) {
          // Legacy records derive their creation time from their original ID.
          if (copy['criadoEm'] == null && int.tryParse(id) != null) {
            copy['criadoEm'] = creationDate(copy).toUtc().toIso8601String();
          }
          copy['id'] = fresh(usedRecords);
        }
        next.add(copy);
        added++;
      }
      if (mode == 'newCategory') {
        final remap = <String, String>{};
        for (final incoming in importedCats) {
          final id = fresh(usedCats, 'custom_');
          remap['${incoming['id']}'] = id;
          final copy = categoryIdentity(incoming, id, uniqueCategoryName('${incoming['nome']}', nextCats));
          copy['oculta'] = false;
          nextCats.add(copy);
        }
        for (final record in imported) {
          addImportedRecord({...record, 'categoria': remap['${record['categoria']}']!});
        }
      } else if (mode == 'replaceCategory') {
        final id = target!['id'] as String;
        final index = nextCats.indexWhere((c) => c['id'] == id);
        if (index < 0) throw const FormatException('Categoria de destino não encontrada.');
        nextCats[index] = categoryIdentity(importedCats.single, id,
            uniqueCategoryName('${importedCats.single['nome']}', nextCats, except: id));
        next.removeWhere((r) => r['categoria'] == id);
        usedRecords
          ..clear()
          ..addAll(next.map((r) => '${r['id']}'));
        for (final record in imported) {
          addImportedRecord({...record, 'categoria': id});
        }
      } else if (mode == 'merge') {
        final catMap = <String, String>{};
        final fieldMaps = <String, Map<String, String>>{};
        final groupMaps = <String, Map<String, String>>{};
        for (final incoming in importedCats) {
          final oldId = '${incoming['id']}';
          final fields = <String, String>{};
          fieldMaps[oldId] = fields;
          final groups = <String, String>{};
          groupMaps[oldId] = groups;
          final target = _matchingCategory(incoming, nextCats);
          if (target == null) {
            final id = usedCats.add(oldId) ? oldId : fresh(usedCats, 'custom_');
            catMap[oldId] = id;
            nextCats.add(categoryIdentity(incoming, id, uniqueCategoryName('${incoming['nome']}', nextCats)));
            for (final g in categoryGroups(incoming)) { groups['${g['id']}'] = '${g['id']}'; }
            continue;
          }
          catMap[oldId] = '${target['id']}';
          final targetFields = (target['campos'] as List).map((f) => Map<String, dynamic>.from(f as Map)).toList();
          final usedFields = targetFields.map((f) => '${f['id']}').toSet();
          final targetFieldsBeforeMerge = Set<String>.from(usedFields);
          String signature(Map<String, dynamic> f) => mergeKey(Map<String, dynamic>.from(f)..remove('id'));
          for (final raw in incoming['campos'] as List) {
            final f = Map<String, dynamic>.from(raw as Map);
            final fid = '${f['id']}';
            final matches = targetFields.where((x) => signature(x) == signature(f)).toList();
            final exact = matches.where((x) => '${x['id']}' == fid).toList();
            if (exact.isNotEmpty || matches.isNotEmpty) {
              fields[fid] = '${(exact.isNotEmpty ? exact.first : matches.first)['id']}';
            } else {
              final id = usedFields.add(fid) ? fid : fresh(usedFields);
              fields[fid] = id;
              targetFields.add({...f, 'id': id});
            }
          }
          target['campos'] = targetFields;
          final targetGroups = categoryGroups(target);
          final usedGroups = targetGroups.map((g) => '${g['id']}').toSet();
          for (final group in groupTree(categoryGroups(incoming))) {
            final oldGroup = '${group['id']}';
            final parent = groups[groupParent(group)];
            final matches = targetGroups.where((g) => groupParent(g) == parent &&
                '${g['nome']}'.trim().toLowerCase() == '${group['nome']}'.trim().toLowerCase()).toList();
            if (matches.isNotEmpty) {
              groups[oldGroup] = '${matches.first['id']}';
            } else {
              final id = usedGroups.add(oldGroup) ? oldGroup : fresh(usedGroups, 'group_');
              groups[oldGroup] = id;
              targetGroups.add(withGroupParent({...group, 'id': id}, parent));
            }
          }
          if (targetGroups.isNotEmpty) target['grupos'] = targetGroups;
          // Preserve explicit local settings; import missing field configurations
          // with the same field-ID remapping used for record values.
          final incomingStats = incoming['estatisticas'];
          if (incomingStats is Map) {
            final incomingFields = incomingStats['campos'];
            final remapped = <String, dynamic>{};
            if (incomingFields is Map) {
              for (final e in incomingFields.entries) {
                final key = '${e.key}';
                final mapped = key.startsWith('custom:') ? 'custom:${fields[key.substring(7)] ?? key.substring(7)}' : key;
                remapped[mapped] = e.value;
              }
            }
            if (target['estatisticas'] is! Map) {
              target['estatisticas'] = {...Map<String, dynamic>.from(incomingStats), 'campos': remapped};
            } else {
              final local = Map<String, dynamic>.from(target['estatisticas'] as Map);
              final localFields = local['campos'];
              final importedNewFields = <String, dynamic>{
                for (final e in remapped.entries)
                  if (e.key.startsWith('custom:') && !(localFields is Map && localFields.containsKey(e.key)) &&
                      !targetFieldsBeforeMerge.contains(e.key.substring(7))) e.key: e.value,
              };
              if (importedNewFields.isNotEmpty) {
                local['campos'] = {...importedNewFields, if (localFields is Map) ...Map<String, dynamic>.from(localFields)};
                target['estatisticas'] = local;
              }
            }
          }
        }
        final keys = next.map(recordMergeKey).toSet();
        for (final source in imported) {
          final oldCat = '${source['categoria']}';
          final record = withGroup({...source, 'categoria': catMap[oldCat]!}, groupMaps[oldCat]?[recordGroup(source)]);
          final values = source['personalizados'];
          if (values is Map) {
            final mapping = fieldMaps[oldCat]!;
            record['personalizados'] = {for (final e in values.entries) mapping['${e.key}'] ?? '${e.key}': e.value};
          }
          if (!keys.add(recordMergeKey(record))) { skipped++; continue; }
          addImportedRecord(record);
        }
      }
      setState(() => saving = true);
      try {
        // Only a complete restoration preserves backup dates; partial imports are local changes.
        final stamped = mode == 'replace' ? nextCats : stampCategoryChanges(next, nextCats);
        await Store.save(next, stamped);
        if (!mounted) return;
        setState(() {items = next; categoryDefs = stamped; filters.clear(); sortBy.clear(); descending.clear();});
        _clearNavigation();
        _message(switch (mode) {
          'merge' => 'Mesclagem concluída: $added acrescentado(s), $skipped idêntico(s) ignorado(s).',
          'newCategory' => '${importedCats.length} nova(s) categoria(s), $added registro(s) importado(s).',
          'replaceCategory' => 'Categoria substituída: $added registro(s) importado(s).',
          _ => 'Backup restaurado com as categorias do arquivo.',
        });
      } finally { if (mounted) setState(() => saving = false); }
    } catch (e) { _message('Falha ao importar: $e'); }
  }
  Future<void> _reset() async {
    if (loading || saving) return;
    final ok = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => AlertDialog(
        title: const Text('Restaurar estado inicial?'),
        content: const Text(
          'Todos os registros, imagens, categorias e campos personalizados '
          'serão apagados. Depois, você poderá escolher se deseja recriar as categorias padrão.\n\n'
          'Esta ação não pode ser desfeita. Exporte um backup JSON antes de continuar.',
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancelar')),
          FilledButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Apagar tudo')),
        ],
      ),
    );
    if (ok != true || !mounted || loading || saving) return;
    final defaults = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => AlertDialog(
        title: const Text('Carregar categorias padrão?'),
        content: const Text('Deseja começar com as categorias Filmes, Séries, Livros, Jogos e Sites?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancelar')),
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Não')),
          FilledButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Sim')),
        ],
      ),
    );
    if (defaults == null || !mounted || loading || saving) return;
    final nextCats = defaults ? categories.map(defaultCategory).toList() : <Map<String, dynamic>>[];
    setState(() => loading = true);
    try {
      await Store.save([], nextCats);
      if (!mounted) return;
      setState(() {
        items = [];
        categoryDefs = nextCats;
        filters.clear(); sortBy.clear(); descending.clear();
      });
      _clearNavigation();
      _message('Estado inicial restaurado.');
    } catch (e) {
      _message('Não foi possível restaurar: $e');
    } finally {
      if (mounted) setState(() => loading = false);
    }
  }
  Future<void> _openSite(String value) async {
    final raw = value.trim(); if (raw.isEmpty) return;
    final uri = Uri.tryParse(raw.contains('://') ? raw : 'https://$raw');
    if (uri == null || !['https', 'http'].contains(uri.scheme) || uri.host.isEmpty) { _message('Endereço inválido.'); return; }
    try { if (!await launchUrl(uri, mode: LaunchMode.externalApplication)) _message('Não foi possível abrir o site.'); }
    catch (_) { _message('Não foi possível abrir o site.'); }
  }
  Future<void> _manageCategories() async {
    await Navigator.push<void>(context, MaterialPageRoute(builder: (_) => CategoryManager(
      definitions: categoryDefs, items: items,
      onManualOrder: () => changeCategoryOrder('manual'),
      onSave: (cats, records) async {
        await _persist(
          records.map((r) => Map<String, dynamic>.from(jsonDecode(jsonEncode(r)) as Map)).toList(),
          cats.map((c) => Map<String, dynamic>.from(jsonDecode(jsonEncode(c)) as Map)).toList());
        if (!mounted) return;
        setState(() {
          _pruneHistory();
          selectedIds.removeWhere((id) => !items.any((r) => '${r['id']}' == id));
        });
        if (!_validLocation(_currentLocation())) {
          final category = selectedCategory;
          final fallback = CollectionLocation(category: category, query: _searchController.text, favorites: favoritesOnly);
          _applyLocation(_validLocation(fallback) ? fallback : const CollectionLocation());
        }
      },
    )));
  }
  Future<void> newRecord() async {
    if (loading || saving) return;
    if (selectedCategory != null && selectedGroup != null) {
      await _edit(selectedCategory!);
      return;
    }
    final category = await showModalBottomSheet<String>(context: context, builder: (ctx) => SafeArea(child: ListView(shrinkWrap: true, children: [
      const ListTile(title: Text('Escolha a categoria')),
      for (final c in orderedCategories())
        ListTile(leading: Icon(chosenCategoryIcon(c), color: chosenCategoryColor(c)), title: Text(c['nome'].toString()), onTap: () => Navigator.pop(ctx, c['id'])),
    ])));
    if (category != null && mounted && !saving) await _edit(category);
  }

  @override Widget build(BuildContext context) {
    final visibleCategories = orderedCategories().where((c) => items.any((i) => i['categoria'] == c['id'])).map((e) => e['id'].toString()).toList();
    return Focus(
      focusNode: _navigationFocus,
      autofocus: true,
      skipTraversal: true,
      onKeyEvent: _onNavigationKey,
      child: Listener(
        behavior: HitTestBehavior.translucent,
        onPointerDown: _onNavigationPointer,
        child: Scaffold(
          key: _scaffoldKey,
          appBar: AppBar(title: const Row(mainAxisSize: MainAxisSize.min, children: [Text('Ω', style: TextStyle(color: red, fontSize: 32, fontWeight: FontWeight.bold)), SizedBox(width: 10), Text('OmegaCollection')])),
      drawer: Drawer(child: SafeArea(child: ListView(children: [ListTile(leading: Profiles.active == null ? null : ProfileAvatar(photo: Profiles.active?['photoBase64'] as String?), title: const Text('OmegaCollection'), subtitle: Text(Profiles.active == null ? 'Sua coleção. Seu universo.' : 'Perfil: ${Profiles.active!["name"]}')),
        ListTile(leading: const Icon(Icons.people_outline, color: red), title: const Text('Gerenciar perfis'), onTap: loading || saving ? null : () { Navigator.pop(context); VisualSettings.font.value = 1.0; widget.onProfiles(); }),
        ListTile(leading: const Icon(Icons.tune, color: red), title: const Text('Personalização visual'), onTap: loading || saving ? null : () { Navigator.pop(context); showVisualSettings(); }),
        ListTile(leading: const Icon(Icons.bar_chart, color: red), title: const Text('Estatísticas'), onTap: loading || saving ? null : () { Navigator.pop(context); showStatistics(); }),
        ListTile(leading: const Icon(Icons.find_in_page_outlined, color: red), title: const Text('Verificar duplicados'), onTap: loading || saving ? null : () { Navigator.pop(context); showDuplicates(); }),
        ListTile(leading: const Icon(Icons.file_upload_outlined, color: red), title: const Text('Exportar JSON (backup completo)', style: TextStyle(color: red)), onTap: loading || saving ? null : () {Navigator.pop(context); _export();}),
        ListTile(leading: const Icon(Icons.file_upload_outlined, color: red), title: const Text('Exportar categoria ou modelo'), onTap: loading || saving || categoryDefs.isEmpty ? null : () {Navigator.pop(context); _chooseExportCategory();}),
        ListTile(leading: const Icon(Icons.file_download_outlined, color: red), title: const Text('Importar JSON', style: TextStyle(color: red)), onTap: loading || saving ? null : () {Navigator.pop(context); _import();}),
        const Divider(),
        ListTile(
          enabled: !loading && !saving,
          leading: const Icon(Icons.delete_forever_outlined, color: red),
          title: const Text('Restaurar estado inicial', style: TextStyle(color: red)),
          onTap: loading || saving ? null : () { Navigator.pop(context); _reset(); },
        ),
        ]))),
      floatingActionButton: loading || saving ? null : Wrap(alignment: WrapAlignment.end, spacing: 8, runSpacing: 8, children: [
        Builder(builder: (ctx) => FloatingActionButton.extended(heroTag: 'options', backgroundColor: const Color(0xFF25262B), foregroundColor: Colors.white, icon: const Icon(Icons.menu), label: const Text('Opções'), onPressed: () => Scaffold.of(ctx).openDrawer())),
        FloatingActionButton.extended(
          heroTag: 'manage_categories',
          backgroundColor: const Color(0xFF25262B), foregroundColor: Colors.white,
          icon: const Icon(Icons.tune), label: const Text('Gerenciar categorias'),
          onPressed: _manageCategories,
        ),
        FloatingActionButton.extended(heroTag: 'new_record', backgroundColor: red, foregroundColor: Colors.white, icon: const Icon(Icons.add), label: const Text('Novo registro'), onPressed: newRecord),
      ]),
      body: loading ? const Center(child: CircularProgressIndicator()) : Column(children: [
        if (selectedCategory != null || canGoBack || canGoForward) fixedCategoryHeader(),
        Expanded(child: ListView(
          key: ValueKey(_navigationRevision),
          controller: _scrollController,
          primary: false,
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 96),
          children: [
            // Keep search first so Ctrl+F works even with hundreds of subgroups.
            TextField(controller: _searchController, focusNode: _searchFocus,
              onChanged: (v) => setState(() { selectedIds.clear(); search = v.toLowerCase(); }),
              decoration: InputDecoration(prefixIcon: const Icon(Icons.search), hintText: selectedCategory == null ? 'Pesquisar em todos os registros...' : 'Pesquisar registros...')),
            const SizedBox(height: 8),
            if (selectedCategory != null) ...[
              groupControls(),
              const SizedBox(height: 8),
            ],
            recordControls(),
            if (selecting) selectionControls(),
            if (selectedCategory != null) categoryStatistics(),
            const SizedBox(height: 18),
            if (selectedCategory == null && search.trim().isEmpty && !favoritesOnly) ...[
              categoryOrderControl(),
              const SizedBox(height: 8),
              if (visibleCategories.isEmpty) const Padding(padding: EdgeInsets.symmetric(vertical: 64), child: Center(child: Text('Nenhuma categoria com registros visíveis.\nToque em Novo registro ou gerencie suas categorias.', textAlign: TextAlign.center))),
              LayoutBuilder(
                builder: (context, constraints) => GridView(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: (constraints.maxWidth / (220 * VisualSettings.cover)).floor().clamp(1, 6).toInt(),
                    mainAxisExtent: 155 * VisualSettings.cover + 35 * VisualSettings.font.value,
                    mainAxisSpacing: 12,
                    crossAxisSpacing: 12,
                  ),
                  children: [
                    for (final category in visibleCategories)
                      Card(
                        clipBehavior: Clip.antiAlias,
                        child: InkWell(
                          onTap: () => openCategory(category),
                          child: Padding(
                            padding: const EdgeInsets.all(12),
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Expanded(child: CategoryCover(category: categoryDefs.firstWhere((e) => e['id'] == category))),
                                const SizedBox(height: 8),
                                Text(categoryDefs.firstWhere((e) => e['id'] == category)['nome'].toString(), maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 17)),
                                const SizedBox(height: 5),
                                Text(
                                  () {
                                    final n = items.where((e) => e['categoria'] == category).length;
                                    return '$n ${n == 1 ? 'registro' : 'registros'}';
                                  }(),
                                  style: const TextStyle(color: silver),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ] else ...[
              recordsView(),
              if (displayedRecords.isEmpty) const Padding(padding: EdgeInsets.symmetric(vertical: 48), child: Center(child: Text('Nenhum registro encontrado.'))),
            ]
          ],
        )),
      ]),
        ),
      ),
    );
  }

  bool matchesRecord(Map<String, dynamic> item) {
    final query = search.trim();
    if (query.isEmpty) return true;
    final def = categoryDefs.firstWhere((c) => c['id'] == item['categoria'], orElse: () => <String, dynamic>{});
    final images = (def['campos'] as List? ?? []).where((f) => f is Map && f['tipo'] == 'Imagem').map((f) => f['id']).toSet();
    bool matches(dynamic v) {
      if (v is Map) {
        if (v['tipo'] == 'tabela') return matches(v['dados']);
        return v.values.any(matches);
      }
      if (v is List) return v.any(matches);
      return v != null && (v is bool ? (v ? 'sim' : 'não') : v.toString().toLowerCase()).contains(query);
    }
    if (recordGroup(item) != null && groupLabel(def, recordGroup(item)).toLowerCase().contains(query)) return true;
    return item.entries.any((e) {
      if (['capaBase64', 'id', 'criadoEm', 'favorito', 'grupoId'].contains(e.key)) return false;
      if (e.key == 'personalizados' && e.value is Map) return (e.value as Map).entries.any((c) => !images.contains(c.key) && matches(c.value));
      return matches(e.value);
    });
  }
  Iterable<String> textualCustomValues(Map<String, dynamic> item) sync* {
    final values = item['personalizados'];
    if (values is! Map) return;
    final def = categoryDefs.firstWhere((c) => c['id'] == item['categoria'], orElse: () => <String, dynamic>{});
    final imageIds = (def['campos'] as List? ?? []).where((f) => f is Map && (f['tipo'] == 'Imagem' || f['tipo'] == 'Avaliação' || f['tipo'] == 'Tabela')).map((f) => f['id']).toSet();
    for (final entry in values.entries) {
      if (!imageIds.contains(entry.key) && entry.value != null) {
        final value = entry.value;
        yield value is List ? value.join(', ') : value is bool ? (value ? 'Sim' : 'Não') : value.toString();
      }
    }
  }
  String _title(Map<String, dynamic> item) {
    for (final key in ['nome', 'site', 'descricao', 'colecao', 'observacoes']) {
      final value = '${item[key] ?? ''}'.trim(); if (value.isNotEmpty) return value;
    }
    final values = item['personalizados'];
    if (values is Map) { for (final v in textualCustomValues(item)) { if (v.trim().isNotEmpty) return v; } }
    return 'Registro sem título';
  }
  Widget _recordSubtitle(Map<String, dynamic> item, {bool global = false}) {
    final def = categoryDefs.firstWhere((c) => c['id'] == item['categoria']);
    final custom = item['personalizados'];
    final rating = ratingValue(item['avaliacao']);
    final description = [if (recordGroup(item) != null) groupLabel(def, recordGroup(item)), _subtitle(item)].where((v) => v.isNotEmpty).join(' · ');
    return Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisSize: MainAxisSize.min, children: [
      Text(global ? '${def['nome']} · $description' : description, maxLines: 2, overflow: TextOverflow.ellipsis),
      if (standardFields(categoryBase(def)).containsKey('avaliacao') && fieldVisible(def, 'avaliacao') && rating > 0)
        RatingStars(value: rating),
      for (final f in (def['campos'] as List))
        if (f['tipo'] == 'Avaliação' && custom is Map && ratingValue(custom[f['id']]) > 0)
          Wrap(crossAxisAlignment: WrapCrossAlignment.center, children: [Text('${f['nome']}: '), RatingStars(value: ratingValue(custom[f['id']]))]),
    ]);
  }
  String _subtitle(Map<String, dynamic> item) {
    final def = categoryDefs.firstWhere((c) => c['id'] == item['categoria'], orElse: () => <String, dynamic>{});
    if (categoryBase(def) == 'Sites') return [if (fieldVisible(def, 'descricao')) '${item['descricao'] ?? ''}', ...textualCustomValues(item)].where((v) => v.isNotEmpty).join(' · ');
    final parts = ['autor', 'ano', 'formato', 'preco', 'situacao', 'colecao'].where((k) => fieldVisible(def, k)).map((k) => '${item[k] ?? ''}').where((v) => v.isNotEmpty).toList();
    if (categoryBase(def) == 'Séries' && fieldVisible(def, 'temporadas')) parts.insert(0, '${(item['temporadas'] as List? ?? []).length} temporada(s)');
    parts.addAll(textualCustomValues(item).where((v) => v.isNotEmpty));
    return parts.join(' · ');
  }
}

class CollectionDateFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(TextEditingValue oldValue, TextEditingValue newValue) {
    var digits = newValue.text.replaceAll(RegExp(r'[^0-9]'), '');
    if (digits.length > 8) { digits = digits.substring(0, 8); }
    final buffer = StringBuffer();
    for (var i = 0; i < digits.length; i++) {
      if (i == 2 || i == 4) { buffer.write('/'); }
      buffer.write(digits[i]);
    }
    final text = buffer.toString();
    return TextEditingValue(text: text, selection: TextSelection.collapsed(offset: text.length));
  }
}

int tableLimit(dynamic value, int fallback, int max) => (int.tryParse('$value') ?? fallback).clamp(1, max).toInt();

Map<String, dynamic> tableData(Map<String, dynamic> field, dynamic value) {
  final old = value is Map ? value : <String, dynamic>{};
  final rows = tableLimit(old['linhas'] ?? field['linhas'], 5, 100);
  final cols = tableLimit(old['colunas'] ?? field['colunas'], 3, 20);
  final data = old['dados'] is List ? old['dados'] as List : [];
  final widths = old['larguras'] is List ? old['larguras'] as List : [];
  return {'tipo': 'tabela', 'linhas': rows, 'colunas': cols,
    'cabecalho': (old['cabecalho'] ?? field['cabecalho']) == true,
    'larguras': List.generate(cols, (c) => c < widths.length ? (double.tryParse('${widths[c]}') ?? 140).clamp(80, 500).toDouble() : 140.0),
    'dados': List.generate(rows, (r) => List.generate(cols, (c) {
      final row = r < data.length ? data[r] : null;
      return row is List && c < row.length ? '${row[c] ?? ''}' : '';
    }))};
}

bool tableFilled(dynamic value) => value is Map && value['dados'] is List &&
    (value['dados'] as List).any((r) => r is List && r.any((c) => '$c'.trim().isNotEmpty));

class CollectionTableEditor extends StatefulWidget {
  final String label;
  final Map<String, dynamic> value;
  const CollectionTableEditor({super.key, required this.label, required this.value});
  @override State<CollectionTableEditor> createState() => _CollectionTableEditorState();
}
class _CollectionTableEditorState extends State<CollectionTableEditor> {
  late final List<List<String>> data;
  late final List<double> widths;
  late bool header;
  final horizontal = ScrollController();
  final vertical = ScrollController();
  int revision = 0;
  @override void initState() {
    super.initState();
    final copy = tableData({}, widget.value);
    data = (copy['dados'] as List).map((r) => List<String>.from(r as List)).toList();
    widths = List<double>.from(copy['larguras'] as List);
    header = copy['cabecalho'] == true;
  }
  @override void dispose() { horizontal.dispose(); vertical.dispose(); super.dispose(); }
  Future<bool> confirm(String label) async => await showDialog<bool>(context: context, builder: (ctx) => AlertDialog(
    title: Text('Excluir $label?'), content: const Text('Os dados preenchidos serão perdidos.'),
    actions: [TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancelar')), FilledButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Excluir'))])) == true;
  Future<void> removeRow(int r) async {
    if (data.length <= 1) return;
    if (data[r].any((v) => v.isNotEmpty) && !await confirm('linha ${r + 1}')) return;
    if (!mounted) return;
    setState(() { data.removeAt(r); revision++; });
  }
  Future<void> removeColumn(int c) async {
    if (widths.length <= 1) return;
    if (data.any((r) => r[c].isNotEmpty) && !await confirm('coluna ${c + 1}')) return;
    if (!mounted) return;
    setState(() { for (final r in data) { r.removeAt(c); } widths.removeAt(c); revision++; });
  }
  Future<void> resizeColumn(int c) async {
    var width = widths[c];
    final result = await showDialog<double>(context: context, builder: (ctx) => StatefulBuilder(builder: (ctx, update) => AlertDialog(
      title: Text('Largura da coluna ${c + 1}'), content: Slider(value: width, min: 80, max: 500, divisions: 42, label: '${width.round()}', onChanged: (v) => update(() => width = v)),
      actions: [TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancelar')), FilledButton(onPressed: () => Navigator.pop(ctx, width), child: const Text('Aplicar'))])));
    if (result != null && mounted) setState(() => widths[c] = result);
  }
  void save() => Navigator.pop(context, <String, dynamic>{'tipo': 'tabela', 'linhas': data.length, 'colunas': widths.length, 'cabecalho': header, 'larguras': widths, 'dados': data});
  @override Widget build(BuildContext context) {
    final totalWidth = widths.fold<double>(56, (sum, w) => sum + w);
    return Scaffold(appBar: AppBar(title: Text(widget.label), actions: [TextButton(onPressed: save, child: const Text('Aplicar'))]),
      body: Column(children: [
        Padding(padding: const EdgeInsets.all(8), child: Wrap(spacing: 8, runSpacing: 4, crossAxisAlignment: WrapCrossAlignment.center, children: [
          Text('${data.length} linhas × ${widths.length} colunas'),
          OutlinedButton(onPressed: data.length >= 100 ? null : () => setState(() => data.add(List<String>.filled(widths.length, '', growable: true))), child: const Text('+ Linha')),
          OutlinedButton(onPressed: widths.length >= 20 ? null : () => setState(() { widths.add(140); for (final r in data) { r.add(''); } }), child: const Text('+ Coluna')),
          FilterChip(label: const Text('Primeira linha como cabeçalho'), selected: header, onSelected: (v) => setState(() => header = v)),
        ])),
        Expanded(child: Scrollbar(controller: horizontal, thumbVisibility: true, notificationPredicate: (n) => n.metrics.axis == Axis.horizontal,
          child: SingleChildScrollView(controller: horizontal, scrollDirection: Axis.horizontal, child: SizedBox(width: totalWidth, child: Column(children: [
            Row(children: [const SizedBox(width: 56), for (var c = 0; c < widths.length; c++) SizedBox(width: widths[c], child: PopupMenuButton<String>(
              tooltip: 'Opções da coluna ${c + 1}', onSelected: (v) { if (v == 'width') { resizeColumn(c); } else { removeColumn(c); } },
              itemBuilder: (_) => [const PopupMenuItem(value: 'width', child: Text('Ajustar largura')), PopupMenuItem(value: 'delete', enabled: widths.length > 1, child: const Text('Excluir coluna'))],
              child: Padding(padding: const EdgeInsets.all(8), child: Text('Coluna ${c + 1} ▾', overflow: TextOverflow.ellipsis))))]),
            Expanded(child: Scrollbar(controller: vertical, thumbVisibility: true, child: ListView.builder(controller: vertical, itemCount: data.length, itemBuilder: (ctx, r) => Row(key: ValueKey('$revision:$r'), children: [
              SizedBox(width: 56, child: PopupMenuButton<String>(tooltip: 'Opções da linha ${r + 1}', onSelected: (_) => removeRow(r), itemBuilder: (_) => [PopupMenuItem(value: 'delete', enabled: data.length > 1, child: const Text('Excluir linha'))], child: Center(child: Text('${r + 1} ▾')))),
              for (var c = 0; c < widths.length; c++) SizedBox(width: widths[c], child: Padding(padding: const EdgeInsets.all(2), child: TextFormField(
                key: ValueKey('$revision:$r:$c'), initialValue: data[r][c], onChanged: (v) => data[r][c] = v,
                style: TextStyle(fontWeight: header && r == 0 ? FontWeight.bold : FontWeight.normal),
                decoration: InputDecoration(isDense: true, filled: header && r == 0, border: const OutlineInputBorder()), maxLines: 1))),
            ])))),
          ]))))),
      ]), bottomNavigationBar: SafeArea(child: Padding(padding: const EdgeInsets.all(8), child: Row(mainAxisAlignment: MainAxisAlignment.end, children: [TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancelar')), FilledButton(onPressed: save, child: const Text('Aplicar tabela'))]))));
  }
}

class EditorResult {
  final Map<String, dynamic> record;
  final List<Map<String, dynamic>> newGroups;
  const EditorResult(this.record, {this.newGroups = const []});
}

class Editor extends StatefulWidget {
  final String category; final Map<String, dynamic>? existing; final Map<String, dynamic> definition;
  final String? initialGroup;
  const Editor({super.key, required this.category, required this.definition, this.existing, this.initialGroup});
  @override State<Editor> createState() => _EditorState();
}
class _EditorState extends State<Editor> {
  late final Map<String, TextEditingController> fields;
  late List<Map<String, String>> seasons;
  String formato = '', avaliacao = '', situacao = '';
  String capaBase64 = '';
  String groupId = '';
  // Draft metadata stays in the editor until the record is saved.
  final List<Map<String, dynamic>> pendingGroups = [];
  static const createGroupOption = Object();
  final Map<String, TextEditingController> customControllers = {};
  final Map<String, String> customSelections = {};
  final Map<String, List<String>> multipleValues = {};
  final Map<String, bool?> checkValues = {};
  final Map<String, Map<String, dynamic>> customTables = {};
  final Map<String, String> currencies = {};
  static const currencyOptions = ['R\$', 'US\$', '€', '£', '¥', 'CHF', 'ARS'];
  void loadMoney(String id, TextEditingController controller) {
    currencies[id] = currencyOptions.first;
    for (final currency in currencyOptions) {
      if (controller.text.startsWith('$currency ')) {
        currencies[id] = currency;
        controller.text = controller.text.substring(currency.length + 1);
        break;
      }
    }
  }
  String moneyValue(String id, TextEditingController controller) {
    final value = controller.text.trim();
    return value.isEmpty ? '' : '${currencies[id] ?? currencyOptions.first} $value';
  }
  Widget moneyInput(String id, String label, TextEditingController controller) => Padding(
    padding: const EdgeInsets.only(bottom: 12),
    child: Row(children: [
      SizedBox(width: 105, child: DropdownButtonFormField<String>(
        initialValue: currencies[id] ?? currencyOptions.first,
        decoration: const InputDecoration(labelText: 'Moeda'),
        items: currencyOptions.map((c) => DropdownMenuItem(value: c, child: Text(c))).toList(),
        onChanged: (v) => setState(() => currencies[id] = v ?? currencyOptions.first),
      )),
      const SizedBox(width: 12),
      Expanded(child: TextField(controller: controller,
        keyboardType: const TextInputType.numberWithOptions(decimal: true),
        inputFormatters: [TextInputFormatter.withFunction((oldValue, newValue) => RegExp(r'^\d*(?:[,.]\d{0,2})?$').hasMatch(newValue.text) ? newValue : oldValue)],
        decoration: InputDecoration(labelText: label))),
    ]));
  String get recordTitle {
    final old = widget.existing ?? {};
    for (final key in ['nome', 'site', 'descricao', 'colecao', 'observacoes']) {
      final value = '${old[key] ?? ''}'.trim();
      if (value.isNotEmpty) { return value; }
    }
    final values = old['personalizados'];
    if (values is Map) {
      for (final field in customFields.where((f) => f['tipo'] != 'Imagem' && f['tipo'] != 'Tabela')) {
        final value = '${values[field['id']] ?? ''}'.trim();
        if (value.isNotEmpty) { return value; }
      }
    }
    return 'Registro sem título';
  }
  List<Map<String, dynamic>> get customFields => (widget.definition['campos'] as List).map((e) => Map<String, dynamic>.from(e as Map)).toList();
  Future<void> pickCover([String? customId]) async {
    try {
      final optimized = await pickOptimizedImage();
      if (optimized == null || !mounted) return;
      setState(() {
        if (customId == null) { capaBase64 = optimized; }
        else { customSelections[customId] = optimized; }
      });
    } catch (e) { if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Não foi possível selecionar a capa: $e'))); }
  }
  bool showField(String key) => fieldVisible(widget.definition, key);
  String get base => categoryBase(widget.definition);
  bool get isBuiltin => base.isNotEmpty;
  final keys = ['nome', 'ano', 'autor', 'preco', 'site', 'descricao', 'colecao', 'observacoes'];
  @override void initState() {
    super.initState(); final old = widget.existing ?? {};
    final initial = widget.existing == null ? widget.initialGroup : recordGroup(old);
    if (categoryGroups(widget.definition).any((g) => g['id'] == initial)) groupId = initial!;
    fields = {for (final k in keys) k: TextEditingController(text: '${old[k] ?? ''}')};
    loadMoney('preco', fields['preco']!);
    capaBase64 = '${old['capaBase64'] ?? ''}';
    formato = '${old['formato'] ?? ''}'; avaliacao = '${old['avaliacao'] ?? ''}'; situacao = '${old['situacao'] ?? ''}';
    final oldCustom = old['personalizados'] is Map ? old['personalizados'] as Map : <String, dynamic>{};
    for (final f in customFields) {
      final id = f['id'].toString();
      customControllers[id] = TextEditingController(text: '${oldCustom[id] ?? ''}');
      customSelections[id] = '${oldCustom[id] ?? ''}';
      if (f['tipo'] == 'Seleção múltipla') { multipleValues[id] = oldCustom[id] is List ? (oldCustom[id] as List).map((e) => '$e').toList() : <String>[]; }
      if (f['tipo'] == 'Caixa de seleção') { checkValues[id] = oldCustom[id] is bool ? oldCustom[id] as bool : null; }
      if (f['tipo'] == 'Tabela') { customTables[id] = tableData(f, oldCustom[id]); }
      if (f['tipo'] == 'Dinheiro') { loadMoney(id, customControllers[id]!); }
    }
    seasons = (old['temporadas'] as List? ?? []).map((e) => Map<String, String>.from((e as Map).map((k, v) => MapEntry('$k', '$v')))).toList();
  }
  @override void dispose() {for (final c in fields.values) {c.dispose();} for (final c in customControllers.values) {c.dispose();} super.dispose();}
  Future<void> createGroupInEditor() async {
    final groups = [...categoryGroups(widget.definition), ...pendingGroups];
    var name = '';
    String? parent = groupId.isEmpty ? null : (parentOf(groups, groupId) ?? groupId);
    if (!groupChildren(groups, null).any((g) => g['id'] == parent)) parent = null;
    final formKey = GlobalKey<FormState>();
    final result = await showDialog<Map<String, dynamic>>(context: context, builder: (ctx) {
      void submit() {
        if (formKey.currentState?.validate() == true) {
          Navigator.pop(ctx, withGroupParent({'nome': name.trim()}, parent));
        }
      }
      return StatefulBuilder(builder: (ctx, update) => AlertDialog(
        title: const Text('Criar grupo ou subgrupo'),
        content: SizedBox(width: 360, child: SingleChildScrollView(child: Form(
          key: formKey,
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            DropdownButtonFormField<String>(
              initialValue: parent ?? '',
              isExpanded: true,
              decoration: const InputDecoration(labelText: 'Grupo principal'),
              items: [
                const DropdownMenuItem(value: '', child: Text('Nenhum — grupo principal')),
                for (final g in groupChildren(groups, null))
                  DropdownMenuItem(value: g['id'] as String, child: Text('${g['nome']}', overflow: TextOverflow.ellipsis)),
              ],
              onChanged: (v) => update(() => parent = v == '' ? null : v),
            ),
            const SizedBox(height: 12),
            TextFormField(
            autofocus: true,
            textCapitalization: TextCapitalization.sentences,
            decoration: const InputDecoration(labelText: 'Nome do grupo'),
            onChanged: (value) => name = value,
            onFieldSubmitted: (_) => submit(),
            validator: (value) {
              final normalized = (value ?? '').trim().toLowerCase();
              if (normalized.isEmpty) return 'Informe o nome do grupo.';
              if (normalized == 'todos' || normalized == 'sem grupo') {
                return 'Escolha outro nome.';
              }
              if (groups.any((g) => groupParent(g) == parent && '${g['nome']}'.trim().toLowerCase() == normalized)) {
                return 'Já existe um grupo com esse nome.';
              }
              return null;
            },
          ),
           ]),
        ))),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancelar')),
          FilledButton(onPressed: submit, child: const Text('Criar grupo')),
        ],
      ));
    });
    if (result == null || !mounted) return;
    final used = groups.map((g) => g['id']).toSet();
    var id = 'group_${newId()}';
    while (used.contains(id)) {
      id = 'group_${newId()}';
    }
    setState(() {
      pendingGroups.add({...result, 'id': id, 'icone': 'folder'});
      groupId = id;
    });
  }

  Widget groupInput() {
    final groups = [...categoryGroups(widget.definition), ...pendingGroups];
    final definition = categoryWithGroups(widget.definition, groups);
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: InputDecorator(
        decoration: const InputDecoration(labelText: 'Grupo ou subgrupo (opcional)'),
        child: DropdownButtonHideUnderline(
          child: DropdownButton<Object>(
            value: groupId,
            isExpanded: true,
            isDense: true,
            items: [
              const DropdownMenuItem<Object>(value: '', child: Text('Sem grupo')),
              for (final g in groupTree(groups))
                DropdownMenuItem<Object>(value: g['id'], child: Text(groupLabel(definition, g['id'] as String), overflow: TextOverflow.ellipsis)),
              const DropdownMenuItem<Object>(
                value: createGroupOption,
                child: Row(children: [Icon(Icons.add, color: red), SizedBox(width: 8), Expanded(child: Text('Criar grupo ou subgrupo'))]),
              ),
            ],
            onChanged: (value) {
              if (value == createGroupOption) {
                createGroupInEditor();
              } else if (value is String) {
                setState(() => groupId = value);
              }
            },
          ),
        ),
      ),
    );
  }

  Widget input(String key, String label, {TextInputType? keyboard}) => Padding(padding: const EdgeInsets.only(bottom: 12), child: TextField(controller: fields[key], keyboardType: keyboard, inputFormatters: key == 'ano' ? [FilteringTextInputFormatter.digitsOnly, LengthLimitingTextInputFormatter(4)] : null, maxLines: key == 'observacoes' || key == 'descricao' ? 3 : 1, decoration: InputDecoration(labelText: label)));
  Widget dropdown(String label, String value, List<String> choices, ValueChanged<String> update) => Padding(padding: const EdgeInsets.only(bottom: 12), child: DropdownButtonFormField<String>(initialValue: value, decoration: InputDecoration(labelText: label), items: ['', ...choices].map((v) => DropdownMenuItem(value: v, child: Text(v.isEmpty ? 'Não informado' : v))).toList(), onChanged: (v) => setState(() => update(v ?? ''))));
  Future<void> addSeason([int? index]) async {
    final previous = index == null ? <String, String>{} : seasons[index];
    final number = TextEditingController(text: previous['numero'] ?? '');
    final name = TextEditingController(text: previous['nome'] ?? '');
    final year = TextEditingController(text: previous['ano'] ?? '');
    final result = await showDialog<Map<String, String>>(context: context, builder: (ctx) => AlertDialog(title: Text(index == null ? 'Adicionar temporada' : 'Editar temporada'), content: SingleChildScrollView(child: Column(mainAxisSize: MainAxisSize.min, children: [
      TextField(controller: number, keyboardType: TextInputType.number, inputFormatters: [FilteringTextInputFormatter.digitsOnly], decoration: const InputDecoration(labelText: 'Número')),
      TextField(controller: name, decoration: const InputDecoration(labelText: 'Nome (opcional)')),
      TextField(controller: year, keyboardType: TextInputType.number, inputFormatters: [FilteringTextInputFormatter.digitsOnly, LengthLimitingTextInputFormatter(4)], decoration: const InputDecoration(labelText: 'Ano'))])),
      actions: [TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancelar')),
        FilledButton(onPressed: () {if ([number.text, name.text, year.text].every((e) => e.trim().isEmpty)) return;
          Navigator.pop(ctx, {'numero': number.text.trim(), 'nome': name.text.trim(), 'ano': year.text.trim()});}, child: const Text('Salvar'))]));
    number.dispose(); name.dispose(); year.dispose();
    if (result != null) setState(() {if (index == null) {seasons.add(result);} else {seasons[index] = result;}});
  }
  Widget ratingInput(String label, int value, ValueChanged<int> update) => Padding(
    padding: const EdgeInsets.only(bottom: 12),
    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(label), RatingStars(value: value, onChanged: update),
      Text(value == 0 ? 'Não avaliado' : '$value de 5 estrelas'),
    ]));
  Widget customInput(Map<String, dynamic> field) {
    final id = field['id'].toString();
    final type = field['tipo'].toString();
    final label = field['nome'].toString();
    final controller = customControllers[id]!;
    if (type == 'Seleção múltipla') {
      final selected = multipleValues[id]!;
      final options = <String>{...(field['opcoes'] as List? ?? []).map((e) => '$e'), ...selected};
      return Padding(padding: const EdgeInsets.only(bottom: 12), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(label), Wrap(spacing: 8, children: [for (final option in options) FilterChip(label: Text(option), selected: selected.contains(option), onSelected: (v) => setState(() { if (v) { selected.add(option); } else { selected.remove(option); } }))]),
      ]));
    }
    if (type == 'Caixa de seleção') {
      return DropdownButtonFormField<String>(initialValue: checkValues[id] == null ? '' : checkValues[id]! ? 'Sim' : 'Não', decoration: InputDecoration(labelText: label), items: ['', 'Sim', 'Não'].map((v) => DropdownMenuItem(value: v, child: Text(v.isEmpty ? 'Não informado' : v))).toList(), onChanged: (v) => setState(() => checkValues[id] = v == null || v.isEmpty ? null : v == 'Sim'));
    }
    if (type == 'Horário') {
      return Padding(padding: const EdgeInsets.only(bottom: 12), child: TextField(controller: controller, readOnly: true, decoration: InputDecoration(labelText: '$label (HH:MM)', suffixIcon: IconButton(icon: const Icon(Icons.clear), onPressed: () => setState(controller.clear))), onTap: () async {
        final parts = controller.text.split(':');
        final h = parts.length == 2 ? int.tryParse(parts[0]) : null;
        final m = parts.length == 2 ? int.tryParse(parts[1]) : null;
        final picked = await showTimePicker(context: context, initialTime: h != null && m != null && h >= 0 && h < 24 && m >= 0 && m < 60 ? TimeOfDay(hour: h, minute: m) : TimeOfDay.now(), builder: (ctx, child) => MediaQuery(data: MediaQuery.of(ctx).copyWith(alwaysUse24HourFormat: true), child: child!));
        if (picked != null && mounted) setState(() => controller.text = '${picked.hour.toString().padLeft(2, '0')}:${picked.minute.toString().padLeft(2, '0')}');
      }));
    }
    if (type == 'Cor') {
      final hex = controller.text;
      final parsed = int.tryParse(hex.replaceFirst('#', ''), radix: 16);
      return Padding(padding: const EdgeInsets.only(bottom: 12), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(label), Wrap(spacing: 6, runSpacing: 6, children: [for (final color in [Colors.red, Colors.orange, Colors.yellow, Colors.green, Colors.teal, Colors.blue, Colors.indigo, Colors.purple, Colors.pink, Colors.brown, Colors.grey, Colors.black, Colors.white]) InkWell(onTap: () => setState(() => controller.text = '#${(color.toARGB32() & 0xFFFFFF).toRadixString(16).padLeft(6, '0').toUpperCase()}'), child: Container(width: 34, height: 34, decoration: BoxDecoration(color: color, border: Border.all(color: silver), borderRadius: BorderRadius.circular(6))))]),
        TextField(controller: controller, maxLength: 7, onChanged: (_) => setState(() {}), decoration: InputDecoration(hintText: '#RRGGBB', prefixIcon: Icon(Icons.circle, color: parsed == null ? silver : Color(0xFF000000 | (parsed & 0xFFFFFF))), suffixIcon: IconButton(icon: const Icon(Icons.clear), onPressed: () => setState(controller.clear)))),
      ]));
    }
    if (type == 'Link') {
      return Padding(padding: const EdgeInsets.only(bottom: 12), child: TextField(controller: controller, keyboardType: TextInputType.url, decoration: InputDecoration(labelText: label, suffixIcon: IconButton(icon: const Icon(Icons.open_in_new), tooltip: 'Abrir link', onPressed: () async {
        final raw = controller.text.trim();
        final uri = Uri.tryParse(raw.contains('://') ? raw : 'https://$raw');
        bool opened = false;
        if (uri != null && ['http', 'https'].contains(uri.scheme) && uri.host.isNotEmpty) { try { opened = await launchUrl(uri, mode: LaunchMode.externalApplication); } catch (_) {} }
        if (!opened && mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Não foi possível abrir o link.')));
      }))));
    }
    if (type == 'Tabela') {
      final value = customTables[id]!;
      return Card(child: ListTile(title: Text(label), subtitle: Text('${value['linhas']} linhas × ${value['colunas']} colunas'), trailing: const Icon(Icons.table_chart_outlined), onTap: () async {
        final result = await Navigator.push<Map<String, dynamic>>(context, MaterialPageRoute(builder: (_) => CollectionTableEditor(label: label, value: value)));
        if (result != null && mounted) setState(() => customTables[id] = result);
      }));
    }
    if (type == 'Avaliação') { return ratingInput(label, ratingValue(customSelections[id]), (v) => setState(() => customSelections[id] = v == 0 ? '' : '$v')); }
    if (type == 'Dinheiro') { return moneyInput(id, label, customControllers[id]!); }
    if (type == 'Imagem') {
      final value = customSelections[id] ?? '';
      return Padding(padding: const EdgeInsets.only(bottom: 12), child: Row(children: [
        CoverImage(base64Value: value, size: 88), const SizedBox(width: 16),
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(label), OutlinedButton.icon(onPressed: () => pickCover(id), icon: const Icon(Icons.image_outlined), label: const Text('Escolher imagem')),
          if (value.isNotEmpty) TextButton(onPressed: () => setState(() => customSelections[id] = ''), child: const Text('Remover imagem')),
          const Text('PNG, JPG, JPEG ou WebP (até 20 MB, otimização automática).'),
        ])),
      ]));
    }
    if (type == 'Seleção' || type == 'Sim/Não') {
      final opts = type == 'Sim/Não' ? ['Sim', 'Não'] : (field['opcoes'] as List? ?? []).map((e) => e.toString()).toList();
      final value = customSelections[id] ?? '';
      return Padding(padding: const EdgeInsets.only(bottom: 12), child: DropdownButtonFormField<String>(
        key: ValueKey('$id:$value'), initialValue: value.isEmpty || !opts.contains(value) ? '' : value,
        decoration: InputDecoration(labelText: label),
        items: ['', ...opts].map((e) => DropdownMenuItem(value: e, child: Text(e.isEmpty ? 'Não informado' : e))).toList(),
        onChanged: (v) => setState(() => customSelections[id] = v ?? ''),
      ));
    }
    return Padding(padding: const EdgeInsets.only(bottom: 12), child: TextField(
      controller: customControllers[id],
      minLines: type == 'Texto longo' ? 4 : 1,
      maxLines: type == 'Texto longo' ? 12 : 1,
      keyboardType: type == 'Texto longo' ? TextInputType.multiline : type == 'Número' || type == 'Data' ? TextInputType.number : TextInputType.text,
      inputFormatters: type == 'Número' ? [FilteringTextInputFormatter.digitsOnly] : type == 'Data' ? [CollectionDateFormatter()] : null,
      decoration: InputDecoration(labelText: '$label${type == 'Data' ? ' (DD/MM/AAAA)' : ''}'),
    ));
  }
  void save() {
    for (final f in customFields.where((f) => f['tipo'] == 'Cor')) {
      final value = customControllers['${f['id']}']!.text.trim();
      if (value.isNotEmpty && !RegExp(r'^#[0-9a-fA-F]{6}$').hasMatch(value)) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Informe a cor no formato #RRGGBB.')));
        return;
      }
    }
    final values = {for (final e in fields.entries) if (isBuiltin || e.key == 'nome' || e.value.text.trim().isNotEmpty) e.key: e.key == 'preco' && base == 'Jogos' ? moneyValue('preco', e.value) : e.value.text.trim()};
    final personalized = <String, dynamic>{for (final f in customFields) f['id'].toString(): f['tipo'] == 'Seleção múltipla' ? multipleValues[f['id'].toString()] : f['tipo'] == 'Caixa de seleção' ? checkValues[f['id'].toString()] : f['tipo'] == 'Tabela' ? customTables[f['id'].toString()] : f['tipo'] == 'Avaliação' ? ratingValue(customSelections[f['id'].toString()]) : f['tipo'] == 'Dinheiro' ? moneyValue(f['id'].toString(), customControllers[f['id'].toString()]!) : f['tipo'] == 'Seleção' || f['tipo'] == 'Sim/Não' || f['tipo'] == 'Imagem' ? (customSelections[f['id'].toString()] ?? '') : (customControllers[f['id'].toString()]?.text.trim() ?? '')};
    final hasText = values.values.any((v) => v.isNotEmpty) || personalized.values.any((v) => v is List ? v.isNotEmpty : v is Map ? tableFilled(v) : v is int ? v > 0 : v != null && v.toString().isNotEmpty);
    if (!hasText && formato.isEmpty && ratingValue(avaliacao) == 0 && situacao.isEmpty && seasons.isEmpty && capaBase64.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Preencha ao menos um campo.'))); return;
    }
    final record = <String, dynamic>{'id': widget.existing?['id'] ?? DateTime.now().microsecondsSinceEpoch.toString(), 'categoria': widget.category, ...values, 'personalizados': personalized,
      if (capaBase64.isNotEmpty) 'capaBase64': capaBase64,
      if ((isBuiltin && base != 'Sites') || (!isBuiltin && formato.isNotEmpty)) 'formato': formato,
      if (isBuiltin && base != 'Sites') 'avaliacao': ratingValue(avaliacao),
      if (base == 'Jogos' && (widget.existing?['avaliacao'] == 'Bom' || widget.existing?['avaliacao'] == 'Ruim' || widget.existing?['avaliacaoAnterior'] != null)) 'avaliacaoAnterior': widget.existing?['avaliacaoAnterior'] ?? widget.existing?['avaliacao'] ?? avaliacao,
      if (base == 'Jogos') 'situacao': situacao,
      if (base == 'Séries') 'temporadas': seasons};
    final parent = parentOf([...categoryGroups(widget.definition), ...pendingGroups], groupId);
    Navigator.pop(context, EditorResult(
      withGroup(record, groupId),
      newGroups: pendingGroups.where((g) => g['id'] == groupId || g['id'] == parent).toList(),
    ));
  }
  Widget orderedInput(String key) {
    if (key.startsWith('custom:')) {
      return customInput(customFields.firstWhere((f) => 'custom:${f['id']}' == key));
    }
    if (!showField(key) && key != 'nome' && key != 'site') return const SizedBox.shrink();
    switch (key) {
      case 'nome': return input('nome', 'Nome');
      case 'site': return input('site', 'Endereço do site');
      case 'ano': return input('ano', 'Ano', keyboard: TextInputType.number);
      case 'autor': return input('autor', 'Autor');
      case 'formato': return dropdown('Formato', formato, base == 'Livros' ? ['Físico', 'E-book'] : ['Físico', 'Digital'], (v) => formato = v);
      case 'preco': return moneyInput('preco', 'Preço pago', fields['preco']!);
      case 'situacao': return dropdown('Situação', situacao, ['Baixar', 'Não baixar', 'Terminei', 'Abandonei'], (v) => situacao = v);
      case 'avaliacao': return ratingInput('Avaliação', ratingValue(avaliacao), (v) => setState(() => avaliacao = v == 0 ? '' : '$v'));
      case 'descricao': return input('descricao', 'Sobre o que é o site');
      case 'colecao': return input('colecao', 'Coleção');
      case 'observacoes': return input('observacoes', 'Observações');
      case 'temporadas': return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [

        const Text('Temporadas', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
        for (var i = 0; i < seasons.length; i++) ListTile(title: Text('Temporada ${seasons[i]['numero']?.isEmpty == true ? '?' : seasons[i]['numero']} ${seasons[i]['nome'] ?? ''}'),
          subtitle: Text('Ano: ${seasons[i]['ano']?.isEmpty == true ? 'não informado' : seasons[i]['ano']}'),
          onTap: () => addSeason(i), trailing: IconButton(icon: const Icon(Icons.delete_outline), onPressed: () => setState(() => seasons.removeAt(i)))),
        OutlinedButton.icon(onPressed: () => addSeason(), icon: const Icon(Icons.add), label: const Text('Adicionar temporada')),
        const SizedBox(height: 12)
      ]);
      case 'capaBase64': return Column(children: [

        const SizedBox(height: 12),
        Row(children: [CoverImage(base64Value: capaBase64, size: 88), const SizedBox(width: 16),
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            OutlinedButton.icon(onPressed: pickCover, icon: const Icon(Icons.image_outlined), label: const Text('Escolher capa')),
            if (capaBase64.isNotEmpty) TextButton(onPressed: () => setState(() => capaBase64 = ''), child: const Text('Remover capa')),
            const Text('PNG, JPG ou WebP (até 20 MB). Imagem otimizada e incluída no backup JSON.', style: TextStyle(fontSize: 12, color: silver)),
          ]))]), const SizedBox(height: 12),
      ]);
      default: return const SizedBox.shrink();
    }
  }
  @override Widget build(BuildContext context) => Scaffold(appBar: AppBar(title: Text(widget.existing == null ? 'Novo: ${widget.definition['nome']}' : 'Editar: $recordTitle')),
    body: ListView(padding: const EdgeInsets.all(16), children: [
      groupInput(),
      for (final key in orderedFieldLabels(widget.definition).keys) KeyedSubtree(key: ValueKey(key), child: orderedInput(key)),
      const SizedBox(height: 12), FilledButton.icon(onPressed: save, icon: const Icon(Icons.save_outlined), label: const Text('Salvar registro')),
      const SizedBox(height: 20), const Text('Todos os campos são opcionais, mas pelo menos um precisa ter dados.', textAlign: TextAlign.center, style: TextStyle(color: silver))
    ]));
}


// Resize locally, preserving aspect ratio and transparency. No external service.
Future<String?> pickOptimizedImage({bool category = false, bool profile = false}) async {
  final result = await FilePicker.platform.pickFiles(
    type: FileType.custom, allowedExtensions: ['png', 'jpg', 'jpeg', 'webp'], withData: true);
  if (result == null) return null;
  final selected = result.files.single;
  final bytes = selected.bytes ?? (selected.path == null ? null : await File(selected.path!).readAsBytes());
  if (bytes == null || bytes.isEmpty) throw const FormatException('Imagem indisponível.');
  if (bytes.length > 20 * 1024 * 1024) throw const FormatException('Escolha uma imagem de até 20 MB.');
  final buffer = await ui.ImmutableBuffer.fromUint8List(bytes);
  try {
    final descriptor = await ui.ImageDescriptor.encoded(buffer);
    try {
      if (descriptor.width * descriptor.height > 40000000) {
        throw const FormatException('Imagem com resolução muito alta.');
      }
      final maxWidth = profile ? 256 : (category ? 640 : 800);
      final maxHeight = profile ? 256 : (category ? 360 : 1000);
      final targetBytes = profile ? 50 * 1024 : (category ? 100 * 1024 : 200 * 1024);
      final sx = maxWidth / descriptor.width;
      final sy = maxHeight / descriptor.height;
      var scale = sx < sy ? sx : sy;
      if (scale > 1) { scale = 1; }
      if (scale == 1 && bytes.length <= targetBytes) return base64Encode(bytes);
      while (true) {
        final w = (descriptor.width * scale).round().clamp(1, maxWidth).toInt();
        final h = (descriptor.height * scale).round().clamp(1, maxHeight).toInt();
        final codec = await descriptor.instantiateCodec(targetWidth: w, targetHeight: h);
        try {
          final frame = await codec.getNextFrame();
          try {
            final data = await frame.image.toByteData(format: ui.ImageByteFormat.png);
            if (data == null) throw const FormatException('Não foi possível converter a imagem.');
            final optimized = data.buffer.asUint8List(data.offsetInBytes, data.lengthInBytes);
            if (optimized.length <= targetBytes) return base64Encode(optimized);
          } finally { frame.image.dispose(); }
        } finally { codec.dispose(); }
        if (w == 1 && h == 1) throw const FormatException('Não foi possível reduzir a imagem.');
        scale *= 0.8;
      }
    } finally { descriptor.dispose(); }
  } finally { buffer.dispose(); }
}

class GroupManagerResult {
  final List<Map<String, dynamic>> groups;
  final List<Map<String, dynamic>> records;
  const GroupManagerResult(this.groups, this.records);
}

Future<GroupManagerResult?> showGroupManager(BuildContext context,
    Map<String, dynamic> category, List<Map<String, dynamic>> records, {String? initialParent}) {
  return showDialog<GroupManagerResult>(context: context,
    builder: (_) => GroupManagerDialog(category: category, records: records, initialParent: initialParent));
}

class GroupManagerDialog extends StatefulWidget {
  final Map<String, dynamic> category;
  final List<Map<String, dynamic>> records;
  final String? initialParent;
  const GroupManagerDialog({super.key, required this.category, required this.records, this.initialParent});
  @override
  State<GroupManagerDialog> createState() => _GroupManagerDialogState();
}

class _GroupManagerDialogState extends State<GroupManagerDialog> {
  late final List<Map<String, dynamic>> groups = categoryGroups(widget.category);
  // Edits stay in this dialog until the user presses Salvar grupos.
  late List<Map<String, dynamic>> records = [...widget.records];
  late String? managingParent = widget.initialParent;
  List<Map<String, dynamic>> get siblings => groupChildren(groups, managingParent);
  void reorder(int oldIndex, int newIndex) {
    final ordered = siblings;
    if (newIndex > oldIndex) newIndex--;
    ordered.insert(newIndex, ordered.removeAt(oldIndex));
    var i = 0;
    for (var j = 0; j < groups.length; j++) {
      if (groupParent(groups[j]) == managingParent) groups[j] = ordered[i++];
    }
  }

  Future<void> editGroup([Map<String, dynamic>? existing]) async {
    final draft = existing == null
        ? withGroupParent({'id': 'group_${newId()}', 'nome': '', 'icone': 'folder'}, managingParent)
        : {...existing};
    var groupName = '${draft['nome']}';
    String? error;
    final result = await showDialog<Map<String, dynamic>>(context: context, builder: (ctx) =>
      StatefulBuilder(builder: (ctx, update) => AlertDialog(
        title: Text(existing == null ? 'Novo grupo' : 'Editar grupo'),
        content: SizedBox(width: 420, child: SingleChildScrollView(child: Column(mainAxisSize: MainAxisSize.min, children: [
          TextFormField(initialValue: groupName, onChanged: (v) => groupName = v, autofocus: true, decoration: InputDecoration(labelText: 'Nome do grupo', errorText: error)),
          const SizedBox(height: 12),
          SizedBox(height: 95, width: 180, child: CategoryCover(category: draft)),
          Wrap(spacing: 6, children: [
            TextButton.icon(onPressed: () async {
              try {
                final image = await pickOptimizedImage(category: true);
                if (image != null && ctx.mounted) update(() => draft['capaBase64'] = image);
              } catch (e) {
                if (ctx.mounted) update(() => error = 'Não foi possível carregar a imagem.');
              }
            }, icon: const Icon(Icons.image_outlined), label: const Text('Escolher capa')),
            if (draft['capaBase64'] != null)
              TextButton(onPressed: () => update(() {draft.remove('capaBase64');}), child: const Text('Remover capa')),
          ]),
          const Text('Ícone'),
          DropdownButton<String>(
            isExpanded: true, value: categoryIconChoices.containsKey(draft['icone']) ? draft['icone'] as String : 'folder',
            items: [for (final e in categoryIconChoices.entries) DropdownMenuItem(value: e.key,
              child: Row(children: [Icon(e.value, color: red), const SizedBox(width: 8), Expanded(child: Text(e.key.replaceAll('_', ' '), overflow: TextOverflow.ellipsis))]))],
            onChanged: (v) => update(() => draft['icone'] = v ?? 'folder'),
          ),
          Wrap(children: [for (final c in ['C81024', 'C7CBD2', '3B82F6', '22C55E', 'EAB308', 'F97316', 'A855F7', 'EC4899'])
            IconButton(tooltip: 'Cor #$c', onPressed: () => update(() => draft['corIcone'] = c),
              icon: Icon((draft['corIcone'] ?? 'C81024') == c ? Icons.check_circle : Icons.circle, color: chosenCategoryColor({'corIcone': c})))])
        ]))),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancelar')),
          FilledButton(onPressed: () {
            final name = groupName.trim();
            if (name.isEmpty || name.toLowerCase() == 'sem grupo' || name.toLowerCase() == 'todos' || groups.any((g) => g['id'] != draft['id'] && groupParent(g) == groupParent(draft) && '${g['nome']}'.trim().toLowerCase() == name.toLowerCase())) {
              update(() => error = 'Informe um nome único, diferente de Todos ou Sem grupo.'); return;
            }
            Navigator.pop(ctx, {...draft, 'nome': name});
          }, child: const Text('Salvar')),
        ],
      )));
    if (result == null || !mounted) return;
    setState(() {
      if (existing == null) { groups.add(result); }
      else { groups[groups.indexOf(existing)] = result; }
    });
  }
  Future<void> deleteGroup(Map<String, dynamic> group) async {
    final id = group['id'] as String;
    final parent = groupParent(group);
    final isSubgroup = parent != null;
    final removedIds = <String>{
      id,
      for (final g in groupChildren(groups, id)) g['id'] as String,
    };
    final category = widget.category['id'] as String;
    final count = records.where((r) =>
        r['categoria'] == category && removedIds.contains(recordGroup(r))).length;
    final kind = isSubgroup ? 'subgrupo' : 'grupo';
    final confirm = await showDialog<bool>(context: context, builder: (ctx) => AlertDialog(
      title: Text('Excluir $kind?'),
      content: Text(
        'Deseja excluir "${group['nome']}"?'
        '${removedIds.length > 1 ? ' Seus ${removedIds.length - 1} subgrupo(s) também serão excluídos.' : ''}'
        '\n\nRegistros vinculados: $count.',
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Não')),
        FilledButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Sim')),
      ],
    ));
    if (confirm != true || !mounted) return;

    var keepRecords = true;
    if (count > 0) {
      final destination = isSubgroup
          ? 'no grupo principal'
          : 'na categoria, sem grupo';
      final choice = await showDialog<bool>(context: context, builder: (ctx) => AlertDialog(
        title: const Text('Manter os registros?'),
        content: Text(
          'Sim: manter os $count registro(s) $destination.\n\n'
          'Não: excluir definitivamente os $count registro(s) junto com o $kind. '
          'A exclusão será aplicada ao salvar os grupos.',
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancelar')),
          TextButton(onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Não, excluir registros', style: TextStyle(color: red))),
          FilledButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Sim, manter')),
        ],
      ));
      if (choice == null || !mounted) return;
      keepRecords = choice;
    }

    setState(() {
      records = recordsAfterGroupDeletion(records, category, removedIds, parent,
          keepRecords: keepRecords);
      groups.removeWhere((g) => removedIds.contains(g['id']));
    });
  }
  @override
  Widget build(BuildContext context) => AlertDialog(
    title: Text('Grupos: ${widget.category['nome']}'),
    content: SizedBox(width: 550, height: 350, child: Column(children: [
      Text(managingParent == null ? 'Grupos são opcionais. Toque em um grupo para gerenciar seus subgrupos. Arraste para reordenar.' : 'Subgrupos são opcionais. Arraste para reordenar.'),
      if (managingParent != null) TextButton.icon(
        onPressed: () => setState(() => managingParent = null),
        icon: const Icon(Icons.arrow_back),
        label: Text('Subgrupos: ${groupLabel(categoryWithGroups(widget.category, groups), managingParent)}'),
      ),
      const SizedBox(height: 8),
      Expanded(child: siblings.isEmpty ? const Center(child: Text('Nenhum grupo neste nível.')) :
        ReorderableListView.builder(
          itemCount: siblings.length, buildDefaultDragHandles: false,
          onReorder: (oldIndex, newIndex) => setState(() => reorder(oldIndex, newIndex)),
          itemBuilder: (_, i) {
            final g = siblings[i];
            final count = records.where((r) => r['categoria'] == widget.category['id'] && groupContains(groups, g['id'] as String, recordGroup(r))).length;
            return ListTile(key: ValueKey(g['id']), contentPadding: EdgeInsets.zero,
              leading: SizedBox(width: 36, height: 36, child: CategoryCover(category: g)),
              title: Text('${g['nome']}', overflow: TextOverflow.ellipsis), subtitle: Text('$count registros'),
              onTap: managingParent == null ? () => setState(() => managingParent = g['id'] as String) : null,
              trailing: Row(mainAxisSize: MainAxisSize.min, children: [
                PopupMenuButton<String>(onSelected: (action) {
                  if (action == 'edit') { editGroup(g); }
                  if (action == 'delete') { deleteGroup(g); }
                  if (action == 'up' && i > 0) setState(() => reorder(i, i - 1));
                  if (action == 'down' && i < siblings.length - 1) setState(() => reorder(i, i + 2));
                  if (action == 'children') setState(() => managingParent = g['id'] as String);
                }, itemBuilder: (_) => [
                  if (managingParent == null) const PopupMenuItem(value: 'children', child: Text('Gerenciar subgrupos')),
                  const PopupMenuItem(value: 'edit', child: Text('Editar grupo')),
                  if (i > 0) const PopupMenuItem(value: 'up', child: Text('Mover para cima')),
                  if (i < siblings.length - 1) const PopupMenuItem(value: 'down', child: Text('Mover para baixo')),
                  const PopupMenuItem(value: 'delete', child: Text('Excluir grupo')),
                ]),
                ReorderableDragStartListener(index: i, child: const Padding(padding: EdgeInsets.all(8), child: Icon(Icons.drag_handle))),
              ]));
          },
        )),
      OutlinedButton.icon(onPressed: () => editGroup(), icon: const Icon(Icons.add), label: Text(managingParent == null ? 'Novo grupo' : 'Novo subgrupo')),
    ])),
    actions: [
      TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancelar')),
      FilledButton(onPressed: () => Navigator.pop(context, GroupManagerResult(groups, records)), child: const Text('Salvar grupos')),
    ],
  );
}

class CategoryCover extends StatelessWidget {
  final Map<String, dynamic> category;
  const CategoryCover({super.key, required this.category});
  @override
  Widget build(BuildContext context) {
    final fallback = Icon(chosenCategoryIcon(category), color: chosenCategoryColor(category), size: 34);
    final value = '${category['capaBase64'] ?? ''}';
    if (value.isEmpty) return Center(child: fallback);
    try {
      return ClipRRect(borderRadius: BorderRadius.circular(6), child: Image.memory(
        base64Decode(value), width: double.infinity, height: double.infinity,
        fit: BoxFit.cover, errorBuilder: (_, __, ___) => Center(child: fallback)));
    } catch (_) { return Center(child: fallback); }
  }
}

class CoverImage extends StatelessWidget {
  final String base64Value;
  final double size;
  const CoverImage({super.key, required this.base64Value, required this.size});
  @override Widget build(BuildContext context) {
    if (base64Value.isEmpty) return SizedBox(width: size * .75, height: size, child: const Icon(Icons.image_outlined, color: silver));
    try {
      return ClipRRect(borderRadius: BorderRadius.circular(6), child: Image.memory(base64Decode(base64Value), width: size * .75, height: size, fit: BoxFit.cover, errorBuilder: (_, __, ___) => const Icon(Icons.broken_image_outlined)));
    } catch (_) { return SizedBox(width: size * .75, height: size, child: const Icon(Icons.broken_image_outlined)); }
  }
}

class CategoryManager extends StatefulWidget {
  final List<Map<String, dynamic>> definitions;
  final List<Map<String, dynamic>> items;
  final Future<void> Function(List<Map<String, dynamic>>, List<Map<String, dynamic>>) onSave;
  final Future<void> Function() onManualOrder;
  const CategoryManager({super.key, required this.definitions, required this.items, required this.onSave, required this.onManualOrder});
  @override State<CategoryManager> createState() => _CategoryManagerState();
}

class _CategoryManagerState extends State<CategoryManager> {
  late List<Map<String, dynamic>> defs;
  late List<Map<String, dynamic>> records;
  @override void initState() {
    super.initState();
    defs = widget.definitions.map((e) => jsonDecode(jsonEncode(e)) as Map<String, dynamic>).toList();
    records = widget.items.map((e) => Map<String, dynamic>.from(jsonDecode(jsonEncode(e)) as Map)).toList();
  }
  Future<void> commit() async {
    await widget.onSave(defs, records);
    if (mounted) setState(() {});
  }
  Future<List<String>?> chooseOrder(String title, Map<String, String> labels) async {
    final order = labels.keys.toList();
    return Navigator.push<List<String>>(context, MaterialPageRoute(builder: (ctx) => StatefulBuilder(builder: (ctx, update) => Scaffold(
      appBar: AppBar(title: Text(title)),
      body: Column(children: [
        const Padding(padding: EdgeInsets.all(16), child: Text('Arraste os campos ou use as setas para alterar a ordem.')),
        Expanded(child: ReorderableListView.builder(
          buildDefaultDragHandles: false,
          itemCount: order.length,
          onReorder: (from, to) => update(() { if (to > from) { to--; } order.insert(to, order.removeAt(from)); }),
          itemBuilder: (ctx, i) => ListTile(key: ValueKey(order[i]), title: Text(labels[order[i]]!),
            leading: ReorderableDragStartListener(index: i, child: const Icon(Icons.drag_handle)),
            trailing: Row(mainAxisSize: MainAxisSize.min, children: [
              IconButton(tooltip: 'Mover para cima', onPressed: i == 0 ? null : () => update(() { order.insert(i - 1, order.removeAt(i)); }), icon: const Icon(Icons.arrow_upward)),
              IconButton(tooltip: 'Mover para baixo', onPressed: i == order.length - 1 ? null : () => update(() { order.insert(i + 1, order.removeAt(i)); }), icon: const Icon(Icons.arrow_downward)),
            ])),
        )),
        SafeArea(top: false, child: Padding(padding: const EdgeInsets.all(12), child: FilledButton.icon(onPressed: () => Navigator.pop(ctx, order), icon: const Icon(Icons.save_outlined), label: const Text('Salvar ordem')))),
      ]),
    ))));
  }
  Future<void> reorderCategories() async {
    final order = await chooseOrder('Reordenar categorias', {for (final c in defs) '${c['id']}': '${c['nome']}'});
    if (order == null || !mounted) return;
    final byId = {for (final c in defs) '${c['id']}': c};
    defs = [for (final id in order) byId[id]!];
    await commit();
    if (mounted) await widget.onManualOrder();
  }
  Future<void> reorderFields(Map<String, dynamic> category) async {
    final order = await chooseOrder('Reordenar campos', orderedFieldLabels(category));
    if (order == null || !mounted) return;
    category['ordemCampos'] = order;
    await commit();
  }
  Future<void> chooseCategoryIcon(Map<String, dynamic> category) async {
    String? chosen = category['icone'] as String?;
    String color = '${category['corIcone'] ?? 'C81024'}';
    const colors = ['C81024', 'C7CBD2', '3B82F6', '22C55E', 'EAB308', 'F97316', 'A855F7', 'EC4899', 'FFFFFF'];
    final ok = await showDialog<bool>(context: context, builder: (ctx) => StatefulBuilder(builder: (ctx, update) => AlertDialog(
      title: const Text('Ícone da categoria'),
      content: SizedBox(width: 420, child: Column(mainAxisSize: MainAxisSize.min, children: [
        Icon(categoryIconChoices[chosen] ?? categoryIcon(categoryBase(category)), size: 48, color: chosenCategoryColor({'corIcone': color})),
        const SizedBox(height: 8),
        Flexible(child: GridView.count(shrinkWrap: true, crossAxisCount: 5, children: [
          for (final entry in categoryIconChoices.entries) IconButton(tooltip: entry.key.replaceAll('_', ' '), onPressed: () => update(() => chosen = entry.key), icon: Icon(entry.value, color: chosen == entry.key ? chosenCategoryColor({'corIcone': color}) : silver)),
        ])),
        const Text('Cor do ícone'),
        Wrap(children: [for (final c in colors) IconButton(onPressed: () => update(() => color = c), icon: Icon(color == c ? Icons.check_circle : Icons.circle, color: chosenCategoryColor({'corIcone': c})))]),
        TextButton(onPressed: () => update(() { chosen = null; color = 'C81024'; }), child: const Text('Restaurar ícone padrão')),
        if ('${category['capaBase64'] ?? ''}'.isNotEmpty) const Text('A capa tem prioridade sobre o ícone.'),
      ])),
      actions: [TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancelar')), FilledButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Salvar'))],
    )));
    if (ok != true || !mounted) return;
    if (chosen == null) { category.remove('icone'); } else { category['icone'] = chosen; }
    category['corIcone'] = color;
    await commit();
  }
  Future<void> changeCategoryCover(Map<String, dynamic> category) async {
    try {
      final value = await pickOptimizedImage(category: true);
      if (value == null || !mounted || !defs.contains(category)) return;
      category['capaBase64'] = value;
      await commit();
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Não foi possível selecionar a capa: $e')));
    }
  }
  Future<void> removeCategoryCover(Map<String, dynamic> category) async {
    category.remove('capaBase64');
    await commit();
  }
  Future<void> addCategory() async {
    final name = TextEditingController();
    final result = await showDialog<String>(context: context, builder: (ctx) => AlertDialog(
      title: const Text('Nova categoria'), content: TextField(controller: name, autofocus: true, decoration: const InputDecoration(labelText: 'Nome da categoria')),
      actions: [TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancelar')),
        FilledButton(onPressed: () => Navigator.pop(ctx, name.text.trim()), child: const Text('Criar'))]));
    name.dispose();
    if (result == null || result.isEmpty) return;
    if (defs.any((e) => e['nome'].toString().toLowerCase() == result.toLowerCase())) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Já existe uma categoria com esse nome.')));
      return;
    }
    defs.add({'id': 'custom_${newId()}', 'nome': result, 'padrao': false, 'oculta': false, 'campos': <dynamic>[]});
    await commit();
  }
  Future<void> editCategory(Map<String, dynamic> category) async {
    final name = TextEditingController(text: category['nome'].toString());
    final newName = await showDialog<String>(context: context, builder: (ctx) => AlertDialog(
      title: const Text('Renomear categoria'), content: TextField(controller: name, decoration: const InputDecoration(labelText: 'Nome')),
      actions: [TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancelar')),
        FilledButton(onPressed: () => Navigator.pop(ctx, name.text.trim()), child: const Text('Salvar'))]));
    name.dispose();
    if (newName == null || newName.isEmpty) return;
    if (defs.any((c) => c['id'] != category['id'] && c['nome'].toString().toLowerCase() == newName.toLowerCase())) return;
    category['nome'] = newName;
    await commit();
  }
  Future<void> removeCategory(Map<String, dynamic> category) async {
    final count = records.where((e) => e['categoria'] == category['id']).length;
    final result = await showDialog<String>(context: context, builder: (ctx) => AlertDialog(
      title: Text('Excluir ${category['nome']}?'),
      content: Text('Esta categoria contém $count registro(s). A exclusão definitiva apagará todos eles. Exporte um backup JSON antes se quiser preservá-los.'),
      actions: [TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancelar')),
        TextButton(onPressed: () => Navigator.pop(ctx, 'hide'), child: const Text('Apenas ocultar')),
        FilledButton(onPressed: () => Navigator.pop(ctx, 'delete'), child: const Text('Excluir categoria e registros'))]));
    if (result == 'hide') {category['oculta'] = true; await commit();}
    if (result == 'delete') {
      defs.removeWhere((e) => e['id'] == category['id']);
      records.removeWhere((e) => e['categoria'] == category['id']);
      await commit();
    }
  }
  Future<void> addField(Map<String, dynamic> category) async {
    final name = TextEditingController();
    final options = TextEditingController();
    String type = 'Texto';
    int rows = 5, cols = 3;
    bool header = false;
    bool multiple = false;
    final result = await showDialog<Map<String, dynamic>>(context: context, builder: (ctx) => StatefulBuilder(builder: (ctx, update) => AlertDialog(
      title: const Text('Novo campo'),
      content: SingleChildScrollView(child: Column(mainAxisSize: MainAxisSize.min, children: [
        TextField(controller: name, decoration: const InputDecoration(labelText: 'Nome do campo (ex.: Local)')),
        const SizedBox(height: 12),
        DropdownButtonFormField<String>(initialValue: type, decoration: const InputDecoration(labelText: 'Tipo'),
          items: ['Texto', 'Número', 'Data', 'Seleção', 'Sim/Não', 'Imagem', 'Dinheiro', 'Avaliação', 'Tabela', 'Link', 'Texto longo', 'Horário', 'Cor'].map((e) => DropdownMenuItem(value: e, child: Text(e))).toList(),
          onChanged: (v) => update(() => type = v ?? 'Texto')),
        if (type == 'Tabela') ...[
          const SizedBox(height: 12),
          DropdownButtonFormField<int>(initialValue: rows, decoration: const InputDecoration(labelText: 'Linhas iniciais'), items: List.generate(100, (i) => DropdownMenuItem(value: i + 1, child: Text('${i + 1}'))), onChanged: (v) => update(() => rows = v ?? 5)),
          const SizedBox(height: 12),
          DropdownButtonFormField<int>(initialValue: cols, decoration: const InputDecoration(labelText: 'Colunas iniciais'), items: List.generate(20, (i) => DropdownMenuItem(value: i + 1, child: Text('${i + 1}'))), onChanged: (v) => update(() => cols = v ?? 3)),
          SwitchListTile(contentPadding: EdgeInsets.zero, title: const Text('Primeira linha como cabeçalho'), value: header, onChanged: (v) => update(() => header = v)),
        ],
        if (type == 'Seleção') SwitchListTile(title: const Text('Permitir várias escolhas'), value: multiple, onChanged: (v) => update(() => multiple = v)),
        if (['Seleção', 'Seleção múltipla'].contains(type)) ...[const SizedBox(height: 12), TextField(controller: options, maxLines: 4, decoration: const InputDecoration(labelText: 'Opções (uma por linha)'))],
      ])),
      actions: [TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancelar')),
        FilledButton(onPressed: () {
          final label = name.text.trim();
          final opts = options.text.split('\n').map((e) => e.trim()).where((e) => e.isNotEmpty).toSet().toList();
          if (label.isEmpty || (['Seleção', 'Seleção múltipla'].contains(type) && opts.isEmpty)) return;
          Navigator.pop(ctx, {'id': 'field_${newId()}', 'nome': label, 'tipo': type == 'Seleção' && multiple ? 'Seleção múltipla' : type, 'opcoes': opts, if (type == 'Tabela') ...{'linhas': rows, 'colunas': cols, 'cabecalho': header}});
        }, child: const Text('Adicionar'))],
    )));
    name.dispose(); options.dispose();
    if (result == null) return;
    final fields = category['campos'] as List;
    if (fields.any((f) => (f as Map)['nome'].toString().toLowerCase() == result['nome'].toString().toLowerCase())) return;
    fields.add(result);
    await commit();
  }
  Future<void> editField(Map<String, dynamic> category, Map<String, dynamic> field) async {
    final name = TextEditingController(text: field['nome'].toString());
    final options = TextEditingController(text: (field['opcoes'] as List? ?? []).join('\n'));
    final result = await showDialog<Map<String, dynamic>>(context: context, builder: (ctx) => AlertDialog(
      title: const Text('Editar campo'),
      content: Column(mainAxisSize: MainAxisSize.min, children: [
        TextField(controller: name, decoration: const InputDecoration(labelText: 'Nome')),
        if (['Seleção', 'Seleção múltipla'].contains(field['tipo'])) TextField(controller: options, maxLines: 4, decoration: const InputDecoration(labelText: 'Opções (uma por linha)')),
        const SizedBox(height: 8), Text('Tipo: ${field['tipo']} (fixo)', style: const TextStyle(color: silver)),
      ]),
      actions: [TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancelar')),
        FilledButton(onPressed: () => Navigator.pop(ctx, {'nome': name.text.trim(), 'opcoes': options.text.split('\n').map((e) => e.trim()).where((e) => e.isNotEmpty).toSet().toList()}), child: const Text('Salvar'))]));
    name.dispose(); options.dispose();
    if (result == null || result['nome'].toString().isEmpty) return;
    field['nome'] = result['nome'];
    if (['Seleção', 'Seleção múltipla'].contains(field['tipo'])) field['opcoes'] = result['opcoes'];
    await commit();
  }
  Future<void> toggleStandardField(Map<String, dynamic> category, String key) async {
    final hidden = List<String>.from(category['camposOcultos'] as List? ?? []);
    if (hidden.contains(key)) { hidden.remove(key); }
    else { hidden.add(key); }
    category['camposOcultos'] = hidden;
    await commit();
  }
  Future<void> deleteField(Map<String, dynamic> category, Map<String, dynamic> field) async {
    final ok = await showDialog<bool>(context: context, builder: (ctx) => AlertDialog(
      title: Text('Excluir campo ${field['nome']}?'),
      content: const Text('Os valores preenchidos neste campo serão apagados dos registros desta categoria. Faça backup antes, se necessário.'),
      actions: [TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancelar')),
        FilledButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Excluir campo'))]));
    if (ok != true) return;
    (category['campos'] as List).removeWhere((e) => (e as Map)['id'] == field['id']);
    if (category['ordemCampos'] is List) { (category['ordemCampos'] as List).remove('custom:${field['id']}'); }
    final config = category['estatisticas'];
    if (config is Map && config['campos'] is Map) (config['campos'] as Map).remove('custom:${field['id']}');
    for (final item in records.where((e) => e['categoria'] == category['id'])) {
      if (item['personalizados'] is Map) (item['personalizados'] as Map).remove(field['id']);
    }
    await commit();
  }
  Widget customFieldTile(Map<String, dynamic> category, Map<String, dynamic> field) => ListTile(
    title: Text('${field['nome']}'), subtitle: Text('${field['tipo']}'),
    trailing: Row(mainAxisSize: MainAxisSize.min, children: [
      IconButton(tooltip: 'Editar campo', icon: const Icon(Icons.edit_outlined), onPressed: () => editField(category, field)),
      IconButton(tooltip: 'Excluir campo', icon: const Icon(Icons.delete_outline), onPressed: () => deleteField(category, field)),
    ]),
  );
  @override Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Gerenciar categorias')),
    floatingActionButton: FloatingActionButton.extended(backgroundColor: red, foregroundColor: Colors.white,
      onPressed: addCategory, icon: const Icon(Icons.add), label: const Text('Nova categoria')),
    body: ListView(padding: const EdgeInsets.fromLTRB(16, 12, 16, 110), children: [
      const Text('Personalize as categorias e os campos. Os campos padrão podem ser removidos do formulário e restaurados sem perder os dados.', style: TextStyle(color: silver)),
      OutlinedButton.icon(onPressed: defs.length < 2 ? null : reorderCategories, icon: const Icon(Icons.swap_vert), label: const Text('Reordenar categorias')),
      const SizedBox(height: 14),
      for (final category in defs) Card(key: ValueKey(category['id']), child: ExpansionTile(
        leading: SizedBox(width: 48, height: 40, child: CategoryCover(category: category)),
        title: Text(category['nome'].toString()),
        subtitle: Text('${category['padrao'] == true ? 'Padrão' : 'Personalizada'} · ${records.where((e) => e['categoria'] == category['id']).length} registros${category['oculta'] == true ? ' · Oculta' : ''}'),
        children: [
          Wrap(spacing: 4, children: [
            TextButton.icon(onPressed: () => editCategory(category), icon: const Icon(Icons.edit_outlined), label: const Text('Renomear')),
            TextButton.icon(onPressed: () {category['oculta'] = category['oculta'] != true; commit();},
              icon: Icon(category['oculta'] == true ? Icons.visibility_outlined : Icons.visibility_off_outlined),
              label: Text(category['oculta'] == true ? 'Mostrar' : 'Ocultar')),
            TextButton.icon(onPressed: () => removeCategory(category), icon: const Icon(Icons.delete_outline, color: red), label: const Text('Excluir', style: TextStyle(color: red))),
          ]),
          Padding(padding: const EdgeInsets.all(12), child: Column(children: [
            if ('${category['capaBase64'] ?? ''}'.isNotEmpty)
              SizedBox(width: 240, height: 135, child: CategoryCover(category: category)),
            Wrap(alignment: WrapAlignment.center, children: [
              TextButton.icon(onPressed: () => chooseCategoryIcon(category), icon: const Icon(Icons.category_outlined), label: const Text('Escolher ícone')),
              TextButton.icon(onPressed: () => changeCategoryCover(category), icon: const Icon(Icons.image_outlined),
                label: Text('${category['capaBase64'] ?? ''}'.isEmpty ? 'Escolher capa' : 'Alterar capa')),
              if ('${category['capaBase64'] ?? ''}'.isNotEmpty)
                TextButton.icon(onPressed: () => removeCategoryCover(category), icon: const Icon(Icons.delete_outline), label: const Text('Remover capa')),
            ]),
          ])),
          TextButton.icon(onPressed: () async {
            final result = await showGroupManager(context, category, records);
            if (result == null || !mounted) return;
            final groups = result.groups;
            if (groups.isEmpty) { category.remove('grupos'); } else { category['grupos'] = groups; }
            records = result.records;
            await commit();
          }, icon: const Icon(Icons.folder_outlined), label: const Text('Gerenciar grupos')),
          TextButton.icon(onPressed: () => reorderFields(category), icon: const Icon(Icons.swap_vert), label: const Text('Reordenar campos')),
          for (final entry in orderedFieldLabels(category).entries)
            if (entry.key.startsWith('custom:'))
              customFieldTile(category, (category['campos'] as List).firstWhere((f) => 'custom:${f['id']}' == entry.key) as Map<String, dynamic>)
            else if (entry.key == 'nome' || entry.key == 'site')
              ListTile(title: Text(entry.value), subtitle: const Text('Campo principal'))
            else ListTile(
            title: Text(entry.value),
            subtitle: Text(fieldVisible(category, entry.key) ? 'Campo padrão' : 'Campo padrão · Removido do formulário'),
            trailing: IconButton(
              tooltip: fieldVisible(category, entry.key) ? 'Remover campo do formulário' : 'Restaurar campo',
              icon: Icon(fieldVisible(category, entry.key) ? Icons.delete_outline : Icons.restore),
              onPressed: () => toggleStandardField(category, entry.key)),
          ),
          TextButton.icon(onPressed: () => addField(category), icon: const Icon(Icons.add, color: red), label: const Text('Adicionar campo')),
          const SizedBox(height: 8),
        ],
      )),
      if (categories.any((name) => !defs.any((e) => e['id'] == name)))
        OutlinedButton.icon(onPressed: () async {
          defs.addAll(categories.where((name) => !defs.any((e) => e['id'] == name)).map(defaultCategory).toList());
          await commit();
        }, icon: const Icon(Icons.restore), label: const Text('Carregar categorias padrão')),
      for (final builtin in categories.where((name) => !defs.any((e) => e['id'] == name)))
        ListTile(leading: const Icon(Icons.restore, color: red), title: Text('Restaurar $builtin'),
          subtitle: const Text('Recriar categoria padrão vazia'),
          onTap: () {defs.add(defaultCategory(builtin)); commit();}),
      if (defs.isEmpty) const Padding(padding: EdgeInsets.all(24), child: Text('Nenhuma categoria ativa. Crie uma ou restaure uma categoria padrão.', textAlign: TextAlign.center)),
    ]),
  );
}
