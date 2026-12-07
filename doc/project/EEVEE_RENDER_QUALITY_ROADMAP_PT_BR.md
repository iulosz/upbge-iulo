# Roteiro de qualidade de renderização — Eevee / UPBGE-Iulo

## Objetivo

Concentrar a renderização final e em tempo real do fork no Eevee, mantendo o fluxo de criação de assets, materiais, shaders, Compositor e runtime UPBGE.

O objetivo não é transformar Eevee em Cycles por substituição direta. Eevee é um renderizador em tempo real com compromissos diferentes. O foco é aumentar a fidelidade visual, a estabilidade temporal e o controle de qualidade sem tornar o uso impraticável na Intel Arc B580.

## Premissas

- Cycles é excluído do perfil de build Iulo por `WITH_CYCLES=OFF`.
- Eevee permanece no módulo `bf_draw` e registra o engine `BLENDER_EEVEE`.
- OpenImageDenoise permanece habilitado para preservar o nó Denoise do Compositor.
- Os backends gráficos OpenGL/Vulkan continuam sendo configurados separadamente do backend oneAPI, que era exclusivo do caminho de computação do Cycles neste perfil.
- Não remover nem simplificar Shader Editor, nodes PBR, Compositor, Geometry Nodes, Workbench ou UPBGE.

## Estratégia de qualidade

### Fase 0 — Baseline e cenas de referência

Construir cenas pequenas e reproduzíveis que cubram:

- Interior com luzes de área, superfícies metálicas, vidro e materiais rugosos.
- Ambiente externo com sol, árvores/folhagem, sombras próximas e distantes.
- Cena com superfícies refletivas e refrativas em diferentes roughness.
- Cena com iluminação indireta, probes e objetos emissivos.
- Cena com volume, neblina e luz volumétrica.
- Cena de personagem com pele, subsurface, cabelo, armature e animação.

Registrar configuração de render, resolução, tempo por frame, uso de VRAM, estabilidade temporal e imagens de referência. Repetir a captura sempre no mesmo backend e versão de driver.

### Fase 1 — Sombras

Arquivos prioritários:
- `source/blender/draw/engines/eevee/eevee_shadow.cc`
- `source/blender/draw/engines/eevee/eevee_shadow.hh`
- `source/blender/draw/engines/eevee/shaders/eevee_shadow*.bsl.hh`

Investigar:
- Bias e acne/peter-panning.
- Estabilidade temporal durante movimento de câmera e objetos.
- Resolução e alocação de páginas do shadow atlas.
- Filtros PCF e suavidade de bordas.
- Qualidade por tipo de luz e cascatas de sol.
- Limites configuráveis de memória e resolução.

Não aumentar contagens por padrão sem medir custo e estabilidade no hardware de referência.

### Fase 2 — Reflexos, refração e ray tracing

Arquivos prioritários:
- `eevee_raytrace.cc`
- `eevee_raytrace.hh`
- shaders `eevee_raytrace*.bsl.hh` e `eevee_fast_gi*.bsl.hh`

Investigar:
- Espessura e precisão de ray tracing.
- Resolução de traçado e artefatos de screen-space.
- Denoising e estabilidade em movimento.
- Tratamento de bordas, objetos fora da tela e roughness elevada.
- Fallback consistente com probes para raios sem hit.

### Fase 3 — Iluminação indireta

Arquivos prioritários:
- `eevee_lightprobe.cc`
- `eevee_pipeline.cc`
- `eevee_world.cc`
- módulos de sphere probes e volume probes.

Investigar:
- Consistência de probes durante atualização.
- Light leaking e vazamento de iluminação.
- Resolução, filtragem e parallax.
- Fast GI versus probes em cenas dinâmicas.
- Resposta de materiais com emissivos e múltiplas fontes.

### Fase 4 — Materiais PBR

Arquivos prioritários:
- `eevee_material.cc`
- `eevee_subsurface.cc`
- shaders `eevee_bxdf*.bsl.hh`, `eevee_closure*.bsl.hh` e variantes de material.

Investigar:
- Conservação de energia e resposta física de lobes.
- Metalness, roughness, coat, sheen e anisotropy.
- Transmissão e refração.
- Subsurface scattering e perfis.
- Normals, bump, displacement compatível e alpha clip/blend.
- Paridade entre viewport e render final.

### Fase 5 — Volumes, câmera e estabilidade

Arquivos prioritários:
- `eevee_volume.cc`
- `eevee_depth_of_field.cc`
- `eevee_motion_blur.cc`
- `eevee_film.cc`

Investigar:
- Ruído e banding em volumetria.
- Shadowing em volumes.
- Motion blur em objetos deformados.
- Depth of field, bokeh e consistência temporal.
- Anti-aliasing e acumulação temporal.
- Color management e integração com o Compositor.

## Perfis de qualidade propostos

Os perfis serão presets explícitos e não alterações silenciosas dos valores padrão:

| Perfil | Uso | Prioridade |
|---|---|---|
| Performance | Viewport e jogo | Latência e estabilidade |
| Balanced | Desenvolvimento diário | Qualidade/custo |
| High | Render de apresentação | Sombras, GI e reflexos |
| Cinematic | Imagens finais | Maior qualidade, com maior custo |

Cada preset deverá expor os valores usados, permitir customização e manter limites seguros de VRAM.

## Critérios para aceitar uma melhoria

Uma alteração só será considerada concluída quando:

1. Compilar no Windows Release.
2. Não quebrar materiais, Shader Editor, Compositor, Geometry Nodes ou runtime.
3. Passar testes de regressão relacionados.
4. Melhorar uma métrica visual mensurável ou corrigir artefato reproduzível.
5. Registrar tempo de render, uso de memória e diferenças no hardware de referência.
6. Não causar regressão injustificada em cenas de viewport ou animação.

## Estado

- [x] Perfil Iulo exclui Cycles com `WITH_CYCLES=OFF`.
- [x] Fontes do Eevee permanecem incluídos no build `bf_draw`.
- [ ] Build Windows Release sem Cycles.
- [ ] Testes de disponibilidade e renderização Eevee.
- [ ] Cenas de baseline.
- [ ] Primeiro lote de melhorias de sombras.
- [ ] Melhorias de ray tracing e GI.
- [ ] Validação PBR, volumes e pós-processamento.

A remoção do Cycles do perfil não é, isoladamente, uma melhoria de qualidade do Eevee. A qualidade será conquistada nas fases acima, com comparação visual e medições.
