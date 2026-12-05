import 'dart:math' as math;

import '../models/orcamento_model.dart';

abstract final class OrcamentoController {
  static const double valorPorPessoa = 45;
  static const double valorPorGarcom = 150;
  static const int pessoasPorGarcom = 50;
  static const int minimoConvidados = 20;

  static OrcamentoResultado calcular(int convidados, RegiaoEvento regiao,
      {bool incluirGarcomBebida = false}) {
    if (convidados < minimoConvidados) {
      throw ArgumentError(
          'O evento deve ter pelo menos $minimoConvidados convidados.');
    }
    final garcons = math.max(1, (convidados / pessoasPorGarcom).ceil());
    final pessoas = convidados * (convidados < 30 ? 48.0 : valorPorPessoa);
    final valorGarcons = garcons * valorPorGarcom;
    final garconsBebida = incluirGarcomBebida ? garcons : 0;
    final valorGarconsBebida = garconsBebida * valorPorGarcom;
    return OrcamentoResultado(
      convidados: convidados,
      regiao: regiao,
      quantidadeGarcons: garcons,
      valorPessoas: pessoas,
      valorGarcons: valorGarcons,
      quantidadeGarconsBebida: garconsBebida,
      valorGarconsBebida: valorGarconsBebida,
      total: pessoas + valorGarcons + valorGarconsBebida + regiao.deslocamento,
    );
  }
}
