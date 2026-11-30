import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/produto_validade_model.dart';

class ProdutosValidadeRepository {
  ProdutosValidadeRepository({FirebaseFirestore? firestore})
      : _collection = (firestore ?? FirebaseFirestore.instance)
            .collection('produtos_validade');

  final CollectionReference<Map<String, dynamic>> _collection;

  Stream<List<ProdutoValidade>> observar() => _collection
      .orderBy('validade')
      .snapshots()
      .map((snapshot) => snapshot.docs
          .map((doc) => ProdutoValidade.fromFirestore(doc.id, doc.data()))
          .toList());

  Future<void> salvar(ProdutoValidade produto) async {
    if (produto.id.isEmpty) {
      await _collection.add({
        ...produto.toFirestore(),
        'criadoEm': FieldValue.serverTimestamp(),
      });
      return;
    }
    await _collection.doc(produto.id).set(
          produto.toFirestore(),
          SetOptions(merge: true),
        );
  }

  Future<void> excluir(String id) => _collection.doc(id).delete();
}
