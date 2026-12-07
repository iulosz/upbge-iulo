# Auditoria de escopo dos editores — fork UPBGE

**Data:** 6 de dezembro de 2026  
**Base auditada:** `iulosz/upbge-iulo`  
**Commit-base:** `27ab1c8c18cceaf120e14d1689a2d0b550dc7d20`  
**Branch de trabalho:** `cleanup/editor-scope-audit`

## 1. Objetivo

Transformar o fork em uma distribuição Blender mais enxuta e orientada ao fluxo de criação de jogos. O trabalho é de redução de ferramentas e da interface, não de remoção indiscriminada de subsistemas internos.

### Funcionalidades que devem permanecer

- Modelagem e edição de malhas 3D, como base para criação e preparação de assets.
- Edição UV.
- Pintura de texturas.
- Animação e rigging.
- Sistemas de materiais e Shader Editor.
- Importação/exportação de assets, Outliner, gerenciamento de arquivos e bibliotecas de assets.
- Infraestrutura de viewport, transformação, depuração, Python e automação.
- Recursos de renderização necessários à visualização e preparação de assets.

A modelagem 3D foi classificada como preservada nesta auditoria porque é parte direta do fluxo de criação de assets para jogos. A escultura permanece como candidata a remoção seletiva, não como uma decisão de apagar todo o módulo de pintura.

## 2. Estrutura de editores encontrada

O projeto não possui opções CMake individuais para a maioria dos editores. Em `source/blender/editors/CMakeLists.txt`, os subdiretórios são adicionados incondicionalmente quando `WITH_BLENDER OR WITH_PLAYER` está habilitado.

O registro dos tipos de espaço é centralizado em `source/blender/editors/space_api/spacetypes.cc`. A interface Python é carregada em `scripts/startup/bl_ui/__init__.py`, que importa os módulos de UI.

Consequência: retirar apenas a pasta de um editor ou apagar sua importação Python não constitui uma remoção completa. Também é necessário rastrear registro C++, RNA, DNA, menus, operadores, dependências de build e compatibilidade de arquivos .blend.

## 3. Matriz de preservação

| Área | Principais caminhos identificados | Decisão |
|---|---|---|
| Modelagem 3D | `editors/mesh`, `editors/object`, `editors/transform`, `editors/space_view3d`, `bmesh` | Preservar |
| UV | `editors/uvedit`, `editors/space_image` | Preservar |
| Pintura de textura | `editors/sculpt_paint/mesh/paint_image*`, `paint_ops.cc`, `space_image` | Preservar |
| Animação | `animrig`, `editors/animation`, `space_action`, `space_graph`, `space_nla`, `space_dopesheet.py` | Preservar |
| Rigging | `editors/armature`, `animrig`, `space_view3d` | Preservar |
| Materiais/shaders | `editors/space_node`, `nodes`, `properties_material.py`, `node_add_menu_shader.py`, `gpu` | Preservar |
| Assets e arquivos | `editors/asset`, `space_file`, `space_outliner`, `asset_system` | Preservar |
| Script e automação | `space_text`, `space_console`, `python` | Preservar |

### Observação importante sobre pintura

O alvo `bf_editor_sculpt_paint` é misto. Seu CMake reúne pintura de imagem, pintura de vértices/pesos, ferramentas de Grease Pencil, escultura de malhas e escultura de curvas. Remover o alvo inteiro quebraria a pintura de texturas. Se a escultura for retirada, a separação deve ocorrer por arquivos/funções e chamadas de registro, mantendo as dependências usadas pela pintura.

## 4. Candidatos à remoção ou desativação

### 4.1 Motion Tracking / Movie Clip Editor

**Arquivos e pontos de integração encontrados:**

