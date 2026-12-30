# HORIZONTE: Ecos de Aramã — Game Design Document

**Versão do documento:** 0.1.0-alpha  
**Gênero:** mundo aberto, ação, aventura, exploração e RPG leve  
**Perspectiva:** terceira pessoa  
**Plataforma inicial:** Windows x86_64  
**Engine:** Godot 4.8 Stable, renderer Compatibility  
**Modelo:** jogo single-player, offline-first.

## 1. Fantasia central

O jogador chega à região fictícia de Aramã, uma paisagem brasileira contemporânea construída em torno de um rio, uma pequena cidade portuária e comunidades espalhadas pelo interior. A promessa central é explorar no próprio ritmo, conhecer pessoas, descobrir histórias ambientais e ver pequenas mudanças persistirem no mundo.

## 2. Premissa narrativa

Após anos longe, o protagonista retorna a Aramã quando recebe uma mensagem sobre o desaparecimento de uma pessoa ligada a um antigo projeto de infraestrutura. O primeiro contato é com Mara, pesquisadora e moradora local. A investigação começa com pequenos pedidos e cresce para uma trama sobre memória, interesses econômicos e o futuro das comunidades ribeirinhas.

A identidade do protagonista, o elenco principal e os desfechos ainda serão desenvolvidos. A alpha contém apenas o primeiro contato com Mara e a busca pelo caderno de campo.

## 3. Pilares de design

1. **Exploração com propósito:** cada área deve oferecer história, recurso, personagem ou descoberta, não apenas ícones repetidos.
2. **Mundo habitado:** NPCs possuem rotinas locais e reagem à proximidade do jogador.
3. **Liberdade sem pressão:** missões orientam, mas não bloqueiam a exploração básica.
4. **Persistência:** inventário, economia, missão, tempo e descobertas devem sobreviver a reinicializações.
5. **Performance previsível:** densidade controlada, geometria modular, renderer Compatibility e sistemas escaláveis.

## 4. Região inicial — Porto das Águas

O primeiro bloco jogável possui praça central, eixo viário, conjunto de edifícios de referência, margem de rio, pequeno cais, mirante e vegetação periférica. A área é um recorte vertical de produção, não o mapa final de Aramã.

### Regiões planejadas
- Porto das Águas: cidade-base e primeiro hub.
- Vale do Cedro: fazendas, estradas e vilarejos.
- Serra do Vento: trilhas, mirantes e clima mais frio.
- Mata do Norte: floresta, rios menores e áreas remotas.
- Distrito Industrial: galpões, logística e conflitos econômicos.

## 5. Loop principal

Explorar → observar pessoas e locais → encontrar uma oportunidade ou pista → interagir / concluir uma atividade → receber informação, item ou crédito → desbloquear novas possibilidades.

## 6. Personagem e controles

- WASD: mover.
- Mouse: câmera.
- Shift: correr.
- Espaço: pular.
- C: agachar / mover lentamente.
- E: interagir.
- I: inventário.
- J: diário de missão.
- M: mapa regional.
- Esc: pausar.

A alpha oferece movimentação básica de terceira pessoa, salto e câmera orbital. Animações finais, escalada, natação e controle completo por gamepad são planejados.

## 7. Sistemas

### Implementados na alpha
- Menu principal: novo jogo, continuar, configurações básicas e sair.
- Personagem em terceira pessoa com colisão, câmera e movimentação.
- Região inicial construída com geometria procedural de blockout.
- NPC Mara com rotina de patrulha simples e interação.
- Missão inicial com etapas reais de diálogo, coleta, entrega e recompensa.
- Inventário e compra funcional de garrafa de água.
- Ciclo de dia/noite simplificado.
- Alternância entre céu limpo e chuva com partículas e alteração de iluminação/neblina.
- HUD, diário, mapa regional informativo e menu de pausa.
- Salvamento em JSON com versão, arquivo temporário e backup.
- Exportação automatizada para Windows x86_64 pelo GitHub Actions.

### Planejados, ainda não implementados
- Mapa regional grande com streaming real por células.
- Interiores acessíveis e editor de mundo.
- Trânsito, veículos dirigíveis e transporte público.
- Combate, inimigos e dano.
- Economia dinâmica com estoques e propriedades.
- Sistema de diálogo ramificado, escolhas e reputação.
- Árvores de comportamento, navegação por NavMesh e relações sociais.
- Clima completo com vento, temperatura e superfícies molhadas.
- Animações finais, captura de movimento, áudio espacial e dublagem.
- Suporte completo a gamepad, remapeamento e opções de acessibilidade expandidas.
- Testes automatizados de progressão, performance e compatibilidade.

## 8. Direção de arte

A intenção é realismo estilizado de produção independente: materiais legíveis, luz natural, paleta quente em áreas habitadas e verdes/azuis nas áreas naturais. O blockout atual usa formas simples e materiais sólidos para permitir validar escala e mecânicas antes de investir em assets finais.

## 9. Áudio

A alpha ainda não contém banco de áudio final. A direção prevista inclui ambiência fluvial, pássaros, insetos, tráfego distante, passos contextuais, sons de interface e música original discreta. Nenhum áudio licenciado de terceiros será incorporado sem autorização.

## 10. Alvo de distribuição

Orçamento de planejamento: até 1 GB para o pacote final do Windows, incluindo executável e dados. O tamanho será medido em cada release; texturas de alta resolução, áudio sem compressão e assets redundantes serão evitados. A meta não representa benchmark já atingido.
