import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_application_1/controllers/orcamento_controller.dart';
import 'package:flutter_application_1/models/orcamento_model.dart';

void main() {
  group('OrcamentoController', () {
    test('cobra 48 por pessoa abaixo de 30 e mantém 45 a partir de 30', () {
      for (final convidados in [20, 29, 30, 31]) {
        final resultado =
            OrcamentoController.calcular(convidados, RegiaoEvento.proximidades);
        final preco = convidados < 30 ? 48 : 45;
        expect(resultado.valorPorPessoa, preco);
        expect(resultado.valorPessoas, convidados * preco);
        expect(resultado.total, convidados * preco + 150 + 20);
      }
    });

    test('garçom de bebida é opcional e não altera o orçamento padrão', () {
      final resultado =
          OrcamentoController.calcular(50, RegiaoEvento.proximidades);
      expect(resultado.quantidadeGarconsBebida, 0);
      expect(resultado.valorGarconsBebida, 0);
      expect(resultado.total, 2420);
    });

    test('bebida segue a mesma quantidade e preço dos garçons de pizza', () {
      for (final convidados in [20, 30, 50, 51, 100, 101]) {
        final semBebida =
            OrcamentoController.calcular(convidados, RegiaoEvento.proximidades);
        final comBebida = OrcamentoController.calcular(
            convidados, RegiaoEvento.proximidades,
            incluirGarcomBebida: true);
        expect(comBebida.quantidadeGarconsBebida, semBebida.quantidadeGarcons);
        expect(comBebida.valorGarconsBebida, semBebida.valorGarcons);
        expect(comBebida.total, semBebida.total + semBebida.valorGarcons);
      }
    });

    test('calcula 50 pessoas no Barreiro com um garçom', () {
      final resultado =
          OrcamentoController.calcular(50, RegiaoEvento.proximidades);
      expect(resultado.quantidadeGarcons, 1);
      expect(resultado.valorPessoas, 2250);
      expect(resultado.valorGarcons, 150);
      expect(resultado.total, 2420);
    });

    test('calcula um garçom adicional acima de 50 pessoas', () {
      final resultado = OrcamentoController.calcular(51, RegiaoEvento.contagem);
      expect(resultado.quantidadeGarcons, 2);
      expect(resultado.total, 2675);
    });

    test('usa deslocamento de 100 reais para Betim', () {
      final resultado = OrcamentoController.calcular(100, RegiaoEvento.betim);
      expect(resultado.quantidadeGarcons, 2);
      expect(resultado.regiao.deslocamento, 100);
      expect(resultado.total, 4900);
    });

    test('usa 3 horas para eventos entre 20 e 30 pessoas', () {
      expect(
          OrcamentoController.calcular(20, RegiaoEvento.proximidades)
              .duracaoHoras,
          3);
      expect(
          OrcamentoController.calcular(30, RegiaoEvento.proximidades)
              .duracaoHoras,
          3);
    });

    test('usa 4 horas acima de 30 pessoas', () {
      expect(
          OrcamentoController.calcular(31, RegiaoEvento.proximidades)
              .duracaoHoras,
          4);
    });

    test('rejeita evento com menos de 20 convidados', () {
      expect(() => OrcamentoController.calcular(19, RegiaoEvento.igarape),
          throwsArgumentError);
    });
  });
}