- `source/blender/editors/space_clip/` — editor e operações de tracking.
- `scripts/startup/bl_ui/space_clip.py` — painéis e menus Python.
- `source/blender/editors/space_api/spacetypes.cc` — chamada `ED_spacetype_clip()`.
- `source/blender/editors/space_api/CMakeLists.txt` — dependência `bf_editor_space_clip`.
- `source/blender/makesrna/intern/rna_space.cc` — enum e propriedades do Clip Editor.
- `source/blender/makesdna/DNA_space_types.h` — estrutura `SpaceClip`.
- `source/blender/editors/screen/screen_ops.cc` — operações que reconhecem `SPACE_CLIP`.

**Avaliação:** candidato forte para remoção do editor de tracking. Não remover a estrutura DNA/RNA antes de decidir como abrir arquivos antigos que contenham áreas Clip e de verificar dependências de MovieClip usadas por outros módulos.

### 4.2 Video Sequence Editor

**Arquivos e pontos de integração encontrados:**

- `source/blender/editors/space_sequencer/` — editor de sequências.
- `source/blender/sequencer/` — subsistema de sequenciamento.
- `scripts/startup/bl_ui/space_sequencer.py` — interface Python.
- `scripts/startup/bl_ui/properties_strip.py` e `properties_strip_modifier.py` — propriedades de strips.
- `source/blender/editors/space_api/spacetypes.cc` — chamada `vse::ED_spacetype_sequencer()`.
- `source/blender/editors/space_api/CMakeLists.txt` — dependência `bf_editor_space_sequencer`.
- `source/blender/editors/screen/CMakeLists.txt` — `bf_editor_screen` liga diretamente `bf_editor_space_sequencer`.
- `source/blender/editors/space_node/CMakeLists.txt` — Node Editor também depende de `bf::sequencer` e `bf_compositor`.
- `source/blender/makesrna/intern/rna_space.cc` e `DNA_space_types.h` — dados e propriedades do espaço.

**Avaliação:** candidato para retirada, mas não isolado no estado atual. É preciso separar as dependências usadas pelo editor de nós e pelas operações de tela antes de excluir o alvo. O subsistema de áudio não deve ser removido junto: áudio é parte do fluxo de criação e validação de jogos.

### 4.3 Compositor

**Pontos encontrados:**

- `source/blender/compositor/` — subsistema de composição.
- `scripts/startup/bl_ui/node_add_menu_compositor.py` e `properties_compositor.py` — interface e menus.
- `source/blender/editors/space_node/` — o mesmo editor hospeda árvores Shader, Geometry e Compositor.
- `source/blender/editors/space_node/CMakeLists.txt` — dependências explícitas de compositor e sequencer.

**Avaliação:** candidato à desativação como tipo de árvore e conjunto de ferramentas, não pela exclusão do Node Editor. O Shader Editor precisa continuar plenamente funcional. Será necessário separar registro de tipos de árvore, menus, operadores, RNA e nós do compositor.

### 4.4 Escultura

**Pontos encontrados:**

- `source/blender/editors/sculpt_paint/CMakeLists.txt` mistura arquivos `paint_*`, `sculpt_*`, ferramentas de curvas e Grease Pencil.
- O mesmo alvo contém operações de pintura de imagens e texturas.

**Avaliação:** candidato à remoção seletiva. Não excluir `bf_editor_sculpt_paint` inteiro. Primeiro separar as fontes de escultura da pintura e identificar funções comuns antes de editar o CMake.

### 4.5 Workspaces e templates

Templates presentes em `scripts/startup/bl_app_templates_system/`:

- `Game_Engine`
- `Video_Editing`
- `VFX`
- `Sculpting`
- `Storyboarding`
- `2D_Animation`

**Avaliação:** manter `Game_Engine`. Os templates `Video_Editing`, `Sculpting` e `Storyboarding` podem sair do pacote padrão após validação. `VFX` e `2D_Animation` devem ser avaliados antes da remoção, pois podem apoiar a criação de assets para jogos. Remover um template não é equivalente a remover seu subsistema do código.

## 5. Componentes que não devem ser removidos por engano

