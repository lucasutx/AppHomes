import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/despesa_model.dart';
import '../repositories/despesas_repository.dart';

class DespesasController {
  DespesasController({DespesasRepository? repository})
      : _repository = repository ?? DespesasRepository();

  final DespesasRepository _repository;

  static Future<void> migrarDadosLocais({FirebaseFirestore? firestore}) =>
      DespesasRepository.migrarDadosLocais(firestore: firestore);

  Stream<List<Despesa>> observarMes(DateTime mes) =>
      _repository.observarMes(mes);

  Future<void> salvar(Despesa despesa) => _repository.salvar(despesa);

  Future<void> excluir(String id) => _repository.excluir(id);
}
