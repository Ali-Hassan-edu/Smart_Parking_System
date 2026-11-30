class ScenarioController {
  String? selectedId;

  void select(String id) {
    selectedId = id;
  }

  void clear() {
    selectedId = null;
  }
}
