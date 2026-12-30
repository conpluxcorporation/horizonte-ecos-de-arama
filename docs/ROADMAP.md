# Roadmap

## 0.1.0-alpha — base jogável (esta entrega)
- [x] Menu, personagem, câmera e controles básicos.
- [x] Região procedural de blockout.
- [x] NPC com rotina simples e diálogo contextual.
- [x] Missão inicial com coleta, entrega e recompensa.
- [x] Inventário e compra em vendedor.
- [x] Tempo e clima básicos.
- [x] Salvamento com backup.
- [x] Pipeline Windows x86_64.
- [ ] Validação de execução na Godot 4.8 e correção de eventuais erros de integração.

## 0.2.0 — vertical slice de exploração
- Arte modular de edifícios, vegetação e terreno.
- Interiores de alguns edifícios, portas e itens persistentes.
- Segunda missão com escolha e consequência localizada.
- Melhorias de câmera, animação e acessibilidade.
- Testes automatizados de salvamento e progressão.

## 0.3.0 — vida e simulação
- NavMesh e rotinas de NPC por horários.
- Sistema de eventos locais com regras e cooldowns.
- Trânsito leve e pedestres com LOD de simulação.
- Clima regional, vento e efeitos de superfície.

## 0.4.0 — expansão do mapa
- Células de mundo, streaming assíncrono e persistência por região.
- Vale do Cedro e Serra do Vento.
- Missões e atividades específicas por região.

## 0.5.0 — conteúdo e polimento
- Veículos e transporte, se aprovados nos testes de performance.
- Áudio original, animações e arte final.
- Perfil de qualidade gráfica, telemetria local e ferramentas de depuração.

## Critérios de qualidade antes de marcar qualquer sistema como concluído
- Implementação real no código.
- Teste de caminho feliz e casos de falha.
- Estado persistente quando aplicável.
- Sem botões sem ação.
- Medição de CPU, GPU, memória e tamanho de build no hardware-alvo.
