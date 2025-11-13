import 'package:get/get.dart';
import 'package:uuid/uuid.dart';
import '../models/sheet_model.dart';
import '../services/local_db_service.dart';

class SheetController extends GetxController {
  final _sheets = <SheetModel>[].obs;

  List<SheetModel> get sheets => _sheets;

  final LocalDbService _db = LocalDbService.instance;

  @override
  void onInit() {
    super.onInit();
    loadSheets();
  }

  Future<void> loadSheets() async {
    final loaded = await _db.getAllSheets();
    _sheets.assignAll(loaded);
  }

  Future<SheetModel> createSheet(String name) async {
    final id = const Uuid().v4();
    final sheet = SheetModel(id: id, name: name, columns: [], rows: []);
    await _db.addOrUpdateSheet(sheet);
    _sheets.add(sheet);
    return sheet;
  }

  Future<void> saveSheet(SheetModel sheet) async {
    sheet.updatedAt = DateTime.now();
    await _db.addOrUpdateSheet(sheet);
    final idx = _sheets.indexWhere((s) => s.id == sheet.id);
    if (idx >= 0) _sheets[idx] = sheet;
  }

  Future<void> deleteSheet(String id) async {
    await _db.deleteSheet(id);
    _sheets.removeWhere((s) => s.id == id);
  }
}
