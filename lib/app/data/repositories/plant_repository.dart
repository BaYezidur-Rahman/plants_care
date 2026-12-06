import 'package:hive/hive.dart';
import '../models/plant_model.dart';
import '../../utils/hive_boxes.dart';

class PlantRepository {
  late Box<PlantModel> _box;
  bool _initialized = false;

  Future<void> init() async {
    if (_initialized) return;
    _box = Hive.isBoxOpen(HiveBoxes.plants)
        ? Hive.box<PlantModel>(HiveBoxes.plants)
        : await Hive.openBox<PlantModel>(HiveBoxes.plants);
    _initialized = true;
  }

  List<PlantModel> getAllPlants() {
    if (!_initialized) return [];
    return _box.values.toList();
  }

  Future<void> addPlant(PlantModel plant) async {
    await init();
    await _box.put(plant.id, plant);
  }

  Future<void> updatePlant(PlantModel plant) async {
    await init();
    await _box.put(plant.id, plant);
  }

  Future<void> deletePlant(String id) async {
    await init();
    await _box.delete(id);
  }

  PlantModel? getPlantById(String id) {
    if (!_initialized) return null;
    return _box.get(id);
  }
}