1. **Node Editor:** compartilhado entre materiais/shaders, Geometry Nodes e Compositor. Preservar o editor e remover apenas os modos não desejados após isolamento.
2. **Sculpt/Paint:** compartilhado entre escultura e pintura. Preservar pintura de texturas.
3. **Dope Sheet, Graph Editor e NLA:** fazem parte do fluxo de animação. Preservar.
4. **Image Editor:** é necessário para UV, imagens e pintura de textura. Preservar.
5. **Viewport e Transform:** necessários à modelagem, rigging, seleção e manipulação de assets. Preservar.
6. **Áudio:** preservar a infraestrutura de áudio usada em projetos de jogos, mesmo que o editor de sequências seja retirado.
7. **DNA/RNA e leitura de .blend:** manter compatibilidade durante a transição; espaços antigos podem continuar armazenados em arquivos de usuário.

## 6. Ordem de execução recomendada

### Fase A — Limpeza reversível da experiência padrão

1. Revisar os templates e workspaces carregados por padrão.
2. Definir o workspace inicial orientado ao fluxo de jogos.
3. Ocultar da experiência padrão os fluxos de vídeo/tracking que forem aprovados para remoção.
4. Preservar DNA/RNA e dados de arquivos .blend durante a transição; validar a abertura de projetos antigos.

### Fase B — Remoção dos editores isoláveis

1. Isolar Clip Editor e Motion Tracking.
2. Criar opções CMake específicas para ativar/desativar esses recursos.
3. Condicionar o registro C++ e a importação da UI Python.
4. Manter leitura/compatibilidade de arquivos antigos quando possível.

### Fase C — Remoção dos recursos compartilhados por partes

1. Desacoplar compositor do Node Editor de shaders.
2. Separar arquivos de escultura das fontes de pintura.
3. Retirar menus, painéis, operadores e nós exclusivamente pertencentes aos recursos removidos.
4. Ajustar RNA/DNA apenas depois do mapa de dependências e da política de compatibilidade.

### Fase D — Validação

Para cada lote:

- Compilar Windows em Release.
- Executar testes C++ e Python afetados.
- Abrir projetos .blend de referência.
- Testar modelagem, UV, pintura, materiais/shaders, animação e rigging.
- Testar importação/exportação e runtime UPBGE.
- Comparar logs e garantir que não existam referências ausentes ou tipos de espaço sem registro.

## 7. Estado desta auditoria

**Concluído nesta etapa — implementação inicial do Clip Editor desligável:**

- Criada a opção CMake `WITH_EDITOR_CLIP`, com padrão `OFF`.
- A compilação de `source/blender/editors/space_clip` agora depende dessa opção.
- A biblioteca do Clip Editor só é ligada ao Space API quando a opção está habilitada.
- O registro C++ do espaço e de seus operadores é condicionado à opção.
- O tipo `CLIP_EDITOR` deixa de aparecer no seletor de editores quando a opção está desligada.
- `bpy.app.build_options.editor_clip` expõe o estado da compilação.
- A interface Python só importa `space_clip.py` quando o editor está habilitado.
- As estruturas DNA/RNA e os dados MovieClip foram mantidos nesta fase para evitar uma migração prematura do formato .blend.

Para reativar o editor, configurar CMake com `-DWITH_EDITOR_CLIP=ON`. A opção `WITH_LIBMV` permanece independente e não foi desligada.

**Ainda não executado:**

- Exclusão definitiva dos arquivos-fonte de tracking e Movie Clip.
- Remoção das estruturas de dados MovieClip ou migração de arquivos .blend.
- Build Windows Release com a opção desligada e ligada.
- Testes de abertura de arquivos .blend antigos com áreas Clip.
- Testes de regressão de modelagem, UV, pintura, materiais, animação, rigging e runtime UPBGE.

