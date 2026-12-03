# FreeRunway — design do jogo

## Visão

Jogo de construir e administrar um aeroporto em 3D. O jogador desenha pistas, taxiways, estacionamentos e (depois) terminais, e vê aviões e passageiros fluindo pelo aeroporto. A inspiração é o Sky Haven Tycoon, com foco em **estabilidade, desempenho e saves confiáveis**, os pontos em que ele falhou.

Público: quem gosta de tycoon/simulação leve. Deve rodar bem em notebooks com gráfico integrado.

## Regras atuais (fase 1)

- Grade de 64 × 64 blocos; cada bloco tem 10 m.
- **Pista:** linha reta com no mínimo 8 blocos. Pista torta ou curta aparece como inválida na barra de cima.
- **Taxiway:** liga pista e estacionamentos. Aviões taxiando não atravessam pista (pista só é início ou fim de um caminho de taxi).
- **Estacionamento:** precisa encostar numa taxiway; cada um recebe um avião por vez (reservado na chegada).
- **Custos:** pista $400/bloco, taxiway $120, estacionamento $1.500. Demolir devolve 50%. Não dá para demolir/alterar blocos que algum avião vai usar.
- **Dinheiro inicial:** $150.000. Um pequeno aeroporto inicial é dado de graça.
- **Relógio:** 1 segundo real = 1 minuto no jogo (em 1x). Velocidades: pausa, 1x, 2x, 4x.

### Ciclo de um avião

1. **Aproximação:** nasce no ar, alinhado com a pista, a ~420 m e 70 m de altura. Só nasce se houver pista livre e um estacionamento livre alcançável por taxiway.
2. **Pouso:** toca na cabeceira e freia até a saída escolhida (de preferência após 45% da pista).
3. **Taxi até o estacionamento.**
4. **Embarque:** espera `boarding_time` segundos. Paga a taxa (`fee`) ao estacionar.
5. **Taxi até a pista**, parando no último bloco de taxiway (ponto de espera).
6. **Espera a pista liberar** (uma pista só tem um avião por vez; partidas esperando têm prioridade sobre novas chegadas).
7. **Alinha** até a cabeceira mais próxima, **decola** acelerando pela pista e **sobe** até sumir. Paga metade da taxa ao decolar.

## Limitações conhecidas

- Aviões podem se sobrepor na taxiway (não há controle de tráfego no chão ainda).
- Aviões em voo/em solo não são salvos — ao carregar, só o aeroporto e o dinheiro voltam.
- Modelos e visual são provisórios (formas geradas por código).
- Interface só em português.
- Nada ainda foi testado no Godot real (fase 1 foi escrita sem rodar).

## Roteiro

| Fase | Conteúdo |
|---|---|
| 1 ✅ (escrita, falta testar) | Grade, câmera, construir pista/taxiway/estacionamento, ciclo de pouso e decolagem, dinheiro, relógio, save/load |
| 2 | Terminal: prédios montados por blocos; passageiros (agentes) fazendo check-in → segurança → portão → embarque; pontes de embarque opcionais |
| 3 | Companhias aéreas fictícias, contratos e agenda de voos (horários, frequência, atrasos e multas) |
| 4 | Tráfego no chão (reserva de trechos de taxiway, sem sobreposição), veículos de solo (combustível, bagagem, escada), funcionários |
| 5 | Eras da aviação (começar com hélice, liberar jatos), pesquisa, aviões maiores precisando de pistas maiores |
| 6 | Polimento: interface, sons, tutorial, traduções (EN/PT), otimização para aeroportos grandes, exportação Linux + Windows, logo |

## Ideias para depois

- Clima e ciclo dia/noite (luzes de pista, ILS).
- Satisfação dos passageiros e lojas/restaurantes no terminal.
- Modo sandbox (dinheiro infinito).
- Suporte a mods (aviões e prédios via arquivos em `data/`).
