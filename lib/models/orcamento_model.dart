enum RegiaoEvento {
  proximidades('Barreiro e proximidades', 20),
  contagem('Contagem', 80),
  betim('Betim', 100),
  igarape('Igarapé', 100);

  const RegiaoEvento(this.label, this.deslocamento);

  final String label;
  final double deslocamento;
}

class OrcamentoResultado {
  const OrcamentoResultado({
    required this.convidados,
    required this.regiao,
    required this.quantidadeGarcons,
    required this.valorPessoas,
    required this.valorGarcons,
    required this.total,
  });

  final int convidados;
  final RegiaoEvento regiao;
  final int quantidadeGarcons;
  final double valorPessoas;
  final double valorGarcons;
  final double total;

  int get duracaoHoras => convidados <= 30 ? 3 : 4;
}
