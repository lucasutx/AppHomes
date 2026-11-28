import 'package:cloud_firestore/cloud_firestore.dart';

enum CategoriaProduto {
  laticinios('Laticínios'),
  carnes('Carnes'),
  vegetais('Vegetais'),
  massas('Massas'),
  molhos('Molhos'),
  bebidas('Bebidas'),
  outros('Outros');

  const CategoriaProduto(this.label);

  final String label;

  static CategoriaProduto fromName(String? name) =>
      CategoriaProduto.values.firstWhere(
        (categoria) => categoria.name == name,
        orElse: () => CategoriaProduto.outros,
      );
}

enum StatusValidade { vencido, proximo, emDia }

class ProdutoValidade {
  const ProdutoValidade({
    required this.id,
    required this.nome,
    required this.categoria,
    required this.validade,
  });

  final String id;
  final String nome;
  final CategoriaProduto categoria;
  final DateTime validade;

  int diasRestantes([DateTime? referencia]) {
    final hoje = _somenteData(referencia ?? DateTime.now());
    return _somenteData(validade).difference(hoje).inDays;
  }

  StatusValidade status([DateTime? referencia]) {
    final dias = diasRestantes(referencia);
    if (dias < 0) return StatusValidade.vencido;
    if (dias <= 7) return StatusValidade.proximo;
    return StatusValidade.emDia;
  }

  Map<String, Object?> toFirestore() => {
        'nome': nome,
        'categoria': categoria.name,
        'validade': Timestamp.fromDate(_somenteData(validade)),
        'atualizadoEm': FieldValue.serverTimestamp(),
      };

  factory ProdutoValidade.fromFirestore(
    String id,
    Map<String, dynamic> data,
  ) {
    final rawDate = data['validade'];
    return ProdutoValidade(
      id: id,
      nome: (data['nome'] as String?) ?? 'Produto sem nome',
      categoria: CategoriaProduto.fromName(data['categoria'] as String?),
      validade: rawDate is Timestamp ? rawDate.toDate() : DateTime.now(),
    );
  }
}

DateTime _somenteData(DateTime data) =>
    DateTime(data.year, data.month, data.day);
