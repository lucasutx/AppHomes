import '../core/app_formatters.dart';
import 'orcamento_model.dart';

class Contrato {
  const Contrato({
    required this.orcamento,
    required this.nomeCliente,
    required this.documentoCliente,
    required this.enderecoCliente,
    required this.enderecoEvento,
    required this.inicio,
    required this.dataContrato,
  });

  final OrcamentoResultado orcamento;
  final String nomeCliente;
  final String documentoCliente;
  final String enderecoCliente;
  final String enderecoEvento;
  final DateTime inicio;
  final DateTime dataContrato;

  static const nomeContratada = 'Cláudia Regina Xavier Bitencourt';
  static const identificacaoContratada =
      'CLAUDIA REGINA XAVIER BITENCOURT (Homes Pizzaria), '
      'CNPJ nº 45.346.761/0001-38, situada na Rua Nove, nº 30, '
      'Barreiro de Cima, CEP 30.626-287, Belo Horizonte/MG.';

  DateTime get fim => inicio.add(Duration(hours: orcamento.duracaoHoras));
  DateTime get chegada => inicio.subtract(const Duration(hours: 1));

  String _horario(DateTime data) => data.year == inicio.year &&
          data.month == inicio.month &&
          data.day == inicio.day
      ? formatTime(data)
      : '${formatTime(data)} do dia ${formatDate(data)}';

  List<String> get clausulas => [
        'Cláusula 1ª. É objeto do presente contrato a prestação pela CONTRATADA '
            'à CONTRATANTE dos serviços de buffet, em evento que se realizará '
            'na data de ${formatDate(inicio)}, às ${formatTime(inicio)} horas, '
            'no local: $enderecoEvento.',
        'Cláusula 2ª. O evento para cuja realização são contratados os serviços '
            'de buffet é um rodízio de pizzas, que serão servidas para um total '
            'de ${orcamento.convidados} convidados.\n'
            'Parágrafo único: O evento realizar-se-á no horário e local '
            'indicados na cláusula 1ª, devendo o serviço de buffet ser prestado '
            'das ${formatTime(inicio)} às ${_horario(fim)} horas, '
            'com duração de ${orcamento.duracaoHoras} horas.',
        'Cláusula 3ª. A CONTRATANTE deverá fornecer à CONTRATADA todas as '
            'informações necessárias à realização adequada do serviço de buffet, '
            'devendo especificar os detalhes do evento, necessários ao perfeito '
            'fornecimento do serviço, e a forma como este deverá ser prestado.',
        'Cláusula 4ª. É dever da CONTRATADA oferecer um serviço de buffet de '
            'acordo com as especificações da CONTRATANTE, devendo o serviço '
            'iniciar-se às ${formatTime(inicio)} e terminar às ${_horario(fim)} horas.\n'
            'Parágrafo único: A CONTRATADA está obrigada a fornecer aos '
            'convidados da CONTRATANTE produtos de alta qualidade, que deverão '
            'ser preparados e servidos dentro de rigorosas normas de higiene e limpeza.',
        'Cláusula 5ª. A CONTRATADA compromete-se a chegar ao local do evento '
            'às ${_horario(chegada)} horas, com antecedência de 1 hora para '
            'organizar o local da prestação do serviço e '
            '${orcamento.duracaoHoras} horas servindo, totalizando '
            '${orcamento.duracaoHoras + 1} horas de preparação e serviço.',
        'Cláusula 6ª. A CONTRATADA se compromete a fornecer aos convidados o '
            'rodízio de pizzas durante ${orcamento.duracaoHoras} horas. '
            'As pizzas serão montadas, assadas e servidas no local.',
        'Cláusula 7ª. A CONTRATADA fornecerá '
            '${orcamento.quantidadeGarcons} garçom(ns) exclusivo(s) para servir '
            'pizzas e 1 pizzaiolo para a prestação do serviço ora contratado. '
            '${orcamento.quantidadeGarconsBebida > 0 ? 'Também fornecerá ${orcamento.quantidadeGarconsBebida} garçom(ns) exclusivo(s) para servir bebidas. O fornecimento de bebidas não está incluído.' : 'Não está incluído garçom para servir bebidas nem o fornecimento de bebidas.'}',
        'Cláusula 8ª. A CONTRATADA será a única e exclusiva responsável por '
            'todos os seus empregados que trabalharem no evento referido na '
            'cláusula 2ª, cabendo a ela o cumprimento das obrigações sociais, '
            'trabalhistas, previdenciárias, tributárias, entre outras, '
            'referentes à prestação dos serviços ora contratados.',
        'Cláusula 9ª. A CONTRATADA obriga-se a manter os seus empregados '
            'devidamente uniformizados durante a prestação dos serviços ora '
            'contratados, garantindo que todos eles possuem os requisitos '
            'de urbanidade, moralidade e educação.',
        'Cláusula 10ª. O serviço contratado no presente instrumento será '
            'remunerado pela quantia de ${formatCurrency(orcamento.total)}, '
            'composta por ${orcamento.convidados} convidados a '
            '${formatCurrency(orcamento.valorPorPessoa)} cada '
            '(${formatCurrency(orcamento.valorPessoas)}), '
            '${orcamento.quantidadeGarcons} garçom(ns) de pizza '
            '(${formatCurrency(orcamento.valorGarcons)}), '
            '${orcamento.quantidadeGarconsBebida > 0 ? '${orcamento.quantidadeGarconsBebida} garçom(ns) de bebida (${formatCurrency(orcamento.valorGarconsBebida)}), ' : ''}'
            'e deslocamento de ${formatCurrency(orcamento.regiao.deslocamento)}. '
            'O pagamento deverá ser feito no final do evento em Pix ou dinheiro.',
        'Cláusula 11ª. Qualquer alteração, modificação, complementação ou '
            'ajuste somente será reconhecido e produzirá efeitos legais se '
            'incorporado ao presente contrato mediante termo aditivo, '
            'devidamente assinado pelas partes contratantes.',
      ];
}
