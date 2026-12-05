import 'dart:io';

import 'package:flutter_application_1/controllers/orcamento_controller.dart';
import 'package:flutter_application_1/models/contrato_model.dart';
import 'package:flutter_application_1/models/orcamento_model.dart';
import 'package:flutter_application_1/services/contrato_pdf.dart';
import 'package:flutter_test/flutter_test.dart';

Contrato contratoPara(int convidados,
        {bool bebida = false, DateTime? inicio}) =>
    Contrato(
      orcamento: OrcamentoController.calcular(convidados, RegiaoEvento.betim,
          incluirGarcomBebida: bebida),
      nomeCliente: 'Cliente de Teste',
      documentoCliente: 'RG 1234567',
      enderecoCliente: 'Rua do Cliente, 100, Belo Horizonte/MG',
      enderecoEvento: 'Rua do Evento, 200, Betim/MG',
      inicio: inicio ?? DateTime(2026, 12, 20, 13, 30),
      dataContrato: DateTime(2026, 12, 4),
    );

void main() {
  test('contrato abaixo de 30 usa 48 por pessoa e o total correspondente', () {
    final contrato = contratoPara(29, bebida: true);
    final texto = contrato.clausulas.join('\n');
    expect(texto, contains(r'29 convidados a R$ 48,00 cada (R$ 1.392,00)'));
    expect(texto, contains(r'R$ 1.792,00'));
    expect(texto, contains('durante 3 horas'));
  });

  test('contrato de 30 convidados usa 3 horas em todas as cláusulas', () {
    final contrato = contratoPara(30);
    final texto = contrato.clausulas.join('\n');
    expect(contrato.fim, DateTime(2026, 12, 20, 16, 30));
    expect(contrato.chegada, DateTime(2026, 12, 20, 12, 30));
    expect(texto, contains('durante 3 horas'));
    expect(texto, contains('totalizando 4 horas de preparação e serviço'));
    expect(texto, contains('Não está incluído garçom para servir bebidas'));
    expect(texto, contains(r'R$ 1.600,00'));
    expect(texto, contains(r'30 convidados a R$ 45,00'));
    expect(texto, isNot(contains('Vanessa')));
  });

  test('contrato usa garçons e total do orçamento com bebida', () {
    final contrato = contratoPara(51, bebida: true);
    final texto = contrato.clausulas.join('\n');
    expect(contrato.fim, DateTime(2026, 12, 20, 17, 30));
    expect(texto, contains('durante 4 horas'));
    expect(texto, contains('2 garçom(ns) exclusivo(s) para servir pizzas'));
    expect(texto, contains('2 garçom(ns) exclusivo(s) para servir bebidas'));
    expect(texto, contains(r'R$ 2.995,00'));
    expect(texto, contains(r'2 garçom(ns) de bebida (R$ 300,00)'));
    expect(contrato.clausulas, hasLength(11));
  });

  test('explicita a data ao cruzar meia-noite na chegada ou no término', () {
    final noturno = contratoPara(50, inicio: DateTime(2026, 12, 31, 22));
    expect(noturno.fim, DateTime(2027, 1, 1, 2));
    expect(noturno.clausulas.join(), contains('02:00 do dia 01/01/2027'));
    final madrugada = contratoPara(30, inicio: DateTime(2027, 1, 1, 0, 30));
    expect(madrugada.clausulas.join(), contains('23:30 do dia 31/12/2026'));
  });

  test('gera PDFs A4 com e sem garçons de bebida', () async {
    for (final bebida in [false, true]) {
      final bytes = await criarContratoPdf(contratoPara(51, bebida: bebida));
      expect(String.fromCharCodes(bytes.take(5)), '%PDF-');
      expect(bytes.length, greaterThan(1000));
    }
  });

  test('gera amostra de conferência com campos longos', () async {
    final contrato = Contrato(
      orcamento: OrcamentoController.calcular(101, RegiaoEvento.betim,
          incluirGarcomBebida: true),
      nomeCliente:
          'Cliente de teste com nome completo para conferência do contrato',
      documentoCliente: 'RG 1234567',
      enderecoCliente: 'Rua de teste com endereço completo, número 100, '
          'apartamento 202, Bairro de teste, Belo Horizonte, Minas Gerais, Brasil',
      enderecoEvento: 'Alameda de teste com endereço completo, número 707, '
          'Casa Amarela, Sítio de teste, Betim, Minas Gerais, Brasil',
      inicio: DateTime(2026, 12, 31, 22),
      dataContrato: DateTime(2026, 12, 4),
    );
    final bytes = await criarContratoPdf(contrato);
    // Amostra apenas com dados fictícios para inspeção local do PDF.
    final diretorio = Directory('build/contrato-qa')
      ..createSync(recursive: true);
    await File('${diretorio.path}/contrato.pdf').writeAsBytes(bytes);
    expect(bytes.length, greaterThan(1000));
  });
}
