import '../models/produto_validade_model.dart';
import '../repositories/produtos_validade_repository.dart';

class ProdutosValidadeController {
  ProdutosValidadeController({ProdutosValidadeRepository? repository})
      : _repository = repository ?? ProdutosValidadeRepository();

  final ProdutosValidadeRepository _repository;

  Stream<List<ProdutoValidade>> observar() => _repository.observar();

  Future<void> salvar(ProdutoValidade produto) => _repository.salvar(produto);

  Future<void> excluir(String id) => _repository.excluir(id);
}
