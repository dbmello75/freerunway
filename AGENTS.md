# AGENTS.md — instruções para agentes de IA neste projeto

> Arquivo no padrão aberto [AGENTS.md](https://agents.md), lido automaticamente por Claude Code, Codex, Cursor, GitHub Copilot, Gemini CLI, Aider e outros.
> Se você é uma pessoa contribuindo **sem** IA, leia o `CONTRIBUTING.md`; este arquivo também pode ser útil.

## Quem é o dono e como trabalhar com ele

(Vale para sessões com o dono do projeto. Se estiver ajudando outro contribuidor, siga o idioma e o nível dele, mas mantenha todas as regras do projeto abaixo.)

- O dono do projeto (GitHub: dbmello75) **não sabe programar** (conhece um pouco de Python). **O agente de IA escreve o código**; o dono testa e diz o que está certo ou errado.
- **Fale com ele em português**, com linguagem simples, sem jargão desnecessário.
- Ele usa **Zorin OS 18** (baseado em Ubuntu). Godot instalado via Flatpak ou pela loja (comando pode ser `godot`, `godot4` ou `flatpak run org.godotengine.Godot`; verifique antes de usar).
- O agente normalmente **não vê a tela do jogo**. Rode o jogo/testes pelo terminal e leia os erros; para a parte visual, peça para ele olhar e descrever (ou mandar print).
- Antes de mudanças grandes, explique em poucas linhas o plano. Depois, diga o que mudou e **o que ele deve testar**.
- Faça commits pequenos e com mensagens claras (em inglês). Só faça push quando ele pedir ou concordar.

## O que é o projeto

**FreeRunway**: jogo open source de construir e administrar aeroporto em **3D**, inspirado no *Sky Haven Tycoon* (jogo da Real Welders que foi abandonado e cheio de bugs). Feito como hobby, mas com intenção de comunidade.

Regras legais importantes:
- **Nunca copiar** nada do Sky Haven: nome, arte, modelos, sons, textos, interface idêntica ou código. Só a ideia/gênero (mecânicas não têm direito autoral).
- Não usar nomes de jogos existentes ("Airport Master", "Airport Manager", "Airport CEO" etc.).
- Companhias aéreas e códigos de voo devem ser **inventados** (não usar marcas reais).
- Assets de terceiros só com licença compatível (CC0, CC BY, CC BY-SA) e com crédito registrado.

## Licenças e marca

- **Código:** GPL-3.0 (`LICENSE`). Quem contribui mantém o copyright do que escreveu (sem CLA, por decisão do dono).
- **Nome e logo:** "FreeRunway" é marca do dono, fora da GPL (`TRADEMARK.md`). Forks precisam usar outro nome. O dono pode querer vender/licenciar o nome no futuro, então **preserve sempre esse aviso** no README e no TRADEMARK.md.
- Arte/sons de contribuidores: preferir CC BY 4.0 ou CC BY-SA 4.0.

## Decisões técnicas

- **Engine:** Godot **4.3+**, linguagem **GDScript** (não C#), renderer **GL Compatibility** (roda em mais placas, inclusive integradas).
- **Plataformas:** Linux primeiro; **precisa continuar portável para Windows** (exportar do Linux com os export templates). Não usar nada específico de sistema operacional; caminhos sempre `res://` e `user://`.
- **Visual:** 3D com câmera livre (girar, zoom, inclinar), formas simples por enquanto (modelos gerados por código). Arte de verdade vem depois.

## Arquitetura (regras que não devem ser quebradas)

O Sky Haven morreu porque a arquitetura tornava qualquer mudança difícil e gerava bugs. Por isso:

1. **Simulação separada dos gráficos.** `scripts/sim/` é lógica pura (`RefCounted`, sem nós, sem render). `scripts/view/` só desenha o que a simulação diz. A view nunca muda o estado da simulação diretamente — chama métodos da `Simulation`.
2. **Salvar/carregar desde o início.** Todo estado novo da simulação entra em `Simulation.to_dict()` / `load_dict()`. Aumente `SAVE_VERSION` quando o formato mudar e mantenha compatibilidade com saves antigos quando possível.
3. **Conteúdo em dados.** Tipos de avião em `data/aircraft.json`; novos prédios, companhias etc. também em `data/`.
4. **Testes automáticos** em `tests/run_tests.gd` para toda lógica nova. Rodar com:
   `godot --headless --path . -s res://tests/run_tests.gd`
   (na primeira vez, importar o projeto: `godot --headless --path . --import` ou abrir no editor, para registrar os `class_name`).
5. GDScript com tipos estáticos onde der, indentação com **tabs**. Identificadores em inglês; comentários podem ser em português.
6. Textos da interface hoje estão em português direto no código; no futuro migrar para traduções do Godot (`tr()`), com inglês e português.

## Estrutura

```
project.godot          configuração (nome, renderer, cena principal)
main.tscn              cena principal (só um Node3D com scripts/main.gd)
scripts/main.gd        liga simulação, mundo, câmera, aviões e HUD; entrada do jogador
scripts/sim/
  airport_grid.gd      grade do terreno (Vector2i -> tipo), detecção de pistas
  pathfinder.gd        caminhos de taxi (BFS) com regras de pista/estacionamento
  aircraft.gd          dados de um avião e sua máquina de estados
  simulation.gd        dinheiro, relógio, construção, chegadas/partidas, save/load
scripts/view/
  world_view.gd        desenha terreno, pista, taxiway, estacionamento, prévia de construção
  aircraft_view.gd     modelo 3D simples do avião (lê posição do Aircraft)
  camera_rig.gd        câmera livre
  hud.gd               interface (barras, botões, mensagens, ajuda)
data/aircraft.json     tipos de avião
tests/run_tests.gd     testes da simulação
docs/DESIGN.md         design do jogo e roteiro
AGENTS.md              instruções para agentes de IA (este arquivo)
CLAUDE.md              só aponta para o AGENTS.md
```

## Estado atual

Fase 1 (protótipo) escrita, mas **ainda não foi testada no Godot** — o primeiro passo é abrir o projeto, rodar os testes e o jogo, e corrigir o que aparecer. Veja `docs/DESIGN.md` para regras do jogo, limitações conhecidas e próximas fases.
