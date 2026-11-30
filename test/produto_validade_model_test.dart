import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_application_1/models/produto_validade_model.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('classifica produtos vencidos, próximos e em dia', () {
    final hoje = DateTime(2026, 11, 28, 18, 30);
    ProdutoValidade produto(DateTime validade) => ProdutoValidade(
          id: 'produto-1',
          nome: 'Catupiry',
          categoria: CategoriaProduto.laticinios,
          validade: validade,
        );

    expect(
        produto(DateTime(2026, 11, 27)).status(hoje), StatusValidade.vencido);
    expect(produto(DateTime(2026, 12, 5)).status(hoje), StatusValidade.proximo);
    expect(produto(DateTime(2026, 12, 6)).status(hoje), StatusValidade.emDia);
  });

  test('converte produto do Firestore sem perder os dados', () {
    final validade = DateTime(2026, 12, 20);
    final produto = ProdutoValidade.fromFirestore('produto-1', {
      'nome': 'Parmesão',
      'categoria': 'laticinios',
      'validade': Timestamp.fromDate(validade),
    });

    expect(produto.id, 'produto-1');
    expect(produto.nome, 'Parmesão');
    expect(produto.categoria, CategoriaProduto.laticinios);
    expect(produto.validade, validade);
  });
}
