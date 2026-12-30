# Arquitetura técnica

## Engine e renderer

Godot 4.8 Stable com GDScript e renderer Compatibility. O projeto é single-player/offline-first. A escolha reduz dependência de recursos gráficos avançados, mas Godot 4 ainda requer uma GPU/driver com OpenGL 3.3 para o renderer Compatibility.

## Organização

- `scripts/autoload/`: estado global, missões e persistência.
- `scripts/player/`: controlador de personagem e câmera.
- `scripts/npc/`: rotina básica e interação de NPC.
- `scripts/world/`: objetos interativos e economia local.
- `scripts/game/`: composição do mundo, iluminação, tempo e clima.
- `scripts/ui/`: menu, HUD e telas auxiliares.
- `scenes/`: cenas reutilizáveis.
- `docs/`: decisões, design e planejamento.
- `.github/workflows/`: integração contínua e exportação.

## Fluxo de estado

`GameState` mantém inventário, créditos, hora, clima e regiões descobertas. `MissionSystem` mantém o progresso das missões. `SaveSystem` serializa esses dados em JSON versionado, escreve primeiro em arquivo temporário e mantém um backup anterior.

## Regras de dependência

- Objetos do mundo chamam métodos de domínio (`GameState`, `MissionSystem`) em vez de editar diretamente a interface.
- A HUD apenas apresenta estado e dispara ações explícitas.
- A cena de mundo compõe entidades; NPCs e objetos interativos permanecem em scripts próprios.
- Conteúdo e assets finais serão adicionados sem colocar toda a lógica em um único script.

## Streaming futuro

O mundo final deve ser dividido em células (por exemplo, 256 m × 256 m), com estados persistentes para entidades importantes. A alpha atual carrega uma única região de blockout; não possui streaming de mundo ainda.
