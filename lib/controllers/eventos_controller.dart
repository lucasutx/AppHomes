import '../models/evento_model.dart';
import '../repositories/eventos_repository.dart';

class EventosController {
  EventosController({EventosRepository? repository})
      : _repository = repository ?? EventosRepository();

  final EventosRepository _repository;

  Stream<List<Evento>> observarAgenda() => _repository.observarAgenda();

  Future<Evento?> buscarConflito(
    DateTime dataHora, {
    String? ignorarId,
  }) =>
      _repository.buscarConflito(dataHora, ignorarId: ignorarId);

  Future<void> salvar(Evento evento) => _repository.salvar(evento);

  Future<void> excluir(String id) => _repository.excluir(id);
}