**Atenção de compatibilidade:** embora DNA/RNA permaneçam, o comportamento de arquivos antigos que contenham uma área Clip ainda precisa ser validado com a opção desligada. Não considerar a compatibilidade comprovada antes desses testes.

A alteração é reversível e está isolada na branch `cleanup/editor-scope-audit`. O próximo lote deve seguir o mesmo padrão: opção de build explícita, registro/interface condicionados, análise de dependências e validação antes de apagar código.

## 8. Referências do código-base

- [Editores — CMake](https://github.com/iulosz/upbge-iulo/blob/master/source/blender/editors/CMakeLists.txt)
- [Registro de espaços](https://github.com/iulosz/upbge-iulo/blob/master/source/blender/editors/space_api/spacetypes.cc)
- [Registro da UI Python](https://github.com/iulosz/upbge-iulo/blob/master/scripts/startup/bl_ui/__init__.py)
- [Clip Editor — CMake](https://github.com/iulosz/upbge-iulo/blob/master/source/blender/editors/space_clip/CMakeLists.txt)
- [Sequencer — CMake](https://github.com/iulosz/upbge-iulo/blob/master/source/blender/editors/space_sequencer/CMakeLists.txt)
- [Node Editor — CMake](https://github.com/iulosz/upbge-iulo/blob/master/source/blender/editors/space_node/CMakeLists.txt)
- [Sculpt/Paint — CMake](https://github.com/iulosz/upbge-iulo/blob/master/source/blender/editors/sculpt_paint/CMakeLists.txt)
- [Space API — CMake](https://github.com/iulosz/upbge-iulo/blob/master/source/blender/editors/space_api/CMakeLists.txt)
- [DNA dos espaços](https://github.com/iulosz/upbge-iulo/blob/master/source/blender/makesdna/DNA_space_types.h)
- [RNA dos espaços](https://github.com/iulosz/upbge-iulo/blob/master/source/blender/makesrna/intern/rna_space.cc)


## 9. Segundo lote — Video Sequence Editor

**Opção de compilação:** `WITH_EDITOR_SEQUENCER`  
**Padrão:** `OFF`  
**Reativação:** `-DWITH_EDITOR_SEQUENCER=ON`

### Implementado

- Criada a opção CMake `WITH_EDITOR_SEQUENCER` e incluída no resumo de configuração.
- O diretório `source/blender/editors/space_sequencer` só é adicionado à build quando a opção está habilitada.
- O alvo `bf_editor_space_sequencer` só é ligado ao Space API e ao Screen Editor quando a opção está habilitada.
- O registro C++ de `ED_spacetype_sequencer()` e `ED_operatormacros_sequencer()` é condicionado à opção.
- A entrada `SEQUENCE_EDITOR` deixa de aparecer no seletor de tipos de área quando desativada.
- `bpy.app.build_options.editor_sequencer` expõe a configuração para scripts Python.
- Os módulos Python `space_sequencer`, `properties_strip` e `properties_strip_modifier` só são carregados quando a opção está habilitada.
- Ações de renderização específicas do Sequencer no Topbar e o controle de cena do Sequencer no Image Editor são ocultados quando desativado.
- Chamadas da tela do Blender para helpers do editor — sincronização de cena-strip, animação de playback no preview e intervalo de playback de scene strip — são compiladas somente com `WITH_EDITOR_SEQUENCER`.

### O que foi preservado deliberadamente

- O núcleo `bf::sequencer` permanece ligado a componentes gerais da tela, nós e processamento de cenas. Isso evita remover junto funções internas que não pertencem à interface do editor.
- Estruturas DNA `SpaceSeq`, dados de strips e enumerações de notificação permanecem no formato .blend.
- Definições RNA de dados de Sequencer permanecem registradas para preservar leitura e introspecção de dados antigos. Apenas o tipo de área é ocultado do seletor.
- O sistema de áudio e dependências gerais de animação continuam presentes.
- O diretório-fonte `source/blender/editors/space_sequencer` não foi apagado; fica fora da build padrão e pode ser reativado pela opção CMake.

### Itens ainda não removidos

- A implementação central de processamento `source/blender/sequencer`.
- Dados e propriedades de Sequencer no DNA/RNA.
- Suporte OpenTimelineIO (`WITH_OPENTIMELINEIO`) e bibliotecas relacionadas.
- Template de aplicação `scripts/startup/bl_app_templates_system/Video_Editing`.
- Compatibilidade visual e migração de arquivos .blend que tenham áreas `SPACE_SEQ` salvas.

### Validação

A verificação estática confirmou os pontos de integração nesta branch:

- Opção CMake declarada com padrão `OFF`.
- Subdiretório e dependências de build condicionados.
- Registro de espaço e macros condicionado.
- Chamadas `ed::vse::` em `screen_ops.cc` protegidas pelo mesmo macro.
- Entrada do seletor RNA condicionada.
- Build option Python exposta.
- Módulos Python e controles de UI condicionados.

**Ainda não executado:** build Windows, testes C++/Python, abertura de projetos .blend com Sequencer salvo, teste de áudio/playback e teste com `WITH_EDITOR_SEQUENCER=ON`. A compatibilidade com áreas antigas `SPACE_SEQ` deve ser considerada pendente até esses testes.



## 10. Terceiro lote — Mesh Sculpt Mode

**Opção:** `WITH_EDITOR_SCULPT`  
**Padrão:** `OFF`  
**Reativação:** `-DWITH_EDITOR_SCULPT=ON`

### Escopo escolhido

Esta etapa desativa somente o **Sculpt Mode de malhas**. Permanecem habilitados:

- Texture Paint, Vertex Paint e Weight Paint.
- Edição UV e os operadores de UV Sculpt.
- Sculpt Curves, incluindo grooming de cabelo.
- Grease Pencil Sculpt.
- Dados RNA/DNA e a capacidade de sair do modo em arquivos `.blend` salvos anteriormente em Mesh Sculpt.

### Implementado

- Criada a opção CMake `WITH_EDITOR_SCULPT`, padrão `OFF`, e incluída no resumo de configuração.
- `bpy.app.build_options.editor_sculpt` expõe o estado da opção para a UI Python.
- O registro dos operadores exclusivos de Mesh Sculpt e seus keymaps fica condicionado à opção.
- O operador de alternância `SCULPT_OT_sculptmode_toggle` permanece registrado para permitir sair de arquivos antigos no modo Sculpt; quando o recurso está desligado, seu poll só permite a operação se o objeto já estiver em Sculpt Mode.
- Mesh Sculpt deixa de aparecer na lista dinâmica de modos do objeto. A enumeração RNA principal permanece para compatibilidade de dados e scripts.
- A barra de ferramentas e os painéis de Mesh Sculpt são removidos da UI quando a opção está desligada.
- Os menus Mesh Sculpt e seus asset shelves não são registrados na UI padrão.
- O menu de máscaras mantém operações comuns de pintura; filtros, extração, expansão e geração de máscaras específicos de Mesh Sculpt ficam condicionados à opção.
- Os controles de automasking continuam registrados para Texture Paint e Vertex/Weight Paint; as opções de Face Sets e os operadores exclusivos de escultura não são mostrados com a opção desligada.
- Curves Sculpt, Grease Pencil Sculpt e UV Sculpt não são incluídos nessa desativação.

### O que continua compilado deliberadamente

O alvo CMake `bf_editor_sculpt_paint` permanece no build. Ele reúne fontes compartilhadas de strokes, cursores, pintura de imagem, pintura de vértices/pesos, Grease Pencil e lógica de sessão usada por mais de um modo. Esta etapa desativa Mesh Sculpt na interface e no registro de operadores, mas não exclui seu conjunto de arquivos-fonte nem promete redução do tamanho do executável.

A separação física dos fontes de Mesh Sculpt exigirá outra refatoração, com validação individual das funções partilhadas. Não deve ser feita removendo `bf_editor_sculpt_paint` inteiro.

### Validação

Verificações estáticas do lote devem confirmar:
- Opção CMake OFF por padrão e macro condicional.
- Registro de operadores e keymaps de Mesh Sculpt protegido pela macro.
- Operador de saída de Sculpt ainda disponível, sem permitir reentrada na build OFF.
- Seletores e UI Mesh Sculpt filtrados.
- Texture Paint, Vertex Paint, Weight Paint, UV Sculpt, Curves Sculpt e Grease Pencil Sculpt preservados.

**Ainda pendente:** build Windows Release com a opção OFF e ON; testes C++/Python; abertura de arquivos `.blend` com Mesh Sculpt ativo; teste manual de todos os modos preservados.

**Status:** implementação aplicada nesta branch; compilação e testes reais ainda não foram executados.


## 11. Quarto lote — Perfil Release enxuto do UPBGE-Iulo

**Novo perfil CMake:** `build_files/cmake/config/blender_iulo_release.cmake`  
**Comando Windows:** `make.bat iulo 2026 x64`

O perfil herda as configurações de `blender_release.cmake` e aplica substituições específicas do fork. O perfil oficial `release` permanece inalterado.

### Componentes desativados no perfil Iulo

- `WITH_LIBMV=OFF`: remove a implementação Libmv de tracking/reconstrução de câmera. O Clip Editor já está desativado na branch.
- `WITH_OPENTIMELINEIO=OFF`: remove o suporte de intercâmbio OTIO. O editor Sequencer já está desativado.
- `WITH_FREESTYLE=OFF`: remove o renderizador opcional de contornos Freestyle.
- `WITH_HYDRA=OFF`: remove a integração opcional de render delegates Hydra. O suporte USD permanece.
- `WITH_QUADRIFLOW=OFF`: remove o remesher QuadriFlow. O Remesh Modifier padrão permanece habilitado por `WITH_MOD_REMESH=ON`.
- `WITH_CYCLES_OSL=OFF` e `WITH_CYCLES_PATH_GUIDING=OFF`: desativam dois recursos avançados opcionais do Cycles; o renderizador Cycles permanece habilitado.
- Backends de renderização CUDA, OptiX, HIP e HIPRT ficam desligados no perfil local. oneAPI e seus binários permanecem habilitados para a GPU Intel Arc usada no ambiente de desenvolvimento.

### Sistemas mantidos explicitamente

- Blender, UPBGE Game Engine e Player.
- Eevee, OpenImageDenoise e OpenSubdiv.
- Jolt, Bullet, Audaspace e áudio.
- VR/OpenXR.
- Alembic, USD, MaterialX e importadores/exportadores OBJ, FBX, PLY e STL.
- Fluid, Ocean, OpenVDB e Remesh Modifier.
- Python e os sistemas centrais de modelagem, UV, pintura, animação, rigging, materiais, Shader Editor, Geometry Nodes e Compositor.

### Uso

A partir da raiz do repositório, em um terminal Windows:

```bat
make.bat iulo 2026 x64 builddir build_upbge_iulo_release
```

O comando usa um diretório de build próprio. A opção `release` original continua disponível sem alterações e mantém o perfil oficial completo.

### Limitações e validação pendente

- O perfil Iulo é uma configuração reversível de build; nenhum diretório-fonte foi apagado.
- O backend oneAPI é mantido para a GPU Intel Arc, mas a disponibilidade efetiva de renderização precisa ser confirmada com o driver e o executável gerado.
- QuadriFlow, Freestyle, Hydra, OSL e Path Guiding deixam de estar disponíveis nessa build específica. Podem ser reativados editando as opções no perfil ou usando o perfil oficial.
- Ainda não foi executada uma build Windows com esse novo perfil. A validação deve conferir o CMakeCache, compilar em Release e testar modelagem, materiais, Compositor, Cycles, UPBGE runtime, importação/exportação e simulação.

**Status:** perfil e comando de build adicionados à branch. Build e testes reais pendentes.


## 12. Quinto lote — Cycles fora do perfil Iulo e foco em Eevee

**Perfil:** `blender_iulo_release.cmake`  
**Opção:** `WITH_CYCLES=OFF`

### Remoção do Cycles da build Iulo

- O perfil Iulo agora define `WITH_CYCLES=OFF`; o perfil oficial `blender_release.cmake` não foi alterado.
- Os subprojetos de Cycles em `intern/CMakeLists.txt` só são incluídos quando `WITH_CYCLES` está habilitado.
- As integrações de Cycles no Render Editor, RNA, Python e Creator são condicionadas a `WITH_CYCLES` nos respectivos CMakeLists.
- O perfil desativa explicitamente OSL, Path Guiding, CUDA, OptiX, HIP, HIPRT, oneAPI, Metal, o delegate Hydra de Cycles, o standalone e o precompute do Cycles.
- OpenImageDenoise continua habilitado porque o nó Denoise do Compositor também pode depender dele; sua manutenção não implica manter Cycles.

### Eevee preservado

- O código de Eevee está listado diretamente em `source/blender/draw/CMakeLists.txt`, dentro do módulo `bf_draw`, sem depender da condição `WITH_CYCLES`.
- O registro do motor Eevee continua com o identificador `BLENDER_EEVEE` em `source/blender/draw/engines/eevee/eevee_engine.cc`.
- Shader Editor, sistemas de materiais, Geometry Nodes, Compositor, workbench e UPBGE permanecem fora do escopo desta remoção.

### Consequência para a Intel Arc

- Eevee renderiza pelo backend gráfico habilitado no build (OpenGL e/ou Vulkan); não utiliza o backend de computação oneAPI do Cycles.
- O perfil não força mudança de backend gráfico nem presume que Vulkan esteja estável no driver instalado. Essa decisão deve ser tomada após teste local comparativo.
- Desligar Cycles não prova, por si só, ganho de qualidade no Eevee; a qualidade deverá ser melhorada e medida por alterações específicas do pipeline.

### Próxima fase: elevar a qualidade do Eevee

A modernização será incremental, preservando uma baseline reproduzível. Os módulos prioritários são:

1. **Sombras:** estabilidade temporal, bias, resolução e controle de custos em `eevee_shadow.cc` e shaders relacionados.
2. **Reflexos e ray tracing:** precisão, espessura, escala de resolução, denoising e fallback em `eevee_raytrace.cc`.
3. **Iluminação indireta:** probes, Fast GI e consistência de iluminação em `eevee_lightprobe.cc`, `eevee_pipeline.cc` e módulos relacionados.
4. **Materiais:** fidelidade e estabilidade de closures PBR, transparência, transmissão e subsurface em `eevee_material.cc` e shaders.
5. **Volumes e pós-processamento:** qualidade volumétrica, motion blur, depth of field e integração com o Compositor.

Antes de cada mudança de qualidade, comparar cenas de referência e medir tempo de quadro, memória GPU e artefatos visuais na Intel Arc. Não aumentar amostras, resolução de sombras ou custo de ray tracing globalmente sem medir o impacto.

### Validação pendente

- Configurar um diretório limpo com `make.bat iulo 2026 x64`.
- Confirmar `WITH_CYCLES:BOOL=OFF` e os backends Cycles OFF no CMakeCache.
- Compilar e confirmar que Eevee continua disponível como `BLENDER_EEVEE`.
- Testar material PBR, sombras, ray tracing, GI, volumes, Compositor, render final e UPBGE Player.
- Comparar renderizações de referência antes de iniciar otimizações de qualidade.

**Status:** Cycles foi desativado apenas no perfil Iulo. Eevee permanece no build. O trabalho de melhoria visual do Eevee ainda não foi implementado nem validado por renderizações reais.
