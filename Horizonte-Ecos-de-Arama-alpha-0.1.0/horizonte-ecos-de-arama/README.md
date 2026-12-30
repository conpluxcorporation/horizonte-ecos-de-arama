# HORIZONTE: Ecos de Aramã

Jogo original de mundo aberto, ação, aventura e exploração. Esta entrega é uma **alpha técnica jogável**, não um produto AAA concluído.

## Abrir no Godot

1. Instale Godot **4.8 Stable** (standard, não .NET).
2. Extraia o projeto.
3. Abra `project.godot` no Godot Project Manager.
4. Pressione F6/F5 ou execute `scenes/menu.tscn`.

## Controles

| Ação | Controle |
|---|---|
| Mover | WASD |
| Câmera | Mouse |
| Correr | Shift |
| Pular | Espaço |
| Mover devagar | C |
| Interagir | E |
| Inventário | I |
| Diário | J |
| Mapa regional | M |
| Pausar | Esc |

## Loop jogável atual

1. Escolha **Novo jogo**.
2. Encontre Mara próximo à praça e pressione E.
3. Vá ao mirante indicado pelo objetivo e interaja com o caderno.
4. Volte até Mara para entregar o item e receber créditos.
5. O vendedor próximo à praça troca 15 créditos por uma garrafa de água.
6. Use I, J e M para consultar inventário, missão e mapa.
7. Pressione Esc para salvar ou voltar ao menu. O autosave ocorre periodicamente.

## Compilar no GitHub

O repositório já inclui `.github/workflows/build-windows.yml`.

1. Crie um repositório vazio no GitHub.
2. Envie todos os arquivos desta pasta para a branch `main`.
3. Abra **Actions** e permita a execução de workflows, se solicitado.
4. Cada push/PR gera um artefato ZIP para Windows x86_64.
5. Para publicar uma Release, crie e envie uma tag, por exemplo:

```bash
git tag v0.1.0-alpha
git push origin v0.1.0-alpha
```

O workflow usa Godot 4.8 headless e os templates da mesma versão. O export é executado por `firebelley/godot-export`; a documentação oficial da Godot explica o requisito de editor headless e templates instalados.

## Meta de tamanho

A meta do pacote inicial é até **1 GB**. O valor final precisa ser medido após a exportação. O repositório contém poucos assets binários porque o cenário atual é procedural; isso mantém o ZIP-fonte leve, mas não representa a qualidade visual final.

## Escopo honesto da alpha

Implementados: movimentação, câmera, interações, NPC com rotina simples, missão de coleta/entrega, inventário, compra, ciclo de tempo, alternância climática simples, HUD e save/load versionado.

Ainda não implementados: mundo gigante com streaming, interiores avançados, veículos, combate, campanha completa, diálogo ramificado, áudio final, arte AAA e simulação complexa de multidões. Veja `docs/GDD.md` e `docs/ROADMAP.md`.

## Compatibilidade gráfica

O renderer Compatibility da Godot 4 exige OpenGL 3.3. GPUs antigas limitadas a OpenGL 2.0, como a Intel G41 integrada, não são compatíveis com Godot 4, mesmo no preset gráfico mais baixo. Será necessário hardware/driver mais recente ou uma edição separada baseada em tecnologia mais antiga, com concessões técnicas importantes.
