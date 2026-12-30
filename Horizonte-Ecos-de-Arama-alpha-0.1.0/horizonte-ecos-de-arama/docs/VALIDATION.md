# Relatório de validação — alpha 0.1.0

## Verificações executadas neste pacote

- [x] Estrutura de arquivos e referências de recursos conferidas por inspeção estática.
- [x] Workflow de exportação Windows x86_64 incluído.
- [x] Preset de exportação aponta para `build/HorizonteEcosDeArama.exe`.
- [x] Projeto não inclui assets de terceiros nem bibliotecas binárias externas.
- [x] Fluxo da primeira missão descrito e coberto por smoke test GDScript.

## Verificações ainda pendentes

- [ ] Executar o projeto na Godot 4.8 Stable e confirmar ausência de erros de parser/runtime.
- [ ] Executar `tests/smoke_test.gd` na engine.
- [ ] Rodar o workflow no GitHub Actions e confirmar a exportação Windows.
- [ ] Medir o tamanho real do ZIP exportado e o consumo de memória/FPS em hardware-alvo.

**Importante:** este ambiente de criação não possui o executável Godot instalado e não teve acesso à rede para baixá-lo. Portanto, não declaro o jogo compilado ou testado em runtime. O primeiro build deve servir também como validação de integração; eventuais erros encontrados precisam ser corrigidos antes de considerar a alpha estável.
